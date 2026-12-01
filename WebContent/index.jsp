<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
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

    // Prevent caching

    response.setHeader("Cache-Control", "no-store");

    // Get logged-in customer name

    String userName =
        (String) session.getAttribute("userName");

    // Get CSRF token

    String csrfToken =
        (String) session.getAttribute("csrfToken");

    // Get restaurant list

    List<Restaurant> restaurants =
        (List<Restaurant>) request.getAttribute("restaurants");

    if (restaurants == null) {

        response.sendRedirect(contextPath + "/restaurants");
        return;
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
          href="<%= contextPath %>/css/home.css?v=4">

</head>

<body>

    <!-- Navigation Bar -->

    <header class="navbar">

        <div class="logo">

            FoodHub

        </div>

        <nav class="nav-links">

            <a href="<%= contextPath %>/restaurants">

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


    <!-- Hero Section -->

    <section class="hero">

        <div class="hero-content">

            <h1>Delicious Food Delivered To Your Doorstep</h1>

            <p>
                Discover your favourite restaurants and
                enjoy delicious food anytime, anywhere.
            </p>

            <a href="#restaurants"
               class="explore-btn">

                Explore Restaurants

            </a>

        </div>

    </section>


    <!-- Restaurant Section -->

    <section class="restaurant-section"
             id="restaurants">

        <h2>Popular Restaurants</h2>

        <p class="section-description">

            Discover the best restaurants near you.

        </p>

        <div class="restaurant-container">

            <% if (restaurants.isEmpty()) { %>

                <div class="empty-restaurants">

                    <h3>No Restaurants Available</h3>

                    <p>Please check again later.</p>

                </div>

            <% } else { %>

                <% for (Restaurant restaurant : restaurants) {

                    String imageName = restaurant.getImage();

                    if (imageName == null ||
                        !imageName.matches(
                            "[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)")) {

                        imageName = "default.jpg";
                    }
                %>

                <!-- Restaurant Card -->

                <div class="restaurant-card">

                    <img src="<%= contextPath %>/images/<%= imageName %>"
                         alt="<%= escapeHtml(
                             restaurant.getRestaurantName()) %>"
                         loading="lazy">

                    <div class="restaurant-info">

                        <h3 class="restaurant-name">

                            <%= escapeHtml(
                                restaurant.getRestaurantName()) %>

                        </h3>

                        <p class="description">

                            <%= escapeHtml(
                                restaurant.getDescription()) %>

                        </p>

                        <p class="address">

                            &#128205;

                            <%= escapeHtml(
                                restaurant.getAddress()) %>

                        </p>

                        <a href="<%= contextPath %>/menu?restaurantId=<%= restaurant.getRestaurantId() %>"
                           class="menu-btn">

                            View Menu

                        </a>

                    </div>

                </div>

                <% } %>

            <% } %>

        </div>

    </section>


    <!-- Logout Confirmation Popup -->

    <dialog id="logoutPopup"
            class="logout-popup">

        <div class="logout-popup-content">

            <h2>Confirm Logout</h2>

            <p>Are you sure you want to logout?</p>

            <div class="popup-buttons">

                <!-- Cancel Button -->

                <button type="button"
                        class="cancel-btn"
                        onclick="closeLogoutPopup()">

                    Cancel

                </button>

                <!-- Secure Logout Form -->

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


    <!-- Footer -->

    <footer>

        <p>&copy; 2026 FoodHub. All rights reserved.</p>

    </footer>


    <!-- JavaScript -->

    <script src="<%= contextPath %>/js/home.js?v=2"></script>

</body>

</html>