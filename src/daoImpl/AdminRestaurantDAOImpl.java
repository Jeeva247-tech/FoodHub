package daoImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

import db.DBConnection;
import dao.AdminRestaurantDAO;
import model.Restaurant;

public class AdminRestaurantDAOImpl implements AdminRestaurantDAO {

    // Database Connection

    private Connection getConnection() throws SQLException {

        Connection con = DBConnection.getConnection();

        if (con == null) {
            throw new SQLException("Database connection failed");
        }

        return con;
    }


    // Convert ResultSet into Restaurant Object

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

        restaurant.setStatus(
                rs.getString("status"));

        return restaurant;
    }


    // 1. GET ALL RESTAURANTS

    @Override
    public List<Restaurant> getAllRestaurants()
            throws SQLException {

        List<Restaurant> restaurants = new ArrayList<>();

        String sql = """
            SELECT * FROM restaurants
            ORDER BY restaurant_id DESC
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                restaurants.add(mapRestaurant(rs));
            }
        }

        return restaurants;
    }


    // 2. SEARCH RESTAURANTS

    @Override
    public List<Restaurant> searchRestaurants(String keyword)
            throws SQLException {

        if (keyword == null || keyword.trim().isEmpty()) {

            return getAllRestaurants();
        }

        List<Restaurant> restaurants = new ArrayList<>();

        String sql = """
            SELECT * FROM restaurants
            WHERE restaurant_name LIKE ?
            ORDER BY restaurant_id DESC
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, "%" + keyword.trim() + "%");

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    restaurants.add(mapRestaurant(rs));
                }
            }
        }

        return restaurants;
    }


    // 3. GET RESTAURANT BY ID

    @Override
    public Restaurant getRestaurantById(int restaurantId)
            throws SQLException {

        String sql = """
            SELECT * FROM restaurants
            WHERE restaurant_id = ?
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, restaurantId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return mapRestaurant(rs);
                }
            }
        }

        return null;
    }


    // 4. ADD NEW RESTAURANT

    @Override
    public boolean addRestaurant(Restaurant restaurant)
            throws SQLException {

        String sql = """
            INSERT INTO restaurants
            (restaurant_name, description, address,
             phone, email, image, status)
            VALUES (?, ?, ?, ?, ?, ?, 'ACTIVE')
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, restaurant.getRestaurantName());
            ps.setString(2, restaurant.getDescription());
            ps.setString(3, restaurant.getAddress());
            ps.setString(4, restaurant.getPhone());
            ps.setString(5, restaurant.getEmail());
            ps.setString(6, restaurant.getImage());

            return ps.executeUpdate() > 0;
        }
    }


    // 5. UPDATE RESTAURANT DETAILS

    @Override
    public boolean updateRestaurant(Restaurant restaurant)
            throws SQLException {

        String sql = """
            UPDATE restaurants
            SET restaurant_name = ?,
                description = ?,
                address = ?,
                phone = ?,
                email = ?,
                image = ?
            WHERE restaurant_id = ?
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, restaurant.getRestaurantName());
            ps.setString(2, restaurant.getDescription());
            ps.setString(3, restaurant.getAddress());
            ps.setString(4, restaurant.getPhone());
            ps.setString(5, restaurant.getEmail());
            ps.setString(6, restaurant.getImage());

            ps.setInt(7, restaurant.getRestaurantId());

            return ps.executeUpdate() > 0;
        }
    }


    // 6. ACTIVATE OR DEACTIVATE RESTAURANT

    @Override
    public boolean updateRestaurantStatus(
            int restaurantId, String status)
            throws SQLException {

        if (restaurantId <= 0) {

            return false;
        }

        if (!"ACTIVE".equals(status) &&
            !"INACTIVE".equals(status)) {

            return false;
        }

        String sql = """
            UPDATE restaurants
            SET status = ?
            WHERE restaurant_id = ?
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, restaurantId);

            return ps.executeUpdate() > 0;
        }
    }
}