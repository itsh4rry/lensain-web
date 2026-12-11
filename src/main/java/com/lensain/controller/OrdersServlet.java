package com.lensain.controller;

import com.lensain.util.DBConnection;
import com.lensain.util.PaymentProofHelper;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/orders")
public class OrdersServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        long userId = ((Number) s.getAttribute("userId")).longValue();
        List<Map<String, Object>> rows = new ArrayList<>();
        Map<Long, List<Map<String, Object>>> orderItems = new HashMap<>();

        String orderSql = """
            SELECT id, order_number, recipient_name, recipient_phone,
                   shipping_address, shipping_method, payment_method,
                   subtotal, shipping_cost, grand_total,
                   order_status, payment_status, payment_proof_path,
                   payment_proof_uploaded_at, customer_note, created_at
            FROM orders
            WHERE user_id = ?
            ORDER BY created_at DESC
            """;

        String itemsSql = """
            SELECT oi.order_id, oi.product_id, oi.product_name,
                   oi.sku_snapshot, oi.variant_snapshot,
                   oi.unit_price, oi.quantity, oi.line_total
            FROM order_items oi
            JOIN orders o ON o.id = oi.order_id
            WHERE o.user_id = ?
            ORDER BY oi.id ASC
            """;

        try (Connection c = DBConnection.getConnection()) {
            PaymentProofHelper.ensurePaymentProofColumns(c);
            try (PreparedStatement p = c.prepareStatement(orderSql)) {
                p.setLong(1, userId);
                try (ResultSet r = p.executeQuery()) {
                    while (r.next()) {
                        Map<String, Object> m = new HashMap<>();
                        for (String k : List.of(
                                "id", "order_number", "recipient_name", "recipient_phone",
                                "shipping_address", "shipping_method", "payment_method",
                                "subtotal", "shipping_cost", "grand_total",
                                "order_status", "payment_status", "payment_proof_path",
                                "payment_proof_uploaded_at", "customer_note", "created_at")) {
                            m.put(k, r.getObject(k));
                        }
                        rows.add(m);
                    }
                }
            }

            try (PreparedStatement p = c.prepareStatement(itemsSql)) {
                p.setLong(1, userId);
                try (ResultSet r = p.executeQuery()) {
                    while (r.next()) {
                        long orderId = r.getLong("order_id");
                        Map<String, Object> item = new HashMap<>();
                        for (String k : List.of(
                                "product_id", "product_name", "sku_snapshot",
                                "variant_snapshot", "unit_price", "quantity", "line_total")) {
                            item.put(k, r.getObject(k));
                        }
                        orderItems.computeIfAbsent(orderId, id -> new ArrayList<>()).add(item);
                    }
                }
            }
        } catch (SQLException e) {
            getServletContext().log("Gagal memuat riwayat pesanan", e);
            resp.sendError(500, "Riwayat pesanan tidak dapat dimuat.");
            return;
        }

        req.setAttribute("orders", rows);
        req.setAttribute("orderItems", orderItems);
        req.getRequestDispatcher("/WEB-INF/views/orders.jsp").forward(req, resp);
    }
}
