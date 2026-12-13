<%@ page contentType="text/html;charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="model.CustomerDetails" %>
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


    // Check login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }


    // Check admin role

    if (!"SUPER_ADMIN".equals(
            session.getAttribute("userRole"))) {

        response.sendError(403);
        return;
    }


    // Retrieve customer details

    CustomerDetails customer =
        (CustomerDetails) request.getAttribute("customer");


    // Retrieve customer orders

    List<Order> orders =
        (List<Order>) request.getAttribute("orders");


    // Validate customer information

    if (customer == null || orders == null) {

        response.sendRedirect(
            contextPath + "/admin/customers");

        return;
    }


    // Customer name

    String customerName = customer.getName();

    if (customerName == null ||
        customerName.trim().isEmpty()) {

        customerName = "Customer";
    }


    // Customer avatar

    String initial = customerName.trim()
                        .substring(0, 1)
                        .toUpperCase();


    // Phone number

    String phone = customer.getPhone();

    if (phone == null || phone.trim().isEmpty()) {

        phone = "Not provided";
    }


    // Date formatting

    SimpleDateFormat dateFormat =
        new SimpleDateFormat("dd MMM yyyy");

    SimpleDateFormat orderDateFormat =
        new SimpleDateFormat("dd MMM yyyy, hh:mm a");


    String joinedDate =
        customer.getCreatedAt() != null

        ? dateFormat.format(customer.getCreatedAt())

        : "Not available";


    // Currency formatting

    NumberFormat currencyFormat =
        NumberFormat.getCurrencyInstance(
            Locale.forLanguageTag("en-IN"));


    // Other orders

    int otherOrders =
        customer.getTotalOrders()
        - customer.getDeliveredOrders()
        - customer.getCancelledOrders();

    otherOrders = Math.max(0, otherOrders);
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Customer Details | FoodHub Admin</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/admin.css?v=1">

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/customerDetails.css?v=1">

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

            <a href="<%= contextPath %>/admin/customers"
               class="customer-back-link">

                &larr; Back to Customers

            </a>


            <!-- Page Heading -->

            <div class="customer-details-heading">

                <span class="details-page-label">
                    CUSTOMER MANAGEMENT
                </span>

                <h1>Customer Details</h1>

                <p>
                    View customer information and order history.
                </p>

            </div>


            <!-- Customer Information Card -->

            <section class="customer-information-card">


                <!-- Customer Profile Header -->

                <div class="customer-information-header">

                    <div class="details-avatar">

                        <%= escapeHtml(initial) %>

                    </div>

                    <div class="details-profile-info">

                        <h2>
                            <%= escapeHtml(customerName) %>
                        </h2>

                        <p>
                            Customer ID:
                            #<%= customer.getUserId() %>
                        </p>

                        <span class="customer-role-badge">

                            Registered Customer

                        </span>

                    </div>

                </div>


                <!-- Personal Information -->

                <div class="customer-information-body">

                    <h3>Personal Information</h3>

                    <div class="customer-information-grid">


                        <div class="information-item">

                            <span>Full Name</span>

                            <strong>
                                <%= escapeHtml(customerName) %>
                            </strong>

                        </div>


                        <div class="information-item">

                            <span>Email Address</span>

                            <strong>
                                <%= escapeHtml(
                                    customer.getEmail()) %>
                            </strong>

                        </div>


                        <div class="information-item">

                            <span>Phone Number</span>

                            <strong>
                                <%= escapeHtml(phone) %>
                            </strong>

                        </div>


                        <div class="information-item">

                            <span>Joined Date</span>

                            <strong>
                                <%= escapeHtml(joinedDate) %>
                            </strong>

                        </div>


                        <div class="information-item">

                            <span>Account Role</span>

                            <strong>Customer</strong>

                        </div>


                        <div class="information-item">

                            <span>Customer ID</span>

                            <strong>
                                #<%= customer.getUserId() %>
                            </strong>

                        </div>

                    </div>

                </div>

            </section>


            <!-- Order Statistics -->

            <div class="customer-order-stats">


                <!-- Total Orders -->

                <div class="details-stat-card">

                    <div class="details-stat-icon orange">
                        &#128722;
                    </div>

                    <div>

                        <p>Total Orders</p>

                        <h2>
                            <%= customer.getTotalOrders() %>
                        </h2>

                    </div>

                </div>


                <!-- Delivered Orders -->

                <div class="details-stat-card">

                    <div class="details-stat-icon green">
                        &#10003;
                    </div>

                    <div>

                        <p>Delivered Orders</p>

                        <h2>
                            <%= customer.getDeliveredOrders() %>
                        </h2>

                    </div>

                </div>


                <!-- Other Orders -->

                <div class="details-stat-card">

                    <div class="details-stat-icon blue">
                        &#128230;
                    </div>

                    <div>

                        <p>Other Orders</p>

                        <h2><%= otherOrders %></h2>

                    </div>

                </div>


                <!-- Cancelled Orders -->

                <div class="details-stat-card">

                    <div class="details-stat-icon red">
                        &#10005;
                    </div>

                    <div>

                        <p>Cancelled Orders</p>

                        <h2>
                            <%= customer.getCancelledOrders() %>
                        </h2>

                    </div>

                </div>

            </div>


            <!-- Order History -->

            <section class="customer-history-card">


                <div class="history-card-header">

                    <div>

                        <h2>Order History</h2>

                        <p>
                            All orders placed by this customer.
                        </p>

                    </div>

                    <span class="history-order-count">

                        <%= orders.size() %> Orders

                    </span>

                </div>


                <% if (orders.isEmpty()) { %>


                    <!-- Empty Order History -->

                    <div class="history-empty-state">

                        <div class="history-empty-icon">
                            &#128230;
                        </div>

                        <h3>No orders found</h3>

                        <p>
                            This customer has not placed
                            any orders yet.
                        </p>

                    </div>


                <% } else { %>


                    <!-- Order History Table -->

                    <div class="history-table-wrapper">

                        <table class="history-table">

                            <thead>

                                <tr>

                                    <th scope="col">Order ID</th>

                                    <th scope="col">Restaurant</th>

                                    <th scope="col">Order Date</th>

                                    <th scope="col">Total Amount</th>

                                    <th scope="col">Payment</th>

                                    <th scope="col">Order Status</th>

                                </tr>

                            </thead>

                            <tbody>

                            <%
                                for (int i = 0;
                                     i < orders.size(); i++) {

                                    Order order = orders.get(i);


                                    // Order date

                                    String orderDate =
                                        order.getCreatedAt() != null

                                        ? orderDateFormat.format(
                                            order.getCreatedAt())

                                        : "Not available";


                                    // Order amount

                                    String amount =
                                        order.getTotalAmount() != null

                                        ? currencyFormat.format(
                                            order.getTotalAmount())

                                        : "Not available";


                                    // Order status

                                    String status =
                                        order.getOrderStatus();

                                    if (status == null) {
                                        status = "UNKNOWN";
                                    }


                                    String statusClass = "unknown";

                                    String statusText = "Unknown";


                                    switch (status) {

                                        case "PLACED":

                                            statusClass = "placed";
                                            statusText = "Placed";
                                            break;

                                        case "CONFIRMED":

                                            statusClass = "confirmed";
                                            statusText = "Confirmed";
                                            break;

                                        case "PREPARING":

                                            statusClass = "preparing";
                                            statusText = "Preparing";
                                            break;

                                        case "OUT_FOR_DELIVERY":

                                            statusClass = "out-for-delivery";
                                            statusText = "Out for Delivery";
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

                                    String paymentStatus =
                                        order.getPaymentStatus();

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
                            %>

                                <tr>


                                    <!-- Order ID -->

                                    <td>

                                        <span class="history-order-id">

                                            #<%= order.getOrderId() %>

                                        </span>

                                    </td>


                                    <!-- Restaurant -->

                                    <td>

                                        <span class="history-restaurant">

                                            <%= escapeHtml(
                                                order.getRestaurantName()) %>

                                        </span>

                                    </td>


                                    <!-- Order Date -->

                                    <td>

                                        <span class="history-date">

                                            <%= escapeHtml(orderDate) %>

                                        </span>

                                    </td>


                                    <!-- Total Amount -->

                                    <td>

                                        <span class="history-amount">

                                            <%= escapeHtml(amount) %>

                                        </span>

                                    </td>


                                    <!-- Payment Details -->

                                    <td>

                                        <div class="history-payment">

                                            <span class="payment-method">

                                                <%= escapeHtml(
                                                    order.getPaymentMethod()
                                                    != null
                                                    ? order.getPaymentMethod()
                                                    : "Unknown") %>

                                            </span>

                                            <span class="payment-badge <%= paymentClass %>">

                                                <%= paymentText %>

                                            </span>

                                        </div>

                                    </td>


                                    <!-- Order Status -->

                                    <td>

                                        <span class="history-status <%= statusClass %>">

                                            <%= statusText %>

                                        </span>

                                    </td>

                                </tr>

                            <% } %>

                            </tbody>

                        </table>

                    </div>


                    <!-- Table Footer -->

                    <div class="history-card-footer">

                        <p>

                            Showing <%= orders.size() %>

                            order(s) placed by

                            <%= escapeHtml(customerName) %>.

                        </p>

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