<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Restaurant" %>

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

    // Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    response.setHeader("Cache-Control", "no-store");

    String userName =
        (String) session.getAttribute("userName");

    String csrfToken =
        (String) session.getAttribute("csrfToken");

    List<Restaurant> restaurants =
        (List<Restaurant>) request.getAttribute("restaurants");

    List<String> categories =
        (List<String>) request.getAttribute("categories");

    if (restaurants == null || categories == null) {

        response.sendRedirect(contextPath + "/restaurants");
        return;
    }

    String keyword =
        (String) request.getAttribute("keyword");

    if (keyword == null) {
        keyword = "";
    }

    String selectedCategory =
        (String) request.getAttribute("selectedCategory");

    if (selectedCategory == null) {
        selectedCategory = "";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>FoodHub | Order Food Online</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/home.css?v=10">

</head>

<body>

    <!-- NAVIGATION BAR -->

    <header class="navbar">

        <a href="<%= contextPath %>/restaurants"
           class="logo">

            FoodHub<span>.</span>

        </a>

        <nav class="nav-links" aria-label="Main navigation">

            <a href="<%= contextPath %>/restaurants"
               class="active"
               aria-current="page">

                Home

            </a>

            <a href="<%= contextPath %>/myOrders">
                My Orders
            </a>

            <a href="<%= contextPath %>/cart">
                Cart
            </a>

            <a href="<%= contextPath %>/profile">
                My Profile
            </a>

            <span class="user-name">
                Hi, <%= escapeHtml(userName) %>
            </span>

            <button type="button"
                    class="logout-btn"
                    onclick="openLogoutPopup()">

                Logout

            </button>

        </nav>

    </header>


    <main>

        <!-- HERO SECTION -->

        <section class="hero">

            <div class="hero-content">

                <div class="hero-label">

                    YOUR NEXT DELICIOUS MEAL

                </div>

                <h1>

                    Good food.<br>

                    <span>Great mood.</span>

                </h1>

                <p>

                    Discover your favourite restaurants,
                    explore delicious dishes and enjoy
                    every bite from the comfort of your home.

                </p>

                <a href="#restaurants"
                   class="explore-btn">

                    Explore Restaurants &#8594;

                </a>

                <div class="hero-features">

                    <span>Multiple Restaurants</span>

                    <span>Easy Ordering</span>

                    <span>Order Tracking</span>

                </div>

            </div>

            <div class="hero-image">

                <img src="<%= contextPath %>/images/Bana.jpg"
                     alt="Delicious chicken biryani">

                <div class="hero-image-label">

                    <span>Discover</span>

                    <strong>Your next favourite dish</strong>

                </div>

            </div>

        </section>


        <!-- SERVICE FEATURES -->

        <section class="service-section">

            <div class="service-item">

                <div class="service-icon">
                    &#127860;
                </div>

                <div>

                    <h3>Discover Restaurants</h3>

                    <p>Explore different cuisines</p>

                </div>

            </div>

            <div class="service-item">

                <div class="service-icon">
                    &#128722;
                </div>

                <div>

                    <h3>Easy Ordering</h3>

                    <p>Choose your favourite dishes</p>

                </div>

            </div>

            <div class="service-item">

                <div class="service-icon">
                    &#128230;
                </div>

                <div>

                    <h3>Track Your Order</h3>

                    <p>Stay updated on order status</p>

                </div>

            </div>

        </section>


        <!-- RESTAURANT SECTION -->

        <section class="restaurant-section"
                 id="restaurants">

            <div class="section-heading">

                <span class="section-label">

                    EXPLORE FOODHUB

                </span>

                <h2>Discover Restaurants</h2>

                <p class="section-description">

                    Find something delicious for every craving.

                </p>

            </div>


            <!-- SEARCH AND CATEGORY FILTER -->

            <form action="<%= contextPath %>/restaurants#restaurants"
                  method="get"
                  class="restaurant-search">

                <div class="search-field">

                    <label for="restaurantSearch">

                        Search restaurants

                    </label>

                    <input type="search"
                           name="search"
                           id="restaurantSearch"
                           placeholder="Restaurant name, location..."
                           maxlength="100"
                           value="<%= escapeHtml(keyword) %>">

                </div>


                <div class="category-field">

                    <label for="categoryFilter">

                        Food category

                    </label>

                    <select name="category"
                            id="categoryFilter"
                            class="category-filter">

                        <option value="">
                            All Categories
                        </option>

                        <% for (String category : categories) { %>

                            <option
                                value="<%= escapeHtml(category) %>"
                                <%= category.equals(selectedCategory)
                                    ? "selected" : "" %>>

                                <%= escapeHtml(category) %>

                            </option>

                        <% } %>

                    </select>

                </div>

                <button type="submit">

                    Search &amp; Filter

                </button>

                <a href="<%= contextPath %>/restaurants#restaurants"
                   class="clear-search">

                    Clear

                </a>

            </form>


            <!-- RESTAURANT COUNT -->

            <div class="results-header">

                <p id="restaurantCount">

                    Showing <strong>
                        <%= restaurants.size() %>
                    </strong> restaurants

                    <% if (!selectedCategory.isEmpty()) { %>

                        in <strong>
                            <%= escapeHtml(selectedCategory) %>
                        </strong>

                    <% } %>

                </p>

                <span class="results-label">

                    Explore our restaurants

                </span>

            </div>


            <!-- RESTAURANT CARDS -->

            <div class="restaurant-container">

                <% if (restaurants.isEmpty()) { %>

                    <div class="empty-restaurants">

                        <div class="empty-icon">

                            &#127860;

                        </div>

                        <% if (!keyword.isEmpty() ||
                               !selectedCategory.isEmpty()) { %>

                            <h3>No Restaurants Found</h3>

                            <p>

                                No restaurants match your
                                search or selected category.

                            </p>

                            <a href="<%= contextPath %>/restaurants#restaurants"
                               class="clear-search">

                                View All Restaurants

                            </a>

                        <% } else { %>

                            <h3>No Restaurants Available</h3>

                            <p>Please check again later.</p>

                        <% } %>

                    </div>

                <% } else { %>

                    <% for (Restaurant restaurant : restaurants) {

                        String imageName = restaurant.getImage();

                        if (imageName == null ||
                            !imageName.matches(
                                "[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)")) {

                            imageName = "default.jpg";
                        }

                        double averageRating =
                            restaurant.getAverageRating();

                        int reviewCount =
                            restaurant.getReviewCount();

                        String formattedRating =
                            String.format(
                                Locale.US, "%.1f", averageRating);
                    %>

                    <article class="restaurant-card">

                        <div class="restaurant-image">

                            <img src="<%= contextPath %>/images/<%= imageName %>"
                                 alt="<%= escapeHtml(
                                     restaurant.getRestaurantName()) %>"
                                 loading="lazy">

                            <% if (reviewCount > 0) { %>

                                <span class="rating-badge"
                                      aria-label="<%= formattedRating %> out of 5 stars">

                                    &#9733; <%= formattedRating %>

                                </span>

                            <% } %>

                        </div>


                        <div class="restaurant-info">

                            <h3 class="restaurant-name">

                                <%= escapeHtml(
                                    restaurant.getRestaurantName()) %>

                            </h3>


                            <!-- RATINGS AND REVIEWS -->

                            <div class="restaurant-rating">

                                <% if (reviewCount > 0) { %>

                                    <a href="<%= contextPath %>/restaurantReviews?restaurantId=<%= restaurant.getRestaurantId() %>"
                                       class="review-count review-link">

                                        <%= reviewCount %>

                                        <%= reviewCount == 1
                                            ? "review" : "reviews" %>

                                    </a>

                                <% } else { %>

                                    <a href="<%= contextPath %>/restaurantReviews?restaurantId=<%= restaurant.getRestaurantId() %>"
                                       class="no-rating review-link">

                                        &#9734; Not rated yet

                                    </a>

                                <% } %>

                            </div>


                            <p class="description">

                                <%= escapeHtml(
                                    restaurant.getDescription()) %>

                            </p>


                            <p class="address">

                                <span>&#128205;</span>

                                <%= escapeHtml(
                                    restaurant.getAddress()) %>

                            </p>


                            <div class="card-bottom">

                                <a href="<%= contextPath %>/menu?restaurantId=<%= restaurant.getRestaurantId() %>"
                                   class="menu-btn">

                                    View Menu

                                    <span>&#8594;</span>

                                </a>

                            </div>

                        </div>

                    </article>

                    <% } %>

                <% } %>

            </div>

        </section>

    </main>


    <!-- LOGOUT CONFIRMATION POPUP -->

    <dialog id="logoutPopup"
            class="logout-popup"
            aria-labelledby="logoutTitle">

        <div class="logout-popup-content">

            <div class="logout-icon">

                &#10140;

            </div>

            <h2 id="logoutTitle">

                Confirm Logout

            </h2>

            <p>

                Are you sure you want to logout?

            </p>

            <div class="popup-buttons">

                <button type="button"
                        class="cancel-btn"
                        onclick="closeLogoutPopup()">

                    Cancel

                </button>

                <form action="<%= contextPath %>/logout"
                      method="post"
                      class="logout-form">

                    <input type="hidden"
                           name="csrfToken"
                           value="<%= escapeHtml(csrfToken) %>">

                    <button type="submit"
                            class="confirm-logout-btn">

                        Yes, Logout

                    </button>

                </form>

            </div>

        </div>

    </dialog>


    <!-- FOOTER -->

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

            <p>&copy; 2026 FoodHub. All rights reserved.</p>

        </div>

    </footer>


    <script src="<%= contextPath %>/js/home.js?v=4"></script>

</body>

</html>