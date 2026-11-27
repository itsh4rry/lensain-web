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

    String oldName = request.getParameter("fullName");
    String oldEmail = request.getParameter("email");
    String oldPhone = request.getParameter("phone");

    if (oldName == null) oldName = "";
    if (oldEmail == null) oldEmail = "";
    if (oldPhone == null) oldPhone = "";
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#0c0e0a">
    <title>Daftar Akun | Lensa.in</title>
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
        <a class="button button-outline button-small" href="<%=context%>/login">Masuk</a>
    </div>
</header>

<main class="auth-main">
    <div class="auth-card">
        <!-- PANEL VISUAL KIRI -->
        <div class="auth-visual">
            <div>
                <p class="eyebrow"><span></span> GABUNG BERSAMA KAMI</p>
                <h1>Melihat dunia<br><em>dengan gaya baru.</em></h1>
                <p>Buat akun Lensa.in untuk menikmati pengalaman memilih eyewear yang lebih personal, cepat, dan nyaman.</p>
                <div class="auth-visual-perks">
                    <div class="auth-visual-perk"><i></i> Akses ke seluruh koleksi frame &amp; lensa</div>
                    <div class="auth-visual-perk"><i></i> Simpan alamat untuk pengiriman instan</div>
                    <div class="auth-visual-perk"><i></i> Pantau status pesanan kapan saja</div>
                </div>
            </div>
            <span style="color:#b8beae;font-size:.68rem;letter-spacing:.1em;text-transform:uppercase">© 2026 Lensa.in Optik &amp; Eyewear</span>
        </div>

        <!-- PANEL FORM KANAN -->
        <div class="auth-form-pane">
            <span class="section-kicker">REGISTRASI MEMBER</span>
            <h2>Buat Akun Baru.</h2>
            <p class="auth-subtitle">Lengkapi data diri di bawah ini untuk mulai berbelanja di Lensa.in.</p>

            <% if (errorMessage != null && !errorMessage.isBlank()) { %>
                <div class="auth-alert error" role="alert">
                    <span>!</span>
                    <span><%=escHtml(errorMessage)%></span>
                </div>
            <% } %>

            <form action="<%=context%>/register" method="post" id="registerForm">
                <div class="field-group">
                    <label class="field-label" for="fullName">Nama Lengkap <span>*</span></label>
                    <input type="text"
                           id="fullName"
                           name="fullName"
                           class="dark-input"
                           placeholder="Masukkan nama lengkap"
                           value="<%=escHtml(oldName)%>"
                           maxlength="120"
                           autocomplete="name"
                           required>
                </div>

                <div class="form-grid-2">
                    <div class="field-group">
                        <label class="field-label" for="email">Email <span>*</span></label>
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
                    <div class="field-group">
                        <label class="field-label" for="phone">Nomor Telepon <span>*</span></label>
                        <input type="tel"
                               id="phone"
                               name="phone"
                               class="dark-input"
                               placeholder="08xxxxxxxxxx"
                               value="<%=escHtml(oldPhone)%>"
                               maxlength="30"
                               autocomplete="tel"
                               required>
                    </div>
                </div>

                <div class="form-grid-2" style="margin-bottom:20px">
                    <div class="field-group">
                        <label class="field-label" for="password">Password <span>*</span></label>
                        <div class="password-field-wrap">
                            <input type="password"
                                   id="password"
                                   name="password"
                                   class="dark-input"
                                   placeholder="Min. 8 karakter"
                                   minlength="8"
                                   maxlength="72"
                                   autocomplete="new-password"
                                   required>
                            <button type="button" class="pw-toggle-btn" onclick="togglePassword('password', this)">LIHAT</button>
                        </div>
                        <div class="field-hint">Minimal 8 karakter.</div>
                    </div>

                    <div class="field-group">
                        <label class="field-label" for="confirmPassword">Ulangi Password <span>*</span></label>
                        <div class="password-field-wrap">
                            <input type="password"
                                   id="confirmPassword"
                                   name="confirmPassword"
                                   class="dark-input"
                                   placeholder="Konfirmasi password"
                                   minlength="8"
                                   maxlength="72"
                                   autocomplete="new-password"
                                   required>
                            <button type="button" class="pw-toggle-btn" onclick="togglePassword('confirmPassword', this)">LIHAT</button>
                        </div>
                    </div>
                </div>

                <button type="submit" class="button button-neon commerce-cta">
                    BUAT AKUN SEKARANG <span>→</span>
                </button>
            </form>

            <div class="auth-switch">
                Sudah memiliki akun?
                <a href="<%=context%>/login">Masuk di sini</a>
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

    document.getElementById('registerForm')?.addEventListener('submit', function (event) {
        const pw = document.getElementById('password')?.value || '';
        const confirmPw = document.getElementById('confirmPassword')?.value || '';
        if (pw !== confirmPw) {
            event.preventDefault();
            alert('Konfirmasi password belum cocok.');
        }
    });
</script>
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
