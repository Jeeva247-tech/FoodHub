<%@ page contentType="text/html;charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="model.Cart" %>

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

    // 1. Check customer login

    if (userName == null ||
        session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    // 2. Receive cart summaries from CartServlet

    List<Cart> carts =
        (List<Cart>) request.getAttribute("carts");

    Map<Integer, String> restaurantNamesMap =
        (Map<Integer, String>)
        request.getAttribute("restaurantNamesMap");

    Map<Integer, BigDecimal> cartTotalsMap =
        (Map<Integer, BigDecimal>)
        request.getAttribute("cartTotalsMap");

    Map<Integer, Integer> cartQuantityMap =
        (Map<Integer, Integer>)
        request.getAttribute("cartQuantityMap");

    Integer totalQuantity =
        (Integer) request.getAttribute("totalQuantity");

    Integer restaurantCount =
        (Integer) request.getAttribute("restaurantCount");

    // 3. Prevent direct JSP access

    if (carts == null ||
        restaurantNamesMap == null ||
        cartTotalsMap == null ||
        cartQuantityMap == null ||
        totalQuantity == null ||
        restaurantCount == null) {

        response.sendRedirect(contextPath + "/cart");
        return;
    }

    // 4. Error messages

    String error = request.getParameter("error");

    String errorMessage = "";

    if ("updateFailed".equals(error)) {

        errorMessage =
            "Unable to update cart. Please try again.";

    } else if ("maxQuantity".equals(error)) {

        errorMessage =
            "Maximum quantity is 99 per item.";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>My Carts | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/cart.css?v=7">

</head>

<body>

    <!-- Navigation Bar -->

   <header class="navbar">

    <a class="logo"
       href="<%= contextPath %>/restaurants">

        FoodHub<span>.</span>

    </a>

    <nav class="nav-links">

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

        <span class="cart-count">

            &#128722; Cart (<%= totalQuantity %>)

        </span>

    </nav>

</header>
        


    <!-- Main Cart Container -->

<div class="cart-heading">

    <span class="section-label">
        YOUR FAVOURITE FOOD
    </span>

    <h1>My Carts</h1>

    <p class="cart-description">

        <%= totalQuantity %>

        <%= totalQuantity == 1
            ? "item" : "items" %>

        from

        <%= restaurantCount %>

        <%= restaurantCount == 1
            ? "restaurant" : "restaurants" %>

    </p>

</div>
               


        <!-- Error Message -->

        <% if (!errorMessage.isEmpty()) { %>

            <div class="cart-error" role="alert">

                <%= escapeHtml(errorMessage) %>

            </div>

        <% } %>


        <!-- Empty Cart -->

        <% if (carts.isEmpty()) { %>

            <div class="empty-cart">

                <div class="empty-cart-icon">
                    &#128722;
                </div>

                <h2>Your cart is empty!</h2>

                <p>
                    Add your favourite food items to continue.
                </p>

                <a class="browse-btn"
                   href="<%= contextPath %>/restaurants">

                    Browse Restaurants

                </a>

            </div>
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

        <% } else { %>


            <!-- Restaurant Cart List -->

            <div class="restaurant-cart-list">

                <%
                    for (int i = 0;
                         i < carts.size(); i++) {

                        Cart cart = carts.get(i);

                        int cartId = cart.getCartId();

                        String restaurantName =
                            restaurantNamesMap.get(cartId);

                        BigDecimal cartTotal =
                            cartTotalsMap.get(cartId);

                        Integer cartQuantity =
                            cartQuantityMap.get(cartId);

                        if (restaurantName == null ||
                            cartTotal == null ||
                            cartQuantity == null) {

                            continue;
                        }
                %>


                <!-- Individual Restaurant Card -->

                <section class="restaurant-cart-card">


                    <!-- Restaurant Icon -->

                    <div class="restaurant-icon">

                        &#127860;

                    </div>


                    <!-- Restaurant Details -->

                    <div class="restaurant-info">

                        <h2>

                            <%= escapeHtml(
                                restaurantName) %>

                        </h2>

                        <p class="restaurant-item-count">

                            <%= cartQuantity %>

                            <%= cartQuantity == 1
                                ? "item" : "items" %>

                            in your cart

                        </p>


                        <!-- View Restaurant Menu -->

                        <a class="view-menu-link"
                           href="<%= contextPath %>/menu?restaurantId=<%= cart.getRestaurantId() %>">

                            View Menu &rarr;

                        </a>

                    </div>


                    <!-- Restaurant Cart Total -->

                    <div class="restaurant-cart-price">

                        <span>Cart Total</span>

                        <strong>

                            ₹<%= cartTotal %>

                        </strong>

                    </div>


                    <!-- View Individual Cart -->

                    <a class="view-cart-btn"
                       href="<%= contextPath %>/cartDetails?cartId=<%= cartId %>">

                        View Cart

                        <span aria-hidden="true">
                            &rarr;
                        </span>

                    </a>

                </section>

                <% } %>

            </div>


            <!-- Cart Information -->

            <div class="cart-note">

                Each restaurant has a separate cart.
                You can review and place orders individually.

            </div>


            <!-- Continue Shopping -->

            <div class="cart-actions">

                <a class="continue-btn"
                   href="<%= contextPath %>/restaurants">

                    &larr; Continue Shopping

                </a>

            </div>

        <% } %>

    </main>


    <!-- Footer -->

    <footer>

        FoodHub | Your Favourite Food Destination

    </footer>

</body>

</html>