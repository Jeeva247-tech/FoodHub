package dao;

import java.util.List;
import java.sql.SQLException;

import model.Restaurant;

public interface AdminRestaurantDAO {

    // View all restaurants
    List<Restaurant> getAllRestaurants() throws SQLException;

    // Search restaurants
    List<Restaurant> searchRestaurants(String keyword)
            throws SQLException;

    // Get restaurant by ID
    Restaurant getRestaurantById(int restaurantId)
            throws SQLException;

    // Add new restaurant
    boolean addRestaurant(Restaurant restaurant)
            throws SQLException;

    // Update restaurant details
    boolean updateRestaurant(Restaurant restaurant)
            throws SQLException;

    // Activate or deactivate restaurant
    boolean updateRestaurantStatus(int restaurantId, String status)
            throws SQLException;
}