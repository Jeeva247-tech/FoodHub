package dao;

import java.util.List;
import model.Review;

public interface ReviewDAO {

    // Submit customer review
    boolean addReview(Review review);

    // Check whether customer can review the order
    boolean canReview(int orderId, int userId);

    // Check whether the order is already reviewed
    boolean hasReviewed(int orderId, int userId);

    // Get review for a particular order
    Review getReviewByOrderId(int orderId, int userId);

    // Get all reviews for a restaurant
    List<Review> getReviewsByRestaurantId(int restaurantId);

    // Calculate average restaurant rating
    double getAverageRating(int restaurantId);

    // Count total restaurant reviews
    int getTotalReviews(int restaurantId);
}