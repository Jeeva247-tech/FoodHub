package model;

import java.sql.Timestamp;

public class Cart {

    private int cartId;
    private int userId;
    private Timestamp createdAt;

    // Default Constructor

    public Cart() {

    }

    // Parameterized Constructor

    public Cart(int userId) {

        this.userId = userId;
    }

    // Cart ID

    public int getCartId() {

        return cartId;
    }

    public void setCartId(int cartId) {

        this.cartId = cartId;
    }

    // User ID

    public int getUserId() {

        return userId;
    }

    public void setUserId(int userId) {

        this.userId = userId;
    }

    // Created At

    public Timestamp getCreatedAt() {

        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {

        this.createdAt = createdAt;
    }
}