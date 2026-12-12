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
    <title>Tentang Kami | Lensa.in — Optik &amp; Eyewear Modern</title>
    <link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Manrope:ital,wght@0,400;0,500;0,600;0,700;0,800;1,700;1,800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY=" crossorigin="">
    <link href="<%=context%>/assets/css/style.css?v=cs-1" rel="stylesheet">
</head>
<body class="about-page">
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
        <a href="<%=context%>/products">Semua Produk</a>
        <a href="<%=context%>/products#dss-advisor">Rekomendasi DSS</a>
        <a href="#" data-open-tryon>Virtual Try-On</a>
        <a class="nav-active" href="<%=context%>/about.jsp">Tentang Kami</a>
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

<main class="about-main">
    <!-- EDITORIAL HERO -->
    <section class="about-hero-lux">
        <div class="about-hero-copy">
            <p class="eyebrow">CERITA &amp; FILOSOFI LENSA.IN <span></span></p>
            <h1>Melihat dunia<br><em>dengan lebih jelas.</em></h1>
            <p class="about-lead">
                <strong>Lensa.in</strong> lahir dari keyakinan bahwa kacamata bukan sekadar alat bantu penglihatan, melainkan perpanjangan identitas, kenyamanan, dan rasa percaya diri Anda setiap hari. Kami memadukan desain <em>eyewear</em> kontemporer dengan teknologi <strong>Decision Support System (SAW)</strong> dan <strong>AR Virtual Try-On</strong>.
            </p>
            <div class="about-hero-actions">
                <a class="button button-neon hero-cta" href="<%=context%>/products">
                    Jelajahi Koleksi <span class="arrow">→</span>
                </a>
                <button type="button" class="button button-video" data-open-tryon>
                    <span class="play-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><polygon points="9,7 17,12 9,17"/></svg></span>
                    Coba Virtual Try-On
                </button>
            </div>

            <div class="about-stats-strip">
                <div class="about-stat-item">
                    <strong>50</strong>
                    <span>Koleksi Kurasi Eksklusif</span>
                </div>
                <div class="about-stat-item">
                    <strong>SAW</strong>
                    <span>Smart DSS Recommendation</span>
                </div>
                <div class="about-stat-item">
                    <strong>UV400</strong>
                    <span>&amp; Blue-Light Protection</span>
                </div>
                <div class="about-stat-item">
                    <strong>3D AR</strong>
                    <span>Live Virtual Try-On Studio</span>
                </div>
            </div>
        </div>

        <div class="about-hero-showcase">
            <div class="about-showcase-card">
                <img src="<%=context%>/assets/images/lensain-hero.png" alt="Koleksi Eyewear Lensa.in di atas podium batu granit">
                <div class="about-showcase-overlay">
                    <span class="about-badge-est">EST. 2026 · EYEWEAR ATELIER</span>
                    <blockquote>
                        “Presisi optik yang dirancang untuk menyatu dengan proporsi wajah dan gaya hidup modern Anda.”
                    </blockquote>
                </div>
            </div>
        </div>
    </section>

    <!-- 3 PILAR UTAMA -->
    <section class="about-pillars" aria-label="Keunggulan utama Lensa.in">
        <article class="pillar-card">
            <div class="pillar-top">
                <span class="pillar-icon">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="6.5" cy="14" r="3.5"/><circle cx="17.5" cy="14" r="3.5"/><path d="M10 14h4M3 13l-1-2M21 13l1-2"/></svg>
                </span>
                <span class="pillar-num">01</span>
            </div>
            <h3>Desain &amp; Material Pilihan</h3>
            <p>Mulai dari <em>Pure Titanium</em> yang nyaris tanpa bobot, <em>Carbon Fiber</em>, hingga <em>Crystal &amp; Italian Acetate</em> yang dipoles presisi untuk kenyamanan sepanjang hari.</p>
        </article>

        <article class="pillar-card">
            <div class="pillar-top">
                <span class="pillar-icon">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 2 4 5.5v6c0 5.2 3.4 9.8 8 11 4.6-1.2 8-5.8 8-11v-6L12 2Z"/><path d="m9 12 2 2 4-4"/></svg>
                </span>
                <span class="pillar-num">02</span>
            </div>
            <h3>Perlindungan Lensa Optimal</h3>
            <p>Setiap frame didukung pilihan lensa <em>Blue Light Gaming &amp; Office Shield</em>, <em>UV400 Polarized</em>, serta <em>Photochromic Adaptive</em> yang menjaga kesehatan mata.</p>
        </article>

        <article class="pillar-card">
            <div class="pillar-top">
                <span class="pillar-icon">
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v18M3 12h18"/><circle cx="12" cy="12" r="9"/></svg>
                </span>
                <span class="pillar-num">03</span>
            </div>
            <h3>Rekomendasi Cerdas (DSS &amp; AR)</h3>
            <p>Dilengkapi algoritma <em>Simple Additive Weighting (SAW)</em> dan studio <em>Virtual Try-On</em> interaktif untuk membantu Anda mengambil keputusan dengan tepat.</p>
        </article>
    </section>

    <!-- VISI & MISI -->
    <section class="about-purpose" aria-label="Visi dan misi Lensa.in">
        <article class="purpose-card vision-card">
            <span class="purpose-number">01</span>
            <p class="eyebrow">ARAH KAMI <span></span></p>
            <h2>Visi Lensa.in</h2>
            <p>Menjadi destinasi <em>eyewear</em> modern terdepan di Indonesia yang memadukan estetika desain, kenyamanan optik, dan teknologi cerdas agar setiap orang dapat melihat lebih jelas serta tampil penuh percaya diri.</p>
            <div class="purpose-footer-tag">CLEAR VISION · BOLD IDENTITY</div>
        </article>

        <article class="purpose-card mission-card">
            <span class="purpose-number">02</span>
            <p class="eyebrow">LANGKAH KAMI <span></span></p>
            <h2>Misi Lensa.in</h2>
            <ul>
                <li>Menghadirkan kurasi frame berkualitas tinggi untuk berbagai bentuk wajah, karakter, dan aktivitas harian.</li>
                <li>Membantu pelanggan memilih frame paling ideal melalui Sistem Pendukung Keputusan (SPK) metode SAW dan simulasi <em>Virtual Try-On</em>.</li>
                <li>Memberikan pengalaman belanja optik digital yang transparan, cepat, dan mengutamakan kepuasan pelanggan.</li>
            </ul>
        </article>
    </section>

    <!-- TIM PENGEMBANG -->
    <section class="team-section" id="tim">
        <div class="team-heading">
            <div>
                <p class="eyebrow">DI BALIK LENSA.IN <span></span></p>
                <h2>Kenalan dengan<br><em>tim pengembang.</em></h2>
            </div>
            <p>Kami merancang dan membangun ekosistem Lensa.in dengan kolaborasi desain antarmuka modern, arsitektur sistem, serta integrasi algoritma pendukung keputusan.</p>
        </div>

        <div class="team-grid">
            <article class="team-card">
                <div class="team-photo has-photo">
                    <img src="<%=context%>/assets/images/team/wahyu.jpeg" alt="Wahyu, pengembang Lensa.in" loading="lazy">
                    <span class="team-badge-num">01</span>
                </div>
                <div class="team-info">
                    <span>CORE DEVELOPER · LENSA.IN</span>
                    <h3>Wahyu</h3>
                    <p>Arsitektur Sistem &amp; Pengembangan Platform Lensa.in</p>
                </div>
            </article>

            <article class="team-card">
                <div class="team-photo has-photo">
                    <img src="<%=context%>/assets/images/team/harry.jpeg" alt="Harry, pengembang Lensa.in" loading="lazy">
                    <span class="team-badge-num">02</span>
                </div>
                <div class="team-info">
                    <span>CORE DEVELOPER · LENSA.IN</span>
                    <h3>Harry</h3>
                    <p>Pengembangan Fitur Utama, UI/UX &amp; Integrasi Sistem</p>
                </div>
            </article>

            <article class="team-card">
                <div class="team-photo has-photo">
                    <img src="<%=context%>/assets/images/team/ilham.jpeg" alt="Ilham, pengembang Lensa.in" loading="lazy">
                    <span class="team-badge-num">03</span>
                </div>
                <div class="team-info">
                    <span>CORE DEVELOPER · LENSA.IN</span>
                    <h3>Ilham</h3>
                    <p>Pengembangan Katalog, Transaksi &amp; Manajemen Data</p>
                </div>
            </article>

            <article class="team-card">
                <div class="team-photo has-photo">
                    <img src="<%=context%>/assets/images/team/keke.jpeg" alt="Keke, pengembang Lensa.in" loading="lazy">
                    <span class="team-badge-num">04</span>
                </div>
                <div class="team-info">
                    <span>CORE DEVELOPER · LENSA.IN</span>
                    <h3>Keke</h3>
                    <p>Desain Pengalaman Pengguna &amp; Kurasi Visual Produk</p>
                </div>
            </article>

            <article class="team-card">
                <div class="team-photo has-photo">
                    <img src="<%=context%>/assets/images/team/ratna.jpeg" alt="Ratna, pengembang Lensa.in" loading="lazy">
                    <span class="team-badge-num">05</span>
                </div>
                <div class="team-info">
                    <span>CORE DEVELOPER · LENSA.IN</span>
                    <h3>Ratna</h3>
                    <p>Analisis Kebutuhan Pengguna &amp; Kualitas Sistem</p>
                </div>
            </article>

            <article class="team-card">
                <div class="team-photo has-photo">
                    <img src="<%=context%>/assets/images/team/cia.jpeg" alt="Cia, pengembang Lensa.in" loading="lazy">
                    <span class="team-badge-num">06</span>
                </div>
                <div class="team-info">
                    <span>CORE DEVELOPER · LENSA.IN</span>
                    <h3>Cia</h3>
                    <p>Pengembangan Antarmuka &amp; Dokumentasi Sistem</p>
                </div>
            </article>
        </div>
    </section>

    <!-- LAYANAN PELANGGAN & KELUHAN (CS) -->
    <section class="cs-section" id="layanan-cs" aria-label="Layanan Pelanggan dan Keluhan Lensa.in">
        <div class="team-heading">
            <div>
                <p class="eyebrow">CUSTOMER SERVICE &amp; KELUHAN <span></span></p>
                <h2>Ada kendala?<br><em>Hubungi CS kami.</em></h2>
            </div>
            <p>Punya keluhan terkait pesanan, pengiriman, pembayaran, atau butuh konsultasi frame dan lensa? Tim Customer Service Lensa.in siap membantu Anda dengan cepat.</p>
        </div>

        <div class="cs-layout">
            <article class="cs-main-card">
                <span class="branch-badge">LAYANAN KELUHAN &amp; BANTUAN RESMI</span>
                <p class="cs-label">WHATSAPP &amp; TELEPON CUSTOMER SERVICE</p>
                <div class="cs-phone-row">
                    <strong class="cs-phone-number">+62 812-7244-1708</strong>
                    <button type="button" class="cs-copy-btn" id="copy-cs-btn" data-phone="0812-7244-1708">Salin Nomor</button>
                </div>
                <p class="cs-desc">Simpan atau hubungi nomor resmi di atas untuk melaporkan keluhan pesanan, menanyakan status verifikasi pembayaran, klaim garansi, maupun bantuan teknis website.</p>
                <div class="cs-meta-grid">
                    <div>
                        <small>NOMOR LOKAL</small>
                        <strong>0812-7244-1708</strong>
                    </div>
                    <div>
                        <small>JAM LAYANAN</small>
                        <strong>Senin – Sabtu · 09.00 – 20.00 WIB</strong>
                    </div>
                </div>
                <div class="cs-actions">
                    <a class="button button-neon" href="https://wa.me/6281272441708?text=Halo%20CS%20Lensa.in%2C%20saya%20ingin%20menanyakan%20keluhan%20terkait%20layanan%20Lensa.in." target="_blank" rel="noopener noreferrer">
                        Chat WhatsApp CS <span>→</span>
                    </a>
                    <a class="button button-outline" href="tel:+6281272441708">
                        Telepon Langsung
                    </a>
                </div>
            </article>

            <div class="cs-topics-card">
                <p class="cs-label">PINTASAN TOPIK KELUHAN (1 KLIK KE WHATSAPP)</p>
                <div class="cs-topic-list">
                    <a class="cs-topic-item" href="https://wa.me/6281272441708?text=Halo%20CS%20Lensa.in%2C%20saya%20ingin%20melaporkan%20keluhan%20pesanan%20atau%20pengiriman.%0AKode%20Pesanan%3A%20%0AKeluhan%3A%20" target="_blank" rel="noopener noreferrer">
                        <span class="cs-topic-num">01</span>
                        <div>
                            <h3>Keluhan Pesanan &amp; Pengiriman</h3>
                            <p>Barang belum sampai, salah kirim, atau kendala pelacakan pesanan.</p>
                        </div>
                        <span class="cs-topic-arrow">↗</span>
                    </a>
                    <a class="cs-topic-item" href="https://wa.me/6281272441708?text=Halo%20CS%20Lensa.in%2C%20saya%20ingin%20menanyakan%20garansi%20atau%20pengajuan%20retur%20produk.%0ANama%20Produk%3A%20%0AKendala%3A%20" target="_blank" rel="noopener noreferrer">
                        <span class="cs-topic-num">02</span>
                        <div>
                            <h3>Garansi Frame, Lensa &amp; Retur</h3>
                            <p>Pengajuan penukaran produk rusak, cacat produksi, atau penyesuaian lensa.</p>
                        </div>
                        <span class="cs-topic-arrow">↗</span>
                    </a>
                    <a class="cs-topic-item" href="https://wa.me/6281272441708?text=Halo%20CS%20Lensa.in%2C%20saya%20ingin%20bertanya%20mengenai%20pembayaran%20atau%20konsultasi%20produk%20kacamata." target="_blank" rel="noopener noreferrer">
                        <span class="cs-topic-num">03</span>
                        <div>
                            <h3>Pembayaran &amp; Konsultasi Produk</h3>
                            <p>Konfirmasi transfer bank, kendala checkout, atau rekomendasi frame.</p>
                        </div>
                        <span class="cs-topic-arrow">↗</span>
                    </a>
                </div>
            </div>
        </div>
    </section>

    <!-- LOKASI CABANG -->
    <section class="branches-section" id="lokasi">
        <div class="team-heading">
            <div>
                <p class="eyebrow">KUNJUNGI STUDIO KAMI <span></span></p>
                <h2>Lokasi<br><em>cabang kami.</em></h2>
            </div>
            <p>Kunjungi lokasi studio dan kampus pengembangan Lensa.in atau jelajahi titik lokasinya melalui peta interaktif di bawah ini.</p>
        </div>
        <div class="branches-layout">
            <div class="branch-list" id="branch-list" aria-live="polite">
                <p class="branch-empty">Informasi cabang akan ditampilkan di sini.</p>
            </div>
            <div class="map-panel">
                <div class="map-heading">
                    <span><i></i> PETA INTERAKTIF STUDIO LENSA.IN</span>
                    <small>Klik kartu cabang untuk memfokuskan peta</small>
                </div>
                <div id="branch-map" role="application" aria-label="Peta interaktif lokasi cabang Lensa.in"></div>
            </div>
        </div>
    </section>
</main>

<footer class="site-footer">
    <a class="brand" href="<%=context%>/" aria-label="Lensa.in — Beranda">
        <svg class="brand-mark-svg" viewBox="0 0 64 40" aria-hidden="true">
            <circle class="mark-ring" cx="19" cy="24" r="10.5"/><circle class="mark-ring" cx="46" cy="24" r="10.5"/>
            <path class="mark-bridge" d="M29.2 21.5c1.8-1.6 4.8-1.6 6.6 0"/>
            <path class="mark-brow-white" d="M7.5 21.5 19.5 4.5h4.8L12.3 21.5Z"/>
            <path class="mark-brow-neon" d="M23.5 4.5h2L13.5 21.5h-2Z"/>
            <path class="mark-glint-neon" d="M48 20.5h3.2L47.2 27H44Z"/>
        </svg>
        <span class="brand-word"><b>lensa<span>.in</span></b></span>
    </a>
    <a class="footer-about-link" href="<%=context%>/about.jsp">Tentang Kami</a>
    <a class="footer-about-link" href="https://wa.me/6281272441708?text=Halo%20CS%20Lensa.in%2C%20saya%20ingin%20menanyakan%20keluhan." target="_blank" rel="noopener noreferrer">CS WhatsApp: 0812-7244-1708</a>
    <p>Lihat jelas, tampil bebas.</p>
    <span>© 2026 Lensa.in</span>
</footer>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin=""></script>
<script>
    const branches = [{
        tag: 'FLAGSHIP CAMPUS & STUDIO',
        name: 'Universitas Insan Pembangunan Indonesia (UNIPI)',
        address: 'Jl. Raya Serang No. Km 10, Kadu Jaya, Kec. Curug, Kabupaten Tangerang, Banten 15810',
        hours: 'Senin – Sabtu · 09.00 – 20.00 WIB',
        cs: '0812-7244-1708 (WhatsApp & Telepon)',
        services: 'Showroom Koleksi, Konsultasi DSS & Virtual Try-On Lounge',
        lat: -6.2222578,
        lng: 106.5603413
    }];
    const branchList = document.getElementById('branch-list');
    if (window.L) {
        const map = L.map('branch-map', {scrollWheelZoom: false}).setView([-6.2222578, 106.5603413], 15);
        L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
            attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
        }).addTo(map);
        if (branches.length) {
            const markers = [];
            branches.forEach((branch) => {
                const marker = L.marker([branch.lat, branch.lng]).addTo(map).bindPopup('<strong>' + branch.name + '</strong><br>' + branch.address);
                markers.push(marker);
                const card = document.createElement('article');
                card.className = 'branch-card branch-card-lux';
                card.innerHTML =
                    '<span class="branch-badge">' + branch.tag + '</span>' +
                    '<h3>' + branch.name + '</h3>' +
                    '<p>' + branch.address + '</p>' +
                    '<div class="branch-meta-list">' +
                        '<div><small>JAM OPERASIONAL</small><strong>' + branch.hours + '</strong></div>' +
                        '<div><small>CUSTOMER SERVICE &amp; KELUHAN</small><strong>' + branch.cs + '</strong></div>' +
                        '<div><small>LAYANAN</small><strong>' + branch.services + '</strong></div>' +
                    '</div>' +
                    '<div class="branch-card-actions">' +
                        '<button type="button" class="branch-focus-btn">Fokuskan Peta</button>' +
                        '<a href="https://www.google.com/maps/search/?api=1&query=' + encodeURIComponent(branch.lat + ',' + branch.lng) + '" target="_blank" rel="noopener noreferrer">Buka Google Maps ↗</a>' +
                    '</div>';
                card.addEventListener('click', () => {
                    map.flyTo([branch.lat, branch.lng], 16);
                    marker.openPopup();
                });
                branchList.appendChild(card);
                marker.openPopup();
            });
            branchList.querySelector('.branch-empty')?.remove();
        }
    } else {
        document.getElementById('branch-map').textContent = 'Peta tidak dapat dimuat. Periksa koneksi internet Anda.';
    }

    const copyCsBtn = document.getElementById('copy-cs-btn');
    if (copyCsBtn) {
        copyCsBtn.addEventListener('click', () => {
            const num = copyCsBtn.getAttribute('data-phone') || '0812-7244-1708';
            const markCopied = () => {
                copyCsBtn.textContent = 'Tersalin!';
                copyCsBtn.classList.add('copied');
                setTimeout(() => {
                    copyCsBtn.textContent = 'Salin Nomor';
                    copyCsBtn.classList.remove('copied');
                }, 2000);
            };
            if (navigator.clipboard && navigator.clipboard.writeText) {
                navigator.clipboard.writeText(num).then(markCopied).catch(markCopied);
            } else {
                markCopied();
            }
        });
    }
</script>
<script src="<%=context%>/assets/js/wishlist.js?v=wl-1" defer></script>
<%@ include file="/WEB-INF/jspf/virtual-tryon.jspf" %>
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
