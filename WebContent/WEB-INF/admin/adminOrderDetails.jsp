<%@ page contentType="text/html;charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.text.NumberFormat" %>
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

    private String displayValue(String value) {

        if (value == null || value.trim().isEmpty()) {
            return "Not available";
        }

        return escapeHtml(value);
    }

    private String formatAmount(BigDecimal amount) {

        if (amount == null) {
            return "Not available";
        }

        return NumberFormat.getCurrencyInstance(
            Locale.forLanguageTag("en-IN")
        ).format(amount);
    }
%>

<%
    String contextPath = request.getContextPath();

    response.setHeader("Cache-Control", "no-store");


    // Check admin login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");

        return;
    }


    // Check Super Admin role

    if (!"SUPER_ADMIN".equals(
            session.getAttribute("userRole"))) {

        response.sendError(403);

        return;
    }


    // Retrieve order information

    Order order =
        (Order) request.getAttribute("order");

    List<OrderItem> orderItems =
        (List<OrderItem>) request.getAttribute("orderItems");

    BigDecimal itemTotal =
        (BigDecimal) request.getAttribute("itemTotal");

    Integer totalQuantity =
        (Integer) request.getAttribute("totalQuantity");


    // Validate order information

    if (order == null ||
        orderItems == null ||
        itemTotal == null ||
        totalQuantity == null) {

        response.sendError(500,
            "Order information is unavailable");

        return;
    }


    // CSRF security token

    String csrfToken =
        (String) session.getAttribute("csrfToken");


    // Retrieve success and failure messages

    String orderStatusSuccess =
        (String) session.getAttribute("orderStatusSuccess");

    String orderStatusFailure =
        (String) session.getAttribute("orderStatusFailure");


    // Remove flash messages

    session.removeAttribute("orderStatusSuccess");

    session.removeAttribute("orderStatusFailure");


    // Format order date

    SimpleDateFormat dateFormat =
        new SimpleDateFormat("dd MMM yyyy, hh:mm a");

    String orderDate =
        order.getCreatedAt() != null

        ? dateFormat.format(order.getCreatedAt())

        : "Not available";


    // Current order status

    String status = order.getOrderStatus();

    if (status == null) {
        status = "UNKNOWN";
    }

    String statusClass = "unknown";

    String statusText = "Unknown";

    String nextStatus = null;

    String nextStatusText = null;

    boolean canCancel = false;


    switch (status) {

        case "PLACED":

            statusClass = "placed";
            statusText = "Placed";

            nextStatus = "CONFIRMED";
            nextStatusText = "Confirmed";

            canCancel = true;
            break;


        case "CONFIRMED":

            statusClass = "confirmed";
            statusText = "Confirmed";

            nextStatus = "PREPARING";
            nextStatusText = "Preparing";

            canCancel = true;
            break;


        case "PREPARING":

            statusClass = "preparing";
            statusText = "Preparing";

            nextStatus = "OUT_FOR_DELIVERY";
            nextStatusText = "Out for Delivery";

            break;


        case "OUT_FOR_DELIVERY":

            statusClass = "out-for-delivery";
            statusText = "Out for Delivery";

            nextStatus = "DELIVERED";
            nextStatusText = "Delivered";

            break;


        case "DELIVERED":

            statusClass = "delivered";
            statusText = "Delivered";

            break;


        case "CANCELLED":

            statusClass = "cancelled";
            statusText = "Cancelled";

            break;
    }


    // Payment status

    String paymentStatus = order.getPaymentStatus();

    if (paymentStatus == null) {
        paymentStatus = "UNKNOWN";
    }

    String paymentClass = "unknown";

    String paymentText = "Unknown";


    switch (paymentStatus) {

        case "PAID":

            paymentClass = "paid";
            paymentText = "Paid";
            break;


        case "PENDING":

            paymentClass = "pending";
            paymentText = "Pending";
            break;


        case "FAILED":

            paymentClass = "failed";
            paymentText = "Failed";
            break;
    }


    // Payment method

    String paymentMethod = order.getPaymentMethod();

    if ("COD".equalsIgnoreCase(paymentMethod)) {

        paymentMethod = "Cash on Delivery";
    }


    // Customer name

    String customerName = order.getCustomerName();

    if (customerName == null ||
        customerName.trim().isEmpty()) {

        customerName = "Customer";
    }

    String customerInitial =
        customerName.trim()
                    .substring(0, 1)
                    .toUpperCase(Locale.ROOT);
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Order #<%= order.getOrderId() %> | FoodHub Admin</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/admin.css?v=1">

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/adminOrderDetails.css?v=2">

</head>

<body>

<div class="admin-layout">


    <!-- Sidebar -->

    <%@ include file="/WEB-INF/admin/includes/sidebar.jsp" %>


    <div class="admin-main">


        <!-- Header -->

        <%@ include file="/WEB-INF/admin/includes/header.jsp" %>


        <main class="admin-content">


            <!-- Back Button -->

            <a href="<%= contextPath %>/admin/orders"
               class="order-back-btn">

                &larr; Back to Orders

            </a>


            <!-- Page Heading -->

            <div class="order-details-heading">

                <div>

                    <span class="order-details-label">

                        ORDER DETAILS

                    </span>

                    <h1>

                        Order #<%= order.getOrderId() %>

                    </h1>

                    <p>

                        Placed on <%= escapeHtml(orderDate) %>

                    </p>

                </div>

                <span class="detail-order-status <%= statusClass %>">

                    <%= statusText %>

                </span>

            </div>


            <!-- Success Message -->

            <% if (orderStatusSuccess != null) { %>

                <div class="order-status-alert success"
                     role="status">

                    <%= escapeHtml(orderStatusSuccess) %>

                </div>

            <% } %>


            <!-- Failure Message -->

            <% if (orderStatusFailure != null) { %>

                <div class="order-status-alert failure"
                     role="alert">

                    <%= escapeHtml(orderStatusFailure) %>

                </div>

            <% } %>


            <!-- Information Cards -->

            <div class="order-information-grid">


                <!-- Customer Information -->

                <section class="order-info-card">

                    <div class="order-info-card-header">

                        <h2>Customer Details</h2>

                        <p>Customer and delivery information</p>

                    </div>


                    <div class="order-detail-customer">

                        <div class="detail-customer-avatar">

                            <%= escapeHtml(customerInitial) %>

                        </div>

                        <div>

                            <h3>

                                <%= escapeHtml(customerName) %>

                            </h3>

                            <span>

                                Customer ID:
                                #<%= order.getUserId() %>

                            </span>

                        </div>

                    </div>


                    <div class="order-info-fields">


                        <div class="order-info-field">

                            <span>Customer Name</span>

                            <p>

                                <%= escapeHtml(customerName) %>

                            </p>

                        </div>


                        <div class="order-info-field">

                            <span>Phone Number</span>

                            <p>

                                <%= displayValue(
                                    order.getCustomerPhone()
                                ) %>

                            </p>

                        </div>


                        <div class="order-info-field">

                            <span>Delivery Address</span>

                            <p>

                                <%= displayValue(
                                    order.getDeliveryAddress()
                                ) %>

                            </p>

                        </div>

                    </div>


                    <a href="<%= contextPath %>/admin/customerDetails?userId=<%= order.getUserId() %>"
                       class="view-customer-profile-btn">

                        View Customer Profile &rarr;

                    </a>

                </section>


                <!-- Restaurant and Payment Information -->

                <section class="order-info-card">

                    <div class="order-info-card-header">

                        <h2>Order Information</h2>

                        <p>Restaurant and payment details</p>

                    </div>


                    <div class="order-info-fields">


                        <div class="order-info-field">

                            <span>Restaurant Name</span>

                            <p>

                                <%= displayValue(
                                    order.getRestaurantName()
                                ) %>

                            </p>

                        </div>


                        <div class="order-info-field">

                            <span>Restaurant ID</span>

                            <p>

                                #<%= order.getRestaurantId() %>

                            </p>

                        </div>


                        <div class="order-info-field">

                            <span>Order Date</span>

                            <p>

                                <%= escapeHtml(orderDate) %>

                            </p>

                        </div>


                        <div class="order-info-field">

                            <span>Payment Method</span>

                            <p>

                                <%= displayValue(paymentMethod) %>

                            </p>

                        </div>


                        <div class="order-info-field">

                            <span>Payment Status</span>

                            <div>

                                <span class="detail-payment-status <%= paymentClass %>">

                                    <%= paymentText %>

                                </span>

                            </div>

                        </div>

                    </div>

                </section>

            </div>


            <!-- Order Progress -->

            <section class="order-progress-card">

                <div class="order-info-card-header">

                    <h2>Order Progress</h2>

                    <p>Current delivery progress</p>

                </div>


                <% if ("CANCELLED".equals(status)) { %>

                    <div class="order-cancelled-message">

                        <h3>Order Cancelled</h3>

                        <p>This order has been cancelled.</p>

                    </div>


                <% } else if ("unknown".equals(statusClass)) { %>

                    <div class="order-unknown-message">

                        Order progress is unavailable.

                    </div>


                <% } else {

                    String[] stages = {

                        "PLACED",
                        "CONFIRMED",
                        "PREPARING",
                        "OUT_FOR_DELIVERY",
                        "DELIVERED"
                    };

                    String[] stageNames = {

                        "Placed",
                        "Confirmed",
                        "Preparing",
                        "Out for Delivery",
                        "Delivered"
                    };

                    int currentStep = -1;

                    for (int i = 0; i < stages.length; i++) {

                        if (stages[i].equals(status)) {

                            currentStep = i;
                            break;
                        }
                    }
                %>

                    <div class="admin-order-progress">

                        <%
                            for (int i = 0;
                                 i < stages.length; i++) {

                                String stepClass = "pending";

                                if (i < currentStep ||
                                    "DELIVERED".equals(status)) {

                                    stepClass = "completed";

                                } else if (i == currentStep) {

                                    stepClass = "current";
                                }
                        %>

                            <div class="admin-progress-step <%= stepClass %>">

                                <div class="admin-step-circle">

                                    <% if ("completed".equals(stepClass)) { %>

                                        &#10003;

                                    <% } else { %>

                                        <%= i + 1 %>

                                    <% } %>

                                </div>

                                <span>

                                    <%= stageNames[i] %>

                                </span>

                            </div>

                        <% } %>

                    </div>

                <% } %>

            </section>


            <!-- Ordered Items -->

            <section class="ordered-items-card">

                <div class="ordered-items-header">

                    <div>

                        <h2>Ordered Items</h2>

                        <p>Food items purchased by the customer</p>

                    </div>

                    <span class="ordered-items-count">

                        <%= totalQuantity %> Items

                    </span>

                </div>


                <% if (orderItems.isEmpty()) { %>

                    <div class="ordered-items-empty">

                        No food items found for this order.

                    </div>


                <% } else { %>

                    <div class="ordered-items-table-wrapper">

                        <table class="ordered-items-table">

                            <thead>

                                <tr>

                                    <th scope="col">Food Item</th>

                                    <th scope="col">Unit Price</th>

                                    <th scope="col">Quantity</th>

                                    <th scope="col">Subtotal</th>

                                </tr>

                            </thead>

                            <tbody>

                            <%
                                for (int i = 0;
                                     i < orderItems.size(); i++) {

                                    OrderItem item =
                                        orderItems.get(i);

                                    String image = item.getImage();

                                    boolean validImage =

                                        image != null &&

                                        image.matches(
                                            "[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)"
                                        ) &&

                                        application.getResource(
                                            "/images/" + image
                                        ) != null;
                            %>

                                <tr>

                                    <td>

                                        <div class="ordered-food-item">

                                            <% if (validImage) { %>

                                                <img src="<%= contextPath %>/images/<%= escapeHtml(image) %>"
                                                     alt="<%= escapeHtml(item.getItemName()) %>"
                                                     loading="lazy">

                                            <% } else { %>

                                                <div class="ordered-food-placeholder">

                                                    &#127860;

                                                </div>

                                            <% } %>

                                            <div>

                                                <h4>

                                                    <%= displayValue(
                                                        item.getItemName()
                                                    ) %>

                                                </h4>

                                                <span>

                                                    Menu ID:
                                                    #<%= item.getMenuId() %>

                                                </span>

                                            </div>

                                        </div>

                                    </td>


                                    <td>

                                        <%= formatAmount(
                                            item.getPrice()
                                        ) %>

                                    </td>


                                    <td>

                                        <span class="ordered-item-quantity">

                                            <%= item.getQuantity() %>

                                        </span>

                                    </td>


                                    <td class="ordered-item-subtotal">

                                        <%= formatAmount(
                                            item.getSubtotal()
                                        ) %>

                                    </td>

                                </tr>

                            <% } %>

                            </tbody>

                        </table>

                    </div>

                <% } %>


                <!-- Order Summary -->

                <div class="admin-order-summary">

                    <div class="admin-summary-box">

                        <h3>Order Summary</h3>


                        <div class="admin-summary-row">

                            <span>Total Quantity</span>

                            <strong>

                                <%= totalQuantity %>

                            </strong>

                        </div>


                        <div class="admin-summary-row">

                            <span>Item Subtotal</span>

                            <strong>

                                <%= formatAmount(itemTotal) %>

                            </strong>

                        </div>


                        <div class="admin-summary-row">

                            <span>Delivery Fee</span>

                            <strong>

                                <%= formatAmount(
                                    order.getDeliveryFee()
                                ) %>

                            </strong>

                        </div>


                        <div class="admin-summary-total">

                            <span>Total Amount</span>

                            <strong>

                                <%= formatAmount(
                                    order.getTotalAmount()
                                ) %>

                            </strong>

                        </div>

                    </div>

                </div>

            </section>


            <!-- Update Order Status -->

            <section class="order-status-update-card">

                <div class="order-info-card-header">

                    <h2>Update Order Status</h2>

                    <p>Manage the current order progress</p>

                </div>


                <!-- Current Status -->

                <div class="current-order-status">

                    <span>Current Status</span>

                    <span class="detail-order-status <%= statusClass %>">

                        <%= statusText %>

                    </span>

                </div>


                <% if (nextStatus != null &&
                       csrfToken != null &&
                       !csrfToken.isEmpty()) { %>


                    <!-- Update Status Form -->

                    <form action="<%= contextPath %>/admin/updateOrderStatus"
                          method="post"
                          class="order-status-form">


                        <!-- CSRF Token -->

                        <input type="hidden"
                               name="csrfToken"
                               value="<%= escapeHtml(csrfToken) %>">


                        <!-- Order ID -->

                        <input type="hidden"
                               name="orderId"
                               value="<%= order.getOrderId() %>">


                        <!-- Current Status -->

                        <input type="hidden"
                               name="currentStatus"
                               value="<%= escapeHtml(status) %>">


                        <!-- New Status -->

                        <div class="order-status-select-group">

                            <label for="newStatus">

                                Select New Status

                            </label>

                            <select id="newStatus"
                                    name="newStatus"
                                    required>

                                <option value=""
                                        selected
                                        disabled>

                                    Choose order status

                                </option>


                                <option value="<%= nextStatus %>">

                                    <%= nextStatusText %>

                                </option>


                                <% if (canCancel) { %>

                                    <option value="CANCELLED">

                                        Cancelled

                                    </option>

                                <% } %>

                            </select>

                        </div>


                        <!-- Submit Button -->

                        <button type="submit"
                                class="update-order-status-btn">

                            Update Status

                        </button>

                    </form>


                    <p class="order-status-note">

                        Updating the order status will also
                        update the customer's order tracking
                        page when it refreshes.

                    </p>


                <% } else if ("DELIVERED".equals(status)) { %>

                    <div class="order-final-message delivered">

                        This order has been successfully delivered.
                        No further status changes are allowed.

                    </div>


                <% } else if ("CANCELLED".equals(status)) { %>

                    <div class="order-final-message cancelled">

                        This order has been cancelled.
                        No further status changes are allowed.

                    </div>


                <% } else if (csrfToken == null ||
                              csrfToken.isEmpty()) { %>

                    <div class="order-final-message unknown">

                        Security token is unavailable.
                        Please log in again.

                    </div>


                <% } else { %>

                    <div class="order-final-message unknown">

                        This order has an unknown status.
                        Status changes are unavailable.

                    </div>

                <% } %>

            </section>

        </main>


        <!-- Footer -->

        <%@ include file="/WEB-INF/admin/includes/footer.jsp" %>

    </div>

</div>

</body>

</html>