package dao;

import java.util.List;
import model.Restaurant;

public interface RestaurantDAO {

    List<Restaurant> getAllRestaurants();

    Restaurant getRestaurantById(int restaurantId);

    List<Restaurant> searchRestaurants(String keyword);

    // Get all available food categories

    List<String> getAllCategories();

    // Search and filter restaurants

    List<Restaurant> filterRestaurants(
        String keyword, String category);
}