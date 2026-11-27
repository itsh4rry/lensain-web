package com.lensain.service;

import com.lensain.model.Product;

import java.math.BigDecimal;
import java.util.*;

/**
 * Layanan pencarian multi-kriteria (nama, bentuk, warna, jenis kelamin, jenis penggunaan)
 * sekaligus mesin rekomendasi produk berbasis kemiripan atribut & relevansi kriteria.
 */
public class ProductSearchService {

    public static final int DEFAULT_RECOMMENDATION_LIMIT = 6;

    public record SearchCriteria(
            String query,
            String shape,
            String color,
            String gender,
            String usage
    ) {
        public SearchCriteria {
            query = clean(query, 100);
            shape = clean(shape, 60);
            color = clean(color, 60);
            gender = clean(gender, 30);
            usage = clean(usage, 40);
        }

        public boolean hasAnyCriteria() {
            return !query.isBlank()
                    || !shape.isBlank()
                    || !color.isBlank()
                    || !gender.isBlank()
                    || !usage.isBlank();
        }
    }

    public record DetectedCriteria(
            String effectiveShape,
            String effectiveColor,
            String effectiveGender,
            String effectiveUsage,
            List<String> nameTokens,
            List<String> activeSummaryTags
    ) {}

    public record RecommendedProduct(
            Product product,
            int matchPercent,
            String headlineBadge,
            List<String> matchedFactors,
            String reason
    ) {}

    public record SearchOutcome(
            List<Product> matchedProducts,
            List<RecommendedProduct> recommendations,
            DetectedCriteria detected,
            boolean exactMatchEmpty
    ) {}

    private record ScoredProduct(Product product, double score) {}

    public static final Map<String, String> COLOR_LABELS = new LinkedHashMap<>();
    static {
        COLOR_LABELS.put("hitam", "Hitam / Black");
        COLOR_LABELS.put("emas", "Emas / Gold");
        COLOR_LABELS.put("perak", "Perak / Silver");
        COLOR_LABELS.put("abu", "Abu-abu / Gunmetal");
        COLOR_LABELS.put("cokelat", "Cokelat / Tortoise");
        COLOR_LABELS.put("hijau", "Hijau / Olive & Emerald");
        COLOR_LABELS.put("transparan", "Transparan / Clear");
        COLOR_LABELS.put("rose", "Rose Gold");
    }

    public static final Map<String, String> GENDER_LABELS = new LinkedHashMap<>();
    static {
        GENDER_LABELS.put("pria", "Pria");
        GENDER_LABELS.put("wanita", "Wanita");
        GENDER_LABELS.put("unisex", "Unisex");
    }

    public static final Map<String, String> USAGE_LABELS = new LinkedHashMap<>();
    static {
        USAGE_LABELS.put("antiradiasi", "Anti Radiasi / Kerja Layar");
        USAGE_LABELS.put("outdoor", "Outdoor & Sunglasses");
        USAGE_LABELS.put("harian", "Harian / Baca & Minus");
        USAGE_LABELS.put("fashion", "Fashion & Gaya");
        USAGE_LABELS.put("aksesoris", "Perawatan & Aksesoris");
    }

    private static final Map<String, String> SHAPE_DISPLAY_LABELS = new LinkedHashMap<>();
    static {
        SHAPE_DISPLAY_LABELS.put("round", "Round (Bulat)");
        SHAPE_DISPLAY_LABELS.put("rectangle", "Rectangle (Persegi Panjang)");
        SHAPE_DISPLAY_LABELS.put("square", "Square (Kotak)");
        SHAPE_DISPLAY_LABELS.put("aviator", "Aviator");
        SHAPE_DISPLAY_LABELS.put("cat-eye", "Cat-Eye (Mata Kucing)");
        SHAPE_DISPLAY_LABELS.put("butterfly", "Butterfly (Kupu-Kupu)");
        SHAPE_DISPLAY_LABELS.put("oval", "Oval");
        SHAPE_DISPLAY_LABELS.put("geometric", "Geometric");
        SHAPE_DISPLAY_LABELS.put("hexagonal", "Hexagonal");
        SHAPE_DISPLAY_LABELS.put("browline", "Browline / Clubmaster");
        SHAPE_DISPLAY_LABELS.put("wayfarer", "Wayfarer");
        SHAPE_DISPLAY_LABELS.put("navigator", "Navigator");
        SHAPE_DISPLAY_LABELS.put("rimless", "Rimless (Tanpa Bingkai)");
        SHAPE_DISPLAY_LABELS.put("half-rim", "Half-Rim (Setengah Bingkai)");
        SHAPE_DISPLAY_LABELS.put("shield", "Shield / Visor");
        SHAPE_DISPLAY_LABELS.put("aksesoris", "Aksesoris");
    }

    private static final Set<String> STOP_WORDS = Set.of(
            "kacamata", "frame", "bingkai", "lensa", "untuk", "yang", "dan", "atau",
            "dengan", "warna", "bentuk", "jenis", "kelamin", "penggunaan", "gaya",
            "model", "koleksi", "produk", "cari", "beli", "di", "ke", "dari", "glasses", "eyewear"
    );

    private static final Map<String, Set<String>> RELATED_SHAPES = Map.ofEntries(
            Map.entry("rectangle", Set.of("square", "navigator", "wayfarer", "half-rim", "browline")),
            Map.entry("square", Set.of("rectangle", "navigator", "wayfarer", "half-rim", "browline")),
            Map.entry("round", Set.of("oval", "aviator", "rimless", "hexagonal")),
            Map.entry("oval", Set.of("round", "rimless", "cat-eye", "aviator")),
            Map.entry("aviator", Set.of("navigator", "round", "shield", "wayfarer")),
            Map.entry("cat-eye", Set.of("butterfly", "oval", "browline", "geometric", "hexagonal")),
            Map.entry("butterfly", Set.of("cat-eye", "oval", "round", "aviator")),
            Map.entry("geometric", Set.of("hexagonal", "square", "rectangle", "cat-eye")),
            Map.entry("hexagonal", Set.of("geometric", "round", "square", "rimless")),
            Map.entry("browline", Set.of("half-rim", "wayfarer", "rectangle", "square")),
            Map.entry("wayfarer", Set.of("rectangle", "square", "browline", "aviator")),
            Map.entry("navigator", Set.of("aviator", "square", "rectangle", "shield")),
            Map.entry("rimless", Set.of("half-rim", "oval", "round", "rectangle")),
            Map.entry("half-rim", Set.of("browline", "rimless", "rectangle", "square")),
            Map.entry("shield", Set.of("aviator", "navigator", "wayfarer", "square"))
    );

    private static final Map<String, Set<String>> RELATED_COLORS = Map.of(
            "hitam", Set.of("abu", "cokelat"),
            "abu", Set.of("hitam", "perak"),
            "emas", Set.of("rose", "cokelat"),
            "rose", Set.of("emas", "perak"),
            "perak", Set.of("abu", "transparan"),
            "cokelat", Set.of("emas", "hitam"),
            "hijau", Set.of("emas", "hitam", "abu"),
            "transparan", Set.of("perak", "abu")
    );

    private static String clean(String value, int maxLen) {
        if (value == null) return "";
        String trimmed = value.trim();
        return trimmed.length() > maxLen ? trimmed.substring(0, maxLen) : trimmed;
    }

    private static String lower(String value) {
        return value == null ? "" : value.trim().toLowerCase(Locale.ROOT);
    }

    public static String formatShapeLabel(String rawShape) {
        if (rawShape == null || rawShape.isBlank()) return "Eyewear";
        String key = normalizeShapeValue(rawShape);
        return SHAPE_DISPLAY_LABELS.getOrDefault(key, rawShape.trim());
    }

    public static String formatColorLabel(String colorKey) {
        if (colorKey == null || colorKey.isBlank()) return "";
        String key = normalizeColorValue(colorKey);
        return COLOR_LABELS.getOrDefault(key, colorKey.trim());
    }

    public static String formatGenderLabel(String genderKey) {
        if (genderKey == null || genderKey.isBlank()) return "Unisex";
        return GENDER_LABELS.getOrDefault(lower(genderKey), genderKey.trim());
    }

    public static String formatUsageLabel(String usageKey) {
        if (usageKey == null || usageKey.isBlank()) return "Harian";
        return USAGE_LABELS.getOrDefault(lower(usageKey), usageKey.trim());
    }

    // =========================================================================
    // DERIVASI ATRIBUT PRODUK (GENDER, PENGGUNAAN, KELUARGA WARNA, BENTUK)
    // =========================================================================

    public static boolean isAccessory(Product p) {
        if (p == null) return false;
        String shape = lower(p.getFrameShape());
        String sku = lower(p.getSku());
        String catSlug = lower(p.getCategorySlug());
        String catName = lower(p.getCategoryName());
        return shape.equals("aksesoris")
                || sku.startsWith("len-acc")
                || catSlug.contains("aksesoris")
                || catName.contains("aksesoris")
                || p.getCategoryId() == 6L;
    }

    public static String resolveGender(Product p) {
        if (p == null) return "unisex";
        String catSlug = lower(p.getCategorySlug());
        String catName = lower(p.getCategoryName());
        String sku = lower(p.getSku());
        if (catSlug.contains("pria") || catName.contains("pria") || sku.startsWith("len-men") || p.getCategoryId() == 1L) {
            return "pria";
        }
        if (catSlug.contains("wanita") || catName.contains("wanita") || sku.startsWith("len-wom") || p.getCategoryId() == 2L) {
            return "wanita";
        }
        return "unisex";
    }

    public static String resolveGenderLabel(Product p) {
        return formatGenderLabel(resolveGender(p));
    }

    public static Set<String> resolveUsageTags(Product p) {
        Set<String> tags = new LinkedHashSet<>();
        if (p == null) return tags;

        if (isAccessory(p)) {
            tags.add("aksesoris");
            return tags;
        }

        String lens = lower(p.getLensType());
        String shape = lower(p.getFrameShape());
        String catSlug = lower(p.getCategorySlug());
        String catName = lower(p.getCategoryName());
        String sku = lower(p.getSku());
        String desc = lower(p.getDescription());

        if (lens.contains("blue light") || lens.contains("radiasi") || lens.contains("gaming")
                || catSlug.contains("blue-light") || catName.contains("blue light") || sku.startsWith("len-blu")
                || desc.contains("radiasi") || desc.contains("layar")) {
            tags.add("antiradiasi");
        }

        if (lens.contains("polarized") || lens.contains("uv400") || lens.contains("smoke") || lens.contains("mirror")
                || catSlug.contains("sunglasses") || catName.contains("sunglasses") || sku.startsWith("len-sun")
                || desc.contains("luar ruang") || desc.contains("sunglasses")) {
            tags.add("outdoor");
        }

        if (lens.contains("single vision") || lens.contains("clear") || lens.contains("minus")
                || lens.contains("anti-reflective") || lens.contains("photochromic") || lens.contains("optical")) {
            tags.add("harian");
        }

        if (tags.contains("outdoor")
                || shape.contains("cat-eye") || shape.contains("aviator") || shape.contains("wayfarer")
                || shape.contains("geometric") || shape.contains("hexagonal") || shape.contains("browline")
                || shape.contains("shield") || shape.contains("navigator") || shape.contains("butterfly")
                || desc.contains("fashion") || desc.contains("anggun") || desc.contains("berkelas")) {
            tags.add("fashion");
        }

        if (tags.isEmpty()) {
            tags.add("harian");
        }
        return tags;
    }

    public static String resolvePrimaryUsageLabel(Product p) {
        Set<String> tags = resolveUsageTags(p);
        if (tags.contains("aksesoris")) return "Aksesoris";
        if (tags.contains("antiradiasi")) return "Anti Radiasi";
        if (tags.contains("outdoor")) return "Outdoor / UV400";
        if (tags.contains("harian")) return "Harian & Minus";
        if (tags.contains("fashion")) return "Fashion";
        return "Harian";
    }

    public static Set<String> resolveColorFamilies(Product p) {
        Set<String> families = new LinkedHashSet<>();
        if (p == null) return families;
        String raw = lower(p.getFrameColor()) + " " + lower(p.getName());
        if (raw.contains("black") || raw.contains("noir") || raw.contains("onyx")
                || raw.contains("obsidian") || raw.contains("charcoal") || raw.contains("hitam") || raw.contains("midnight")) {
            families.add("hitam");
        }
        if (raw.contains("rose") || raw.contains("ruby") || raw.contains("amethyst")) {
            families.add("rose");
        }
        if (raw.contains("gold") || raw.contains("emas") || raw.contains("amber") || raw.contains("honey") || raw.contains("champagne") || raw.contains("damascus")) {
            families.add("emas");
        }
        if (raw.contains("silver") || raw.contains("chrome") || raw.contains("perak") || raw.contains("platinum") || raw.contains("palladium") || raw.contains("pearl") || raw.contains("ivory") || raw.contains("starlight")) {
            families.add("perak");
        }
        if (raw.contains("gunmetal") || raw.contains("slate") || raw.contains("grey")
                || raw.contains("gray") || raw.contains("abu") || raw.contains("graphite") || raw.contains("meteorite")) {
            families.add("abu");
        }
        if (raw.contains("tortoise") || raw.contains("havana") || raw.contains("amber")
                || raw.contains("honey") || raw.contains("espresso") || raw.contains("walnut") || raw.contains("cognac")
                || raw.contains("brown") || raw.contains("coklat") || raw.contains("cokelat")) {
            families.add("cokelat");
        }
        if (raw.contains("olive") || raw.contains("emerald") || raw.contains("jade") || raw.contains("green") || raw.contains("hijau")) {
            families.add("hijau");
        }
        if (raw.contains("clear") || raw.contains("crystal") || raw.contains("transparent")
                || raw.contains("transparan") || raw.contains("bening")) {
            families.add("transparan");
        }
        if (families.isEmpty() && p.getFrameColor() != null && !p.getFrameColor().isBlank()) {
            families.add(lower(p.getFrameColor()));
        }
        return families;
    }

    public static String normalizeShapeValue(String raw) {
        String s = lower(raw);
        if (s.isBlank()) return "";
        if (s.equals("bulat") || s.equals("bundar") || s.equals("lingkaran") || s.equals("round")) return "round";
        if (s.equals("persegi panjang") || s.equals("kotak panjang") || s.equals("rectangle") || s.equals("persegi")) return "rectangle";
        if (s.equals("kotak") || s.equals("square")) return "square";
        if (s.equals("mata kucing") || s.equals("cateye") || s.equals("cat eye") || s.equals("cat-eye")) return "cat-eye";
        if (s.equals("butterfly") || s.equals("kupu-kupu") || s.equals("kupu")) return "butterfly";
        if (s.equals("pilot") || s.equals("aviator")) return "aviator";
        if (s.equals("oval") || s.equals("lonjong")) return "oval";
        if (s.equals("geometris") || s.equals("geometric")) return "geometric";
        if (s.equals("heksagonal") || s.equals("segienam") || s.equals("hexa") || s.equals("hexagonal")) return "hexagonal";
        if (s.equals("clubmaster") || s.equals("browline") || s.equals("brow")) return "browline";
        if (s.equals("wayfarer")) return "wayfarer";
        if (s.equals("navigator")) return "navigator";
        if (s.equals("tanpa bingkai") || s.equals("frameless") || s.equals("rimless")) return "rimless";
        if (s.equals("setengah bingkai") || s.equals("semi rimless") || s.equals("semi-rimless")
                || s.equals("halfrim") || s.equals("half rim") || s.equals("half-rim")) return "half-rim";
        if (s.equals("visor") || s.equals("shield")) return "shield";
        if (s.equals("aksesoris") || s.equals("accessory") || s.equals("accessories")) return "aksesoris";
        return s;
    }

    public static String normalizeColorValue(String raw) {
        String s = lower(raw);
        if (s.isBlank()) return "";
        if (s.equals("black") || s.equals("hitam") || s.equals("noir") || s.equals("onyx") || s.equals("obsidian") || s.equals("matte black")) return "hitam";
        if (s.equals("rose") || s.equals("rose gold") || s.equals("pink") || s.equals("quartz")) return "rose";
        if (s.equals("gold") || s.equals("emas") || s.equals("soft gold") || s.equals("brushed gold")) return "emas";
        if (s.equals("silver") || s.equals("perak") || s.equals("chrome") || s.equals("brushed silver")) return "perak";
        if (s.equals("abu") || s.equals("abu-abu") || s.equals("abu abu") || s.equals("grey") || s.equals("gray") || s.equals("gunmetal") || s.equals("slate")) return "abu";
        if (s.equals("cokelat") || s.equals("coklat") || s.equals("brown") || s.equals("tortoise") || s.equals("amber") || s.equals("honey")) return "cokelat";
        if (s.equals("hijau") || s.equals("green") || s.equals("olive") || s.equals("emerald")) return "hijau";
        if (s.equals("transparan") || s.equals("bening") || s.equals("clear") || s.equals("crystal") || s.equals("crystal clear")) return "transparan";
        return s;
    }

    public static String normalizeGenderValue(String raw) {
        String s = lower(raw);
        if (s.isBlank()) return "";
        if (s.equals("pria") || s.equals("laki") || s.equals("laki-laki") || s.equals("cowok") || s.equals("cowo") || s.equals("man") || s.equals("men") || s.equals("male")) {
            return "pria";
        }
        if (s.equals("wanita") || s.equals("perempuan") || s.equals("cewek") || s.equals("cewe") || s.equals("woman") || s.equals("women") || s.equals("female")) {
            return "wanita";
        }
        if (s.equals("unisex") || s.equals("semua") || s.equals("netral")) {
            return "unisex";
        }
        return "";
    }

    public static String normalizeUsageValue(String raw) {
        String s = lower(raw);
        if (s.isBlank()) return "";
        if (s.equals("antiradiasi") || s.equals("anti radiasi") || s.equals("anti-radiasi") || s.equals("radiasi")
                || s.equals("komputer") || s.equals("laptop") || s.equals("layar") || s.equals("kerja")
                || s.equals("gaming") || s.equals("screen") || s.equals("blue light") || s.equals("bluelight")) {
            return "antiradiasi";
        }
        if (s.equals("outdoor") || s.equals("sunglasses") || s.equals("matahari") || s.equals("panas")
                || s.equals("berkendara") || s.equals("driving") || s.equals("polarized") || s.equals("uv400") || s.equals("uv")) {
            return "outdoor";
        }
        if (s.equals("harian") || s.equals("daily") || s.equals("baca") || s.equals("minus")
                || s.equals("single vision") || s.equals("photochromic") || s.equals("sehari-hari") || s.equals("optik")) {
            return "harian";
        }
        if (s.equals("fashion") || s.equals("hangout") || s.equals("stylish") || s.equals("estetik") || s.equals("elegan")) {
            return "fashion";
        }
        if (s.equals("aksesoris") || s.equals("perawatan") || s.equals("case") || s.equals("hardcase")
                || s.equals("pembersih") || s.equals("rantai") || s.equals("chain") || s.equals("organizer")
                || s.equals("microfiber") || s.equals("spray")) {
            return "aksesoris";
        }
        return "";
    }

    // =========================================================================
    // PARSING PENCARIAN BEBAS (FREE-TEXT + STRUCTURED CRITERIA)
    // =========================================================================

    public DetectedCriteria analyzeCriteria(SearchCriteria criteria) {
        String effShape = normalizeShapeValue(criteria.shape());
        String effColor = normalizeColorValue(criteria.color());
        String effGender = normalizeGenderValue(criteria.gender());
        String effUsage = normalizeUsageValue(criteria.usage());

        String working = lower(criteria.query());
        List<String> nameTokens = new ArrayList<>();

        if (!working.isBlank()) {
            // Deteksi frasa multi-kata terlebih dahulu
            if (working.contains("kacamata hitam")) {
                if (effUsage.isBlank()) effUsage = "outdoor";
                working = working.replace("kacamata hitam", " ");
            }
            if (working.contains("kotak kacamata") || working.contains("kotak penyimpanan")) {
                if (effUsage.isBlank()) effUsage = "aksesoris";
                working = working.replace("kotak kacamata", " ").replace("kotak penyimpanan", " ");
            }
            if (working.contains("anti radiasi") || working.contains("anti-radiasi") || working.contains("blue light")) {
                if (effUsage.isBlank()) effUsage = "antiradiasi";
                working = working.replace("anti radiasi", " ")
                        .replace("anti-radiasi", " ")
                        .replace("blue light", " ");
            }
            if (working.contains("rose gold")) {
                if (effColor.isBlank()) effColor = "rose";
                working = working.replace("rose gold", " ");
            }
            if (working.contains("soft gold") || working.contains("brushed gold")) {
                if (effColor.isBlank()) effColor = "emas";
                working = working.replace("soft gold", " ").replace("brushed gold", " ");
            }
            if (working.contains("crystal clear")) {
                if (effColor.isBlank()) effColor = "transparan";
                working = working.replace("crystal clear", " ");
            }
            if (working.contains("abu abu") || working.contains("abu-abu")) {
                if (effColor.isBlank()) effColor = "abu";
                working = working.replace("abu abu", " ").replace("abu-abu", " ");
            }
            if (working.contains("mata kucing") || working.contains("cat eye") || working.contains("cat-eye")) {
                if (effShape.isBlank()) effShape = "cat-eye";
                working = working.replace("mata kucing", " ")
                        .replace("cat eye", " ")
                        .replace("cat-eye", " ");
            }
            if (working.contains("persegi panjang") || working.contains("kotak panjang")) {
                if (effShape.isBlank()) effShape = "rectangle";
                working = working.replace("persegi panjang", " ").replace("kotak panjang", " ");
            }
            if (working.contains("tanpa bingkai")) {
                if (effShape.isBlank()) effShape = "rimless";
                working = working.replace("tanpa bingkai", " ");
            }
            if (working.contains("setengah bingkai") || working.contains("half rim") || working.contains("half-rim") || working.contains("semi rimless")) {
                if (effShape.isBlank()) effShape = "half-rim";
                working = working.replace("setengah bingkai", " ")
                        .replace("half rim", " ")
                        .replace("half-rim", " ")
                        .replace("semi rimless", " ");
            }
            if (working.contains("laki laki") || working.contains("laki-laki")) {
                if (effGender.isBlank()) effGender = "pria";
                working = working.replace("laki laki", " ").replace("laki-laki", " ");
            }
            if (working.contains("single vision") || working.contains("sehari hari") || working.contains("sehari-hari")) {
                if (effUsage.isBlank()) effUsage = "harian";
                working = working.replace("single vision", " ")
                        .replace("sehari hari", " ")
                        .replace("sehari-hari", " ");
            }

            String[] parts = working.split("[\\s,/|+]+");
            for (String token : parts) {
                String t = token.replaceAll("^[^a-z0-9-]+|[^a-z0-9-]+$", "");
                if (t.isBlank() || STOP_WORDS.contains(t)) continue;

                // Cek gender
                String g = normalizeGenderValue(t);
                if (!g.isBlank()) {
                    if (effGender.isBlank()) effGender = g;
                    continue;
                }

                // Cek penggunaan
                String u = normalizeUsageValue(t);
                if (!u.isBlank()) {
                    if (effUsage.isBlank()) effUsage = u;
                    continue;
                }

                // Cek bentuk (kecuali "kotak" jika konteksnya case/aksesoris)
                String sh = normalizeShapeValue(t);
                if (SHAPE_DISPLAY_LABELS.containsKey(sh)) {
                    if (effShape.isBlank()) effShape = sh;
                    continue;
                }

                // Cek warna
                String col = normalizeColorValue(t);
                if (COLOR_LABELS.containsKey(col)) {
                    if (effColor.isBlank()) effColor = col;
                    continue;
                }

                nameTokens.add(t);
            }
        }

        List<String> summary = new ArrayList<>();
        if (!nameTokens.isEmpty()) {
            summary.add("Nama/Kata: " + String.join(" ", nameTokens));
        }
        if (!effShape.isBlank()) {
            summary.add("Bentuk: " + formatShapeLabel(effShape));
        }
        if (!effColor.isBlank()) {
            summary.add("Warna: " + formatColorLabel(effColor));
        }
        if (!effGender.isBlank()) {
            summary.add("Gender: " + formatGenderLabel(effGender));
        }
        if (!effUsage.isBlank()) {
            summary.add("Penggunaan: " + formatUsageLabel(effUsage));
        }

        return new DetectedCriteria(effShape, effColor, effGender, effUsage, nameTokens, summary);
    }

    // =========================================================================
    // PENCARIAN UTAMA + REKOMENDASI OTOMATIS
    // =========================================================================

    public SearchOutcome searchAndRecommend(List<Product> allProducts, SearchCriteria criteria) {
        if (allProducts == null || allProducts.isEmpty()) {
            DetectedCriteria detected = analyzeCriteria(criteria);
            return new SearchOutcome(List.of(), List.of(), detected, criteria.hasAnyCriteria());
        }

        if (!criteria.hasAnyCriteria()) {
            DetectedCriteria empty = new DetectedCriteria("", "", "", "", List.of(), List.of());
            return new SearchOutcome(new ArrayList<>(allProducts), List.of(), empty, false);
        }

        DetectedCriteria detected = analyzeCriteria(criteria);
        List<ScoredProduct> exactMatches = new ArrayList<>();

        for (Product p : allProducts) {
            double exactScore = evaluateExactMatch(p, criteria, detected);
            if (exactScore > 0) {
                exactMatches.add(new ScoredProduct(p, exactScore));
            }
        }

        exactMatches.sort((a, b) -> {
            int cmp = Double.compare(b.score(), a.score());
            if (cmp != 0) return cmp;
            int featCmp = Boolean.compare(b.product().isFeatured(), a.product().isFeatured());
            if (featCmp != 0) return featCmp;
            return Integer.compare(b.product().getStockQuantity(), a.product().getStockQuantity());
        });

        List<Product> matchedList = exactMatches.stream().map(ScoredProduct::product).toList();
        Set<Long> matchedIds = new HashSet<>();
        for (Product p : matchedList) {
            matchedIds.add(p.getId());
        }

        List<RecommendedProduct> recommendations = buildRecommendations(
                allProducts, matchedList, matchedIds, criteria, detected, DEFAULT_RECOMMENDATION_LIMIT
        );

        return new SearchOutcome(matchedList, recommendations, detected, matchedList.isEmpty());
    }

    private double evaluateExactMatch(Product p, SearchCriteria raw, DetectedCriteria d) {
        double score = 0.0;

        // 1. Cek Bentuk
        if (!d.effectiveShape().isBlank()) {
            String prodShape = normalizeShapeValue(p.getFrameShape());
            boolean shapeOk = prodShape.equals(d.effectiveShape())
                    || (raw.shape().isBlank() && d.effectiveShape().equals("square") && prodShape.equals("rectangle"))
                    || (raw.shape().isBlank() && d.effectiveShape().equals("rectangle") && prodShape.equals("square"));
            if (!shapeOk) return -1;
            score += prodShape.equals(d.effectiveShape()) ? 35.0 : 24.0;
        }

        // 2. Cek Warna
        if (!d.effectiveColor().isBlank()) {
            Set<String> families = resolveColorFamilies(p);
            String rawColor = lower(p.getFrameColor());
            boolean colorOk = families.contains(d.effectiveColor()) || rawColor.contains(d.effectiveColor());
            if (!colorOk) return -1;
            score += rawColor.contains(d.effectiveColor()) ? 32.0 : 28.0;
        }

        // 3. Cek Jenis Kelamin
        if (!d.effectiveGender().isBlank()) {
            String prodGender = resolveGender(p);
            boolean accessory = isAccessory(p);
            boolean allowAccessory = "aksesoris".equals(d.effectiveUsage()) || "aksesoris".equals(d.effectiveShape());
            if (d.effectiveGender().equals("pria")) {
                if (prodGender.equals("pria")) {
                    score += 36.0;
                } else if (prodGender.equals("unisex") && (!accessory || allowAccessory)) {
                    score += 22.0;
                } else {
                    return -1;
                }
            } else if (d.effectiveGender().equals("wanita")) {
                if (prodGender.equals("wanita")) {
                    score += 36.0;
                } else if (prodGender.equals("unisex") && (!accessory || allowAccessory)) {
                    score += 22.0;
                } else {
                    return -1;
                }
            } else if (d.effectiveGender().equals("unisex")) {
                if (prodGender.equals("unisex") && (!accessory || allowAccessory)) {
                    score += 34.0;
                } else {
                    return -1;
                }
            }
        }

        // 4. Cek Jenis Penggunaan
        if (!d.effectiveUsage().isBlank()) {
            Set<String> usages = resolveUsageTags(p);
            if (!usages.contains(d.effectiveUsage())) return -1;
            // Beri nilai ekstra bila penggunaan tersebut adalah kategori utama produk
            score += resolvePrimaryUsageLabel(p).toLowerCase(Locale.ROOT).contains(d.effectiveUsage()) ? 34.0 : 28.0;
        }

        // 5. Cek Nama / SKU / Material / Deskripsi untuk token tersisa
        if (!d.nameTokens().isEmpty()) {
            String name = lower(p.getName());
            String sku = lower(p.getSku());
            String material = lower(p.getFrameMaterial());
            String desc = lower(p.getDescription());
            String lens = lower(p.getLensType());
            String color = lower(p.getFrameColor());
            String shape = lower(p.getFrameShape());
            String cat = lower(p.getCategoryName());

            for (String token : d.nameTokens()) {
                double tokenScore = 0;
                if (name.equals(token) || sku.equals(token)) {
                    tokenScore = 60.0;
                } else if (name.startsWith(token)) {
                    tokenScore = 46.0;
                } else if (name.contains(token) || sku.contains(token)) {
                    tokenScore = 38.0;
                } else if (material.contains(token) || lens.contains(token) || color.contains(token) || shape.contains(token) || cat.contains(token)) {
                    tokenScore = 26.0;
                } else if (desc.contains(token)) {
                    tokenScore = 18.0;
                } else {
                    return -1;
                }
                score += tokenScore;
            }
        }

        // Boost kecil jika frasa "kacamata hitam" dicari dan produknya juga berwarna hitam
        if (lower(raw.query()).contains("kacamata hitam") && resolveColorFamilies(p).contains("hitam")) {
            score += 12.0;
        }
        if (p.isFeatured()) score += 3.0;
        if (p.getStockQuantity() > 0) score += 2.0;

        return score > 0 ? score : 1.0;
    }

    private List<RecommendedProduct> buildRecommendations(
            List<Product> allProducts,
            List<Product> matchedProducts,
            Set<Long> matchedIds,
            SearchCriteria raw,
            DetectedCriteria d,
            int limit
    ) {
        // Kumpulkan profil atribut dari produk yang cocok (untuk content-based similarity)
        Set<String> refShapes = new LinkedHashSet<>();
        Set<String> refColors = new LinkedHashSet<>();
        Set<String> refGenders = new LinkedHashSet<>();
        Set<String> refUsages = new LinkedHashSet<>();
        Set<String> refMaterials = new LinkedHashSet<>();
        double avgPrice = 0;
        int priceCount = 0;

        for (Product mp : matchedProducts) {
            String sh = normalizeShapeValue(mp.getFrameShape());
            if (!sh.isBlank() && !sh.equals("aksesoris")) refShapes.add(sh);
            refColors.addAll(resolveColorFamilies(mp));
            refGenders.add(resolveGender(mp));
            refUsages.addAll(resolveUsageTags(mp));
            if (mp.getFrameMaterial() != null) {
                for (String part : lower(mp.getFrameMaterial()).split("[\\s&,/]+")) {
                    if (part.length() >= 4) refMaterials.add(part);
                }
            }
            if (mp.getPrice() != null && mp.getPrice().compareTo(BigDecimal.ZERO) > 0) {
                avgPrice += mp.getPrice().doubleValue();
                priceCount++;
            }
        }
        if (priceCount > 0) avgPrice /= priceCount;

        boolean searchingForAccessories = "aksesoris".equals(d.effectiveUsage()) || "aksesoris".equals(d.effectiveShape());
        List<RecommendedProduct> candidates = new ArrayList<>();

        for (Product candidate : allProducts) {
            if (matchedIds.contains(candidate.getId())) continue;

            double score = 0.0;
            List<String> factors = new ArrayList<>();
            List<String> reasons = new ArrayList<>();

            String candShape = normalizeShapeValue(candidate.getFrameShape());
            Set<String> candColors = resolveColorFamilies(candidate);
            String candGender = resolveGender(candidate);
            Set<String> candUsages = resolveUsageTags(candidate);
            boolean candAccessory = isAccessory(candidate);

            // A. Skor terhadap kriteria pencarian eksplisit / terdeteksi
            if (!d.effectiveShape().isBlank()) {
                if (candShape.equals(d.effectiveShape())) {
                    score += 32.0;
                    factors.add("Bentuk " + candidate.getFrameShape());
                    reasons.add("memiliki bentuk frame " + candidate.getFrameShape() + " sesuai pencarianmu");
                } else if (RELATED_SHAPES.getOrDefault(d.effectiveShape(), Set.of()).contains(candShape)) {
                    score += 18.0;
                    factors.add("Siluet mirip (" + candidate.getFrameShape() + ")");
                    reasons.add("siluet " + candidate.getFrameShape() + " senada dengan bentuk " + formatShapeLabel(d.effectiveShape()));
                }
            }

            if (!d.effectiveColor().isBlank()) {
                if (candColors.contains(d.effectiveColor())) {
                    score += 30.0;
                    factors.add("Warna " + candidate.getFrameColor());
                    reasons.add("hadir dalam nuansa warna " + candidate.getFrameColor() + " yang kamu cari");
                } else {
                    Set<String> relatedCols = RELATED_COLORS.getOrDefault(d.effectiveColor(), Set.of());
                    boolean hasRelated = candColors.stream().anyMatch(relatedCols::contains);
                    if (hasRelated) {
                        score += 15.0;
                        factors.add("Nuansa " + candidate.getFrameColor());
                        reasons.add("tone warna " + candidate.getFrameColor() + " serasi dengan preferensi warna " + formatColorLabel(d.effectiveColor()));
                    }
                }
            }

            if (!d.effectiveGender().isBlank()) {
                if (candGender.equals(d.effectiveGender())) {
                    score += 28.0;
                    factors.add("Koleksi " + formatGenderLabel(candGender));
                    reasons.add("dirancang khusus untuk koleksi " + formatGenderLabel(candGender));
                } else if (candGender.equals("unisex") && !candAccessory) {
                    score += 16.0;
                    factors.add("Unisex (Cocok Semua)");
                    reasons.add("desain Unisex yang cocok untuk " + formatGenderLabel(d.effectiveGender()));
                }
            }

            if (!d.effectiveUsage().isBlank()) {
                if (candUsages.contains(d.effectiveUsage())) {
                    score += 30.0;
                    factors.add(formatUsageLabel(d.effectiveUsage()));
                    reasons.add("mendukung kebutuhan " + formatUsageLabel(d.effectiveUsage()));
                } else if (d.effectiveUsage().equals("antiradiasi") && candUsages.contains("harian")) {
                    score += 14.0;
                    factors.add("Nyaman Harian / Layar");
                    reasons.add("lensa " + candidate.getLensType() + " nyaman untuk aktivitas kerja harian");
                } else if (d.effectiveUsage().equals("outdoor") && candUsages.contains("fashion")) {
                    score += 14.0;
                    factors.add("Gaya Fashion Outdoor");
                    reasons.add("desain statement yang cocok untuk gaya luar ruang");
                }
            }

            // Cek kemiripan parsial kata kunci nama/material/deskripsi
            if (!d.nameTokens().isEmpty()) {
                String haystack = lower(candidate.getName()) + " " + lower(candidate.getDescription()) + " "
                        + lower(candidate.getFrameMaterial()) + " " + lower(candidate.getLensType()) + " "
                        + lower(candidate.getFrameColor()) + " " + lower(candidate.getFrameShape());
                for (String tok : d.nameTokens()) {
                    if (haystack.contains(tok)) {
                        score += 22.0;
                        factors.add("Cocok \"" + tok + "\"");
                        reasons.add("relevan dengan kata kunci \"" + tok + "\"");
                    } else if (tok.length() >= 4 && haystack.contains(tok.substring(0, 4))) {
                        score += 10.0;
                    }
                }
            }

            // B. Skor kemiripan konten terhadap hasil pencarian yang sudah ditemukan
            if (!matchedProducts.isEmpty()) {
                if (!candShape.isBlank() && refShapes.contains(candShape) && d.effectiveShape().isBlank()) {
                    score += 22.0;
                    factors.add("Bentuk " + candidate.getFrameShape());
                    reasons.add("bentuk " + candidate.getFrameShape() + " sama dengan hasil pencarianmu");
                } else if (!candShape.isBlank() && d.effectiveShape().isBlank()) {
                    boolean similarShape = refShapes.stream()
                            .anyMatch(rs -> RELATED_SHAPES.getOrDefault(rs, Set.of()).contains(candShape));
                    if (similarShape) {
                        score += 12.0;
                        factors.add("Siluet " + candidate.getFrameShape());
                    }
                }

                if (d.effectiveColor().isBlank()) {
                    boolean sameColor = candColors.stream().anyMatch(refColors::contains);
                    if (sameColor) {
                        score += 20.0;
                        factors.add("Warna " + candidate.getFrameColor());
                        reasons.add("warna " + candidate.getFrameColor() + " senada dengan produk yang dicari");
                    }
                }

                if (d.effectiveUsage().isBlank()) {
                    Optional<String> sharedUsage = candUsages.stream().filter(refUsages::contains).findFirst();
                    if (sharedUsage.isPresent()) {
                        score += 18.0;
                        factors.add(formatUsageLabel(sharedUsage.get()));
                        reasons.add("cocok untuk penggunaan " + formatUsageLabel(sharedUsage.get()));
                    }
                }

                if (d.effectiveGender().isBlank() && refGenders.contains(candGender) && !candAccessory) {
                    score += 12.0;
                    factors.add(formatGenderLabel(candGender));
                }

                if (candidate.getFrameMaterial() != null) {
                    String matLower = lower(candidate.getFrameMaterial());
                    boolean sameMat = refMaterials.stream().anyMatch(matLower::contains);
                    if (sameMat) {
                        score += 10.0;
                        factors.add(candidate.getFrameMaterial());
                    }
                }

                if (avgPrice > 0 && candidate.getPrice() != null && !candAccessory) {
                    double diffRatio = Math.abs(candidate.getPrice().doubleValue() - avgPrice) / avgPrice;
                    if (diffRatio <= 0.22) {
                        score += 8.0;
                    }
                }

                // Aksesoris pelengkap jika warna serasi dengan produk kacamata yang ditemukan
                if (candAccessory && !searchingForAccessories) {
                    boolean colorMatchAcc = candColors.stream().anyMatch(refColors::contains)
                            || (!d.effectiveColor().isBlank() && candColors.contains(d.effectiveColor()));
                    if (colorMatchAcc) {
                        score = Math.max(score, 26.0);
                        factors.add("Pelengkap Serasi");
                        reasons.add("aksesoris pelengkap dengan warna " + candidate.getFrameColor() + " yang serasi");
                    } else {
                        // Jangan mendominasi rekomendasi kacamata dengan aksesoris acak
                        score *= 0.45;
                    }
                }
            } else if (candAccessory && !searchingForAccessories) {
                score *= 0.4;
            }

            // Bonus ketersediaan stok & produk unggulan
            if (candidate.getStockQuantity() > 0) score += 6.0;
            if (candidate.isFeatured()) score += 5.0;

            int matchPct = computeDisplayPercent(score, matchedProducts.isEmpty());
            String badge = resolveHeadlineBadge(matchPct, matchedProducts.isEmpty(), candAccessory);

            // Dedup factors (max 3 pills)
            List<String> cleanFactors = factors.stream().distinct().limit(3).toList();
            if (cleanFactors.isEmpty()) {
                cleanFactors = List.of(
                        candidate.getFrameShape() != null ? candidate.getFrameShape() : "Eyewear",
                        resolveGenderLabel(candidate),
                        resolvePrimaryUsageLabel(candidate)
                );
            }

            String reasonText;
            if (!reasons.isEmpty()) {
                List<String> uniqueReasons = reasons.stream().distinct().limit(2).toList();
                reasonText = "Direkomendasikan karena " + String.join(" serta ", uniqueReasons) + ".";
            } else {
                reasonText = "Koleksi unggulan Lensa.in dengan frame " + safe(candidate.getFrameShape(), "modern")
                        + " warna " + safe(candidate.getFrameColor(), "klasik")
                        + " dan lensa " + safe(candidate.getLensType(), "optik premium") + ".";
            }

            candidates.add(new RecommendedProduct(candidate, matchPct, badge, cleanFactors, reasonText));
        }

        candidates.sort((a, b) -> {
            int pctCmp = Integer.compare(b.matchPercent(), a.matchPercent());
            if (pctCmp != 0) return pctCmp;
            int featCmp = Boolean.compare(b.product().isFeatured(), a.product().isFeatured());
            if (featCmp != 0) return featCmp;
            return Integer.compare(b.product().getStockQuantity(), a.product().getStockQuantity());
        });

        return candidates.stream().limit(limit).toList();
    }

    private int computeDisplayPercent(double rawScore, boolean exactEmpty) {
        if (rawScore <= 12.0) return exactEmpty ? 64 : 68;
        int pct = (int) Math.round(58.0 + Math.min(rawScore, 90.0) * 0.44);
        return Math.max(60, Math.min(98, pct));
    }

    private String resolveHeadlineBadge(int pct, boolean exactEmpty, boolean isAccessory) {
        if (isAccessory) return "Pelengkap Serasi";
        if (exactEmpty) {
            return pct >= 82 ? "Alternatif Terdekat" : "Rekomendasi Serupa";
        }
        if (pct >= 88) return "Sangat Cocok";
        if (pct >= 78) return "Rekomendasi Serupa";
        return "Pilihan Alternatif";
    }

    private static String safe(String val, String fallback) {
        return (val == null || val.isBlank()) ? fallback : val.trim();
    }
}
