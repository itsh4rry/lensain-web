package com.lensain.controller;

import com.lensain.dao.ProductDAO;
import com.lensain.model.Product;
import com.lensain.model.ProductImage;
import com.lensain.service.ProductSearchService;
import com.lensain.service.ProductSearchService.SearchCriteria;
import com.lensain.service.ProductSearchService.SearchOutcome;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/products")
public class ProductServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private final ProductSearchService searchService = new ProductSearchService();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        try {
            String searchTerm = param(request, "q");
            String shape = param(request, "shape");
            String color = param(request, "color");
            String gender = param(request, "gender");
            String usage = param(request, "usage");

            SearchCriteria criteria = new SearchCriteria(searchTerm, shape, color, gender, usage);

            List<Product> allProducts = productDAO.findActiveProducts();
            Map<Long, ProductImage> productImages = productDAO.findAllPrimaryImages();

            SearchOutcome outcome = searchService.searchAndRecommend(allProducts, criteria);

            // Daftar opsi bentuk frame dinamis dari katalog aktif
            Map<String, String> availableShapes = new LinkedHashMap<>();
            for (Product p : allProducts) {
                if (p.getFrameShape() != null && !p.getFrameShape().isBlank()) {
                    String norm = ProductSearchService.normalizeShapeValue(p.getFrameShape());
                    availableShapes.putIfAbsent(norm, ProductSearchService.formatShapeLabel(p.getFrameShape()));
                }
            }

            request.setAttribute("products", outcome.matchedProducts());
            request.setAttribute("allProducts", allProducts);
            request.setAttribute("recommendedProducts", outcome.recommendations());
            request.setAttribute("productImages", productImages);

            request.setAttribute("searchTerm", criteria.query());
            request.setAttribute("selectedShape", criteria.shape());
            request.setAttribute("selectedColor", criteria.color());
            request.setAttribute("selectedGender", criteria.gender());
            request.setAttribute("selectedUsage", criteria.usage());

            request.setAttribute("hasActiveSearch", criteria.hasAnyCriteria());
            request.setAttribute("exactMatchEmpty", outcome.exactMatchEmpty());
            request.setAttribute("activeSummaryTags", outcome.detected().activeSummaryTags());
            request.setAttribute("availableShapes", availableShapes);
            request.setAttribute("colorOptions", ProductSearchService.COLOR_LABELS);
            request.setAttribute("genderOptions", ProductSearchService.GENDER_LABELS);
            request.setAttribute("usageOptions", ProductSearchService.USAGE_LABELS);

            request.getRequestDispatcher("/products.jsp")
                    .forward(request, response);

        } catch (SQLException e) {
            throw new ServletException(
                    "Gagal mengambil data produk dari database.", e);
        }
    }

    private String param(HttpServletRequest request, String name) {
        String val = request.getParameter(name);
        return val == null ? "" : val.trim();
    }
}
