<%@ page contentType="text/html;charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="model.Cart" %>
<%@ page import="model.CartItem" %>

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


    // 2. Receive selected cart details

    Cart cart =
        (Cart) request.getAttribute("cart");

    Integer cartId =
        (Integer) request.getAttribute("cartId");

    Integer restaurantId =
        (Integer) request.getAttribute("restaurantId");

    String restaurantName =
        (String) request.getAttribute("restaurantName");

    List<CartItem> cartItems =
        (List<CartItem>) request.getAttribute("cartItems");

    BigDecimal cartTotal =
        (BigDecimal) request.getAttribute("cartTotal");

    Integer totalQuantity =
        (Integer) request.getAttribute("totalQuantity");


    // 3. Prevent direct JSP access

    if (cart == null ||
        cartId == null ||
        restaurantId == null ||
        restaurantName == null ||
        cartItems == null ||
        cartItems.isEmpty() ||
        cartTotal == null ||
        totalQuantity == null) {

        response.sendRedirect(contextPath + "/cart");
        return;
    }


    // 4. Retrieve reorder messages

    String reorderMessage =
        (String) session.getAttribute("reorderMessage");

    Integer reorderAddedQuantity =
        (Integer) session.getAttribute("reorderAddedQuantity");

    Integer reorderSkippedItems =
        (Integer) session.getAttribute("reorderSkippedItems");


    // Remove messages after retrieving them

    session.removeAttribute("reorderMessage");
    session.removeAttribute("reorderAddedQuantity");
    session.removeAttribute("reorderSkippedItems");


    // 5. Error messages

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

    <title>
        <%= escapeHtml(restaurantName) %> Cart | FoodHub
    </title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/cartDetails.css?v=4">

</head>

<body>

    <!-- ==================================
         NAVIGATION BAR
    =================================== -->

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

            <a class="cart-count"
               href="<%= contextPath %>/cart">

                &#128722; My Carts

            </a>

        </nav>

    </header>


    <!-- ==================================
         MAIN CONTAINER
    =================================== -->

    <main class="cart-container">


        <!-- Back to All Carts -->

        <a class="back-link"
           href="<%= contextPath %>/cart">

            &larr; Back to My Carts

        </a>


        <!-- Page Heading -->

        <div class="cart-heading">

            <span class="section-label">

                REVIEW YOUR ORDER

            </span>

            <h1>

                <%= escapeHtml(restaurantName) %> Cart

            </h1>

            <p class="cart-description">

                Review your food items before checkout.

            </p>

        </div>


        <!-- ==================================
             REORDER SUCCESS MESSAGE
        =================================== -->

        <% if (reorderMessage != null) { %>

            <div class="reorder-success" role="status">

                <strong>

                    &#10003;
                    <%= escapeHtml(reorderMessage) %>

                </strong>

                <% if (reorderAddedQuantity != null) { %>

                    <p>

                        <%= reorderAddedQuantity %>

                        item(s) added to your cart.

                    </p>

                <% } %>

            </div>

            <% if (reorderSkippedItems != null &&
                   reorderSkippedItems > 0) { %>

                <div class="reorder-warning" role="status">

                    <strong>

                        Some items were skipped.

                    </strong>

                    <p>

                        <%= reorderSkippedItems %>

                        item(s) could not be added.

                    </p>

                </div>

            <% } %>

        <% } %>


        <!-- Error Message -->

        <% if (!errorMessage.isEmpty()) { %>

            <div class="cart-error" role="alert">

                <%= escapeHtml(errorMessage) %>

            </div>

        <% } %>


        <!-- ==================================
             SELECTED RESTAURANT CART
        =================================== -->

        <section class="restaurant-cart-section">

            <div class="cart-layout">


                <!-- FOOD ITEMS SECTION -->

                <section class="cart-items">

                    <div class="restaurant-group">


                        <!-- Restaurant Header -->

                        <div class="restaurant-header">

                            <h3 class="restaurant-name">

                                <%= escapeHtml(
                                    restaurantName) %>

                            </h3>

                            <a class="restaurant-menu-link"
                               href="<%= contextPath %>/menu?restaurantId=<%= restaurantId %>">

                                View Menu &rarr;

                            </a>

                        </div>


                        <!-- Total Quantity -->

                        <p class="restaurant-item-count">

                            <%= totalQuantity %>

                            <%= totalQuantity == 1
                                ? "item" : "items" %>

                            in your cart

                        </p>


                        <!-- Display Food Items -->

                        <%
                            for (int i = 0;
                                 i < cartItems.size(); i++) {

                                CartItem item =
                                    cartItems.get(i);

                                String imageName =
                                    item.getImage();

                                if (imageName == null ||
                                    !imageName.matches(
                                    "[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)")) {

                                    imageName = "default.jpg";
                                }
                        %>


                        <!-- Food Card -->

                        <div class="cart-card">


                            <!-- Food Image -->

                            <img class="food-image"
                                 src="<%= contextPath %>/images/<%= escapeHtml(imageName) %>"
                                 alt="<%= escapeHtml(item.getItemName()) %>"
                                 loading="lazy"
                                 data-fallback="<%= contextPath %>/images/default.jpg"
                                 onerror="this.onerror=null;this.src=this.dataset.fallback;">


                            <!-- Food Details -->

                            <div class="food-details">

                                <h3>

                                    <%= escapeHtml(
                                        item.getItemName()) %>

                                </h3>

                                <p class="item-price">

                                    ₹<%= item.getPrice() %>

                                </p>


                                <!-- Quantity Controls -->

                                <form action="<%= contextPath %>/updateCart"
                                      method="post"
                                      class="quantity-control">


                                    <!-- Selected Cart ID -->

                                    <input type="hidden"
                                           name="cartId"
                                           value="<%= cartId %>">


                                    <!-- Selected Cart Item ID -->

                                    <input type="hidden"
                                           name="cartItemId"
                                           value="<%= item.getCartItemId() %>">


                                    <!-- Decrease Quantity -->

                                    <button type="submit"
                                            name="action"
                                            value="decrease"
                                            aria-label="Decrease quantity">

                                        -

                                    </button>


                                    <!-- Current Quantity -->

                                    <span>

                                        <%= item.getQuantity() %>

                                    </span>


                                    <!-- Increase Quantity -->

                                    <button type="submit"
                                            name="action"
                                            value="increase"
                                            aria-label="Increase quantity">

                                        +

                                    </button>

                                </form>


                                <!-- Remove Food Item -->

                                <form action="<%= contextPath %>/updateCart"
                                      method="post"
                                      class="remove-form">

                                    <input type="hidden"
                                           name="cartId"
                                           value="<%= cartId %>">

                                    <input type="hidden"
                                           name="cartItemId"
                                           value="<%= item.getCartItemId() %>">

                                    <button class="remove-btn"
                                            type="submit"
                                            name="action"
                                            value="remove">

                                        Remove

                                    </button>

                                </form>

                            </div>


                            <!-- Food Subtotal -->

                            <div class="subtotal">

                                ₹<%= item.getSubtotal() %>

                            </div>

                        </div>

                        <% } %>


                        <!-- Add More Food Items -->

                        <a class="add-more-btn"
                           href="<%= contextPath %>/menu?restaurantId=<%= restaurantId %>">

                            + Add More Items

                        </a>

                    </div>

                </section>


                <!-- ==================================
                     BILL SUMMARY
                =================================== -->

                <aside class="bill-summary">

                    <h2>Bill Details</h2>

                    <p class="bill-restaurant-name">

                        <%= escapeHtml(restaurantName) %>

                    </p>


                    <!-- Total Items -->

                    <div class="bill-row">

                        <span>Total Items</span>

                        <span>

                            <%= totalQuantity %>

                        </span>

                    </div>


                    <!-- Item Total -->

                    <div class="bill-row">

                        <span>Item Total</span>

                        <span>

                            ₹<%= cartTotal %>

                        </span>

                    </div>

                    <hr>


                    <!-- Cart Total -->

                    <div class="bill-total">

                        <span>Cart Total</span>

                        <span>

                            ₹<%= cartTotal %>

                        </span>

                    </div>


                    <!-- Delivery Fee Information -->

                    <p class="delivery-note">

                        Delivery fee added at checkout.

                    </p>


                    <!-- Checkout Selected Cart -->

                    <a class="checkout-btn"
                       href="<%= contextPath %>/checkout?cartId=<%= cartId %>">

                        Proceed to Checkout

                    </a>

                </aside>

            </div>

        </section>


        <!-- Continue Shopping -->

        <a class="continue-btn"
           href="<%= contextPath %>/restaurants">

            &larr; Continue Shopping

        </a>

    </main>


    <!-- ==================================
         FOOTER
    =================================== -->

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