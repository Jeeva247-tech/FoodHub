package model;

import java.math.BigDecimal;

public class CartItem {

    private int cartItemId;
    private int cartId;
    private int menuId;
    private int quantity;

    // Restaurant details

    private int restaurantId;
    private String restaurantName;

    // Additional food details

    private String itemName;
    private String image;
    private BigDecimal price;

    // Default Constructor

    public CartItem() {
    }

    // Parameterized Constructor

    public CartItem(int cartId, int menuId, int quantity) {

        this.cartId = cartId;
        this.menuId = menuId;
        this.quantity = quantity;
    }

    // Getters and Setters

    public int getCartItemId() {
        return cartItemId;
    }

    public void setCartItemId(int cartItemId) {
        this.cartItemId = cartItemId;
    }

    public int getCartId() {
        return cartId;
    }

    public void setCartId(int cartId) {
        this.cartId = cartId;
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

    // Restaurant ID

    public int getRestaurantId() {
        return restaurantId;
    }

    public void setRestaurantId(int restaurantId) {
        this.restaurantId = restaurantId;
    }

    // Restaurant Name

    public String getRestaurantName() {
        return restaurantName;
    }

    public void setRestaurantName(String restaurantName) {
        this.restaurantName = restaurantName;
    }

    // Food Details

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

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    // Calculate subtotal

    public BigDecimal getSubtotal() {

        if (price == null) {
            return BigDecimal.ZERO;
        }

        return price.multiply(
            BigDecimal.valueOf(quantity)
        );
    }
}