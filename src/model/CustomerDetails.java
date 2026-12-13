package model;

import java.sql.Timestamp;

public class CustomerDetails {

    private int userId;
    private String name;
    private String email;
    private String phone;
    private Timestamp createdAt;

    private int totalOrders;
    private int deliveredOrders;
    private int cancelledOrders;


    // Default Constructor

    public CustomerDetails() {
    }


    // User ID

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }


    // Name

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }


    // Email

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }


    // Phone

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }


    // Created Date

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }


    // Total Orders

    public int getTotalOrders() {
        return totalOrders;
    }

    public void setTotalOrders(int totalOrders) {
        this.totalOrders = totalOrders;
    }


    // Delivered Orders

    public int getDeliveredOrders() {
        return deliveredOrders;
    }

    public void setDeliveredOrders(int deliveredOrders) {
        this.deliveredOrders = deliveredOrders;
    }


    // Cancelled Orders

    public int getCancelledOrders() {
        return cancelledOrders;
    }

    public void setCancelledOrders(int cancelledOrders) {
        this.cancelledOrders = cancelledOrders;
    }
}