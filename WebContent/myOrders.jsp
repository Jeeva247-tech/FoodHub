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

    // Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    String userName =
        (String) session.getAttribute("userName");

    // Receive orders from MyOrdersServlet

    List<Order> orders =
        (List<Order>) request.getAttribute("orders");

    // Prevent direct access to JSP

    if (orders == null) {

        response.sendRedirect(contextPath + "/myOrders");
        return;
    }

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

    <title>FoodHub | My Orders</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/myOrders.css?v=1">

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

    <main class="orders-container">
        <% if ("true".equals(request.getParameter("cancelled"))) { %>

    <div class="cancel-success">

        Your order has been cancelled successfully!

    </div>

<% } %>

        <div class="page-heading">

            <h1>My Orders</h1>

            <p>View and manage your food orders.</p>

        </div>

        <!-- Order Statistics -->

        <section class="stats-grid">

            <div class="stat-card total-stat">

                <h3>Total Orders</h3>

                <strong><%= totalOrders %></strong>

            </div>

            <div class="stat-card active-stat">

                <h3>Active Orders</h3>

                <strong><%= activeOrders %></strong>

            </div>

            <div class="stat-card delivered-stat">

                <h3>Delivered</h3>

                <strong><%= deliveredOrders %></strong>

            </div>

            <div class="stat-card cancelled-stat">

                <h3>Cancelled</h3>

                <strong><%= cancelledOrders %></strong>

            </div>

        </section>

        <!-- Order History -->

        <section class="orders-section">

            <h2>Order History</h2>

            <% if (orders.isEmpty()) { %>

                <!-- Empty Orders -->

                <div class="empty-orders">

                    <div class="empty-icon">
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

                        Browse Restaurants

                    </a>

                </div>

            <% } else { %>

                <div class="orders-list">

                    <% for (Order order : orders) {

                        String status = order.getOrderStatus();

                        String statusClass = "placed";

                        if ("CONFIRMED".equals(status)) {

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
                    %>

                    <article class="order-card">

                        <!-- Order Header -->

                        <div class="order-header">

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

                            <span class="status-badge <%= statusClass %>">

                                <%= escapeHtml(
                                    status == null
                                    ? "Unknown"
                                    : status.replace("_", " ")) %>

                            </span>

                        </div>

                        <!-- Order Information -->

                        <div class="order-information">

                            <div class="info-row">

                                <span>Delivery Address</span>

                                <strong>

                                    <%= escapeHtml(
                                        order.getDeliveryAddress()) %>

                                </strong>

                            </div>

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

                            <div class="info-row">

                                <span>Payment Status</span>

                                <strong>

                                    <%= escapeHtml(
                                        order.getPaymentStatus()) %>

                                </strong>

                            </div>

                            <div class="info-row">

                                <span>Delivery Fee</span>

                                <strong>

                                    ₹<%= order.getDeliveryFee() %>

                                </strong>

                            </div>

                        </div>

                        <!-- Order Footer -->

                        <div class="order-footer">

                            <div class="order-total">

                                <span>Total Amount</span>

                                <h3>

                                    ₹<%= order.getTotalAmount() %>

                                </h3>

                            </div>

                            <div class="order-actions">

                                <a href="<%= contextPath %>/orderDetails?orderId=<%= order.getOrderId() %>"
   class="details-btn">

    View Details

</a>

                                <% if ("DELIVERED".equals(status)) { %>

                                    <button type="button"
                                            class="track-btn"
                                            disabled>

                                        Reorder

                                    </button>

                                <% } else if (!"CANCELLED".equals(status)) { %>

                                    <a href="<%= contextPath %>/trackOrder?orderId=<%= order.getOrderId() %>"
   class="track-btn">

    Track Order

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

    <footer>

        <p>&copy; 2026 FoodHub. All rights reserved.</p>

    </footer>

</body>

</html>