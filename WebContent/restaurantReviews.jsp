<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="model.Restaurant" %>
<%@ page import="model.Review" %>

<%!
    private String escapeHtml(String value) {

        if (value == null) {
            return "";
        }

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    String contextPath = request.getContextPath();

    response.setHeader("Cache-Control", "no-store");


    // 1. Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    String userName =
        (String) session.getAttribute("userName");


    // 2. Receive data from RestaurantReviewsServlet

    Restaurant restaurant =
        (Restaurant) request.getAttribute("restaurant");

    List<Review> reviews =
        (List<Review>) request.getAttribute("reviews");

    Double averageRating =
        (Double) request.getAttribute("averageRating");

    Integer reviewCount =
        (Integer) request.getAttribute("reviewCount");


    // 3. Prevent direct JSP access

    if (restaurant == null ||
        reviews == null ||
        averageRating == null ||
        reviewCount == null) {

        response.sendRedirect(contextPath + "/restaurants");
        return;
    }


    // 4. Format average rating

    String formattedRating =
        String.format(Locale.US, "%.1f", averageRating);


    // 5. Format review date

    SimpleDateFormat dateFormat =
        new SimpleDateFormat("dd MMM yyyy");


    // 6. Validate restaurant image

    String imageName = restaurant.getImage();

    if (imageName == null ||
        !imageName.matches(
            "[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)")) {

        imageName = "default.jpg";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>
        <%= escapeHtml(restaurant.getRestaurantName()) %>
        Reviews | FoodHub
    </title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/restaurantReviews.css?v=2">

</head>

<body>

    <!-- Navigation Bar -->

    <header class="navbar">

        <a href="<%= contextPath %>/restaurants"
           class="logo">

            FoodHub<span>.</span>

        </a>

        <nav class="nav-links"
             aria-label="Main navigation">

            <a href="<%= contextPath %>/restaurants"
               class="active-link">

                Home

            </a>

            <a href="<%= contextPath %>/myOrders">

                My Orders

            </a>

            <a href="<%= contextPath %>/profile">

                My Profile

            </a>

            <span class="user-name">

                Hi, <%= escapeHtml(userName) %>

            </span>

            <a href="<%= contextPath %>/cart"
               class="cart-link">

                &#128722; My Carts

            </a>

        </nav>

    </header>


    <!-- Main Container -->

    <main class="reviews-container">


        <!-- Back Link -->

        <a href="<%= contextPath %>/restaurants#restaurants"
           class="back-link">

            &larr; Back to Restaurants

        </a>


        <!-- Page Heading -->

        <div class="page-heading">

            <span class="section-label">

                CUSTOMER EXPERIENCES

            </span>

            <h1>Restaurant Reviews</h1>

            <p>

                Discover what customers are saying
                about their food experience.

            </p>

        </div>


        <!-- Restaurant Information -->

        <section class="restaurant-header">

            <img src="<%= contextPath %>/images/<%= imageName %>"
                 alt="<%= escapeHtml(
                     restaurant.getRestaurantName()) %>"
                 class="restaurant-image"
                 onerror="this.onerror=null;this.src='<%= contextPath %>/images/default.jpg';">

            <div class="restaurant-info">

                <span class="restaurant-label">

                    EXPLORE OUR RESTAURANT

                </span>

                <h2>

                    <%= escapeHtml(
                        restaurant.getRestaurantName()) %>

                </h2>

                <p class="restaurant-description">

                    <%= escapeHtml(
                        restaurant.getDescription()) %>

                </p>

                <p class="restaurant-address">

                    &#128205;

                    <%= escapeHtml(
                        restaurant.getAddress()) %>

                </p>

                <a href="<%= contextPath %>/menu?restaurantId=<%= restaurant.getRestaurantId() %>"
                   class="menu-btn">

                    View Menu &rarr;

                </a>

            </div>

        </section>


        <!-- Rating Summary -->

        <section class="rating-summary">

            <h2>Ratings &amp; Reviews</h2>

            <% if (reviewCount > 0) { %>

                <div class="rating-summary-grid">


                    <!-- Average Rating -->

                    <div class="rating-stat">

                        <span class="stat-label">

                            AVERAGE RATING

                        </span>

                        <div class="average-rating">

                            <strong>

                                <%= formattedRating %>

                            </strong>

                            <span>/ 5</span>

                        </div>


                        <!-- Average Rating Stars -->

                        <div class="average-stars"
                             role="img"
                             aria-label="<%= formattedRating %> out of 5 stars">

                            <% for (int i = 1; i <= 5; i++) { %>

                                <span class="<%= i <= Math.round(averageRating)
                                    ? "filled-star"
                                    : "empty-star" %>"
                                      aria-hidden="true">

                                    &#9733;

                                </span>

                            <% } %>

                        </div>

                    </div>


                    <!-- Total Reviews -->

                    <div class="review-stat">

                        <span class="stat-label">

                            TOTAL REVIEWS

                        </span>

                        <strong class="review-number">

                            <%= reviewCount %>

                        </strong>

                        <p>

                            <%= reviewCount == 1
                                ? "Customer review"
                                : "Customer reviews" %>

                        </p>

                    </div>

                </div>

                <p class="rating-count">

                    Based on ratings submitted
                    by customers with completed orders.

                </p>

            <% } else { %>

                <div class="no-rating-box">

                    <div class="no-average-rating"
                         aria-hidden="true">

                        &#9734;

                    </div>

                    <h3>Not Rated Yet</h3>

                    <p>

                        This restaurant has not received
                        any customer reviews.

                    </p>

                </div>

            <% } %>

        </section>


        <!-- Customer Reviews Section -->

        <section class="customer-reviews">

            <div class="reviews-heading">

                <div>

                    <h2>Customer Reviews</h2>

                    <p>

                        Feedback from FoodHub customers.

                    </p>

                </div>

                <span class="total-reviews">

                    <%= reviewCount %>

                    <%= reviewCount == 1
                        ? "Review" : "Reviews" %>

                </span>

            </div>


            <!-- Empty Reviews -->

            <% if (reviews.isEmpty()) { %>

                <div class="empty-reviews">

                    <div class="empty-icon"
                         aria-hidden="true">

                        &#9734;

                    </div>

                    <% if (reviewCount == 0) { %>

                        <h3>No Reviews Yet</h3>

                        <p>

                            Be the first to share your experience
                            after completing an order from this
                            restaurant.

                        </p>

                    <% } else { %>

                        <h3>Reviews Temporarily Unavailable</h3>

                        <p>

                            Please try again later.

                        </p>

                    <% } %>

                    <a href="<%= contextPath %>/menu?restaurantId=<%= restaurant.getRestaurantId() %>"
                       class="browse-menu-btn">

                        Explore Menu &rarr;

                    </a>

                </div>

            <% } else { %>


                <!-- Display All Reviews -->

                <div class="reviews-list">

                    <% for (Review review : reviews) {

                        String reviewerName =
                            review.getUserName();

                        if (reviewerName == null ||
                            reviewerName.trim().isEmpty()) {

                            reviewerName = "FoodHub Customer";
                        }

                        reviewerName = reviewerName.trim();


                        // Reviewer profile initial

                        String initial =
                            reviewerName.substring(0, 1)
                                        .toUpperCase(Locale.ROOT);


                        // Format review date

                        String reviewDate =
                            review.getCreatedAt() != null
                            ? dateFormat.format(
                                review.getCreatedAt())
                            : "Not available";


                        // Get review text

                        String reviewText =
                            review.getReviewText();

                    %>

                    <article class="review-card">


                        <!-- Review Header -->

                        <div class="review-header">

                            <div class="reviewer-details">

                                <div class="reviewer-avatar"
                                     aria-hidden="true">

                                    <%= escapeHtml(initial) %>

                                </div>

                                <div class="reviewer-info">

                                    <h3>

                                        <%= escapeHtml(
                                            reviewerName) %>

                                    </h3>

                                    <span class="verified-order">

                                        &#10003; Verified Order

                                    </span>

                                </div>

                            </div>

                            <p class="review-date">

                                <%= escapeHtml(reviewDate) %>

                            </p>

                        </div>


                        <!-- Individual Rating -->

                        <div class="review-rating-row">

                            <div class="review-rating"
                                 role="img"
                                 aria-label="<%= review.getRating() %> out of 5 stars">

                                <% for (int i = 1; i <= 5; i++) { %>

                                    <span class="<%= i <= review.getRating()
                                        ? "filled-star"
                                        : "empty-star" %>"
                                          aria-hidden="true">

                                        &#9733;

                                    </span>

                                <% } %>

                            </div>

                            <span class="individual-score">

                                <%= review.getRating() %> / 5

                            </span>

                        </div>


                        <!-- Customer Feedback -->

                        <% if (reviewText != null &&
                               !reviewText.trim().isEmpty()) { %>

                            <p class="review-text"><%= escapeHtml(reviewText) %></p>

                        <% } else { %>

                            <p class="no-review-text">

                                Customer provided a rating
                                without written feedback.

                            </p>

                        <% } %>

                    </article>

                    <% } %>

                </div>


                <!-- Bottom Action -->

                <div class="bottom-action">

                    <p>

                        Ready to try something delicious?

                    </p>

                    <a href="<%= contextPath %>/menu?restaurantId=<%= restaurant.getRestaurantId() %>"
                       class="browse-menu-btn">

                        Explore Restaurant Menu &rarr;

                    </a>

                </div>

            <% } %>

        </section>

    </main>


    <!-- Footer -->

    <footer>

        <div class="footer-content">

            <div class="footer-brand">

                <h2>FoodHub<span>.</span></h2>

                <p>Good food, delivered.</p>

            </div>

            <div class="footer-links">

                <a href="<%= contextPath %>/restaurants">

                    Home

                </a>

                <a href="<%= contextPath %>/myOrders">

                    My Orders

                </a>

                <a href="<%= contextPath %>/cart">

                    My Carts

                </a>

                <a href="<%= contextPath %>/profile">

                    My Profile

                </a>

            </div>

        </div>

        <div class="footer-bottom">

            &copy; 2026 FoodHub. All rights reserved.

        </div>

    </footer>

</body>

</html>