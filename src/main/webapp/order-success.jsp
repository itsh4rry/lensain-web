<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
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

    private String formatRupiah(Object value) {
        if (value == null) return "Rp 0";
        BigDecimal bd;
        if (value instanceof BigDecimal) {
            bd = (BigDecimal) value;
        } else {
            try {
                bd = new BigDecimal(value.toString());
            } catch (NumberFormatException e) {
                return "Rp " + escHtml(value);
            }
        }
        NumberFormat nf = NumberFormat.getNumberInstance(new Locale("id", "ID"));
        nf.setMaximumFractionDigits(0);
        return "Rp " + nf.format(bd);
    }
%>
<%
    String context = request.getContextPath();
    String orderNumber = (String) request.getAttribute("orderNumber");

    if (orderNumber == null || orderNumber.isBlank()) {
        response.sendRedirect(context + "/products");
        return;
    }

    boolean isLoggedIn = session.getAttribute("userId") != null;
    Map<String, Object> orderSummary = (Map<String, Object>) request.getAttribute("orderSummary");

    Long orderId = (orderSummary != null && orderSummary.get("id") instanceof Number)
            ? ((Number) orderSummary.get("id")).longValue() : null;
    String paymentMethod = orderSummary != null && orderSummary.get("payment_method") != null
            ? String.valueOf(orderSummary.get("payment_method")) : "";
    String paymentStatus = orderSummary != null && orderSummary.get("payment_status") != null
            ? String.valueOf(orderSummary.get("payment_status")) : "UNPAID";
    String orderStatus = orderSummary != null && orderSummary.get("order_status") != null
            ? String.valueOf(orderSummary.get("order_status")) : "PENDING_PAYMENT";
    String proofPath = orderSummary != null && orderSummary.get("payment_proof_path") != null
            ? String.valueOf(orderSummary.get("payment_proof_path")) : "";
    Object grandTotal = orderSummary != null ? orderSummary.get("grand_total") : null;

    boolean isTransferBank = "TRANSFER_BANK".equals(paymentMethod);
    boolean hasProof = !proofPath.isBlank();
    boolean canUploadProof = isLoggedIn && orderId != null && isTransferBank
            && !"PAID".equals(paymentStatus)
            && !"REFUNDED".equals(paymentStatus)
            && !"CANCELLED".equals(orderStatus)
            && !"COMPLETED".equals(orderStatus);

    String proofSuccess = (String) session.getAttribute("paymentProofSuccess");
    String proofError = (String) session.getAttribute("paymentProofError");
    session.removeAttribute("paymentProofSuccess");
    session.removeAttribute("paymentProofError");

    String statusLabel = "PAID".equals(paymentStatus) ? "PEMBAYARAN TERVERIFIKASI"
            : ("WAITING_VERIFICATION".equals(paymentStatus) ? "MENUNGGU VERIFIKASI ADMIN"
            : ("COD".equals(paymentMethod) ? "BAYAR DI TEMPAT (COD)" : "MENUNGGU PEMBAYARAN"));
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#0b0d09">
    <title>Pesanan Berhasil | Lensa.in</title>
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
        <% if (isLoggedIn) { %>
            <a class="button button-outline button-small" href="<%=context%>/orders">Pesanan Saya</a>
            <a class="button button-neon button-small" href="<%=context%>/account">Akun</a>
        <% } else { %>
            <a class="button button-outline button-small" href="<%=context%>/login">Masuk</a>
        <% } %>
    </div>
</header>

<main class="commerce-main">
    <div style="text-align:center">
        <div class="commerce-steps" aria-label="Tahapan pembelian">
            <span class="commerce-step done"><span class="commerce-step-num">✓</span> Keranjang</span>
            <span>→</span>
            <span class="commerce-step done"><span class="commerce-step-num">✓</span> Checkout</span>
            <span>→</span>
            <span class="commerce-step active"><span class="commerce-step-num">3</span> Selesai</span>
        </div>
    </div>

    <section class="success-wrap">
        <div class="success-badge-icon" aria-hidden="true">
            <svg viewBox="0 0 24 24"><path d="M20 6 9 17l-5-5"/></svg>
        </div>

        <p class="eyebrow" style="justify-content:center;margin-bottom:10px"><span></span> KONFIRMASI PESANAN</p>
        <h1>Pesanan <em>Berhasil!</em></h1>
        <p class="success-lead">
            Terima kasih telah mempercayakan gaya dan penglihatanmu pada <strong>Lensa.in</strong>. Pesananmu telah berhasil dibuat dan siap diproses.
        </p>

        <% if (proofSuccess != null && !proofSuccess.isBlank()) { %>
            <div class="commerce-alert success" role="status" style="text-align:left;margin-top:16px">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20 6 9 17l-5-5"/></svg>
                <span><%=escHtml(proofSuccess)%></span>
            </div>
        <% } %>
        <% if (proofError != null && !proofError.isBlank()) { %>
            <div class="commerce-alert" role="alert" style="text-align:left;margin-top:16px">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
                <span><%=escHtml(proofError)%></span>
            </div>
        <% } %>

        <div class="order-code-box">
            <div>
                <span class="order-code-label">Nomor Pesanan</span>
                <div class="order-code-val" id="orderCodeText"><%=escHtml(orderNumber)%></div>
            </div>
            <button type="button" class="copy-code-btn" id="copyCodeBtn" onclick="copyOrderCode()">Salin Kode</button>
        </div>

        <div>
            <span class="status-pill"><i></i> <%=escHtml(statusLabel)%></span>
        </div>

        <% if (isTransferBank && orderId != null) { %>
            <div class="bank-info-box" style="margin-top:22px">
                <h4>Transfer Sesuai Total Tagihan: <span style="color:#fff"><%=formatRupiah(grandTotal)%></span></h4>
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
            </div>

            <div class="proof-box">
                <div class="proof-box-head">
                    <strong>Upload Bukti Pembayaran</strong>
                    <small>Format PNG / JPG / WebP · Maks. 5 MB</small>
                </div>

                <% if (hasProof) { %>
                    <div class="proof-thumb-row">
                        <a href="<%=context%>/payment-proof?orderId=<%=orderId%>" target="_blank" rel="noopener">
                            <img class="proof-thumb" src="<%=context%>/payment-proof?orderId=<%=orderId%>" alt="Bukti pembayaran <%=escHtml(orderNumber)%>">
                        </a>
                        <div class="proof-thumb-meta">
                            <strong>Bukti pembayaran sudah diunggah</strong>
                            <small>
                                <% if ("PAID".equals(paymentStatus)) { %>
                                    Pembayaran telah dikonfirmasi oleh admin.
                                <% } else { %>
                                    Admin akan memverifikasi pembayaranmu secepatnya.
                                <% } %>
                            </small>
                        </div>
                        <a class="admin-btn-sm" href="<%=context%>/payment-proof?orderId=<%=orderId%>" target="_blank" rel="noopener">Lihat Bukti</a>
                    </div>
                <% } %>

                <% if (canUploadProof) { %>
                    <% if (hasProof) { %>
                        <details class="proof-reupload-details">
                            <summary>Ganti file bukti pembayaran</summary>
                    <% } %>
                    <form class="proof-upload-form" method="post" action="<%=context%>/payment-proof" enctype="multipart/form-data">
                        <input type="hidden" name="orderId" value="<%=orderId%>">
                        <input type="hidden" name="redirectTo" value="order-success">
                        <div class="proof-file-row">
                            <input type="file" name="proofFile" id="successProofFile" class="proof-file-input" accept="image/png,image/jpeg,image/webp" required>
                            <button type="submit" class="button button-neon button-small" style="cursor:pointer">
                                <%= hasProof ? "Unggah Ulang" : "Kirim Bukti" %> <span>→</span>
                            </button>
                        </div>
                        <img id="successProofPreview" class="proof-preview-img" alt="Pratinjau bukti pembayaran">
                    </form>
                    <% if (hasProof) { %>
                        </details>
                    <% } %>
                <% } %>
            </div>
        <% } %>

        <p class="summary-note" style="max-width:440px;margin:18px auto 0">
            Simpan nomor pesanan di atas untuk memantau status pembayaran dan pengiriman pada halaman Riwayat Pesanan.
        </p>

        <div class="success-actions">
            <% if (isLoggedIn) { %>
                <a href="<%=context%>/orders" class="button button-outline">Lihat Riwayat Pesanan</a>
            <% } %>
            <a href="<%=context%>/products" class="button button-neon">Lanjut Belanja <span>→</span></a>
        </div>
    </section>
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
    function copyOrderCode() {
        const text = document.getElementById('orderCodeText')?.textContent?.trim();
        const btn = document.getElementById('copyCodeBtn');
        if (!text || !navigator.clipboard) return;
        navigator.clipboard.writeText(text).then(() => {
            if (btn) {
                btn.textContent = 'Tersalin ✓';
                setTimeout(() => { btn.textContent = 'Salin Kode'; }, 2000);
            }
        });
    }

    (function () {
        const fileInput = document.getElementById('successProofFile');
        const preview = document.getElementById('successProofPreview');
        if (!fileInput || !preview) return;
        fileInput.addEventListener('change', () => {
            const file = fileInput.files && fileInput.files[0];
            if (!file) {
                preview.removeAttribute('src');
                preview.style.display = 'none';
                return;
            }
            if (file.size > 5 * 1024 * 1024) {
                alert('Ukuran file bukti pembayaran maksimal 5 MB.');
                fileInput.value = '';
                preview.style.display = 'none';
                return;
            }
            preview.src = URL.createObjectURL(file);
            preview.style.display = 'block';
        });
    })();
</script>
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
