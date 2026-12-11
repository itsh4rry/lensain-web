<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.Set" %>
<%@ page import="java.util.LinkedHashSet" %>
<%@ page import="java.util.LinkedHashMap" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="com.lensain.model.Product" %>
<%@ page import="com.lensain.model.ProductImage" %>
<%@ page import="com.lensain.model.CartItem" %>
<%@ page import="com.lensain.service.ProductSearchService" %>
<%@ page import="com.lensain.service.ProductSearchService.RecommendedProduct" %>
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

    private String resolveImageUrl(ProductImage image, String context) {
        if (image == null || image.getImagePath() == null || image.getImagePath().isBlank()) return null;
        String path = image.getImagePath().trim();
        if (path.startsWith("https://") || path.startsWith("http://")) {
            return path;
        }
        String full = context + (path.startsWith("/") ? path : "/" + path);
        return full.contains("?") ? full : (full + "?v=photo-real-final");
    }
%>
<%
    String context = request.getContextPath();
    boolean isLoggedIn = session.getAttribute("userId") != null;
    Map<String, CartItem> cart = (Map<String, CartItem>) session.getAttribute("cart");
    int cartCount = 0;
    if (cart != null) {
        for (CartItem item : cart.values()) {
            if (item != null) cartCount += item.getQuantity();
        }
    }

    List<Product> products = (List<Product>) request.getAttribute("products");
    if (products == null) {
        response.sendRedirect(context + "/products");
        return;
    }

    String searchTerm = (String) request.getAttribute("searchTerm");
    if (searchTerm == null) searchTerm = "";
    String selectedShape = (String) request.getAttribute("selectedShape");
    if (selectedShape == null) selectedShape = "";
    String selectedColor = (String) request.getAttribute("selectedColor");
    if (selectedColor == null) selectedColor = "";
    String selectedGender = (String) request.getAttribute("selectedGender");
    if (selectedGender == null) selectedGender = "";
    String selectedUsage = (String) request.getAttribute("selectedUsage");
    if (selectedUsage == null) selectedUsage = "";

    boolean hasActiveSearch = Boolean.TRUE.equals(request.getAttribute("hasActiveSearch"));
    boolean exactMatchEmpty = Boolean.TRUE.equals(request.getAttribute("exactMatchEmpty"));

    List<RecommendedProduct> recommendedProducts = (List<RecommendedProduct>) request.getAttribute("recommendedProducts");
    if (recommendedProducts == null) recommendedProducts = Collections.emptyList();

    List<String> activeSummaryTags = (List<String>) request.getAttribute("activeSummaryTags");
    if (activeSummaryTags == null) activeSummaryTags = Collections.emptyList();

    Map<Long, ProductImage> productImages = (Map<Long, ProductImage>) request.getAttribute("productImages");
    if (productImages == null) productImages = new LinkedHashMap<>();

    Map<String, String> availableShapes = (Map<String, String>) request.getAttribute("availableShapes");
    if (availableShapes == null) availableShapes = new LinkedHashMap<>();
    Map<String, String> colorOptions = (Map<String, String>) request.getAttribute("colorOptions");
    if (colorOptions == null) colorOptions = ProductSearchService.COLOR_LABELS;
    Map<String, String> genderOptions = (Map<String, String>) request.getAttribute("genderOptions");
    if (genderOptions == null) genderOptions = ProductSearchService.GENDER_LABELS;
    Map<String, String> usageOptions = (Map<String, String>) request.getAttribute("usageOptions");
    if (usageOptions == null) usageOptions = ProductSearchService.USAGE_LABELS;

    int totalProducts = products.size();
    int totalRecommendations = recommendedProducts.size();

    Set<String> frameShapes = new LinkedHashSet<>();
    for (Product p : products) {
        if (p.getFrameShape() != null && !p.getFrameShape().isBlank()) {
            frameShapes.add(p.getFrameShape().trim());
        }
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#0b0d09">
    <title>Katalog Produk | Lensa.in</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Manrope:ital,wght@0,400;0,500;0,600;0,700;0,800;1,700;1,800&display=swap" rel="stylesheet">
    <link href="<%=context%>/assets/css/style.css?v=mobile-full-1" rel="stylesheet">
</head>
<body class="catalog-page">
<header class="site-header">
    <a class="brand" href="<%=context%>/" aria-label="Lensa.in — Beranda">
        <svg class="brand-mark-svg" viewBox="0 0 64 40" aria-hidden="true">
            <circle class="mark-ring" cx="19" cy="24" r="10.5"/><circle class="mark-ring" cx="46" cy="24" r="10.5"/>
            <path class="mark-bridge" d="M29.2 21.5c1.8-1.6 4.8-1.6 6.6 0"/>
            <path class="mark-brow-white" d="M7.5 21.5 19.5 4.5h4.8L12.3 21.5Z"/>
            <path class="mark-brow-neon" d="M23.5 4.5h2L13.5 21.5h-2Z"/>
            <path class="mark-glint-neon" d="M48 20.5h3.2L47.2 27H44Z"/>
        </svg>
        <span class="brand-word"><b>lensa<span>.in</span></b><small>OPTIK &amp; EYEWEAR</small></span>
    </a>
    <nav class="main-nav" aria-label="Navigasi utama">
        <a href="<%=context%>/">Beranda</a>
        <a class="nav-active" href="<%=context%>/products">Semua Produk</a>
        <a href="<%=context%>/products?cat=aksesoris#catalog-toolbar">Aksesoris</a>
        <a href="<%=hasActiveSearch ? (context + "/products#dss-advisor") : "#dss-advisor"%>">Rekomendasi DSS</a>
        <a href="<%=context%>/about.jsp">Tentang Kami</a>
    </nav>
    <div class="header-actions">
        <form class="search-box" action="<%=context%>/products" method="get" role="search">
            <button type="submit" aria-label="Cari produk"><svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.8" cy="10.8" r="6.8"/><path d="m16 16 5 5"/></svg></button>
            <input type="search" name="q" value="<%=escHtml(searchTerm)%>" maxlength="100" placeholder="Cari nama, bentuk, warna, gender, penggunaan..." aria-label="Cari produk">
        </form>
        <a class="wishlist-icon" href="<%=context%>/products?cat=wishlist#catalog-toolbar" aria-label="Produk favorit saya" title="Lihat Favorit">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20.8 8.8c0 5.1-8.8 11-8.8 11s-8.8-5.9-8.8-11A4.7 4.7 0 0 1 12 6.4a4.7 4.7 0 0 1 8.8 2.4Z"/></svg>
            <span class="wishlist-count" data-wishlist-count style="display:none">0</span>
        </a>
        <a class="cart-link" href="<%=context%>/cart" aria-label="Keranjang, <%=cartCount%> barang">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 4h2l2.1 11.1a2 2 0 0 0 2 1.6h8.8a2 2 0 0 0 1.9-1.4L22 8H6M10 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2ZM18 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2Z"/></svg>
            <span class="cart-count"><%=cartCount%></span>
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

<main class="catalog-main">
    <section class="catalog-hero">
        <div class="catalog-hero-copy">
            <p class="eyebrow"><span></span> KOLEKSI EYEWEAR LENSA.IN</p>
            <h1>Temukan frame<br><em>pilihanmu.</em></h1>
            <p class="catalog-subtitle">
                <% if (hasActiveSearch) { %>
                    <% if (!exactMatchEmpty) { %>
                        Menampilkan <strong><%=totalProducts%> produk cocok</strong><% if (totalRecommendations > 0) { %> beserta <strong><%=totalRecommendations%> rekomendasi serupa</strong><% } %> berdasarkan kriteria pencarianmu.
                    <% } else { %>
                        Tidak ada produk yang cocok 100% dengan semua kriteria, namun kami menyiapkan <strong><%=totalRecommendations%> rekomendasi paling mendekati</strong> untukmu.
                    <% } %>
                <% } else { %>
                    Cari kacamata berdasarkan <strong>nama, bentuk, warna, jenis kelamin, dan jenis penggunaan</strong> — sistem akan otomatis menampilkan hasil dan rekomendasi terbaiknya.
                <% } %>
            </p>
        </div>
        <div class="catalog-meta-box">
            <span class="catalog-count-pill"><i></i> <span id="visibleCount"><%=totalProducts%></span> <%=hasActiveSearch ? "Hasil Cocok" : "Produk Tersedia"%></span>
            <% if (hasActiveSearch && totalRecommendations > 0) { %>
                <a class="catalog-rec-jump" href="#search-recommendations">★ <%=totalRecommendations%> Rekomendasi Tersedia ↓</a>
            <% } %>
            <% if (hasActiveSearch) { %>
                <a class="catalog-reset-link" href="<%=context%>/products">Reset pencarian ✕</a>
            <% } %>
        </div>
    </section>

    <!-- PENCARIAN CERDAS MULTI-KRITERIA (NAMA, BENTUK, WARNA, GENDER, PENGGUNAAN) -->
    <section class="smart-search-panel" id="smart-search" aria-label="Pencarian Cerdas dan Rekomendasi">
        <div class="smart-search-head">
            <div>
                <p class="eyebrow">SMART SEARCH &amp; REKOMENDASI OTOMATIS <span></span></p>
                <h2>Cari Berdasarkan <em>5 Kriteria Utama.</em></h2>
            </div>
            <p class="smart-search-note">Ketik bebas (misal: <em>“bulat hitam wanita”</em> atau <em>“anti radiasi pria”</em>) atau kombinasikan filter di bawah untuk melihat hasil dan rekomendasi otomatis.</p>
        </div>

        <form class="smart-search-form" action="<%=context%>/products#search-results" method="get" role="search">
            <div class="smart-search-grid">
                <div class="smart-search-field smart-field-query">
                    <label for="searchNameInput"><span>01 · NAMA / KATA KUNCI</span> Nama Produk, SKU, atau Gaya</label>
                    <input id="searchNameInput" type="search" name="q" class="dark-input" maxlength="100"
                           value="<%=escHtml(searchTerm)%>"
                           placeholder="Contoh: Astra, bulat hitam pria, anti radiasi...">
                </div>

                <div class="smart-search-field">
                    <label for="searchShapeSelect"><span>02 · BENTUK</span> Bentuk Frame</label>
                    <select id="searchShapeSelect" name="shape" class="dark-select">
                        <option value="">Semua Bentuk</option>
                        <% for (Map.Entry<String, String> entry : availableShapes.entrySet()) {
                            String val = entry.getKey();
                            boolean isSel = val.equalsIgnoreCase(ProductSearchService.normalizeShapeValue(selectedShape));
                        %>
                            <option value="<%=escHtml(val)%>" <%=isSel ? "selected" : ""%>><%=escHtml(entry.getValue())%></option>
                        <% } %>
                    </select>
                </div>

                <div class="smart-search-field">
                    <label for="searchColorSelect"><span>03 · WARNA</span> Warna Frame</label>
                    <select id="searchColorSelect" name="color" class="dark-select">
                        <option value="">Semua Warna</option>
                        <% for (Map.Entry<String, String> entry : colorOptions.entrySet()) {
                            String val = entry.getKey();
                            boolean isSel = val.equalsIgnoreCase(ProductSearchService.normalizeColorValue(selectedColor));
                        %>
                            <option value="<%=escHtml(val)%>" <%=isSel ? "selected" : ""%>><%=escHtml(entry.getValue())%></option>
                        <% } %>
                    </select>
                </div>

                <div class="smart-search-field">
                    <label for="searchGenderSelect"><span>04 · JENIS KELAMIN</span> Gender</label>
                    <select id="searchGenderSelect" name="gender" class="dark-select">
                        <option value="">Semua Gender</option>
                        <% for (Map.Entry<String, String> entry : genderOptions.entrySet()) {
                            String val = entry.getKey();
                            boolean isSel = val.equalsIgnoreCase(ProductSearchService.normalizeGenderValue(selectedGender));
                        %>
                            <option value="<%=escHtml(val)%>" <%=isSel ? "selected" : ""%>><%=escHtml(entry.getValue())%></option>
                        <% } %>
                    </select>
                </div>

                <div class="smart-search-field">
                    <label for="searchUsageSelect"><span>05 · PENGGUNAAN</span> Jenis Penggunaan</label>
                    <select id="searchUsageSelect" name="usage" class="dark-select">
                        <option value="">Semua Penggunaan</option>
                        <% for (Map.Entry<String, String> entry : usageOptions.entrySet()) {
                            String val = entry.getKey();
                            boolean isSel = val.equalsIgnoreCase(ProductSearchService.normalizeUsageValue(selectedUsage));
                        %>
                            <option value="<%=escHtml(val)%>" <%=isSel ? "selected" : ""%>><%=escHtml(entry.getValue())%></option>
                        <% } %>
                    </select>
                </div>
            </div>

            <div class="smart-search-footer">
                <div class="smart-quick-row">
                    <span class="smart-quick-label">Coba cepat:</span>
                    <a class="smart-quick-chip" href="<%=context%>/products?color=hitam&gender=pria&usage=antiradiasi#search-results">Pria · Hitam · Anti Radiasi</a>
                    <a class="smart-quick-chip" href="<%=context%>/products?shape=round&gender=wanita#search-results">Wanita · Bulat (Round)</a>
                    <a class="smart-quick-chip" href="<%=context%>/products?usage=outdoor#search-results">Outdoor &amp; Sunglasses</a>
                    <a class="smart-quick-chip" href="<%=context%>/products?color=emas&usage=fashion#search-results">Emas · Fashion</a>
                    <a class="smart-quick-chip" href="<%=context%>/products?q=limited#search-results">✦ Limited Edition</a>
                    <a class="smart-quick-chip" href="<%=context%>/products?shape=round&color=hitam#search-results">Bulat · Hitam (Uji Rekomendasi)</a>
                </div>
                <div class="smart-search-actions">
                    <% if (hasActiveSearch) { %>
                        <a class="button button-outline" href="<%=context%>/products">Reset</a>
                    <% } %>
                    <button type="submit" class="button button-neon">
                        Cari &amp; Tampilkan Rekomendasi <span>→</span>
                    </button>
                </div>
            </div>
        </form>

        <% if (hasActiveSearch && !activeSummaryTags.isEmpty()) { %>
            <div class="search-active-tags" aria-label="Kriteria pencarian terdeteksi">
                <span class="search-active-label">Kriteria Terdeteksi:</span>
                <% for (String tag : activeSummaryTags) { %>
                    <span class="search-tag-pill"><%=escHtml(tag)%></span>
                <% } %>
            </div>
        <% } %>
    </section>

    <% if (hasActiveSearch) { %>
        <!-- HASIL PENCARIAN AKTIF -->
        <section class="search-results-section" id="search-results">
            <div class="search-section-head">
                <div>
                    <span class="section-kicker">HASIL PENCARIAN KATALOG</span>
                    <h2>
                        <% if (!exactMatchEmpty) { %>
                            Ditemukan <%=totalProducts%> Produk Cocok
                        <% } else { %>
                            Hasil Pencarian Langsung (0)
                        <% } %>
                    </h2>
                </div>
                <% if (totalRecommendations > 0) { %>
                    <a class="button button-outline button-small" href="#search-recommendations">Lihat <%=totalRecommendations%> Rekomendasi ↓</a>
                <% } %>
            </div>

            <% if (exactMatchEmpty) { %>
                <div class="search-fallback-banner">
                    <div class="search-fallback-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5M11 8v3m0 3h.01"/></svg>
                    </div>
                    <div class="search-fallback-copy">
                        <h3>Belum ada produk yang cocok 100% dengan kombinasi tersebut</h3>
                        <p>Tenang! Sistem kami tetap menganalisis preferensi <strong>nama, bentuk, warna, gender, dan penggunaan</strong> yang kamu cari untuk menyiapkan rekomendasi paling mendekati di bawah ini.</p>
                    </div>
                    <a class="button button-outline button-small" href="<%=context%>/products">Lihat Semua Koleksi</a>
                </div>
            <% } %>
        </section>
    <% } %>

    <% if (!exactMatchEmpty && !products.isEmpty()) { %>
        <% if (!hasActiveSearch) { %>
            <!-- DECISION SUPPORT SYSTEM (DSS) - METODE SAW -->
            <section class="dss-panel is-collapsed" id="dss-advisor" aria-label="Sistem Pendukung Keputusan Pemilihan Kacamata">
                <div class="dss-head dss-head-toggle" id="dssHeadToggle" role="button" tabindex="0" aria-expanded="false" aria-controls="dssCollapseBody">
                    <div>
                        <p class="eyebrow">DECISION SUPPORT SYSTEM · METODE SAW <span></span></p>
                        <h2>Asisten Rekomendasi <em>Kacamata Cerdas.</em></h2>
                        <p class="dss-desc">Sistem Pendukung Keputusan (SPK) berbasis metode <strong>Simple Additive Weighting (SAW)</strong> yang mengolah kecocokan bentuk wajah, kebutuhan lensa aktivitas, material frame, dan efisiensi harga untuk membantu Anda mengambil keputusan terbaik.</p>
                    </div>
                    <div class="dss-head-right">
                        <div class="dss-method-badge">
                            <span>ALGORITMA SPK</span>
                            <strong>Metode SAW</strong>
                            <small>4 Kriteria (3 Benefit · 1 Cost)</small>
                        </div>
                        <button type="button" class="dss-toggle-btn" id="dssTogglePanelBtn" aria-expanded="false" aria-controls="dssCollapseBody">
                            <span id="dssTogglePanelText">Buka Panel SAW</span>
                            <svg class="dss-toggle-chevron" viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>
                        </button>
                    </div>
                </div>

                <div class="dss-collapse-body" id="dssCollapseBody" hidden>
                <form class="dss-form" id="dssForm" onsubmit="return false;">
                    <div class="dss-field">
                        <label for="dssFace"><span>C1 · BENEFIT</span> Bentuk Wajah Anda</label>
                        <select id="dssFace" class="dark-select">
                            <option value="round" selected>Wajah Bulat (Pipi penuh, garis rahang melengkung)</option>
                            <option value="square">Wajah Kotak (Garis rahang tegas &amp; dahi lebar)</option>
                            <option value="oval">Wajah Oval (Proporsional &amp; seimbang)</option>
                            <option value="heart">Wajah Hati / Diamond (Dahi tegas, dagu meruncing)</option>
                        </select>
                    </div>

                    <div class="dss-field">
                        <label for="dssActivity"><span>C2 · BENEFIT</span> Aktivitas &amp; Kebutuhan Lensa</label>
                        <select id="dssActivity" class="dark-select">
                            <option value="screen" selected>Kerja Depan Layar / Komputer (Anti-Radiasi Blue Light)</option>
                            <option value="outdoor">Outdoor &amp; Berkendara Siang (UV400 / Polarized)</option>
                            <option value="daily">Pemakaian Harian / Baca &amp; Minus (Clear / Photochromic)</option>
                            <option value="fashion">Fashion, Hangout &amp; Tampilan Karakter</option>
                        </select>
                    </div>

                    <div class="dss-field">
                        <label for="dssMaterial"><span>C3 · BENEFIT</span> Preferensi Material &amp; Bobot</label>
                        <select id="dssMaterial" class="dark-select">
                            <option value="light" selected>Ultra-Ringan &amp; Minimalis (Titanium / Metal)</option>
                            <option value="bold">Tegas, Kokoh &amp; Klasik (Acetate / Crystal)</option>
                            <option value="hybrid">Kombinasi Fleksibel (Acetate &amp; Metal)</option>
                        </select>
                    </div>

                    <div class="dss-field">
                        <label for="dssBudget"><span>C4 · COST</span> Batas Anggaran (Budget)</label>
                        <select id="dssBudget" class="dark-select">
                            <option value="500000">Ekonomis (≤ Rp 500.000)</option>
                            <option value="580000" selected>Menengah (≤ Rp 580.000)</option>
                            <option value="750000">Premium (≤ Rp 750.000)</option>
                            <option value="1500000">Eksklusif (≤ Rp 1.500.000)</option>
                            <option value="2000000">Luxury Collection (≤ Rp 2.000.000)</option>
                            <option value="4000000">Limited Collector (≤ Rp 4.000.000)</option>
                        </select>
                    </div>

                    <div class="dss-field dss-field-wide">
                        <label for="dssWeightProfile"><span>BOBOT PREFERENSI (W)</span> Fokus Prioritas Keputusan Anda</label>
                        <select id="dssWeightProfile" class="dark-select">
                            <option value="balanced" selected>Seimbang — Wajah (30%) · Aktivitas/Lensa (30%) · Material (20%) · Harga (20%)</option>
                            <option value="eyehealth">Prioritas Kesehatan Mata &amp; Layar — Aktivitas/Lensa (45%) · Material (25%) · Wajah (15%) · Harga (15%)</option>
                            <option value="style">Prioritas Kecocokan Wajah &amp; Gaya — Wajah (45%) · Material (25%) · Aktivitas/Lensa (15%) · Harga (15%)</option>
                            <option value="budget">Prioritas Hemat Biaya (Cost) — Harga (45%) · Aktivitas/Lensa (25%) · Wajah (15%) · Material (15%)</option>
                        </select>
                    </div>

                    <div class="dss-actions">
                        <button type="button" class="button button-neon" id="dssCalcBtn">
                            Hitung Rekomendasi SPK <span>→</span>
                        </button>
                        <button type="button" class="button button-outline" id="dssToggleMatrixBtn" aria-expanded="false">
                            Lihat Tabel Matriks SAW
                        </button>
                        <button type="button" class="button button-outline" data-open-tryon>
                            Virtual Try-On Semua Frame 👓
                        </button>
                    </div>
                </form>

                <div class="dss-results-wrap" id="dssResultsWrap">
                    <div class="dss-results-header">
                        <div>
                            <span class="section-kicker">HASIL PENGOLAHAN DATA SPK</span>
                            <h3 id="dssSummaryTitle">Top 3 Rekomendasi Terbaik untuk Anda</h3>
                        </div>
                        <span class="dss-formula-tag">Rumus SAW: V<sub>i</sub> = Σ (w<sub>j</sub> × r<sub>ij</sub>)</span>
                    </div>
                    <div class="dss-top-grid" id="dssTopGrid"></div>
                </div>

                <div class="dss-matrix-wrap" id="dssMatrixWrap" hidden>
                    <div class="dss-matrix-head">
                        <div>
                            <span class="section-kicker">TRANSPARANSI ALGORITMA DSS</span>
                            <h4>Tabel Normalisasi Matriks (R) &amp; Perankingan Preferensi (V<sub>i</sub>)</h4>
                        </div>
                        <p id="dssWeightInfo">Bobot Aktif: W = [0.30, 0.30, 0.20, 0.20]</p>
                    </div>
                    <div class="admin-table-wrap">
                        <table class="admin-table dss-table">
                            <thead>
                                <tr>
                                    <th>Peringkat</th>
                                    <th>Alternatif Produk</th>
                                    <th>C1 (Wajah)<br><small>Nilai → Normalisasi r₁</small></th>
                                    <th>C2 (Aktivitas)<br><small>Nilai → Normalisasi r₂</small></th>
                                    <th>C3 (Material)<br><small>Nilai → Normalisasi r₃</small></th>
                                    <th>C4 (Harga/Cost)<br><small>Rp → Normalisasi r₄</small></th>
                                    <th>Skor SAW (V<sub>i</sub>)</th>
                                    <th>Keputusan</th>
                                </tr>
                            </thead>
                            <tbody id="dssMatrixBody"></tbody>
                        </table>
                    </div>
                </div>
                </div>
            </section>
        <% } %>

        <div class="catalog-toolbar" id="catalog-toolbar">
            <div class="catalog-filters" role="tablist" aria-label="Filter kategori dan bentuk frame">
                <button type="button" class="filter-chip active" data-filter="all">Semua<%=hasActiveSearch ? " Hasil" : " Koleksi"%></button>
                <button type="button" class="filter-chip filter-chip-limited" data-filter="limited">✦ Limited Edition</button>
                <button type="button" class="filter-chip filter-chip-luxury" data-filter="luxury">★ Luxury Edition</button>
                <button type="button" class="filter-chip" data-filter="wishlist">♥ Favorit Saya</button>
                <button type="button" class="filter-chip" data-filter="cat:pria">Frame Pria</button>
                <button type="button" class="filter-chip" data-filter="cat:wanita">Frame Wanita</button>
                <button type="button" class="filter-chip" data-filter="cat:unisex">Unisex</button>
                <button type="button" class="filter-chip" data-filter="cat:minus">Kacamata Minus</button>
                <button type="button" class="filter-chip" data-filter="cat:fashion">Kacamata Fashion</button>
                <button type="button" class="filter-chip" data-filter="cat:antiradiasi">Anti Radiasi</button>
                <button type="button" class="filter-chip" data-filter="aksesoris">Aksesoris</button>
                <% for (String shape : frameShapes) {
                    if ("aksesoris".equalsIgnoreCase(shape)) continue;
                %>
                    <button type="button" class="filter-chip" data-filter="<%=escHtml(shape.toLowerCase())%>"><%=escHtml(shape)%></button>
                <% } %>
            </div>
            <div class="catalog-sort">
                <label for="sortSelect">Urutkan:</label>
                <select id="sortSelect" aria-label="Urutkan produk">
                    <% if (hasActiveSearch) { %>
                        <option value="default" selected>Paling Relevan (Hasil Pencarian)</option>
                        <option value="dss-desc">Rekomendasi DSS (Skor SAW Tertinggi)</option>
                    <% } else { %>
                        <option value="dss-desc" selected>Rekomendasi DSS (Skor SAW Tertinggi)</option>
                        <option value="default">Pilihan Utama</option>
                    <% } %>
                    <option value="price-asc">Harga: Rendah ke Tinggi</option>
                    <option value="price-desc">Harga: Tinggi ke Rendah</option>
                    <option value="name-asc">Nama: A – Z</option>
                </select>
            </div>
        </div>

        <div class="catalog-grid" id="catalogGrid">
            <% for (Product p : products) {
                ProductImage image = productImages.get(p.getId());
                String imageUrl = resolveImageUrl(image, context);
                String shape = (p.getFrameShape() == null || p.getFrameShape().isBlank()) ? "Eyewear" : p.getFrameShape().trim();
                String color = (p.getFrameColor() == null || p.getFrameColor().isBlank()) ? "Classic" : p.getFrameColor().trim();
                String material = (p.getFrameMaterial() == null || p.getFrameMaterial().isBlank()) ? "Acetate" : p.getFrameMaterial().trim();
                String lens = (p.getLensType() == null || p.getLensType().isBlank()) ? "Standard Optical" : p.getLensType().trim();
                String genderKey = ProductSearchService.resolveGender(p);
                String genderLabel = ProductSearchService.resolveGenderLabel(p);
                String usageLabel = ProductSearchService.resolvePrimaryUsageLabel(p);
                BigDecimal priceVal = p.getPrice() == null ? BigDecimal.ZERO : p.getPrice();
                boolean inStock = p.getStockQuantity() > 0;
                boolean isAccessory = ProductSearchService.isAccessory(p);
                boolean isLimited = (p.getSku() != null && p.getSku().toUpperCase().startsWith("LEN-LTD"))
                        || priceVal.compareTo(new BigDecimal("2200000")) >= 0;
                boolean isLuxury = !isLimited && (priceVal.compareTo(new BigDecimal("1000000")) >= 0
                        || (p.getSku() != null && p.getSku().toUpperCase().startsWith("LEN-LUX")));
            %>
            <article class="eyewear-card <%=isLimited ? "is-limited" : (isLuxury ? "is-luxury" : "")%>"
                     data-tier="<%=isLimited ? "limited" : (isLuxury ? "luxury" : "standard")%>"
                     data-id="<%=p.getId()%>"
                     data-sku="<%=escHtml(p.getSku())%>"
                     data-title="<%=escHtml(p.getName())%>"
                     data-accessory="<%=isAccessory ? "true" : "false"%>"
                     data-gender="<%=escHtml(genderKey)%>"
                     data-shape="<%=escHtml(shape.toLowerCase())%>"
                     data-shape-label="<%=escHtml(shape)%>"
                     data-material="<%=escHtml(material.toLowerCase())%>"
                     data-material-label="<%=escHtml(material)%>"
                     data-lens="<%=escHtml(lens.toLowerCase())%>"
                     data-lens-label="<%=escHtml(lens)%>"
                     data-color-label="<%=escHtml(color)%>"
                     data-price="<%=priceVal.toPlainString()%>"
                     data-price-label="<%=escHtml(formatRupiah(priceVal))%>"
                     data-url="<%=context%>/product-detail?id=<%=p.getId()%>"
                     data-img="<%=escHtml(imageUrl != null ? imageUrl : "")%>"
                     data-name="<%=escHtml(p.getName().toLowerCase())%>">
                <a class="eyewear-card-media" href="<%=context%>/product-detail?id=<%=p.getId()%>">
                    <div class="eyewear-badges">
                        <% if (isAccessory) { %>
                            <span class="badge-pill badge-featured">Aksesoris Resmi</span>
                        <% } else if (hasActiveSearch) { %>
                            <span class="badge-pill badge-featured">Cocok Pencarian</span>
                        <% } else { %>
                            <span class="badge-pill badge-dss" data-dss-badge>Skor DSS: —</span>
                        <% } %>
                        <span class="badge-pill badge-stock <%=inStock ? "" : "out"%>">
                            <%=inStock ? ("Stok " + p.getStockQuantity()) : "Stok Habis"%>
                        </span>
                    </div>
                    <button type="button" class="card-wishlist-btn" data-wishlist-btn data-wishlist-sku="<%=escHtml(p.getSku())%>" aria-label="Simpan <%=escHtml(p.getName())%> ke favorit" aria-pressed="false" title="Simpan ke Favorit">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20.8 8.8c0 5.1-8.8 11-8.8 11s-8.8-5.9-8.8-11A4.7 4.7 0 0 1 12 6.4a4.7 4.7 0 0 1 8.8 2.4Z"/></svg>
                    </button>

                    <% if (imageUrl != null) { %>
                        <img src="<%=escHtml(imageUrl)%>"
                             alt="<%=escHtml(image.getAltText() == null ? p.getName() : image.getAltText())%>"
                             loading="lazy"
                             onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
                        <div class="eyewear-placeholder" style="display:none;">
                            <svg viewBox="0 0 54 30" aria-hidden="true"><path d="M3 8h8l3 2h6a7 7 0 1 1 0 11h-5a7 7 0 0 1-7-7V9M51 8h-8l-3 2h-6a7 7 0 1 0 0 11h5a7 7 0 0 0 7-7V9M23 13h8"/></svg>
                            <span>Lensa.in</span>
                        </div>
                    <% } else { %>
                        <div class="eyewear-placeholder">
                            <svg viewBox="0 0 54 30" aria-hidden="true"><path d="M3 8h8l3 2h6a7 7 0 1 1 0 11h-5a7 7 0 0 1-7-7V9M51 8h-8l-3 2h-6a7 7 0 1 0 0 11h5a7 7 0 0 0 7-7V9M23 13h8"/></svg>
                            <span>Lensa.in</span>
                        </div>
                    <% } %>
                </a>

                <div class="eyewear-card-body">
                    <p class="eyewear-sku"><%=escHtml(p.getSku())%> · <%=escHtml(genderLabel)%></p>
                    <h2 class="eyewear-title">
                        <a href="<%=context%>/product-detail?id=<%=p.getId()%>"><%=escHtml(p.getName())%></a>
                    </h2>
                    <div class="eyewear-specs">
                        <% if (isLimited) { %>
                            <span class="spec-tag spec-tag-limited">✦ Limited Edition</span>
                        <% } else if (isLuxury) { %>
                            <span class="spec-tag spec-tag-lux">★ Luxury Edition</span>
                        <% } %>
                        <span class="spec-tag"><%=escHtml(shape)%></span>
                        <span class="spec-tag"><%=escHtml(color)%></span>
                        <span class="spec-tag"><%=escHtml(genderLabel)%></span>
                        <span class="spec-tag"><%=escHtml(usageLabel)%></span>
                        <span class="spec-tag"><%=escHtml(lens)%></span>
                    </div>
                    <p class="eyewear-dss-reason" data-dss-reason></p>
                    <div class="eyewear-card-footer">
                        <div class="eyewear-price-wrap">
                            <span class="eyewear-price-label">Harga</span>
                            <span class="eyewear-price"><%=formatRupiah(priceVal)%></span>
                            <% if (p.getCompareAtPrice() != null && p.getCompareAtPrice().compareTo(priceVal) > 0) { %>
                                <span class="eyewear-compare"><%=formatRupiah(p.getCompareAtPrice())%></span>
                            <% } %>
                        </div>
                        <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap">
                            <% if (!isAccessory) { %>
                            <button type="button" class="btn-tryon-card" data-open-tryon data-tryon-sku="<%=escHtml(p.getSku())%>" data-tryon-title="<%=escHtml(p.getName())%>">
                                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="6.5" cy="14" r="3.5"/><circle cx="17.5" cy="14" r="3.5"/><path d="M10 14h4M3 13l-1-2M21 13l1-2"/></svg>
                                Try-On
                            </button>
                            <% } %>
                            <a href="<%=context%>/product-detail?id=<%=p.getId()%>" class="button button-neon eyewear-cta">
                                Detail <span>→</span>
                            </a>
                        </div>
                    </div>
                </div>
            </article>
            <% } %>
        </div>
    <% } else if (!hasActiveSearch) { %>
        <div class="account-empty">
            <span class="empty-icon">
                <svg viewBox="0 0 48 48" aria-hidden="true">
                    <path d="M6 20h8l3 3h6a7 7 0 1 1 0 11h-5a7 7 0 0 1-7-7v-5m31-2h-8l-3 3h-6a7 7 0 1 0 0 11h5a7 7 0 0 0 7-7v-5M21 25h6"/>
                </svg>
            </span>
            <h3>Produk belum tersedia</h3>
            <p>Saat ini belum ada produk aktif di katalog.</p>
            <a class="button button-neon" href="<%=context%>/">Kembali ke Beranda <span>→</span></a>
        </div>
    <% } %>

    <!-- REKOMENDASI OTOMATIS BERDASARKAN PENCARIAN -->
    <% if (hasActiveSearch && !recommendedProducts.isEmpty()) { %>
        <section class="rec-panel" id="search-recommendations" aria-label="Rekomendasi Produk Berdasarkan Pencarian">
            <div class="rec-head">
                <div>
                    <p class="eyebrow">SMART RECOMMENDATION ENGINE · BERDASARKAN PENCARIANMU <span></span></p>
                    <h2>
                        <% if (exactMatchEmpty) { %>
                            Rekomendasi Alternatif <em>Paling Mendekati.</em>
                        <% } else { %>
                            Rekomendasi Serupa <em>Untukmu.</em>
                        <% } %>
                    </h2>
                    <p class="rec-desc">
                        Dipilih otomatis dari kemiripan <strong>nama, bentuk frame, warna, jenis kelamin, dan jenis penggunaan</strong> berdasarkan pencarianmu.
                    </p>
                </div>
                <div class="rec-head-actions">
                    <span class="catalog-count-pill"><i></i> <%=totalRecommendations%> Rekomendasi</span>
                    <a class="button button-outline button-small" href="<%=context%>/products#dss-advisor">Buka DSS SAW Lengkap</a>
                </div>
            </div>

            <div class="rec-grid">
                <% for (RecommendedProduct rec : recommendedProducts) {
                    Product rp = rec.product();
                    ProductImage rImage = productImages.get(rp.getId());
                    String rImageUrl = resolveImageUrl(rImage, context);
                    String rShape = (rp.getFrameShape() == null || rp.getFrameShape().isBlank()) ? "Eyewear" : rp.getFrameShape().trim();
                    String rColor = (rp.getFrameColor() == null || rp.getFrameColor().isBlank()) ? "Classic" : rp.getFrameColor().trim();
                    String rGender = ProductSearchService.resolveGenderLabel(rp);
                    String rUsage = ProductSearchService.resolvePrimaryUsageLabel(rp);
                    BigDecimal rPrice = rp.getPrice() == null ? BigDecimal.ZERO : rp.getPrice();
                    boolean rInStock = rp.getStockQuantity() > 0;
                    boolean rIsAccessory = ProductSearchService.isAccessory(rp);
                %>
                <article class="eyewear-card rec-card">
                    <a class="eyewear-card-media" href="<%=context%>/product-detail?id=<%=rp.getId()%>">
                        <div class="eyewear-badges">
                            <span class="badge-pill rec-match-pill"><%=rec.matchPercent()%>% · <%=escHtml(rec.headlineBadge())%></span>
                            <span class="badge-pill badge-stock <%=rInStock ? "" : "out"%>">
                                <%=rInStock ? ("Stok " + rp.getStockQuantity()) : "Stok Habis"%>
                            </span>
                        </div>
                        <button type="button" class="card-wishlist-btn" data-wishlist-btn data-wishlist-sku="<%=escHtml(rp.getSku())%>" aria-label="Simpan <%=escHtml(rp.getName())%> ke favorit" aria-pressed="false" title="Simpan ke Favorit">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20.8 8.8c0 5.1-8.8 11-8.8 11s-8.8-5.9-8.8-11A4.7 4.7 0 0 1 12 6.4a4.7 4.7 0 0 1 8.8 2.4Z"/></svg>
                        </button>
                        <% if (rImageUrl != null) { %>
                            <img src="<%=escHtml(rImageUrl)%>"
                                 alt="<%=escHtml(rImage.getAltText() == null ? rp.getName() : rImage.getAltText())%>"
                                 loading="lazy"
                                 onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
                            <div class="eyewear-placeholder" style="display:none;">
                                <svg viewBox="0 0 54 30" aria-hidden="true"><path d="M3 8h8l3 2h6a7 7 0 1 1 0 11h-5a7 7 0 0 1-7-7V9M51 8h-8l-3 2h-6a7 7 0 1 0 0 11h5a7 7 0 0 0 7-7V9M23 13h8"/></svg>
                                <span>Lensa.in</span>
                            </div>
                        <% } else { %>
                            <div class="eyewear-placeholder">
                                <svg viewBox="0 0 54 30" aria-hidden="true"><path d="M3 8h8l3 2h6a7 7 0 1 1 0 11h-5a7 7 0 0 1-7-7V9M51 8h-8l-3 2h-6a7 7 0 1 0 0 11h5a7 7 0 0 0 7-7V9M23 13h8"/></svg>
                                <span>Lensa.in</span>
                            </div>
                        <% } %>
                    </a>

                    <div class="eyewear-card-body">
                        <p class="eyewear-sku"><%=escHtml(rp.getSku())%> · <%=escHtml(rGender)%></p>
                        <h3 class="eyewear-title">
                            <a href="<%=context%>/product-detail?id=<%=rp.getId()%>"><%=escHtml(rp.getName())%></a>
                        </h3>

                        <% if (rec.matchedFactors() != null && !rec.matchedFactors().isEmpty()) { %>
                            <div class="rec-factors">
                                <% for (String factor : rec.matchedFactors()) { %>
                                    <span class="rec-factor-pill">✓ <%=escHtml(factor)%></span>
                                <% } %>
                            </div>
                        <% } %>

                        <div class="eyewear-specs">
                            <span class="spec-tag"><%=escHtml(rShape)%></span>
                            <span class="spec-tag"><%=escHtml(rColor)%></span>
                            <span class="spec-tag"><%=escHtml(rUsage)%></span>
                        </div>

                        <p class="rec-reason"><%=escHtml(rec.reason())%></p>

                        <div class="eyewear-card-footer">
                            <div class="eyewear-price-wrap">
                                <span class="eyewear-price-label">Harga</span>
                                <span class="eyewear-price"><%=formatRupiah(rPrice)%></span>
                                <% if (rp.getCompareAtPrice() != null && rp.getCompareAtPrice().compareTo(rPrice) > 0) { %>
                                    <span class="eyewear-compare"><%=formatRupiah(rp.getCompareAtPrice())%></span>
                                <% } %>
                            </div>
                            <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap">
                                <% if (!rIsAccessory) { %>
                                <button type="button" class="btn-tryon-card" data-open-tryon data-tryon-sku="<%=escHtml(rp.getSku())%>" data-tryon-title="<%=escHtml(rp.getName())%>">
                                    <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="6.5" cy="14" r="3.5"/><circle cx="17.5" cy="14" r="3.5"/><path d="M10 14h4M3 13l-1-2M21 13l1-2"/></svg>
                                    Try-On
                                </button>
                                <% } %>
                                <a href="<%=context%>/product-detail?id=<%=rp.getId()%>" class="button button-neon eyewear-cta">
                                    Detail <span>→</span>
                                </a>
                            </div>
                        </div>
                    </div>
                </article>
                <% } %>
            </div>
        </section>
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

<script src="<%=context%>/assets/js/wishlist.js?v=wl-1"></script>
<script>
    (function () {
        const grid = document.getElementById('catalogGrid');
        if (!grid) return;
        const cards = Array.from(grid.querySelectorAll('.eyewear-card'));
        const chips = Array.from(document.querySelectorAll('.filter-chip'));
        const sortSelect = document.getElementById('sortSelect');
        const visibleCount = document.getElementById('visibleCount');

        // DSS Controls
        const faceSelect = document.getElementById('dssFace');
        const activitySelect = document.getElementById('dssActivity');
        const materialSelect = document.getElementById('dssMaterial');
        const budgetSelect = document.getElementById('dssBudget');
        const weightSelect = document.getElementById('dssWeightProfile');
        const calcBtn = document.getElementById('dssCalcBtn');
        const toggleMatrixBtn = document.getElementById('dssToggleMatrixBtn');
        const topGrid = document.getElementById('dssTopGrid');
        const matrixWrap = document.getElementById('dssMatrixWrap');
        const matrixBody = document.getElementById('dssMatrixBody');
        const weightInfo = document.getElementById('dssWeightInfo');

        let activeFilter = 'all';

        // 1. Fungsi Penilaian Kriteria C1: Kecocokan Bentuk Wajah (Benefit: 1 - 100)
        function scoreFaceShape(face, frameShape) {
            const s = (frameShape || '').toLowerCase();
            const map = {
                round: {
                    'rectangle': 96, 'square': 95, 'hexagonal': 95, 'geometric': 94,
                    'navigator': 93, 'half-rim': 92, 'cat-eye': 92, 'wayfarer': 90,
                    'shield': 89, 'browline': 88, 'butterfly': 86, 'aviator': 82,
                    'rimless': 78, 'oval': 65, 'round': 58
                },
                square: {
                    'round': 96, 'oval': 95, 'aviator': 94, 'butterfly': 93,
                    'rimless': 91, 'cat-eye': 89, 'browline': 86, 'half-rim': 84,
                    'navigator': 82, 'wayfarer': 78, 'shield': 75, 'hexagonal': 70,
                    'geometric': 68, 'rectangle': 64, 'square': 58
                },
                oval: {
                    'rectangle': 95, 'square': 93, 'geometric': 94, 'hexagonal': 95,
                    'cat-eye': 95, 'butterfly': 94, 'wayfarer': 94, 'browline': 93,
                    'navigator': 95, 'shield': 92, 'half-rim': 93, 'rimless': 94,
                    'aviator': 94, 'oval': 91, 'round': 92
                },
                heart: {
                    'cat-eye': 96, 'butterfly': 95, 'aviator': 94, 'rimless': 94,
                    'oval': 93, 'round': 91, 'half-rim': 89, 'browline': 87,
                    'hexagonal': 86, 'geometric': 84, 'navigator': 82,
                    'rectangle': 80, 'wayfarer': 78, 'shield': 74, 'square': 70
                }
            };
            const table = map[face] || map.oval;
            for (const key of Object.keys(table)) {
                if (s.includes(key)) return table[key];
            }
            return 82;
        }

        // 2. Fungsi Penilaian Kriteria C2: Kecocokan Aktivitas & Lensa (Benefit: 1 - 100)
        function scoreActivity(activity, lensType, frameShape) {
            const l = (lensType || '').toLowerCase();
            const s = (frameShape || '').toLowerCase();
            if (activity === 'screen') {
                if (l.includes('blue light')) return 98;
                if (l.includes('anti-reflective') || l.includes('photochromic')) return 88;
                if (l.includes('clear') || l.includes('single vision')) return 80;
                return 60;
            }
            if (activity === 'outdoor') {
                if (l.includes('polarized') || l.includes('uv400') || l.includes('smoke')) return 98;
                if (l.includes('photochromic')) return 90;
                if (s.includes('aviator') || s.includes('wayfarer')) return 84;
                return 65;
            }
            if (activity === 'daily') {
                if (l.includes('single vision') || l.includes('clear') || l.includes('minus')) return 96;
                if (l.includes('anti-reflective') || l.includes('photochromic') || l.includes('blue light')) return 91;
                return 70;
            }
            if (s.includes('cat-eye') || s.includes('aviator') || s.includes('wayfarer') || s.includes('geometric') || s.includes('browline')) return 95;
            return 86;
        }

        // 3. Fungsi Penilaian Kriteria C3: Kenyamanan Material (Benefit: 1 - 100)
        function scoreMaterial(pref, material) {
            const m = (material || '').toLowerCase();
            if (pref === 'light') {
                if (m.includes('titanium')) return 98;
                if (m.includes('stainless') || m.includes('metal')) return 93;
                if (m.includes('crystal')) return 84;
                return 74;
            }
            if (pref === 'bold') {
                if (m.includes('acetate') || m.includes('crystal')) return 96;
                return 76;
            }
            if (m.includes('&') || (m.includes('acetate') && m.includes('metal')) || m.includes('stainless')) return 96;
            if (m.includes('titanium') || m.includes('acetate')) return 88;
            return 82;
        }

        // 4. Bobot Kriteria SAW (w1 + w2 + w3 + w4 = 1.00)
        function getWeights(profile) {
            switch (profile) {
                case 'eyehealth': return [0.15, 0.45, 0.25, 0.15];
                case 'style':     return [0.45, 0.15, 0.25, 0.15];
                case 'budget':    return [0.15, 0.25, 0.15, 0.45];
                default:          return [0.30, 0.30, 0.20, 0.20];
            }
        }

        function buildReason(face, activity, item) {
            const faceLabels = { round: 'wajah bulat', square: 'wajah kotak', oval: 'wajah oval', heart: 'wajah hati/diamond' };
            const actLabels = {
                screen: 'aktivitas layar/komputer',
                outdoor: 'aktivitas outdoor & terik',
                daily: 'pemakaian harian/baca',
                fashion: 'gaya fashion & hangout'
            };
            return 'Proporsi frame ' + item.shapeLabel + ' memberi keseimbangan visual pada ' + (faceLabels[face] || 'wajah Anda') +
                   ', didukung lensa ' + item.lensLabel + ' untuk ' + (actLabels[activity] || 'aktivitas Anda') +
                   ' serta material ' + item.materialLabel + '.';
        }

        function runDssSawCalculation() {
            const face = faceSelect ? faceSelect.value : 'round';
            const activity = activitySelect ? activitySelect.value : 'screen';
            const matPref = materialSelect ? materialSelect.value : 'light';
            const budget = budgetSelect ? parseFloat(budgetSelect.value) : 580000;
            const wProfile = weightSelect ? weightSelect.value : 'balanced';
            const [w1, w2, w3, w4] = getWeights(wProfile);

            if (weightInfo) {
                weightInfo.textContent = 'Bobot Aktif: W = [C1 Wajah: ' + Math.round(w1 * 100) + '%, C2 Aktivitas: ' +
                    Math.round(w2 * 100) + '%, C3 Material: ' + Math.round(w3 * 100) + '%, C4 Harga: ' + Math.round(w4 * 100) + '%]';
            }

            const eyewearCards = cards.filter(card => card.dataset.accessory !== 'true');
            cards.filter(card => card.dataset.accessory === 'true').forEach(card => {
                card.dataset.dssScore = '0.1';
                const reasonEl = card.querySelector('[data-dss-reason]');
                if (reasonEl) {
                    reasonEl.textContent = 'Perlengkapan perawatan dan penyimpanan resmi untuk menjaga kualitas koleksi eyewear Lensa.in Anda.';
                }
            });

            const items = eyewearCards.map((card, idx) => {
                const price = parseFloat(card.dataset.price || '500000');
                const c1 = scoreFaceShape(face, card.dataset.shape || '');
                const c2 = scoreActivity(activity, card.dataset.lens || '', card.dataset.shape || '');
                const c3 = scoreMaterial(matPref, card.dataset.material || '');
                const effectiveCost = price <= budget ? price : price * (1 + ((price - budget) / budget) * 0.65);

                return {
                    card,
                    idx,
                    id: card.dataset.id,
                    sku: card.dataset.sku || '',
                    title: card.dataset.title || '',
                    shapeLabel: card.dataset.shapeLabel || '',
                    materialLabel: card.dataset.materialLabel || '',
                    lensLabel: card.dataset.lensLabel || '',
                    colorLabel: card.dataset.colorLabel || '',
                    price,
                    priceLabel: card.dataset.priceLabel || '',
                    url: card.dataset.url || '#',
                    img: card.dataset.img || '',
                    c1, c2, c3,
                    c4Cost: effectiveCost
                };
            });

            if (!items.length) {
                applyFilterAndSort();
                return;
            }

            const maxC1 = Math.max(...items.map(i => i.c1), 1);
            const maxC2 = Math.max(...items.map(i => i.c2), 1);
            const maxC3 = Math.max(...items.map(i => i.c3), 1);
            const minC4 = Math.min(...items.map(i => i.c4Cost), 1);

            items.forEach(item => {
                item.r1 = item.c1 / maxC1;
                item.r2 = item.c2 / maxC2;
                item.r3 = item.c3 / maxC3;
                item.r4 = minC4 / item.c4Cost;

                item.score = (w1 * item.r1) + (w2 * item.r2) + (w3 * item.r3) + (w4 * item.r4);
                item.pct = Math.round(item.score * 1000) / 10;
                item.reason = buildReason(face, activity, item);
            });

            const ranked = [...items].sort((a, b) => b.score - a.score);
            ranked.forEach((item, index) => {
                item.rank = index + 1;
                item.card.dataset.dssScore = String(item.score);
                item.card.dataset.dssRank = String(item.rank);

                const badge = item.card.querySelector('[data-dss-badge]');
                if (badge) {
                    badge.textContent = 'Rank #' + item.rank + ' · ' + item.pct.toFixed(1) + '% Cocok';
                    badge.classList.toggle('is-top', item.rank <= 3);
                }
                const reasonEl = item.card.querySelector('[data-dss-reason]');
                if (reasonEl) {
                    reasonEl.textContent = item.reason;
                }
            });

            function escJsHtml(value) {
                return String(value == null ? '' : value)
                    .replace(/&/g, '&amp;')
                    .replace(/</g, '&lt;')
                    .replace(/>/g, '&gt;')
                    .replace(/"/g, '&quot;')
                    .replace(/'/g, '&#39;');
            }

            if (topGrid) {
                topGrid.innerHTML = ranked.slice(0, 3).map(item => {
                    const statusLabel = item.rank === 1 ? 'REKOMENDASI UTAMA (#1)' : (item.rank === 2 ? 'ALTERNATIF TERBAIK (#2)' : 'PILIHAN SESUAI (#3)');
                    const safeTitle = escJsHtml(item.title);
                    const safeSku = escJsHtml(item.sku);
                    const safeShape = escJsHtml(item.shapeLabel);
                    const safePrice = escJsHtml(item.priceLabel);
                    const safeReason = escJsHtml(item.reason);
                    const safeImg = escJsHtml(item.img);
                    const safeUrl = escJsHtml(item.url);
                    return '<article class="dss-rec-card ' + (item.rank === 1 ? 'rank-1' : '') + '">' +
                        '<div class="dss-rec-top">' +
                            '<span class="dss-rank-pill">' + statusLabel + '</span>' +
                            '<strong class="dss-score-pill">Skor SAW: ' + item.pct.toFixed(1) + '%</strong>' +
                        '</div>' +
                        '<div class="dss-rec-media">' +
                            (item.img ? '<img src="' + safeImg + '" alt="' + safeTitle + '" loading="lazy">' : '') +
                            '<div class="dss-rec-meta">' +
                                '<small>' + safeSku + ' · ' + safeShape + '</small>' +
                                '<h4><a href="' + safeUrl + '">' + safeTitle + '</a></h4>' +
                                '<span class="dss-rec-price">' + safePrice + '</span>' +
                            '</div>' +
                        '</div>' +
                        '<p class="dss-rec-reason">' + safeReason + '</p>' +
                        '<div class="dss-bars">' +
                            '<div class="dss-bar-item"><span>Wajah (r₁: ' + item.r1.toFixed(2) + ')</span><div class="dss-bar-track"><i style="width:' + Math.round(item.r1 * 100) + '%"></i></div></div>' +
                            '<div class="dss-bar-item"><span>Lensa (r₂: ' + item.r2.toFixed(2) + ')</span><div class="dss-bar-track"><i style="width:' + Math.round(item.r2 * 100) + '%"></i></div></div>' +
                            '<div class="dss-bar-item"><span>Material (r₃: ' + item.r3.toFixed(2) + ')</span><div class="dss-bar-track"><i style="width:' + Math.round(item.r3 * 100) + '%"></i></div></div>' +
                            '<div class="dss-bar-item"><span>Efisiensi Harga (r₄: ' + item.r4.toFixed(2) + ')</span><div class="dss-bar-track"><i style="width:' + Math.round(item.r4 * 100) + '%"></i></div></div>' +
                        '</div>' +
                        '<div style="display:flex;gap:8px;margin-top:auto">' +
                            '<button type="button" class="btn-tryon-card" data-open-tryon data-tryon-sku="' + safeSku + '" style="flex:1;justify-content:center">Try-On 👓</button>' +
                            '<a href="' + safeUrl + '" class="button ' + (item.rank === 1 ? 'button-neon' : 'button-outline') + ' dss-rec-cta" style="flex:1.3">Pilih Frame <span>→</span></a>' +
                        '</div>' +
                    '</article>';
                }).join('');
            }

            if (matrixBody) {
                matrixBody.innerHTML = ranked.map(item => {
                    const dec = item.rank === 1 ? 'Sangat Direkomendasikan' : (item.rank <= 3 ? 'Direkomendasikan' : 'Alternatif');
                    const pillClass = item.rank <= 3 ? 'ok' : 'muted';
                    return '<tr>' +
                        '<td><strong>#' + item.rank + '</strong></td>' +
                        '<td><strong>' + escJsHtml(item.title) + '</strong><br><small style="color:#9ca292">' + escJsHtml(item.shapeLabel) + ' · ' + escJsHtml(item.lensLabel) + '</small></td>' +
                        '<td>' + item.c1 + ' → <strong>' + item.r1.toFixed(3) + '</strong></td>' +
                        '<td>' + item.c2 + ' → <strong>' + item.r2.toFixed(3) + '</strong></td>' +
                        '<td>' + item.c3 + ' → <strong>' + item.r3.toFixed(3) + '</strong></td>' +
                        '<td>' + escJsHtml(item.priceLabel) + ' → <strong>' + item.r4.toFixed(3) + '</strong></td>' +
                        '<td><strong style="color:var(--neon)">' + item.score.toFixed(4) + ' (' + item.pct.toFixed(1) + '%)</strong></td>' +
                        '<td><span class="admin-badge-pill ' + pillClass + '">' + dec + '</span></td>' +
                    '</tr>';
                }).join('');
            }

            applyFilterAndSort();
        }

        function matchesCategoryFilter(card, filter) {
            if (filter === 'all') return true;
            const shape = (card.getAttribute('data-shape') || '').toLowerCase();
            const sku = (card.getAttribute('data-sku') || '').toUpperCase();
            const lens = (card.getAttribute('data-lens') || '').toLowerCase();
            const gender = (card.getAttribute('data-gender') || '').toLowerCase();
            const tier = (card.getAttribute('data-tier') || '').toLowerCase();
            const isAcc = card.getAttribute('data-accessory') === 'true';
            if (filter === 'limited') return tier === 'limited';
            if (filter === 'luxury') return tier === 'luxury';
            if (filter === 'wishlist') {
                return window.LensaWishlist ? window.LensaWishlist.has(sku) : false;
            }
            if (filter === 'aksesoris') return isAcc || shape === 'aksesoris' || sku.startsWith('LEN-ACC');
            if (filter === 'cat:pria') return !isAcc && (gender === 'pria' || gender === 'unisex');
            if (filter === 'cat:wanita') return !isAcc && (gender === 'wanita' || gender === 'unisex');
            if (filter === 'cat:unisex') return !isAcc && gender === 'unisex';
            if (filter === 'cat:minus') return lens.includes('single vision') || lens.includes('clear') || lens.includes('minus') || lens.includes('anti-reflective');
            if (filter === 'cat:fashion') return sku.startsWith('LEN-SUN') || lens.includes('polarized') || lens.includes('smoke');
            if (filter === 'cat:antiradiasi') return sku.startsWith('LEN-BLU') || lens.includes('blue light');
            return shape === filter;
        }

        function applyFilterAndSort() {
            const sortVal = sortSelect ? sortSelect.value : 'dss-desc';
            let count = 0;

            cards.forEach(card => {
                const match = matchesCategoryFilter(card, activeFilter);
                card.style.display = match ? '' : 'none';
                if (match) count++;
            });

            if (visibleCount) visibleCount.textContent = count;

            if (sortVal === 'default') return;

            const sorted = [...cards].sort((a, b) => {
                if (sortVal === 'dss-desc') {
                    return parseFloat(b.dataset.dssScore || '0') - parseFloat(a.dataset.dssScore || '0');
                }
                if (sortVal === 'price-asc') {
                    return parseFloat(a.dataset.price || '0') - parseFloat(b.dataset.price || '0');
                }
                if (sortVal === 'price-desc') {
                    return parseFloat(b.dataset.price || '0') - parseFloat(a.dataset.price || '0');
                }
                if (sortVal === 'name-asc') {
                    return (a.dataset.name || '').localeCompare(b.dataset.name || '');
                }
                return 0;
            });

            sorted.forEach(card => grid.appendChild(card));
        }

        function selectFilterChip(filterVal) {
            activeFilter = filterVal || 'all';
            chips.forEach(c => {
                c.classList.toggle('active', c.getAttribute('data-filter') === activeFilter);
            });
            applyFilterAndSort();
        }

        chips.forEach(chip => {
            chip.addEventListener('click', () => {
                selectFilterChip(chip.getAttribute('data-filter') || 'all');
            });
        });

        if (sortSelect) {
            sortSelect.addEventListener('change', applyFilterAndSort);
        }

        [faceSelect, activitySelect, materialSelect, budgetSelect, weightSelect].forEach(sel => {
            if (sel) sel.addEventListener('change', runDssSawCalculation);
        });

        if (calcBtn) {
            calcBtn.addEventListener('click', () => {
                if (sortSelect) sortSelect.value = 'dss-desc';
                runDssSawCalculation();
                document.getElementById('dssResultsWrap')?.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
            });
        }

        // Toggle Buka/Tutup Panel DSS Metode SAW
        const dssPanel = document.getElementById('dss-advisor');
        const dssHeadToggle = document.getElementById('dssHeadToggle');
        const dssTogglePanelBtn = document.getElementById('dssTogglePanelBtn');
        const dssTogglePanelText = document.getElementById('dssTogglePanelText');
        const dssCollapseBody = document.getElementById('dssCollapseBody');

        function setDssPanelOpen(open) {
            if (!dssPanel || !dssCollapseBody) return;
            dssCollapseBody.hidden = !open;
            dssPanel.classList.toggle('is-collapsed', !open);
            if (dssHeadToggle) dssHeadToggle.setAttribute('aria-expanded', open ? 'true' : 'false');
            if (dssTogglePanelBtn) dssTogglePanelBtn.setAttribute('aria-expanded', open ? 'true' : 'false');
            if (dssTogglePanelText) dssTogglePanelText.textContent = open ? 'Tutup Panel SAW' : 'Buka Panel SAW';
        }

        if (dssHeadToggle) {
            dssHeadToggle.addEventListener('click', (e) => {
                if (e.target.closest('button') && e.target.closest('button') !== dssTogglePanelBtn) return;
                setDssPanelOpen(dssCollapseBody ? dssCollapseBody.hidden : true);
            });
            dssHeadToggle.addEventListener('keydown', (e) => {
                if (e.key === 'Enter' || e.key === ' ') {
                    e.preventDefault();
                    setDssPanelOpen(dssCollapseBody ? dssCollapseBody.hidden : true);
                }
            });
        }

        document.querySelectorAll('a[href="#dss-advisor"]').forEach(link => {
            link.addEventListener('click', () => {
                setDssPanelOpen(true);
            });
        });

        if (window.location.hash === '#dss-advisor') {
            setDssPanelOpen(true);
        }

        if (toggleMatrixBtn && matrixWrap) {
            toggleMatrixBtn.addEventListener('click', () => {
                const open = matrixWrap.hidden;
                matrixWrap.hidden = !open;
                toggleMatrixBtn.setAttribute('aria-expanded', open ? 'true' : 'false');
                toggleMatrixBtn.textContent = open ? 'Sembunyikan Tabel Matriks SAW' : 'Lihat Tabel Matriks SAW';
            });
        }

        runDssSawCalculation();

        const urlCat = new URLSearchParams(window.location.search).get('cat');
        if (urlCat) {
            const catMap = {
                wishlist: 'wishlist',
                aksesoris: 'aksesoris',
                pria: 'cat:pria',
                wanita: 'cat:wanita',
                unisex: 'cat:unisex',
                minus: 'cat:minus',
                fashion: 'cat:fashion',
                antiradiasi: 'cat:antiradiasi'
            };
            const targetFilter = catMap[urlCat.toLowerCase()] || urlCat.toLowerCase();
            selectFilterChip(targetFilter);
            document.getElementById('catalog-toolbar')?.scrollIntoView({ behavior: 'smooth', block: 'start' });
        }

        window.addEventListener('lensain:wishlist-changed', function () {
            if (activeFilter === 'wishlist') applyFilterAndSort();
        });
    })();
</script>
<%@ include file="/WEB-INF/jspf/virtual-tryon.jspf" %>
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
