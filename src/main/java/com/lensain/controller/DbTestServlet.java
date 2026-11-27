package com.lensain.controller;

import com.lensain.util.DBConnection;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;

@WebServlet("/db-test")
public class DbTestServlet extends HttpServlet {

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("userRole"))) {
            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Akses khusus administrator."
            );
            return;
        }

        response.setContentType("text/plain;charset=UTF-8");

        try (Connection conn = DBConnection.getConnection()) {
            response.getWriter().println(
                "Koneksi database Lensa.in berhasil!"
            );
            response.getWriter().println(
                "Database: " + conn.getCatalog()
            );

        } catch (SQLException e) {
            getServletContext().log("Database connection error", e);
            response.setStatus(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR
            );
            response.getWriter().println(
                "Koneksi database gagal. Periksa konfigurasi server."
            );
        }
    }
}
