<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="model.Order" %>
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


    // Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }


    String userName =
        (String) session.getAttribute("userName");

    String csrfToken =
        (String) session.getAttribute("csrfToken");


    // Receive data from ReviewServlet

    Order order =
        (Order) request.getAttribute("order");

    Review existingReview =
        (Review) request.getAttribute("existingReview");

    boolean alreadyReviewed =
        Boolean.TRUE.equals(
            request.getAttribute("alreadyReviewed"));


    // Prevent direct JSP access

    if (order == null ||
        !"DELIVERED".equals(order.getOrderStatus())) {

        response.sendRedirect(contextPath + "/myOrders");
        return;
    }


    // Restaurant name

    String restaurantName = order.getRestaurantName();

    if (restaurantName == null ||
        restaurantName.trim().isEmpty()) {

        restaurantName =
            "Restaurant #" + order.getRestaurantId();
    }


    // Error messages

    String error = request.getParameter("error");

    String errorMessage = "";

    if ("invalidRating".equals(error)) {

        errorMessage =
            "Please select a rating from 1 to 5.";

    } else if ("reviewTooLong".equals(error)) {

        errorMessage =
            "Review cannot exceed 500 characters.";

    } else if ("alreadyReviewed".equals(error)) {

        errorMessage =
            "You have already reviewed this order.";

    } else if ("reviewFailed".equals(error)) {

        errorMessage =
            "Unable to submit review. Please try again.";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Rate &amp; Review | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/review.css?v=2">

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

            <a href="<%= contextPath %>/restaurants">

                Home

            </a>

            <a href="<%= contextPath %>/myOrders"
               class="active-link">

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

    <main class="review-container">


        <!-- Back Link -->

        <a href="<%= contextPath %>/myOrders"
           class="back-link">

            &larr; Back to My Orders

        </a>


        <!-- Page Heading -->

        <div class="page-heading">

            <span class="section-label">

                SHARE YOUR EXPERIENCE

            </span>

            <h1>

                <%= alreadyReviewed
                    ? "Your Review"
                    : "Rate & Review" %>

            </h1>

            <p>

                <%= alreadyReviewed
                    ? "View your submitted rating and feedback."
                    : "Tell us about your food experience." %>

            </p>

        </div>


        <!-- Review Card -->

        <section class="review-card">


            <!-- Restaurant Information -->

            <div class="review-header">

                <div class="review-icon"
                     aria-hidden="true">

                    &#127869;

                </div>

                <div class="restaurant-info">

                    <h2>

                        <%= escapeHtml(restaurantName) %>

                    </h2>

                    <p>

                        Order #<%= order.getOrderId() %>

                    </p>

                </div>

                <span class="delivered-badge">

                    &#10003; Delivered

                </span>

            </div>


            <!-- Error Message -->

            <% if (!errorMessage.isEmpty()) { %>

                <div class="review-error" role="alert">

                    <%= escapeHtml(errorMessage) %>

                </div>

            <% } %>


            <!-- Existing Review -->

            <% if (alreadyReviewed &&
                   existingReview != null) { %>

                <div class="existing-review">


                    <!-- Existing Rating -->

                    <div class="existing-rating-box">

                        <span class="rating-label">

                            YOUR RATING

                        </span>

                        <div class="existing-stars"
                             role="img"
                             aria-label="<%= existingReview.getRating() %> out of 5 stars">

                            <% for (int i = 1; i <= 5; i++) { %>

                                <span class="<%= i <= existingReview.getRating()
                                    ? "filled-star"
                                    : "empty-star" %>"
                                      aria-hidden="true">

                                    &#9733;

                                </span>

                            <% } %>

                        </div>

                        <h3 class="rating-score">

                            <%= existingReview.getRating() %>

                            <span>/ 5</span>

                        </h3>

                    </div>


                    <!-- Existing Written Feedback -->

                    <div class="existing-feedback">

                        <h3>Your Feedback</h3>

                        <p><%= existingReview.getReviewText() == null ||
                               existingReview.getReviewText().trim().isEmpty()
                               ? "No written feedback provided."
                               : escapeHtml(existingReview.getReviewText()) %></p>

                    </div>


                    <!-- Already Reviewed Message -->

                    <div class="review-success"
                         role="status">

                        <span class="message-icon"
                              aria-hidden="true">

                            &#10003;

                        </span>

                        <div>

                            <strong>Review Submitted</strong>

                            <p>

                                You have already reviewed this order.
                                Thank you for your feedback!

                            </p>

                        </div>

                    </div>


                    <a href="<%= contextPath %>/myOrders"
                       class="submit-btn">

                        Back to My Orders

                    </a>

                </div>

            <% } else if (alreadyReviewed) { %>

                <!-- Prevent duplicate review form -->

                <div class="review-success">

                    You have already reviewed this order.

                </div>

                <a href="<%= contextPath %>/myOrders"
                   class="submit-btn">

                    Back to My Orders

                </a>

            <% } else if (csrfToken == null) { %>

                <div class="review-error" role="alert">

                    Unable to load the review form.
                    Please log in again and try again.

                </div>

                <a href="<%= contextPath %>/myOrders"
                   class="submit-btn">

                    Back to My Orders

                </a>

            <% } else { %>


                <!-- Review Form -->

                <form action="<%= contextPath %>/review"
                      method="post"
                      class="review-form">


                    <!-- Order ID -->

                    <input type="hidden"
                           name="orderId"
                           value="<%= order.getOrderId() %>">


                    <!-- CSRF Token -->

                    <input type="hidden"
                           name="csrfToken"
                           value="<%= escapeHtml(csrfToken) %>">


                    <!-- Star Rating -->

                    <fieldset class="rating-section">

                        <legend>How was your food?</legend>

                        <p class="rating-description">

                            Tap a star to rate your experience.

                        </p>


                        <div class="star-rating">


                            <!-- 5 Stars -->

                            <input type="radio"
                                   id="star5"
                                   name="rating"
                                   value="5"
                                   required>

                            <label for="star5"
                                   title="Excellent"
                                   aria-label="5 stars - Excellent">

                                &#9733;

                            </label>


                            <!-- 4 Stars -->

                            <input type="radio"
                                   id="star4"
                                   name="rating"
                                   value="4">

                            <label for="star4"
                                   title="Good"
                                   aria-label="4 stars - Good">

                                &#9733;

                            </label>


                            <!-- 3 Stars -->

                            <input type="radio"
                                   id="star3"
                                   name="rating"
                                   value="3">

                            <label for="star3"
                                   title="Average"
                                   aria-label="3 stars - Average">

                                &#9733;

                            </label>


                            <!-- 2 Stars -->

                            <input type="radio"
                                   id="star2"
                                   name="rating"
                                   value="2">

                            <label for="star2"
                                   title="Poor"
                                   aria-label="2 stars - Poor">

                                &#9733;

                            </label>


                            <!-- 1 Star -->

                            <input type="radio"
                                   id="star1"
                                   name="rating"
                                   value="1">

                            <label for="star1"
                                   title="Very Poor"
                                   aria-label="1 star - Very Poor">

                                &#9733;

                            </label>

                        </div>


                        <!-- Rating Labels -->

                        <div class="rating-scale">

                            <span>Very Poor</span>

                            <span>Excellent</span>

                        </div>


                        <p class="rating-hint">

                            Select a rating from 1 to 5 stars.

                        </p>

                    </fieldset>


                    <!-- Written Feedback -->

                    <div class="feedback-section">

                        <label for="reviewText">

                            Write your review

                            <span>(Optional)</span>

                        </label>

                        <textarea id="reviewText"
                                  name="reviewText"
                                  rows="5"
                                  maxlength="500"
                                  aria-describedby="characterHint"
                                  placeholder="Share your thoughts about food quality, taste, packaging and overall experience..."></textarea>

                        <p class="character-hint"
                           id="characterHint">

                            Maximum 500 characters

                        </p>

                    </div>


                    <!-- Review Information -->

                    <div class="review-note">

                        <span class="note-icon"
                              aria-hidden="true">

                            &#128172;

                        </span>

                        <div>

                            <strong>Your Feedback Matters</strong>

                            <p>

                                Your feedback helps other customers
                                choose their favourite restaurants.

                                Your name, rating and feedback may
                                be displayed on the restaurant's
                                review page.

                            </p>

                        </div>

                    </div>


                    <!-- Action Buttons -->

                    <div class="form-actions">

                        <a href="<%= contextPath %>/myOrders"
                           class="cancel-link">

                            Cancel

                        </a>

                        <button type="submit"
                                class="submit-btn">

                            &#10003; Submit Review

                        </button>

                    </div>

                </form>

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

                    My Cart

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