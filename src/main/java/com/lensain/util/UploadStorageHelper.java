package com.lensain.util;

import jakarta.servlet.ServletContext;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Locale;

/**
 * Mengelola lokasi penyimpanan file upload (foto produk & bukti pembayaran)
 * secara persisten di luar direktori deployment WAR agar tidak hilang saat redeploy.
 */
public final class UploadStorageHelper {

    private static final String SAFE_IMAGE_FILENAME_REGEX = "[A-Za-z0-9._-]+\\.(png|jpg|jpeg|webp)";

    private UploadStorageHelper() {
    }

    public static Path resolvePersistentBaseDir() {
        String configured = System.getProperty("lensain.upload_dir");
        if (configured == null || configured.isBlank()) {
            configured = System.getenv("LENSAIN_UPLOAD_DIR");
        }
        if (configured != null && !configured.isBlank()) {
            return Paths.get(configured.trim()).toAbsolutePath().normalize();
        }
        String userHome = System.getProperty("user.home");
        if (userHome != null && !userHome.isBlank()) {
            return Paths.get(userHome, ".lensain-data", "uploads").toAbsolutePath().normalize();
        }
        return Paths.get(System.getProperty("java.io.tmpdir"), "lensain-uploads").toAbsolutePath().normalize();
    }

    public static Path resolvePersistentSubdir(String subdir) {
        return resolvePersistentBaseDir().resolve(subdir).toAbsolutePath().normalize();
    }

    public static Path resolveWritableSubdir(
            String subdir,
            ServletContext context,
            String legacyWebappPath
    ) throws IOException {
        Path persistentDir = resolvePersistentSubdir(subdir);
        try {
            Files.createDirectories(persistentDir);
            if (Files.isWritable(persistentDir)) {
                return persistentDir;
            }
        } catch (IOException | SecurityException ignored) {
            // Fallback ke direktori webapp atau tmpdir jika direktori persisten tidak dapat ditulis
        }

        if (context != null && legacyWebappPath != null) {
            String realPath = context.getRealPath(legacyWebappPath);
            if (realPath != null && !realPath.isBlank()) {
                Path legacyDir = Paths.get(realPath).toAbsolutePath().normalize();
                Files.createDirectories(legacyDir);
                return legacyDir;
            }
        }

        Path fallbackDir = Paths.get(System.getProperty("java.io.tmpdir"), "lensain-uploads", subdir)
                .toAbsolutePath().normalize();
        Files.createDirectories(fallbackDir);
        return fallbackDir;
    }

    public static Path resolveLegacySubdir(ServletContext context, String legacyWebappPath) {
        if (context == null || legacyWebappPath == null) {
            return null;
        }
        String realPath = context.getRealPath(legacyWebappPath);
        if (realPath == null || realPath.isBlank()) {
            return null;
        }
        return Paths.get(realPath).toAbsolutePath().normalize();
    }

    public static boolean isSafeImageFilename(String filename) {
        if (filename == null || filename.isBlank()) {
            return false;
        }
        if (filename.contains("/") || filename.contains("\\") || filename.contains("..")) {
            return false;
        }
        return filename.toLowerCase(Locale.ROOT).matches(SAFE_IMAGE_FILENAME_REGEX);
    }

    public static String contentTypeForFilename(String filename) {
        if (filename == null) {
            return "application/octet-stream";
        }
        String lower = filename.toLowerCase(Locale.ROOT);
        if (lower.endsWith(".png")) {
            return "image/png";
        }
        if (lower.endsWith(".jpg") || lower.endsWith(".jpeg")) {
            return "image/jpeg";
        }
        if (lower.endsWith(".webp")) {
            return "image/webp";
        }
        return "application/octet-stream";
    }
}
