
package com.lensain.dao;

import com.lensain.model.ProductVariant;
import com.lensain.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class ProductVariantDAO {

    public List<ProductVariant> findActiveByProductId(long productId)
            throws SQLException {

        List<ProductVariant> variants = new ArrayList<>();

        String sql = """
            SELECT id, product_id, variant_sku, color_name,
                   size_label, lens_option, additional_price,
                   stock_quantity, is_active
            FROM product_variants
            WHERE product_id = ?
              AND is_active = 1
            ORDER BY id ASC
            """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setLong(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ProductVariant variant = new ProductVariant();

                    variant.setId(rs.getLong("id"));
                    variant.setProductId(rs.getLong("product_id"));
                    variant.setVariantSku(rs.getString("variant_sku"));
                    variant.setColorName(rs.getString("color_name"));
                    variant.setSizeLabel(rs.getString("size_label"));
                    variant.setLensOption(rs.getString("lens_option"));
                    variant.setAdditionalPrice(
                        rs.getBigDecimal("additional_price")
                    );
                    variant.setStockQuantity(
                        rs.getInt("stock_quantity")
                    );
                    variant.setActive(rs.getBoolean("is_active"));

                    variants.add(variant);
                }
            }
        }

        return variants;
    }
}
