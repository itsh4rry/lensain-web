<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.Map" %>
<%@ page import="com.lensain.model.CartItem" %>
<%
    String context = request.getContextPath();
    boolean isLoggedIn = session.getAttribute("userId") != null;
    Map<String, CartItem> cart = (Map<String, CartItem>) session.getAttribute("cart");
    int cartCount = 0;
    if (cart != null) for (CartItem item : cart.values()) if (item != null) cartCount += item.getQuantity();
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#0b0d09">
    <title>Lensa.in — Lihat Jelas, Tampil Bebas</title>
    <link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Manrope:ital,wght@0,400;0,500;0,600;0,700;0,800;1,700;1,800&display=swap" rel="stylesheet">
    <link href="<%=context%>/assets/css/style.css?v=mobile-full-1" rel="stylesheet">
</head>
<body class="home-page">
<div class="home-stage">
<header class="site-header">
    <a class="brand" href="<%=context%>/" aria-label="Lensa.in — Beranda">
        <svg class="brand-mark-svg" viewBox="0 0 64 40" aria-hidden="true">
            <circle class="mark-ring" cx="19" cy="24" r="10.5"/>
            <circle class="mark-ring" cx="46" cy="24" r="10.5"/>
            <path class="mark-bridge" d="M29.2 21.5c1.8-1.6 4.8-1.6 6.6 0"/>
            <path class="mark-brow-white" d="M7.5 21.5 19.5 4.5h4.8L12.3 21.5Z"/>
            <path class="mark-brow-neon" d="M23.5 4.5h2L13.5 21.5h-2Z"/>
            <path class="mark-glint-neon" d="M48 20.5h3.2L47.2 27H44Z"/>
        </svg>
        <span class="brand-word"><b>lensa<span>.in</span></b><small>OPTIK &amp; EYEWEAR</small></span>
    </a>
    <nav class="main-nav" aria-label="Navigasi utama">
        <a class="nav-active" href="<%=context%>/">Beranda</a>
        <a href="#koleksi">Koleksi</a>
        <a href="<%=context%>/products">Semua Produk</a>
        <a href="<%=context%>/products#dss-advisor">Rekomendasi DSS</a>
        <a href="#" data-open-tryon>Virtual Try-On</a>
        <a href="<%=context%>/about.jsp">Tentang Kami</a>
    </nav>
    <div class="header-actions">
        <form class="search-box" action="<%=context%>/products" method="get" role="search">
            <button type="submit" aria-label="Cari produk"><svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.8" cy="10.8" r="6.8"/><path d="m16 16 5 5"/></svg></button>
            <input type="search" name="q" maxlength="100" placeholder="Cari nama, bentuk, warna, gender, penggunaan..." aria-label="Cari produk">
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

<main>
    <section class="hero">
        <div class="hero-copy">
            <p class="eyebrow">OPTIK &amp; EYEWEAR <span></span></p>
            <h1>Lihat Jelas,<br><em>Tampil Bebas.</em></h1>
            <p class="hero-description">Temukan koleksi kacamata modern, nyaman, dan sesuai<br>dengan gaya hidupmu hanya di <strong>Lensa.in.</strong></p>
            <div class="hero-actions">
                <a class="button button-neon hero-cta" href="<%=context%>/products"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 8h12l1 12H5L6 8Z"/><path d="M9 9V6a3 3 0 0 1 6 0v3"/></svg> Jelajahi Koleksi <span class="arrow">→</span></a>
                <a class="button button-video" href="#video-showcase" id="hero-watch-video"><span class="play-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><polygon points="9,7 17,12 9,17"/></svg></span> Lihat Video</a>
            </div>
            <div class="hero-benefits">
                <div class="benefit"><span class="benefit-icon"><svg viewBox="0 0 32 32" aria-hidden="true"><circle cx="10" cy="18" r="5"/><circle cx="22" cy="18" r="5"/><path d="M15 17.5h2M5 16.5c-1 0-2-.5-2-1.5M27 16.5c1 0 2-.5 2-1.5"/></svg></span><span><strong>Koleksi Lengkap</strong><small>Beragam model &amp; gaya</small></span></div>
                <div class="benefit"><span class="benefit-icon"><svg viewBox="0 0 32 32" aria-hidden="true"><path d="m16 4 10 3.8v7.4c0 6.4-4.5 10.2-10 12.8-5.5-2.6-10-6.4-10-12.8V7.8L16 4Z"/><path d="m11.5 16 3 3 6.5-6.5"/></svg></span><span><strong>Kualitas Terpercaya</strong><small>Material premium</small></span></div>
                <div class="benefit"><span class="benefit-icon"><svg viewBox="0 0 32 32" aria-hidden="true"><path d="M4 10h14v11H4zM18 14h4.5l4.5 4.5V21H18z"/><circle cx="9" cy="23.5" r="2.5"/><circle cx="22.5" cy="23.5" r="2.5"/><path d="M1.5 13.5h6M.5 17h5"/></svg></span><span><strong>Pengiriman Cepat</strong><small>Ke seluruh Indonesia</small></span></div>
            </div>
        </div>
        <a class="hero-visual" href="<%=context%>/products" aria-label="Lihat produk Astra Classic">
            <div class="hero-glow"></div>
            <img src="<%=context%>/assets/images/lensain-hero.png" alt="Kacamata frame hitam Astra Classic dalam suasana editorial premium">
            <span class="arrival-tag">New Arrival</span>
            <span class="hero-product-info"><strong>Astra Classic</strong><small>Frame hitam · <b>Tampilan klasik</b></small></span>
            <span class="hero-next" aria-hidden="true">→</span>
            <span class="hero-dots" aria-hidden="true"><i class="selected"></i><i></i><i></i></span>
        </a>
    </section>

    <section class="collection-bar" id="koleksi" aria-label="Jelajahi semua koleksi">
        <a class="collection-all" href="<%=context%>/products"><svg viewBox="0 0 44 28" aria-hidden="true"><circle cx="13" cy="15" r="6.8"/><circle cx="31" cy="15" r="6.8"/><path d="M19.8 14h4.4M6.2 13.5c-1.8-.2-3-1-3.5-2.2M37.8 13.5c1.8-.2 3-1 3.5-2.2"/></svg><strong>Semua Koleksi</strong></a>
        <a href="<%=context%>/products?cat=pria#catalog-toolbar"><svg viewBox="0 0 44 28" aria-hidden="true"><rect x="6" y="9" width="13" height="10" rx="3"/><rect x="25" y="9" width="13" height="10" rx="3"/><path d="M19 13h6M6 12l-3-1.5M38 12l3-1.5"/></svg><strong>Frame Pria</strong></a>
        <a href="<%=context%>/products?cat=wanita#catalog-toolbar"><svg viewBox="0 0 44 28" aria-hidden="true"><path d="M5 10.5c2.5-2 9.5-2 13.5 1.5 0 4.5-3.5 7.5-7.5 7.5S4.5 16 5 10.5Zm34 0c-2.5-2-9.5-2-13.5 1.5 0 4.5 3.5 7.5 7.5 7.5s6.5-3.5 6-9ZM18.5 13h7"/></svg><strong>Frame Wanita</strong></a>
        <a href="<%=context%>/products?cat=unisex#catalog-toolbar"><svg viewBox="0 0 44 28" aria-hidden="true"><circle cx="13.5" cy="15" r="6.5"/><circle cx="30.5" cy="15" r="6.5"/><path d="M20 14h4M4 13l3 1M40 13l-3 1"/></svg><strong>Unisex</strong></a>
        <a href="<%=context%>/products?cat=minus#catalog-toolbar"><svg viewBox="0 0 44 28" aria-hidden="true"><circle cx="13" cy="15" r="7"/><circle cx="31" cy="15" r="7"/><path d="M20 14.5h4M10 15h6M28 15h6m-3-3v6"/></svg><strong>Kacamata Minus</strong></a>
        <a href="<%=context%>/products?cat=fashion#catalog-toolbar"><svg viewBox="0 0 44 28" aria-hidden="true"><path class="svg-fill" d="M5 10h14.5c.5 5.5-2.2 9-7.2 9S4.5 15.5 5 10Zm19.5 0H39c.5 5.5-2.2 9-7.2 9s-7.8-3.5-7.3-9Z"/><path d="M4 10.5h36M19.5 12h5"/></svg><strong>Kacamata Fashion</strong></a>
        <a href="<%=context%>/products?cat=antiradiasi#catalog-toolbar"><svg viewBox="0 0 44 28" aria-hidden="true"><rect x="10" y="5" width="24" height="15" rx="2"/><path d="M16 24h12m-6-4v4"/></svg><strong>Kacamata Anti Radiasi</strong></a>
        <a href="<%=context%>/products?cat=aksesoris#catalog-toolbar"><svg viewBox="0 0 44 28" aria-hidden="true"><rect x="9" y="8" width="26" height="13" rx="3.5"/><path d="M9 12.5l10 3h6l10-3"/></svg><strong>Aksesoris</strong></a>
    </section>
</div>

    <section class="video-showcase" id="video-showcase" aria-label="Video showcase Lensa.in">
        <div class="video-showcase-head">
            <div>
                <p class="eyebrow"><span></span> LENSA.IN FILM</p>
                <h2>Gaya yang berbicara,<br><em>pandangan yang jelas.</em></h2>
            </div>
            <p>Saksikan lebih dekat detail desain, karakter frame, dan kenyamanan koleksi eyewear pilihan Lensa.in.</p>
        </div>
        <div class="video-frame-card">
            <video id="lensain-showcase-video" src="<%=context%>/assets/video/lensainvid.mp4" autoplay muted loop playsinline controls preload="metadata"></video>
            <div class="video-frame-bar">
                <span class="video-frame-badge"><i></i> OFFICIAL EYEWEAR SHOWCASE — LENSA.IN</span>
                <button class="video-frame-btn" id="showcase-video-toggle" type="button">Jeda Video</button>
            </div>
        </div>
    </section>

    <section class="featured-section" id="promo">
        <div><p class="eyebrow">DECISION SUPPORT SYSTEM · SPK <span></span></p><h2>Bingung memilih frame<br>yang cocok untukmu?</h2></div>
        <p>Gunakan fitur <strong>Asisten Rekomendasi Cerdas (Metode SAW)</strong> untuk menganalisis bentuk wajah, kebutuhan lensa aktivitas, material frame, dan anggaranmu secara matematis.</p>
        <a class="button button-neon" href="<%=context%>/products#dss-advisor">Buka Asisten Rekomendasi DSS <span>↗</span></a>
    </section>
</main>
<script>
    (function () {
        const video = document.getElementById('lensain-showcase-video');
        const toggleBtn = document.getElementById('showcase-video-toggle');
        const watchBtn = document.getElementById('hero-watch-video');
        if (!video) return;
        function syncBtn() {
            if (toggleBtn) toggleBtn.textContent = video.paused ? 'Putar Video' : 'Jeda Video';
        }
        video.addEventListener('play', syncBtn);
        video.addEventListener('pause', syncBtn);
        if (toggleBtn) {
            toggleBtn.addEventListener('click', function () {
                if (video.paused) video.play();
                else video.pause();
            });
        }
        if (watchBtn) {
            watchBtn.addEventListener('click', function () {
                if (video.paused) video.play().catch(function () {});
            });
        }
        syncBtn();
    })();
</script>
<footer class="site-footer"><a class="brand" href="<%=context%>/" aria-label="Lensa.in — Beranda"><svg class="brand-mark-svg" viewBox="0 0 64 40" aria-hidden="true"><circle class="mark-ring" cx="19" cy="24" r="10.5"/><circle class="mark-ring" cx="46" cy="24" r="10.5"/><path class="mark-bridge" d="M29.2 21.5c1.8-1.6 4.8-1.6 6.6 0"/><path class="mark-brow-white" d="M7.5 21.5 19.5 4.5h4.8L12.3 21.5Z"/><path class="mark-brow-neon" d="M23.5 4.5h2L13.5 21.5h-2Z"/><path class="mark-glint-neon" d="M48 20.5h3.2L47.2 27H44Z"/></svg><span class="brand-word"><b>lensa<span>.in</span></b></span></a><a class="footer-about-link" href="<%=context%>/about.jsp">Tentang Kami</a><p>Lihat jelas, tampil bebas.</p><span>© 2026 Lensa.in</span></footer>
<script src="<%=context%>/assets/js/wishlist.js?v=wl-1" defer></script>
<%@ include file="/WEB-INF/jspf/virtual-tryon.jspf" %>
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
