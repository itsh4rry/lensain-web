
package com.lensain.dao;

import com.lensain.model.ProductImage;
import com.lensain.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class ProductImageDAO {

    public List<ProductImage> findByProductId(long productId)
            throws SQLException {

        List<ProductImage> images = new ArrayList<>();

        String sql = """
            SELECT id, product_id, image_path, alt_text,
                   sort_order, is_primary, created_at
            FROM product_images
            WHERE product_id = ?
            ORDER BY is_primary DESC, sort_order ASC, id ASC
            """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setLong(1, productId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ProductImage image = new ProductImage();

                    image.setId(rs.getLong("id"));
                    image.setProductId(rs.getLong("product_id"));
                    image.setImagePath(rs.getString("image_path"));
                    image.setAltText(rs.getString("alt_text"));
                    image.setSortOrder(rs.getInt("sort_order"));
                    image.setPrimary(rs.getBoolean("is_primary"));

                    Timestamp timestamp = rs.getTimestamp("created_at");
                    if (timestamp != null) {
                        image.setCreatedAt(timestamp.toLocalDateTime());
                    }

                    images.add(image);
                }
            }
        }

        return images;
    }
}
