<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="model.Order" %>
<%@ page import="model.OrderItem" %>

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

    // Receive data from OrderDetailsServlet

    Order order =
        (Order) request.getAttribute("order");

    List<OrderItem> orderItems =
        (List<OrderItem>) request.getAttribute("orderItems");

    BigDecimal itemTotal =
        (BigDecimal) request.getAttribute("itemTotal");

    Integer totalQuantity =
        (Integer) request.getAttribute("totalQuantity");

    // Prevent direct JSP access

    if (order == null || orderItems == null ||
        itemTotal == null || totalQuantity == null) {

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

    // Order status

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
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>FoodHub | Order Details</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/orderDetails.css?v=2">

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

    <main class="details-container">

        <!-- Cancellation Error Message -->

        <% if ("cancelFailed".equals(
                request.getParameter("error"))) { %>

            <div class="cancel-error" role="alert">

                Unable to cancel your order.
                The order may no longer be eligible
                for cancellation.

            </div>

        <% } %>


        <!-- Back Link -->

        <a href="<%= contextPath %>/myOrders"
           class="back-link">

            &larr; Back to My Orders

        </a>


        <!-- Page Heading -->

        <div class="page-heading">

            <div>

                <h1>

                    Order #<%= order.getOrderId() %>

                </h1>

                <p>

                    Placed on <%= orderDate %>

                </p>

            </div>

            <span class="status-badge <%= statusClass %>">

                <%= status != null
                    ? escapeHtml(status.replace("_", " "))
                    : "Unknown" %>

            </span>

        </div>


        <!-- Order Details Layout -->

        <div class="details-layout">

            <!-- Left Section -->

            <section class="left-section">


                <!-- Restaurant Information -->

                <div class="details-card">

                    <h2>Restaurant Information</h2>

                    <div class="restaurant-info">

                        <h3>

                            <%= escapeHtml(restaurantName) %>

                        </h3>

                        <p>

                            <%= totalQuantity %> item(s) ordered

                        </p>

                        <a href="<%= contextPath %>/menu?restaurantId=<%= order.getRestaurantId() %>"
                           class="restaurant-link">

                            View Restaurant Menu

                        </a>

                    </div>

                </div>


                <!-- Ordered Food Items -->

                <div class="details-card">

                    <h2>Ordered Items</h2>

                    <% if (orderItems.isEmpty()) { %>

                        <p>No ordered items found.</p>

                    <% } else { %>

                        <%
                            for (int i = 0;
                                 i < orderItems.size(); i++) {

                                OrderItem item =
                                    orderItems.get(i);

                                String imageName =
                                    item.getImage();

                                if (imageName == null ||
                                    !imageName.matches(
                                    "[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)")) {

                                    imageName = "default.jpg";
                                }
                        %>

                            <div class="food-card">

                                <img src="<%= contextPath %>/images/<%= imageName %>"
                                     alt="<%= escapeHtml(item.getItemName()) %>"
                                     class="food-image">

                                <div class="food-info">

                                    <h3>

                                        <%= escapeHtml(
                                            item.getItemName()) %>

                                    </h3>

                                    <p>

                                        Price:
                                        ₹<%= item.getPrice() %>

                                    </p>

                                    <p>

                                        Quantity:
                                        <%= item.getQuantity() %>

                                    </p>

                                </div>

                                <div class="food-subtotal">

                                    ₹<%= item.getSubtotal() %>

                                </div>

                            </div>

                        <% } %>

                    <% } %>

                </div>


                <!-- Delivery Details -->

                <div class="details-card">

                    <h2>Delivery Details</h2>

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

                            <%= escapeHtml(
                                order.getCustomerPhone()) %>

                        </strong>

                    </div>

                    <div class="detail-row">

                        <span>Delivery Address</span>

                        <strong>

                            <%= escapeHtml(
                                order.getDeliveryAddress()) %>

                        </strong>

                    </div>

                </div>

            </section>


            <!-- Right Section -->

            <aside class="right-section">


                <!-- Bill Details -->

                <div class="details-card bill-card">

                    <h2>Bill Details</h2>

                    <div class="bill-row">

                        <span>Total Items</span>

                        <strong>

                            <%= totalQuantity %>

                        </strong>

                    </div>

                    <div class="bill-row">

                        <span>Item Total</span>

                        <strong>

                            ₹<%= itemTotal %>

                        </strong>

                    </div>

                    <div class="bill-row">

                        <span>Delivery Fee</span>

                        <strong>

                            ₹<%= order.getDeliveryFee() %>

                        </strong>

                    </div>

                    <div class="bill-row grand-total">

                        <span>Grand Total</span>

                        <strong>

                            ₹<%= order.getTotalAmount() %>

                        </strong>

                    </div>

                </div>


                <!-- Payment Details -->

                <div class="details-card">

                    <h2>Payment Details</h2>

                    <div class="detail-row">

                        <span>Payment Method</span>

                        <strong>

                            <%= "COD".equals(
                                order.getPaymentMethod())
                                ? "Cash on Delivery"
                                : escapeHtml(
                                    order.getPaymentMethod()) %>

                        </strong>

                    </div>

                    <div class="detail-row">

                        <span>Payment Status</span>

                        <strong class="payment-status">

                            <%= escapeHtml(
                                order.getPaymentStatus()) %>

                        </strong>

                    </div>

                </div>


                <!-- Action Buttons -->

                <div class="action-buttons">


                    <!-- Reorder Button -->

                    <% if ("DELIVERED".equals(status)) { %>

                        <button type="button"
                                class="reorder-btn"
                                disabled>

                            Reorder

                        </button>


                    <!-- Track Order Button -->

                    <% } else if (!"CANCELLED".equals(status)) { %>

                        <a href="<%= contextPath %>/trackOrder?orderId=<%= order.getOrderId() %>"
                           class="track-btn">

                            Track Order

                        </a>

                    <% } %>


                    <!-- Cancel Order Button -->

                    <% if ("PLACED".equals(status)) { %>

                        <form action="<%= contextPath %>/cancelOrder"
                              method="post"
                              id="cancelOrderForm">

                            <input type="hidden"
                                   name="orderId"
                                   value="<%= order.getOrderId() %>">

                            <button type="button"
                                    class="cancel-btn"
                                    onclick="openCancelPopup()">

                                Cancel Order

                            </button>

                        </form>

                    <% } %>


                    <!-- Back to My Orders -->

                    <a href="<%= contextPath %>/myOrders"
                       class="back-btn">

                        Back to My Orders

                    </a>

                </div>

            </aside>

        </div>

    </main>


    <!-- Cancel Order Confirmation Popup -->

    <% if ("PLACED".equals(status)) { %>

        <dialog id="cancelPopup"
                class="cancel-popup"
                aria-labelledby="cancelPopupTitle">

            <div class="cancel-popup-content">

                <div class="cancel-popup-icon">

                    ⚠

                </div>

                <h2 id="cancelPopupTitle">

                    Cancel Order?

                </h2>

                <p>

                    Are you sure you want to cancel
                    Order #<%= order.getOrderId() %>?

                </p>

                <span class="cancel-warning">

                    This action cannot be undone.

                </span>

                <div class="cancel-popup-buttons">

                    <button type="button"
                            class="keep-order-btn"
                            onclick="closeCancelPopup()"
                            autofocus>

                        Keep Order

                    </button>

                    <button type="submit"
                            form="cancelOrderForm"
                            class="confirm-cancel-btn">

                        Yes, Cancel

                    </button>

                </div>

            </div>

        </dialog>

    <% } %>


    <!-- Footer -->

    <footer>

        <p>&copy; 2026 FoodHub. All rights reserved.</p>

    </footer>


    <!-- JavaScript -->

    <script src="<%= contextPath %>/js/orderDetails.js?v=1"></script>

</body>

</html>