
package com.lensain.controller;

import com.lensain.dao.ProductDAO;
import com.lensain.dao.ProductVariantDAO;
import com.lensain.model.CartItem;
import com.lensain.model.Product;
import com.lensain.model.ProductImage;
import com.lensain.model.ProductVariant;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/cart")
public class CartServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private final ProductVariantDAO variantDAO =
            new ProductVariantDAO();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Map<Long, ProductImage> cartProductImages = new LinkedHashMap<>();

        if (session != null) {
            Map<String, CartItem> cart =
                    (Map<String, CartItem>) session.getAttribute("cart");
            if (cart != null && !cart.isEmpty()) {
                java.util.Set<Long> productIds = new java.util.LinkedHashSet<>();
                for (CartItem item : cart.values()) {
                    if (item != null && item.getProduct() != null) {
                        productIds.add(item.getProduct().getId());
                    }
                }
                if (!productIds.isEmpty()) {
                    try {
                        cartProductImages.putAll(productDAO.findPrimaryImagesByIds(productIds));
                    } catch (SQLException e) {
                        getServletContext().log("Gagal memuat gambar produk untuk keranjang.", e);
                    }
                }
            }
        }

        request.setAttribute("cartProductImages", cartProductImages);
        request.getRequestDispatcher("/cart.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        HttpSession session = request.getSession();

        Map<String, CartItem> cart =
                (Map<String, CartItem>) session.getAttribute("cart");

        if (cart == null) {
            cart = new LinkedHashMap<>();
        }

        try {

            // =====================================
            // TAMBAH PRODUK KE KERANJANG
            // =====================================
            if ("add".equals(action)) {

                long productId = Long.parseLong(
                        request.getParameter("productId"));

                int quantity = Integer.parseInt(
                        request.getParameter("quantity"));

                if (productId <= 0 || quantity < 1) {
                    throw new IllegalArgumentException(
                            "Data produk atau jumlah tidak valid.");
                }

                Product product = productDAO.findById(productId);

                if (product == null) {
                    throw new IllegalArgumentException(
                            "Produk tidak ditemukan.");
                }

                ProductVariant selectedVariant = null;

                String variantParam =
                        request.getParameter("variantId");

                if (variantParam != null
                        && !variantParam.isBlank()) {

                    long variantId = Long.parseLong(variantParam);

                    List<ProductVariant> variants =
                            variantDAO.findActiveByProductId(productId);

                    for (ProductVariant variant : variants) {
                        if (variant.getId() == variantId) {
                            selectedVariant = variant;
                            break;
                        }
                    }

                    if (selectedVariant == null) {
                        throw new IllegalArgumentException(
                                "Varian produk tidak valid.");
                    }
                }

                int availableStock = selectedVariant != null
                        ? selectedVariant.getStockQuantity()
                        : product.getStockQuantity();

                String key = productId + "-"
                        + (selectedVariant != null
                        ? selectedVariant.getId() : 0);

                CartItem existingItem = cart.get(key);

                int currentQuantity = existingItem != null
                        ? existingItem.getQuantity() : 0;

                if (availableStock <= 0) {
                    throw new IllegalArgumentException(
                            "Stok produk sedang kosong.");
                }

                if (currentQuantity + quantity > availableStock) {
                    throw new IllegalArgumentException(
                            "Stok tidak mencukupi. Stok tersedia: "
                            + availableStock);
                }

                if (existingItem != null) {

                    existingItem.setQuantity(
                            currentQuantity + quantity);

                } else {

                    cart.put(key, new CartItem(
                            product,
                            selectedVariant,
                            quantity
                    ));
                }

            // =====================================
            // UPDATE JUMLAH PRODUK
            // =====================================
            } else if ("update".equals(action)) {

                String key = request.getParameter("key");

                int quantity = Integer.parseInt(
                        request.getParameter("quantity"));

                CartItem item = cart.get(key);

                if (item != null) {

                    if (quantity <= 0) {

                        cart.remove(key);

                    } else {

                        long productId = item.getProduct().getId();
                        Product freshProduct = productDAO.findById(productId);
                        if (freshProduct == null) {
                            cart.remove(key);
                            throw new IllegalArgumentException(
                                    "Produk sudah tidak tersedia dan dihapus dari keranjang.");
                        }

                        int availableStock;
                        if (item.getVariant() != null) {
                            long variantId = item.getVariant().getId();
                            ProductVariant freshVariant = null;
                            for (ProductVariant v : variantDAO.findActiveByProductId(productId)) {
                                if (v.getId() == variantId) {
                                    freshVariant = v;
                                    break;
                                }
                            }
                            if (freshVariant == null) {
                                cart.remove(key);
                                throw new IllegalArgumentException(
                                        "Varian produk sudah tidak tersedia dan dihapus dari keranjang.");
                            }
                            availableStock = freshVariant.getStockQuantity();
                            if (quantity > availableStock) {
                                throw new IllegalArgumentException(
                                        "Stok tidak mencukupi. Stok tersedia: "
                                        + availableStock);
                            }
                            cart.put(key, new CartItem(freshProduct, freshVariant, quantity));
                        } else {
                            availableStock = freshProduct.getStockQuantity();
                            if (quantity > availableStock) {
                                throw new IllegalArgumentException(
                                        "Stok tidak mencukupi. Stok tersedia: "
                                        + availableStock);
                            }
                            cart.put(key, new CartItem(freshProduct, null, quantity));
                        }
                    }
                }

            // =====================================
            // HAPUS PRODUK DARI KERANJANG
            // =====================================
            } else if ("remove".equals(action)) {

                String key = request.getParameter("key");

                if (key != null) {
                    cart.remove(key);
                }

            } else {

                throw new IllegalArgumentException(
                        "Aksi keranjang tidak dikenali.");
            }

            session.setAttribute("cart", cart);

            response.sendRedirect(
                    request.getContextPath() + "/cart");

        } catch (NumberFormatException e) {

            session.setAttribute(
                    "cartMessage",
                    "Data produk atau jumlah tidak valid.");

            response.sendRedirect(
                    request.getContextPath() + "/cart");

        } catch (IllegalArgumentException e) {

            session.setAttribute(
                    "cartMessage",
                    e.getMessage());

            response.sendRedirect(
                    request.getContextPath() + "/cart");

        } catch (SQLException e) {

            getServletContext().log(
                    "Gagal mengakses database keranjang.", e);

            session.setAttribute(
                    "cartMessage",
                    "Terjadi gangguan database. Silakan coba lagi.");

            response.sendRedirect(
                    request.getContextPath() + "/cart");
        }
    }
}
