package com.lensain.controller;

import com.lensain.dao.ProductDAO;
import com.lensain.dao.ProductImageDAO;
import com.lensain.dao.ProductVariantDAO;

import com.lensain.model.Product;
import com.lensain.model.ProductImage;
import com.lensain.model.ProductVariant;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/product-detail")
public class ProductDetailServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private final ProductImageDAO imageDAO = new ProductImageDAO();
    private final ProductVariantDAO variantDAO = new ProductVariantDAO();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String idParameter = request.getParameter("id");
        String skuParameter = request.getParameter("sku");

        boolean hasId = idParameter != null && !idParameter.isBlank();
        boolean hasSku = skuParameter != null && !skuParameter.isBlank();

        if (!hasId && !hasSku) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "ID atau SKU produk wajib diisi."
            );
            return;
        }

        try {
            Product product;

            if (hasId) {
                long productId;
                try {
                    productId = Long.parseLong(idParameter.trim());
                    if (productId <= 0) {
                        response.sendError(
                                HttpServletResponse.SC_BAD_REQUEST,
                                "ID produk tidak valid."
                        );
                        return;
                    }
                } catch (NumberFormatException e) {
                    response.sendError(
                            HttpServletResponse.SC_BAD_REQUEST,
                            "Format ID produk tidak valid."
                    );
                    return;
                }
                product = productDAO.findById(productId);
            } else {
                String cleanSku = skuParameter.trim();
                if (cleanSku.length() > 64) {
                    response.sendError(
                            HttpServletResponse.SC_BAD_REQUEST,
                            "SKU produk tidak valid."
                    );
                    return;
                }
                product = productDAO.findBySku(cleanSku);
            }

            if (product == null) {
                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND,
                        "Produk tidak ditemukan."
                );
                return;
            }

            long resolvedProductId = product.getId();

            List<ProductImage> images = imageDAO.findByProductId(resolvedProductId);
            List<ProductVariant> variants = variantDAO.findActiveByProductId(resolvedProductId);

            request.setAttribute("product", product);
            request.setAttribute("images", images);
            request.setAttribute("variants", variants);

            request.getRequestDispatcher("/product-detail.jsp")
                    .forward(request, response);

        } catch (SQLException e) {
            getServletContext().log("Gagal mengambil detail produk.", e);
            throw new ServletException(
                    "Gagal mengambil detail produk dari database.",
                    e
            );
        }
    }
}
