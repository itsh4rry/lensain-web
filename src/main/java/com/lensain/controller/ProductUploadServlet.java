package com.lensain.controller;

import com.lensain.util.UploadStorageHelper;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;

/**
 * Menyajikan foto produk dari direktori upload persisten (agar tahan redeploy WAR)
 * dengan fallback ke aset bawaan di dalam WAR (/uploads/products/*).
 */
@WebServlet("/uploads/products/*")
public class ProductUploadServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        if (pathInfo == null || pathInfo.length() <= 1) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String filename = pathInfo.startsWith("/") ? pathInfo.substring(1) : pathInfo;
        if (!UploadStorageHelper.isSafeImageFilename(filename)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        resp.setContentType(UploadStorageHelper.contentTypeForFilename(filename));
        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setHeader("Cache-Control", "public, max-age=3600");

        // 1. Cek direktori upload persisten terlebih dahulu
        Path persistentDir = UploadStorageHelper.resolvePersistentSubdir("products");
        Path persistentFile = persistentDir.resolve(filename).normalize();
        if (persistentFile.startsWith(persistentDir) && Files.isRegularFile(persistentFile)) {
            resp.setContentLengthLong(Files.size(persistentFile));
            Files.copy(persistentFile, resp.getOutputStream());
            return;
        }

        // 2. Fallback ke aset bawaan di dalam WAR (/uploads/products/<filename>)
        String resourcePath = "/uploads/products/" + filename;
        try (InputStream in = getServletContext().getResourceAsStream(resourcePath)) {
            if (in != null) {
                in.transferTo(resp.getOutputStream());
                return;
            }
        }

        resp.sendError(HttpServletResponse.SC_NOT_FOUND);
    }
}
