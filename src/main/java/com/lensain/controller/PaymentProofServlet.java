package com.lensain.controller;

import com.lensain.util.DBConnection;
import com.lensain.util.PaymentProofHelper;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

@WebServlet("/payment-proof")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
public class PaymentProofServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Silakan masuk untuk melihat bukti pembayaran.");
            return;
        }

        long sessionUserId;
        try {
            sessionUserId = ((Number) session.getAttribute("userId")).longValue();
        } catch (ClassCastException e) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Sesi pengguna tidak valid.");
            return;
        }
        boolean isAdmin = "ADMIN".equals(session.getAttribute("userRole"));

        long orderId;
        try {
            orderId = Long.parseLong(value(req, "orderId"));
            if (orderId < 1) {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "ID pesanan tidak valid.");
                return;
            }
        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "ID pesanan tidak valid.");
            return;
        }

        String proofPath = null;
        long ownerUserId = -1;

        try (Connection conn = DBConnection.getConnection()) {
            PaymentProofHelper.ensurePaymentProofColumns(conn);
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT user_id, payment_proof_path FROM orders WHERE id = ? LIMIT 1")) {
                ps.setLong(1, orderId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Pesanan tidak ditemukan.");
                        return;
                    }
                    ownerUserId = rs.getLong("user_id");
                    proofPath = rs.getString("payment_proof_path");
                }
            }
        } catch (SQLException e) {
            getServletContext().log("Gagal mengambil data bukti pembayaran", e);
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Gagal memuat bukti pembayaran.");
            return;
        }

        if (!isAdmin && ownerUserId != sessionUserId) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Anda tidak memiliki akses ke bukti pembayaran ini.");
            return;
        }

        if (!PaymentProofHelper.isSafeRelativePath(proofPath)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Bukti pembayaran belum tersedia.");
            return;
        }

        Path file = PaymentProofHelper.resolveProofFile(getServletContext(), proofPath);
        if (file == null || !Files.isRegularFile(file)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "File bukti pembayaran tidak ditemukan.");
            return;
        }

        resp.setContentType(PaymentProofHelper.contentTypeForPath(proofPath));
        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setHeader("Cache-Control", "private, max-age=300");
        resp.setContentLengthLong(Files.size(file));
        Files.copy(file, resp.getOutputStream());
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        long userId;
        try {
            userId = ((Number) session.getAttribute("userId")).longValue();
        } catch (ClassCastException e) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String redirectTarget = "order-success".equals(value(req, "redirectTo"))
                ? req.getContextPath() + "/order-success"
                : req.getContextPath() + "/orders";

        String newlySavedPath = null;
        try {
            long orderId;
            try {
                orderId = Long.parseLong(value(req, "orderId"));
                if (orderId < 1) {
                    throw new IllegalArgumentException("Pesanan tidak valid.");
                }
            } catch (NumberFormatException e) {
                throw new IllegalArgumentException("Pesanan tidak valid.");
            }

            Part proofPart = req.getPart("proofFile");
            if (proofPart == null || proofPart.getSize() == 0) {
                throw new IllegalArgumentException("Pilih file foto bukti transfer terlebih dahulu.");
            }
            if (proofPart.getSize() > PaymentProofHelper.MAX_FILE_SIZE_BYTES) {
                throw new IllegalArgumentException("Ukuran file bukti pembayaran maksimal 5 MB.");
            }

            byte[] bytes;
            try (InputStream in = proofPart.getInputStream()) {
                bytes = in.readAllBytes();
            }
            PaymentProofHelper.detectImageExtension(bytes);

            String oldProofPath = null;
            String orderNumber = "";

            try (Connection conn = DBConnection.getConnection()) {
                PaymentProofHelper.ensurePaymentProofColumns(conn);

                String selectSql = """
                        SELECT order_number, payment_method, order_status, payment_status, payment_proof_path
                        FROM orders
                        WHERE id = ? AND user_id = ?
                        LIMIT 1
                        """;
                try (PreparedStatement ps = conn.prepareStatement(selectSql)) {
                    ps.setLong(1, orderId);
                    ps.setLong(2, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalArgumentException("Pesanan tidak ditemukan pada akun Anda.");
                        }
                        orderNumber = rs.getString("order_number");
                        String paymentMethod = rs.getString("payment_method");
                        String orderStatus = rs.getString("order_status");
                        String paymentStatus = rs.getString("payment_status");
                        oldProofPath = rs.getString("payment_proof_path");

                        if (!"TRANSFER_BANK".equals(paymentMethod)) {
                            throw new IllegalArgumentException("Upload bukti pembayaran hanya berlaku untuk metode Transfer Bank.");
                        }
                        if ("CANCELLED".equals(orderStatus) || "COMPLETED".equals(orderStatus)) {
                            throw new IllegalArgumentException("Pesanan ini sudah tidak dapat menerima bukti pembayaran.");
                        }
                        if ("PAID".equals(paymentStatus) || "REFUNDED".equals(paymentStatus)) {
                            throw new IllegalArgumentException("Pembayaran untuk pesanan ini sudah terverifikasi.");
                        }
                    }
                }

                newlySavedPath = PaymentProofHelper.saveProofFile(getServletContext(), bytes);

                String updateSql = """
                        UPDATE orders
                        SET payment_proof_path = ?,
                            payment_proof_uploaded_at = CURRENT_TIMESTAMP,
                            payment_status = 'WAITING_VERIFICATION'
                        WHERE id = ? AND user_id = ?
                        """;
                try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                    ps.setString(1, newlySavedPath);
                    ps.setLong(2, orderId);
                    ps.setLong(3, userId);
                    if (ps.executeUpdate() != 1) {
                        throw new SQLException("Gagal memperbarui bukti pembayaran pada pesanan.");
                    }
                }
            }

            if (oldProofPath != null && !oldProofPath.equals(newlySavedPath)) {
                PaymentProofHelper.deleteProofFileQuietly(getServletContext(), oldProofPath);
            }
            newlySavedPath = null;
            session.setAttribute("paymentProofSuccess",
                    "Bukti pembayaran untuk pesanan " + orderNumber + " berhasil diunggah. Menunggu verifikasi admin.");

        } catch (IllegalArgumentException e) {
            PaymentProofHelper.deleteProofFileQuietly(getServletContext(), newlySavedPath);
            session.setAttribute("paymentProofError", e.getMessage());
        } catch (IllegalStateException e) {
            PaymentProofHelper.deleteProofFileQuietly(getServletContext(), newlySavedPath);
            session.setAttribute("paymentProofError", "Ukuran file bukti pembayaran maksimal 5 MB.");
        } catch (SQLException | IOException e) {
            PaymentProofHelper.deleteProofFileQuietly(getServletContext(), newlySavedPath);
            getServletContext().log("Gagal menyimpan bukti pembayaran", e);
            session.setAttribute("paymentProofError", "Terjadi gangguan saat menyimpan bukti pembayaran. Silakan coba lagi.");
        }

        resp.sendRedirect(redirectTarget);
    }

    private String value(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v == null ? "" : v.trim();
    }
}
