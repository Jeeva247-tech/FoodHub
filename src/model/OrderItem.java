package model;

import java.math.BigDecimal;

public class OrderItem {

    // Private variables

    private int orderItemId;
    private int orderId;
    private int menuId;
    private int quantity;
    private BigDecimal price;
    private BigDecimal subtotal;
    private String itemName;
private String image;

    // Default constructor

    public OrderItem() {
    }

    // Parameterized constructor

    public OrderItem(int orderId, int menuId,
                     int quantity, BigDecimal price) {

        this.orderId = orderId;
        this.menuId = menuId;
        this.quantity = quantity;
        this.price = price;

        this.subtotal = price.multiply(
            BigDecimal.valueOf(quantity));
    }

    // Getters and Setters

    public int getOrderItemId() {
        return orderItemId;
    }

    public void setOrderItemId(int orderItemId) {
        this.orderItemId = orderItemId;
    }

    public int getOrderId() {
        return orderId;
    }

    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }

    public int getMenuId() {
        return menuId;
    }

    public void setMenuId(int menuId) {
        this.menuId = menuId;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public BigDecimal getSubtotal() {
        return subtotal;
    }

    public void setSubtotal(BigDecimal subtotal) {
        this.subtotal = subtotal;
    }
    public String getItemName() {
    return itemName;
}

public void setItemName(String itemName) {
    this.itemName = itemName;
}

public String getImage() {
    return image;
}

public void setImage(String image) {
    this.image = image;
}
}