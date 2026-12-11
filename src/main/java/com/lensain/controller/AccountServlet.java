
package com.lensain.controller;

import com.lensain.dao.UserDAO;
import com.lensain.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet(name = "AccountServlet", urlPatterns = {"/account"})
public class AccountServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Periksa apakah pengguna sudah login
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(
                request.getContextPath() + "/login"
            );
            return;
        }

        try {
            long userId = ((Number) session.getAttribute("userId"))
                    .longValue();

            // Ambil data pengguna dari database
            User user = userDAO.findById(userId);

            if (user == null || !user.isActive()) {
                session.invalidate();

                response.sendRedirect(
                    request.getContextPath() + "/login"
                );
                return;
            }

            // Kirim data pengguna ke halaman JSP
            request.setAttribute("user", user);

            request.getRequestDispatcher("/WEB-INF/views/account.jsp")
                    .forward(request, response);

        } catch (SQLException | ClassCastException e) {

            getServletContext().log(
                "Gagal membuka halaman akun Lensa.in.",
                e
            );

            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Terjadi kesalahan saat mengambil data akun."
            );
        }
    }
}
