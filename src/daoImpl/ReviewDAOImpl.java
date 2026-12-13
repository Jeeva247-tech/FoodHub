package daoImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import db.DBConnection;
import dao.ReviewDAO;
import model.Review;

public class ReviewDAOImpl implements ReviewDAO {

    // 1. Submit customer review

    @Override
    public boolean addReview(Review review) {

        if (review == null ||
            review.getOrderId() <= 0 ||
            review.getUserId() <= 0 ||
            review.getRating() < 1 ||
            review.getRating() > 5) {

            return false;
        }

        String reviewText = review.getReviewText();

        if (reviewText != null) {

            reviewText = reviewText.trim();

            if (reviewText.length() > 500) {
                return false;
            }
        }

        String sql =
            "INSERT INTO reviews " +
            "(order_id, user_id, restaurant_id, rating, review_text) " +
            "SELECT o.order_id, o.user_id, o.restaurant_id, ?, ? " +
            "FROM orders o " +
            "WHERE o.order_id = ? " +
            "AND o.user_id = ? " +
            "AND o.order_status = 'DELIVERED' " +
            "AND NOT EXISTS (" +
            "SELECT 1 FROM reviews r " +
            "WHERE r.order_id = o.order_id)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

                ps.setInt(1, review.getRating());
                ps.setString(2, reviewText);
                ps.setInt(3, review.getOrderId());
                ps.setInt(4, review.getUserId());

                return ps.executeUpdate() > 0;
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }


    // 2. Check whether customer can review

    @Override
    public boolean canReview(int orderId, int userId) {

        String sql =
            "SELECT 1 FROM orders o " +
            "WHERE o.order_id = ? " +
            "AND o.user_id = ? " +
            "AND o.order_status = 'DELIVERED' " +
            "AND NOT EXISTS (" +
            "SELECT 1 FROM reviews r " +
            "WHERE r.order_id = o.order_id)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    return rs.next();
                }
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }


    // 3. Check whether order is already reviewed

    @Override
    public boolean hasReviewed(int orderId, int userId) {

        String sql =
            "SELECT 1 FROM reviews " +
            "WHERE order_id = ? AND user_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    return rs.next();
                }
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }


    // 4. Get review by order ID

    @Override
    public Review getReviewByOrderId(int orderId, int userId) {

        String sql =
            "SELECT r.*, u.name AS user_name, " +
            "res.restaurant_name " +
            "FROM reviews r " +
            "JOIN users u ON r.user_id = u.user_id " +
            "JOIN restaurants res " +
            "ON r.restaurant_id = res.restaurant_id " +
            "WHERE r.order_id = ? AND r.user_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return null;
            }

            try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        return mapReview(rs);
                    }
                }
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return null;
    }


    // 5. Get all reviews for a restaurant

    @Override
    public List<Review> getReviewsByRestaurantId(
            int restaurantId) {

        List<Review> reviews = new ArrayList<>();

        String sql =
            "SELECT r.*, u.name AS user_name, " +
            "res.restaurant_name " +
            "FROM reviews r " +
            "JOIN users u ON r.user_id = u.user_id " +
            "JOIN restaurants res " +
            "ON r.restaurant_id = res.restaurant_id " +
            "WHERE r.restaurant_id = ? " +
            "ORDER BY r.created_at DESC, r.review_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return reviews;
            }

            try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

                ps.setInt(1, restaurantId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        reviews.add(mapReview(rs));
                    }
                }
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return reviews;
    }


    // 6. Calculate average restaurant rating

    @Override
    public double getAverageRating(int restaurantId) {

        String sql =
            "SELECT COALESCE(AVG(rating), 0) AS average_rating " +
            "FROM reviews WHERE restaurant_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return 0.0;
            }

            try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

                ps.setInt(1, restaurantId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        return rs.getDouble("average_rating");
                    }
                }
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return 0.0;
    }


    // 7. Count total restaurant reviews

    @Override
    public int getTotalReviews(int restaurantId) {

        String sql =
            "SELECT COUNT(*) AS total_reviews " +
            "FROM reviews WHERE restaurant_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return 0;
            }

            try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

                ps.setInt(1, restaurantId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        return rs.getInt("total_reviews");
                    }
                }
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return 0;
    }


    // 8. Convert ResultSet into Review object

    private Review mapReview(ResultSet rs)
            throws SQLException {

        Review review = new Review();

        review.setReviewId(rs.getInt("review_id"));
        review.setOrderId(rs.getInt("order_id"));
        review.setUserId(rs.getInt("user_id"));
        review.setRestaurantId(rs.getInt("restaurant_id"));
        review.setRating(rs.getInt("rating"));
        review.setReviewText(rs.getString("review_text"));
        review.setCreatedAt(rs.getTimestamp("created_at"));
        review.setUserName(rs.getString("user_name"));
        review.setRestaurantName(
            rs.getString("restaurant_name"));

        return review;
    }
}