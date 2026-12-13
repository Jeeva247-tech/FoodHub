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


    // Mask customer phone number

    String phone = order.getCustomerPhone();

    String maskedPhone = "Not available";

    if (phone != null && phone.matches("[0-9]{10}")) {

        maskedPhone = phone.substring(0, 2)
                    + "XXXXXX"
                    + phone.substring(8);
    }


    // Order status

    String status = order.getOrderStatus();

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


    // Payment status

    String paymentStatus = order.getPaymentStatus();

    String paymentClass = "payment-neutral";

    if ("PAID".equals(paymentStatus)) {

        paymentClass = "payment-paid";

    } else if ("PENDING".equals(paymentStatus)) {

        paymentClass = "payment-pending";

    } else if ("FAILED".equals(paymentStatus)) {

        paymentClass = "payment-failed";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Order Details | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/orderDetails.css?v=5">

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

    <main class="details-container">

        <!-- Back Link -->

        <a href="<%= contextPath %>/myOrders"
           class="back-link">

            &larr; Back to My Orders

        </a>


        <!-- Compact Page Heading -->

        <div class="page-heading">

            <div>

                <span class="section-label">

                    YOUR ORDER DETAILS

                </span>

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


        <!-- Cancellation Error Message -->

        <% if ("cancelFailed".equals(
                request.getParameter("error"))) { %>

            <div class="cancel-error" role="alert">

                Unable to cancel your order.
                The order may no longer be eligible
                for cancellation.

            </div>

        <% } %>


        <!-- Order Details Layout -->

        <div class="details-layout">


            <!-- Left Section -->

            <section class="left-section">


                <!-- Restaurant Information -->

                <div class="details-card">

                    <div class="card-heading">

                        <span class="card-icon"
                              aria-hidden="true">

                            &#127860;

                        </span>

                        <div>

                            <h2>Restaurant Information</h2>

                            <p>Restaurant you ordered from</p>

                        </div>

                    </div>

                    <div class="restaurant-info">

                        <h3>

                            <%= escapeHtml(restaurantName) %>

                        </h3>

                        <p>

                            <%= totalQuantity %>

                            <%= totalQuantity == 1
                                ? "item" : "items" %>

                            ordered

                        </p>

                        <a href="<%= contextPath %>/menu?restaurantId=<%= order.getRestaurantId() %>"
                           class="restaurant-link">

                            View Restaurant Menu &rarr;

                        </a>

                    </div>

                </div>


                <!-- Ordered Food Items -->

                <div class="details-card">

                    <div class="card-heading">

                        <span class="card-icon"
                              aria-hidden="true">

                            &#128203;

                        </span>

                        <div>

                            <h2>Ordered Items</h2>

                            <p>Your selected food items</p>

                        </div>

                    </div>


                    <% if (orderItems.isEmpty()) { %>

                        <p class="empty-message">

                            No ordered items found.

                        </p>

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

                            <img src="<%= contextPath %>/images/<%= escapeHtml(imageName) %>"
                                 alt="<%= escapeHtml(item.getItemName()) %>"
                                 class="food-image"
                                 loading="lazy"
                                 data-fallback="<%= contextPath %>/images/default.jpg"
                                 onerror="this.onerror=null;this.src=this.dataset.fallback;">


                            <div class="food-info">

                                <h3>

                                    <%= escapeHtml(
                                        item.getItemName()) %>

                                </h3>

                                <p>

                                    Price: ₹<%= item.getPrice() %>

                                </p>

                                <span class="quantity-label">

                                    Qty: <%= item.getQuantity() %>

                                </span>

                            </div>


                            <div class="food-subtotal">

                                <span>Subtotal</span>

                                <strong>

                                    ₹<%= item.getSubtotal() %>

                                </strong>

                            </div>

                        </div>

                        <% } %>

                    <% } %>

                </div>


                <!-- Delivery Details -->

                <div class="details-card">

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

                </div>

            </section>


            <!-- Right Section -->

            <aside class="right-section">


                <!-- Bill Details -->

                <div class="details-card bill-card">

                    <div class="card-heading">

                        <span class="card-icon"
                              aria-hidden="true">

                            &#128179;

                        </span>

                        <div>

                            <h2>Bill Details</h2>

                            <p>Your order amount breakdown</p>

                        </div>

                    </div>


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

                    <div class="card-heading">

                        <span class="card-icon"
                              aria-hidden="true">

                            &#128181;

                        </span>

                        <div>

                            <h2>Payment Details</h2>

                            <p>Payment method and status</p>

                        </div>

                    </div>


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

                        <strong class="payment-status <%= paymentClass %>">

                            <%= escapeHtml(paymentStatus) %>

                        </strong>

                    </div>


                    <% if ("COD".equals(order.getPaymentMethod())
                           && "PENDING".equals(paymentStatus)
                           && !"CANCELLED".equals(status)
                           && !"DELIVERED".equals(status)) { %>

                        <div class="payment-note">

                            &#10003; Pay when your food arrives.

                        </div>

                    <% } %>

                </div>


                <!-- Action Buttons -->

                <div class="action-buttons">


                    <!-- Delivered Orders -->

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
                                    class="reorder-btn">

                                Reorder

                            </button>

                        </form>


                    <!-- Track Active Orders -->

                    <% } else if (!"CANCELLED".equals(status)) { %>

                        <a href="<%= contextPath %>/trackOrder?orderId=<%= order.getOrderId() %>"
                           class="track-btn">

                            Track Order &rarr;

                        </a>

                    <% } %>


                    <!-- Cancel Order -->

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

                        &larr; Back to My Orders

                    </a>

                </div>

            </aside>

        </div>

    </main>


    <!-- Cancel Order Confirmation Popup -->

    <% if ("PLACED".equals(status)) { %>

        <dialog id="cancelPopup"
                class="cancel-popup"
                aria-labelledby="cancelPopupTitle"
                aria-describedby="cancelPopupDescription">

            <div class="cancel-popup-content">

                <div class="cancel-popup-icon"
                     aria-hidden="true">

                    &#9888;

                </div>

                <h2 id="cancelPopupTitle">

                    Cancel Order?

                </h2>

                <p id="cancelPopupDescription">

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


    <!-- JavaScript -->

    <script src="<%= contextPath %>/js/orderDetails.js?v=1"></script>

</body>

</html>