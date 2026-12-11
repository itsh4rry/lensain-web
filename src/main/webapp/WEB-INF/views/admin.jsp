<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%!
    private String esc(Object v) {
        if (v == null) return "";
        return v.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private String formatRupiah(Object value) {
        if (value == null) return "Rp 0";
        BigDecimal bd;
        if (value instanceof BigDecimal) {
            bd = (BigDecimal) value;
        } else {
            try {
                bd = new BigDecimal(value.toString());
            } catch (NumberFormatException e) {
                return "Rp " + esc(value);
            }
        }
        NumberFormat nf = NumberFormat.getNumberInstance(new Locale("id", "ID"));
        nf.setMaximumFractionDigits(0);
        return "Rp " + nf.format(bd);
    }

    private String formatDate(Object value) {
        if (value == null) return "-";
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd MMM yyyy HH:mm", new Locale("id", "ID"));
        if (value instanceof Timestamp) {
            return ((Timestamp) value).toLocalDateTime().format(fmt);
        }
        if (value instanceof java.time.LocalDateTime) {
            return ((java.time.LocalDateTime) value).format(fmt);
        }
        return value.toString();
    }
%>
<%
    String ctx = request.getContextPath();
    List<Map<String, Object>> products = (List<Map<String, Object>>) request.getAttribute("products");
    List<Map<String, Object>> orders = (List<Map<String, Object>>) request.getAttribute("orders");
    Map<Long, List<Map<String, Object>>> orderItems =
            (Map<Long, List<Map<String, Object>>>) request.getAttribute("orderItems");
    List<Map<String, Object>> categories = (List<Map<String, Object>>) request.getAttribute("categories");
    if (products == null) products = Collections.emptyList();
    if (orders == null) orders = Collections.emptyList();
    if (orderItems == null) orderItems = Collections.emptyMap();
    if (categories == null) categories = Collections.emptyList();

    String adminSuccess = (String) session.getAttribute("adminSuccess");
    String adminError = (String) session.getAttribute("adminError");
    session.removeAttribute("adminSuccess");
    session.removeAttribute("adminError");

    int lowStock = 0, awaiting = 0;
    for (Map<String, Object> product : products) {
        Number sq = (Number) product.get("stock_quantity");
        if (sq != null && sq.intValue() <= 5) lowStock++;
    }
    for (Map<String, Object> order : orders) {
        if ("UNPAID".equals(order.get("payment_status"))
                || "WAITING_VERIFICATION".equals(order.get("payment_status"))
                || "PENDING_PAYMENT".equals(order.get("order_status"))) awaiting++;
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#0c0e0a">
    <title>Panel Admin | Lensa.in</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Manrope:ital,wght@0,400;0,500;0,600;0,700;0,800;1,700;1,800&display=swap" rel="stylesheet">
    <link href="<%=ctx%>/assets/css/style.css?v=mobile-full-1" rel="stylesheet">
</head>
<body class="admin-page">
<div class="admin-shell">
    <!-- SIDEBAR ADMIN -->
    <aside class="admin-sidebar">
        <a class="brand" href="<%=ctx%>/" aria-label="Lensa.in — Beranda">
            <img class="brand-mark" src="<%=ctx%>/assets/images/logolensain.png" alt="Logo Lensa.in">
            <span class="brand-word">lensa<span>.in</span><small>ADMIN CONSOLE</small></span>
        </a>

        <nav class="admin-side-group" aria-label="Menu navigasi admin">
            <p class="admin-side-label">Manajemen</p>
            <a class="admin-side-link active" href="#overview">
                <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/></svg>
                <span>Ringkasan</span>
            </a>
            <a class="admin-side-link" href="#add-product">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v8M8 12h8"/></svg>
                <span>Tambah Produk</span>
            </a>
            <a class="admin-side-link" href="#products">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2 9h6l2 2h4a5 5 0 1 1 0 8h-3a5 5 0 0 1-5-5v-4m18-1h-6l-2 2h-4a5 5 0 1 0 0 8h3a5 5 0 0 0 5-5v-4"/></svg>
                <span>Katalog &amp; Stok</span>
            </a>
            <a class="admin-side-link" href="#orders">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 4h14v17l-7-4-7 4zM9 9h6m-6 4h6"/></svg>
                <span>Pesanan Pelanggan</span>
            </a>
        </nav>

        <div class="admin-side-bottom">
            <div class="admin-side-tip">
                Kelola produk, harga, foto katalog, ketersediaan stok, status pesanan, dan konfirmasi pembayaran Lensa.in secara terpusat.
            </div>
            <a class="admin-side-link" href="<%=ctx%>/account">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m15 18-6-6 6-6"/></svg>
                <span>Kembali ke Akun</span>
            </a>
        </div>
    </aside>

    <!-- KONTEN UTAMA -->
    <main class="admin-main">
        <div class="admin-topbar">
            <nav class="breadcrumb-trail" aria-label="Breadcrumb">
                <a href="<%=ctx%>/">Lensa.in</a>
                <span>/</span>
                <a href="<%=ctx%>/account">Akun</a>
                <span>/</span>
                <strong>Panel Admin</strong>
            </nav>
            <div style="display:flex;align-items:center;gap:10px">
                <span class="status-pill"><i></i> ADMINISTRATOR</span>
                <a class="button button-outline button-small" href="<%=ctx%>/products">Lihat Toko ↗</a>
            </div>
        </div>

        <% if (adminSuccess != null && !adminSuccess.isBlank()) { %>
            <div class="auth-alert success" role="status" style="margin-bottom:20px">
                <span>✓</span>
                <span><%=esc(adminSuccess)%></span>
            </div>
        <% } %>

        <% if (adminError != null && !adminError.isBlank()) { %>
            <div class="auth-alert error" role="alert" style="margin-bottom:20px">
                <span>!</span>
                <span><%=esc(adminError)%></span>
            </div>
        <% } %>

        <!-- RINGKASAN STATISTIK -->
        <section id="overview">
            <section class="catalog-hero" style="margin-bottom:24px">
                <div class="catalog-hero-copy">
                    <p class="eyebrow"><span></span> PUSAT KENDALI LENSA.IN</p>
                    <h1>Panel <em>Administrator.</em></h1>
                    <p class="catalog-subtitle">Pantau performa inventaris eyewear, edit katalog, perbarui stok, serta kelola status pesanan dan pembayaran pelanggan.</p>
                </div>
            </section>

            <div class="admin-stats">
                <article class="admin-stat-card">
                    <div>
                        <small>Total Produk Katalog</small>
                        <strong><%=products.size()%></strong>
                    </div>
                    <span class="admin-stat-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24"><path d="M12 3l9 4.5v9L12 21l-9-4.5v-9L12 3z"/><path d="M12 12l9-4.5M12 12v9M12 12L3 7.5"/></svg>
                    </span>
                </article>

                <article class="admin-stat-card">
                    <div>
                        <small>Stok Menipis (≤ 5 Unit)</small>
                        <strong class="neon"><%=lowStock%></strong>
                    </div>
                    <span class="admin-stat-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
                    </span>
                </article>

                <article class="admin-stat-card">
                    <div>
                        <small>Menunggu Pembayaran</small>
                        <strong><%=awaiting%></strong>
                    </div>
                    <span class="admin-stat-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 10h18"/></svg>
                    </span>
                </article>
            </div>
        </section>

        <!-- FORM TAMBAH PRODUK BARU -->
        <section id="add-product" class="admin-section">
            <div class="section-heading">
                <div>
                    <span class="section-kicker">KATALOG BARU</span>
                    <h2>Tambah Produk Eyewear</h2>
                </div>
                <span class="account-count">Unggah foto &amp; spesifikasi</span>
            </div>

            <div class="admin-panel">
                <form method="post" action="<%=ctx%>/admin" enctype="multipart/form-data" class="admin-form-grid">
                    <input type="hidden" name="action" value="product">

                    <div class="col-span-4">
                        <label class="field-label">Kategori Produk <span>*</span></label>
                        <select class="dark-select" name="categoryId" required>
                            <option value="">Pilih kategori</option>
                            <% for (Map<String, Object> category : categories) { %>
                                <option value="<%=category.get("id")%>"><%=esc(category.get("name"))%></option>
                            <% } %>
                        </select>
                    </div>

                    <div class="col-span-3">
                        <label class="field-label">Kode SKU <span>*</span></label>
                        <input class="dark-input" name="sku" maxlength="64" placeholder="LN-CLASSIC-01" required>
                    </div>

                    <div class="col-span-5">
                        <label class="field-label">Nama Produk <span>*</span></label>
                        <input class="dark-input" name="name" maxlength="180" placeholder="Astra Classic Black" required>
                    </div>

                    <div class="col-span-12">
                        <label class="field-label">Deskripsi Produk</label>
                        <textarea class="dark-textarea" name="description" maxlength="5000" rows="3" placeholder="Jelaskan bahan, kenyamanan, dan keunggulan produk..."></textarea>
                    </div>

                    <div class="col-span-3">
                        <label class="field-label">Bentuk Frame</label>
                        <input class="dark-input" name="frameShape" maxlength="60" placeholder="Round / Square">
                    </div>

                    <div class="col-span-3">
                        <label class="field-label">Bahan Frame</label>
                        <input class="dark-input" name="frameMaterial" maxlength="80" placeholder="Acetate / Titanium">
                    </div>

                    <div class="col-span-3">
                        <label class="field-label">Warna Frame</label>
                        <input class="dark-input" name="frameColor" maxlength="60" placeholder="Hitam / Gold">
                    </div>

                    <div class="col-span-3">
                        <label class="field-label">Jenis Lensa</label>
                        <input class="dark-input" name="lensType" maxlength="80" placeholder="Blue Light / Photochromic">
                    </div>

                    <div class="col-span-3">
                        <label class="field-label">Harga Jual (Rp) <span>*</span></label>
                        <input class="dark-input" type="number" name="price" min="0" step="0.01" placeholder="350000" required>
                    </div>

                    <div class="col-span-3">
                        <label class="field-label">Harga Coret / Pembanding</label>
                        <input class="dark-input" type="number" name="compareAtPrice" min="0" step="0.01" placeholder="Opsional">
                    </div>

                    <div class="col-span-3">
                        <label class="field-label">Jumlah Stok Awal <span>*</span></label>
                        <input class="dark-input" type="number" name="stock" min="0" max="100000" value="0" required>
                    </div>

                    <div class="col-span-3">
                        <div class="admin-check-wrap">
                            <input type="checkbox" name="featured" value="true" id="featured">
                            <label for="featured">Tandai Produk Unggulan</label>
                        </div>
                    </div>

                    <div class="col-span-7">
                        <label class="field-label">Foto Produk (PNG/JPG/WebP, maks. 5 MB)</label>
                        <div class="admin-upload-box">
                            <input class="admin-file-input" type="file" id="imageFile" name="imageFile" accept="image/png,image/jpeg,image/webp">
                            <div class="field-hint">Pilih foto dari perangkat. Gambar akan ditambahkan ke katalog setelah produk disimpan.</div>
                            <img id="imagePreview" class="admin-upload-preview" alt="Pratinjau foto produk">
                        </div>
                    </div>

                    <div class="col-span-5">
                        <label class="field-label">Teks Alternatif Foto (Alt Text)</label>
                        <input class="dark-input" name="imageAlt" maxlength="180" placeholder="Contoh: Kacamata frame hitam Astra Classic">
                        <div class="field-hint">Membantu aksesibilitas dan menjelaskan gambar produk pada katalog.</div>
                    </div>

                    <div class="col-span-12" style="display:flex;justify-content:flex-end;margin-top:6px">
                        <button class="button button-neon" type="submit" style="cursor:pointer">
                            Simpan Produk Baru <span>→</span>
                        </button>
                    </div>
                </form>
            </div>
        </section>

        <!-- TABEL PRODUK & PERSEDIAAN -->
        <section id="products" class="admin-section">
            <div class="section-heading">
                <div>
                    <span class="section-kicker">INVENTARIS</span>
                    <h2>Produk, Harga, Foto &amp; Persediaan</h2>
                </div>
                <input type="search"
                       id="adminProductSearch"
                       class="dark-input"
                       style="max-width:260px;padding:9px 14px;font-size:.76rem"
                       placeholder="Cari nama atau SKU produk...">
            </div>

            <div class="admin-panel table-panel">
                <div class="admin-table-wrap">
                    <table class="admin-table" id="adminProductsTable">
                        <thead>
                            <tr>
                                <th>Produk &amp; Harga</th>
                                <th>SKU &amp; Status</th>
                                <th>Stok</th>
                                <th>Ubah Stok</th>
                                <th>Ganti Foto Utama</th>
                                <th>Aksi</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> x : products) {
                                String raw = (String) x.get("image_path");
                                String photo = raw == null ? null : (raw.startsWith("http://") || raw.startsWith("https://")
                                        ? raw
                                        : ctx + "/" + (raw.startsWith("/") ? raw.substring(1) : raw));
                                boolean active = Boolean.TRUE.equals(x.get("is_active"));
                                boolean isFeatured = Boolean.TRUE.equals(x.get("is_featured"));
                                int stockQty = ((Number) x.get("stock_quantity")).intValue();
                            %>
                            <tr data-search="<%=esc(String.valueOf(x.get("name")).toLowerCase() + " " + String.valueOf(x.get("sku")).toLowerCase())%>">
                                <td>
                                    <div class="admin-prod-cell">
                                        <% if (photo != null) { %>
                                            <img class="admin-prod-thumb" src="<%=esc(photo)%>" alt="">
                                        <% } else { %>
                                            <div class="admin-prod-thumb">👓</div>
                                        <% } %>
                                        <div>
                                            <strong><%=esc(x.get("name"))%></strong>
                                            <div style="color:var(--neon);font-size:.75rem;font-weight:700;margin-top:3px"><%=formatRupiah(x.get("price"))%></div>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div style="margin-bottom:5px;color:#aeb3a4;font-size:.73rem;font-weight:700"><%=esc(x.get("sku"))%></div>
                                    <span class="admin-badge-pill <%=active ? "ok" : "warn"%>">
                                        <%=active ? "AKTIF" : "DIARSIPKAN"%>
                                    </span>
                                </td>
                                <td>
                                    <span class="admin-badge-pill <%=stockQty <= 5 ? "warn" : "muted"%>">
                                        <%=stockQty%> unit
                                    </span>
                                </td>
                                <td>
                                    <form class="admin-inline-form" method="post" action="<%=ctx%>/admin">
                                        <input type="hidden" name="action" value="stock">
                                        <input type="hidden" name="id" value="<%=x.get("id")%>">
                                        <input class="dark-input"
                                               style="width:82px"
                                               type="number"
                                               min="0"
                                               max="100000"
                                               name="stock"
                                               value="<%=stockQty%>"
                                               required
                                               aria-label="Stok baru untuk <%=esc(x.get("name"))%>">
                                        <button type="submit" class="admin-btn-sm">Simpan</button>
                                    </form>
                                </td>
                                <td>
                                    <form class="admin-inline-form" method="post" action="<%=ctx%>/admin" enctype="multipart/form-data">
                                        <input type="hidden" name="action" value="image">
                                        <input type="hidden" name="id" value="<%=x.get("id")%>">
                                        <input class="admin-file-input"
                                               type="file"
                                               name="imageFile"
                                               accept="image/png,image/jpeg,image/webp"
                                               required
                                               aria-label="Foto baru untuk <%=esc(x.get("name"))%>">
                                        <button type="submit" class="admin-btn-sm">Unggah</button>
                                    </form>
                                </td>
                                <td>
                                    <div style="display:flex;gap:6px;align-items:center;flex-wrap:wrap">
                                        <button type="button"
                                                class="admin-btn-sm"
                                                data-edit-product
                                                data-id="<%=esc(x.get("id"))%>"
                                                data-category-id="<%=esc(x.get("category_id"))%>"
                                                data-sku="<%=esc(x.get("sku"))%>"
                                                data-name="<%=esc(x.get("name"))%>"
                                                data-description="<%=esc(x.get("description"))%>"
                                                data-shape="<%=esc(x.get("frame_shape"))%>"
                                                data-material="<%=esc(x.get("frame_material"))%>"
                                                data-color="<%=esc(x.get("frame_color"))%>"
                                                data-lens="<%=esc(x.get("lens_type"))%>"
                                                data-price="<%=esc(x.get("price"))%>"
                                                data-compare="<%=esc(x.get("compare_at_price"))%>"
                                                data-stock="<%=stockQty%>"
                                                data-featured="<%=isFeatured ? "true" : "false"%>">
                                            Edit
                                        </button>
                                        <form method="post"
                                              action="<%=ctx%>/admin"
                                              onsubmit="return confirm('<%=active ? "Arsipkan produk ini dari katalog?" : "Aktifkan kembali produk ini?"%>')">
                                            <input type="hidden" name="action" value="<%=active ? "archive" : "activate"%>">
                                            <input type="hidden" name="id" value="<%=x.get("id")%>">
                                            <button type="submit" class="<%=active ? "admin-btn-danger" : "admin-btn-sm"%>">
                                                <%=active ? "Arsipkan" : "Aktifkan"%>
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </section>

        <!-- TABEL PESANAN PELANGGAN -->
        <section id="orders" class="admin-section">
            <div class="section-heading">
                <div>
                    <span class="section-kicker">TRANSAKSI</span>
                    <h2>Pesanan Pelanggan</h2>
                </div>
                <span class="account-count"><%=orders.size()%> pesanan terbaru</span>
            </div>

            <div class="admin-panel table-panel">
                <div class="admin-table-wrap">
                    <table class="admin-table">
                        <thead>
                            <tr>
                                <th>Nomor &amp; Waktu</th>
                                <th>Pelanggan &amp; Alamat</th>
                                <th>Item &amp; Total</th>
                                <th>Bukti Bayar</th>
                                <th>Status Saat Ini</th>
                                <th>Perbarui Status &amp; Pembayaran</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (orders.isEmpty()) { %>
                                <tr>
                                    <td colspan="6" style="text-align:center;color:#989e8e;padding:28px">Belum ada pesanan masuk.</td>
                                </tr>
                            <% } else {
                                for (Map<String, Object> x : orders) {
                                    long oid = ((Number) x.get("id")).longValue();
                                    String orderStatus = String.valueOf(x.get("order_status"));
                                    String paymentStatus = String.valueOf(x.get("payment_status"));
                                    String payMethod = String.valueOf(x.get("payment_method") == null ? "-" : x.get("payment_method"));
                                    String proofPath = x.get("payment_proof_path") == null ? "" : String.valueOf(x.get("payment_proof_path"));
                                    Object proofUploadedAt = x.get("payment_proof_uploaded_at");
                                    boolean hasProof = !proofPath.isBlank();
                                    boolean isPending = "PENDING_PAYMENT".equals(orderStatus);
                                    String payBadgeClass = "PAID".equals(paymentStatus) ? "ok"
                                            : ("WAITING_VERIFICATION".equals(paymentStatus) ? "info"
                                            : ("UNPAID".equals(paymentStatus) ? "warn" : "muted"));
                                    String payBadgeText = "WAITING_VERIFICATION".equals(paymentStatus) ? "MENUNGGU VERIFIKASI" : paymentStatus;
                                    List<Map<String, Object>> items = orderItems.getOrDefault(oid, Collections.emptyList());
                            %>
                            <tr>
                                <td>
                                    <strong><%=esc(x.get("order_number"))%></strong>
                                    <div style="color:#989e8e;font-size:.7rem;margin-top:4px"><%=esc(formatDate(x.get("created_at")))%></div>
                                    <div style="color:#aeb3a4;font-size:.68rem;margin-top:2px"><%=esc(payMethod.replace("_", " "))%></div>
                                </td>
                                <td style="max-width:240px">
                                    <strong><%=esc(x.get("recipient_name"))%></strong>
                                    <div style="color:#aeb3a4;font-size:.73rem"><%=esc(x.get("recipient_phone"))%></div>
                                    <div style="color:#8f9585;font-size:.7rem;margin-top:3px;line-height:1.4"><%=esc(x.get("shipping_address"))%></div>
                                </td>
                                <td>
                                    <div style="color:var(--neon);font-weight:800;margin-bottom:4px"><%=formatRupiah(x.get("grand_total"))%></div>
                                    <% for (Map<String, Object> it : items) { %>
                                        <div style="font-size:.71rem;color:#c9cec0">
                                            • <%=esc(it.get("product_name"))%> × <%=esc(it.get("quantity"))%>
                                        </div>
                                    <% } %>
                                </td>
                                <td>
                                    <% if (hasProof) { %>
                                        <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap">
                                            <img class="proof-thumb"
                                                 style="width:42px;height:42px"
                                                 src="<%=ctx%>/payment-proof?orderId=<%=oid%>"
                                                 alt="Bukti <%=esc(x.get("order_number"))%>"
                                                 data-admin-proof
                                                 data-order-id="<%=oid%>"
                                                 data-order-number="<%=esc(x.get("order_number"))%>"
                                                 data-customer="<%=esc(x.get("recipient_name"))%>"
                                                 data-total="<%=esc(formatRupiah(x.get("grand_total")))%>"
                                                 data-uploaded-at="<%=esc(formatDate(proofUploadedAt))%>"
                                                 data-payment-status="<%=esc(paymentStatus)%>"
                                                 data-proof-url="<%=ctx%>/payment-proof?orderId=<%=oid%>">
                                            <button type="button"
                                                    class="admin-btn-sm"
                                                    data-admin-proof
                                                    data-order-id="<%=oid%>"
                                                    data-order-number="<%=esc(x.get("order_number"))%>"
                                                    data-customer="<%=esc(x.get("recipient_name"))%>"
                                                    data-total="<%=esc(formatRupiah(x.get("grand_total")))%>"
                                                    data-uploaded-at="<%=esc(formatDate(proofUploadedAt))%>"
                                                    data-payment-status="<%=esc(paymentStatus)%>"
                                                    data-proof-url="<%=ctx%>/payment-proof?orderId=<%=oid%>">
                                                Lihat Bukti
                                            </button>
                                        </div>
                                        <div style="color:#8f9585;font-size:.66rem;margin-top:4px"><%=esc(formatDate(proofUploadedAt))%></div>
                                    <% } else if ("COD".equals(payMethod)) { %>
                                        <span style="color:#989e8e;font-size:.72rem">Bayar di tempat (COD)</span>
                                    <% } else { %>
                                        <span style="color:#8f9585;font-size:.72rem">Belum diunggah</span>
                                    <% } %>
                                </td>
                                <td>
                                    <div style="display:flex;flex-direction:column;gap:6px;align-items:flex-start">
                                        <span class="admin-badge-pill <%=payBadgeClass%>">
                                            <%=esc(payBadgeText)%>
                                        </span>
                                        <span class="admin-badge-pill <%=isPending ? "warn" : ("CANCELLED".equals(orderStatus) ? "muted" : "ok")%>">
                                            <%=esc(orderStatus)%>
                                        </span>
                                    </div>
                                </td>
                                <td>
                                    <form class="admin-inline-form" style="flex-wrap:wrap" method="post" action="<%=ctx%>/admin">
                                        <input type="hidden" name="action" value="order">
                                        <input type="hidden" name="id" value="<%=oid%>">
                                        <select class="dark-select" style="width:155px" name="paymentStatus" aria-label="Status pembayaran untuk pesanan <%=esc(x.get("order_number"))%>">
                                            <% for (String pv : List.of("UNPAID", "WAITING_VERIFICATION", "PAID", "REFUNDED", "FAILED")) { %>
                                                <option value="<%=pv%>" <%=pv.equals(paymentStatus) ? "selected" : ""%>><%=pv%></option>
                                            <% } %>
                                        </select>
                                        <select class="dark-select" style="width:175px" name="status" aria-label="Status pesanan untuk <%=esc(x.get("order_number"))%>">
                                            <% for (String v : List.of("PENDING_PAYMENT", "PROCESSING", "SHIPPED", "COMPLETED", "CANCELLED")) { %>
                                                <option value="<%=v%>" <%=v.equals(orderStatus) ? "selected" : ""%>><%=v%></option>
                                            <% } %>
                                        </select>
                                        <button type="submit" class="admin-btn-sm">Perbarui</button>
                                    </form>
                                </td>
                            </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </section>
    </main>
</div>

<!-- MODAL EDIT PRODUK -->
<div class="admin-modal" id="editProductModal" role="dialog" aria-modal="true" aria-labelledby="editModalTitle" hidden>
    <div class="admin-modal-backdrop" id="editModalBackdrop"></div>
    <div class="admin-modal-dialog">
        <div class="admin-modal-head">
            <div>
                <span class="section-kicker">PERBARUI KATALOG</span>
                <h3 id="editModalTitle">Edit Produk</h3>
            </div>
            <button type="button" class="admin-btn-danger" id="closeEditModalBtn" aria-label="Tutup">Tutup ✕</button>
        </div>

        <form method="post" action="<%=ctx%>/admin" class="admin-form-grid" id="editProductForm">
            <input type="hidden" name="action" value="editProduct">
            <input type="hidden" name="id" id="editId">

            <div class="col-span-4">
                <label class="field-label">Kategori Produk <span>*</span></label>
                <select class="dark-select" name="categoryId" id="editCategoryId" required>
                    <% for (Map<String, Object> category : categories) { %>
                        <option value="<%=category.get("id")%>"><%=esc(category.get("name"))%></option>
                    <% } %>
                </select>
            </div>

            <div class="col-span-3">
                <label class="field-label">Kode SKU <span>*</span></label>
                <input class="dark-input" name="sku" id="editSku" maxlength="64" required>
            </div>

            <div class="col-span-5">
                <label class="field-label">Nama Produk <span>*</span></label>
                <input class="dark-input" name="name" id="editName" maxlength="180" required>
            </div>

            <div class="col-span-12">
                <label class="field-label">Deskripsi Produk</label>
                <textarea class="dark-textarea" name="description" id="editDescription" maxlength="5000" rows="3"></textarea>
            </div>

            <div class="col-span-3">
                <label class="field-label">Bentuk Frame</label>
                <input class="dark-input" name="frameShape" id="editShape" maxlength="60">
            </div>

            <div class="col-span-3">
                <label class="field-label">Bahan Frame</label>
                <input class="dark-input" name="frameMaterial" id="editMaterial" maxlength="80">
            </div>

            <div class="col-span-3">
                <label class="field-label">Warna Frame</label>
                <input class="dark-input" name="frameColor" id="editColor" maxlength="60">
            </div>

            <div class="col-span-3">
                <label class="field-label">Jenis Lensa</label>
                <input class="dark-input" name="lensType" id="editLens" maxlength="80">
            </div>

            <div class="col-span-3">
                <label class="field-label">Harga Jual (Rp) <span>*</span></label>
                <input class="dark-input" type="number" name="price" id="editPrice" min="0" step="0.01" required>
            </div>

            <div class="col-span-3">
                <label class="field-label">Harga Pembanding</label>
                <input class="dark-input" type="number" name="compareAtPrice" id="editCompare" min="0" step="0.01">
            </div>

            <div class="col-span-3">
                <label class="field-label">Stok <span>*</span></label>
                <input class="dark-input" type="number" name="stock" id="editStock" min="0" max="100000" required>
            </div>

            <div class="col-span-3">
                <div class="admin-check-wrap">
                    <input type="checkbox" name="featured" value="true" id="editFeatured">
                    <label for="editFeatured">Produk Unggulan</label>
                </div>
            </div>

            <div class="col-span-12" style="display:flex;justify-content:flex-end;gap:10px;margin-top:8px">
                <button type="button" class="button button-outline" id="cancelEditModalBtn">Batal</button>
                <button type="submit" class="button button-neon" style="cursor:pointer">Simpan Perubahan <span>→</span></button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL VERIFIKASI BUKTI PEMBAYARAN -->
<div class="admin-modal" id="adminProofModal" role="dialog" aria-modal="true" aria-labelledby="adminProofTitle" hidden>
    <div class="admin-modal-backdrop" id="adminProofBackdrop"></div>
    <div class="admin-modal-dialog" style="width:min(720px,100%)">
        <div class="admin-modal-head">
            <div>
                <span class="section-kicker">VERIFIKASI PEMBAYARAN</span>
                <h3 id="adminProofTitle">Bukti Transfer Pelanggan</h3>
            </div>
            <button type="button" class="admin-btn-sm" id="closeAdminProofBtn">Tutup ✕</button>
        </div>
        <div class="proof-modal-meta">
            <div>
                <small>Nomor Pesanan</small>
                <strong id="adminProofOrder">-</strong>
            </div>
            <div>
                <small>Pelanggan</small>
                <strong id="adminProofCustomer">-</strong>
            </div>
            <div>
                <small>Total Tagihan</small>
                <strong id="adminProofTotal" style="color:var(--neon)">-</strong>
            </div>
            <div>
                <small>Waktu Unggah</small>
                <strong id="adminProofTime">-</strong>
            </div>
        </div>
        <img id="adminProofImg" class="proof-modal-img" alt="Bukti pembayaran pelanggan">
        <div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;margin-top:16px">
            <a id="adminProofDirectLink" class="admin-btn-sm" href="#" target="_blank" rel="noopener">Buka Gambar Penuh ↗</a>
            <div style="display:flex;gap:8px;flex-wrap:wrap" id="adminProofQuickActions">
                <form method="post" action="<%=ctx%>/admin" style="margin:0">
                    <input type="hidden" name="action" value="order">
                    <input type="hidden" name="id" id="adminProofRejectOrderId" value="">
                    <input type="hidden" name="paymentStatus" value="FAILED">
                    <input type="hidden" name="status" value="PENDING_PAYMENT">
                    <button type="submit" class="admin-btn-sm admin-btn-danger">Tolak Bukti (FAILED)</button>
                </form>
                <form method="post" action="<%=ctx%>/admin" style="margin:0">
                    <input type="hidden" name="action" value="order">
                    <input type="hidden" name="id" id="adminProofApproveOrderId" value="">
                    <input type="hidden" name="paymentStatus" value="PAID">
                    <input type="hidden" name="status" value="PROCESSING">
                    <button type="submit" class="button button-neon button-small" style="cursor:pointer">Verifikasi (PAID &amp; PROSES) ✓</button>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
    const input = document.getElementById('imageFile');
    const preview = document.getElementById('imagePreview');
    if (input && preview) {
        input.addEventListener('change', () => {
            const file = input.files && input.files[0];
            if (!file) {
                preview.removeAttribute('src');
                preview.style.display = 'none';
                return;
            }
            if (file.size > 5 * 1024 * 1024) {
                alert('Ukuran foto maksimal 5 MB.');
                input.value = '';
                preview.style.display = 'none';
                return;
            }
            preview.src = URL.createObjectURL(file);
            preview.style.display = 'block';
        });
    }

    const searchInput = document.getElementById('adminProductSearch');
    const table = document.getElementById('adminProductsTable');
    if (searchInput && table) {
        const rows = Array.from(table.querySelectorAll('tbody tr'));
        searchInput.addEventListener('input', () => {
            const q = searchInput.value.trim().toLowerCase();
            rows.forEach(row => {
                const hay = row.getAttribute('data-search') || '';
                row.style.display = (!q || hay.includes(q)) ? '' : 'none';
            });
        });
    }

    // Modal Edit Produk
    const modal = document.getElementById('editProductModal');
    function openEditModal(btn) {
        if (!modal) return;
        document.getElementById('editId').value = btn.dataset.id || '';
        document.getElementById('editCategoryId').value = btn.dataset.categoryId || '';
        document.getElementById('editSku').value = btn.dataset.sku || '';
        document.getElementById('editName').value = btn.dataset.name || '';
        document.getElementById('editDescription').value = btn.dataset.description || '';
        document.getElementById('editShape').value = btn.dataset.shape || '';
        document.getElementById('editMaterial').value = btn.dataset.material || '';
        document.getElementById('editColor').value = btn.dataset.color || '';
        document.getElementById('editLens').value = btn.dataset.lens || '';
        document.getElementById('editPrice').value = btn.dataset.price || '';
        document.getElementById('editCompare').value = btn.dataset.compare || '';
        document.getElementById('editStock').value = btn.dataset.stock || '0';
        document.getElementById('editFeatured').checked = btn.dataset.featured === 'true';
        modal.hidden = false;
        document.body.style.overflow = 'hidden';
    }
    function closeEditModal() {
        if (!modal) return;
        modal.hidden = true;
        document.body.style.overflow = '';
    }
    document.querySelectorAll('[data-edit-product]').forEach(btn => {
        btn.addEventListener('click', () => openEditModal(btn));
    });
    document.getElementById('closeEditModalBtn')?.addEventListener('click', closeEditModal);
    document.getElementById('cancelEditModalBtn')?.addEventListener('click', closeEditModal);
    document.getElementById('editModalBackdrop')?.addEventListener('click', closeEditModal);
    document.addEventListener('keydown', e => {
        if (e.key === 'Escape') {
            if (modal && !modal.hidden) closeEditModal();
            if (proofModal && !proofModal.hidden) closeProofModal();
        }
    });

    // Modal Bukti Pembayaran
    const proofModal = document.getElementById('adminProofModal');
    function openProofModal(el) {
        if (!proofModal) return;
        const url = el.dataset.proofUrl || '';
        const oid = el.dataset.orderId || '';
        const payStatus = el.dataset.paymentStatus || '';
        document.getElementById('adminProofOrder').textContent = el.dataset.orderNumber || '-';
        document.getElementById('adminProofCustomer').textContent = el.dataset.customer || '-';
        document.getElementById('adminProofTotal').textContent = el.dataset.total || '-';
        document.getElementById('adminProofTime').textContent = el.dataset.uploadedAt || '-';
        document.getElementById('adminProofImg').src = url;
        document.getElementById('adminProofDirectLink').href = url;
        document.getElementById('adminProofApproveOrderId').value = oid;
        document.getElementById('adminProofRejectOrderId').value = oid;
        const quickActions = document.getElementById('adminProofQuickActions');
        if (quickActions) {
            quickActions.style.display = payStatus === 'PAID' ? 'none' : 'flex';
        }
        proofModal.hidden = false;
        document.body.style.overflow = 'hidden';
    }
    function closeProofModal() {
        if (!proofModal) return;
        proofModal.hidden = true;
        document.body.style.overflow = '';
        document.getElementById('adminProofImg')?.removeAttribute('src');
    }
    document.querySelectorAll('[data-admin-proof]').forEach(el => {
        el.addEventListener('click', () => openProofModal(el));
    });
    document.getElementById('closeAdminProofBtn')?.addEventListener('click', closeProofModal);
    document.getElementById('adminProofBackdrop')?.addEventListener('click', closeProofModal);
</script>
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
