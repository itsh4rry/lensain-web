package com.lensain.controller;

import com.lensain.dao.ProductDAO;
import com.lensain.util.DBConnection;
import com.lensain.util.PaymentProofHelper;
import com.lensain.util.UploadStorageHelper;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.*;
import java.util.*;

@WebServlet("/admin")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
public class AdminServlet extends HttpServlet {

    private static final Set<String> VALID_ORDER_STATUSES = Set.of(
            "PENDING_PAYMENT", "PROCESSING", "SHIPPED", "COMPLETED", "CANCELLED");
    private static final Set<String> VALID_PAYMENT_STATUSES = Set.of(
            "UNPAID", "WAITING_VERIFICATION", "PAID", "REFUNDED", "FAILED");

    public enum StockTransition {
        RESTOCK,
        DEDUCT,
        NONE;

        public static StockTransition resolve(String previousStatus, String nextStatus) {
            boolean wasCancelled = "CANCELLED".equals(previousStatus);
            boolean willBeCancelled = "CANCELLED".equals(nextStatus);
            if (!wasCancelled && willBeCancelled) {
                return RESTOCK;
            }
            if (wasCancelled && !willBeCancelled) {
                return DEDUCT;
            }
            return NONE;
        }
    }

    private final ProductDAO productDAO = new ProductDAO();

    private boolean admin(HttpServletRequest q, HttpServletResponse p) throws IOException {
        HttpSession s = q.getSession(false);
        if (s == null || !"ADMIN".equals(s.getAttribute("userRole"))) {
            p.sendError(403, "Akses khusus admin.");
            return false;
        }
        return true;
    }

    @Override
    protected void doGet(HttpServletRequest q, HttpServletResponse p)
            throws ServletException, IOException {
        if (!admin(q, p)) return;

        List<Map<String, Object>> products = new ArrayList<>();
        List<Map<String, Object>> orders = new ArrayList<>();
        List<Map<String, Object>> categories = new ArrayList<>();
        Map<Long, List<Map<String, Object>>> orderItems = new HashMap<>();

        try {
            productDAO.ensureCatalogSeeded();
        } catch (SQLException e) {
            getServletContext().log("Auto-seed katalog gagal dijalankan dari panel admin", e);
        }

        String productSql = """
            SELECT p.id, p.category_id, p.sku, p.name, p.description,
                   p.frame_shape, p.frame_material, p.frame_color, p.lens_type,
                   p.price, p.compare_at_price, p.stock_quantity, p.is_featured, p.is_active,
                   (SELECT pi.image_path FROM product_images pi
                    WHERE pi.product_id = p.id AND pi.is_primary = 1
                    ORDER BY pi.sort_order, pi.id LIMIT 1) AS image_path
            FROM products p
            ORDER BY p.name
            """;

        String orderSql = """
            SELECT id, order_number, recipient_name, recipient_phone,
                   shipping_address, payment_method, grand_total,
                   order_status, payment_status, payment_proof_path,
                   payment_proof_uploaded_at, customer_note, created_at
            FROM orders
            ORDER BY created_at DESC
            LIMIT 100
            """;

        String orderItemsSql = """
            SELECT oi.order_id, oi.product_name, oi.variant_snapshot, oi.quantity, oi.line_total
            FROM order_items oi
            JOIN (SELECT id FROM orders ORDER BY created_at DESC LIMIT 100) recent ON recent.id = oi.order_id
            ORDER BY oi.id ASC
            """;

        try (Connection c = DBConnection.getConnection();
             Statement st = c.createStatement()) {
            PaymentProofHelper.ensurePaymentProofColumns(c);

            try (ResultSet r = st.executeQuery(productSql)) {
                while (r.next()) {
                    Map<String, Object> m = new HashMap<>();
                    for (String k : List.of(
                            "id", "category_id", "sku", "name", "description",
                            "frame_shape", "frame_material", "frame_color", "lens_type",
                            "price", "compare_at_price", "stock_quantity", "image_path")) {
                        m.put(k, r.getObject(k));
                    }
                    m.put("is_featured", r.getBoolean("is_featured"));
                    m.put("is_active", r.getBoolean("is_active"));
                    products.add(m);
                }
            }

            try (ResultSet o = st.executeQuery(orderSql)) {
                while (o.next()) {
                    Map<String, Object> m = new HashMap<>();
                    for (String k : List.of(
                            "id", "order_number", "recipient_name", "recipient_phone",
                            "shipping_address", "payment_method", "grand_total",
                            "order_status", "payment_status", "payment_proof_path",
                            "payment_proof_uploaded_at", "customer_note", "created_at")) {
                        m.put(k, o.getObject(k));
                    }
                    orders.add(m);
                }
            }

            try (ResultSet oi = st.executeQuery(orderItemsSql)) {
                while (oi.next()) {
                    long orderId = oi.getLong("order_id");
                    Map<String, Object> item = new HashMap<>();
                    for (String k : List.of("product_name", "variant_snapshot", "quantity", "line_total")) {
                        item.put(k, oi.getObject(k));
                    }
                    orderItems.computeIfAbsent(orderId, id -> new ArrayList<>()).add(item);
                }
            }

            try (PreparedStatement s = c.prepareStatement(
                    "SELECT id, name FROM categories WHERE is_active = 1 ORDER BY name");
                 ResultSet r2 = s.executeQuery()) {
                while (r2.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("id", r2.getLong("id"));
                    m.put("name", r2.getString("name"));
                    categories.add(m);
                }
            }
        } catch (SQLException e) {
            getServletContext().log("Admin dashboard gagal dimuat", e);
            p.sendError(500, "Data admin tidak dapat dimuat.");
            return;
        }

        q.setAttribute("products", products);
        q.setAttribute("orders", orders);
        q.setAttribute("orderItems", orderItems);
        q.setAttribute("categories", categories);
        q.getRequestDispatcher("/WEB-INF/views/admin.jsp").forward(q, p);
    }

    @Override
    protected void doPost(HttpServletRequest q, HttpServletResponse p)
            throws IOException, ServletException {
        if (!admin(q, p)) return;
        q.setCharacterEncoding("UTF-8");

        HttpSession session = q.getSession(false);
        String uploadedImage = null;
        String successMsg = "Perubahan berhasil disimpan.";

        try (Connection c = DBConnection.getConnection()) {
            String action = q.getParameter("action");

            if ("product".equals(action)) {
                String sku = value(q, "sku"), name = value(q, "name"), description = value(q, "description");
                String shape = value(q, "frameShape"), material = value(q, "frameMaterial"), color = value(q, "frameColor");
                String lens = value(q, "lensType"), alt = value(q, "imageAlt");
                int categoryId = integer(q, "categoryId", "Kategori");
                Part imagePart = q.getPart("imageFile");
                String image = "";
                if (imagePart != null && imagePart.getSize() > 0) {
                    image = saveImage(imagePart);
                    uploadedImage = image;
                }
                BigDecimal price = decimal(q, "price", "Harga produk");
                String compare = value(q, "compareAtPrice");
                BigDecimal comparePrice = compare.isBlank() ? null : decimal(q, "compareAtPrice", "Harga pembanding");
                int stock = integer(q, "stock", "Jumlah stok");

                validateProductFields(c, categoryId, sku, name, description, shape, material, color, lens, alt, price, comparePrice, stock);

                String slug = productSlug(name, sku);
                c.setAutoCommit(false);
                try {
                    long productId;
                    String sql = "INSERT INTO products (category_id,sku,name,slug,description,frame_shape,frame_material,frame_color,lens_type,price,compare_at_price,stock_quantity,is_featured,is_active) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,1)";
                    try (PreparedStatement s = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                        s.setInt(1, categoryId);
                        s.setString(2, sku);
                        s.setString(3, name);
                        s.setString(4, slug);
                        s.setString(5, description.isBlank() ? null : description);
                        s.setString(6, shape.isBlank() ? null : shape);
                        s.setString(7, material.isBlank() ? null : material);
                        s.setString(8, color.isBlank() ? null : color);
                        s.setString(9, lens.isBlank() ? null : lens);
                        s.setBigDecimal(10, price);
                        s.setBigDecimal(11, comparePrice);
                        s.setInt(12, stock);
                        s.setBoolean(13, "true".equals(q.getParameter("featured")));
                        s.executeUpdate();
                        try (ResultSet keys = s.getGeneratedKeys()) {
                            if (!keys.next()) throw new SQLException("ID produk tidak terbentuk.");
                            productId = keys.getLong(1);
                        }
                    }
                    if (!image.isBlank()) {
                        try (PreparedStatement s = c.prepareStatement(
                                "INSERT INTO product_images (product_id,image_path,alt_text,sort_order,is_primary) VALUES (?,?,?,0,1)")) {
                            s.setLong(1, productId);
                            s.setString(2, image);
                            s.setString(3, alt.isBlank() ? name : alt);
                            s.executeUpdate();
                        }
                    }
                    c.commit();
                    uploadedImage = null;
                    successMsg = "Produk baru \"" + name + "\" berhasil ditambahkan.";
                } catch (SQLException | RuntimeException e) {
                    try { c.rollback(); } catch (SQLException rollback) { e.addSuppressed(rollback); }
                    throw e;
                } finally {
                    try { c.setAutoCommit(true); } catch (SQLException ignored) {}
                }

            } else if ("editProduct".equals(action)) {
                long id = parsePositiveLong(q, "id", "ID produk");
                String sku = value(q, "sku"), name = value(q, "name"), description = value(q, "description");
                String shape = value(q, "frameShape"), material = value(q, "frameMaterial"), color = value(q, "frameColor");
                String lens = value(q, "lensType");
                int categoryId = integer(q, "categoryId", "Kategori");
                BigDecimal price = decimal(q, "price", "Harga produk");
                String compare = value(q, "compareAtPrice");
                BigDecimal comparePrice = compare.isBlank() ? null : decimal(q, "compareAtPrice", "Harga pembanding");
                int stock = integer(q, "stock", "Jumlah stok");

                validateProductFields(c, categoryId, sku, name, description, shape, material, color, lens, "", price, comparePrice, stock);

                String sql = """
                    UPDATE products
                    SET category_id = ?, sku = ?, name = ?, description = ?,
                        frame_shape = ?, frame_material = ?, frame_color = ?, lens_type = ?,
                        price = ?, compare_at_price = ?, stock_quantity = ?, is_featured = ?
                    WHERE id = ?
                    """;
                try (PreparedStatement s = c.prepareStatement(sql)) {
                    s.setInt(1, categoryId);
                    s.setString(2, sku);
                    s.setString(3, name);
                    s.setString(4, description.isBlank() ? null : description);
                    s.setString(5, shape.isBlank() ? null : shape);
                    s.setString(6, material.isBlank() ? null : material);
                    s.setString(7, color.isBlank() ? null : color);
                    s.setString(8, lens.isBlank() ? null : lens);
                    s.setBigDecimal(9, price);
                    s.setBigDecimal(10, comparePrice);
                    s.setInt(11, stock);
                    s.setBoolean(12, "true".equals(q.getParameter("featured")));
                    s.setLong(13, id);
                    if (s.executeUpdate() != 1) {
                        throw new IllegalArgumentException("Produk yang ingin diubah tidak ditemukan.");
                    }
                }
                successMsg = "Data produk \"" + name + "\" berhasil diperbarui.";

            } else if ("image".equals(action)) {
                long id = parsePositiveLong(q, "id", "ID produk");
                Part imagePart = q.getPart("imageFile");
                if (imagePart == null || imagePart.getSize() == 0) {
                    throw new IllegalArgumentException("Pilih gambar baru.");
                }
                String newImage = saveImage(imagePart);
                uploadedImage = newImage;
                String alt = value(q, "imageAlt");
                if (alt.length() > 180) throw new IllegalArgumentException("Teks alternatif maksimal 180 karakter.");

                String previousUploadedImage = null;
                c.setAutoCommit(false);
                try {
                    Long imageId = null;
                    try (PreparedStatement s = c.prepareStatement(
                            "SELECT id, image_path FROM product_images WHERE product_id=? AND is_primary=1 ORDER BY sort_order,id LIMIT 1")) {
                        s.setLong(1, id);
                        try (ResultSet r = s.executeQuery()) {
                            if (r.next()) {
                                imageId = r.getLong("id");
                                previousUploadedImage = r.getString("image_path");
                            }
                        }
                    }
                    if (imageId != null) {
                        try (PreparedStatement s = c.prepareStatement(
                                "UPDATE product_images SET image_path=?, alt_text=COALESCE(?, alt_text) WHERE id=?")) {
                            s.setString(1, newImage);
                            s.setString(2, alt.isBlank() ? null : alt);
                            s.setLong(3, imageId);
                            if (s.executeUpdate() != 1) throw new SQLException("Gambar produk tidak ditemukan.");
                        }
                    } else {
                        try (PreparedStatement s = c.prepareStatement(
                                "INSERT INTO product_images (product_id,image_path,alt_text,sort_order,is_primary) VALUES (?,?,?,0,1)")) {
                            s.setLong(1, id);
                            s.setString(2, newImage);
                            s.setString(3, alt.isBlank() ? null : alt);
                            s.executeUpdate();
                        }
                    }
                    c.commit();
                    if (previousUploadedImage != null && !previousUploadedImage.equals(newImage)) {
                        deleteImage(previousUploadedImage);
                    }
                    uploadedImage = null;
                    successMsg = "Foto utama produk berhasil diperbarui.";
                } catch (SQLException | RuntimeException e) {
                    try { c.rollback(); } catch (SQLException rollback) { e.addSuppressed(rollback); }
                    throw e;
                } finally {
                    try { c.setAutoCommit(true); } catch (SQLException ignored) {}
                }

            } else if ("archive".equals(action) || "activate".equals(action)) {
                long id = parsePositiveLong(q, "id", "ID produk");
                boolean activate = "activate".equals(action);
                try (PreparedStatement s = c.prepareStatement("UPDATE products SET is_active=? WHERE id=?")) {
                    s.setBoolean(1, activate);
                    s.setLong(2, id);
                    if (s.executeUpdate() != 1) throw new IllegalArgumentException("Produk tidak ditemukan.");
                }
                successMsg = activate ? "Produk berhasil diaktifkan kembali." : "Produk berhasil diarsipkan.";

            } else if ("stock".equals(action)) {
                long id = parsePositiveLong(q, "id", "ID produk");
                int stock = integer(q, "stock", "Jumlah stok");
                if (stock < 0 || stock > 100000) {
                    throw new IllegalArgumentException("Jumlah stok harus antara 0 dan 100.000.");
                }
                try (PreparedStatement s = c.prepareStatement("UPDATE products SET stock_quantity=? WHERE id=?")) {
                    s.setInt(1, stock);
                    s.setLong(2, id);
                    s.executeUpdate();
                }
                successMsg = "Stok produk berhasil diperbarui.";

            } else if ("order".equals(action)) {
                PaymentProofHelper.ensurePaymentProofColumns(c);
                long id = parsePositiveLong(q, "id", "ID pesanan");
                String status = value(q, "status");
                String paymentStatus = value(q, "paymentStatus");

                if (!VALID_ORDER_STATUSES.contains(status)) {
                    throw new IllegalArgumentException("Status pesanan tidak valid.");
                }
                if (!paymentStatus.isBlank() && !VALID_PAYMENT_STATUSES.contains(paymentStatus)) {
                    throw new IllegalArgumentException("Status pembayaran tidak valid.");
                }

                c.setAutoCommit(false);
                try {
                    String previousStatus;
                    try (PreparedStatement lockPs = c.prepareStatement(
                            "SELECT order_status FROM orders WHERE id=? FOR UPDATE")) {
                        lockPs.setLong(1, id);
                        try (ResultSet rs = lockPs.executeQuery()) {
                            if (!rs.next()) {
                                throw new IllegalArgumentException("Pesanan tidak ditemukan.");
                            }
                            previousStatus = rs.getString("order_status");
                        }
                    }

                    StockTransition transition = StockTransition.resolve(previousStatus, status);
                    if (transition != StockTransition.NONE) {
                        adjustOrderStock(c, id, transition == StockTransition.RESTOCK);
                    }

                    if (paymentStatus.isBlank()) {
                        try (PreparedStatement s = c.prepareStatement("UPDATE orders SET order_status=? WHERE id=?")) {
                            s.setString(1, status);
                            s.setLong(2, id);
                            if (s.executeUpdate() != 1) {
                                throw new IllegalArgumentException("Pesanan tidak ditemukan.");
                            }
                        }
                    } else {
                        try (PreparedStatement s = c.prepareStatement(
                                "UPDATE orders SET order_status=?, payment_status=? WHERE id=?")) {
                            s.setString(1, status);
                            s.setString(2, paymentStatus);
                            s.setLong(3, id);
                            if (s.executeUpdate() != 1) {
                                throw new IllegalArgumentException("Pesanan tidak ditemukan.");
                            }
                        }
                    }

                    c.commit();
                    if (transition == StockTransition.RESTOCK) {
                        successMsg = "Pesanan dibatalkan dan stok produk berhasil dikembalikan.";
                    } else if (transition == StockTransition.DEDUCT) {
                        successMsg = "Pesanan diaktifkan kembali dan stok produk telah disesuaikan.";
                    } else {
                        successMsg = "Status pesanan dan pembayaran berhasil diperbarui.";
                    }
                } catch (SQLException | RuntimeException e) {
                    try { c.rollback(); } catch (SQLException rollback) { e.addSuppressed(rollback); }
                    throw e;
                } finally {
                    try { c.setAutoCommit(true); } catch (SQLException ignored) {}
                }

            } else {
                throw new IllegalArgumentException("Aksi admin tidak dikenali.");
            }

            if (session != null) {
                session.setAttribute("adminSuccess", successMsg);
            }
        } catch (IllegalArgumentException e) {
            deleteImage(uploadedImage);
            if (session != null) {
                session.setAttribute("adminError",
                        e.getMessage() == null ? "Periksa kembali data produk dan format gambar PNG/JPG/WebP." : e.getMessage());
            }
        } catch (IllegalStateException e) {
            deleteImage(uploadedImage);
            if (session != null) {
                session.setAttribute("adminError", "Ukuran gambar maksimal 5 MB.");
            }
        } catch (SQLException e) {
            deleteImage(uploadedImage);
            getServletContext().log("Update admin gagal", e);
            if (session != null) {
                String msg = (e.getErrorCode() == 1062)
                        ? "Kode SKU sudah digunakan produk lain."
                        : "Perubahan gagal disimpan ke database.";
                session.setAttribute("adminError", msg);
            }
        }

        p.sendRedirect(q.getContextPath() + "/admin");
    }

    private void validateProductFields(
            Connection c, int categoryId, String sku, String name, String description,
            String shape, String material, String color, String lens, String alt,
            BigDecimal price, BigDecimal comparePrice, int stock
    ) throws SQLException {
        if (sku.isBlank() || sku.length() > 64) {
            throw new IllegalArgumentException("SKU wajib diisi dan maksimal 64 karakter.");
        }
        if (name.isBlank() || name.length() > 180) {
            throw new IllegalArgumentException("Nama produk wajib diisi dan maksimal 180 karakter.");
        }
        if (categoryId < 1) {
            throw new IllegalArgumentException("Pilih kategori produk.");
        }
        if (description.length() > 5000 || shape.length() > 60 || material.length() > 80
                || color.length() > 60 || lens.length() > 80 || alt.length() > 180) {
            throw new IllegalArgumentException("Deskripsi, spesifikasi, atau teks alternatif melebihi batas karakter.");
        }
        if (!validPrice(price)) {
            throw new IllegalArgumentException("Harga harus antara Rp0 dan Rp9.999.999.999,99 dengan maksimal 2 angka desimal.");
        }
        if (comparePrice != null && !validPrice(comparePrice)) {
            throw new IllegalArgumentException("Harga pembanding harus antara Rp0 dan Rp9.999.999.999,99 dengan maksimal 2 angka desimal.");
        }
        if (stock < 0 || stock > 100000) {
            throw new IllegalArgumentException("Jumlah stok harus antara 0 dan 100.000.");
        }
        try (PreparedStatement s = c.prepareStatement("SELECT 1 FROM categories WHERE id=? AND is_active=1")) {
            s.setInt(1, categoryId);
            try (ResultSet r = s.executeQuery()) {
                if (!r.next()) {
                    throw new IllegalArgumentException("Kategori yang dipilih tidak aktif atau tidak tersedia.");
                }
            }
        }
    }

    private String value(HttpServletRequest q, String name) {
        String v = q.getParameter(name);
        return v == null ? "" : v.trim();
    }

    private long parsePositiveLong(HttpServletRequest q, String name, String label) {
        try {
            long val = Long.parseLong(value(q, name));
            if (val < 1) throw new IllegalArgumentException(label + " tidak valid.");
            return val;
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(label + " tidak valid.");
        }
    }

    private BigDecimal decimal(HttpServletRequest q, String name, String label) {
        String raw = value(q, name);
        try {
            return new BigDecimal(raw);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(label + " wajib berupa angka, gunakan titik untuk desimal (contoh: 250000 atau 250000.50).");
        }
    }

    private int integer(HttpServletRequest q, String name, String label) {
        try {
            return Integer.parseInt(value(q, name));
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(label + " wajib berupa bilangan bulat.");
        }
    }

    private boolean validPrice(BigDecimal price) {
        return price.signum() >= 0
                && price.compareTo(new BigDecimal("9999999999.99")) <= 0
                && price.scale() <= 2;
    }

    private String productSlug(String name, String sku) {
        String namePart = slugPart(name);
        String skuPart = slugPart(sku);
        if (namePart.isBlank()) namePart = "produk";
        if (skuPart.isBlank()) skuPart = "sku-" + UUID.randomUUID().toString().substring(0, 8);
        if (namePart.length() > 130) namePart = namePart.substring(0, 130).replaceAll("-+$", "");
        if (skuPart.length() > 64) skuPart = skuPart.substring(0, 64).replaceAll("-+$", "");
        return namePart + "-" + skuPart;
    }

    private String slugPart(String value) {
        String normalized = java.text.Normalizer.normalize(value, java.text.Normalizer.Form.NFD)
                .replaceAll("\\p{M}+", "").toLowerCase(Locale.ROOT);
        return normalized.replaceAll("[^a-z0-9]+", "-").replaceAll("^-|-$", "");
    }

    private void adjustOrderStock(Connection c, long orderId, boolean restock) throws SQLException {
        String itemsSql = "SELECT product_id, variant_id, product_name, quantity FROM order_items WHERE order_id=?";
        try (PreparedStatement ps = c.prepareStatement(itemsSql)) {
            ps.setLong(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    long productId = rs.getLong("product_id");
                    long variantIdValue = rs.getLong("variant_id");
                    boolean hasVariant = !rs.wasNull();
                    String productName = rs.getString("product_name");
                    int quantity = rs.getInt("quantity");
                    if (quantity <= 0) continue;

                    if (restock) {
                        if (hasVariant) {
                            try (PreparedStatement upd = c.prepareStatement(
                                    "UPDATE product_variants SET stock_quantity = stock_quantity + ? WHERE id=? AND product_id=?")) {
                                upd.setInt(1, quantity);
                                upd.setLong(2, variantIdValue);
                                upd.setLong(3, productId);
                                upd.executeUpdate();
                            }
                        } else {
                            try (PreparedStatement upd = c.prepareStatement(
                                    "UPDATE products SET stock_quantity = stock_quantity + ? WHERE id=?")) {
                                upd.setInt(1, quantity);
                                upd.setLong(2, productId);
                                upd.executeUpdate();
                            }
                        }
                    } else {
                        if (hasVariant) {
                            try (PreparedStatement upd = c.prepareStatement(
                                    "UPDATE product_variants SET stock_quantity = stock_quantity - ? WHERE id=? AND product_id=? AND stock_quantity >= ?")) {
                                upd.setInt(1, quantity);
                                upd.setLong(2, variantIdValue);
                                upd.setLong(3, productId);
                                upd.setInt(4, quantity);
                                if (upd.executeUpdate() != 1) {
                                    throw new IllegalArgumentException(
                                            "Stok varian untuk \"" + productName + "\" tidak mencukupi untuk mengaktifkan kembali pesanan.");
                                }
                            }
                        } else {
                            try (PreparedStatement upd = c.prepareStatement(
                                    "UPDATE products SET stock_quantity = stock_quantity - ? WHERE id=? AND stock_quantity >= ?")) {
                                upd.setInt(1, quantity);
                                upd.setLong(2, productId);
                                upd.setInt(3, quantity);
                                if (upd.executeUpdate() != 1) {
                                    throw new IllegalArgumentException(
                                            "Stok produk \"" + productName + "\" tidak mencukupi untuk mengaktifkan kembali pesanan.");
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private String saveImage(Part part) throws IOException {
        if (part.getSize() > 5L * 1024 * 1024) {
            throw new IllegalArgumentException("Ukuran gambar maksimal 5 MB.");
        }
        byte[] bytes;
        try (InputStream in = part.getInputStream()) {
            bytes = in.readAllBytes();
        }
        String extension;
        if (bytes.length >= 8 && (bytes[0] & 255) == 137 && bytes[1] == 80 && bytes[2] == 78 && bytes[3] == 71
                && bytes[4] == 13 && bytes[5] == 10 && bytes[6] == 26 && bytes[7] == 10) {
            extension = ".png";
        } else if (bytes.length >= 3 && (bytes[0] & 255) == 255 && (bytes[1] & 255) == 216 && (bytes[2] & 255) == 255) {
            extension = ".jpg";
        } else if (bytes.length >= 12 && bytes[0] == 'R' && bytes[1] == 'I' && bytes[2] == 'F' && bytes[3] == 'F'
                && bytes[8] == 'W' && bytes[9] == 'E' && bytes[10] == 'B' && bytes[11] == 'P') {
            extension = ".webp";
        } else {
            throw new IllegalArgumentException("Format gambar tidak didukung. Gunakan file PNG, JPG, atau WebP.");
        }
        Path folder = UploadStorageHelper.resolveWritableSubdir(
                "products", getServletContext(), "/uploads/products");
        String filename = UUID.randomUUID() + extension;
        Files.write(folder.resolve(filename), bytes);
        return "uploads/products/" + filename;
    }

    private void deleteImage(String relativePath) {
        if (relativePath == null) return;
        String normalized = relativePath.startsWith("/") ? relativePath.substring(1) : relativePath;
        if (!normalized.matches("uploads/products/[a-f0-9-]+\\.(png|jpg|webp)")) return;
        String filename = normalized.substring("uploads/products/".length());
        try {
            Path persistentDir = UploadStorageHelper.resolvePersistentSubdir("products");
            Path persistentFile = persistentDir.resolve(filename).normalize();
            if (persistentFile.startsWith(persistentDir)) {
                Files.deleteIfExists(persistentFile);
            }
            Path legacyDir = UploadStorageHelper.resolveLegacySubdir(getServletContext(), "/uploads/products");
            if (legacyDir != null) {
                Path legacyFile = legacyDir.resolve(filename).normalize();
                if (legacyFile.startsWith(legacyDir)) {
                    Files.deleteIfExists(legacyFile);
                }
            }
        } catch (IOException e) {
            getServletContext().log("Gagal membersihkan gambar upload", e);
        }
    }
}
