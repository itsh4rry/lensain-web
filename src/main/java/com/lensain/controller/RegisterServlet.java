
package com.lensain.controller;

import com.lensain.dao.UserDAO;
import com.lensain.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Locale;

@WebServlet(name = "RegisterServlet", urlPatterns = {"/register"})
public class RegisterServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("/register.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword =
                request.getParameter("confirmPassword");

        if (isBlank(fullName) || isBlank(email)
                || isBlank(phone) || isBlank(password)
                || isBlank(confirmPassword)) {

            showError(request, response,
                    "Semua kolom wajib diisi.");
            return;
        }

        fullName = fullName.trim();
        email = email.trim().toLowerCase(Locale.ROOT);
        phone = phone.trim();

        if (fullName.length() > 120
                || email.length() > 190
                || phone.length() > 30) {

            showError(request, response,
                    "Panjang data melebihi batas.");
            return;
        }

        if (!email.matches(
                "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {

            showError(request, response,
                    "Format email tidak valid.");
            return;
        }

        if (password.length() < 8 || password.length() > 72) {
            showError(request, response,
                    "Password harus terdiri dari 8 sampai 72 karakter.");
            return;
        }

        if (!password.equals(confirmPassword)) {
            showError(request, response,
                    "Konfirmasi password tidak cocok.");
            return;
        }

        try {

            // Periksa apakah email sudah digunakan
            if (userDAO.findByEmail(email) != null) {
                showError(request, response,
                        "Email sudah terdaftar.");
                return;
            }

            // Hash password menggunakan BCrypt
            String passwordHash = BCrypt.hashpw(
                    password,
                    BCrypt.gensalt(12)
            );

            // Siapkan data pengguna
            User user = new User();
            user.setFullName(fullName);
            user.setEmail(email);
            user.setPhone(phone);
            user.setRole("CUSTOMER");
            user.setActive(true);

            // Simpan ke database
            boolean success = userDAO.createUser(
                    user,
                    passwordHash
            );

            if (success) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/login?registered=success"
                );
                return;
            }

            showError(request, response,
                    "Pendaftaran gagal. Silakan coba kembali.");

        } catch (SQLException e) {

            getServletContext().log(
                    "ERROR REGISTER LENSA.IN", e
            );

            showError(request, response,
                    "Terjadi kesalahan database. Silakan coba kembali.");

        } catch (RuntimeException e) {

            getServletContext().log(
                    "ERROR REGISTER LENSA.IN", e
            );

            showError(request, response,
                    "Terjadi kesalahan sistem. Silakan coba kembali.");
        }
    }

    private void showError(
            HttpServletRequest request,
            HttpServletResponse response,
            String message)
            throws ServletException, IOException {

        request.setAttribute("errorMessage", message);

        request.getRequestDispatcher("/register.jsp")
               .forward(request, response);
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
