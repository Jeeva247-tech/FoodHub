<%@ page contentType="text/html;charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.text.NumberFormat" %>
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


    // Check Super Admin role

    if (!"SUPER_ADMIN".equals(
            session.getAttribute("userRole"))) {

        response.sendError(403);

        return;
    }


    // Retrieve orders

    List<Order> orders =
        (List<Order>) request.getAttribute("orders");


    // Retrieve statistics

    Integer totalOrders =
        (Integer) request.getAttribute("totalOrders");

    Integer activeOrders =
        (Integer) request.getAttribute("activeOrders");

    Integer deliveredOrders =
        (Integer) request.getAttribute("deliveredOrders");

    Integer cancelledOrders =
        (Integer) request.getAttribute("cancelledOrders");

    Integer resultCount =
        (Integer) request.getAttribute("resultCount");


    // Retrieve search keyword

    String keyword =
        (String) request.getAttribute("keyword");

    if (keyword == null) {
        keyword = "";
    }


    // Retrieve selected status

    String selectedStatus =
        (String) request.getAttribute("selectedStatus");

    if (selectedStatus == null) {
        selectedStatus = "ALL";
    }


    // Retrieve error message

    String orderError =
        (String) request.getAttribute("orderError");


    // Check whether data is available

    boolean dataAvailable =
        orders != null &&
        totalOrders != null &&
        activeOrders != null &&
        deliveredOrders != null &&
        cancelledOrders != null &&
        resultCount != null;


    // Date format

    SimpleDateFormat dateFormat =
        new SimpleDateFormat("dd MMM yyyy, hh:mm a");


    // Currency format

    NumberFormat currencyFormat =
        NumberFormat.getCurrencyInstance(
            Locale.forLanguageTag("en-IN"));
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Orders | FoodHub Admin</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/admin.css?v=1">

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/orders.css?v=1">

</head>

<body>

<div class="admin-layout">


    <!-- Sidebar -->

    <%@ include file="/WEB-INF/admin/includes/sidebar.jsp" %>


    <div class="admin-main">


        <!-- Header -->

        <%@ include file="/WEB-INF/admin/includes/header.jsp" %>


        <main class="admin-content">


            <!-- Page Heading -->

            <div class="orders-page-heading">

                <span class="orders-page-label">

                    ORDER MANAGEMENT

                </span>

                <h1>Orders</h1>

                <p>

                    Manage and monitor all FoodHub orders.

                </p>

            </div>


            <% if (orderError != null || !dataAvailable) { %>


                <!-- Error Message -->

                <div class="orders-error">

                    <h3>Unable to load orders</h3>

                    <p>

                        <%= escapeHtml(
                            orderError != null
                            ? orderError
                            : "Order information is unavailable."
                        ) %>

                    </p>

                    <a href="<%= contextPath %>/admin/orders"
                       class="orders-retry-btn">

                        Try Again

                    </a>

                </div>


            <% } else { %>


                <!-- Order Statistics -->

                <div class="orders-stats">


                    <!-- Total Orders -->

                    <div class="orders-stat-card">

                        <div class="orders-stat-icon orange">

                            &#128722;

                        </div>

                        <div class="orders-stat-info">

                            <p>Total Orders</p>

                            <h2><%= totalOrders %></h2>

                            <span>All customer orders</span>

                        </div>

                    </div>


                    <!-- Active Orders -->

                    <div class="orders-stat-card">

                        <div class="orders-stat-icon blue">

                            &#128230;

                        </div>

                        <div class="orders-stat-info">

                            <p>Active Orders</p>

                            <h2><%= activeOrders %></h2>

                            <span>Orders in progress</span>

                        </div>

                    </div>


                    <!-- Delivered Orders -->

                    <div class="orders-stat-card">

                        <div class="orders-stat-icon green">

                            &#10003;

                        </div>

                        <div class="orders-stat-info">

                            <p>Delivered Orders</p>

                            <h2><%= deliveredOrders %></h2>

                            <span>Successfully delivered</span>

                        </div>

                    </div>


                    <!-- Cancelled Orders -->

                    <div class="orders-stat-card">

                        <div class="orders-stat-icon red">

                            &#10005;

                        </div>

                        <div class="orders-stat-info">

                            <p>Cancelled Orders</p>

                            <h2><%= cancelledOrders %></h2>

                            <span>Cancelled customer orders</span>

                        </div>

                    </div>

                </div>


                <!-- Orders List Card -->

                <section class="orders-list-card">


                    <!-- List Header -->

                    <div class="orders-list-header">

                        <div>

                            <h2>All Orders</h2>

                            <p>

                                View and manage customer orders.

                            </p>

                        </div>


                        <!-- Search and Filter Form -->

                        <form action="<%= contextPath %>/admin/orders"
                              method="get"
                              class="orders-search-form">


                            <!-- Search Input -->

                            <input type="search"
                                   name="keyword"
                                   placeholder="Search ID, customer, restaurant..."
                                   aria-label="Search orders"
                                   maxlength="100"
                                   value="<%= escapeHtml(keyword) %>">


                            <!-- Status Filter -->

                            <select name="status"
                                    aria-label="Filter by order status">

                                <option value="ALL"
                                    <%= "ALL".equals(selectedStatus)
                                        ? "selected" : "" %>>

                                    All Status

                                </option>

                                <option value="PLACED"
                                    <%= "PLACED".equals(selectedStatus)
                                        ? "selected" : "" %>>

                                    Placed

                                </option>

                                <option value="CONFIRMED"
                                    <%= "CONFIRMED".equals(selectedStatus)
                                        ? "selected" : "" %>>

                                    Confirmed

                                </option>

                                <option value="PREPARING"
                                    <%= "PREPARING".equals(selectedStatus)
                                        ? "selected" : "" %>>

                                    Preparing

                                </option>

                                <option value="OUT_FOR_DELIVERY"
                                    <%= "OUT_FOR_DELIVERY".equals(selectedStatus)
                                        ? "selected" : "" %>>

                                    Out for Delivery

                                </option>

                                <option value="DELIVERED"
                                    <%= "DELIVERED".equals(selectedStatus)
                                        ? "selected" : "" %>>

                                    Delivered

                                </option>

                                <option value="CANCELLED"
                                    <%= "CANCELLED".equals(selectedStatus)
                                        ? "selected" : "" %>>

                                    Cancelled

                                </option>

                            </select>


                            <!-- Search Button -->

                            <button type="submit"
                                    class="orders-search-btn">

                                Search

                            </button>


                            <!-- Clear Button -->

                            <% if (!keyword.isEmpty() ||
                                   !"ALL".equals(selectedStatus)) { %>

                                <a href="<%= contextPath %>/admin/orders"
                                   class="orders-clear-btn">

                                    Clear

                                </a>

                            <% } %>

                        </form>

                    </div>


                    <!-- Result Information -->

                    <div class="orders-result-info">

                        Showing <strong><%= resultCount %></strong>

                        of <strong><%= totalOrders %></strong> orders

                        <% if (!keyword.isEmpty()) { %>

                            for "<%= escapeHtml(keyword) %>"

                        <% } %>

                        <% if (!"ALL".equals(selectedStatus)) { %>

                            with status

                            <strong>

                                <%= escapeHtml(
                                    selectedStatus.replace("_", " ")
                                ) %>

                            </strong>

                        <% } %>

                    </div>


                    <% if (orders.isEmpty()) { %>


                        <!-- Empty State -->

                        <div class="orders-empty-state">

                            <div class="orders-empty-icon">

                                &#128230;

                            </div>

                            <h3>No orders found</h3>

                            <p>

                                No orders match your current search
                                or selected status.

                            </p>

                            <a href="<%= contextPath %>/admin/orders"
                               class="orders-retry-btn">

                                View All Orders

                            </a>

                        </div>


                    <% } else { %>


                        <!-- Orders Table -->

                        <div class="orders-table-wrapper">

                            <table class="orders-table">

                                <thead>

                                    <tr>

                                        <th scope="col">Order ID</th>

                                        <th scope="col">Customer</th>

                                        <th scope="col">Restaurant</th>

                                        <th scope="col">Order Date</th>

                                        <th scope="col">Amount</th>

                                        <th scope="col">Payment</th>

                                        <th scope="col">Status</th>

                                        <th scope="col">Action</th>

                                    </tr>

                                </thead>


                                <tbody>

                                <%
                                    for (int i = 0;
                                         i < orders.size(); i++) {

                                        Order order = orders.get(i);


                                        // Customer name

                                        String customerName =
                                            order.getCustomerName();

                                        if (customerName == null ||
                                            customerName.trim().isEmpty()) {

                                            customerName = "Customer";
                                        }


                                        // Customer avatar

                                        String initial =
                                            customerName.trim()
                                                .substring(0, 1)
                                                .toUpperCase(Locale.ROOT);


                                        // Phone number

                                        String phone =
                                            order.getCustomerPhone();

                                        if (phone == null ||
                                            phone.trim().isEmpty()) {

                                            phone = "Not provided";
                                        }


                                        // Order date

                                        String orderDate =
                                            order.getCreatedAt() != null

                                            ? dateFormat.format(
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

                                            <span class="admin-order-id">

                                                #<%= order.getOrderId() %>

                                            </span>

                                        </td>


                                        <!-- Customer Information -->

                                        <td>

                                            <div class="order-customer-profile">

                                                <div class="order-customer-avatar">

                                                    <%= escapeHtml(initial) %>

                                                </div>

                                                <div class="order-customer-info">

                                                    <h4>

                                                        <%= escapeHtml(
                                                            customerName
                                                        ) %>

                                                    </h4>

                                                    <span>

                                                        <%= escapeHtml(phone) %>

                                                    </span>

                                                </div>

                                            </div>

                                        </td>


                                        <!-- Restaurant -->

                                        <td>

                                            <span class="order-restaurant-name">

                                                <%= escapeHtml(
                                                    order.getRestaurantName()
                                                ) %>

                                            </span>

                                        </td>


                                        <!-- Order Date -->

                                        <td>

                                            <span class="admin-order-date">

                                                <%= escapeHtml(orderDate) %>

                                            </span>

                                        </td>


                                        <!-- Amount -->

                                        <td>

                                            <span class="admin-order-amount">

                                                <%= escapeHtml(amount) %>

                                            </span>

                                        </td>


                                        <!-- Payment Information -->

                                        <td>

                                            <div class="admin-order-payment">

                                                <span class="order-payment-method">

                                                    <%= escapeHtml(
                                                        order.getPaymentMethod()
                                                        != null
                                                        ? order.getPaymentMethod()
                                                        : "Unknown"
                                                    ) %>

                                                </span>

                                                <span class="order-payment-badge <%= paymentClass %>">

                                                    <%= paymentText %>

                                                </span>

                                            </div>

                                        </td>


                                        <!-- Order Status -->

                                        <td>

                                            <span class="admin-order-status <%= statusClass %>">

                                                <%= statusText %>

                                            </span>

                                        </td>


                                        <!-- View Details -->

                                        <td>

    <a href="<%= contextPath %>/admin/orderDetails?orderId=<%= order.getOrderId() %>"
       class="view-order-btn">

        View Details

    </a>

</td>

                                    </tr>

                                <% } %>

                                </tbody>

                            </table>

                        </div>


                        <!-- Table Footer -->

                        <div class="orders-table-footer">

                            <p>

                                Showing <%= resultCount %>

                                of <%= totalOrders %> orders.

                            </p>

                        </div>

                    <% } %>

                </section>

            <% } %>

        </main>


        <!-- Footer -->

        <%@ include file="/WEB-INF/admin/includes/footer.jsp" %>

    </div>

</div>

</body>

</html>