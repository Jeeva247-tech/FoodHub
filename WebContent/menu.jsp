<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>
<%@ page import="java.util.LinkedHashSet" %>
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

    String added = request.getParameter("added");

    String error = request.getParameter("error");

    String errorMessage = "";

    // Cart Error Messages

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
          href="<%= contextPath %>/css/menu.css?v=3">

</head>

<body>

    <!-- Navigation Bar -->

    <nav class="navbar">

        <a class="logo"
           href="<%= contextPath %>/restaurants">
            FoodHub
        </a>

        <div class="nav-links">

            <a href="<%= contextPath %>/restaurants">
                Home
            </a>

            <span>
                Hi, <%= escapeHtml(userName) %>
            </span>

            <!-- Cart Navigation -->

            <a class="cart-btn"
               href="<%= contextPath %>/cart">

                Cart

            </a>

        </div>

    </nav>


    <!-- Restaurant Details -->

    <section class="restaurant-banner">

        <a class="back-btn"
           href="<%= contextPath %>/restaurants">

            &larr; All Restaurants

        </a>

        <h1>

            <%= escapeHtml(restaurant.getRestaurantName()) %>

        </h1>

        <p>

            <%= escapeHtml(restaurant.getDescription()) %>

        </p>

        <p class="address">

            <%= escapeHtml(restaurant.getAddress()) %>

        </p>

    </section>


    <!-- Menu Section -->

    <main class="menu-container">


        <!-- Success Message -->

        <% if ("true".equals(added)) { %>

            <div class="cart-success" role="status">

                Item added to cart successfully!

                <a href="<%= contextPath %>/cart">

                    View Cart &rarr;

                </a>

            </div>

        <% } %>


        <!-- Error Message -->

        <% if (!errorMessage.isEmpty()) { %>

            <div class="cart-error" role="alert">

                <%= escapeHtml(errorMessage) %>

            </div>

        <% } %>


        <!-- Menu Heading -->

        <div class="menu-heading">

            <h2>Explore Our Menu</h2>

            <span id="itemCount">

                <%= menus.size() %> Items

            </span>

        </div>


        <!-- Search Food -->

        <input type="text"
               id="foodSearch"
               placeholder="Search food items..."
               oninput="filterMenu()">


        <!-- Category Filter -->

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

                    if (category != null) {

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


        <!-- Dynamic Food Items -->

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

            <div class="food-card"
                 data-category="<%= escapeHtml(menu.getCategory()) %>">


                <!-- Food Details -->

                <div class="food-details">

                    <span class="category">

                        <%= escapeHtml(menu.getCategory()) %>

                    </span>

                    <h3 class="food-name">

                        <%= escapeHtml(menu.getItemName()) %>

                    </h3>

                    <h4 class="price">

                        ₹<%= String.format(
                            java.util.Locale.US,
                            "%.2f", menu.getPrice()) %>

                    </h4>

                    <p class="description">

                        <%= escapeHtml(menu.getDescription()) %>

                    </p>

                </div>


                <!-- Food Image -->

                <div class="food-image">

                    <img
                        src="<%= contextPath %>/images/<%= escapeHtml(imageName) %>"
                        alt="<%= escapeHtml(menu.getItemName()) %>"
                        data-fallback="<%= contextPath %>/images/default.jpg"
                        onerror="this.onerror=null;this.src=this.dataset.fallback;">


                    <!-- Add To Cart Form -->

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

                            ADD +

                        </button>

                    </form>

                </div>

            </div>

            <% } %>

        </div>


        <!-- No Search Results -->

        <p id="noResults" hidden>

            No food items found.

        </p>

    </main>


    <!-- Footer -->

    <footer>

        FoodHub | Your Favourite Food Destination

    </footer>


    <!-- JavaScript -->

    <script src="<%= contextPath %>/js/menu.js?v=3"></script>

</body>

</html>