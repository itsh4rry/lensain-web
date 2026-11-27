<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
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
    String errorMessage = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");
    String registered = request.getParameter("registered");

    if ("success".equals(registered)) {
        successMessage = "Pendaftaran berhasil! Silakan masuk ke akun Anda.";
    }

    String oldEmail = request.getParameter("email");
    if (oldEmail == null) oldEmail = "";
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#0c0e0a">
    <title>Masuk ke Akun | Lensa.in</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Manrope:ital,wght@0,400;0,500;0,600;0,700;0,800;1,700;1,800&display=swap" rel="stylesheet">
    <link href="<%=context%>/assets/css/style.css?v=mobile-full-1" rel="stylesheet">
</head>
<body class="auth-page">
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
        <a class="button button-outline button-small" href="<%=context%>/">← Beranda</a>
        <a class="button button-neon button-small" href="<%=context%>/register">Daftar</a>
    </div>
</header>

<main class="auth-main">
    <div class="auth-card">
        <!-- PANEL VISUAL KIRI -->
        <div class="auth-visual">
            <div>
                <p class="eyebrow"><span></span> WELCOME TO LENSA.IN</p>
                <h1>Lihat Jelas,<br><em>Tampil Bebas.</em></h1>
                <p>Masuk ke akunmu untuk melanjutkan eksplorasi eyewear modern, memantau pesanan, dan menyimpan alamat pengirimanmu.</p>
                <div class="auth-visual-perks">
                    <div class="auth-visual-perk"><i></i> Koleksi frame &amp; lensa terkurasi</div>
                    <div class="auth-visual-perk"><i></i> Checkout lebih cepat &amp; praktis</div>
                    <div class="auth-visual-perk"><i></i> Riwayat pesanan tersimpan rapi</div>
                </div>
            </div>
            <span style="color:#b8beae;font-size:.68rem;letter-spacing:.1em;text-transform:uppercase">© 2026 Lensa.in Optik &amp; Eyewear</span>
        </div>

        <!-- PANEL FORM KANAN -->
        <div class="auth-form-pane">
            <span class="section-kicker">AKUN LENSA.IN</span>
            <h2>Selamat Datang Kembali.</h2>
            <p class="auth-subtitle">Masukkan email dan password yang terdaftar untuk melanjutkan ke akunmu.</p>

            <% if (successMessage != null && !successMessage.isBlank()) { %>
                <div class="auth-alert success" role="status">
                    <span>✓</span>
                    <span><%=escHtml(successMessage)%></span>
                </div>
            <% } %>

            <% if (errorMessage != null && !errorMessage.isBlank()) { %>
                <div class="auth-alert error" role="alert">
                    <span>!</span>
                    <span><%=escHtml(errorMessage)%></span>
                </div>
            <% } %>

            <form action="<%=context%>/login" method="post">
                <div class="field-group">
                    <label class="field-label" for="email">Alamat Email <span>*</span></label>
                    <input type="email"
                           id="email"
                           name="email"
                           class="dark-input"
                           placeholder="nama@email.com"
                           value="<%=escHtml(oldEmail)%>"
                           maxlength="190"
                           autocomplete="email"
                           required>
                </div>

                <div class="field-group" style="margin-bottom:22px">
                    <label class="field-label" for="password">Password <span>*</span></label>
                    <div class="password-field-wrap">
                        <input type="password"
                               id="password"
                               name="password"
                               class="dark-input"
                               placeholder="Masukkan password"
                               maxlength="72"
                               autocomplete="current-password"
                               required>
                        <button type="button" class="pw-toggle-btn" onclick="togglePassword('password', this)">LIHAT</button>
                    </div>
                </div>

                <button type="submit" class="button button-neon commerce-cta">
                    MASUK KE AKUN <span>→</span>
                </button>
            </form>

            <div class="auth-switch">
                Belum memiliki akun Lensa.in?
                <a href="<%=context%>/register">Daftar sekarang</a>
            </div>
        </div>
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

<script>
    function togglePassword(inputId, btn) {
        const input = document.getElementById(inputId);
        if (!input) return;
        if (input.type === 'password') {
            input.type = 'text';
            btn.textContent = 'TUTUP';
        } else {
            input.type = 'password';
            btn.textContent = 'LIHAT';
        }
    }
</script>
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
