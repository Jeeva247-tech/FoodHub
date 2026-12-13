package model;

import java.sql.Timestamp;

public class Cart {

    private int cartId;
    private int userId;
    private int restaurantId;
    private Timestamp createdAt;

    public Cart() {

    }

    public Cart(int userId, int restaurantId) {

        this.userId = userId;
        this.restaurantId = restaurantId;
    }


    public int getCartId() {

        return cartId;
    }

    public void setCartId(int cartId) {

        this.cartId = cartId;
    }

    public int getUserId() {

        return userId;
    }

    public void setUserId(int userId) {

        this.userId = userId;
    }

    // Restaurant ID

    public int getRestaurantId() {

        return restaurantId;
    }

    public void setRestaurantId(int restaurantId) {

        this.restaurantId = restaurantId;
    }

    // Created At

    public Timestamp getCreatedAt() {

        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {

        this.createdAt = createdAt;
    }
}