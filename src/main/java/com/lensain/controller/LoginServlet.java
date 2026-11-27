
package com.lensain.controller;

import com.lensain.dao.UserDAO;
import com.lensain.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Locale;

@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Jika sudah login, arahkan ke halaman utama
        if (session != null
                && session.getAttribute("userId") != null) {

            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        if ("success".equals(request.getParameter("registered"))) {
            request.setAttribute(
                    "successMessage",
                    "Pendaftaran berhasil! Silakan masuk ke akun Anda."
            );
        }

        request.getRequestDispatcher("/login.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (isBlank(email) || isBlank(password)) {
            showError(request, response,
                    "Email dan password wajib diisi.");
            return;
        }

        email = email.trim().toLowerCase(Locale.ROOT);

        if (email.length() > 190 || password.length() > 72) {
            showError(request, response,
                    "Email atau password tidak valid.");
            return;
        }

        try {

            // Cari akun berdasarkan email
            User user = userDAO.findByEmail(email);

            if (user == null || !user.isActive()) {
                showError(request, response,
                        "Email atau password salah.");
                return;
            }

            // Ambil hash password dari database
            String passwordHash =
                    userDAO.findPasswordHashByEmail(email);

            if (passwordHash == null
                    || !BCrypt.checkpw(password, passwordHash)) {

                showError(request, response,
                        "Email atau password salah.");
                return;
            }

            // Perbarui session ID untuk keamanan
            HttpSession session = request.getSession(true);
            request.changeSessionId();

            // Simpan identitas pengguna ke session
            session.setAttribute("userId", user.getId());
            session.setAttribute("loggedInUser", user);
            session.setAttribute("userName", user.getFullName());
            session.setAttribute("userEmail", user.getEmail());
            session.setAttribute("userRole", user.getRole());

            // Arahkan ke halaman utama
            response.sendRedirect(request.getContextPath() + "/");

        } catch (SQLException e) {

            getServletContext().log("Login gagal.", e);

            showError(request, response,
                    "Terjadi kesalahan database. Silakan coba kembali.");
        }
    }

    private void showError(
            HttpServletRequest request,
            HttpServletResponse response,
            String message)
            throws ServletException, IOException {

        request.setAttribute("errorMessage", message);

        request.getRequestDispatcher("/login.jsp")
               .forward(request, response);
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
