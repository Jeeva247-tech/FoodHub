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

    // Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    String userName =
        (String) session.getAttribute("userName");

    // Receive details from CheckoutServlet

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

    Integer restaurantCount =
        (Integer) request.getAttribute("restaurantCount");

    // Prevent direct access to JSP

    if (cartItems == null || cartItems.isEmpty()) {

        response.sendRedirect(contextPath + "/checkout");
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

    <title>FoodHub | Checkout</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/checkout.css?v=2">

</head>

<body>

    <!-- Navigation Bar -->

    <header class="navbar">

        <a href="<%= contextPath %>/restaurants"
           class="logo">

            FoodHub

        </a>

        <nav>

            <a href="<%= contextPath %>/restaurants">
                Home
            </a>

            <span class="user-name">

                Hi, <%= escapeHtml(userName) %>

            </span>

            <a href="<%= contextPath %>/cart"
               class="cart-link">

                Cart (<%= totalQuantity %>)

            </a>

        </nav>

    </header>

    <!-- Main Checkout Container -->

    <main class="checkout-container">

        <div class="checkout-heading">

            <h1>Checkout</h1>

            <p>Complete your delivery and payment details.</p>

        </div>

        <!-- Display Error Message -->

        <% if (!errorMessage.isEmpty()) { %>

            <div class="checkout-error" role="alert">

                <%= escapeHtml(errorMessage) %>

            </div>

        <% } %>

        <!-- Checkout Form -->

        <form action="<%= contextPath %>/placeOrder"
              method="post"
              class="checkout-layout">

            <!-- Left Section -->

            <div class="checkout-details">

                <!-- Delivery Address -->

                <section class="checkout-card">

                    <h2>1. Delivery Address</h2>

                    <div class="form-group">

                        <label for="fullName">
                            Full Name
                        </label>

                        <input type="text"
                               id="fullName"
                               name="fullName"
                               value="<%= escapeHtml(userName) %>"
                               placeholder="Enter your full name"
                               maxlength="100"
                               required>

                    </div>

                    <div class="form-group">

                        <label for="phone">
                            Phone Number
                        </label>

                        <input type="tel"
                               id="phone"
                               name="phone"
                               placeholder="Enter mobile number"
                               pattern="[6-9][0-9]{9}"
                               maxlength="10"
                               inputmode="numeric"
                               required>

                    </div>

                    <div class="form-group">

                        <label for="address">
                            Delivery Address
                        </label>

                        <textarea id="address"
                                  name="address"
                                  placeholder="House number, street, area"
                                  rows="4"
                                  maxlength="150"
                                  required></textarea>

                    </div>

                    <div class="form-row">

                        <div class="form-group">

                            <label for="city">
                                City
                            </label>

                            <input type="text"
                                   id="city"
                                   name="city"
                                   placeholder="Enter city"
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
                                   inputmode="numeric"
                                   pattern="[1-9][0-9]{5}"
                                   maxlength="6"
                                   required>

                        </div>

                    </div>

                </section>

                <!-- Payment Method -->

                <section class="checkout-card">

                    <h2>2. Payment Method</h2>

                    <!-- Cash on Delivery -->

                    <label class="payment-option">

                        <input type="radio"
                               name="paymentMethod"
                               value="COD"
                               checked
                               required>

                        <div>

                            <strong>Cash on Delivery</strong>

                            <p>Pay when your food arrives.</p>

                        </div>

                    </label>

                    <!-- UPI Payment -->

                    <label class="payment-option disabled">

                        <input type="radio"
                               name="paymentMethod"
                               value="UPI"
                               disabled>

                        <div>

                            <strong>UPI Payment</strong>

                            <p>Coming soon</p>

                        </div>

                    </label>

                    <!-- Card Payment -->

                    <label class="payment-option disabled">

                        <input type="radio"
                               name="paymentMethod"
                               value="CARD"
                               disabled>

                        <div>

                            <strong>Credit / Debit Card</strong>

                            <p>Coming soon</p>

                        </div>

                    </label>

                </section>

            </div>

            <!-- Right Section -->

            <aside class="order-summary">

                <h2>Order Summary</h2>

                <p class="summary-description">

                    <%= totalQuantity %> items from
                    <%= restaurantCount %> restaurant(s)

                </p>

                <%
                    int previousRestaurantId = -1;

                    for (int i = 0; i < cartItems.size(); i++) {

                        CartItem item = cartItems.get(i);

                        if (item.getRestaurantId()
                            != previousRestaurantId) {

                            if (previousRestaurantId != -1) {
                %>

                            </div>

                <%
                            }
                %>

                    <div class="restaurant-group">

                        <h3 class="restaurant-name">

                            <%= escapeHtml(
                                item.getRestaurantName()) %>

                        </h3>

                <%
                            previousRestaurantId =
                                item.getRestaurantId();
                        }
                %>

                    <div class="summary-item">

                        <div>

                            <h4>

                                <%= escapeHtml(
                                    item.getItemName()) %>

                            </h4>

                            <p>

                                ₹<%= item.getPrice() %>
                                × <%= item.getQuantity() %>

                            </p>

                        </div>

                        <strong>

                            ₹<%= item.getSubtotal() %>

                        </strong>

                    </div>

                <%
                    }

                    if (previousRestaurantId != -1) {
                %>

                    </div>

                <%
                    }
                %>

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

                    Place Order

                </button>

                <!-- Back to Cart -->

                <a href="<%= contextPath %>/cart"
                   class="back-to-cart">

                    &larr; Back to Cart

                </a>

            </aside>

        </form>

    </main>

</body>

</html>