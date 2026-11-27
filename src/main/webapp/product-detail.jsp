<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="com.lensain.model.Product" %>
<%@ page import="com.lensain.model.ProductImage" %>
<%@ page import="com.lensain.model.ProductVariant" %>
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

    private String formatRupiah(BigDecimal amount) {
        if (amount == null) return "Rp 0";
        NumberFormat nf = NumberFormat.getNumberInstance(new Locale("id", "ID"));
        nf.setMaximumFractionDigits(0);
        return "Rp " + nf.format(amount);
    }
%>
<%
    Product product = (Product) request.getAttribute("product");
    List<ProductImage> images = (List<ProductImage>) request.getAttribute("images");
    List<ProductVariant> variants = (List<ProductVariant>) request.getAttribute("variants");
    String context = request.getContextPath();

    if (product == null) {
        response.sendError(404, "Produk tidak ditemukan");
        return;
    }

    boolean isLoggedIn = session.getAttribute("userId") != null;
    Map<String, CartItem> cart = (Map<String, CartItem>) session.getAttribute("cart");
    int cartCount = 0;
    if (cart != null) {
        for (CartItem item : cart.values()) {
            if (item != null) cartCount += item.getQuantity();
        }
    }

    String firstImage = null;
    if (images != null && !images.isEmpty()) {
        for (ProductImage img : images) {
            if (img.getImagePath() != null && !img.getImagePath().isBlank()) {
                String path = img.getImagePath().trim();
                if (path.startsWith("http://") || path.startsWith("https://")) {
                    firstImage = path;
                } else {
                    firstImage = context + (path.startsWith("/") ? path : "/" + path);
                }
                break;
            }
        }
    }

    String description = (product.getDescription() == null || product.getDescription().isBlank())
        ? "Temukan kenyamanan dan gaya dalam setiap detail."
        : product.getDescription();

    boolean hasVariants = variants != null && !variants.isEmpty();
    boolean hasAvailableStock = product.getStockQuantity() > 0;
    long firstAvailableVariantId = -1;

    if (hasVariants) {
        hasAvailableStock = false;
        for (ProductVariant variant : variants) {
            if (variant.getStockQuantity() > 0) {
                hasAvailableStock = true;
                if (firstAvailableVariantId == -1) {
                    firstAvailableVariantId = variant.getId();
                }
            }
        }
    }

    BigDecimal basePrice = product.getPrice() == null ? BigDecimal.ZERO : product.getPrice();
    boolean isAccessory = "aksesoris".equalsIgnoreCase(product.getFrameShape())
            || (product.getSku() != null && product.getSku().toUpperCase().startsWith("LEN-ACC"));
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#0b0d09">
    <title><%=escHtml(product.getName())%> | Lensa.in</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Manrope:ital,wght@0,400;0,500;0,600;0,700;0,800;1,700;1,800&display=swap" rel="stylesheet">
    <link href="<%=context%>/assets/css/style.css?v=mobile-full-1" rel="stylesheet">
</head>
<body class="detail-page">
<header class="site-header">
    <a class="brand" href="<%=context%>/" aria-label="Lensa.in — Beranda">
        <img class="brand-mark" src="<%=context%>/assets/images/logolensain.png" alt="Logo Lensa.in">
        <span class="brand-word">lensa<span>.in</span><small>OPTIK &amp; EYEWEAR</small></span>
    </a>
    <nav class="main-nav" aria-label="Navigasi utama">
        <a href="<%=context%>/">Beranda</a>
        <a class="nav-active" href="<%=context%>/products">Semua Produk</a>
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

<main class="detail-main">
    <div class="detail-breadcrumb">
        <a class="account-back" href="<%=context%>/products">← Kembali ke katalog</a>
        <nav class="breadcrumb-trail" aria-label="Breadcrumb">
            <a href="<%=context%>/">Beranda</a>
            <span>/</span>
            <a href="<%=context%>/products">Koleksi</a>
            <span>/</span>
            <strong><%=escHtml(product.getName())%></strong>
        </nav>
    </div>

    <div class="detail-layout">
        <!-- GALERI PRODUK -->
        <div class="detail-gallery-card">
            <div class="detail-stage">
                <% if (firstImage != null) { %>
                    <img id="mainProductImage"
                         class="detail-main-img"
                         src="<%=escHtml(firstImage)%>"
                         alt="<%=escHtml(product.getName())%>"
                         onerror="this.style.display='none';document.getElementById('imageFallback').style.display='flex';">
                    <div id="imageFallback" class="detail-fallback" style="display:none;">
                        <svg viewBox="0 0 54 30" aria-hidden="true"><path d="M3 8h8l3 2h6a7 7 0 1 1 0 11h-5a7 7 0 0 1-7-7V9M51 8h-8l-3 2h-6a7 7 0 1 0 0 11h5a7 7 0 0 0 7-7V9M23 13h8"/></svg>
                        <span>Lensa.in Eyewear</span>
                    </div>
                <% } else { %>
                    <div class="detail-fallback">
                        <svg viewBox="0 0 54 30" aria-hidden="true"><path d="M3 8h8l3 2h6a7 7 0 1 1 0 11h-5a7 7 0 0 1-7-7V9M51 8h-8l-3 2h-6a7 7 0 1 0 0 11h5a7 7 0 0 0 7-7V9M23 13h8"/></svg>
                        <span>Lensa.in Eyewear</span>
                    </div>
                <% } %>
            </div>

            <% if (images != null && images.size() > 1) { %>
                <div class="detail-thumbs" role="list" aria-label="Galeri gambar produk">
                    <%
                        boolean firstThumb = true;
                        for (ProductImage img : images) {
                            if (img.getImagePath() == null || img.getImagePath().isBlank()) continue;
                            String thumbPath = img.getImagePath().trim();
                            if (!thumbPath.startsWith("http://") && !thumbPath.startsWith("https://")) {
                                thumbPath = context + (thumbPath.startsWith("/") ? thumbPath : "/" + thumbPath);
                            }
                    %>
                        <button type="button"
                                class="detail-thumb-btn <%=firstThumb ? "active" : ""%>"
                                data-src="<%=escHtml(thumbPath)%>"
                                onclick="changeProductImage(this)">
                            <img src="<%=escHtml(thumbPath)%>"
                                 alt="<%=escHtml(img.getAltText() == null ? product.getName() : img.getAltText())%>">
                        </button>
                    <%
                            firstThumb = false;
                        }
                    %>
                </div>
            <% } %>
        </div>

        <!-- PANEL INFORMASI PRODUK -->
        <div class="detail-panel">
            <div class="detail-header-top">
                <span class="detail-sku">SKU · <%=escHtml(product.getSku())%></span>
                <span class="detail-stock-badge <%=hasAvailableStock ? "" : "out"%>" id="stockBadge">
                    <i></i>
                    <span id="stockBadgeText"><%=hasAvailableStock ? "Stok Tersedia" : "Stok Habis"%></span>
                </span>
            </div>

            <h1 class="detail-title"><%=escHtml(product.getName())%></h1>
            <p class="detail-desc"><%=escHtml(description)%></p>

            <div class="detail-price-box">
                <div>
                    <div class="detail-price-main" id="dynamicPrice" data-base-price="<%=basePrice.toPlainString()%>">
                        <%=formatRupiah(basePrice)%>
                    </div>
                    <span class="detail-price-note" id="priceNote">Harga dasar produk</span>
                </div>
                <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap">
                    <button type="button" class="btn-wishlist-detail" data-wishlist-btn data-wishlist-sku="<%=escHtml(product.getSku())%>" aria-pressed="false">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20.8 8.8c0 5.1-8.8 11-8.8 11s-8.8-5.9-8.8-11A4.7 4.7 0 0 1 12 6.4a4.7 4.7 0 0 1 8.8 2.4Z"/></svg>
                        <span data-wishlist-label>Simpan ke Favorit</span>
                    </button>
                    <% if (!isAccessory) { %>
                    <button type="button" class="btn-tryon-card" data-open-tryon data-tryon-sku="<%=escHtml(product.getSku())%>" data-tryon-title="<%=escHtml(product.getName())%>">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="6.5" cy="14" r="3.5"/><circle cx="17.5" cy="14" r="3.5"/><path d="M10 14h4M3 13l-1-2M21 13l1-2"/></svg>
                        Coba Virtual Try-On 👓
                    </button>
                    <% } %>
                </div>
            </div>

            <!-- SPESIFIKASI FRAME -->
            <p class="detail-section-label"><span>Spesifikasi Frame</span></p>
            <div class="detail-specs-grid">
                <div class="detail-spec-item">
                    <small>Bentuk Frame</small>
                    <strong><%=escHtml(product.getFrameShape() == null || product.getFrameShape().isBlank() ? "-" : product.getFrameShape())%></strong>
                </div>
                <div class="detail-spec-item">
                    <small>Material</small>
                    <strong><%=escHtml(product.getFrameMaterial() == null || product.getFrameMaterial().isBlank() ? "-" : product.getFrameMaterial())%></strong>
                </div>
                <div class="detail-spec-item">
                    <small>Warna Utama</small>
                    <strong><%=escHtml(product.getFrameColor() == null || product.getFrameColor().isBlank() ? "-" : product.getFrameColor())%></strong>
                </div>
                <div class="detail-spec-item">
                    <small>Jenis Lensa</small>
                    <strong><%=escHtml(product.getLensType() == null || product.getLensType().isBlank() ? "-" : product.getLensType())%></strong>
                </div>
            </div>

            <!-- FORM TAMBAH KERANJANG -->
            <form action="<%=context%>/cart" method="post" id="addToCartForm">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="productId" value="<%=product.getId()%>">

                <p class="detail-section-label">
                    <span>Pilih Variasi &amp; Lensa</span>
                    <% if (hasVariants) { %>
                        <small style="color:#9ca292;font-weight:600;text-transform:none;letter-spacing:0"><%=variants.size()%> opsi</small>
                    <% } %>
                </p>

                <% if (hasVariants) { %>
                    <div class="variant-list">
                        <% for (ProductVariant variant : variants) {
                            boolean vAvailable = variant.getStockQuantity() > 0;
                            boolean isDefaultChecked = (variant.getId() == firstAvailableVariantId);
                            BigDecimal addPrice = variant.getAdditionalPrice() == null ? BigDecimal.ZERO : variant.getAdditionalPrice();
                            boolean hasAddPrice = addPrice.compareTo(BigDecimal.ZERO) > 0;
                        %>
                        <label class="variant-card <%=vAvailable ? "" : "disabled"%>">
                            <input type="radio"
                                   name="variantId"
                                   value="<%=variant.getId()%>"
                                   data-additional="<%=addPrice.toPlainString()%>"
                                   data-stock="<%=variant.getStockQuantity()%>"
                                   <%=vAvailable ? "" : "disabled"%>
                                   <%=isDefaultChecked ? "checked" : ""%>
                                   required>
                            <div>
                                <span class="variant-title">
                                    <%=escHtml(variant.getColorName() == null ? "Pilihan Warna" : variant.getColorName())%>
                                    · <%=escHtml(variant.getLensOption() == null ? "Lensa Standar" : variant.getLensOption())%>
                                </span>
                                <span class="variant-sub">
                                    Ukuran: <%=escHtml(variant.getSizeLabel() == null ? "Standar" : variant.getSizeLabel())%>
                                    · SKU: <%=escHtml(variant.getVariantSku())%>
                                </span>
                            </div>
                            <div class="variant-meta-right">
                                <% if (hasAddPrice) { %>
                                    <span class="variant-extra">+ <%=formatRupiah(addPrice)%></span>
                                <% } else { %>
                                    <span class="variant-extra">Termasuk</span>
                                <% } %>
                                <span class="variant-stock">
                                    <%=vAvailable ? ("Stok: " + variant.getStockQuantity()) : "Habis"%>
                                </span>
                            </div>
                        </label>
                        <% } %>
                    </div>
                <% } else { %>
                    <p class="detail-desc" style="margin-bottom:20px;font-size:.82rem">
                        Produk ini tersedia dalam konfigurasi standar (<%=product.getStockQuantity()%> unit tersedia).
                    </p>
                <% } %>

                <p class="detail-section-label"><span>Jumlah Pembelian</span></p>
                <div class="purchase-row">
                    <div class="qty-stepper" aria-label="Pengatur jumlah produk">
                        <button type="button" class="qty-btn" id="qtyMinus" aria-label="Kurangi jumlah" <%=!hasAvailableStock ? "disabled" : ""%>>−</button>
                        <input type="number"
                               id="quantity"
                               name="quantity"
                               class="qty-input"
                               value="1"
                               min="1"
                               max="<%=product.getStockQuantity() > 0 ? product.getStockQuantity() : 99%>"
                               required
                               <%=!hasAvailableStock ? "disabled" : ""%>>
                        <button type="button" class="qty-btn" id="qtyPlus" aria-label="Tambah jumlah" <%=!hasAvailableStock ? "disabled" : ""%>>+</button>
                    </div>

                    <button class="button button-neon detail-submit-btn"
                            type="submit"
                            <%=!hasAvailableStock ? "disabled" : ""%>>
                        <% if (hasAvailableStock) { %>
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M3 4h2l2.1 11.1a2 2 0 0 0 2 1.6h8.8a2 2 0 0 0 1.9-1.4L22 8H6"/><circle cx="10" cy="20" r="1"/><circle cx="18" cy="20" r="1"/>
                            </svg>
                            TAMBAH KE KERANJANG <span>→</span>
                        <% } else { %>
                            STOK SEDANG HABIS
                        <% } %>
                    </button>
                </div>

                <div class="detail-perks">
                    <div class="detail-perk">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m12 2 8 3v6c0 5.2-3.5 8.8-8 11-4.5-2.2-8-5.8-8-11V5l8-3Z"/><path d="m9 12 2 2 4-4"/></svg>
                        <span>Garansi Kualitas</span>
                    </div>
                    <div class="detail-perk">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="2" y="7" width="13" height="10" rx="1"/><path d="M15 10h4l3 3v4h-7z"/><circle cx="6.5" cy="18.5" r="1.5"/><circle cx="18.5" cy="18.5" r="1.5"/></svg>
                        <span>Pengiriman Aman</span>
                    </div>
                    <div class="detail-perk">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3l9 4.5v9L12 21l-9-4.5v-9L12 3z"/><path d="M12 12l9-4.5M12 12v9M12 12L3 7.5"/></svg>
                        <span>Hardcase &amp; Lap Microfiber</span>
                    </div>
                </div>
            </form>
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
    function changeProductImage(btn) {
        const imageUrl = btn.getAttribute('data-src');
        const mainImage = document.getElementById('mainProductImage');
        const fallback = document.getElementById('imageFallback');

        document.querySelectorAll('.detail-thumb-btn').forEach(b => b.classList.remove('active'));
        btn.classList.add('active');

        if (mainImage && imageUrl) {
            mainImage.src = imageUrl;
            mainImage.style.display = 'block';
        }
        if (fallback) {
            fallback.style.display = 'none';
        }
    }

    (function () {
        const priceEl = document.getElementById('dynamicPrice');
        const priceNote = document.getElementById('priceNote');
        const qtyInput = document.getElementById('quantity');
        const minusBtn = document.getElementById('qtyMinus');
        const plusBtn = document.getElementById('qtyPlus');
        const variantRadios = document.querySelectorAll('input[name="variantId"]');
        const basePrice = priceEl ? parseFloat(priceEl.dataset.basePrice || '0') : 0;
        const rupiahFormatter = new Intl.NumberFormat('id-ID');

        function updateVariantSelection() {
            const checked = document.querySelector('input[name="variantId"]:checked');
            if (!checked) return;
            const addPrice = parseFloat(checked.dataset.additional || '0');
            const stock = parseInt(checked.dataset.stock || '99', 10);
            const total = basePrice + addPrice;

            if (priceEl) {
                priceEl.textContent = 'Rp ' + rupiahFormatter.format(total);
            }
            if (priceNote) {
                priceNote.textContent = addPrice > 0
                    ? ('Termasuk tambahan variasi Rp ' + rupiahFormatter.format(addPrice))
                    : 'Harga sesuai variasi terpilih';
            }
            if (qtyInput && stock > 0) {
                qtyInput.max = stock;
                if (parseInt(qtyInput.value || '1', 10) > stock) {
                    qtyInput.value = stock;
                }
            }
        }

        variantRadios.forEach(radio => {
            radio.addEventListener('change', updateVariantSelection);
        });
        updateVariantSelection();

        if (minusBtn && qtyInput) {
            minusBtn.addEventListener('click', () => {
                const current = parseInt(qtyInput.value || '1', 10);
                if (current > 1) qtyInput.value = current - 1;
            });
        }

        if (plusBtn && qtyInput) {
            plusBtn.addEventListener('click', () => {
                const current = parseInt(qtyInput.value || '1', 10);
                const max = parseInt(qtyInput.max || '99', 10);
                if (current < max) qtyInput.value = current + 1;
            });
        }

        const form = document.getElementById('addToCartForm');
        if (form) {
            form.addEventListener('submit', function (event) {
                if (qtyInput && parseInt(qtyInput.value || '0', 10) < 1) {
                    event.preventDefault();
                    alert('Jumlah produk minimal 1.');
                    return;
                }
                const selectedVariant = document.querySelector('input[name="variantId"]:checked');
                if (variantRadios.length > 0 && !selectedVariant) {
                    event.preventDefault();
                    alert('Silakan pilih variasi produk terlebih dahulu.');
                }
            });
        }
    })();
</script>
<script src="<%=context%>/assets/js/wishlist.js?v=wl-1" defer></script>
<%@ include file="/WEB-INF/jspf/virtual-tryon.jspf" %>
<%@ include file="/WEB-INF/jspf/music-player.jspf" %>
</body>
</html>
