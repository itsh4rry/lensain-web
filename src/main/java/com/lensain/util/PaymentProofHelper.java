package com.lensain.util;

import jakarta.servlet.ServletContext;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.UUID;

public final class PaymentProofHelper {

    public static final long MAX_FILE_SIZE_BYTES = 5L * 1024 * 1024;
    private static final String RELATIVE_PREFIX = "uploads/payment-proofs/";
    private static final String SAFE_PATH_REGEX = "uploads/payment-proofs/[a-f0-9-]+\\.(png|jpg|webp)";

    private static volatile boolean schemaEnsured = false;

    private PaymentProofHelper() {
    }

    public static void ensurePaymentProofColumns(Connection conn) throws SQLException {
        if (schemaEnsured) {
            return;
        }
        synchronized (PaymentProofHelper.class) {
            if (schemaEnsured) {
                return;
            }
            boolean hasProofPath = columnExists(conn, "orders", "payment_proof_path");
            boolean hasUploadedAt = columnExists(conn, "orders", "payment_proof_uploaded_at");
            boolean widenPaymentStatus = needsPaymentStatusMigration(conn);

            try (Statement st = conn.createStatement()) {
                if (widenPaymentStatus) {
                    st.executeUpdate(
                            "ALTER TABLE orders MODIFY COLUMN payment_status VARCHAR(40) NOT NULL DEFAULT 'UNPAID'");
                }
                if (!hasProofPath) {
                    st.executeUpdate(
                            "ALTER TABLE orders ADD COLUMN payment_proof_path VARCHAR(500) NULL AFTER payment_status");
                }
                if (!hasUploadedAt) {
                    st.executeUpdate(
                            "ALTER TABLE orders ADD COLUMN payment_proof_uploaded_at TIMESTAMP NULL AFTER payment_proof_path");
                }
            }
            schemaEnsured = true;
        }
    }

    private static boolean needsPaymentStatusMigration(Connection conn) throws SQLException {
        String sql = """
                SELECT DATA_TYPE, CHARACTER_MAXIMUM_LENGTH
                FROM INFORMATION_SCHEMA.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME = 'orders'
                  AND COLUMN_NAME = 'payment_status'
                LIMIT 1
                """;
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (!rs.next()) {
                return false;
            }
            String dataType = rs.getString("DATA_TYPE");
            long maxLen = rs.getLong("CHARACTER_MAXIMUM_LENGTH");
            boolean isNullLen = rs.wasNull();
            return !"varchar".equalsIgnoreCase(dataType) || isNullLen || maxLen < 40;
        }
    }

    private static boolean columnExists(Connection conn, String tableName, String columnName) throws SQLException {
        String sql = """
                SELECT 1
                FROM INFORMATION_SCHEMA.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME = ?
                  AND COLUMN_NAME = ?
                LIMIT 1
                """;
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tableName);
            ps.setString(2, columnName);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public static String detectImageExtension(byte[] bytes) {
        if (bytes == null || bytes.length == 0) {
            throw new IllegalArgumentException("Pilih file bukti pembayaran terlebih dahulu.");
        }
        if (bytes.length > MAX_FILE_SIZE_BYTES) {
            throw new IllegalArgumentException("Ukuran file bukti pembayaran maksimal 5 MB.");
        }
        if (bytes.length >= 8
                && (bytes[0] & 0xFF) == 137 && bytes[1] == 80 && bytes[2] == 78 && bytes[3] == 71
                && bytes[4] == 13 && bytes[5] == 10 && bytes[6] == 26 && bytes[7] == 10) {
            return ".png";
        }
        if (bytes.length >= 3
                && (bytes[0] & 0xFF) == 255 && (bytes[1] & 0xFF) == 216 && (bytes[2] & 0xFF) == 255) {
            return ".jpg";
        }
        if (bytes.length >= 12
                && bytes[0] == 'R' && bytes[1] == 'I' && bytes[2] == 'F' && bytes[3] == 'F'
                && bytes[8] == 'W' && bytes[9] == 'E' && bytes[10] == 'B' && bytes[11] == 'P') {
            return ".webp";
        }
        throw new IllegalArgumentException("Format file tidak didukung. Unggah gambar PNG, JPG, atau WebP.");
    }

    public static boolean isSafeRelativePath(String relativePath) {
        return relativePath != null && relativePath.matches(SAFE_PATH_REGEX);
    }

    public static String contentTypeForPath(String relativePath) {
        if (relativePath == null) {
            return "application/octet-stream";
        }
        if (relativePath.endsWith(".png")) {
            return "image/png";
        }
        if (relativePath.endsWith(".jpg")) {
            return "image/jpeg";
        }
        if (relativePath.endsWith(".webp")) {
            return "image/webp";
        }
        return "application/octet-stream";
    }

    public static Path resolveStorageDirectory(ServletContext context) throws IOException {
        return UploadStorageHelper.resolveWritableSubdir(
                "payment-proofs",
                context,
                "/WEB-INF/uploads/payment-proofs"
        );
    }

    public static String saveProofFile(ServletContext context, byte[] bytes) throws IOException {
        String ext = detectImageExtension(bytes);
        Path dir = resolveStorageDirectory(context);
        String filename = UUID.randomUUID() + ext;
        Files.write(dir.resolve(filename), bytes);
        return RELATIVE_PREFIX + filename;
    }

    public static Path resolveProofFile(ServletContext context, String relativePath) throws IOException {
        if (!isSafeRelativePath(relativePath)) {
            return null;
        }
        String fileName = relativePath.substring(RELATIVE_PREFIX.length());

        // 1. Cek direktori penyimpanan persisten utama
        Path dir = resolveStorageDirectory(context).toAbsolutePath().normalize();
        Path file = dir.resolve(fileName).normalize();
        if (file.startsWith(dir) && Files.isRegularFile(file)) {
            return file;
        }

        // 2. Fallback ke lokasi legacy di dalam /WEB-INF/uploads/payment-proofs
        Path legacyDir = UploadStorageHelper.resolveLegacySubdir(context, "/WEB-INF/uploads/payment-proofs");
        if (legacyDir != null) {
            Path legacyFile = legacyDir.resolve(fileName).normalize();
            if (legacyFile.startsWith(legacyDir) && Files.isRegularFile(legacyFile)) {
                return legacyFile;
            }
        }

        return file.startsWith(dir) ? file : null;
    }

    public static void deleteProofFileQuietly(ServletContext context, String relativePath) {
        if (!isSafeRelativePath(relativePath)) {
            return;
        }
        String fileName = relativePath.substring(RELATIVE_PREFIX.length());
        try {
            Path dir = resolveStorageDirectory(context).toAbsolutePath().normalize();
            Path file = dir.resolve(fileName).normalize();
            if (file.startsWith(dir)) {
                Files.deleteIfExists(file);
            }
            Path legacyDir = UploadStorageHelper.resolveLegacySubdir(context, "/WEB-INF/uploads/payment-proofs");
            if (legacyDir != null) {
                Path legacyFile = legacyDir.resolve(fileName).normalize();
                if (legacyFile.startsWith(legacyDir)) {
                    Files.deleteIfExists(legacyFile);
                }
            }
        } catch (IOException e) {
            context.log("Gagal menghapus file bukti pembayaran sementara", e);
        }
    }
}
