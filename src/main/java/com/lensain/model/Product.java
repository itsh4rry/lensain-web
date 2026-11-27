
package com.lensain.model;

import java.math.BigDecimal;

public class Product {

    private long id;
    private long categoryId;
    private String categoryName;
    private String categorySlug;
    private String sku;
    private String name;
    private String description;
    private String frameShape;
    private String frameMaterial;
    private String frameColor;
    private String lensType;
    private BigDecimal price;
    private BigDecimal compareAtPrice;
    private int stockQuantity;
    private boolean featured;

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }

    public long getCategoryId() { return categoryId; }
    public void setCategoryId(long categoryId) { this.categoryId = categoryId; }

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }

    public String getCategorySlug() { return categorySlug; }
    public void setCategorySlug(String categorySlug) { this.categorySlug = categorySlug; }

    public String getSku() { return sku; }
    public void setSku(String sku) { this.sku = sku; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getDescription() { return description; }
    public void setDescription(String description) {
        this.description = description;
    }

    public String getFrameShape() { return frameShape; }
    public void setFrameShape(String frameShape) {
        this.frameShape = frameShape;
    }

    public String getFrameMaterial() { return frameMaterial; }
    public void setFrameMaterial(String frameMaterial) {
        this.frameMaterial = frameMaterial;
    }

    public String getFrameColor() { return frameColor; }
    public void setFrameColor(String frameColor) {
        this.frameColor = frameColor;
    }

    public String getLensType() { return lensType; }
    public void setLensType(String lensType) {
        this.lensType = lensType;
    }

    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }

    public BigDecimal getCompareAtPrice() { return compareAtPrice; }
    public void setCompareAtPrice(BigDecimal compareAtPrice) {
        this.compareAtPrice = compareAtPrice;
    }

    public int getStockQuantity() { return stockQuantity; }
    public void setStockQuantity(int stockQuantity) {
        this.stockQuantity = stockQuantity;
    }

    public boolean isFeatured() { return featured; }
    public void setFeatured(boolean featured) {
        this.featured = featured;
    }
}
