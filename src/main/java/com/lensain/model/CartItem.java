
package com.lensain.model;

import java.math.BigDecimal;

public class CartItem {

    private Product product;
    private ProductVariant variant;
    private int quantity;

    public CartItem() {
    }

    public CartItem(
            Product product,
            ProductVariant variant,
            int quantity) {

        this.product = product;
        this.variant = variant;
        this.quantity = quantity;
    }

    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
    }

    public ProductVariant getVariant() {
        return variant;
    }

    public void setVariant(ProductVariant variant) {
        this.variant = variant;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public BigDecimal getUnitPrice() {

        BigDecimal basePrice = product.getPrice();

        if (basePrice == null) {
            basePrice = BigDecimal.ZERO;
        }

        if (variant != null
                && variant.getAdditionalPrice() != null) {

            basePrice = basePrice.add(
                    variant.getAdditionalPrice()
            );
        }

        return basePrice;
    }

    public BigDecimal getSubtotal() {
        return getUnitPrice().multiply(
                BigDecimal.valueOf(quantity)
        );
    }
}
