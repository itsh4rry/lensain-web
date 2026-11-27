<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="com.lensain.model.CartItem" %>
<%!
    private String escHtml(Object value) {
        if (value == null) return "";
        return value.toString()
                    .replace("&", "&amp;")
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
    Map<String, CartItem> cart = (Map<String, CartItem>) session.getAttribute("cart");

    if (cart == null || cart.isEmpty()) {
        response.sendRedirect(context + "/cart");
        return;
    }

    if (session.getAttribute("userId") == null) {
        response.sendRedirect(context + "/login");
        return;
    }

    List<Map<String, Object>> savedAddresses =
            (List<Map<String, Object>>) request.getAttribute("savedAddresses");
    if (savedAddresses == null) savedAddresses = Collections.emptyList();

    String defaultName = (String) request.getAttribute("defaultName");
    String defaultPhone = (String) request.getAttribute("defaultPhone");
    if (defaultName == null) defaultName = "";
    if (defaultPhone == null) defaultPhone = "";

    BigDecimal subtotal = BigDecimal.ZERO;
    int totalItems = 0;

    for (CartItem item : cart.values()) {
        if (item != null) {
            subtotal = subtotal.add(item.getSubtotal());
            totalItems += item.getQuantity();
        }
    }

    BigDecimal shippingCost = BigDecimal.ZERO;
    BigDecimal total = subtotal.add(shippingCost);

    String checkoutMessage = (String) session.getAttribute("checkoutMessage");
    session.removeAttribute("checkoutMessage");
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#0b0d09">
    <title>Checkout | Lensa.in</title>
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
        <a class="cart-link" href="<%=context%>/cart" aria-label="Keranjang, <%=totalItems%> barang">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 4h2l2.1 11.1a2 2 0 0 0 2 1.6h8.8a2 2 0 0 0 1.9-1.4L22 8H6M10 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2ZM18 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2Z"/></svg>
            <span class="cart-count"><%=totalItems%></span>
        </a>
        <a class="button button-outline button-small" href="<%=context%>/account">Akun</a>
        <a class="button button-neon button-small" href="<%=context%>/logout">Keluar</a>
    </div>
</header>

<main class="commerce-main">
    <div class="commerce-steps" aria-label="Tahapan pembelian">
        <a class="commerce-step done" href="<%=context%>/cart" style="text-decoration:none"><span class="commerce-step-num">✓</span> Keranjang</a>
        <span>→</span>
        <span class="commerce-step active"><span class="commerce-step-num">2</span> Checkout</span>
        <span>→</span>
        <span class="commerce-step"><span class="commerce-step-num">3</span> Selesai</span>
    </div>

    <section class="catalog-hero">
        <div class="catalog-hero-copy">
            <p class="eyebrow"><span></span> PENGIRIMAN &amp; PEMBAYARAN</p>
            <h1>Selesaikan<br><em>pesananmu.</em></h1>
            <p class="catalog-subtitle">Lengkapi detail penerima dan alamat tujuan agar kacamata pilihanmu tiba dengan aman.</p>
        </div>
        <div class="catalog-meta-box">
            <a class="catalog-reset-link" href="<%=context%>/cart">← Kembali ke Keranjang</a>
        </div>
    </section>

    <% if (checkoutMessage != null && !checkoutMessage.isBlank()) { %>
        <div class="commerce-alert" role="alert">
            <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
            <span><%=escHtml(checkoutMessage)%></span>
        </div>
    <% } %>

    <form action="<%=context%>/checkout" method="post" id="checkoutForm">
        <input type="hidden" id="savedAddressId" name="savedAddressId" value="">
        <div class="commerce-layout">
            <div class="checkout-panel">
                <% if (!savedAddresses.isEmpty()) { %>
                <!-- PILIH ALAMAT TERSIMPAN -->
                <div class="checkout-block">
                    <div class="checkout-block-head" style="justify-content:space-between;flex-wrap:wrap">
                        <div style="display:flex;align-items:center;gap:11px">
                            <span class="checkout-step-badge">★</span>
                            <h3>Gunakan Alamat Tersimpan</h3>
                        </div>
                        <button type="button" class="admin-btn-sm" id="newAddressBtn">Tulis Alamat Baru</button>
                    </div>
                    <div class="saved-addr-grid" id="savedAddrGrid">
                        <% for (Map<String, Object> addr : savedAddresses) {
                            String dist = String.valueOf(addr.get("district") == null ? "" : addr.get("district"));
                        %>
                        <button type="button"
                                class="saved-addr-card"
                                data-addr-id="<%=escHtml(addr.get("id"))%>"
                                data-name="<%=escHtml(addr.get("recipient_name"))%>"
                                data-phone="<%=escHtml(addr.get("phone"))%>"
                                data-line="<%=escHtml(addr.get("address_line"))%>"
                                data-district="<%=escHtml(dist)%>"
                                data-city="<%=escHtml(addr.get("city"))%>"
                                data-province="<%=escHtml(addr.get("province"))%>"
                                data-postal="<%=escHtml(addr.get("postal_code"))%>">
                            <strong><%=escHtml(addr.get("recipient_name"))%></strong>
                            <small><%=escHtml(addr.get("phone"))%></small>
                            <span><%=escHtml(addr.get("address_line"))%><%=dist.isBlank() ? "" : (", " + escHtml(dist))%>, <%=escHtml(addr.get("city"))%>, <%=escHtml(addr.get("province"))%> <%=escHtml(addr.get("postal_code"))%></span>
                        </button>
                        <% } %>
                    </div>
                </div>
                <% } %>

                <!-- 1. INFORMASI PENERIMA -->
                <div class="checkout-block">
                    <div class="checkout-block-head">
                        <span class="checkout-step-badge">01</span>
                        <h3>Informasi Penerima</h3>
                    </div>
                    <div class="form-grid-2">
                        <div class="field-group">
                            <label class="field-label" for="customerName">Nama Lengkap <span>*</span></label>
                            <input type="text" id="customerName" name="customerName" class="dark-input" value="<%=escHtml(defaultName)%>" placeholder="Nama lengkap penerima" maxlength="120" required>
                        </div>
                        <div class="field-group">
                            <label class="field-label" for="customerPhone">Nomor Telepon / WhatsApp <span>*</span></label>
                            <input type="tel" id="customerPhone" name="customerPhone" class="dark-input" value="<%=escHtml(defaultPhone)%>" placeholder="08xxxxxxxxxx" maxlength="30" required>
                        </div>
                    </div>
                </div>

                <!-- 2. ALAMAT PENGIRIMAN -->
                <div class="checkout-block">
                    <div class="checkout-block-head">
                        <span class="checkout-step-badge">02</span>
                        <h3>Alamat Pengiriman</h3>
                    </div>
                    <div class="field-group">
                        <label class="field-label" for="shippingAddress">Alamat Lengkap <span>*</span></label>
                        <textarea id="shippingAddress" name="shippingAddress" class="dark-textarea" rows="3" maxlength="255" placeholder="Nama jalan, nomor rumah, RT/RW, kelurahan..." required></textarea>
                    </div>
                    <div class="form-grid-2">
                        <div class="field-group">
                            <label class="field-label" for="shippingDistrict">Kecamatan</label>
                            <input type="text" id="shippingDistrict" name="shippingDistrict" class="dark-input" maxlength="100" placeholder="Nama kecamatan">
                        </div>
                        <div class="field-group">
                            <label class="field-label" for="shippingPostalCode">Kode Pos <span>*</span></label>
                            <input type="text" id="shippingPostalCode" name="shippingPostalCode" class="dark-input" maxlength="15" placeholder="Contoh: 15810" required>
                        </div>
                    </div>
                    <div class="form-grid-2">
                        <div class="field-group">
                            <label class="field-label" for="shippingCity">Kota / Kabupaten <span>*</span></label>
                            <input type="text" id="shippingCity" name="shippingCity" class="dark-input" maxlength="100" placeholder="Kota atau Kabupaten" required>
                        </div>
                        <div class="field-group">
                            <label class="field-label" for="shippingProvince">Provinsi <span>*</span></label>
                            <input type="text" id="shippingProvince" name="shippingProvince" class="dark-input" maxlength="100" placeholder="Nama provinsi" required>
                        </div>
                    </div>
                </div>

                <!-- 3. PENGIRIMAN & PEMBAYARAN -->
                <div class="checkout-block">
                    <div class="checkout-block-head">
                        <span class="checkout-step-badge">03</span>
                        <h3>Metode Pengiriman &amp; Pembayaran</h3>
                    </div>
                    <div class="form-grid-2">
                        <div class="field-group">
                            <label class="field-label" for="shippingMethod">Metode Pengiriman <span>*</span></label>
                            <select id="shippingMethod" name="shippingMethod" class="dark-select" required>
                                <option value="REGULAR" selected>Regular Express — Gratis</option>
                            </select>
                        </div>
                        <div class="field-group">
                            <label class="field-label" for="paymentMethod">Metode Pembayaran <span>*</span></label>
                            <select id="paymentMethod" name="paymentMethod" class="dark-select" required>
                                <option value="">Pilih metode pembayaran</option>
                                <option value="TRANSFER_BANK">Transfer Bank</option>
                                <option value="COD">Cash on Delivery (COD)</option>
                            </select>
                        </div>
                    </div>
                    <div class="bank-info-box" id="transferInfoBox" hidden>
                        <h4>Informasi Rekening Transfer Lensa.in</h4>
                        <div class="bank-info-grid">
                            <div class="bank-account-item">
                                <small>Bank BCA</small>
                                <strong>5410 8829 10</strong>
                                <span>a.n. PT Lensa In Optik Indonesia</span>
                            </div>
                            <div class="bank-account-item">
                                <small>Bank Mandiri</small>
                                <strong>1550 0094 2188 7</strong>
                                <span>a.n. PT Lensa In Optik Indonesia</span>
                            </div>
                        </div>
                        <p class="bank-info-note">Setelah membuat pesanan, kamu bisa langsung mengunggah foto bukti transfer di halaman Konfirmasi Pesanan atau Riwayat Pesanan.</p>
                    </div>
                    <div class="field-group" style="margin-top:14px">
                        <label class="field-label" for="customerNote">Catatan Pesanan (Opsional)</label>
                        <textarea id="customerNote" name="customerNote" class="dark-textarea" rows="2" maxlength="500" placeholder="Catatan khusus untuk kurir atau tim optik Lensa.in..."></textarea>
                    </div>
                </div>
            </div>

            <!-- RINGKASAN PESANAN -->
            <aside class="commerce-summary" aria-label="Ringkasan pesanan">
                <h2>Ringkasan Pesanan</h2>
                <div class="summary-items-list">
                    <% for (CartItem item : cart.values()) {
                        if (item == null || item.getProduct() == null) continue;
                    %>
                    <div class="summary-mini-item">
                        <div>
                            <strong><%=escHtml(item.getProduct().getName())%></strong>
                            <small>
                                Qty: <%=item.getQuantity()%>
                                <% if (item.getVariant() != null && item.getVariant().getColorName() != null) { %>
                                    · <%=escHtml(item.getVariant().getColorName())%>
                                <% } %>
                            </small>
                        </div>
                        <span class="summary-mini-price"><%=formatRupiah(item.getSubtotal())%></span>
                    </div>
                    <% } %>
                </div>

                <div class="summary-rows">
                    <div class="summary-row">
                        <span>Total barang</span>
                        <strong><%=totalItems%> item</strong>
                    </div>
                    <div class="summary-row">
                        <span>Subtotal produk</span>
                        <strong><%=formatRupiah(subtotal)%></strong>
                    </div>
                    <div class="summary-row">
                        <span>Ongkos kirim</span>
                        <span class="free-badge">GRATIS</span>
                    </div>
                </div>

                <div class="summary-total-row">
                    <span>Total Tagihan</span>
                    <strong><%=formatRupiah(total)%></strong>
                </div>

                <button type="submit" class="button button-neon commerce-cta">
                    BUAT PESANAN SEKARANG <span>→</span>
                </button>
                <p class="summary-note">Pesanan akan tercatat dengan status <strong>PENDING PAYMENT</strong> dan stok produk akan langsung dialokasikan.</p>
            </aside>
        </div>
    </form>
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
    (function () {
        const cards = document.querySelectorAll('.saved-addr-card');
        if (!cards.length) return;
        const hiddenId = document.getElementById('savedAddressId');
        const fields = {
            name: document.getElementById('customerName'),
            phone: document.getElementById('customerPhone'),
            line: document.getElementById('shippingAddress'),
            district: document.getElementById('shippingDistrict'),
            city: document.getElementById('shippingCity'),
            province: document.getElementById('shippingProvince'),
            postal: document.getElementById('shippingPostalCode')
        };

        function clearSelection() {
            cards.forEach(c => c.classList.remove('active'));
            if (hiddenId) hiddenId.value = '';
        }

        function applyCard(card) {
            cards.forEach(c => c.classList.toggle('active', c === card));
            if (hiddenId) hiddenId.value = card.dataset.addrId || '';
            if (fields.name) fields.name.value = card.dataset.name || '';
            if (fields.phone) fields.phone.value = card.dataset.phone || '';
            if (fields.line) fields.line.value = card.dataset.line || '';
            if (fields.district) fields.district.value = card.dataset.district || '';
            if (fields.city) fields.city.value = card.dataset.city || '';
            if (fields.province) fields.province.value = card.dataset.province || '';
            if (fields.postal) fields.postal.value = card.dataset.postal || '';
        }

        cards.forEach(card => {
            card.addEventListener('click', () => applyCard(card));
        });

        const newBtn = document.getElementById('newAddressBtn');
        if (newBtn) {
            newBtn.addEventListener('click', () => {
                clearSelection();
                if (fields.line) fields.line.value = '';
                if (fields.district) fields.district.value = '';
                if (fields.city) fields.city.value = '';
                if (fields.province) fields.province.value = '';
                if (fields.postal) fields.postal.value = '';
                if (fields.line) fields.line.focus();
            });
        }

        Object.values(fields).forEach(el => {
            if (el) el.addEventListener('input', clearSelection);
        });
    })();

    (function () {
        const paySelect = document.getElementById('paymentMethod');
        const infoBox = document.getElementById('transferInfoBox');
        if (!paySelect || !infoBox) return;
        function syncBankInfo() {
            infoBox.hidden = paySelect.value !== 'TRANSFER_BANK';
        }
        paySelect.addEventListener('change', syncBankInfo);
        syncBankInfo();
    })();
</script>
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
