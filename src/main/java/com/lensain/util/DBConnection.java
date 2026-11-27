
package com.lensain.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static String setting(String key, String fallback) {
        String value = System.getProperty("lensain." + key);
        if (value == null || value.isBlank()) value = System.getenv("LENSAIN_" + key.toUpperCase());
        return value == null || value.isBlank() ? fallback : value;
    }

    public static Connection getConnection()
            throws SQLException {

        try {
            // Memuat driver MySQL secara eksplisit
            Class.forName("com.mysql.cj.jdbc.Driver");

        } catch (ClassNotFoundException e) {
            throw new SQLException(
                "MySQL Connector tidak ditemukan di aplikasi!", e
            );
        }

        String url = setting("db_url", "jdbc:mysql://127.0.0.1:3306/lensa_in_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Jakarta");
        return DriverManager.getConnection(url, setting("db_user", "root"), setting("db_password", ""));
    }
}
