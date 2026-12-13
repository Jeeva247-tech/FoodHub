<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>
<%@ page import="java.util.LinkedHashSet" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Menu" %>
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

    response.setHeader("Cache-Control", "no-store");

    String userName =
        (String) session.getAttribute("userName");

    if (userName == null ||
        session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    Restaurant restaurant =
        (Restaurant) request.getAttribute("restaurant");

    List<Menu> menus =
        (List<Menu>) request.getAttribute("menus");

    if (restaurant == null || menus == null) {

        response.sendRedirect(contextPath + "/restaurants");
        return;
    }

    double averageRating =
        restaurant.getAverageRating();

    int reviewCount =
        restaurant.getReviewCount();

    String formattedRating =
        String.format(Locale.US, "%.1f", averageRating);

    String restaurantImage = restaurant.getImage();

    if (restaurantImage == null ||
        !restaurantImage.matches(
            "[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)")) {

        restaurantImage = "default.jpg";
    }

    String added = request.getParameter("added");

    String error = request.getParameter("error");

    String errorMessage = "";

    if ("cartFailed".equals(error)) {

        errorMessage =
            "Unable to create your cart. Please try again.";

    } else if ("addFailed".equals(error)) {

        errorMessage =
            "Unable to add food. Please try again.";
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
        | FoodHub
    </title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/menu.css?v=5">

</head>

<body>

    <!-- NAVIGATION BAR -->

    <header class="navbar">

        <a class="logo"
           href="<%= contextPath %>/restaurants">

            FoodHub<span>.</span>

        </a>

        <nav class="nav-links"
             aria-label="Main navigation">

            <a href="<%= contextPath %>/restaurants">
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

            <a class="cart-btn"
               href="<%= contextPath %>/cart">

                &#128722; My Cart

            </a>

        </nav>

    </header>


    <!-- RESTAURANT BANNER -->

    <section class="restaurant-banner">

        <div class="banner-content">

            <a class="back-btn"
               href="<%= contextPath %>/restaurants">

                &larr; All Restaurants

            </a>

            <span class="banner-label">

                EXPLORE OUR RESTAURANT

            </span>

            <h1>

                <%= escapeHtml(
                    restaurant.getRestaurantName()) %>

            </h1>

            <p class="restaurant-description">

                <%= escapeHtml(
                    restaurant.getDescription()) %>

            </p>

            <p class="address">

                &#128205;

                <%= escapeHtml(
                    restaurant.getAddress()) %>

            </p>


            <!-- RATINGS AND REVIEWS -->

            <div class="menu-restaurant-rating">

                <% if (reviewCount > 0) { %>

                    <span class="menu-rating-badge"
                          aria-label="<%= formattedRating %> out of 5 stars">

                        &#9733; <%= formattedRating %>

                    </span>

                    <span class="menu-review-count">

                        <%= reviewCount %>

                        <%= reviewCount == 1
                            ? "review" : "reviews" %>

                    </span>

                <% } else { %>

                    <span class="menu-no-rating">

                        &#9734; Not rated yet

                    </span>

                <% } %>

                <a href="<%= contextPath %>/restaurantReviews?restaurantId=<%= restaurant.getRestaurantId() %>"
                   class="view-reviews-btn">

                    View Reviews &rarr;

                </a>

            </div>

        </div>


        <!-- RESTAURANT IMAGE -->

        <div class="banner-image">

            <img src="<%= contextPath %>/images/<%= escapeHtml(restaurantImage) %>"
                 alt="<%= escapeHtml(restaurant.getRestaurantName()) %>"
                 data-fallback="<%= contextPath %>/images/default.jpg"
                 onerror="this.onerror=null;this.src=this.dataset.fallback;">

        </div>

    </section>


    <!-- MENU SECTION -->

    <main class="menu-container">

        <!-- SUCCESS MESSAGE -->

        <% if ("true".equals(added)) { %>

            <div class="cart-success" role="status">

                <span>

                    &#10003; Item added to cart successfully!

                </span>

                <a href="<%= contextPath %>/cart">

                    View Cart &rarr;

                </a>

            </div>

        <% } %>


        <!-- ERROR MESSAGE -->

        <% if (!errorMessage.isEmpty()) { %>

            <div class="cart-error" role="alert">

                <%= escapeHtml(errorMessage) %>

            </div>

        <% } %>


        <!-- MENU HEADING -->

        <div class="menu-heading">

            <div>

                <span class="section-label">

                    FIND YOUR FAVOURITE DISH

                </span>

                <h2>Explore Our Menu</h2>

                <p class="section-description">

                    Delicious choices for every craving.

                </p>

            </div>

            <span id="itemCount"
                  aria-live="polite">

                <%= menus.size() %> Items

            </span>

        </div>


        <!-- SEARCH AND CATEGORY FILTER -->

        <div class="menu-filters">

            <div class="search-field">

                <label for="foodSearch">

                    Search food

                </label>

                <input type="search"
                       id="foodSearch"
                       placeholder="Search your favourite food..."
                       oninput="filterMenu()">

            </div>


            <div class="category-field">

                <label for="categoryFilter">

                    Food category

                </label>

                <select id="categoryFilter"
                        onchange="filterMenu()">

                    <option value="all">

                        All Categories

                    </option>

                    <%
                        Set<String> categories =
                            new LinkedHashSet<>();

                        for (int i = 0; i < menus.size(); i++) {

                            String category =
                                menus.get(i).getCategory();

                            if (category != null &&
                                !category.trim().isEmpty()) {

                                categories.add(category);
                            }
                        }

                        for (String category : categories) {
                    %>

                        <option value="<%= escapeHtml(category) %>">

                            <%= escapeHtml(category) %>

                        </option>

                    <% } %>

                </select>

            </div>

        </div>


        <!-- DYNAMIC FOOD ITEMS -->

        <div class="menu-list">

            <%
                for (int i = 0; i < menus.size(); i++) {

                    Menu menu = menus.get(i);

                    String imageName = menu.getImage();

                    if (imageName == null ||
                        !imageName.matches(
                            "[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)")) {

                        imageName = "default.jpg";
                    }
            %>

            <article class="food-card"
                     data-category="<%= escapeHtml(menu.getCategory()) %>">

                <!-- FOOD DETAILS -->

                <div class="food-details">

                    <span class="category">

                        <%= escapeHtml(menu.getCategory()) %>

                    </span>

                    <h3 class="food-name">

                        <%= escapeHtml(menu.getItemName()) %>

                    </h3>

                    <h4 class="price">

                        ₹<%= String.format(
                            Locale.US,
                            "%.2f", menu.getPrice()) %>

                    </h4>

                    <p class="description">

                        <%= escapeHtml(menu.getDescription()) %>

                    </p>

                </div>


                <!-- FOOD IMAGE -->

                <div class="food-image">

                    <img src="<%= contextPath %>/images/<%= escapeHtml(imageName) %>"
                         alt="<%= escapeHtml(menu.getItemName()) %>"
                         loading="lazy"
                         data-fallback="<%= contextPath %>/images/default.jpg"
                         onerror="this.onerror=null;this.src=this.dataset.fallback;">


                    <!-- ADD TO CART FORM -->

                    <form action="<%= contextPath %>/addToCart"
                          method="post">

                        <input type="hidden"
                               name="menuId"
                               value="<%= menu.getMenuId() %>">

                        <input type="hidden"
                               name="restaurantId"
                               value="<%= restaurant.getRestaurantId() %>">

                        <button type="submit"
                                class="add-btn">

                            Add to Cart <span>+</span>

                        </button>

                    </form>

                </div>

            </article>

            <% } %>

        </div>


        <!-- NO SEARCH RESULTS -->

        <div id="noResults"
             <%= menus.isEmpty() ? "" : "hidden" %>>

            <div class="empty-icon">

                &#127860;

            </div>

            <h3>No Food Items Found</h3>

            <p>Try another food name or category.</p>

        </div>

    </main>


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

            &copy; 2026 FoodHub. All rights reserved.

        </div>

    </footer>


    <!-- JAVASCRIPT -->

    <script src="<%= contextPath %>/js/menu.js?v=4"></script>

</body>

</html>