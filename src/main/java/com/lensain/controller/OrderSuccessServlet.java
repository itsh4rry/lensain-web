package com.lensain.controller;

import com.lensain.util.DBConnection;
import com.lensain.util.PaymentProofHelper;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/order-success")
public class OrderSuccessServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null) {
            response.sendRedirect(
                request.getContextPath() + "/products"
            );
            return;
        }

        String orderNumber =
            (String) session.getAttribute("lastOrderNumber");

        if (orderNumber == null || orderNumber.isBlank()) {
            response.sendRedirect(
                request.getContextPath() + "/products"
            );
            return;
        }

        if (session.getAttribute("userId") instanceof Number userNum) {
            long userId = userNum.longValue();
            try (Connection conn = DBConnection.getConnection()) {
                PaymentProofHelper.ensurePaymentProofColumns(conn);
                String sql = """
                        SELECT id, order_number, payment_method, grand_total,
                               order_status, payment_status, payment_proof_path,
                               payment_proof_uploaded_at
                        FROM orders
                        WHERE order_number = ? AND user_id = ?
                        LIMIT 1
                        """;
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setString(1, orderNumber);
                    ps.setLong(2, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            Map<String, Object> orderSummary = new HashMap<>();
                            orderSummary.put("id", rs.getLong("id"));
                            orderSummary.put("order_number", rs.getString("order_number"));
                            orderSummary.put("payment_method", rs.getString("payment_method"));
                            orderSummary.put("grand_total", rs.getBigDecimal("grand_total"));
                            orderSummary.put("order_status", rs.getString("order_status"));
                            orderSummary.put("payment_status", rs.getString("payment_status"));
                            orderSummary.put("payment_proof_path", rs.getString("payment_proof_path"));
                            orderSummary.put("payment_proof_uploaded_at", rs.getObject("payment_proof_uploaded_at"));
                            request.setAttribute("orderSummary", orderSummary);
                        }
                    }
                }
            } catch (SQLException e) {
                getServletContext().log("Gagal memuat ringkasan pesanan di order-success", e);
            }
        }

        request.setAttribute("orderNumber", orderNumber);

        request.getRequestDispatcher(
            "/WEB-INF/views/order-success.jsp"
        ).forward(request, response);
    }
}
