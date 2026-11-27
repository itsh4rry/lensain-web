USE lensa_in_db;

-- Pastikan seluruh 6 kategori tersedia
INSERT IGNORE INTO categories (id, name, slug, description) VALUES
  (1, 'Kacamata Pria', 'kacamata-pria', 'Frame dan eyewear untuk gaya pria.'),
  (2, 'Kacamata Wanita', 'kacamata-wanita', 'Pilihan frame modern untuk wanita.'),
  (3, 'Kacamata Unisex', 'kacamata-unisex', 'Desain serbaguna untuk semua gaya.'),
  (4, 'Sunglasses', 'sunglasses', 'Kacamata hitam untuk aktivitas luar ruang.'),
  (5, 'Blue Light Glasses', 'blue-light-glasses', 'Eyewear untuk kenyamanan saat menggunakan layar.'),
  (6, 'Aksesoris', 'aksesoris', 'Kotak kacamata, pembersih lensa, microfiber, dan rantai eyewear.');

-- Tambah 20 produk utama Lensa.in (16 eyewear + 4 aksesoris)
INSERT INTO products (category_id, sku, slug, name, description, frame_shape, frame_material, frame_color, lens_type, price, compare_at_price, stock_quantity, is_featured, is_active)
VALUES
  (3, 'LEN-UNI-001', 'astra-classic-black', 'Astra Classic Black', 'Frame rectangle klasik berwarna hitam pekat dengan material acetate pilihan yang nyaman digunakan sepanjang hari.', 'Rectangle', 'Acetate', 'Black', 'Single Vision / Clear', 450000, 550000, 25, 1, 1),
  (2, 'LEN-WOM-002', 'luna-soft-gold', 'Luna Soft Gold', 'Frame bulat minimalis berlapis warna soft gold yang ringan, memberikan kesan anggun dan modern.', 'Round', 'Metal', 'Soft Gold', 'Anti-Reflective', 520000, 620000, 20, 1, 1),
  (4, 'LEN-SUN-003', 'solstice-olive', 'Solstice Olive', 'Kacamata gaya aviator double-bridge dengan nuansa olive transparan yang tegas dan berkarakter.', 'Aviator', 'Acetate & Metal', 'Olive', 'UV400 Polarized', 580000, 690000, 18, 1, 1),
  (2, 'LEN-WOM-004', 'velvet-noir-cat-eye', 'Velvet Noir Cat-Eye', 'Siluet cat-eye hitam glossy dengan sentuhan aksen engsel keemasan untuk tampilan tegas dan berkelas.', 'Cat-Eye', 'Premium Acetate', 'Black Gold', 'Blue Light / Clear', 495000, 590000, 22, 1, 1),
  (1, 'LEN-MEN-005', 'orion-titanium-slate', 'Orion Titanium Slate', 'Frame kotak ultra-ringan berbahan brushed titanium warna gunmetal grey untuk kenyamanan kerja seharian.', 'Square', 'Titanium', 'Gunmetal', 'Blue Light Shield', 640000, 750000, 16, 1, 1),
  (5, 'LEN-BLU-006', 'aether-cyber-clear', 'Aether Cyber Clear', 'Frame geometris crystal clear transparan dengan perlindungan lensa anti-radiasi layar digital.', 'Geometric', 'Crystal Acetate', 'Crystal Clear', 'Blue Light Filter', 475000, 560000, 30, 0, 1),
  (3, 'LEN-UNI-007', 'havana-heritage-brow', 'Havana Heritage Brow', 'Desain clubmaster browline ikonik dengan perpaduan motif tortoise hangat dan rim metal perak.', 'Browline', 'Acetate & Stainless', 'Tortoise', 'Single Vision / Minus', 535000, 640000, 19, 0, 1),
  (4, 'LEN-SUN-008', 'eclipse-matte-onyx', 'Eclipse Matte Onyx', 'Sunglasses wayfarer hitam matte dengan lensa dark smoke UV400 untuk perlindungan maksimal di luar ruang.', 'Wayfarer', 'Matte Acetate', 'Matte Black', 'Polarized Smoke', 560000, 670000, 24, 0, 1),
  (2, 'LEN-WOM-009', 'celeste-rose-quartz', 'Celeste Rose Quartz', 'Frame metal oval tipis bernuansa rose gold lembut yang manis, ringan, dan nyaman di wajah.', 'Oval', 'Stainless Metal', 'Rose Gold', 'Photochromic / Clear', 510000, 610000, 21, 0, 1),
  (1, 'LEN-MEN-010', 'vortex-carbon-navigator', 'Vortex Carbon Navigator', 'Frame navigator double-bridge futuristik dengan perpaduan carbon fiber matte dan titanium gelap yang kokoh sekaligus ultra-ringan.', 'Navigator', 'Carbon & Titanium', 'Carbon Black', 'Blue Light Pro', 685000, 820000, 15, 1, 1),
  (5, 'LEN-BLU-011', 'cyberia-neon-hexa', 'Cyberia Neon Hexa', 'Desain geometris heksagonal tipis berbahan titanium obsidian dengan lensa khusus penangkal radiasi layar intensitas tinggi.', 'Hexagonal', 'Titanium Alloy', 'Matte Obsidian', 'Blue Light Gaming Shield', 620000, 740000, 20, 1, 1),
  (4, 'LEN-SUN-012', 'zenith-emerald-aviator', 'Zenith Emerald Aviator', 'Sunglasses aviator berlapis emas 18k brushed dengan lensa polarized hijau zamrud untuk keteduhan visual maksimal.', 'Aviator', 'Gold Plated Metal', 'Gold Emerald', 'UV400 Polarized Green', 660000, 790000, 14, 1, 1),
  (3, 'LEN-UNI-013', 'kyoto-rimless-pure', 'Kyoto Rimless Pure', 'Kacamata tanpa bingkai (rimless) bergaya minimalis Jepang dari pure titanium silver dengan bobot nyaris tak terasa.', 'Rimless', 'Pure Titanium', 'Brushed Silver', 'Anti-Reflective Ultra Thin', 710000, 850000, 12, 1, 1),
  (4, 'LEN-SUN-015', 'apex-stealth-visor', 'Apex Stealth Visor', 'Kacamata hitam berdesain flat-top shield arsitektural dengan mono-lens dark smoke dan struktur TR90 titanium.', 'Shield', 'TR90 & Titanium', 'Matte Gunmetal', 'UV400 Mirror Smoke', 695000, 830000, 11, 1, 1),
  (3, 'LEN-UNI-016', 'nordic-amber-round', 'Nordic Amber Round', 'Frame bulat keyhole-bridge bergaya intelektual klasik dalam balutan warna honey amber tortoise yang hangat.', 'Round', 'Bio-Acetate', 'Honey Tortoise', 'Single Vision / Minus', 465000, 560000, 28, 0, 1),
  (1, 'LEN-MEN-017', 'sovereign-halfrim-noir', 'Sovereign Half-Rim Noir', 'Frame semi-rimless eksekutif dengan garis atas hitam tegas dan detail jembatan chrome yang rapi dan profesional.', 'Half-Rim', 'Stainless & Acetate', 'Black Chrome', 'Blue Light / Clear', 525000, 630000, 19, 0, 1),
  (6, 'LEN-ACC-019', 'obsidian-leather-hardcase', 'Obsidian Leather Case', 'Kotak pelindung kacamata hard-shell berbalut kulit vegan hitam matte dengan lapisan beludru olive lembut dan pengunci magnetik.', 'Aksesoris', 'Vegan Leather & Velvet', 'Matte Black', 'Hardcase Pelindung', 145000, 185000, 40, 1, 1),
  (6, 'LEN-ACC-020', 'lensapure-cleaning-kit', 'LensaPure Cleaning Kit', 'Paket perawatan lensa berisi spray pembersih 60ml bebas alkohol anti-embun serta kain suede microfiber berjahit tepi.', 'Aksesoris', 'Microfiber & Spray', 'Charcoal Gold', 'Perawatan Lensa', 85000, 115000, 55, 0, 1),
  (6, 'LEN-ACC-021', 'aurelia-eyewear-chain', 'Aurelia Eyewear Chain', 'Rantai kalung kacamata berlapis emas 18k brushed dengan pengait silikon anti-selip yang cocok untuk semua jenis gagang frame.', 'Aksesoris', '18K Gold Plated', 'Brushed Gold', 'Tali & Rantai Frame', 120000, 160000, 32, 0, 1),
  (6, 'LEN-ACC-022', 'zenith-travel-organizer', 'Zenith Travel Organizer', 'Kotak penyimpanan perjalanan berkapasitas 2 slot kacamata berbahan brushed aluminum gunmetal dengan trim kulit pelindung.', 'Aksesoris', 'Aluminum & Suede', 'Gunmetal Olive', 'Travel Case 2-Slot', 195000, 245000, 25, 1, 1),
  -- 15 Koleksi Luxury Lensa.in (Rp 1.000.000 - Rp 2.000.000)
  (1, 'LEN-LUX-101', 'monarch-24k-navigator', 'Monarch 24K Navigator', 'Frame navigator double-bridge mewah berlapis emas 24K brushed dan beta-titanium Jepang, dilengkapi lensa Zeiss PhotoFusion X Blue yang beradaptasi otomatis dari layar ke cahaya luar ruang.', 'Navigator', '24K Gold & Beta-Titanium', 'Brushed 24K Gold', 'Zeiss PhotoFusion X Blue', 1850000, 2250000, 8, 1, 1),
  (1, 'LEN-LUX-102', 'valiant-forged-carbon', 'Valiant Forged Carbon', 'Siluet kotak arsitektural berbahan forged carbon fiber kelas otomotif dengan gagang titanium gelap dan lensa Ultra-HD Blue Light Pro berlapis anti-pantul safir.', 'Square', 'Forged Carbon & Titanium', 'Matte Carbon Black', 'Ultra-HD Blue Light Pro', 1680000, 2050000, 10, 1, 1),
  (1, 'LEN-LUX-103', 'regent-platinum-brow', 'Regent Platinum Brow', 'Desain browline eksekutif yang memadukan Japanese acetate hitam pekat dengan bingkai bawah berlapis platinum serta lensa Sapphire Anti-Reflective sejernih kristal.', 'Browline', 'Japanese Acetate & Platinum', 'Black Platinum', 'Sapphire Anti-Reflective', 1450000, 1790000, 9, 1, 1),
  (1, 'LEN-LUX-104', 'imperial-horn-rectangle', 'Imperial Horn Rectangle', 'Kacamata persegi panjang haute couture berbahan natural buffalo horn bermotif espresso eksklusif dengan engsel titanium ukir dan lensa ultra-tipis High-Index 1.74 Clear.', 'Rectangle', 'Buffalo Horn & Titanium', 'Dark Espresso Tortoise', 'High-Index 1.74 Clear', 1950000, 2390000, 6, 1, 1),
  (2, 'LEN-LUX-105', 'aurelia-diamond-cateye', 'Aurelia Diamond Cat-Eye', 'Frame cat-eye skulptural dari Mazzucchelli acetate hitam glossy dengan tatahan sudut emas 18K diamond-cut dan lensa Crystal Anti-Glare Blue Light untuk tampilan elegan.', 'Cat-Eye', 'Mazzucchelli Acetate & 18K Gold', 'Obsidian Gold', 'Crystal Anti-Glare Blue', 1590000, 1950000, 11, 1, 1),
  (2, 'LEN-LUX-106', 'seraphina-rose-butterfly', 'Seraphina Rose Butterfly', 'Desain butterfly mewah berbahan titanium berlapis emas mawar 18K dengan detail jembatan filigri halus dan lensa Gradient Rose UV400 yang memancarkan aura glamor.', 'Butterfly', '18K Rose Gold Titanium', 'Champagne Rose Gold', 'Gradient Rose UV400', 1750000, 2150000, 7, 1, 1),
  (2, 'LEN-LUX-107', 'lumiere-pearl-oval', 'Lumiere Pearl Oval', 'Frame oval ultra-halus berbahan titanium Jepang dengan aksen tatahan mother-of-pearl ivory pada gagang dan lensa Photochromic Soft Rose yang lembut di mata.', 'Oval', 'Japanese Titanium & Mother-of-Pearl', 'Ivory Pearl Gold', 'Photochromic Soft Rose', 1490000, 1850000, 9, 0, 1),
  (2, 'LEN-LUX-108', 'empress-emerald-hexa', 'Empress Emerald Hexa', 'Siluet heksagonal haute fashion dengan bingkai dalam Japanese acetate zamrud transparan yang dibalut rim emas 18K serta lensa Blue Light Diamond Coat tahan gores.', 'Hexagonal', '18K Gold & Japanese Acetate', 'Emerald Gold', 'Blue Light Diamond Coat', 1380000, 1690000, 12, 0, 1),
  (3, 'LEN-LUX-109', 'kyoto-gold-rimless', 'Kyoto Gold Rimless', 'Kacamata tanpa bingkai bespoke asal tradisi presisi Jepang dengan tepi lensa faceted diamond-cut, jembatan beta-titanium berlapis emas 18K, dan lensa 1.74 Ultra-Thin Anti-Reflective.', 'Rimless', 'Solid Beta-Titanium & 18K Gold', 'Champagne Gold', '1.74 Ultra-Thin Anti-Reflective', 1920000, 2350000, 7, 1, 1),
  (3, 'LEN-LUX-110', 'artisan-crown-panto', 'Artisan Crown Panto', 'Frame bulat crown-panto handcrafted dari Takiron acetate Jepang warna smoked amber tortoise dengan inti kawat emas terukir dan lensa Single Vision Aspheric Clear berdistorsi minimal.', 'Round', 'Takiron Japanese Acetate', 'Smoked Amber Tortoise', 'Single Vision Aspheric Clear', 1290000, 1590000, 14, 0, 1),
  (3, 'LEN-LUX-111', 'obsidian-architect-geo', 'Obsidian Architect Geo', 'Frame geometris avant-garde yang dipahat CNC dari satu blok titanium gunmetal brushed dengan bevel tajam dan lensa Blue Light & Anti-Glare Pro untuk produktivitas premium.', 'Geometric', 'CNC Milled Titanium', 'Brushed Gunmetal', 'Blue Light & Anti-Glare Pro', 1550000, 1890000, 10, 0, 1),
  (4, 'LEN-LUX-112', 'solaris-titanium-aviator', 'Solaris Titanium Aviator', 'Sunglasses aviator flagship berbahan aerospace titanium hitam matte dengan aksen double-bridge emas 24K dan lensa Polarized Mineral Glass UV400 dengan kejernihan optik tertinggi.', 'Aviator', 'Aerospace Titanium & 24K Trim', 'Matte Black Gold', 'Polarized Mineral Glass UV400', 1890000, 2290000, 8, 1, 1),
  (4, 'LEN-LUX-113', 'monaco-chrome-wayfarer', 'Monaco Chrome Wayfarer', 'Sunglasses wayfarer bergaya Riviera dari Italian acetate jet black dengan rivet logam palladium perak dan lensa Polarized Mirror Silver UV400 anti-silau ekstrem.', 'Wayfarer', 'Italian Acetate & Palladium', 'Jet Black Silver', 'Polarized Mirror Silver UV400', 1350000, 1650000, 13, 0, 1),
  (4, 'LEN-LUX-114', 'phantom-stealth-shield', 'Phantom Stealth Shield', 'Visor shield monoblock ultra-futuristik yang menggabungkan top-bar titanium obsidian chrome, gagang carbon fiber, dan lensa Photochromic Polarized Smoke menyeluruh.', 'Shield', 'Monoblock Titanium & Carbon', 'Obsidian Chrome', 'Photochromic Polarized Smoke', 1980000, 2450000, 6, 1, 1),
  (5, 'LEN-LUX-115', 'aether-crystal-titanium', 'Aether Crystal Titanium', 'Frame half-rim kontemporer yang memadukan brow crystal clear acetate Jepang dengan rim titanium perak murni serta lensa Digital Blue Light 420nm Pro untuk proteksi layar penuh.', 'Half-Rim', 'Crystal Acetate & Pure Titanium', 'Crystal Clear Silver', 'Digital Blue Light 420nm Pro', 1150000, 1450000, 15, 1, 1),
  -- 15 Koleksi Ultra Limited Edition Lensa.in (Rp 2.350.000 - Rp 3.950.000)
  (1, 'LEN-LTD-201', 'sovereign-damascus-navigator', 'Sovereign Damascus Navigator', 'Edisi Limited Edition bernomor seri dari tempaan Damascus titanium dengan aksen emas 24K dan lensa Zeiss DriveSafe PhotoFusion untuk ketajaman siang maupun malam.', 'Navigator', 'Damascus Titanium & 24K Gold', 'Damascus Gold', 'Zeiss DriveSafe PhotoFusion', 3450000, 4100000, 3, 1, 1),
  (1, 'LEN-LTD-202', 'kronos-meteorite-square', 'Kronos Meteorite Square', 'Limited Edition kolektor berbahan titanium bertekstur meteorite dipadu carbon autoclave dan lensa Sapphire Blue Light 420nm tahan gores ekstrem.', 'Square', 'Meteorite Titanium & Carbon', 'Obsidian Meteorite', 'Sapphire Blue Light 420nm', 3150000, 3750000, 4, 1, 1),
  (1, 'LEN-LTD-203', 'shogun-hinoki-browline', 'Shogun Hinoki Browline', 'Karya Limited Edition artisanal dari kayu Hinoki Jepang asli berlapis pernis alami, bingkai emas 18K, serta lensa High-Index 1.76 Anti-Reflective super jernih.', 'Browline', 'Japanese Hinoki Wood & Gold', 'Walnut Gold', 'High-Index 1.76 Anti-Reflective', 2890000, 3450000, 3, 1, 1),
  (1, 'LEN-LTD-204', 'vanguard-palladium-rect', 'Vanguard Palladium Rect', 'Limited Edition haute couture memadukan solid palladium dan natural buffalo horn dengan lensa Zeiss ClearView Platinum berprofil optik ultra-datar.', 'Rectangle', 'Solid Palladium & Buffalo Horn', 'Graphite Palladium', 'Zeiss ClearView Platinum', 3650000, 4350000, 2, 1, 1),
  (2, 'LEN-LTD-205', 'cleopatra-ruby-cateye', 'Cleopatra Ruby Cat-Eye', 'Siluet cat-eye Limited Edition berlapis enamel merah ruby berbingkai emas 24K dengan lensa Diamond Coat Blue Light untuk pesona elegan kelas atas.', 'Cat-Eye', '24K Gold & Ruby Enamel Acetate', 'Velvet Ruby Gold', 'Diamond Coat Blue Light', 2950000, 3550000, 3, 1, 1),
  (2, 'LEN-LTD-206', 'aphrodite-aurora-butterfly', 'Aphrodite Aurora Butterfly', 'Koleksi Limited Edition wanita berdesain butterfly dari 18K rose gold dan tatahan mother-of-pearl berkilau, dilengkapi lensa Gradient Amethyst UV400.', 'Butterfly', '18K Rose Gold & Mother-of-Pearl', 'Aurora Rose Pearl', 'Gradient Amethyst UV400', 3250000, 3900000, 3, 1, 1),
  (2, 'LEN-LTD-207', 'celestia-diamond-oval', 'Celestia Diamond Oval', 'Frame oval Limited Edition berbahan 18K white gold dengan micro-crystal pavé pada engsel dan lensa Photochromic Pearl Rose yang adaptif.', 'Oval', '18K White Gold & Crystal Trim', 'Starlight Silver', 'Photochromic Pearl Rose', 3550000, 4200000, 2, 1, 1),
  (2, 'LEN-LTD-208', 'verona-jade-hexa', 'Verona Jade Hexa', 'Limited Edition heksagonal dari imperial jade acetate tembus cahaya berbalut rim emas 24K serta lensa Crystal Anti-Glare Blue untuk gaya artistik.', 'Hexagonal', 'Imperial Jade Acetate & 24K Gold', 'Imperial Jade Gold', 'Crystal Anti-Glare Blue', 2750000, 3290000, 4, 0, 1),
  (3, 'LEN-LTD-209', 'edo-masterpiece-rimless', 'Edo Masterpiece Rimless', 'Mahakarya Limited Edition tanpa bingkai berukir tangan pengrajin Sabae Jepang dari titanium emas 24K dengan tepi lensa 1.76 Diamond-Cut Ultra-Thin.', 'Rimless', 'Hand-Engraved 24K Gold Titanium', 'Imperial Champagne', '1.76 Diamond-Cut Ultra-Thin', 3850000, 4590000, 2, 1, 1),
  (3, 'LEN-LTD-210', 'heritage-tortoise-crown', 'Heritage Tortoise Crown', 'Limited Edition crown-panto berbahan vintage 1960s Japanese celluloid warna cognac tortoise dengan rivet emas 18K dan lensa Barberini Crystal Aspheric.', 'Round', 'Vintage 1960s Celluloid & 18K Gold', 'Cognac Tortoise Gold', 'Barberini Crystal Aspheric', 2650000, 3150000, 4, 0, 1),
  (3, 'LEN-LTD-211', 'bauhaus-titanium-sculpt', 'Bauhaus Titanium Sculpt', 'Desain geometris Limited Edition hasil 3D-printing titanium dirgantara tanpa sambungan las, dipadukan lensa Zeiss DuraVision BlueProtect.', 'Geometric', '3D-Printed Aerospace Titanium', 'Liquid Platinum', 'Zeiss DuraVision BlueProtect', 2980000, 3590000, 3, 0, 1),
  (4, 'LEN-LTD-212', 'helios-24k-gold-aviator', 'Helios 24K Gold Aviator', 'Sunglasses aviator Limited Edition berlapis emas murni 24K dengan lensa kaca mineral Barberini Polarized UV400 untuk ketajaman warna sinematik.', 'Aviator', '24K Gold Plated Titanium', '24K Gold Amber', 'Barberini Polarized Mineral UV400', 3750000, 4490000, 3, 1, 1),
  (4, 'LEN-LTD-213', 'riviera-cobalt-wayfarer', 'Riviera Cobalt Wayfarer', 'Sunglasses wayfarer Limited Edition bertema French Riviera dari Mazzucchelli acetate dan platinum dengan lensa Polarized Cobalt Mirror UV400.', 'Wayfarer', 'Mazzucchelli Acetate & Platinum', 'Midnight Cobalt', 'Polarized Cobalt Mirror UV400', 2490000, 2990000, 5, 0, 1),
  (4, 'LEN-LTD-214', 'hyperion-carbon-shield', 'Hyperion Carbon Shield', 'Collector Limited Edition paling langka berbahan F1 autoclave carbon fiber dengan aksen emas 24K dan visor Photochromic 24K Mirror UV400.', 'Shield', 'F1 Autoclave Carbon & 24K Gold', 'Carbon Gold Mirror', 'Photochromic 24K Mirror UV400', 3950000, 4750000, 2, 1, 1),
  (5, 'LEN-LTD-215', 'aethelgard-crystal-halfrim', 'Aethelgard Crystal Half-Rim', 'Frame half-rim Limited Edition memadukan sapphire-cut crystal acetate sebening es dengan rim platinum dan lensa Zeiss Digital BlueGuard 420nm.', 'Half-Rim', 'Sapphire-Cut Crystal & Platinum', 'Ice Crystal Platinum', 'Zeiss Digital BlueGuard 420nm', 2350000, 2850000, 5, 1, 1)
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description),
  frame_shape = VALUES(frame_shape),
  frame_material = VALUES(frame_material),
  frame_color = VALUES(frame_color),
  lens_type = VALUES(lens_type),
  price = VALUES(price),
  compare_at_price = VALUES(compare_at_price),
  is_active = 1;

-- Pasangkan gambar utama untuk masing-masing produk
DELETE pi FROM product_images pi
JOIN products p ON p.id = pi.product_id
WHERE p.sku IN (
  'LEN-UNI-001','LEN-WOM-002','LEN-SUN-003','LEN-WOM-004','LEN-MEN-005','LEN-BLU-006','LEN-UNI-007','LEN-SUN-008','LEN-WOM-009',
  'LEN-MEN-010','LEN-BLU-011','LEN-SUN-012','LEN-UNI-013','LEN-SUN-015','LEN-UNI-016','LEN-MEN-017',
  'LEN-ACC-019','LEN-ACC-020','LEN-ACC-021','LEN-ACC-022',
  'LEN-LUX-101','LEN-LUX-102','LEN-LUX-103','LEN-LUX-104','LEN-LUX-105',
  'LEN-LUX-106','LEN-LUX-107','LEN-LUX-108','LEN-LUX-109','LEN-LUX-110',
  'LEN-LUX-111','LEN-LUX-112','LEN-LUX-113','LEN-LUX-114','LEN-LUX-115',
  'LEN-LTD-201','LEN-LTD-202','LEN-LTD-203','LEN-LTD-204','LEN-LTD-205',
  'LEN-LTD-206','LEN-LTD-207','LEN-LTD-208','LEN-LTD-209','LEN-LTD-210',
  'LEN-LTD-211','LEN-LTD-212','LEN-LTD-213','LEN-LTD-214','LEN-LTD-215'
);

INSERT INTO product_images (product_id, image_path, alt_text, sort_order, is_primary)
SELECT id, '/uploads/products/astra-classic-black.png', 'Astra Classic Black', 0, 1 FROM products WHERE sku = 'LEN-UNI-001'
UNION ALL SELECT id, '/uploads/products/luna-soft-gold.png', 'Luna Soft Gold', 0, 1 FROM products WHERE sku = 'LEN-WOM-002'
UNION ALL SELECT id, '/uploads/products/solstice-olive.png', 'Solstice Olive', 0, 1 FROM products WHERE sku = 'LEN-SUN-003'
UNION ALL SELECT id, '/uploads/products/velvet-noir-cateye.png', 'Velvet Noir Cat-Eye', 0, 1 FROM products WHERE sku = 'LEN-WOM-004'
UNION ALL SELECT id, '/uploads/products/orion-titanium-slate.png', 'Orion Titanium Slate', 0, 1 FROM products WHERE sku = 'LEN-MEN-005'
UNION ALL SELECT id, '/uploads/products/aether-cyber-clear.png', 'Aether Cyber Clear', 0, 1 FROM products WHERE sku = 'LEN-BLU-006'
UNION ALL SELECT id, '/uploads/products/havana-heritage-brow.png', 'Havana Heritage Brow', 0, 1 FROM products WHERE sku = 'LEN-UNI-007'
UNION ALL SELECT id, '/uploads/products/eclipse-matte-onyx.png', 'Eclipse Matte Onyx', 0, 1 FROM products WHERE sku = 'LEN-SUN-008'
UNION ALL SELECT id, '/uploads/products/celeste-rose-quartz.png', 'Celeste Rose Quartz', 0, 1 FROM products WHERE sku = 'LEN-WOM-009'
UNION ALL SELECT id, '/uploads/products/vortex-carbon-navigator.png', 'Vortex Carbon Navigator', 0, 1 FROM products WHERE sku = 'LEN-MEN-010'
UNION ALL SELECT id, '/uploads/products/cyberia-neon-hexa.png', 'Cyberia Neon Hexa', 0, 1 FROM products WHERE sku = 'LEN-BLU-011'
UNION ALL SELECT id, '/uploads/products/zenith-emerald-aviator.png', 'Zenith Emerald Aviator', 0, 1 FROM products WHERE sku = 'LEN-SUN-012'
UNION ALL SELECT id, '/uploads/products/kyoto-rimless-pure.png', 'Kyoto Rimless Pure', 0, 1 FROM products WHERE sku = 'LEN-UNI-013'
UNION ALL SELECT id, '/uploads/products/apex-stealth-visor.png', 'Apex Stealth Visor', 0, 1 FROM products WHERE sku = 'LEN-SUN-015'
UNION ALL SELECT id, '/uploads/products/nordic-amber-round.png', 'Nordic Amber Round', 0, 1 FROM products WHERE sku = 'LEN-UNI-016'
UNION ALL SELECT id, '/uploads/products/sovereign-halfrim-noir.png', 'Sovereign Half-Rim Noir', 0, 1 FROM products WHERE sku = 'LEN-MEN-017'
UNION ALL SELECT id, '/uploads/products/obsidian-leather-hardcase.png', 'Obsidian Leather Case', 0, 1 FROM products WHERE sku = 'LEN-ACC-019'
UNION ALL SELECT id, '/uploads/products/lensapure-cleaning-kit.png', 'LensaPure Cleaning Kit', 0, 1 FROM products WHERE sku = 'LEN-ACC-020'
UNION ALL SELECT id, '/uploads/products/aurelia-eyewear-chain.png', 'Aurelia Eyewear Chain', 0, 1 FROM products WHERE sku = 'LEN-ACC-021'
UNION ALL SELECT id, '/uploads/products/zenith-travel-case.png', 'Zenith Travel Organizer', 0, 1 FROM products WHERE sku = 'LEN-ACC-022'
UNION ALL SELECT id, '/uploads/products/monarch-24k-navigator.png', 'Monarch 24K Navigator', 0, 1 FROM products WHERE sku = 'LEN-LUX-101'
UNION ALL SELECT id, '/uploads/products/valiant-forged-carbon.png', 'Valiant Forged Carbon', 0, 1 FROM products WHERE sku = 'LEN-LUX-102'
UNION ALL SELECT id, '/uploads/products/regent-platinum-brow.png', 'Regent Platinum Brow', 0, 1 FROM products WHERE sku = 'LEN-LUX-103'
UNION ALL SELECT id, '/uploads/products/imperial-horn-rectangle.png', 'Imperial Horn Rectangle', 0, 1 FROM products WHERE sku = 'LEN-LUX-104'
UNION ALL SELECT id, '/uploads/products/aurelia-diamond-cateye.png', 'Aurelia Diamond Cat-Eye', 0, 1 FROM products WHERE sku = 'LEN-LUX-105'
UNION ALL SELECT id, '/uploads/products/seraphina-rose-butterfly.png', 'Seraphina Rose Butterfly', 0, 1 FROM products WHERE sku = 'LEN-LUX-106'
UNION ALL SELECT id, '/uploads/products/lumiere-pearl-oval.png', 'Lumiere Pearl Oval', 0, 1 FROM products WHERE sku = 'LEN-LUX-107'
UNION ALL SELECT id, '/uploads/products/empress-emerald-hexa.png', 'Empress Emerald Hexa', 0, 1 FROM products WHERE sku = 'LEN-LUX-108'
UNION ALL SELECT id, '/uploads/products/kyoto-gold-rimless.png', 'Kyoto Gold Rimless', 0, 1 FROM products WHERE sku = 'LEN-LUX-109'
UNION ALL SELECT id, '/uploads/products/artisan-crown-panto.png', 'Artisan Crown Panto', 0, 1 FROM products WHERE sku = 'LEN-LUX-110'
UNION ALL SELECT id, '/uploads/products/obsidian-architect-geo.png', 'Obsidian Architect Geo', 0, 1 FROM products WHERE sku = 'LEN-LUX-111'
UNION ALL SELECT id, '/uploads/products/solaris-titanium-aviator.png', 'Solaris Titanium Aviator', 0, 1 FROM products WHERE sku = 'LEN-LUX-112'
UNION ALL SELECT id, '/uploads/products/monaco-chrome-wayfarer.png', 'Monaco Chrome Wayfarer', 0, 1 FROM products WHERE sku = 'LEN-LUX-113'
UNION ALL SELECT id, '/uploads/products/phantom-stealth-shield.png', 'Phantom Stealth Shield', 0, 1 FROM products WHERE sku = 'LEN-LUX-114'
UNION ALL SELECT id, '/uploads/products/aether-crystal-titanium.png', 'Aether Crystal Titanium', 0, 1 FROM products WHERE sku = 'LEN-LUX-115'
UNION ALL SELECT id, '/uploads/products/sovereign-damascus-navigator.png', 'Sovereign Damascus Navigator', 0, 1 FROM products WHERE sku = 'LEN-LTD-201'
UNION ALL SELECT id, '/uploads/products/kronos-meteorite-square.png', 'Kronos Meteorite Square', 0, 1 FROM products WHERE sku = 'LEN-LTD-202'
UNION ALL SELECT id, '/uploads/products/shogun-hinoki-browline.png', 'Shogun Hinoki Browline', 0, 1 FROM products WHERE sku = 'LEN-LTD-203'
UNION ALL SELECT id, '/uploads/products/vanguard-palladium-rect.png', 'Vanguard Palladium Rect', 0, 1 FROM products WHERE sku = 'LEN-LTD-204'
UNION ALL SELECT id, '/uploads/products/cleopatra-ruby-cateye.png', 'Cleopatra Ruby Cat-Eye', 0, 1 FROM products WHERE sku = 'LEN-LTD-205'
UNION ALL SELECT id, '/uploads/products/aphrodite-aurora-butterfly.png', 'Aphrodite Aurora Butterfly', 0, 1 FROM products WHERE sku = 'LEN-LTD-206'
UNION ALL SELECT id, '/uploads/products/celestia-diamond-oval.png', 'Celestia Diamond Oval', 0, 1 FROM products WHERE sku = 'LEN-LTD-207'
UNION ALL SELECT id, '/uploads/products/verona-jade-hexa.png', 'Verona Jade Hexa', 0, 1 FROM products WHERE sku = 'LEN-LTD-208'
UNION ALL SELECT id, '/uploads/products/edo-masterpiece-rimless.png', 'Edo Masterpiece Rimless', 0, 1 FROM products WHERE sku = 'LEN-LTD-209'
UNION ALL SELECT id, '/uploads/products/heritage-tortoise-crown.png', 'Heritage Tortoise Crown', 0, 1 FROM products WHERE sku = 'LEN-LTD-210'
UNION ALL SELECT id, '/uploads/products/bauhaus-titanium-sculpt.png', 'Bauhaus Titanium Sculpt', 0, 1 FROM products WHERE sku = 'LEN-LTD-211'
UNION ALL SELECT id, '/uploads/products/helios-24k-gold-aviator.png', 'Helios 24K Gold Aviator', 0, 1 FROM products WHERE sku = 'LEN-LTD-212'
UNION ALL SELECT id, '/uploads/products/riviera-cobalt-wayfarer.png', 'Riviera Cobalt Wayfarer', 0, 1 FROM products WHERE sku = 'LEN-LTD-213'
UNION ALL SELECT id, '/uploads/products/hyperion-carbon-shield.png', 'Hyperion Carbon Shield', 0, 1 FROM products WHERE sku = 'LEN-LTD-214'
UNION ALL SELECT id, '/uploads/products/aethelgard-crystal-halfrim.png', 'Aethelgard Crystal Half-Rim', 0, 1 FROM products WHERE sku = 'LEN-LTD-215';
