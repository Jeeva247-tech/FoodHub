package daoImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import dao.RestaurantDAO;
import db.DBConnection;
import model.Restaurant;

public class RestaurantDAOImpl implements RestaurantDAO {

    // Common SQL query for restaurant ratings

    private static final String RESTAURANT_SQL =
          "SELECT r.*, "
        + "COALESCE(rv.average_rating, 0) AS average_rating, "
        + "COALESCE(rv.review_count, 0) AS review_count "
        + "FROM restaurants r "
        + "LEFT JOIN ("
        + "SELECT restaurant_id, "
        + "AVG(rating) AS average_rating, "
        + "COUNT(*) AS review_count "
        + "FROM reviews "
        + "GROUP BY restaurant_id"
        + ") rv ON r.restaurant_id = rv.restaurant_id ";


    // 1. Get All Active Restaurants

    @Override
    public List<Restaurant> getAllRestaurants() {

        List<Restaurant> restaurants = new ArrayList<>();

        String sql = RESTAURANT_SQL
                   + "WHERE r.status = 'ACTIVE' "
                   + "ORDER BY r.restaurant_id";

        try (
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery()
        ) {

            while (rs.next()) {

                restaurants.add(mapRestaurant(rs));
            }

        } catch (Exception e) {

            throw new IllegalStateException(
                "Unable to load restaurants", e);
        }

        return restaurants;
    }


    // 2. Get Restaurant By ID

    @Override
    public Restaurant getRestaurantById(int restaurantId) {

        Restaurant restaurant = null;

        String sql = RESTAURANT_SQL
                   + "WHERE r.restaurant_id = ?";

        try (
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql)
        ) {

            ps.setInt(1, restaurantId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    restaurant = mapRestaurant(rs);
                }
            }

        } catch (Exception e) {

            throw new IllegalStateException(
                "Unable to load restaurant", e);
        }

        return restaurant;
    }


    // 3. Search Active Restaurants

    @Override
    public List<Restaurant> searchRestaurants(String keyword) {

        return filterRestaurants(keyword, "");
    }


    // 4. Get Available Categories From Active Restaurants

    @Override
    public List<String> getAllCategories() {

        List<String> categories = new ArrayList<>();

        String sql = "SELECT DISTINCT m.category "
                   + "FROM menu m "
                   + "INNER JOIN restaurants r "
                   + "ON m.restaurant_id = r.restaurant_id "
                   + "WHERE m.category IS NOT NULL "
                   + "AND TRIM(m.category) <> '' "
                   + "AND m.is_available = TRUE "
                   + "AND r.status = 'ACTIVE' "
                   + "ORDER BY m.category";

        try (
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery()
        ) {

            while (rs.next()) {

                categories.add(rs.getString("category"));
            }

        } catch (Exception e) {

            throw new IllegalStateException(
                "Unable to load categories", e);
        }

        return categories;
    }


    // 5. Search and Filter Active Restaurants

    @Override
    public List<Restaurant> filterRestaurants(
            String keyword, String category) {

        List<Restaurant> restaurants = new ArrayList<>();

        // Handle null values

        if (keyword == null) {

            keyword = "";
        }

        if (category == null) {

            category = "";
        }

        keyword = keyword.trim();
        category = category.trim();

        String sql = RESTAURANT_SQL
                   + "WHERE r.status = 'ACTIVE' "
                   + "AND (LOWER(r.restaurant_name) LIKE LOWER(?) "
                   + "OR LOWER(r.description) LIKE LOWER(?) "
                   + "OR LOWER(r.address) LIKE LOWER(?)) "
                   + "AND (? = '' OR EXISTS ("
                   + "SELECT 1 FROM menu m "
                   + "WHERE m.restaurant_id = r.restaurant_id "
                   + "AND m.category = ? "
                   + "AND m.is_available = TRUE)) "
                   + "ORDER BY r.restaurant_id";

        try (
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql)
        ) {

            String searchValue = "%" + keyword + "%";

            ps.setString(1, searchValue);
            ps.setString(2, searchValue);
            ps.setString(3, searchValue);
            ps.setString(4, category);
            ps.setString(5, category);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    restaurants.add(mapRestaurant(rs));
                }
            }

        } catch (Exception e) {

            throw new IllegalStateException(
                "Unable to filter restaurants", e);
        }

        return restaurants;
    }


    // 6. Convert ResultSet into Restaurant object

    private Restaurant mapRestaurant(ResultSet rs)
            throws SQLException {

        Restaurant restaurant = new Restaurant();

        restaurant.setRestaurantId(
            rs.getInt("restaurant_id"));

        restaurant.setRestaurantName(
            rs.getString("restaurant_name"));

        restaurant.setDescription(
            rs.getString("description"));

        restaurant.setAddress(
            rs.getString("address"));

        restaurant.setPhone(
            rs.getString("phone"));

        restaurant.setEmail(
            rs.getString("email"));

        restaurant.setImage(
            rs.getString("image"));

        // Restaurant Status

        restaurant.setStatus(
            rs.getString("status"));

        // Rating and Review details

        restaurant.setAverageRating(
            rs.getDouble("average_rating"));

        restaurant.setReviewCount(
            rs.getInt("review_count"));

        return restaurant;
    }
}