<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.LinkedHashMap" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="com.lensain.model.CartItem" %>
<%@ page import="com.lensain.model.ProductImage" %>
<%!
    private String escHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }

    private String formatRupiah(BigDecimal amount) {
        if (amount == null) return "Rp 0";
        NumberFormat nf = NumberFormat.getNumberInstance(new Locale("id", "ID"));
        nf.setMaximumFractionDigits(0);
        return "Rp " + nf.format(amount);
    }
%>
<%
    String context = request.getContextPath();
    boolean isLoggedIn = session.getAttribute("userId") != null;

    Map<String, CartItem> cart = (Map<String, CartItem>) session.getAttribute("cart");
    Map<Long, ProductImage> cartProductImages = (Map<Long, ProductImage>) request.getAttribute("cartProductImages");
    if (cartProductImages == null) {
        response.sendRedirect(context + "/cart");
        return;
    }
    String cartMessage = (String) session.getAttribute("cartMessage");
    session.removeAttribute("cartMessage");

    if (cart == null) {
        cart = new LinkedHashMap<>();
    }

    BigDecimal grandTotal = BigDecimal.ZERO;
    int totalItems = 0;

    for (CartItem item : cart.values()) {
        if (item != null) {
            grandTotal = grandTotal.add(item.getSubtotal());
            totalItems += item.getQuantity();
        }
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#0b0d09">
    <title>Keranjang Belanja | Lensa.in</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Manrope:ital,wght@0,400;0,500;0,600;0,700;0,800;1,700;1,800&display=swap" rel="stylesheet">
    <link href="<%=context%>/assets/css/style.css?v=mobile-full-1" rel="stylesheet">
</head>
<body class="commerce-page">
<header class="site-header">
    <a class="brand" href="<%=context%>/" aria-label="Lensa.in — Beranda">
        <img class="brand-mark" src="<%=context%>/assets/images/logolensain.png" alt="Logo Lensa.in">
        <span class="brand-word">lensa<span>.in</span><small>OPTIK &amp; EYEWEAR</small></span>
    </a>
    <nav class="main-nav" aria-label="Navigasi utama">
        <a href="<%=context%>/">Beranda</a>
        <a href="<%=context%>/products">Semua Produk</a>
        <a href="<%=context%>/about.jsp">Tentang Kami</a>
    </nav>
    <div class="header-actions">
        <form class="search-box" action="<%=context%>/products" method="get" role="search">
            <button type="submit" aria-label="Cari produk"><svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.8" cy="10.8" r="6.8"/><path d="m16 16 5 5"/></svg></button>
            <input type="search" name="q" maxlength="100" placeholder="Cari nama, bentuk, warna, gender, penggunaan..." aria-label="Cari produk">
        </form>
        <a class="cart-link" href="<%=context%>/cart" aria-label="Keranjang, <%=totalItems%> barang">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 4h2l2.1 11.1a2 2 0 0 0 2 1.6h8.8a2 2 0 0 0 1.9-1.4L22 8H6M10 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2ZM18 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2Z"/></svg>
            <span class="cart-count"><%=totalItems%></span>
        </a>
        <% if (isLoggedIn) { %>
            <a class="button button-outline button-small" href="<%=context%>/account">Akun</a>
            <a class="button button-neon button-small" href="<%=context%>/logout">Keluar</a>
        <% } else { %>
            <a class="button button-outline button-small" href="<%=context%>/login">Masuk</a>
            <a class="button button-neon button-small" href="<%=context%>/register">Daftar</a>
        <% } %>
    </div>
</header>

<main class="commerce-main">
    <div class="commerce-steps" aria-label="Tahapan pembelian">
        <span class="commerce-step active"><span class="commerce-step-num">1</span> Keranjang</span>
        <span>→</span>
        <span class="commerce-step"><span class="commerce-step-num">2</span> Checkout</span>
        <span>→</span>
        <span class="commerce-step"><span class="commerce-step-num">3</span> Selesai</span>
    </div>

    <section class="catalog-hero">
        <div class="catalog-hero-copy">
            <p class="eyebrow"><span></span> KERANJANG BELANJA</p>
            <h1>Pilihan eyewear<br><em>favoritmu.</em></h1>
            <p class="catalog-subtitle">Periksa kembali model, variasi lensa, dan jumlah produk sebelum melanjutkan ke pengiriman.</p>
        </div>
        <div class="catalog-meta-box">
            <span class="catalog-count-pill"><i></i> <%=totalItems%> Barang di Keranjang</span>
            <a class="catalog-reset-link" href="<%=context%>/products">← Tambah produk lain</a>
        </div>
    </section>

    <% if (cartMessage != null && !cartMessage.isBlank()) { %>
        <div class="commerce-alert" role="alert">
            <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
            <span><%=escHtml(cartMessage)%></span>
        </div>
    <% } %>

    <% if (cart.isEmpty()) { %>
        <div class="account-empty">
            <span class="empty-icon">
                <svg viewBox="0 0 48 48" aria-hidden="true">
                    <path d="M8 13h32l-3 25H11L8 13Z"/>
                    <path d="M17 17V12a7 7 0 0 1 14 0v5"/>
                </svg>
            </span>
            <h3>Keranjangmu masih kosong</h3>
            <p>Sepertinya kamu belum memilih frame atau lensa. Yuk, jelajahi koleksi eyewear Lensa.in!</p>
            <a class="button button-neon" href="<%=context%>/products">Mulai Belanja <span>→</span></a>
        </div>
    <% } else { %>
        <div class="commerce-layout">
            <div>
                <div class="section-heading">
                    <div>
                        <span class="section-kicker">DAFTAR PRODUK</span>
                        <h2>Item dalam keranjang</h2>
                    </div>
                    <span class="account-count"><%=cart.size()%> jenis produk</span>
                </div>

                <% for (Map.Entry<String, CartItem> entry : cart.entrySet()) {
                    String key = entry.getKey();
                    CartItem item = entry.getValue();
                    if (item == null || item.getProduct() == null) continue;

                    String productName = item.getProduct().getName();
                    long productId = item.getProduct().getId();
                    String variantInfo = null;

                    if (item.getVariant() != null) {
                        StringBuilder vb = new StringBuilder();
                        if (item.getVariant().getColorName() != null) vb.append(item.getVariant().getColorName());
                        if (item.getVariant().getSizeLabel() != null) {
                            if (vb.length() > 0) vb.append(" · ");
                            vb.append(item.getVariant().getSizeLabel());
                        }
                        if (item.getVariant().getLensOption() != null) {
                            if (vb.length() > 0) vb.append(" · ");
                            vb.append(item.getVariant().getLensOption());
                        }
                        variantInfo = vb.toString();
                    }

                    ProductImage itemImage = cartProductImages.get(productId);
                    String imageUrl = null;
                    if (itemImage != null && itemImage.getImagePath() != null && !itemImage.getImagePath().isBlank()) {
                        String path = itemImage.getImagePath().trim();
                        if (path.startsWith("https://") || path.startsWith("http://")) {
                            imageUrl = path;
                        } else {
                            imageUrl = context + (path.startsWith("/") ? path : "/" + path);
                        }
                    }
                %>
                <article class="cart-item-card">
                    <a class="cart-item-visual" href="<%=context%>/product-detail?id=<%=productId%>" aria-label="Lihat <%=escHtml(productName)%>">
                        <% if (imageUrl != null) { %>
                            <img src="<%=escHtml(imageUrl)%>"
                                 alt="<%=escHtml(itemImage.getAltText() == null ? productName : itemImage.getAltText())%>"
                                 loading="lazy"
                                 onerror="this.style.display='none';this.nextElementSibling.style.display='block';">
                            <svg style="display:none;" viewBox="0 0 54 30" aria-hidden="true"><path d="M3 8h8l3 2h6a7 7 0 1 1 0 11h-5a7 7 0 0 1-7-7V9M51 8h-8l-3 2h-6a7 7 0 1 0 0 11h5a7 7 0 0 0 7-7V9M23 13h8"/></svg>
                        <% } else { %>
                            <svg viewBox="0 0 54 30" aria-hidden="true"><path d="M3 8h8l3 2h6a7 7 0 1 1 0 11h-5a7 7 0 0 1-7-7V9M51 8h-8l-3 2h-6a7 7 0 1 0 0 11h5a7 7 0 0 0 7-7V9M23 13h8"/></svg>
                        <% } %>
                    </a>

                    <div class="cart-item-info">
                        <h3 class="cart-item-title">
                            <a href="<%=context%>/product-detail?id=<%=productId%>"><%=escHtml(productName)%></a>
                        </h3>
                        <% if (variantInfo != null && !variantInfo.isBlank()) { %>
                            <span class="cart-item-variant"><%=escHtml(variantInfo)%></span>
                        <% } else { %>
                            <span class="cart-item-variant">Konfigurasi Standar</span>
                        <% } %>
                        <div class="cart-item-unit">
                            Harga satuan: <strong><%=formatRupiah(item.getUnitPrice())%></strong>
                        </div>
                    </div>

                    <div class="cart-item-actions">
                        <form action="<%=context%>/cart" method="post" class="cart-qty-form">
                            <input type="hidden" name="action" value="update">
                            <input type="hidden" name="key" value="<%=escHtml(key)%>">
                            <div class="cart-qty-box">
                                <button type="button" class="cart-qty-btn" onclick="stepCartQty(this, -1)" aria-label="Kurangi jumlah">−</button>
                                <input type="number"
                                       name="quantity"
                                       value="<%=item.getQuantity()%>"
                                       min="1"
                                       class="cart-qty-input"
                                       required>
                                <button type="button" class="cart-qty-btn" onclick="stepCartQty(this, 1)" aria-label="Tambah jumlah">+</button>
                            </div>
                            <button type="submit" class="cart-update-btn">UPDATE</button>
                        </form>

                        <div class="cart-item-bottom">
                            <div class="cart-item-subtotal">
                                <small>Subtotal</small>
                                <strong><%=formatRupiah(item.getSubtotal())%></strong>
                            </div>
                            <form action="<%=context%>/cart" method="post">
                                <input type="hidden" name="action" value="remove">
                                <input type="hidden" name="key" value="<%=escHtml(key)%>">
                                <button type="submit" class="cart-remove-btn" aria-label="Hapus <%=escHtml(productName)%>">Hapus</button>
                            </form>
                        </div>
                    </div>
                </article>
                <% } %>

                <div style="margin-top:20px">
                    <a class="button button-outline" href="<%=context%>/products">← Lanjut Belanja</a>
                </div>
            </div>

            <aside class="commerce-summary" aria-label="Ringkasan belanja">
                <h2>Ringkasan Pesanan</h2>
                <div class="summary-rows">
                    <div class="summary-row">
                        <span>Total barang</span>
                        <strong><%=totalItems%> item</strong>
                    </div>
                    <div class="summary-row">
                        <span>Subtotal produk</span>
                        <strong><%=formatRupiah(grandTotal)%></strong>
                    </div>
                    <div class="summary-row">
                        <span>Estimasi pengiriman</span>
                        <span class="free-badge">GRATIS</span>
                    </div>
                </div>

                <div class="summary-total-row">
                    <span>Total Pembayaran</span>
                    <strong><%=formatRupiah(grandTotal)%></strong>
                </div>

                <a href="<%=context%>/checkout" class="button button-neon commerce-cta">
                    LANJUT KE CHECKOUT <span>→</span>
                </a>
                <p class="summary-note">Lengkapi alamat pengiriman dan metode pembayaran pada langkah berikutnya.</p>
            </aside>
        </div>
    <% } %>
</main>

<footer class="site-footer">
    <a class="brand" href="<%=context%>/" aria-label="Lensa.in — Beranda">
        <img class="brand-mark" src="<%=context%>/assets/images/logolensain.png" alt="Logo Lensa.in">
        <span class="brand-word">lensa<span>.in</span></span>
    </a>
    <a class="footer-about-link" href="<%=context%>/about.jsp">Tentang Kami</a>
    <p>Lihat jelas, tampil bebas.</p>
    <span>© 2026 Lensa.in</span>
</footer>

<script>
    function stepCartQty(btn, delta) {
        const box = btn.closest('.cart-qty-box');
        if (!box) return;
        const input = box.querySelector('.cart-qty-input');
        if (!input) return;
        const val = parseInt(input.value || '1', 10) + delta;
        if (val >= 1) {
            input.value = val;
        }
    }
</script>
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
