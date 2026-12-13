<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.math.BigDecimal" %>

<%@ page import="model.Order" %>
<%@ page import="dao.OrderDAO" %>
<%@ page import="daoImpl.OrderDAOImpl" %>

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


    // 1. Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    int userId =
        (Integer) session.getAttribute("userId");

    String userName =
        (String) session.getAttribute("userName");


    // 2. Get recently placed order IDs

    List<Integer> placedOrderIds =
        (List<Integer>) session.getAttribute("placedOrderIds");

    if (placedOrderIds == null ||
        placedOrderIds.isEmpty()) {

        response.sendRedirect(contextPath + "/restaurants");
        return;
    }


    // 3. Retrieve order details

    OrderDAO orderDAO = new OrderDAOImpl();

    List<Order> orders = new ArrayList<>();

    BigDecimal grandTotal = BigDecimal.ZERO;

    BigDecimal totalDeliveryFee = BigDecimal.ZERO;

    for (int i = 0; i < placedOrderIds.size(); i++) {

        int orderId = placedOrderIds.get(i);

        Order order =
            orderDAO.getOrderById(orderId, userId);

        if (order != null) {

            orders.add(order);

            grandTotal = grandTotal.add(
                order.getTotalAmount());

            totalDeliveryFee = totalDeliveryFee.add(
                order.getDeliveryFee());
        }
    }


    // 4. Check whether orders exist

    if (orders.isEmpty()) {

        response.sendRedirect(contextPath + "/restaurants");
        return;
    }


    // 5. Get customer delivery details

    Order firstOrder = orders.get(0);
    String phone = firstOrder.getCustomerPhone();

String maskedPhone = phone;

if (phone != null && phone.matches("[0-9]{10}")) {

    maskedPhone = phone.substring(0, 2)
                + "XXXXXX"
                + phone.substring(8);
}


    // 6. Calculate food item total

    BigDecimal itemTotal =
        grandTotal.subtract(totalDeliveryFee);
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Order Successful | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/orderSuccess.css?v=4">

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

            <a href="<%= contextPath %>/cart"
               class="cart-link">

                &#128722; My Carts

            </a>

        </nav>

    </header>


    <!-- Main Success Container -->

    <main class="success-container">


        <!-- Success Message -->

        <section class="success-header">

            <div class="success-icon"
                 aria-hidden="true">

                &#10003;

            </div>

            <span class="section-label">

                ORDER CONFIRMATION

            </span>

            <h1>Order Placed Successfully!</h1>

            <p>

                Thank you for ordering with FoodHub.

            </p>

            <p>

                Your order has been placed.
                Track its status below.

            </p>

        </section>


        <!-- Checkout Progress -->

        <div class="checkout-progress"
             aria-label="Checkout progress">

            <div class="progress-step">

                <span class="step-number">
                    &#10003;
                </span>

                <span>Cart</span>

            </div>

            <div class="progress-line"></div>

            <div class="progress-step">

                <span class="step-number">
                    &#10003;
                </span>

                <span>Checkout</span>

            </div>

            <div class="progress-line"></div>

            <div class="progress-step"
                 aria-current="step">

                <span class="step-number">
                    &#10003;
                </span>

                <span>Confirmation</span>

            </div>

        </div>


        <!-- Order Success Layout -->

        <div class="success-layout">


            <!-- Left Section -->

            <div class="order-details-section">


                <!-- Order Details -->

                <section class="details-card">

                    <div class="card-heading">

                        <span class="card-icon"
                              aria-hidden="true">

                            &#128203;

                        </span>

                        <div>

                            <h2>Order Details</h2>

                            <p>

                                <%= orders.size() %>

                                <%= orders.size() == 1
                                    ? "restaurant order"
                                    : "restaurant orders" %>

                                placed successfully.

                            </p>

                        </div>

                    </div>


                    <!-- Display Orders -->

                    <%
                        for (int i = 0;
                             i < orders.size(); i++) {

                            Order order = orders.get(i);

                            String restaurantName =
                                order.getRestaurantName();

                            if (restaurantName == null ||
                                restaurantName.trim().isEmpty()) {

                                restaurantName =
                                    "Restaurant #" +
                                    order.getRestaurantId();
                            }

                            String orderStatus =
                                order.getOrderStatus();

                            String statusClass = "status-neutral";

                            if ("DELIVERED".equals(orderStatus)) {

                                statusClass = "status-success";

                            } else if ("CANCELLED".equals(orderStatus)) {

                                statusClass = "status-cancelled";

                            } else if ("PLACED".equals(orderStatus) ||
                                       "CONFIRMED".equals(orderStatus) ||
                                       "PREPARING".equals(orderStatus) ||
                                       "OUT_FOR_DELIVERY".equals(orderStatus)) {

                                statusClass = "status-active";
                            }
                    %>

                    <div class="order-row">

                        <div class="order-top">

                            <div class="order-info">

                                <h3>

                                    <%= escapeHtml(
                                        restaurantName) %>

                                </h3>

                                <p>

                                    Order ID:
                                    #<%= order.getOrderId() %>

                                </p>

                            </div>

                            <div class="order-amount">

                                ₹<%= order.getTotalAmount() %>

                            </div>

                        </div>


                        <!-- Order Status -->

                        <div class="order-bottom">

                            <span class="order-status <%= statusClass %>">

                                <%= escapeHtml(
                                    orderStatus == null
                                    ? "UNKNOWN"
                                    : orderStatus.replace("_", " ")) %>

                            </span>

                            <a class="track-order-btn"
                               href="<%= contextPath %>/trackOrder?orderId=<%= order.getOrderId() %>">

                                Track Order &rarr;

                            </a>

                        </div>

                    </div>

                    <% } %>

                </section>


                <!-- Delivery Details -->

                <section class="details-card">

                    <div class="card-heading">

                        <span class="card-icon"
                              aria-hidden="true">

                            &#128205;

                        </span>

                        <div>

                            <h2>Delivery Details</h2>

                            <p>Your delivery information</p>

                        </div>

                    </div>


                    <!-- Customer Name -->

                    <div class="detail-row">

                        <span>Customer Name</span>

                        <strong>

                            <%= escapeHtml(
                                firstOrder.getCustomerName()) %>

                        </strong>

                    </div>


                    <!-- Phone Number -->

<div class="detail-row">

    <span>Phone Number</span>

    <strong>

        <%= escapeHtml(maskedPhone) %>

    </strong>

</div>


                    <!-- Delivery Address -->

                    <div class="detail-row address-row">

                        <span>Delivery Address</span>

                        <strong>

                            <%= escapeHtml(
                                firstOrder.getDeliveryAddress()) %>

                        </strong>

                    </div>

                </section>

            </div>


            <!-- Right Section -->

            <aside class="payment-section">

                <section class="details-card payment-card">

                    <div class="card-heading">

                        <span class="card-icon"
                              aria-hidden="true">

                            &#128179;

                        </span>

                        <div>

                            <h2>Payment Summary</h2>

                            <p>Your order bill details</p>

                        </div>

                    </div>


                    <!-- Item Total -->

                    <div class="detail-row">

                        <span>Item Total</span>

                        <strong>

                            ₹<%= itemTotal %>

                        </strong>

                    </div>


                    <!-- Delivery Fee -->

                    <div class="detail-row">

                        <span>Delivery Fee</span>

                        <strong>

                            ₹<%= totalDeliveryFee %>

                        </strong>

                    </div>


                    <!-- Payment Method -->

                    <div class="detail-row">

                        <span>Payment Method</span>

                        <strong>

                            <%= "COD".equals(
                                firstOrder.getPaymentMethod())
                                ? "Cash on Delivery"
                                : escapeHtml(
                                    firstOrder.getPaymentMethod()) %>

                        </strong>

                    </div>


                    <!-- Payment Status -->

                    <%
                        String paymentStatus =
                            firstOrder.getPaymentStatus();

                        String paymentClass = "status-neutral";

                        if ("PAID".equals(paymentStatus)) {

                            paymentClass = "status-success";

                        } else if ("PENDING".equals(paymentStatus)) {

                            paymentClass = "status-active";

                        } else if ("FAILED".equals(paymentStatus)) {

                            paymentClass = "status-cancelled";
                        }
                    %>

                    <div class="detail-row">

                        <span>Payment Status</span>

                        <strong class="payment-status <%= paymentClass %>">

                            <%= escapeHtml(paymentStatus) %>

                        </strong>

                    </div>


                    <!-- Grand Total -->

                    <div class="grand-total">

                        <span>Total Amount</span>

                        <strong>

                            ₹<%= grandTotal %>

                        </strong>

                    </div>


                    <!-- Cash on Delivery Information -->

                    <% if ("COD".equals(firstOrder.getPaymentMethod())
                           && "PENDING".equals(paymentStatus)
                           && !"CANCELLED".equals(firstOrder.getOrderStatus())) { %>

                        <div class="payment-note">

                            &#10003; Pay when your food arrives.

                        </div>

                    <% } %>


                    <!-- Action Buttons -->

                    <div class="action-buttons">

                        <a href="<%= contextPath %>/myOrders"
                           class="my-orders-btn">

                            View My Orders &rarr;

                        </a>

                        <a href="<%= contextPath %>/restaurants"
                           class="continue-btn">

                            Continue Shopping

                        </a>

                    </div>

                </section>

            </aside>

        </div>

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