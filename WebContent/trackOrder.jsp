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

    response.setHeader("Cache-Control", "no-store");

    // Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    String userName =
        (String) session.getAttribute("userName");


    // Receive data from TrackOrderServlet

    Order order =
        (Order) request.getAttribute("order");

    Integer currentStep =
        (Integer) request.getAttribute("currentStep");

    Boolean cancelled =
        (Boolean) request.getAttribute("cancelled");


    // Prevent direct JSP access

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


    // Restaurant name

    String restaurantName = order.getRestaurantName();

    if (restaurantName == null ||
        restaurantName.trim().isEmpty()) {

        restaurantName =
            "Restaurant #" + order.getRestaurantId();
    }


    // Mask customer phone number

    String phone = order.getCustomerPhone();

    String maskedPhone = "Not available";

    if (phone != null && phone.matches("[0-9]{10}")) {

        maskedPhone = phone.substring(0, 2)
                    + "XXXXXX"
                    + phone.substring(8);
    }


    // Order tracking stages

    String[] stages = {

        "Order Placed",
        "Order Confirmed",
        "Preparing Food",
        "Out for Delivery",
        "Delivered"
    };


    // Tracking descriptions

    String[] descriptions = {

        "Your order has been placed successfully.",
        "The restaurant has accepted your order.",
        "The restaurant is preparing your delicious food.",
        "Your food is on the way.",
        "Your order has been delivered successfully."
    };


    // Tracking icons

    String[] icons = {

        "📋",
        "✓",
        "🍳",
        "🛵",
        "📦"
    };


    // Current order status

    String currentStatus = "Unknown";

    String statusDescription =
        "Waiting for an order status update.";

    String statusIcon = "📦";

    boolean delivered =
        "DELIVERED".equals(order.getOrderStatus());


    if (cancelled) {

        currentStatus = "Order Cancelled";

        statusDescription =
            "Your order has been cancelled.";

        statusIcon = "✕";

    } else if (currentStep >= 1 &&
               currentStep <= stages.length) {

        currentStatus = stages[currentStep - 1];

        statusDescription =
            descriptions[currentStep - 1];

        statusIcon = icons[currentStep - 1];
    }

    if (delivered && !cancelled) {

        statusIcon = "✓";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Track Order | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/trackOrder.css?v=2">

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
               class="active-link">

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

    <main class="tracking-container"
          id="trackingPage"
          data-status="<%= escapeHtml(order.getOrderStatus()) %>">


        <!-- Back Link -->

        <a href="<%= contextPath %>/myOrders"
           class="back-link">

            &larr; Back to My Orders

        </a>


        <!-- Compact Page Heading -->

        <div class="page-heading">

            <span class="section-label">

                FOLLOW YOUR FOOD

            </span>

            <h1>Track Your Order</h1>

            <p>

                Stay updated with your food order status.

            </p>

        </div>


        <!-- Order Information -->

        <section class="order-info-card">

            <div class="order-heading">

                <div class="restaurant-icon"
                     aria-hidden="true">

                    &#127860;

                </div>

                <div class="order-info">

                    <h2>

                        <%= escapeHtml(restaurantName) %>

                    </h2>

                    <h3>

                        Order #<%= order.getOrderId() %>

                    </h3>

                    <p>

                        Placed on <%= orderDate %>

                    </p>

                </div>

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
            <%= cancelled ? "cancelled-status"
                : delivered ? "delivered-status" : "" %>">

            <div class="status-icon"
                 aria-hidden="true">

                <%= statusIcon %>

            </div>

            <div class="status-info">

                <span class="status-label">

                    CURRENT STATUS

                </span>

                <h2>

                    <%= escapeHtml(currentStatus) %>

                </h2>

                <p>

                    <%= escapeHtml(statusDescription) %>

                </p>

            </div>

            <a href="<%= contextPath %>/trackOrder?orderId=<%= order.getOrderId() %>"
               class="refresh-btn">

                &#8635; Refresh Status

            </a>

        </section>


        <!-- Tracking Layout -->

        <div class="tracking-layout">


            <!-- Left Section -->

            <div class="left-section">


                <% if (cancelled) { %>


                    <!-- Cancelled Order -->

                    <section class="cancelled-card">

                        <div class="cancel-icon"
                             aria-hidden="true">

                            &#10005;

                        </div>

                        <h2>Order Cancelled</h2>

                        <p>

                            This order has been cancelled
                            and will not be delivered.

                        </p>

                        <a href="<%= contextPath %>/restaurants"
                           class="browse-btn">

                            Continue Shopping &rarr;

                        </a>

                    </section>


                <% } else { %>


                    <!-- Order Progress Timeline -->

                    <section class="tracking-card">

                        <div class="card-heading">

                            <div class="card-icon"
                                 aria-hidden="true">

                                &#128203;

                            </div>

                            <div>

                                <h2>Order Progress</h2>

                                <p>

                                    Follow your order step by step.

                                </p>

                            </div>

                        </div>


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

                            <div class="timeline-step <%= stepClass %>"
                                 <%= "active".equals(stepClass)
                                     ? "aria-current=\"step\"" : "" %>>


                                <!-- Step Icon -->

                                <div class="step-icon"
                                     aria-hidden="true">

                                    <%= "completed".equals(stepClass)
                                        ? "✓"
                                        : "pending".equals(stepClass)
                                        ? String.valueOf(i + 1)
                                        : icons[i] %>

                                </div>


                                <!-- Step Content -->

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

                                    <% } else if ("completed".equals(stepClass)) { %>

                                        <span class="completed-label">

                                            Completed

                                        </span>

                                    <% } %>

                                </div>

                            </div>

                            <% } %>

                        </div>

                    </section>


                    <!-- Automatic Refresh Information -->

                    <% if (!delivered) { %>

                        <div class="refresh-notice">

                            <span class="live-dot"
                                  aria-hidden="true"></span>

                            <div>

                                <strong>Live Order Updates</strong>

                                <p>

                                    Automatically refreshing
                                    every 10 seconds.

                                </p>

                            </div>

                        </div>

                    <% } else { %>

                        <div class="delivery-success">

                            <strong>

                                &#10003; Successfully Delivered

                            </strong>

                            <p>

                                Thank you for ordering with FoodHub!

                            </p>

                        </div>

                    <% } %>

                <% } %>

            </div>


            <!-- Right Section -->

            <aside class="right-section">


                <!-- Delivery Information -->

                <section class="delivery-card">

                    <div class="card-heading">

                        <div class="card-icon"
                             aria-hidden="true">

                            &#128205;

                        </div>

                        <div>

                            <h2>Delivery Information</h2>

                            <p>Your delivery details</p>

                        </div>

                    </div>


                    <div class="detail-row">

                        <span>Customer Name</span>

                        <strong>

                            <%= escapeHtml(
                                order.getCustomerName()) %>

                        </strong>

                    </div>


                    <div class="detail-row">

                        <span>Phone Number</span>

                        <strong>

                            <%= escapeHtml(maskedPhone) %>

                        </strong>

                    </div>


                    <div class="detail-row address-row">

                        <span>Delivery Address</span>

                        <strong>

                            <%= escapeHtml(
                                order.getDeliveryAddress()) %>

                        </strong>

                    </div>


                    <div class="detail-row payment-row">

                        <span>Payment Method</span>

                        <strong>

                            <%= "COD".equals(
                                order.getPaymentMethod())
                                ? "Cash on Delivery"
                                : escapeHtml(
                                    order.getPaymentMethod()) %>

                        </strong>

                    </div>

                </section>


                <!-- Action Buttons -->

                <div class="action-buttons">

                    <a href="<%= contextPath %>/orderDetails?orderId=<%= order.getOrderId() %>"
                       class="details-btn">

                        View Order Details &rarr;

                    </a>

                    <a href="<%= contextPath %>/myOrders"
                       class="back-btn">

                        &larr; Back to My Orders

                    </a>

                </div>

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


    <!-- Automatic Status Refresh -->

    <script src="<%= contextPath %>/js/trackOrder.js?v=1"></script>

</body>

</html>