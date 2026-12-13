<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="model.Order" %>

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

    String csrfToken =
        (String) session.getAttribute("csrfToken");


    // Receive orders from MyOrdersServlet

    List<Order> orders =
        (List<Order>) request.getAttribute("orders");

    if (orders == null) {

        response.sendRedirect(contextPath + "/myOrders");
        return;
    }


    // Retrieve Reorder error message

    String reorderError =
        (String) session.getAttribute("reorderError");

    session.removeAttribute("reorderError");


    // Order statistics

    Integer totalOrders =
        (Integer) request.getAttribute("totalOrders");

    Integer activeOrders =
        (Integer) request.getAttribute("activeOrders");

    Integer deliveredOrders =
        (Integer) request.getAttribute("deliveredOrders");

    Integer cancelledOrders =
        (Integer) request.getAttribute("cancelledOrders");


    // Format order date

    SimpleDateFormat dateFormat =
        new SimpleDateFormat("dd MMM yyyy, hh:mm a");
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>My Orders | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/myOrders.css?v=4">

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

            <a href="<%= contextPath %>/myOrders"
               class="active-link"
               aria-current="page">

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


    <!-- Main Container -->

    <main class="orders-container">


        <!-- Compact Page Heading -->

        <div class="page-heading">

            <span class="section-label">

                YOUR FOOD JOURNEY

            </span>

            <h1>My Orders</h1>

            <p>View and manage your food orders.</p>

        </div>


        <!-- Cancellation Success Message -->

        <% if ("true".equals(
               request.getParameter("cancelled"))) { %>

            <div class="cancel-success" role="status">

                &#10003; Your order has been cancelled successfully!

            </div>

        <% } %>


        <!-- Review Success Message -->

        <% if ("true".equals(
               request.getParameter("reviewed"))) { %>

            <div class="review-success" role="status">

                <strong>

                    &#10003; Review submitted successfully!

                </strong>

                <p>

                    Thank you for sharing your food experience.

                </p>

            </div>

        <% } %>


        <!-- Review Error Message -->

        <% if ("notDelivered".equals(
               request.getParameter("error"))) { %>

            <div class="reorder-error" role="alert">

                You can only review delivered orders.

            </div>

        <% } %>


        <!-- Reorder Error Message -->

        <% if (reorderError != null &&
               !reorderError.isEmpty()) { %>

            <div class="reorder-error" role="alert">

                <%= escapeHtml(reorderError) %>

            </div>

        <% } %>


        <!-- Order Statistics -->

        <section class="stats-grid"
                 aria-label="Order statistics">


            <!-- Total Orders -->

            <div class="stat-card total-stat">

                <div class="stat-icon"
                     aria-hidden="true">

                    &#128203;

                </div>

                <div class="stat-info">

                    <h3>Total Orders</h3>

                    <strong><%= totalOrders %></strong>

                </div>

            </div>


            <!-- Active Orders -->

            <div class="stat-card active-stat">

                <div class="stat-icon"
                     aria-hidden="true">

                    &#9203;

                </div>

                <div class="stat-info">

                    <h3>Active Orders</h3>

                    <strong><%= activeOrders %></strong>

                </div>

            </div>


            <!-- Delivered Orders -->

            <div class="stat-card delivered-stat">

                <div class="stat-icon"
                     aria-hidden="true">

                    &#10003;

                </div>

                <div class="stat-info">

                    <h3>Delivered</h3>

                    <strong><%= deliveredOrders %></strong>

                </div>

            </div>


            <!-- Cancelled Orders -->

            <div class="stat-card cancelled-stat">

                <div class="stat-icon"
                     aria-hidden="true">

                    &#10005;

                </div>

                <div class="stat-info">

                    <h3>Cancelled</h3>

                    <strong><%= cancelledOrders %></strong>

                </div>

            </div>

        </section>


        <!-- Order History -->

        <section class="orders-section">

            <div class="history-heading">

                <div>

                    <h2>Order History</h2>

                    <p>All your food orders in one place.</p>

                </div>

                <span class="history-count">

                    <%= orders.size() %>

                    <%= orders.size() == 1
                        ? "order" : "orders" %>

                </span>

            </div>


            <% if (orders.isEmpty()) { %>


                <!-- Empty Orders -->

                <div class="empty-orders">

                    <div class="empty-icon"
                         aria-hidden="true">

                        &#128722;

                    </div>

                    <h2>No Orders Yet</h2>

                    <p>

                        You haven't placed any orders.
                        Explore our restaurants and order
                        your favourite food!

                    </p>

                    <a href="<%= contextPath %>/restaurants"
                       class="browse-btn">

                        Browse Restaurants &rarr;

                    </a>

                </div>


            <% } else { %>


                <div class="orders-list">

                    <%
                        for (Order order : orders) {

                            String status =
                                order.getOrderStatus();

                            String statusClass = "unknown";

                            if ("PLACED".equals(status)) {

                                statusClass = "placed";

                            } else if ("CONFIRMED".equals(status)) {

                                statusClass = "confirmed";

                            } else if ("PREPARING".equals(status)) {

                                statusClass = "preparing";

                            } else if ("OUT_FOR_DELIVERY".equals(status)) {

                                statusClass = "out-for-delivery";

                            } else if ("DELIVERED".equals(status)) {

                                statusClass = "delivered";

                            } else if ("CANCELLED".equals(status)) {

                                statusClass = "cancelled";
                            }


                            String formattedDate =
                                order.getCreatedAt() == null
                                ? "Not available"
                                : dateFormat.format(
                                    order.getCreatedAt());


                            String restaurantName =
                                order.getRestaurantName();

                            if (restaurantName == null ||
                                restaurantName.trim().isEmpty()) {

                                restaurantName =
                                    "Restaurant #" +
                                    order.getRestaurantId();
                            }


                            String paymentStatus =
                                order.getPaymentStatus();

                            String paymentClass = "payment-neutral";

                            if ("PAID".equals(paymentStatus)) {

                                paymentClass = "payment-paid";

                            } else if ("PENDING".equals(paymentStatus)) {

                                paymentClass = "payment-pending";

                            } else if ("FAILED".equals(paymentStatus)) {

                                paymentClass = "payment-failed";
                            }
                    %>


                    <!-- Individual Order Card -->

                    <article class="order-card">


                        <!-- Order Header -->

                        <div class="order-header">

                            <div class="restaurant-heading">

                                <div class="restaurant-icon"
                                     aria-hidden="true">

                                    &#127860;

                                </div>

                                <div class="restaurant-info">

                                    <h3>

                                        <%= escapeHtml(
                                            restaurantName) %>

                                    </h3>

                                    <p>

                                        Order #<%= order.getOrderId() %>

                                    </p>

                                    <p class="order-date">

                                        <%= formattedDate %>

                                    </p>

                                </div>

                            </div>


                            <!-- Order Status -->

                            <span class="status-badge <%= statusClass %>">

                                <%= escapeHtml(
                                    status == null
                                    ? "Unknown"
                                    : status.replace("_", " ")) %>

                            </span>

                        </div>


                        <!-- Order Information -->

                        <div class="order-information">


                            <!-- Delivery Address -->

                            <div class="info-row address-row">

                                <span>Delivery Address</span>

                                <strong>

                                    <%= escapeHtml(
                                        order.getDeliveryAddress()) %>

                                </strong>

                            </div>


                            <!-- Payment Method -->

                            <div class="info-row">

                                <span>Payment Method</span>

                                <strong>

                                    <%= "COD".equals(
                                        order.getPaymentMethod())
                                        ? "Cash on Delivery"
                                        : escapeHtml(
                                            order.getPaymentMethod()) %>

                                </strong>

                            </div>


                            <!-- Payment Status -->

                            <div class="info-row">

                                <span>Payment Status</span>

                                <strong class="payment-status <%= paymentClass %>">

                                    <%= escapeHtml(paymentStatus) %>

                                </strong>

                            </div>


                            <!-- Delivery Fee -->

                            <div class="info-row">

                                <span>Delivery Fee</span>

                                <strong>

                                    ₹<%= order.getDeliveryFee() %>

                                </strong>

                            </div>

                        </div>


                        <!-- Order Footer -->

                        <div class="order-footer">


                            <!-- Total Amount -->

                            <div class="order-total">

                                <span>Total Amount</span>

                                <h3>

                                    ₹<%= order.getTotalAmount() %>

                                </h3>

                            </div>


                            <!-- Order Actions -->

                            <div class="order-actions">


                                <!-- View Order Details -->

                                <a href="<%= contextPath %>/orderDetails?orderId=<%= order.getOrderId() %>"
                                   class="details-btn">

                                    View Details

                                </a>


                                <% if ("DELIVERED".equals(status)) { %>


                                    <!-- Rate and Review -->

                                    <a href="<%= contextPath %>/review?orderId=<%= order.getOrderId() %>"
                                       class="review-btn">

                                        &#9733; Rate &amp; Review

                                    </a>


                                    <!-- Reorder Form -->

                                    <form action="<%= contextPath %>/reorder"
                                          method="post"
                                          class="reorder-form">

                                        <input type="hidden"
                                               name="orderId"
                                               value="<%= order.getOrderId() %>">

                                        <input type="hidden"
                                               name="csrfToken"
                                               value="<%= escapeHtml(csrfToken) %>">

                                        <button type="submit"
                                                class="track-btn">

                                            Reorder

                                        </button>

                                    </form>


                                <% } else if (!"CANCELLED".equals(status)) { %>


                                    <!-- Track Active Orders -->

                                    <a href="<%= contextPath %>/trackOrder?orderId=<%= order.getOrderId() %>"
                                       class="track-btn">

                                        Track Order &rarr;

                                    </a>

                                <% } %>

                            </div>

                        </div>

                    </article>

                    <% } %>

                </div>

            <% } %>

        </section>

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