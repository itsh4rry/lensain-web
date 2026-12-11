
package com.lensain.dao;

import com.lensain.model.Product;
import com.lensain.model.ProductImage;
import com.lensain.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class ProductDAO {

    private static final Logger LOGGER = Logger.getLogger(ProductDAO.class.getName());
    private static volatile boolean catalogEnsured = false;

    private record SeedProduct(
            int categoryId,
            String sku,
            String slug,
            String name,
            String description,
            String shape,
            String material,
            String color,
            String lensType,
            String price,
            String compareAtPrice,
            int stock,
            boolean featured,
            String imagePath
    ) {}

    private static final List<SeedProduct> DEFAULT_PRODUCTS = List.of(
            new SeedProduct(3, "LEN-UNI-001", "astra-classic-black", "Astra Classic Black",
                    "Frame rectangle klasik berwarna hitam pekat dengan material acetate pilihan yang nyaman digunakan sepanjang hari.",
                    "Rectangle", "Acetate", "Black", "Single Vision / Clear",
                    "450000", "550000", 25, true, "/uploads/products/astra-classic-black.png"),
            new SeedProduct(2, "LEN-WOM-002", "luna-soft-gold", "Luna Soft Gold",
                    "Frame bulat minimalis berlapis warna soft gold yang ringan, memberikan kesan anggun dan modern.",
                    "Round", "Metal", "Soft Gold", "Anti-Reflective",
                    "520000", "620000", 20, true, "/uploads/products/luna-soft-gold.png"),
            new SeedProduct(4, "LEN-SUN-003", "solstice-olive", "Solstice Olive",
                    "Kacamata gaya aviator double-bridge dengan nuansa olive transparan yang tegas dan berkarakter.",
                    "Aviator", "Acetate & Metal", "Olive", "UV400 Polarized",
                    "580000", "690000", 18, true, "/uploads/products/solstice-olive.png"),
            new SeedProduct(2, "LEN-WOM-004", "velvet-noir-cat-eye", "Velvet Noir Cat-Eye",
                    "Siluet cat-eye hitam glossy dengan sentuhan aksen engsel keemasan untuk tampilan tegas dan berkelas.",
                    "Cat-Eye", "Premium Acetate", "Black Gold", "Blue Light / Clear",
                    "495000", "590000", 22, true, "/uploads/products/velvet-noir-cateye.png"),
            new SeedProduct(1, "LEN-MEN-005", "orion-titanium-slate", "Orion Titanium Slate",
                    "Frame kotak ultra-ringan berbahan brushed titanium warna gunmetal grey untuk kenyamanan kerja seharian.",
                    "Square", "Titanium", "Gunmetal", "Blue Light Shield",
                    "640000", "750000", 16, true, "/uploads/products/orion-titanium-slate.png"),
            new SeedProduct(5, "LEN-BLU-006", "aether-cyber-clear", "Aether Cyber Clear",
                    "Frame geometris crystal clear transparan dengan perlindungan lensa anti-radiasi layar digital.",
                    "Geometric", "Crystal Acetate", "Crystal Clear", "Blue Light Filter",
                    "475000", "560000", 30, false, "/uploads/products/aether-cyber-clear.png"),
            new SeedProduct(3, "LEN-UNI-007", "havana-heritage-brow", "Havana Heritage Brow",
                    "Desain clubmaster browline ikonik dengan perpaduan motif tortoise hangat dan rim metal perak.",
                    "Browline", "Acetate & Stainless", "Tortoise", "Single Vision / Minus",
                    "535000", "640000", 19, false, "/uploads/products/havana-heritage-brow.png"),
            new SeedProduct(4, "LEN-SUN-008", "eclipse-matte-onyx", "Eclipse Matte Onyx",
                    "Sunglasses wayfarer hitam matte dengan lensa dark smoke UV400 untuk perlindungan maksimal di luar ruang.",
                    "Wayfarer", "Matte Acetate", "Matte Black", "Polarized Smoke",
                    "560000", "670000", 24, false, "/uploads/products/eclipse-matte-onyx.png"),
            new SeedProduct(2, "LEN-WOM-009", "celeste-rose-quartz", "Celeste Rose Quartz",
                    "Frame metal oval tipis bernuansa rose gold lembut yang manis, ringan, dan nyaman di wajah.",
                    "Oval", "Stainless Metal", "Rose Gold", "Photochromic / Clear",
                    "510000", "610000", 21, false, "/uploads/products/celeste-rose-quartz.png"),
            new SeedProduct(1, "LEN-MEN-010", "vortex-carbon-navigator", "Vortex Carbon Navigator",
                    "Frame navigator double-bridge futuristik dengan perpaduan carbon fiber matte dan titanium gelap yang kokoh sekaligus ultra-ringan.",
                    "Navigator", "Carbon & Titanium", "Carbon Black", "Blue Light Pro",
                    "685000", "820000", 15, true, "/uploads/products/vortex-carbon-navigator.png"),
            new SeedProduct(5, "LEN-BLU-011", "cyberia-neon-hexa", "Cyberia Neon Hexa",
                    "Desain geometris heksagonal tipis berbahan titanium obsidian dengan lensa khusus penangkal radiasi layar intensitas tinggi.",
                    "Hexagonal", "Titanium Alloy", "Matte Obsidian", "Blue Light Gaming Shield",
                    "620000", "740000", 20, true, "/uploads/products/cyberia-neon-hexa.png"),
            new SeedProduct(4, "LEN-SUN-012", "zenith-emerald-aviator", "Zenith Emerald Aviator",
                    "Sunglasses aviator berlapis emas 18k brushed dengan lensa polarized hijau zamrud untuk keteduhan visual maksimal.",
                    "Aviator", "Gold Plated Metal", "Gold Emerald", "UV400 Polarized Green",
                    "660000", "790000", 14, true, "/uploads/products/zenith-emerald-aviator.png"),
            new SeedProduct(3, "LEN-UNI-013", "kyoto-rimless-pure", "Kyoto Rimless Pure",
                    "Kacamata tanpa bingkai (rimless) bergaya minimalis Jepang dari pure titanium silver dengan bobot nyaris tak terasa.",
                    "Rimless", "Pure Titanium", "Brushed Silver", "Anti-Reflective Ultra Thin",
                    "710000", "850000", 12, true, "/uploads/products/kyoto-rimless-pure.png"),
            new SeedProduct(4, "LEN-SUN-015", "apex-stealth-visor", "Apex Stealth Visor",
                    "Kacamata hitam berdesain flat-top shield arsitektural dengan mono-lens dark smoke dan struktur TR90 titanium.",
                    "Shield", "TR90 & Titanium", "Matte Gunmetal", "UV400 Mirror Smoke",
                    "695000", "830000", 11, true, "/uploads/products/apex-stealth-visor.png"),
            new SeedProduct(3, "LEN-UNI-016", "nordic-amber-round", "Nordic Amber Round",
                    "Frame bulat keyhole-bridge bergaya intelektual klasik dalam balutan warna honey amber tortoise yang hangat.",
                    "Round", "Bio-Acetate", "Honey Tortoise", "Single Vision / Minus",
                    "465000", "560000", 28, false, "/uploads/products/nordic-amber-round.png"),
            new SeedProduct(1, "LEN-MEN-017", "sovereign-halfrim-noir", "Sovereign Half-Rim Noir",
                    "Frame semi-rimless eksekutif dengan garis atas hitam tegas dan detail jembatan chrome yang rapi dan profesional.",
                    "Half-Rim", "Stainless & Acetate", "Black Chrome", "Blue Light / Clear",
                    "525000", "630000", 19, false, "/uploads/products/sovereign-halfrim-noir.png"),
            new SeedProduct(6, "LEN-ACC-019", "obsidian-leather-hardcase", "Obsidian Leather Case",
                    "Kotak pelindung kacamata hard-shell berbalut kulit vegan hitam matte dengan lapisan beludru olive lembut dan pengunci magnetik.",
                    "Aksesoris", "Vegan Leather & Velvet", "Matte Black", "Hardcase Pelindung",
                    "145000", "185000", 40, true, "/uploads/products/obsidian-leather-hardcase.png"),
            new SeedProduct(6, "LEN-ACC-020", "lensapure-cleaning-kit", "LensaPure Cleaning Kit",
                    "Paket perawatan lensa berisi spray pembersih 60ml bebas alkohol anti-embun serta kain suede microfiber berjahit tepi.",
                    "Aksesoris", "Microfiber & Spray", "Charcoal Gold", "Perawatan Lensa",
                    "85000", "115000", 55, false, "/uploads/products/lensapure-cleaning-kit.png"),
            new SeedProduct(6, "LEN-ACC-021", "aurelia-eyewear-chain", "Aurelia Eyewear Chain",
                    "Rantai kalung kacamata berlapis emas 18k brushed dengan pengait silikon anti-selip yang cocok untuk semua jenis gagang frame.",
                    "Aksesoris", "18K Gold Plated", "Brushed Gold", "Tali & Rantai Frame",
                    "120000", "160000", 32, false, "/uploads/products/aurelia-eyewear-chain.png"),
            new SeedProduct(6, "LEN-ACC-022", "zenith-travel-organizer", "Zenith Travel Organizer",
                    "Kotak penyimpanan perjalanan berkapasitas 2 slot kacamata berbahan brushed aluminum gunmetal dengan trim kulit pelindung.",
                    "Aksesoris", "Aluminum & Suede", "Gunmetal Olive", "Travel Case 2-Slot",
                    "195000", "245000", 25, true, "/uploads/products/zenith-travel-case.png"),
            // 15 Koleksi Luxury Lensa.in (Rp 1.000.000 – Rp 2.000.000)
            new SeedProduct(1, "LEN-LUX-101", "monarch-24k-navigator", "Monarch 24K Navigator",
                    "Frame navigator double-bridge mewah berlapis emas 24K brushed dan beta-titanium Jepang, dilengkapi lensa Zeiss PhotoFusion X Blue yang beradaptasi otomatis dari layar ke cahaya luar ruang.",
                    "Navigator", "24K Gold & Beta-Titanium", "Brushed 24K Gold", "Zeiss PhotoFusion X Blue",
                    "1850000", "2250000", 8, true, "/uploads/products/monarch-24k-navigator.png"),
            new SeedProduct(1, "LEN-LUX-102", "valiant-forged-carbon", "Valiant Forged Carbon",
                    "Siluet kotak arsitektural berbahan forged carbon fiber kelas otomotif dengan gagang titanium gelap dan lensa Ultra-HD Blue Light Pro berlapis anti-pantul safir.",
                    "Square", "Forged Carbon & Titanium", "Matte Carbon Black", "Ultra-HD Blue Light Pro",
                    "1680000", "2050000", 10, true, "/uploads/products/valiant-forged-carbon.png"),
            new SeedProduct(1, "LEN-LUX-103", "regent-platinum-brow", "Regent Platinum Brow",
                    "Desain browline eksekutif yang memadukan Japanese acetate hitam pekat dengan bingkai bawah berlapis platinum serta lensa Sapphire Anti-Reflective sejernih kristal.",
                    "Browline", "Japanese Acetate & Platinum", "Black Platinum", "Sapphire Anti-Reflective",
                    "1450000", "1790000", 9, true, "/uploads/products/regent-platinum-brow.png"),
            new SeedProduct(1, "LEN-LUX-104", "imperial-horn-rectangle", "Imperial Horn Rectangle",
                    "Kacamata persegi panjang haute couture berbahan natural buffalo horn bermotif espresso eksklusif dengan engsel titanium ukir dan lensa ultra-tipis High-Index 1.74 Clear.",
                    "Rectangle", "Buffalo Horn & Titanium", "Dark Espresso Tortoise", "High-Index 1.74 Clear",
                    "1950000", "2390000", 6, true, "/uploads/products/imperial-horn-rectangle.png"),
            new SeedProduct(2, "LEN-LUX-105", "aurelia-diamond-cateye", "Aurelia Diamond Cat-Eye",
                    "Frame cat-eye skulptural dari Mazzucchelli acetate hitam glossy dengan tatahan sudut emas 18K diamond-cut dan lensa Crystal Anti-Glare Blue Light untuk tampilan elegan.",
                    "Cat-Eye", "Mazzucchelli Acetate & 18K Gold", "Obsidian Gold", "Crystal Anti-Glare Blue",
                    "1590000", "1950000", 11, true, "/uploads/products/aurelia-diamond-cateye.png"),
            new SeedProduct(2, "LEN-LUX-106", "seraphina-rose-butterfly", "Seraphina Rose Butterfly",
                    "Desain butterfly mewah berbahan titanium berlapis emas mawar 18K dengan detail jembatan filigri halus dan lensa Gradient Rose UV400 yang memancarkan aura glamor.",
                    "Butterfly", "18K Rose Gold Titanium", "Champagne Rose Gold", "Gradient Rose UV400",
                    "1750000", "2150000", 7, true, "/uploads/products/seraphina-rose-butterfly.png"),
            new SeedProduct(2, "LEN-LUX-107", "lumiere-pearl-oval", "Lumiere Pearl Oval",
                    "Frame oval ultra-halus berbahan titanium Jepang dengan aksen tatahan mother-of-pearl ivory pada gagang dan lensa Photochromic Soft Rose yang lembut di mata.",
                    "Oval", "Japanese Titanium & Mother-of-Pearl", "Ivory Pearl Gold", "Photochromic Soft Rose",
                    "1490000", "1850000", 9, false, "/uploads/products/lumiere-pearl-oval.png"),
            new SeedProduct(2, "LEN-LUX-108", "empress-emerald-hexa", "Empress Emerald Hexa",
                    "Siluet heksagonal haute fashion dengan bingkai dalam Japanese acetate zamrud transparan yang dibalut rim emas 18K serta lensa Blue Light Diamond Coat tahan gores.",
                    "Hexagonal", "18K Gold & Japanese Acetate", "Emerald Gold", "Blue Light Diamond Coat",
                    "1380000", "1690000", 12, false, "/uploads/products/empress-emerald-hexa.png"),
            new SeedProduct(3, "LEN-LUX-109", "kyoto-gold-rimless", "Kyoto Gold Rimless",
                    "Kacamata tanpa bingkai bespoke asal tradisi presisi Jepang dengan tepi lensa faceted diamond-cut, jembatan beta-titanium berlapis emas 18K, dan lensa 1.74 Ultra-Thin Anti-Reflective.",
                    "Rimless", "Solid Beta-Titanium & 18K Gold", "Champagne Gold", "1.74 Ultra-Thin Anti-Reflective",
                    "1920000", "2350000", 7, true, "/uploads/products/kyoto-gold-rimless.png"),
            new SeedProduct(3, "LEN-LUX-110", "artisan-crown-panto", "Artisan Crown Panto",
                    "Frame bulat crown-panto handcrafted dari Takiron acetate Jepang warna smoked amber tortoise dengan inti kawat emas terukir dan lensa Single Vision Aspheric Clear berdistorsi minimal.",
                    "Round", "Takiron Japanese Acetate", "Smoked Amber Tortoise", "Single Vision Aspheric Clear",
                    "1290000", "1590000", 14, false, "/uploads/products/artisan-crown-panto.png"),
            new SeedProduct(3, "LEN-LUX-111", "obsidian-architect-geo", "Obsidian Architect Geo",
                    "Frame geometris avant-garde yang dipahat CNC dari satu blok titanium gunmetal brushed dengan bevel tajam dan lensa Blue Light & Anti-Glare Pro untuk produktivitas premium.",
                    "Geometric", "CNC Milled Titanium", "Brushed Gunmetal", "Blue Light & Anti-Glare Pro",
                    "1550000", "1890000", 10, false, "/uploads/products/obsidian-architect-geo.png"),
            new SeedProduct(4, "LEN-LUX-112", "solaris-titanium-aviator", "Solaris Titanium Aviator",
                    "Sunglasses aviator flagship berbahan aerospace titanium hitam matte dengan aksen double-bridge emas 24K dan lensa Polarized Mineral Glass UV400 dengan kejernihan optik tertinggi.",
                    "Aviator", "Aerospace Titanium & 24K Trim", "Matte Black Gold", "Polarized Mineral Glass UV400",
                    "1890000", "2290000", 8, true, "/uploads/products/solaris-titanium-aviator.png"),
            new SeedProduct(4, "LEN-LUX-113", "monaco-chrome-wayfarer", "Monaco Chrome Wayfarer",
                    "Sunglasses wayfarer bergaya Riviera dari Italian acetate jet black dengan rivet logam palladium perak dan lensa Polarized Mirror Silver UV400 anti-silau ekstrem.",
                    "Wayfarer", "Italian Acetate & Palladium", "Jet Black Silver", "Polarized Mirror Silver UV400",
                    "1350000", "1650000", 13, false, "/uploads/products/monaco-chrome-wayfarer.png"),
            new SeedProduct(4, "LEN-LUX-114", "phantom-stealth-shield", "Phantom Stealth Shield",
                    "Visor shield monoblock ultra-futuristik yang menggabungkan top-bar titanium obsidian chrome, gagang carbon fiber, dan lensa Photochromic Polarized Smoke menyeluruh.",
                    "Shield", "Monoblock Titanium & Carbon", "Obsidian Chrome", "Photochromic Polarized Smoke",
                    "1980000", "2450000", 6, true, "/uploads/products/phantom-stealth-shield.png"),
            new SeedProduct(5, "LEN-LUX-115", "aether-crystal-titanium", "Aether Crystal Titanium",
                    "Frame half-rim kontemporer yang memadukan brow crystal clear acetate Jepang dengan rim titanium perak murni serta lensa Digital Blue Light 420nm Pro untuk proteksi layar penuh.",
                    "Half-Rim", "Crystal Acetate & Pure Titanium", "Crystal Clear Silver", "Digital Blue Light 420nm Pro",
                    "1150000", "1450000", 15, true, "/uploads/products/aether-crystal-titanium.png"),
            // 15 Koleksi Ultra Limited Edition Lensa.in (Nomor Seri Terbatas, Rp 2.350.000 – Rp 3.950.000)
            new SeedProduct(1, "LEN-LTD-201", "sovereign-damascus-navigator", "Sovereign Damascus Navigator",
                    "Edisi Limited Edition bernomor seri dari tempaan Damascus titanium dengan aksen emas 24K dan lensa Zeiss DriveSafe PhotoFusion untuk ketajaman siang maupun malam.",
                    "Navigator", "Damascus Titanium & 24K Gold", "Damascus Gold", "Zeiss DriveSafe PhotoFusion",
                    "3450000", "4100000", 3, true, "/uploads/products/sovereign-damascus-navigator.png"),
            new SeedProduct(1, "LEN-LTD-202", "kronos-meteorite-square", "Kronos Meteorite Square",
                    "Limited Edition kolektor berbahan titanium bertekstur meteorite dipadu carbon autoclave dan lensa Sapphire Blue Light 420nm tahan gores ekstrem.",
                    "Square", "Meteorite Titanium & Carbon", "Obsidian Meteorite", "Sapphire Blue Light 420nm",
                    "3150000", "3750000", 4, true, "/uploads/products/kronos-meteorite-square.png"),
            new SeedProduct(1, "LEN-LTD-203", "shogun-hinoki-browline", "Shogun Hinoki Browline",
                    "Karya Limited Edition artisanal dari kayu Hinoki Jepang asli berlapis pernis alami, bingkai emas 18K, serta lensa High-Index 1.76 Anti-Reflective super jernih.",
                    "Browline", "Japanese Hinoki Wood & Gold", "Walnut Gold", "High-Index 1.76 Anti-Reflective",
                    "2890000", "3450000", 3, true, "/uploads/products/shogun-hinoki-browline.png"),
            new SeedProduct(1, "LEN-LTD-204", "vanguard-palladium-rect", "Vanguard Palladium Rect",
                    "Limited Edition haute couture memadukan solid palladium dan natural buffalo horn dengan lensa Zeiss ClearView Platinum berprofil optik ultra-datar.",
                    "Rectangle", "Solid Palladium & Buffalo Horn", "Graphite Palladium", "Zeiss ClearView Platinum",
                    "3650000", "4350000", 2, true, "/uploads/products/vanguard-palladium-rect.png"),
            new SeedProduct(2, "LEN-LTD-205", "cleopatra-ruby-cateye", "Cleopatra Ruby Cat-Eye",
                    "Siluet cat-eye Limited Edition berlapis enamel merah ruby berbingkai emas 24K dengan lensa Diamond Coat Blue Light untuk pesona elegan kelas atas.",
                    "Cat-Eye", "24K Gold & Ruby Enamel Acetate", "Velvet Ruby Gold", "Diamond Coat Blue Light",
                    "2950000", "3550000", 3, true, "/uploads/products/cleopatra-ruby-cateye.png"),
            new SeedProduct(2, "LEN-LTD-206", "aphrodite-aurora-butterfly", "Aphrodite Aurora Butterfly",
                    "Koleksi Limited Edition wanita berdesain butterfly dari 18K rose gold dan tatahan mother-of-pearl berkilau, dilengkapi lensa Gradient Amethyst UV400.",
                    "Butterfly", "18K Rose Gold & Mother-of-Pearl", "Aurora Rose Pearl", "Gradient Amethyst UV400",
                    "3250000", "3900000", 3, true, "/uploads/products/aphrodite-aurora-butterfly.png"),
            new SeedProduct(2, "LEN-LTD-207", "celestia-diamond-oval", "Celestia Diamond Oval",
                    "Frame oval Limited Edition berbahan 18K white gold dengan micro-crystal pavé pada engsel dan lensa Photochromic Pearl Rose yang adaptif.",
                    "Oval", "18K White Gold & Crystal Trim", "Starlight Silver", "Photochromic Pearl Rose",
                    "3550000", "4200000", 2, true, "/uploads/products/celestia-diamond-oval.png"),
            new SeedProduct(2, "LEN-LTD-208", "verona-jade-hexa", "Verona Jade Hexa",
                    "Limited Edition heksagonal dari imperial jade acetate tembus cahaya berbalut rim emas 24K serta lensa Crystal Anti-Glare Blue untuk gaya artistik.",
                    "Hexagonal", "Imperial Jade Acetate & 24K Gold", "Imperial Jade Gold", "Crystal Anti-Glare Blue",
                    "2750000", "3290000", 4, false, "/uploads/products/verona-jade-hexa.png"),
            new SeedProduct(3, "LEN-LTD-209", "edo-masterpiece-rimless", "Edo Masterpiece Rimless",
                    "Mahakarya Limited Edition tanpa bingkai berukir tangan pengrajin Sabae Jepang dari titanium emas 24K dengan tepi lensa 1.76 Diamond-Cut Ultra-Thin.",
                    "Rimless", "Hand-Engraved 24K Gold Titanium", "Imperial Champagne", "1.76 Diamond-Cut Ultra-Thin",
                    "3850000", "4590000", 2, true, "/uploads/products/edo-masterpiece-rimless.png"),
            new SeedProduct(3, "LEN-LTD-210", "heritage-tortoise-crown", "Heritage Tortoise Crown",
                    "Limited Edition crown-panto berbahan vintage 1960s Japanese celluloid warna cognac tortoise dengan rivet emas 18K dan lensa Barberini Crystal Aspheric.",
                    "Round", "Vintage 1960s Celluloid & 18K Gold", "Cognac Tortoise Gold", "Barberini Crystal Aspheric",
                    "2650000", "3150000", 4, false, "/uploads/products/heritage-tortoise-crown.png"),
            new SeedProduct(3, "LEN-LTD-211", "bauhaus-titanium-sculpt", "Bauhaus Titanium Sculpt",
                    "Desain geometris Limited Edition hasil 3D-printing titanium dirgantara tanpa sambungan las, dipadukan lensa Zeiss DuraVision BlueProtect.",
                    "Geometric", "3D-Printed Aerospace Titanium", "Liquid Platinum", "Zeiss DuraVision BlueProtect",
                    "2980000", "3590000", 3, false, "/uploads/products/bauhaus-titanium-sculpt.png"),
            new SeedProduct(4, "LEN-LTD-212", "helios-24k-gold-aviator", "Helios 24K Gold Aviator",
                    "Sunglasses aviator Limited Edition berlapis emas murni 24K dengan lensa kaca mineral Barberini Polarized UV400 untuk ketajaman warna sinematik.",
                    "Aviator", "24K Gold Plated Titanium", "24K Gold Amber", "Barberini Polarized Mineral UV400",
                    "3750000", "4490000", 3, true, "/uploads/products/helios-24k-gold-aviator.png"),
            new SeedProduct(4, "LEN-LTD-213", "riviera-cobalt-wayfarer", "Riviera Cobalt Wayfarer",
                    "Sunglasses wayfarer Limited Edition bertema French Riviera dari Mazzucchelli acetate dan platinum dengan lensa Polarized Cobalt Mirror UV400.",
                    "Wayfarer", "Mazzucchelli Acetate & Platinum", "Midnight Cobalt", "Polarized Cobalt Mirror UV400",
                    "2490000", "2990000", 5, false, "/uploads/products/riviera-cobalt-wayfarer.png"),
            new SeedProduct(4, "LEN-LTD-214", "hyperion-carbon-shield", "Hyperion Carbon Shield",
                    "Collector's Limited Edition paling langka berbahan F1 autoclave carbon fiber dengan aksen emas 24K dan visor Photochromic 24K Mirror UV400.",
                    "Shield", "F1 Autoclave Carbon & 24K Gold", "Carbon Gold Mirror", "Photochromic 24K Mirror UV400",
                    "3950000", "4750000", 2, true, "/uploads/products/hyperion-carbon-shield.png"),
            new SeedProduct(5, "LEN-LTD-215", "aethelgard-crystal-halfrim", "Aethelgard Crystal Half-Rim",
                    "Frame half-rim Limited Edition memadukan sapphire-cut crystal acetate sebening es dengan rim platinum dan lensa Zeiss Digital BlueGuard 420nm.",
                    "Half-Rim", "Sapphire-Cut Crystal & Platinum", "Ice Crystal Platinum", "Zeiss Digital BlueGuard 420nm",
                    "2350000", "2850000", 5, true, "/uploads/products/aethelgard-crystal-halfrim.png")
    );

    public void ensureCatalogSeeded() throws SQLException {
        if (catalogEnsured) return;
        try (Connection conn = DBConnection.getConnection()) {
            ensureCatalogSeeded(conn);
        }
    }

    private void ensureCatalogSeeded(Connection conn) {
        if (catalogEnsured) return;
        synchronized (ProductDAO.class) {
            if (catalogEnsured) return;
            try {
                try (PreparedStatement catPs = conn.prepareStatement(
                        "INSERT IGNORE INTO categories (id, name, slug, description, is_active) VALUES (6, 'Aksesoris', 'aksesoris', 'Kotak kacamata, pembersih lensa, microfiber, dan rantai eyewear.', 1)")) {
                    catPs.executeUpdate();
                }
                for (SeedProduct sp : DEFAULT_PRODUCTS) {
                    Long productId = null;
                    try (PreparedStatement check = conn.prepareStatement("SELECT id FROM products WHERE sku = ? OR slug = ? LIMIT 1")) {
                        check.setString(1, sp.sku());
                        check.setString(2, sp.slug());
                        try (ResultSet rs = check.executeQuery()) {
                            if (rs.next()) {
                                productId = rs.getLong(1);
                            }
                        }
                    }
                    if (productId == null) {
                        String ins = """
                            INSERT INTO products (category_id, sku, slug, name, description, frame_shape, frame_material, frame_color, lens_type, price, compare_at_price, stock_quantity, is_featured, is_active)
                            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)
                            """;
                        try (PreparedStatement ps = conn.prepareStatement(ins, java.sql.Statement.RETURN_GENERATED_KEYS)) {
                            ps.setInt(1, sp.categoryId());
                            ps.setString(2, sp.sku());
                            ps.setString(3, sp.slug());
                            ps.setString(4, sp.name());
                            ps.setString(5, sp.description());
                            ps.setString(6, sp.shape());
                            ps.setString(7, sp.material());
                            ps.setString(8, sp.color());
                            ps.setString(9, sp.lensType());
                            ps.setBigDecimal(10, new java.math.BigDecimal(sp.price()));
                            ps.setBigDecimal(11, new java.math.BigDecimal(sp.compareAtPrice()));
                            ps.setInt(12, sp.stock());
                            ps.setBoolean(13, sp.featured());
                            ps.executeUpdate();
                            try (ResultSet keys = ps.getGeneratedKeys()) {
                                if (keys.next()) productId = keys.getLong(1);
                            }
                        }
                    }
                    if (productId != null) {
                        boolean hasImage = false;
                        try (PreparedStatement imgCheck = conn.prepareStatement("SELECT 1 FROM product_images WHERE product_id = ? LIMIT 1")) {
                            imgCheck.setLong(1, productId);
                            try (ResultSet rs = imgCheck.executeQuery()) {
                                hasImage = rs.next();
                            }
                        }
                        if (!hasImage) {
                            try (PreparedStatement imgIns = conn.prepareStatement(
                                    "INSERT INTO product_images (product_id, image_path, alt_text, sort_order, is_primary) VALUES (?, ?, ?, 0, 1)")) {
                                imgIns.setLong(1, productId);
                                imgIns.setString(2, sp.imagePath());
                                imgIns.setString(3, sp.name());
                                imgIns.executeUpdate();
                            }
                        }
                    }
                }

                // Fallback: assign matching studio images to any other custom products that have no image yet
                String[] fallbackPaths = {
                    "/uploads/products/velvet-noir-cateye.png",
                    "/uploads/products/orion-titanium-slate.png",
                    "/uploads/products/aether-cyber-clear.png",
                    "/uploads/products/havana-heritage-brow.png",
                    "/uploads/products/eclipse-matte-onyx.png",
                    "/uploads/products/celeste-rose-quartz.png"
                };
                String orphanSql = """
                    SELECT p.id, p.name
                    FROM products p
                    LEFT JOIN product_images pi ON pi.product_id = p.id
                    WHERE pi.id IS NULL
                    """;
                try (PreparedStatement ps = conn.prepareStatement(orphanSql);
                     ResultSet rs = ps.executeQuery()) {
                    int idx = 0;
                    while (rs.next()) {
                        long pid = rs.getLong("id");
                        String pname = rs.getString("name");
                        String chosenPath = fallbackPaths[idx % fallbackPaths.length];
                        idx++;
                        try (PreparedStatement imgIns = conn.prepareStatement(
                                "INSERT INTO product_images (product_id, image_path, alt_text, sort_order, is_primary) VALUES (?, ?, ?, 0, 1)")) {
                            imgIns.setLong(1, pid);
                            imgIns.setString(2, chosenPath);
                            imgIns.setString(3, pname);
                            imgIns.executeUpdate();
                        }
                    }
                }
                catalogEnsured = true;
            } catch (SQLException e) {
                LOGGER.log(Level.WARNING, "Gagal melakukan auto-seed katalog produk Lensa.in", e);
            }
        }
    }

    // ==========================================
    // 1. MENGAMBIL SELURUH PRODUK AKTIF
    // ==========================================
    public List<Product> findActiveProducts() throws SQLException {

        return findActiveProducts("");
    }

    private Product mapProduct(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setId(rs.getLong("id"));
        p.setCategoryId(rs.getLong("category_id"));
        p.setCategoryName(rs.getString("category_name"));
        p.setCategorySlug(rs.getString("category_slug"));
        p.setSku(rs.getString("sku"));
        p.setName(rs.getString("name"));
        p.setDescription(rs.getString("description"));
        p.setFrameShape(rs.getString("frame_shape"));
        p.setFrameMaterial(rs.getString("frame_material"));
        p.setFrameColor(rs.getString("frame_color"));
        p.setLensType(rs.getString("lens_type"));
        p.setPrice(rs.getBigDecimal("price"));
        p.setCompareAtPrice(rs.getBigDecimal("compare_at_price"));
        p.setStockQuantity(rs.getInt("stock_quantity"));
        p.setFeatured(rs.getBoolean("is_featured"));
        return p;
    }

    public List<Product> findActiveProducts(String searchTerm) throws SQLException {

        List<Product> products = new ArrayList<>();

        boolean searching = searchTerm != null && !searchTerm.isBlank();
        String sql = """
            SELECT p.id, p.category_id, c.name AS category_name, c.slug AS category_slug,
                   p.sku, p.name, p.description,
                   p.frame_shape, p.frame_material, p.frame_color,
                   p.lens_type, p.price, p.compare_at_price,
                   p.stock_quantity, p.is_featured
            FROM products p
            LEFT JOIN categories c ON c.id = p.category_id
            WHERE p.is_active = 1
            """ + (searching
                ? " AND (LOWER(p.name) LIKE ? OR LOWER(p.sku) LIKE ? OR LOWER(p.description) LIKE ?"
                + " OR LOWER(p.frame_shape) LIKE ? OR LOWER(p.frame_color) LIKE ? OR LOWER(p.frame_material) LIKE ?"
                + " OR LOWER(p.lens_type) LIKE ? OR LOWER(c.name) LIKE ?)"
                : "") + """
            ORDER BY p.is_featured DESC, p.created_at DESC
            """;

        try (Connection conn = DBConnection.getConnection()) {
            ensureCatalogSeeded(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {

                if (searching) {
                    String pattern = "%" + searchTerm.trim().toLowerCase(java.util.Locale.ROOT) + "%";
                    for (int i = 1; i <= 8; i++) {
                        ps.setString(i, pattern);
                    }
                }

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        products.add(mapProduct(rs));
                    }
                }
            }
        }

        return products;
    }

    // ==========================================
    // 2. MENGAMBIL GAMBAR UTAMA PRODUK
    // ==========================================
    public java.util.Map<Long, ProductImage> findAllPrimaryImages() throws SQLException {
        java.util.Map<Long, ProductImage> map = new java.util.HashMap<>();
        String sql = """
            SELECT id, product_id, image_path, alt_text,
                   sort_order, is_primary, created_at
            FROM product_images
            ORDER BY product_id ASC, is_primary DESC, sort_order ASC, id ASC
            """;

        try (Connection conn = DBConnection.getConnection()) {
            ensureCatalogSeeded(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    long productId = rs.getLong("product_id");
                    if (map.containsKey(productId)) continue;
                    ProductImage image = new ProductImage();
                    image.setId(rs.getLong("id"));
                    image.setProductId(productId);
                    image.setImagePath(rs.getString("image_path"));
                    image.setAltText(rs.getString("alt_text"));
                    image.setSortOrder(rs.getInt("sort_order"));
                    image.setPrimary(rs.getBoolean("is_primary"));
                    map.put(productId, image);
                }
            }
        }
        return map;
    }

    public java.util.Map<Long, ProductImage> findPrimaryImagesByIds(java.util.Collection<Long> productIds)
            throws SQLException {
        java.util.Map<Long, ProductImage> map = new java.util.LinkedHashMap<>();
        if (productIds == null || productIds.isEmpty()) {
            return map;
        }

        java.util.List<Long> ids = new ArrayList<>();
        for (Long id : productIds) {
            if (id != null && id > 0 && !ids.contains(id)) {
                ids.add(id);
            }
        }
        if (ids.isEmpty()) {
            return map;
        }

        String placeholders = String.join(",", java.util.Collections.nCopies(ids.size(), "?"));
        String sql = "SELECT id, product_id, image_path, alt_text, sort_order, is_primary "
                + "FROM product_images WHERE product_id IN (" + placeholders + ") "
                + "ORDER BY product_id ASC, is_primary DESC, sort_order ASC, id ASC";

        try (Connection conn = DBConnection.getConnection()) {
            ensureCatalogSeeded(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                for (int i = 0; i < ids.size(); i++) {
                    ps.setLong(i + 1, ids.get(i));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        long productId = rs.getLong("product_id");
                        if (map.containsKey(productId)) continue;
                        ProductImage image = new ProductImage();
                        image.setId(rs.getLong("id"));
                        image.setProductId(productId);
                        image.setImagePath(rs.getString("image_path"));
                        image.setAltText(rs.getString("alt_text"));
                        image.setSortOrder(rs.getInt("sort_order"));
                        image.setPrimary(rs.getBoolean("is_primary"));
                        map.put(productId, image);
                    }
                }
            }
        }
        return map;
    }

    public ProductImage findPrimaryImage(long productId)
            throws SQLException {

        String sql = """
            SELECT id, product_id, image_path, alt_text,
                   sort_order, is_primary, created_at
            FROM product_images
            WHERE product_id = ?
            ORDER BY is_primary DESC, sort_order ASC, id ASC
            LIMIT 1
            """;

        try (Connection conn = DBConnection.getConnection()) {
            ensureCatalogSeeded(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setLong(1, productId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    ProductImage image = new ProductImage();

                    image.setId(rs.getLong("id"));
                    image.setProductId(rs.getLong("product_id"));
                    image.setImagePath(rs.getString("image_path"));
                    image.setAltText(rs.getString("alt_text"));
                    image.setSortOrder(rs.getInt("sort_order"));
                    image.setPrimary(rs.getBoolean("is_primary"));

                    return image;
                }
            }
            }
        }

        return null;
    }

    // ==========================================
    // 3. MENGAMBIL DETAIL PRODUK BERDASARKAN ID
    // ==========================================
    public Product findById(long productId) throws SQLException {

        String sql = """
            SELECT p.id, p.category_id, c.name AS category_name, c.slug AS category_slug,
                   p.sku, p.name, p.description,
                   p.frame_shape, p.frame_material, p.frame_color,
                   p.lens_type, p.price, p.compare_at_price,
                   p.stock_quantity, p.is_featured
            FROM products p
            LEFT JOIN categories c ON c.id = p.category_id
            WHERE p.id = ?
              AND p.is_active = 1
            LIMIT 1
            """;

        try (Connection conn = DBConnection.getConnection()) {
            ensureCatalogSeeded(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setLong(1, productId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return mapProduct(rs);
                }
            }
            }
        }

        return null;
    }

    // ==========================================
    // 4. MENGAMBIL DETAIL PRODUK BERDASARKAN SKU
    // ==========================================
    public Product findBySku(String sku) throws SQLException {
        if (sku == null || sku.isBlank()) return null;

        String sql = """
            SELECT p.id, p.category_id, c.name AS category_name, c.slug AS category_slug,
                   p.sku, p.name, p.description,
                   p.frame_shape, p.frame_material, p.frame_color,
                   p.lens_type, p.price, p.compare_at_price,
                   p.stock_quantity, p.is_featured
            FROM products p
            LEFT JOIN categories c ON c.id = p.category_id
            WHERE LOWER(p.sku) = LOWER(?)
              AND p.is_active = 1
            LIMIT 1
            """;

        try (Connection conn = DBConnection.getConnection()) {
            ensureCatalogSeeded(conn);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, sku.trim());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return mapProduct(rs);
                    }
                }
            }
        }

        return null;
    }
}
