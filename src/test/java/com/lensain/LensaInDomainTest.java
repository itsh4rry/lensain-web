package com.lensain;

import com.lensain.controller.AdminServlet.StockTransition;
import com.lensain.model.CartItem;
import com.lensain.model.Product;
import com.lensain.model.ProductImage;
import com.lensain.model.ProductVariant;
import com.lensain.model.User;
import com.lensain.service.ProductSearchService;
import com.lensain.service.ProductSearchService.RecommendedProduct;
import com.lensain.service.ProductSearchService.SearchCriteria;
import com.lensain.service.ProductSearchService.SearchOutcome;
import com.lensain.util.DBConnection;
import com.lensain.util.PaymentProofHelper;
import com.lensain.util.UploadStorageHelper;
import com.zaxxer.hikari.HikariConfig;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.nio.file.Path;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Pengujian domain, keranjang, keamanan upload, transisi stok pesanan,
 * serta pencarian multi-kriteria & mesin rekomendasi Lensa.in.
 * Jalankan dengan: mvn test
 */
public class LensaInDomainTest {

    public static void main(String[] args) {
        LensaInDomainTest suite = new LensaInDomainTest();
        suite.cartItemCalculationsAndNullSafety();
        suite.userAndProductImageModels();
        suite.paymentProofValidationAndPathSafety();
        suite.uploadStorageFilenameAndPersistentPathSafety();
        suite.adminOrderStockTransitionLogic();
        suite.hikariPoolConfigurationSafety();
        suite.searchAndRecommendationMultiCriteria();
        System.out.println("ALL LENSA.IN JUNIT DOMAIN TESTS PASSED");
    }

    @Test
    void cartItemCalculationsAndNullSafety() {
        // 1. Produk dasar tanpa varian
        Product product = new Product();
        product.setId(1L);
        product.setSku("LEN-UNI-001");
        product.setName("Astra Classic Black");
        product.setPrice(new BigDecimal("450000"));
        product.setStockQuantity(25);
        product.setFeatured(true);

        CartItem itemWithoutVariant = new CartItem(product, null, 2);
        assertEquals(new BigDecimal("450000"), itemWithoutVariant.getUnitPrice(), "Unit price tanpa varian");
        assertEquals(new BigDecimal("900000"), itemWithoutVariant.getSubtotal(), "Subtotal tanpa varian");

        // 2. Produk dengan varian & biaya tambahan lensa
        ProductVariant variant = new ProductVariant();
        variant.setId(10L);
        variant.setProductId(1L);
        variant.setColorName("Black");
        variant.setLensOption("Blue Light Pro");
        variant.setAdditionalPrice(new BigDecimal("75000"));
        variant.setStockQuantity(5);
        variant.setActive(true);

        CartItem itemWithVariant = new CartItem(product, variant, 3);
        assertEquals(new BigDecimal("525000"), itemWithVariant.getUnitPrice(), "Unit price dengan varian");
        assertEquals(new BigDecimal("1575000"), itemWithVariant.getSubtotal(), "Subtotal dengan varian");

        // 3. Produk dengan harga null tetap aman (tidak NPE)
        Product nullPriceProduct = new Product();
        nullPriceProduct.setId(2L);
        CartItem safeItem = new CartItem(nullPriceProduct, null, 1);
        assertEquals(BigDecimal.ZERO, safeItem.getUnitPrice(), "Unit price fallback nol");
        assertEquals(BigDecimal.ZERO, safeItem.getSubtotal(), "Subtotal fallback nol");
    }

    @Test
    void userAndProductImageModels() {
        User user = new User();
        user.setId(1L);
        user.setFullName("Admin Lensa.in");
        user.setEmail("admin@gmail.com");
        user.setRole("ADMIN");
        user.setActive(true);
        assertEquals("ADMIN", user.getRole(), "Role admin");
        assertTrue(user.isActive(), "Status user aktif");

        ProductImage img = new ProductImage();
        img.setProductId(1L);
        img.setImagePath("/uploads/products/astra-classic-black.png");
        img.setPrimary(true);
        assertTrue(img.isPrimary(), "Primary image flag");
    }

    @Test
    void paymentProofValidationAndPathSafety() {
        byte[] pngHeader = new byte[]{(byte) 137, 80, 78, 71, 13, 10, 26, 10, 0};
        byte[] jpgHeader = new byte[]{(byte) 255, (byte) 216, (byte) 255, 0};
        byte[] webpHeader = new byte[]{'R', 'I', 'F', 'F', 0, 0, 0, 0, 'W', 'E', 'B', 'P'};

        assertEquals(".png", PaymentProofHelper.detectImageExtension(pngHeader), "Deteksi header PNG");
        assertEquals(".jpg", PaymentProofHelper.detectImageExtension(jpgHeader), "Deteksi header JPG");
        assertEquals(".webp", PaymentProofHelper.detectImageExtension(webpHeader), "Deteksi header WebP");
        assertTrue(PaymentProofHelper.isSafeRelativePath("uploads/payment-proofs/550e8400-e29b-41d4-a716-446655440000.png"),
                "Path bukti bayar valid");
        assertFalse(PaymentProofHelper.isSafeRelativePath("../etc/passwd"), "Tolak path traversal");
        assertFalse(PaymentProofHelper.isSafeRelativePath("uploads/payment-proofs/shell.jsp"), "Tolak ekstensi non-gambar");
        assertThrows(IllegalArgumentException.class,
                () -> PaymentProofHelper.detectImageExtension("<html>not-an-image</html>".getBytes()),
                "Tolak file bukan gambar");
    }

    @Test
    void uploadStorageFilenameAndPersistentPathSafety() {
        assertTrue(UploadStorageHelper.isSafeImageFilename("astra-classic-black.png"));
        assertTrue(UploadStorageHelper.isSafeImageFilename("550e8400-e29b-41d4-a716-446655440000.webp"));
        assertFalse(UploadStorageHelper.isSafeImageFilename("../secret.png"));
        assertFalse(UploadStorageHelper.isSafeImageFilename("sub/dir.png"));
        assertFalse(UploadStorageHelper.isSafeImageFilename("shell.jsp"));
        assertEquals("image/png", UploadStorageHelper.contentTypeForFilename("frame.png"));
        assertEquals("image/jpeg", UploadStorageHelper.contentTypeForFilename("frame.JPG"));
        assertEquals("image/webp", UploadStorageHelper.contentTypeForFilename("frame.webp"));

        String prev = System.getProperty("lensain.upload_dir");
        try {
            System.setProperty("lensain.upload_dir", "/tmp/lensain-custom-uploads");
            Path productsDir = UploadStorageHelper.resolvePersistentSubdir("products");
            assertEquals(Path.of("/tmp/lensain-custom-uploads/products").toAbsolutePath().normalize(), productsDir);
        } finally {
            if (prev == null) {
                System.clearProperty("lensain.upload_dir");
            } else {
                System.setProperty("lensain.upload_dir", prev);
            }
        }
    }

    @Test
    void adminOrderStockTransitionLogic() {
        assertEquals(StockTransition.RESTOCK, StockTransition.resolve("PENDING_PAYMENT", "CANCELLED"));
        assertEquals(StockTransition.RESTOCK, StockTransition.resolve("PROCESSING", "CANCELLED"));
        assertEquals(StockTransition.NONE, StockTransition.resolve("CANCELLED", "CANCELLED"));
        assertEquals(StockTransition.NONE, StockTransition.resolve("PENDING_PAYMENT", "PROCESSING"));
        assertEquals(StockTransition.NONE, StockTransition.resolve("PROCESSING", "SHIPPED"));
        assertEquals(StockTransition.DEDUCT, StockTransition.resolve("CANCELLED", "PROCESSING"));
    }

    @Test
    void hikariPoolConfigurationSafety() {
        String prevMax = System.getProperty("lensain.db_pool_max");
        String prevMin = System.getProperty("lensain.db_pool_min_idle");
        try {
            System.clearProperty("lensain.db_pool_max");
            System.clearProperty("lensain.db_pool_min_idle");
            HikariConfig defaultCfg = DBConnection.buildConfig();
            assertEquals("LensaInPool", defaultCfg.getPoolName());
            assertEquals(8, defaultCfg.getMaximumPoolSize());
            assertEquals(2, defaultCfg.getMinimumIdle());

            System.setProperty("lensain.db_pool_max", "4");
            System.setProperty("lensain.db_pool_min_idle", "10");
            HikariConfig clampedCfg = DBConnection.buildConfig();
            assertEquals(4, clampedCfg.getMaximumPoolSize());
            assertEquals(4, clampedCfg.getMinimumIdle(), "minIdle tidak boleh melebihi maxPoolSize");
        } finally {
            if (prevMax == null) System.clearProperty("lensain.db_pool_max");
            else System.setProperty("lensain.db_pool_max", prevMax);
            if (prevMin == null) System.clearProperty("lensain.db_pool_min_idle");
            else System.setProperty("lensain.db_pool_min_idle", prevMin);
        }
    }

    @Test
    void searchAndRecommendationMultiCriteria() {
        List<Product> catalog = List.of(
                sampleProduct(1, 3, "Kacamata Unisex", "kacamata-unisex", "LEN-UNI-001", "Astra Classic Black",
                        "Frame rectangle klasik hitam pekat.", "Rectangle", "Acetate", "Black", "Single Vision / Clear", "450000", true),
                sampleProduct(2, 2, "Kacamata Wanita", "kacamata-wanita", "LEN-WOM-002", "Luna Soft Gold",
                        "Frame bulat minimalis berlapis warna soft gold.", "Round", "Metal", "Soft Gold", "Anti-Reflective", "520000", true),
                sampleProduct(3, 4, "Sunglasses", "sunglasses", "LEN-SUN-003", "Solstice Olive",
                        "Kacamata aviator olive outdoor.", "Aviator", "Acetate & Metal", "Olive", "UV400 Polarized", "580000", true),
                sampleProduct(4, 2, "Kacamata Wanita", "kacamata-wanita", "LEN-WOM-004", "Velvet Noir Cat-Eye",
                        "Siluet cat-eye hitam glossy dengan aksen emas.", "Cat-Eye", "Premium Acetate", "Black Gold", "Blue Light / Clear", "495000", true),
                sampleProduct(5, 1, "Kacamata Pria", "kacamata-pria", "LEN-MEN-005", "Orion Titanium Slate",
                        "Frame kotak ultra-ringan titanium gunmetal untuk kerja.", "Square", "Titanium", "Gunmetal", "Blue Light Shield", "640000", true),
                sampleProduct(6, 5, "Blue Light Glasses", "blue-light-glasses", "LEN-BLU-006", "Aether Cyber Clear",
                        "Frame geometris crystal clear anti-radiasi layar digital.", "Geometric", "Crystal Acetate", "Crystal Clear", "Blue Light Filter", "475000", false),
                sampleProduct(7, 4, "Sunglasses", "sunglasses", "LEN-SUN-008", "Eclipse Matte Onyx",
                        "Sunglasses wayfarer hitam matte UV400.", "Wayfarer", "Matte Acetate", "Matte Black", "Polarized Smoke", "560000", false),
                sampleProduct(8, 2, "Kacamata Wanita", "kacamata-wanita", "LEN-WOM-009", "Celeste Rose Quartz",
                        "Frame oval rose gold lembut.", "Oval", "Stainless Metal", "Rose Gold", "Photochromic / Clear", "510000", false),
                sampleProduct(9, 1, "Kacamata Pria", "kacamata-pria", "LEN-MEN-017", "Sovereign Half-Rim Noir",
                        "Frame semi-rimless eksekutif hitam chrome.", "Half-Rim", "Stainless & Acetate", "Black Chrome", "Blue Light / Clear", "525000", false),
                sampleProduct(10, 3, "Kacamata Unisex", "kacamata-unisex", "LEN-UNI-016", "Nordic Amber Round",
                        "Frame bulat keyhole honey tortoise.", "Round", "Bio-Acetate", "Honey Tortoise", "Single Vision / Minus", "465000", false),
                sampleProduct(11, 6, "Aksesoris", "aksesoris", "LEN-ACC-019", "Obsidian Leather Case",
                        "Kotak pelindung kacamata hitam matte.", "Aksesoris", "Vegan Leather", "Matte Black", "Hardcase Pelindung", "145000", true)
        );

        ProductSearchService svc = new ProductSearchService();

        // Cari berdasarkan NAMA
        SearchOutcome byName = svc.searchAndRecommend(catalog, new SearchCriteria("Astra", "", "", "", ""));
        assertEquals(1, byName.matchedProducts().size(), "Cari nama Astra");
        assertEquals("LEN-UNI-001", byName.matchedProducts().get(0).getSku(), "Hasil utama Astra");
        assertFalse(byName.recommendations().isEmpty(), "Rekomendasi muncul saat cari nama");
        Set<Long> nameRecIds = byName.recommendations().stream().map(r -> r.product().getId()).collect(Collectors.toSet());
        assertFalse(nameRecIds.contains(1L), "Rekomendasi tidak menduplikasi hasil utama");

        // Cari berdasarkan BENTUK ('bulat', 'kotak', 'kotak kacamata')
        SearchOutcome byBulat = svc.searchAndRecommend(catalog, new SearchCriteria("bulat", "", "", "", ""));
        assertEquals(2, byBulat.matchedProducts().size(), "Cari bentuk bulat");
        assertFalse(byBulat.recommendations().isEmpty(), "Rekomendasi bentuk bulat tersedia");
        assertTrue(byBulat.recommendations().stream().anyMatch(r -> "Oval".equals(r.product().getFrameShape())),
                "Oval direkomendasikan untuk pencarian bentuk bulat");

        SearchOutcome byKotak = svc.searchAndRecommend(catalog, new SearchCriteria("kotak", "", "", "", ""));
        assertEquals("square", byKotak.detected().effectiveShape(), "Kata 'kotak' terdeteksi sebagai bentuk square");
        assertTrue(byKotak.matchedProducts().stream().anyMatch(p -> "LEN-MEN-005".equals(p.getSku())),
                "Square frame muncul untuk kata 'kotak'");

        SearchOutcome byKotakKacamata = svc.searchAndRecommend(catalog, new SearchCriteria("kotak kacamata", "", "", "", ""));
        assertEquals("aksesoris", byKotakKacamata.detected().effectiveUsage(), "Frasa 'kotak kacamata' terdeteksi sebagai aksesoris");
        assertTrue(byKotakKacamata.matchedProducts().stream().anyMatch(p -> "LEN-ACC-019".equals(p.getSku())),
                "Hardcase muncul untuk 'kotak kacamata'");

        // Cari berdasarkan WARNA ('hitam')
        SearchOutcome byHitam = svc.searchAndRecommend(catalog, new SearchCriteria("", "", "hitam", "", ""));
        assertTrue(byHitam.matchedProducts().size() >= 4, "Produk warna hitam ditemukan");
        assertFalse(byHitam.recommendations().isEmpty(), "Rekomendasi warna hitam tersedia");

        // Cari berdasarkan JENIS KELAMIN ('pria')
        SearchOutcome byPria = svc.searchAndRecommend(catalog, new SearchCriteria("", "", "", "pria", ""));
        assertFalse(byPria.matchedProducts().isEmpty(), "Produk pria ditemukan");
        assertEquals("pria", ProductSearchService.resolveGender(byPria.matchedProducts().get(0)), "Produk khusus Pria di urutan teratas");
        assertTrue(byPria.matchedProducts().stream().noneMatch(p -> "wanita".equals(ProductSearchService.resolveGender(p))),
                "Produk khusus Wanita tidak masuk hasil Pria");
        assertFalse(byPria.recommendations().isEmpty(), "Rekomendasi gender pria tersedia");

        // Cari berdasarkan JENIS PENGGUNAAN ('anti radiasi' & 'kacamata hitam')
        SearchOutcome byAntiRadiasi = svc.searchAndRecommend(catalog, new SearchCriteria("anti radiasi", "", "", "", ""));
        assertTrue(byAntiRadiasi.matchedProducts().size() >= 4, "Produk anti radiasi ditemukan");
        assertFalse(byAntiRadiasi.recommendations().isEmpty(), "Rekomendasi anti radiasi tersedia");

        SearchOutcome bySunglasses = svc.searchAndRecommend(catalog, new SearchCriteria("kacamata hitam", "", "", "", ""));
        assertEquals("outdoor", bySunglasses.detected().effectiveUsage(), "Kacamata hitam terdeteksi outdoor/sunglasses");
        assertEquals("LEN-SUN-008", bySunglasses.matchedProducts().get(0).getSku(), "Sunglasses hitam di urutan pertama");
        assertFalse(bySunglasses.recommendations().isEmpty(), "Rekomendasi kacamata hitam tersedia");

        // Kombinasi kriteria tanpa hasil tepat -> fallback rekomendasi terdekat
        SearchOutcome fallback = svc.searchAndRecommend(catalog, new SearchCriteria("", "round", "hitam", "", ""));
        assertTrue(fallback.exactMatchEmpty(), "Kombinasi round+hitam tidak punya exact match di sample");
        assertTrue(fallback.recommendations().size() >= 4, "Fallback rekomendasi tetap terisi");
        RecommendedProduct topRec = fallback.recommendations().get(0);
        assertTrue(topRec.matchPercent() >= 60 && topRec.matchPercent() <= 98, "Skor persentase rekomendasi valid");
        assertTrue(topRec.reason() != null && !topRec.reason().isBlank(), "Alasan rekomendasi tidak kosong");

        // Pencarian bebas multi-kriteria ('bulat wanita')
        SearchOutcome multiFree = svc.searchAndRecommend(catalog, new SearchCriteria("bulat wanita", "", "", "", ""));
        assertEquals("round", multiFree.detected().effectiveShape(), "Deteksi bentuk bulat");
        assertEquals("wanita", multiFree.detected().effectiveGender(), "Deteksi gender wanita");
        assertEquals("LEN-WOM-002", multiFree.matchedProducts().get(0).getSku(), "Luna Soft Gold urutan pertama untuk bulat wanita");
        assertFalse(multiFree.recommendations().isEmpty(), "Rekomendasi multi-kriteria tersedia");

        // Kata kunci tidak dikenal -> fallback rekomendasi kurasi tetap muncul
        SearchOutcome unknown = svc.searchAndRecommend(catalog, new SearchCriteria("merek-tidak-ada-xyz", "", "", "", ""));
        assertTrue(unknown.exactMatchEmpty(), "Kata kunci tak dikenal -> exactMatchEmpty");
        assertFalse(unknown.recommendations().isEmpty(), "Tetap menampilkan rekomendasi kurasi");
    }

    private static Product sampleProduct(
            long id, long catId, String catName, String catSlug, String sku, String name,
            String desc, String shape, String material, String color, String lens, String price, boolean featured
    ) {
        Product p = new Product();
        p.setId(id);
        p.setCategoryId(catId);
        p.setCategoryName(catName);
        p.setCategorySlug(catSlug);
        p.setSku(sku);
        p.setName(name);
        p.setDescription(desc);
        p.setFrameShape(shape);
        p.setFrameMaterial(material);
        p.setFrameColor(color);
        p.setLensType(lens);
        p.setPrice(new BigDecimal(price));
        p.setStockQuantity(20);
        p.setFeatured(featured);
        return p;
    }
}
