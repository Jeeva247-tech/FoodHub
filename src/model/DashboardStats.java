package model;

import java.math.BigDecimal;

public class DashboardStats {

    private int totalRestaurants;
    private int totalCustomers;
    private int totalOrders;

    private BigDecimal completedOrderValue;

    private int deliveredOrders;
    private int preparingOrders;
    private int activeOrders;
    private int cancelledOrders;

    // Default Constructor
    public DashboardStats() {
        this.completedOrderValue = BigDecimal.ZERO;
    }

    // Getters and Setters

    public int getTotalRestaurants() {
        return totalRestaurants;
    }

    public void setTotalRestaurants(int totalRestaurants) {
        this.totalRestaurants = totalRestaurants;
    }

    public int getTotalCustomers() {
        return totalCustomers;
    }

    public void setTotalCustomers(int totalCustomers) {
        this.totalCustomers = totalCustomers;
    }

    public int getTotalOrders() {
        return totalOrders;
    }

    public void setTotalOrders(int totalOrders) {
        this.totalOrders = totalOrders;
    }

    public BigDecimal getCompletedOrderValue() {
        return completedOrderValue;
    }

    public void setCompletedOrderValue(BigDecimal completedOrderValue) {
        this.completedOrderValue = completedOrderValue;
    }

    public int getDeliveredOrders() {
        return deliveredOrders;
    }

    public void setDeliveredOrders(int deliveredOrders) {
        this.deliveredOrders = deliveredOrders;
    }

    public int getPreparingOrders() {
        return preparingOrders;
    }

    public void setPreparingOrders(int preparingOrders) {
        this.preparingOrders = preparingOrders;
    }

    public int getActiveOrders() {
        return activeOrders;
    }

    public void setActiveOrders(int activeOrders) {
        this.activeOrders = activeOrders;
    }

    public int getCancelledOrders() {
        return cancelledOrders;
    }

    public void setCancelledOrders(int cancelledOrders) {
        this.cancelledOrders = cancelledOrders;
    }
}