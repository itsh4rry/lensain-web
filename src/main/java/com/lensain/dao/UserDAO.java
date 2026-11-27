
package com.lensain.dao;

import com.lensain.model.User;
import com.lensain.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class UserDAO {

    // 1. Mencari pengguna berdasarkan email
    public User findByEmail(String email) throws SQLException {

        String sql = """
            SELECT id, full_name, email, phone,
                   role, is_active
            FROM users
            WHERE LOWER(email) = LOWER(?)
            LIMIT 1
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email.trim());

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    User user = new User();

                    user.setId(rs.getLong("id"));
                    user.setFullName(rs.getString("full_name"));
                    user.setEmail(rs.getString("email"));
                    user.setPhone(rs.getString("phone"));
                    user.setRole(rs.getString("role"));
                    user.setActive(rs.getBoolean("is_active"));

                    return user;
                }
            }
        }

        return null;
    }

    // 2. Menyimpan pengguna baru
    public boolean createUser(User user, String passwordHash)
            throws SQLException {

        String sql = """
            INSERT INTO users
                (full_name, email, phone, password_hash)
            VALUES (?, ?, ?, ?)
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                 sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, user.getFullName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPhone());
            ps.setString(4, passwordHash);

            int affectedRows = ps.executeUpdate();

            if (affectedRows == 1) {

                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        user.setId(keys.getLong(1));
                    }
                }

                return true;
            }
        }

        return false;
    }

    // 3. Mengambil hash password berdasarkan email
    public String findPasswordHashByEmail(String email)
            throws SQLException {

        String sql = """
            SELECT password_hash
            FROM users
            WHERE LOWER(email) = LOWER(?)
              AND is_active = 1
            LIMIT 1
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email.trim());

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("password_hash");
                }
            }
        }

        return null;
    }

    // 4. Mengambil profil pengguna berdasarkan ID
    public User findById(long userId) throws SQLException {

        String sql = """
            SELECT id, full_name, email, phone,
                   role, is_active
            FROM users
            WHERE id = ?
            LIMIT 1
        """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setLong(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    User user = new User();

                    user.setId(rs.getLong("id"));
                    user.setFullName(rs.getString("full_name"));
                    user.setEmail(rs.getString("email"));
                    user.setPhone(rs.getString("phone"));
                    user.setRole(rs.getString("role"));
                    user.setActive(rs.getBoolean("is_active"));

                    return user;
                }
            }
        }

        return null;
    }
}
