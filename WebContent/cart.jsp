<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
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

    if (userName == null ||
        session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    Cart cart =
        (Cart) request.getAttribute("cart");

    List<CartItem> cartItems =
        (List<CartItem>) request.getAttribute("cartItems");

    BigDecimal totalAmount =
        (BigDecimal) request.getAttribute("totalAmount");

    Integer totalQuantity =
        (Integer) request.getAttribute("totalQuantity");

    Integer restaurantCount =
        (Integer) request.getAttribute("restaurantCount");

    if (cartItems == null || totalAmount == null ||
        totalQuantity == null || restaurantCount == null) {

        response.sendRedirect(contextPath + "/cart");
        return;
    }

    // Error messages

    String error = request.getParameter("error");

    String errorMessage = "";

    if ("updateFailed".equals(error)) {

        errorMessage =
            "Unable to update quantity. Please try again.";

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

    <title>Shopping Cart | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/cart.css?v=3">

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

            <span class="cart-count">
                Cart (<%= totalQuantity %>)
            </span>

        </div>

    </nav>


    <!-- Shopping Cart -->

    <main class="cart-container">

        <h1>Your Shopping Cart</h1>

        <p class="cart-description">

            <%= totalQuantity %> items from
            <%= restaurantCount %> restaurant(s)

        </p>


        <!-- Error Message -->

        <% if (!errorMessage.isEmpty()) { %>

            <div class="cart-error" role="alert">

                <%= escapeHtml(errorMessage) %>

            </div>

        <% } %>


        <% if (cart == null || cartItems.isEmpty()) { %>

            <!-- Empty Cart -->

            <div class="empty-cart">

                <h2>Your cart is empty!</h2>

                <p>
                    Add your favourite food items to continue.
                </p>

                <a class="browse-btn"
                   href="<%= contextPath %>/restaurants">

                    Browse Restaurants

                </a>

            </div>

        <% } else { %>

            <div class="cart-layout">

                <!-- Cart Items -->

                <section class="cart-items">

                    <h2>
                        Selected Items (<%= totalQuantity %>)
                    </h2>

                    <%
                        int previousRestaurantId = -1;

                        for (int i = 0;
                             i < cartItems.size(); i++) {

                            CartItem item = cartItems.get(i);

                            // Check for a new restaurant

                            if (item.getRestaurantId()
                                    != previousRestaurantId) {

                                // Close previous restaurant group

                                if (previousRestaurantId != -1) {
                    %>

                                    </div>

                    <%
                                }
                    %>

                    <!-- Restaurant Group -->

                    <div class="restaurant-group">

                        <div class="restaurant-header">

                            <h3 class="restaurant-name">

                                <%= escapeHtml(
                                    item.getRestaurantName()) %>

                            </h3>

                            <a class="restaurant-menu-link"
                               href="<%= contextPath %>/menu?restaurantId=<%= item.getRestaurantId() %>">

                                View Menu &rarr;

                            </a>

                        </div>

                    <%
                                previousRestaurantId =
                                    item.getRestaurantId();
                            }

                            // Food image validation

                            String imageName = item.getImage();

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

                                    <input type="hidden"
                                           name="cartItemId"
                                           value="<%= item.getCartItemId() %>">


                                    <!-- Minus Button -->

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


                                    <!-- Plus Button -->

                                    <button type="submit"
                                            name="action"
                                            value="increase"
                                            aria-label="Increase quantity">

                                        +

                                    </button>

                                </form>


                                <!-- Remove Button -->

                               <form action="<%= contextPath %>/updateCart"
      method="post"
      class="remove-form">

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


                            <!-- Subtotal -->

                            <div class="subtotal">

                                ₹<%= item.getSubtotal() %>

                            </div>

                        </div>

                    <% } %>


                    <!-- Close Last Restaurant Group -->

                    <% if (previousRestaurantId != -1) { %>

                        </div>

                    <% } %>


                    <!-- Continue Shopping -->

                    <a class="continue-btn"
                       href="<%= contextPath %>/restaurants">

                        &larr; Continue Shopping

                    </a>

                </section>


                <!-- Bill Summary -->

                <aside class="bill-summary">

                    <h2>Bill Details</h2>

                    <div class="bill-row">

                        <span>Total Restaurants</span>

                        <span>
                            <%= restaurantCount %>
                        </span>

                    </div>

                    <div class="bill-row">

                        <span>Total Items</span>

                        <span>
                            <%= totalQuantity %>
                        </span>

                    </div>

                    <div class="bill-row">

                        <span>Item Total</span>

                        <span>
                            ₹<%= totalAmount %>
                        </span>

                    </div>

                    <hr>

                    <div class="bill-total">

                        <span>To Pay</span>

                        <span>
                            ₹<%= totalAmount %>
                        </span>

                    </div>


                    <!-- Checkout Button -->

                    <a href="<%= contextPath %>/checkout"
   class="checkout-btn">

    Proceed to Checkout

</a>

                </aside>

            </div>

        <% } %>

    </main>


    <!-- Footer -->

    <footer>

        FoodHub | Your Favourite Food Destination

    </footer>

</body>

</html>