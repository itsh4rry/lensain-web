<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.Map" %>
<%@ page import="com.lensain.model.User" %>
<%@ page import="com.lensain.model.CartItem" %>
<%!
    private String escHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>
<%
    String context = request.getContextPath();
    User user = (User) request.getAttribute("user");

    if (user == null) {
        response.sendRedirect(context + "/login");
        return;
    }

    String fullName = user.getFullName() == null ? "" : user.getFullName();
    String email = user.getEmail() == null ? "" : user.getEmail();
    String phone = (user.getPhone() == null || user.getPhone().isBlank()) ? "-" : user.getPhone();
    String role = user.getRole() == null ? "CUSTOMER" : user.getRole();
    String initial = fullName.isBlank() ? "L" : fullName.substring(0, 1).toUpperCase();

    Map<String, CartItem> cart = (Map<String, CartItem>) session.getAttribute("cart");
    int cartCount = 0;
    if (cart != null) {
        for (CartItem item : cart.values()) {
            if (item != null) cartCount += item.getQuantity();
        }
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#0c0e0a">
    <title>Akun Saya | Lensa.in</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Manrope:ital,wght@0,400;0,500;0,600;0,700;0,800;1,700;1,800&display=swap" rel="stylesheet">
    <link href="<%=context%>/assets/css/style.css?v=mobile-full-1" rel="stylesheet">
</head>
<body class="account-page">
<header class="site-header">
    <a class="brand" href="<%=context%>/" aria-label="Lensa.in — Beranda">
        <img class="brand-mark" src="<%=context%>/assets/images/logolensain.png" alt="Logo Lensa.in">
        <span class="brand-word">lensa<span>.in</span><small>OPTIK &amp; EYEWEAR</small></span>
    </a>
    <nav class="main-nav" aria-label="Navigasi utama">
        <a href="<%=context%>/">Beranda</a>
        <a href="<%=context%>/products">Semua Produk</a>
        <a href="<%=context%>/orders">Pesanan Saya</a>
        <a href="<%=context%>/addresses">Alamat</a>
        <% if ("ADMIN".equals(role)) { %>
            <a href="<%=context%>/admin">Panel Admin</a>
        <% } %>
    </nav>
    <div class="header-actions">
        <a class="cart-link" href="<%=context%>/cart" aria-label="Keranjang, <%=cartCount%> barang">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 4h2l2.1 11.1a2 2 0 0 0 2 1.6h8.8a2 2 0 0 0 1.9-1.4L22 8H6M10 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2ZM18 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2Z"/></svg>
            <span class="cart-count"><%=cartCount%></span>
        </a>
        <a class="button button-outline button-small" href="<%=context%>/account">Akun</a>
        <a class="button button-neon button-small" href="<%=context%>/logout">Keluar</a>
    </div>
</header>

<main class="account-main">
    <a class="account-back" href="<%=context%>/">← Kembali ke beranda</a>

    <section class="account-hero">
        <div>
            <p class="eyebrow"><span></span> PROFIL PENGGUNA</p>
            <h1>Halo, <em><%=escHtml(fullName)%>.</em></h1>
            <p class="account-intro">Kelola profil personal, pantau riwayat pesanan, dan atur alamat pengirimanmu di satu tempat.</p>
        </div>
    </section>

    <div class="account-grid">
        <!-- KARTU PROFIL -->
        <aside class="account-profile-card">
            <div class="account-avatar-wrap">
                <div class="account-avatar" aria-hidden="true"><%=escHtml(initial)%></div>
                <div class="account-avatar-info">
                    <h2><%=escHtml(fullName)%></h2>
                    <p><%=escHtml(email)%></p>
                </div>
            </div>

            <div class="account-badges-row">
                <span class="status-pill"><i></i> AKUN AKTIF</span>
                <span class="role-pill"><%=escHtml(role)%></span>
            </div>

            <p class="account-intro" style="margin-top:20px;font-size:.78rem">
                Member Lensa.in mendapatkan akses penuh ke pelacakan pesanan dan penyimpanan buku alamat otomatis saat checkout.
            </p>
        </aside>

        <!-- DETAIL PERSONAL & MENU PINTASAN -->
        <section class="account-details-card">
            <div class="section-heading">
                <div>
                    <span class="section-kicker">INFORMASI PERSONAL</span>
                    <h2>Data Akun</h2>
                </div>
            </div>

            <div class="info-grid">
                <div class="info-box">
                    <small>Nama Lengkap</small>
                    <strong><%=escHtml(fullName)%></strong>
                </div>
                <div class="info-box">
                    <small>Alamat Email</small>
                    <strong><%=escHtml(email)%></strong>
                </div>
                <div class="info-box">
                    <small>Nomor Telepon</small>
                    <strong><%=escHtml(phone)%></strong>
                </div>
                <div class="info-box">
                    <small>Tipe Keanggotaan</small>
                    <strong><%=escHtml(role)%> · Aktif</strong>
                </div>
            </div>

            <div class="section-heading" style="margin-top:10px">
                <div>
                    <span class="section-kicker">NAVIGASI CEPAT</span>
                    <h2>Menu Akun</h2>
                </div>
            </div>

            <div class="account-nav-grid">
                <% if ("ADMIN".equals(role)) { %>
                <a href="<%=context%>/admin" class="account-nav-item">
                    <div class="account-nav-left">
                        <span class="account-nav-icon">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/></svg>
                        </span>
                        <div class="account-nav-text">
                            <strong>Panel Admin</strong>
                            <small>Kelola katalog &amp; pesanan</small>
                        </div>
                    </div>
                    <span class="account-nav-arrow">→</span>
                </a>
                <% } %>

                <a href="<%=context%>/orders" class="account-nav-item">
                    <div class="account-nav-left">
                        <span class="account-nav-icon">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 4h14v17l-7-4-7 4zM9 9h6m-6 4h6"/></svg>
                        </span>
                        <div class="account-nav-text">
                            <strong>Riwayat Pesanan</strong>
                            <small>Pantau status transaksi</small>
                        </div>
                    </div>
                    <span class="account-nav-arrow">→</span>
                </a>

                <a href="<%=context%>/addresses" class="account-nav-item">
                    <div class="account-nav-left">
                        <span class="account-nav-icon">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 21s-7-5.6-7-11a7 7 0 1 1 14 0c0 5.4-7 11-7 11Z"/><circle cx="12" cy="10" r="2.5"/></svg>
                        </span>
                        <div class="account-nav-text">
                            <strong>Alamat Pengiriman</strong>
                            <small>Daftar alamat tersimpan</small>
                        </div>
                    </div>
                    <span class="account-nav-arrow">→</span>
                </a>

                <a href="<%=context%>/cart" class="account-nav-item">
                    <div class="account-nav-left">
                        <span class="account-nav-icon">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 4h2l2.1 11.1a2 2 0 0 0 2 1.6h8.8a2 2 0 0 0 1.9-1.4L22 8H6"/><circle cx="10" cy="20" r="1"/><circle cx="18" cy="20" r="1"/></svg>
                        </span>
                        <div class="account-nav-text">
                            <strong>Keranjang Belanja</strong>
                            <small><%=cartCount%> barang di keranjang</small>
                        </div>
                    </div>
                    <span class="account-nav-arrow">→</span>
                </a>

                <a href="<%=context%>/logout" class="account-nav-item danger">
                    <div class="account-nav-left">
                        <span class="account-nav-icon">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><path d="m16 17 5-5-5-5"/><path d="M21 12H9"/></svg>
                        </span>
                        <div class="account-nav-text">
                            <strong>Keluar dari Akun</strong>
                            <small>Akhiri sesi saat ini</small>
                        </div>
                    </div>
                    <span class="account-nav-arrow">→</span>
                </a>
            </div>
        </section>
    </div>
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
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
