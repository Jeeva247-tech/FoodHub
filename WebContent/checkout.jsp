<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.math.BigDecimal" %>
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

    // Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    String userName =
        (String) session.getAttribute("userName");


    // Receive selected cart details

    Integer cartId =
        (Integer) request.getAttribute("cartId");

    String restaurantName =
        (String) request.getAttribute("restaurantName");

    List<CartItem> cartItems =
        (List<CartItem>) request.getAttribute("cartItems");

    BigDecimal itemTotal =
        (BigDecimal) request.getAttribute("itemTotal");

    BigDecimal deliveryFee =
        (BigDecimal) request.getAttribute("deliveryFee");

    BigDecimal totalAmount =
        (BigDecimal) request.getAttribute("totalAmount");

    Integer totalQuantity =
        (Integer) request.getAttribute("totalQuantity");


    // Prevent direct JSP access

    if (cartId == null ||
        cartId <= 0 ||
        restaurantName == null ||
        cartItems == null ||
        cartItems.isEmpty() ||
        itemTotal == null ||
        deliveryFee == null ||
        totalAmount == null ||
        totalQuantity == null) {

        response.sendRedirect(contextPath + "/cart");
        return;
    }


    // Checkout error messages

    String checkoutError = request.getParameter("error");

    String errorMessage = "";

    if ("empty".equals(checkoutError)) {

        errorMessage =
            "Please fill in all required fields.";

    } else if ("invalidDetails".equals(checkoutError)) {

        errorMessage =
            "Please enter valid delivery details.";

    } else if ("invalidPhone".equals(checkoutError)) {

        errorMessage =
            "Please enter a valid mobile number.";

    } else if ("invalidPincode".equals(checkoutError)) {

        errorMessage =
            "Please enter a valid pincode.";

    } else if ("invalidPayment".equals(checkoutError)) {

        errorMessage =
            "Please select Cash on Delivery.";

    } else if ("orderFailed".equals(checkoutError)) {

        errorMessage =
            "Order placement failed. Please try again.";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Checkout | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/checkout.css?v=5">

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

            <a href="<%= contextPath %>/myOrders">
                My Orders
            </a>

            <a href="<%= contextPath %>/profile">
                My Profile
            </a>

            <span class="user-name">

                Hi, <%= escapeHtml(userName) %>

            </span>

            <a class="cart-link"
               href="<%= contextPath %>/cart">

                &#128722; My Carts

            </a>

        </nav>

    </header>


    <!-- Main Checkout Container -->

    <main class="checkout-container">

        <!-- Back to Cart -->

        <a class="back-link"
           href="<%= contextPath %>/cartDetails?cartId=<%= cartId %>">

            &larr; Back to Cart

        </a>


        <!-- Compact Page Heading -->

        <div class="checkout-heading">

            <span class="section-label">
                FINAL STEP
            </span>

            <h1>Checkout</h1>

            <p>

                Ordering from

                <strong>

                    <%= escapeHtml(restaurantName) %>

                </strong>

            </p>

            <p>
                Complete your delivery and payment details.
            </p>

        </div>


        <!-- Checkout Progress -->

        <div class="checkout-progress"
             aria-label="Checkout progress">

            <div class="progress-step completed">

                <span class="step-number">
                    &#10003;
                </span>

                <span>Cart</span>

            </div>

            <div class="progress-line completed-line"></div>

            <div class="progress-step active"
                 aria-current="step">

                <span class="step-number">2</span>

                <span>Checkout</span>

            </div>

            <div class="progress-line"></div>

            <div class="progress-step">

                <span class="step-number">3</span>

                <span>Confirmation</span>

            </div>

        </div>


        <!-- Error Message -->

        <% if (!errorMessage.isEmpty()) { %>

            <div class="checkout-error" role="alert">

                <%= escapeHtml(errorMessage) %>

            </div>

        <% } %>


        <!-- Checkout Form -->

        <form action="<%= contextPath %>/placeOrder"
              method="post"
              class="checkout-layout">

            <input type="hidden"
                   name="cartId"
                   value="<%= cartId %>">


            <!-- Left Section -->

            <div class="checkout-details">


                <!-- Delivery Address -->

                <section class="checkout-card">

                    <div class="card-heading">

                        <span class="card-icon"
                              aria-hidden="true">

                            &#128205;

                        </span>

                        <div>

                            <h2>Delivery Address</h2>

                            <p>
                                Where should we deliver your food?
                            </p>

                        </div>

                    </div>


                    <!-- Full Name -->

                    <div class="form-group">

                        <label for="fullName">
                            Full Name
                        </label>

                        <input type="text"
                               id="fullName"
                               name="fullName"
                               value="<%= escapeHtml(userName) %>"
                               placeholder="Enter your full name"
                               autocomplete="name"
                               maxlength="100"
                               required>

                    </div>


                    <!-- Phone Number -->

                    <div class="form-group">

                        <label for="phone">
                            Phone Number
                        </label>

                        <input type="tel"
                               id="phone"
                               name="phone"
                               placeholder="Enter 10-digit mobile number"
                               autocomplete="tel-national"
                               pattern="[6-9][0-9]{9}"
                               maxlength="10"
                               inputmode="numeric"
                               required>

                    </div>


                    <!-- Delivery Address -->

                    <div class="form-group">

                        <label for="address">
                            Delivery Address
                        </label>

                        <textarea id="address"
                                  name="address"
                                  placeholder="House number, street, area"
                                  autocomplete="street-address"
                                  rows="4"
                                  maxlength="150"
                                  required></textarea>

                    </div>


                    <!-- City and Pincode -->

                    <div class="form-row">

                        <div class="form-group">

                            <label for="city">
                                City
                            </label>

                            <input type="text"
                                   id="city"
                                   name="city"
                                   placeholder="Enter city"
                                   autocomplete="address-level2"
                                   maxlength="50"
                                   required>

                        </div>

                        <div class="form-group">

                            <label for="pincode">
                                Pincode
                            </label>

                            <input type="text"
                                   id="pincode"
                                   name="pincode"
                                   placeholder="Enter pincode"
                                   autocomplete="postal-code"
                                   inputmode="numeric"
                                   pattern="[1-9][0-9]{5}"
                                   maxlength="6"
                                   required>

                        </div>

                    </div>

                </section>


                <!-- Payment Method -->

                <section class="checkout-card">

                    <div class="card-heading">

                        <span class="card-icon"
                              aria-hidden="true">

                            &#128179;

                        </span>

                        <div>

                            <h2>Payment Method</h2>

                            <p>
                                Choose your preferred payment method.
                            </p>

                        </div>

                    </div>


                    <!-- Cash on Delivery -->

                    <label class="payment-option">

                        <input type="radio"
                               name="paymentMethod"
                               value="COD"
                               checked
                               required>

                        <div class="payment-details">

                            <strong>Cash on Delivery</strong>

                            <p>Pay when your food arrives.</p>

                        </div>

                        <span class="payment-icon"
                              aria-hidden="true">

                            &#128181;

                        </span>

                    </label>


                    <!-- UPI Payment -->

                    <label class="payment-option disabled">

                        <input type="radio"
                               name="paymentMethod"
                               value="UPI"
                               disabled>

                        <div class="payment-details">

                            <strong>UPI Payment</strong>

                            <p>Pay using your UPI application.</p>

                        </div>

                        <span class="coming-soon">
                            Coming soon
                        </span>

                    </label>


                    <!-- Card Payment -->

                    <label class="payment-option disabled">

                        <input type="radio"
                               name="paymentMethod"
                               value="CARD"
                               disabled>

                        <div class="payment-details">

                            <strong>Credit / Debit Card</strong>

                            <p>Pay using your bank card.</p>

                        </div>

                        <span class="coming-soon">
                            Coming soon
                        </span>

                    </label>

                </section>

            </div>


            <!-- Right Section -->

            <aside class="order-summary">

                <h2>Order Summary</h2>

                <p class="summary-description">

                    <%= totalQuantity %>

                    <%= totalQuantity == 1
                        ? "item" : "items" %>

                    in your order

                </p>


                <!-- Selected Restaurant -->

                <div class="restaurant-group">

                    <h3 class="restaurant-name">

                        &#127860;

                        <%= escapeHtml(restaurantName) %>

                    </h3>


                    <!-- Display Cart Items -->

                    <%
                        for (int i = 0;
                             i < cartItems.size(); i++) {

                            CartItem item = cartItems.get(i);
                    %>

                    <div class="summary-item">

                        <div>

                            <h4>

                                <%= escapeHtml(
                                    item.getItemName()) %>

                            </h4>

                            <p>

                                ₹<%= item.getPrice() %>

                                &times;

                                <%= item.getQuantity() %>

                            </p>

                        </div>

                        <strong>

                            ₹<%= item.getSubtotal() %>

                        </strong>

                    </div>

                    <% } %>

                </div>


                <!-- Bill Details -->

                <div class="bill-details">

                    <h3>Bill Details</h3>

                    <div class="bill-row">

                        <span>Item Total</span>

                        <span>₹<%= itemTotal %></span>

                    </div>

                    <div class="bill-row">

                        <span>Delivery Fee</span>

                        <span>₹<%= deliveryFee %></span>

                    </div>

                    <div class="bill-row total">

                        <strong>To Pay</strong>

                        <strong>₹<%= totalAmount %></strong>

                    </div>

                </div>


                <!-- Place Order Button -->

                <button type="submit"
                        class="place-order-btn">

                    Place Order &middot; ₹<%= totalAmount %>

                </button>


                <!-- Payment Information -->

                <p class="payment-note">

                    &#10003; Pay on delivery

                </p>


                <!-- Back to Selected Cart -->

                <a href="<%= contextPath %>/cartDetails?cartId=<%= cartId %>"
                   class="back-to-cart">

                    &larr; Back to Cart

                </a>

            </aside>

        </form>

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