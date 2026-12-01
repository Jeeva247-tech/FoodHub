<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="model.Order" %>
<%@ page import="java.text.SimpleDateFormat" %>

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

    // Check login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");

        return;
    }

    String userName =
        (String) session.getAttribute("userName");

    // Receive data from servlet

    Order order =
        (Order) request.getAttribute("order");

    Integer currentStep =
        (Integer) request.getAttribute("currentStep");

    Boolean cancelled =
        (Boolean) request.getAttribute("cancelled");

    if (order == null ||
        currentStep == null ||
        cancelled == null) {

        response.sendRedirect(contextPath + "/myOrders");

        return;
    }

    // Format order date

    SimpleDateFormat sdf =
        new SimpleDateFormat("dd MMM yyyy, hh:mm a");

    String orderDate = order.getCreatedAt() != null
        ? sdf.format(order.getCreatedAt())
        : "Not available";

    // Order tracking stages

    String[] stages = {
        "Order Placed",
        "Order Confirmed",
        "Preparing Food",
        "Out for Delivery",
        "Delivered"
    };

    String[] descriptions = {
        "Your order has been placed successfully.",
        "The restaurant has accepted your order.",
        "The restaurant is preparing your food.",
        "Your food is on the way.",
        "Your order has been delivered successfully."
    };

    String[] icons = {
        "📋",
        "✓",
        "🍳",
        "🛵",
        "📦"
    };

    String currentStatus = "Unknown";

    if (cancelled) {

        currentStatus = "Order Cancelled";

    } else if (currentStep >= 1 &&
               currentStep <= stages.length) {

        currentStatus = stages[currentStep - 1];
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>FoodHub | Track Order</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/trackOrder.css?v=1">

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

            <a href="<%= contextPath %>/myOrders"
               class="active-link">

                My Orders

            </a>

            <a href="<%= contextPath %>/cart">
                Cart
            </a>

            <span class="user-name">

                Hi, <%= escapeHtml(userName) %>

            </span>

        </nav>

    </header>


    <!-- Main Container -->

    <main class="tracking-container"
          id="trackingPage"
          data-status="<%= escapeHtml(order.getOrderStatus()) %>">

        <a href="<%= contextPath %>/myOrders"
           class="back-link">

            &larr; Back to My Orders

        </a>


        <!-- Page Heading -->

        <div class="page-heading">

            <h1>Track Your Order</h1>

            <p>Stay updated with your food order status.</p>

        </div>


        <!-- Order Information -->

        <section class="order-info-card">

            <div class="order-info">

                <h2>

                    Order #<%= order.getOrderId() %>

                </h2>

                <h3>

                    <%= escapeHtml(order.getRestaurantName()) %>

                </h3>

                <p>

                    Placed on <%= orderDate %>

                </p>

            </div>

            <div class="order-total">

                <span>Total Amount</span>

                <strong>

                    ₹<%= order.getTotalAmount() %>

                </strong>

            </div>

        </section>


        <!-- Current Order Status -->

        <section class="current-status-card
            <%= cancelled ? "cancelled-status" : "" %>">

            <div class="status-icon">

                <%= cancelled ? "✕" : "📦" %>

            </div>

            <div class="status-info">

                <p>Current Status</p>

                <h2>

                    <%= escapeHtml(currentStatus) %>

                </h2>

            </div>

            <a href="<%= contextPath %>/trackOrder?orderId=<%= order.getOrderId() %>"
               class="refresh-btn">

                ↻ Refresh Status

            </a>

        </section>


        <!-- Cancelled Order -->

        <% if (cancelled) { %>

            <section class="cancelled-card">

                <div class="cancel-icon">✕</div>

                <h2>Order Cancelled</h2>

                <p>

                    This order has been cancelled
                    and will not be delivered.

                </p>

                <a href="<%= contextPath %>/restaurants"
                   class="browse-btn">

                    Continue Shopping

                </a>

            </section>

        <% } else { %>


            <!-- Order Tracking Timeline -->

            <section class="tracking-card">

                <h2>Order Progress</h2>

                <div class="timeline">

                    <%
                        for (int i = 0;
                             i < stages.length; i++) {

                            String stepClass = "pending";

                            if (i + 1 < currentStep) {

                                stepClass = "completed";

                            } else if (i + 1 == currentStep) {

                                stepClass =
                                    currentStep == stages.length
                                    ? "completed"
                                    : "active";
                            }
                    %>

                        <div class="timeline-step <%= stepClass %>">

                            <div class="step-icon">

                                <%= "completed".equals(stepClass)
                                    ? "✓"
                                    : icons[i] %>

                            </div>

                            <div class="step-content">

                                <h3>

                                    <%= stages[i] %>

                                </h3>

                                <p>

                                    <%= "pending".equals(stepClass)
                                        ? "Waiting for update"
                                        : descriptions[i] %>

                                </p>

                                <% if ("active".equals(stepClass)) { %>

                                    <span class="current-badge">

                                        Current Status

                                    </span>

                                <% } %>

                            </div>

                        </div>

                    <% } %>

                </div>

            </section>

        <% } %>


        <!-- Delivery Information -->

        <section class="delivery-card">

            <h2>Delivery Information</h2>

            <div class="detail-row">

                <span>Customer Name</span>

                <strong>

                    <%= escapeHtml(order.getCustomerName()) %>

                </strong>

            </div>

            <div class="detail-row">

                <span>Phone Number</span>

                <strong>

                    <%= escapeHtml(order.getCustomerPhone()) %>

                </strong>

            </div>

            <div class="detail-row">

                <span>Delivery Address</span>

                <strong>

                    <%= escapeHtml(order.getDeliveryAddress()) %>

                </strong>

            </div>

            <div class="detail-row">

                <span>Payment Method</span>

                <strong>

                    <%= "COD".equals(order.getPaymentMethod())
                        ? "Cash on Delivery"
                        : escapeHtml(order.getPaymentMethod()) %>

                </strong>

            </div>

        </section>


        <!-- Action Buttons -->

        <div class="action-buttons">

            <a href="<%= contextPath %>/orderDetails?orderId=<%= order.getOrderId() %>"
               class="details-btn">

                View Order Details

            </a>

            <a href="<%= contextPath %>/myOrders"
               class="back-btn">

                Back to My Orders

            </a>

        </div>

    </main>


    <!-- Footer -->

    <footer>

        <p>&copy; 2026 FoodHub. All rights reserved.</p>

    </footer>


    <!-- Automatic Status Refresh -->

    <script src="<%= contextPath %>/js/trackOrder.js?v=1"></script>

</body>

</html>