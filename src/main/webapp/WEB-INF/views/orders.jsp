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
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd MMM yyyy, HH:mm", new Locale("id", "ID"));
        if (value instanceof Timestamp) {
            return ((Timestamp) value).toLocalDateTime().format(fmt);
        }
        if (value instanceof java.time.LocalDateTime) {
            return ((java.time.LocalDateTime) value).format(fmt);
        }
        return value.toString();
    }

    private String paymentBadgeClass(String paymentStatus) {
        if ("PAID".equals(paymentStatus)) return "ok";
        if ("WAITING_VERIFICATION".equals(paymentStatus)) return "info";
        if ("UNPAID".equals(paymentStatus)) return "warn";
        return "muted";
    }

    private String paymentLabel(String paymentStatus) {
        if ("WAITING_VERIFICATION".equals(paymentStatus)) return "MENUNGGU VERIFIKASI";
        return paymentStatus == null ? "-" : paymentStatus;
    }
%>
<%
    String ctx = request.getContextPath();
    List<Map<String, Object>> orders = (List<Map<String, Object>>) request.getAttribute("orders");
    Map<Long, List<Map<String, Object>>> orderItems =
            (Map<Long, List<Map<String, Object>>>) request.getAttribute("orderItems");
    if (orderItems == null) orderItems = Collections.emptyMap();

    String proofSuccess = (String) session.getAttribute("paymentProofSuccess");
    String proofError = (String) session.getAttribute("paymentProofError");
    session.removeAttribute("paymentProofSuccess");
    session.removeAttribute("paymentProofError");
%>
<!doctype html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <meta name="theme-color" content="#0c0e0a">
    <title>Riwayat Pesanan | Lensa.in</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Manrope:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="<%=ctx%>/assets/css/style.css?v=mobile-full-1" rel="stylesheet">
</head>
<body class="account-page">
<header class="site-header">
    <a class="brand" href="<%=ctx%>/" aria-label="Lensa.in — Beranda">
        <img class="brand-mark" src="<%=ctx%>/assets/images/logolensain.png" alt="Logo Lensa.in">
        <span class="brand-word">lensa<span>.in</span><small>OPTIK &amp; EYEWEAR</small></span>
    </a>
    <nav class="main-nav" aria-label="Navigasi utama">
        <a href="<%=ctx%>/">Beranda</a>
        <a href="<%=ctx%>/products">Semua Produk</a>
        <a class="nav-active" href="<%=ctx%>/orders">Pesanan Saya</a>
    </nav>
    <div class="header-actions">
        <a class="button button-outline button-small" href="<%=ctx%>/account">Akun</a>
        <a class="button button-neon button-small" href="<%=ctx%>/logout">Keluar</a>
    </div>
</header>

<main class="account-main">
    <a class="account-back" href="<%=ctx%>/account">← Kembali ke akun</a>
    <section class="account-hero">
        <div>
            <p class="eyebrow"><span></span> AKUN LENSA.IN</p>
            <h1>Riwayat<br><em>Pesanan.</em></h1>
            <p class="account-intro">Semua pesananmu, lengkap dengan rincian produk, pengiriman, status pembayaran, dan unggah bukti transfer.</p>
        </div>
        <div class="account-hero-mark" aria-hidden="true">
            <svg viewBox="0 0 64 64"><path d="M15 10h34v44H15zM23 22h18M23 31h18M23 40h12"/><path d="m39 47 4 4 9-10"/></svg>
        </div>
    </section>

    <section class="account-content">
        <% if (proofSuccess != null && !proofSuccess.isBlank()) { %>
            <div class="commerce-alert success" role="status">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20 6 9 17l-5-5"/></svg>
                <span><%=esc(proofSuccess)%></span>
            </div>
        <% } %>
        <% if (proofError != null && !proofError.isBlank()) { %>
            <div class="commerce-alert" role="alert">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
                <span><%=esc(proofError)%></span>
            </div>
        <% } %>

        <div class="section-heading">
            <div>
                <span class="section-kicker">PESANAN</span>
                <h2>Daftar pesanan</h2>
            </div>
            <span class="account-count"><%=orders == null ? 0 : orders.size()%> pesanan</span>
        </div>

        <% if (orders == null || orders.isEmpty()) { %>
            <div class="account-empty">
                <span class="empty-icon">
                    <svg viewBox="0 0 48 48"><path d="M8 13h32l-3 25H11L8 13Z"/><path d="M17 17V12a7 7 0 0 1 14 0v5"/></svg>
                </span>
                <h3>Belum ada pesanan</h3>
                <p>Pesanan pertamamu bisa dimulai dengan menemukan frame yang cocok.</p>
                <a class="button button-neon" href="<%=ctx%>/products">Jelajahi koleksi <span>→</span></a>
            </div>
        <% } else {
            for (Map<String, Object> o : orders) {
                long orderId = ((Number) o.get("id")).longValue();
                String orderNum = String.valueOf(o.get("order_number"));
                String status = String.valueOf(o.get("order_status"));
                String payment = String.valueOf(o.get("payment_status"));
                String paymentMethod = String.valueOf(o.get("payment_method") == null ? "-" : o.get("payment_method"));
                String shippingAddress = o.get("shipping_address") == null ? "" : String.valueOf(o.get("shipping_address"));
                String customerNote = o.get("customer_note") == null ? "" : String.valueOf(o.get("customer_note"));
                String proofPath = o.get("payment_proof_path") == null ? "" : String.valueOf(o.get("payment_proof_path"));
                Object proofUploadedAt = o.get("payment_proof_uploaded_at");
                boolean isTransfer = "TRANSFER_BANK".equals(paymentMethod);
                boolean hasProof = !proofPath.isBlank();
                boolean canUpload = isTransfer
                        && !"PAID".equals(payment)
                        && !"REFUNDED".equals(payment)
                        && !"CANCELLED".equals(status)
                        && !"COMPLETED".equals(status);
                List<Map<String, Object>> items = orderItems.getOrDefault(orderId, Collections.emptyList());
        %>
            <article class="order-card">
                <div class="order-card-top">
                    <div class="order-id-wrap">
                        <span class="order-icon">
                            <svg viewBox="0 0 24 24"><path d="M5 4h14v17l-7-4-7 4zM9 9h6m-6 4h6"/></svg>
                        </span>
                        <div>
                            <span class="order-label">NOMOR PESANAN</span>
                            <h3><%=esc(orderNum)%></h3>
                        </div>
                    </div>
                    <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap">
                        <span class="admin-badge-pill <%=paymentBadgeClass(payment)%>">
                            <%=esc(paymentLabel(payment))%>
                        </span>
                        <span class="status-pill"><i></i><%=esc(status)%></span>
                    </div>
                </div>

                <% if (!items.isEmpty()) { %>
                <div class="order-items-box">
                    <% for (Map<String, Object> it : items) {
                        String variantSnap = it.get("variant_snapshot") == null ? "" : String.valueOf(it.get("variant_snapshot"));
                    %>
                    <div class="order-item-row">
                        <div>
                            <a href="<%=ctx%>/product-detail?id=<%=esc(it.get("product_id"))%>">
                                <strong><%=esc(it.get("product_name"))%></strong>
                            </a>
                            <small>
                                <%=esc(it.get("quantity"))%> × <%=formatRupiah(it.get("unit_price"))%>
                                <% if (!variantSnap.isBlank()) { %> · <%=esc(variantSnap)%><% } %>
                            </small>
                        </div>
                        <span class="order-item-price"><%=formatRupiah(it.get("line_total"))%></span>
                    </div>
                    <% } %>
                </div>
                <% } %>

                <div class="order-card-bottom">
                    <div class="order-meta">
                        <span class="meta-label">Tanggal pesanan</span>
                        <strong><%=esc(formatDate(o.get("created_at")))%></strong>
                    </div>
                    <div class="order-meta">
                        <span class="meta-label">Metode &amp; Pengiriman</span>
                        <strong><%=esc(paymentMethod.replace("_", " "))%></strong>
                        <% if (!shippingAddress.isBlank()) { %>
                            <small style="display:block;color:#989e8e;margin-top:3px;max-width:340px"><%=esc(shippingAddress)%></small>
                        <% } %>
                        <% if (!customerNote.isBlank()) { %>
                            <small style="display:block;color:#c6ff00;margin-top:3px">Catatan: <%=esc(customerNote)%></small>
                        <% } %>
                    </div>
                    <div class="order-total">
                        <span class="meta-label">Total pesanan</span>
                        <strong><%=formatRupiah(o.get("grand_total"))%></strong>
                    </div>
                </div>

                <% if (isTransfer && (hasProof || canUpload)) { %>
                <div class="proof-box">
                    <div class="proof-box-head">
                        <strong>Bukti Pembayaran (Transfer Bank)</strong>
                        <small>BCA 5410 8829 10 · Mandiri 1550 0094 2188 7 (a.n. PT Lensa In Optik Indonesia)</small>
                    </div>

                    <% if (hasProof) { %>
                        <div class="proof-thumb-row">
                            <img class="proof-thumb"
                                 src="<%=ctx%>/payment-proof?orderId=<%=orderId%>"
                                 alt="Bukti pembayaran <%=esc(orderNum)%>"
                                 data-open-proof
                                 data-proof-url="<%=ctx%>/payment-proof?orderId=<%=orderId%>"
                                 data-order-number="<%=esc(orderNum)%>"
                                 data-uploaded-at="<%=esc(formatDate(proofUploadedAt))%>"
                                 data-total="<%=esc(formatRupiah(o.get("grand_total")))%>">
                            <div class="proof-thumb-meta">
                                <strong>
                                    <% if ("PAID".equals(payment)) { %>
                                        Pembayaran terverifikasi
                                    <% } else if ("FAILED".equals(payment)) { %>
                                        Bukti perlu diunggah ulang
                                    <% } else { %>
                                        Menunggu verifikasi admin
                                    <% } %>
                                </strong>
                                <small>Diunggah pada <%=esc(formatDate(proofUploadedAt))%></small>
                            </div>
                            <div class="proof-actions">
                                <button type="button"
                                        class="admin-btn-sm"
                                        data-open-proof
                                        data-proof-url="<%=ctx%>/payment-proof?orderId=<%=orderId%>"
                                        data-order-number="<%=esc(orderNum)%>"
                                        data-uploaded-at="<%=esc(formatDate(proofUploadedAt))%>"
                                        data-total="<%=esc(formatRupiah(o.get("grand_total")))%>">
                                    Lihat Bukti
                                </button>
                            </div>
                        </div>
                    <% } %>

                    <% if (canUpload) { %>
                        <% if (hasProof) { %>
                            <details class="proof-reupload-details">
                                <summary>Ganti bukti pembayaran</summary>
                        <% } %>
                        <form class="proof-upload-form" method="post" action="<%=ctx%>/payment-proof" enctype="multipart/form-data">
                            <input type="hidden" name="orderId" value="<%=orderId%>">
                            <input type="hidden" name="redirectTo" value="orders">
                            <div class="proof-file-row">
                                <input type="file"
                                       name="proofFile"
                                       class="proof-file-input"
                                       accept="image/png,image/jpeg,image/webp"
                                       data-proof-input
                                       required>
                                <button type="submit" class="button button-neon button-small" style="cursor:pointer">
                                    <%= hasProof ? "Unggah Ulang" : "Upload Bukti Bayar" %> <span>→</span>
                                </button>
                            </div>
                            <img class="proof-preview-img" data-proof-preview alt="Pratinjau bukti pembayaran">
                        </form>
                        <% if (hasProof) { %>
                            </details>
                        <% } %>
                    <% } %>
                </div>
                <% } %>
            </article>
        <% } } %>
    </section>
</main>

<!-- MODAL PRATINJAU BUKTI PEMBAYARAN -->
<div class="admin-modal" id="customerProofModal" role="dialog" aria-modal="true" aria-labelledby="customerProofTitle" hidden>
    <div class="admin-modal-backdrop" id="customerProofBackdrop"></div>
    <div class="admin-modal-dialog" style="width:min(680px,100%)">
        <div class="admin-modal-head">
            <div>
                <span class="section-kicker">BUKTI TRANSFER</span>
                <h3 id="customerProofTitle">Bukti Pembayaran</h3>
            </div>
            <button type="button" class="admin-btn-sm" id="closeCustomerProofBtn">Tutup ✕</button>
        </div>
        <div class="proof-modal-meta">
            <div>
                <small>Nomor Pesanan</small>
                <strong id="customerProofOrder">-</strong>
            </div>
            <div>
                <small>Total Tagihan</small>
                <strong id="customerProofTotal">-</strong>
            </div>
            <div>
                <small>Waktu Unggah</small>
                <strong id="customerProofTime">-</strong>
            </div>
        </div>
        <img id="customerProofImg" class="proof-modal-img" alt="Bukti pembayaran pesanan">
        <div style="display:flex;justify-content:flex-end;gap:10px;margin-top:14px">
            <a id="customerProofDirectLink" class="button button-outline button-small" href="#" target="_blank" rel="noopener">Buka Gambar Penuh</a>
        </div>
    </div>
</div>

<footer class="site-footer">
    <a class="brand" href="<%=ctx%>/">
        <img class="brand-mark" src="<%=ctx%>/assets/images/logolensain.png" alt="Logo Lensa.in">
        <span class="brand-word">lensa<span>.in</span></span>
    </a>
    <a class="footer-about-link" href="<%=ctx%>/about.jsp">Tentang Kami</a>
    <p>Lihat jelas, tampil bebas.</p>
    <span>© 2026 Lensa.in</span>
</footer>

<script>
    document.querySelectorAll('[data-proof-input]').forEach(fileInput => {
        fileInput.addEventListener('change', () => {
            const form = fileInput.closest('form');
            const preview = form ? form.querySelector('[data-proof-preview]') : null;
            const file = fileInput.files && fileInput.files[0];
            if (!file) {
                if (preview) {
                    preview.removeAttribute('src');
                    preview.style.display = 'none';
                }
                return;
            }
            if (file.size > 5 * 1024 * 1024) {
                alert('Ukuran file bukti pembayaran maksimal 5 MB.');
                fileInput.value = '';
                if (preview) preview.style.display = 'none';
                return;
            }
            if (preview) {
                preview.src = URL.createObjectURL(file);
                preview.style.display = 'block';
            }
        });
    });

    (function () {
        const modal = document.getElementById('customerProofModal');
        if (!modal) return;
        const img = document.getElementById('customerProofImg');
        const orderEl = document.getElementById('customerProofOrder');
        const totalEl = document.getElementById('customerProofTotal');
        const timeEl = document.getElementById('customerProofTime');
        const linkEl = document.getElementById('customerProofDirectLink');

        function openModal(el) {
            const url = el.dataset.proofUrl || '';
            img.src = url;
            orderEl.textContent = el.dataset.orderNumber || '-';
            totalEl.textContent = el.dataset.total || '-';
            timeEl.textContent = el.dataset.uploadedAt || '-';
            linkEl.href = url;
            modal.hidden = false;
            document.body.style.overflow = 'hidden';
        }
        function closeModal() {
            modal.hidden = true;
            document.body.style.overflow = '';
            img.removeAttribute('src');
        }
        document.querySelectorAll('[data-open-proof]').forEach(el => {
            el.addEventListener('click', () => openModal(el));
        });
        document.getElementById('closeCustomerProofBtn')?.addEventListener('click', closeModal);
        document.getElementById('customerProofBackdrop')?.addEventListener('click', closeModal);
        document.addEventListener('keydown', e => {
            if (e.key === 'Escape' && !modal.hidden) closeModal();
        });
    })();
</script>
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
