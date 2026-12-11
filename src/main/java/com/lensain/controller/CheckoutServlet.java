package com.lensain.controller;

import com.lensain.model.CartItem;
import com.lensain.model.Product;
import com.lensain.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {

    private static class StockValidationException extends Exception {
        StockValidationException(String message) {
            super(message);
        }
    }

    private record PreparedOrderItem(
            long productId,
            Long variantId,
            String productName,
            String sku,
            String variantSnapshot,
            BigDecimal unitPrice,
            int quantity,
            BigDecimal lineTotal
    ) {}

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Map<String, CartItem> cart =
                (Map<String, CartItem>) session.getAttribute("cart");

        if (cart == null || cart.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }

        long userId;
        try {
            userId = ((Number) session.getAttribute("userId")).longValue();
        } catch (ClassCastException e) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        List<Map<String, Object>> savedAddresses = new ArrayList<>();
        String defaultName = "";
        String defaultPhone = "";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT full_name, phone FROM users WHERE id = ? LIMIT 1")) {
                ps.setLong(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        defaultName = nullToEmpty(rs.getString("full_name"));
                        defaultPhone = nullToEmpty(rs.getString("phone"));
                    }
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT id, recipient_name, phone, address_line, district, city, province, postal_code "
                    + "FROM addresses WHERE user_id = ? ORDER BY created_at DESC LIMIT 10")) {
                ps.setLong(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> addr = new HashMap<>();
                        addr.put("id", rs.getLong("id"));
                        addr.put("recipient_name", nullToEmpty(rs.getString("recipient_name")));
                        addr.put("phone", nullToEmpty(rs.getString("phone")));
                        addr.put("address_line", nullToEmpty(rs.getString("address_line")));
                        addr.put("district", nullToEmpty(rs.getString("district")));
                        addr.put("city", nullToEmpty(rs.getString("city")));
                        addr.put("province", nullToEmpty(rs.getString("province")));
                        addr.put("postal_code", nullToEmpty(rs.getString("postal_code")));
                        savedAddresses.add(addr);
                    }
                }
            }
        } catch (SQLException e) {
            getServletContext().log("Gagal memuat alamat tersimpan untuk checkout.", e);
        }

        request.setAttribute("savedAddresses", savedAddresses);
        request.setAttribute("defaultName", defaultName);
        request.setAttribute("defaultPhone", defaultPhone);

        request.getRequestDispatcher("/WEB-INF/views/checkout.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Map<String, CartItem> cart =
                (Map<String, CartItem>) session.getAttribute("cart");

        if (cart == null || cart.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }

        long userId;
        try {
            userId = ((Number) session.getAttribute("userId")).longValue();
        } catch (ClassCastException e) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String recipientName = value(request, "customerName");
        String recipientPhone = value(request, "customerPhone");
        String addressLine = value(request, "shippingAddress");
        String district = value(request, "shippingDistrict");
        String city = value(request, "shippingCity");
        String province = value(request, "shippingProvince");
        String postalCode = value(request, "shippingPostalCode");
        String shippingMethod = value(request, "shippingMethod");
        String paymentMethod = value(request, "paymentMethod");
        String customerNote = value(request, "customerNote");
        String savedAddressIdParam = value(request, "savedAddressId");

        if (isBlank(recipientName)
                || isBlank(recipientPhone)
                || isBlank(addressLine)
                || isBlank(city)
                || isBlank(province)
                || isBlank(postalCode)
                || isBlank(shippingMethod)
                || isBlank(paymentMethod)) {

            setMessage(session, "Semua informasi pengiriman wajib diisi.");
            redirectCheckout(request, response);
            return;
        }

        if (!"REGULAR".equals(shippingMethod)
                || !("TRANSFER_BANK".equals(paymentMethod) || "COD".equals(paymentMethod))) {
            setMessage(session, "Metode pengiriman atau pembayaran tidak valid.");
            redirectCheckout(request, response);
            return;
        }

        if (recipientName.length() > 120
                || recipientPhone.length() > 30
                || addressLine.length() > 255
                || district.length() > 100
                || city.length() > 100
                || province.length() > 100
                || postalCode.length() > 15
                || shippingMethod.length() > 80
                || paymentMethod.length() > 60
                || customerNote.length() > 500) {

            setMessage(session, "Ada informasi yang melebihi batas karakter.");
            redirectCheckout(request, response);
            return;
        }

        for (CartItem item : cart.values()) {
            if (item == null || item.getProduct() == null || item.getQuantity() <= 0) {
                setMessage(session, "Data produk dalam keranjang tidak valid.");
                redirectCheckout(request, response);
                return;
            }
        }

        String orderNumber = "LSN-"
                + UUID.randomUUID()
                        .toString()
                        .replace("-", "")
                        .substring(0, 12)
                        .toUpperCase();

        String fullShippingAddress =
                addressLine
                + (isBlank(district) ? "" : ", " + district)
                + ", " + city
                + ", " + province
                + ", " + postalCode;

        String addressSql = """
            INSERT INTO addresses (
                user_id, recipient_name, phone, address_line,
                district, city, province, postal_code
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """;

        String orderSql = """
            INSERT INTO orders (
                order_number, user_id, address_id, recipient_name,
                recipient_phone, shipping_address, shipping_method,
                payment_method, subtotal, discount_amount,
                shipping_cost, grand_total, order_status,
                payment_status, customer_note
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,
                    'PENDING_PAYMENT', 'UNPAID', ?)
            """;

        String itemSql = """
            INSERT INTO order_items (
                order_id, product_id, variant_id, product_name,
                sku_snapshot, variant_snapshot, unit_price,
                quantity, line_total
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """;

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            try {
                // 1. Validasi stok & harga terbaru dari database, lalu kurangi stok secara atomik
                List<PreparedOrderItem> preparedItems = new ArrayList<>();
                BigDecimal subtotal = BigDecimal.ZERO;

                for (CartItem item : cart.values()) {
                    Product product = item.getProduct();
                    long productId = product.getId();
                    int quantity = item.getQuantity();

                    if (item.getVariant() != null) {
                        long variantId = item.getVariant().getId();
                        String dbName;
                        String dbSku;
                        BigDecimal unitPrice;
                        String variantSnapshot;

                        String variantQuery = """
                            SELECT p.name, p.sku, p.price,
                                   v.color_name, v.size_label, v.lens_option, v.additional_price
                            FROM products p
                            JOIN product_variants v ON v.product_id = p.id
                            WHERE p.id = ? AND p.is_active = 1
                              AND v.id = ? AND v.is_active = 1
                            FOR UPDATE
                            """;

                        try (PreparedStatement ps = conn.prepareStatement(variantQuery)) {
                            ps.setLong(1, productId);
                            ps.setLong(2, variantId);
                            try (ResultSet rs = ps.executeQuery()) {
                                if (!rs.next()) {
                                    throw new StockValidationException(
                                            "Varian produk " + product.getName() + " sudah tidak tersedia.");
                                }
                                dbName = rs.getString("name");
                                dbSku = rs.getString("sku");
                                BigDecimal basePrice = rs.getBigDecimal("price");
                                BigDecimal addPrice = rs.getBigDecimal("additional_price");
                                unitPrice = (basePrice == null ? BigDecimal.ZERO : basePrice)
                                        .add(addPrice == null ? BigDecimal.ZERO : addPrice);
                                variantSnapshot = buildVariantSnapshot(
                                        rs.getString("color_name"),
                                        rs.getString("size_label"),
                                        rs.getString("lens_option"));
                            }
                        }

                        if (isBlank(dbSku)) {
                            throw new SQLException("SKU produk " + dbName + " kosong.");
                        }

                        try (PreparedStatement deductPs = conn.prepareStatement(
                                "UPDATE product_variants SET stock_quantity = stock_quantity - ? "
                                + "WHERE id = ? AND product_id = ? AND is_active = 1 AND stock_quantity >= ?")) {
                            deductPs.setInt(1, quantity);
                            deductPs.setLong(2, variantId);
                            deductPs.setLong(3, productId);
                            deductPs.setInt(4, quantity);
                            if (deductPs.executeUpdate() != 1) {
                                throw new StockValidationException(
                                        "Stok varian untuk " + dbName + " tidak mencukupi. Silakan perbarui keranjang Anda.");
                            }
                        }

                        BigDecimal lineTotal = unitPrice.multiply(BigDecimal.valueOf(quantity));
                        subtotal = subtotal.add(lineTotal);
                        preparedItems.add(new PreparedOrderItem(
                                productId, variantId, dbName, dbSku,
                                variantSnapshot, unitPrice, quantity, lineTotal));
                    } else {
                        String dbName;
                        String dbSku;
                        BigDecimal unitPrice;

                        String prodQuery = """
                            SELECT name, sku, price
                            FROM products
                            WHERE id = ? AND is_active = 1
                            FOR UPDATE
                            """;

                        try (PreparedStatement ps = conn.prepareStatement(prodQuery)) {
                            ps.setLong(1, productId);
                            try (ResultSet rs = ps.executeQuery()) {
                                if (!rs.next()) {
                                    throw new StockValidationException(
                                            "Produk " + product.getName() + " sudah tidak tersedia.");
                                }
                                dbName = rs.getString("name");
                                dbSku = rs.getString("sku");
                                unitPrice = rs.getBigDecimal("price");
                                if (unitPrice == null) unitPrice = BigDecimal.ZERO;
                            }
                        }

                        if (isBlank(dbSku)) {
                            throw new SQLException("SKU produk " + dbName + " kosong.");
                        }

                        try (PreparedStatement deductPs = conn.prepareStatement(
                                "UPDATE products SET stock_quantity = stock_quantity - ? "
                                + "WHERE id = ? AND is_active = 1 AND stock_quantity >= ?")) {
                            deductPs.setInt(1, quantity);
                            deductPs.setLong(2, productId);
                            deductPs.setInt(3, quantity);
                            if (deductPs.executeUpdate() != 1) {
                                throw new StockValidationException(
                                        "Stok produk " + dbName + " tidak mencukupi. Silakan perbarui keranjang Anda.");
                            }
                        }

                        BigDecimal lineTotal = unitPrice.multiply(BigDecimal.valueOf(quantity));
                        subtotal = subtotal.add(lineTotal);
                        preparedItems.add(new PreparedOrderItem(
                                productId, null, dbName, dbSku,
                                null, unitPrice, quantity, lineTotal));
                    }
                }

                BigDecimal discountAmount = BigDecimal.ZERO;
                BigDecimal shippingCost = BigDecimal.ZERO;
                BigDecimal grandTotal = subtotal.subtract(discountAmount).add(shippingCost);

                // 2. Gunakan alamat tersimpan jika persis sama, atau simpan alamat baru
                Long matchedAddressId = findMatchingSavedAddress(
                        conn, userId, savedAddressIdParam,
                        recipientName, recipientPhone, addressLine,
                        district, city, province, postalCode);

                long addressId;
                if (matchedAddressId != null) {
                    addressId = matchedAddressId;
                } else {
                    try (PreparedStatement ps = conn.prepareStatement(
                            addressSql, Statement.RETURN_GENERATED_KEYS)) {

                        ps.setLong(1, userId);
                        ps.setString(2, recipientName);
                        ps.setString(3, recipientPhone);
                        ps.setString(4, addressLine);

                        if (isBlank(district)) {
                            ps.setNull(5, Types.VARCHAR);
                        } else {
                            ps.setString(5, district);
                        }

                        ps.setString(6, city);
                        ps.setString(7, province);
                        ps.setString(8, postalCode);

                        ps.executeUpdate();

                        try (ResultSet keys = ps.getGeneratedKeys()) {
                            if (!keys.next()) {
                                throw new SQLException("ID alamat gagal dibuat.");
                            }
                            addressId = keys.getLong(1);
                        }
                    }
                }

                // 3. Simpan pesanan
                long orderId;
                try (PreparedStatement ps = conn.prepareStatement(
                        orderSql, Statement.RETURN_GENERATED_KEYS)) {

                    ps.setString(1, orderNumber);
                    ps.setLong(2, userId);
                    ps.setLong(3, addressId);
                    ps.setString(4, recipientName);
                    ps.setString(5, recipientPhone);
                    ps.setString(6, fullShippingAddress);
                    ps.setString(7, shippingMethod);
                    ps.setString(8, paymentMethod);
                    ps.setBigDecimal(9, subtotal);
                    ps.setBigDecimal(10, discountAmount);
                    ps.setBigDecimal(11, shippingCost);
                    ps.setBigDecimal(12, grandTotal);

                    if (isBlank(customerNote)) {
                        ps.setNull(13, Types.VARCHAR);
                    } else {
                        ps.setString(13, customerNote);
                    }

                    ps.executeUpdate();

                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (!keys.next()) {
                            throw new SQLException("ID pesanan gagal dibuat.");
                        }
                        orderId = keys.getLong(1);
                    }
                }

                // 4. Simpan detail item pesanan
                try (PreparedStatement ps = conn.prepareStatement(itemSql)) {
                    for (PreparedOrderItem item : preparedItems) {
                        ps.setLong(1, orderId);
                        ps.setLong(2, item.productId());

                        if (item.variantId() != null) {
                            ps.setLong(3, item.variantId());
                        } else {
                            ps.setNull(3, Types.BIGINT);
                        }

                        ps.setString(4, item.productName());
                        ps.setString(5, item.sku());

                        if (isBlank(item.variantSnapshot())) {
                            ps.setNull(6, Types.VARCHAR);
                        } else {
                            ps.setString(6, item.variantSnapshot());
                        }

                        ps.setBigDecimal(7, item.unitPrice());
                        ps.setInt(8, item.quantity());
                        ps.setBigDecimal(9, item.lineTotal());
                        ps.addBatch();
                    }
                    ps.executeBatch();
                }

                // 5. Commit transaksi
                conn.commit();

                session.removeAttribute("cart");
                session.setAttribute("lastOrderNumber", orderNumber);

                response.sendRedirect(request.getContextPath() + "/order-success");

            } catch (StockValidationException e) {
                rollbackQuietly(conn, e);
                setMessage(session, e.getMessage());
                redirectCheckout(request, response);
            } catch (SQLException | RuntimeException e) {
                rollbackQuietly(conn, e);
                throw e;
            } finally {
                try {
                    conn.setAutoCommit(true);
                } catch (SQLException e) {
                    getServletContext().log("Gagal mengembalikan auto commit.", e);
                }
            }

        } catch (SQLException e) {
            getServletContext().log("Checkout gagal menyimpan pesanan.", e);
            setMessage(session, "Pesanan gagal diproses karena gangguan database. Silakan coba lagi.");
            redirectCheckout(request, response);
        } catch (RuntimeException e) {
            getServletContext().log("Terjadi kesalahan pada data checkout.", e);
            setMessage(session, "Terjadi kesalahan saat memproses keranjang.");
            redirectCheckout(request, response);
        }
    }

    private Long findMatchingSavedAddress(
            Connection conn,
            long userId,
            String savedAddressIdParam,
            String recipientName,
            String recipientPhone,
            String addressLine,
            String district,
            String city,
            String province,
            String postalCode
    ) throws SQLException {
        if (isBlank(savedAddressIdParam)) return null;
        long candidateId;
        try {
            candidateId = Long.parseLong(savedAddressIdParam);
            if (candidateId < 1) return null;
        } catch (NumberFormatException e) {
            return null;
        }

        String sql = "SELECT id, recipient_name, phone, address_line, district, city, province, postal_code "
                + "FROM addresses WHERE id = ? AND user_id = ? LIMIT 1";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, candidateId);
            ps.setLong(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()
                        && Objects.equals(nullToEmpty(rs.getString("recipient_name")).trim(), recipientName)
                        && Objects.equals(nullToEmpty(rs.getString("phone")).trim(), recipientPhone)
                        && Objects.equals(nullToEmpty(rs.getString("address_line")).trim(), addressLine)
                        && Objects.equals(nullToEmpty(rs.getString("district")).trim(), district)
                        && Objects.equals(nullToEmpty(rs.getString("city")).trim(), city)
                        && Objects.equals(nullToEmpty(rs.getString("province")).trim(), province)
                        && Objects.equals(nullToEmpty(rs.getString("postal_code")).trim(), postalCode)) {
                    return rs.getLong("id");
                }
            }
        }
        return null;
    }

    private String buildVariantSnapshot(String color, String size, String lens) {
        StringBuilder sb = new StringBuilder();
        if (!isBlank(color)) sb.append(color.trim());
        if (!isBlank(size)) {
            if (!sb.isEmpty()) sb.append(" · ");
            sb.append(size.trim());
        }
        if (!isBlank(lens)) {
            if (!sb.isEmpty()) sb.append(" · ");
            sb.append(lens.trim());
        }
        return sb.isEmpty() ? null : sb.toString();
    }

    private void rollbackQuietly(Connection conn, Exception cause) {
        try {
            conn.rollback();
        } catch (SQLException rollbackError) {
            cause.addSuppressed(rollbackError);
        }
    }

    private String value(HttpServletRequest request, String parameter) {
        String result = request.getParameter(parameter);
        return result == null ? "" : result.trim();
    }

    private String nullToEmpty(String value) {
        return value == null ? "" : value;
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    private void setMessage(HttpSession session, String message) {
        session.setAttribute("checkoutMessage", message);
    }

    private void redirectCheckout(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws IOException {
        response.sendRedirect(request.getContextPath() + "/checkout");
    }
}
