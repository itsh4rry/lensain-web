package com.lensain.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.sql.Connection;
import java.sql.SQLException;

public class DBConnection {

    private static volatile HikariDataSource dataSource;
    private static volatile String activePoolSignature;

    private static String setting(String key, String fallback) {
        String value = System.getProperty("lensain." + key);
        if (value == null || value.isBlank()) {
            value = System.getenv("LENSAIN_" + key.toUpperCase());
        }
        return value == null || value.isBlank() ? fallback : value.trim();
    }

    private static int positiveIntSetting(String key, int fallback) {
        String raw = setting(key, "");
        if (raw.isBlank()) {
            return fallback;
        }
        try {
            int parsed = Integer.parseInt(raw);
            return parsed > 0 ? parsed : fallback;
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    public static HikariConfig buildConfig() {
        String url = setting(
                "db_url",
                "jdbc:mysql://127.0.0.1:3306/lensa_in_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Jakarta"
        );
        String user = setting("db_user", "root");
        String password = setting("db_password", "");

        int maxPoolSize = positiveIntSetting("db_pool_max", 8);
        int minIdle = Math.min(positiveIntSetting("db_pool_min_idle", 2), maxPoolSize);

        HikariConfig config = new HikariConfig();
        config.setPoolName("LensaInPool");
        config.setDriverClassName("com.mysql.cj.jdbc.Driver");
        config.setJdbcUrl(url);
        config.setUsername(user);
        config.setPassword(password);
        config.setMaximumPoolSize(maxPoolSize);
        config.setMinimumIdle(minIdle);
        config.setConnectionTimeout(10_000L);
        config.setIdleTimeout(300_000L);
        config.setMaxLifetime(900_000L);
        config.setKeepaliveTime(180_000L);
        config.addDataSourceProperty("cachePrepStmts", "true");
        config.addDataSourceProperty("prepStmtCacheSize", "250");
        config.addDataSourceProperty("prepStmtCacheSqlLimit", "2048");
        config.addDataSourceProperty("useServerPrepStmts", "true");
        return config;
    }

    private static String currentSignature() {
        String url = setting(
                "db_url",
                "jdbc:mysql://127.0.0.1:3306/lensa_in_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Jakarta"
        );
        String user = setting("db_user", "root");
        int maxPoolSize = positiveIntSetting("db_pool_max", 8);
        return url + "|" + user + "|" + maxPoolSize;
    }

    private static HikariDataSource getOrCreateDataSource() throws SQLException {
        String signature = currentSignature();

        HikariDataSource current = dataSource;
        if (current != null && !current.isClosed() && signature.equals(activePoolSignature)) {
            return current;
        }

        synchronized (DBConnection.class) {
            signature = currentSignature();
            current = dataSource;
            if (current != null && !current.isClosed() && signature.equals(activePoolSignature)) {
                return current;
            }
            if (current != null && !current.isClosed()) {
                current.close();
            }
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
            } catch (ClassNotFoundException e) {
                throw new SQLException("MySQL Connector tidak ditemukan di aplikasi!", e);
            }
            try {
                HikariDataSource created = new HikariDataSource(buildConfig());
                dataSource = created;
                activePoolSignature = signature;
                return created;
            } catch (RuntimeException e) {
                Throwable cause = e.getCause();
                if (cause instanceof SQLException sqlEx) {
                    throw sqlEx;
                }
                throw new SQLException("Gagal menginisialisasi pool koneksi database.", e);
            }
        }
    }

    public static Connection getConnection() throws SQLException {
        return getOrCreateDataSource().getConnection();
    }

    public static void shutdown() {
        synchronized (DBConnection.class) {
            if (dataSource != null && !dataSource.isClosed()) {
                dataSource.close();
            }
            dataSource = null;
            activePoolSignature = null;
        }
    }
}
