<%@ page contentType="text/html;charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="model.DashboardStats" %>
<%@ page import="model.Order" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="java.text.NumberFormat" %>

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

    // Check Login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    // Check Admin Role

    if (!"SUPER_ADMIN".equals(
            session.getAttribute("userRole"))) {

        response.sendError(403,
            "You are not authorized to access this page.");

        return;
    }

    // Get Admin Name

    String adminName =
            (String) request.getAttribute("adminName");

    if (adminName == null || adminName.trim().isEmpty()) {
        adminName = "Admin";
    }

    // Get Dashboard Data

    DashboardStats stats =
            (DashboardStats) request.getAttribute("stats");

    Map<LocalDate, Integer> weeklyOrders =
            (Map<LocalDate, Integer>)
            request.getAttribute("weeklyOrders");

    List<Order> recentOrders =
            (List<Order>) request.getAttribute("recentOrders");

    String dashboardError =
            (String) request.getAttribute("dashboardError");

    boolean dataAvailable = stats != null
            && weeklyOrders != null
            && recentOrders != null
            && dashboardError == null;

    // Currency Formatter

    NumberFormat currencyFormat =
            NumberFormat.getCurrencyInstance(
                    Locale.forLanguageTag("en-IN"));

    // Date Formatter

    DateTimeFormatter dayFormatter =
            DateTimeFormatter.ofPattern("EEE", Locale.ENGLISH);

    DateTimeFormatter dateFormatter =
            DateTimeFormatter.ofPattern("dd MMM", Locale.ENGLISH);

    // Weekly Chart Maximum Value

    int maxOrders = 1;

    // Donut Chart Percentages

    double deliveredEnd = 0;
    double preparingEnd = 0;
    double activeEnd = 0;
    double cancelledEnd = 0;

    int otherOrders = 0;

    String donutStyle = "background: #e7e5e4;";

    if (dataAvailable) {

        for (int count : weeklyOrders.values()) {

            maxOrders = Math.max(maxOrders, count);
        }

        int total = stats.getTotalOrders();

        otherOrders = Math.max(0,
                total - stats.getDeliveredOrders()
                      - stats.getPreparingOrders()
                      - stats.getActiveOrders()
                      - stats.getCancelledOrders());

        if (total > 0) {

            deliveredEnd =
                stats.getDeliveredOrders() * 100.0 / total;

            preparingEnd = deliveredEnd +
                stats.getPreparingOrders() * 100.0 / total;

            activeEnd = preparingEnd +
                stats.getActiveOrders() * 100.0 / total;

            cancelledEnd = activeEnd +
                stats.getCancelledOrders() * 100.0 / total;

            donutStyle = String.format(
                Locale.US,

                "background: conic-gradient(" +
                "#22c55e 0%% %.4f%%, " +
                "#f97316 %.4f%% %.4f%%, " +
                "#3b82f6 %.4f%% %.4f%%, " +
                "#ef4444 %.4f%% %.4f%%, " +
                "#a8a29e %.4f%% 100%%);",

                deliveredEnd,
                deliveredEnd, preparingEnd,
                preparingEnd, activeEnd,
                activeEnd, cancelledEnd,
                cancelledEnd
            );
        }
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Admin Dashboard | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/admin.css?v=1">

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/dashboard.css?v=1">

</head>

<body>

    <div class="admin-layout">

        <!-- SIDEBAR -->

        <%@ include file="/WEB-INF/admin/includes/sidebar.jsp" %>

        <div class="admin-main">

            <!-- HEADER -->

            <%@ include file="/WEB-INF/admin/includes/header.jsp" %>

            <main class="admin-content">

                <!-- DASHBOARD HEADING -->

                <div class="dashboard-heading">

                    <h1>Dashboard Overview</h1>

                    <p>
                        Welcome back, <%= escapeHtml(adminName) %>!
                        Here's what's happening with FoodHub.
                    </p>

                </div>

                <% if (!dataAvailable) { %>

                    <!-- DATABASE ERROR -->

                    <div class="dashboard-note" role="alert">

                        <%= escapeHtml(
                            dashboardError != null
                            ? dashboardError
                            : "Dashboard data is unavailable."
                        ) %>

                        <a href="<%= contextPath %>/admin/dashboard">
                            Try Again
                        </a>

                    </div>

                <% } else { %>

                <!-- STATISTICS CARDS -->

                <section class="stats-grid">

                    <!-- TOTAL RESTAURANTS -->

                    <div class="stat-card">

                        <div class="stat-card-top">

                            <h3>Total Restaurants</h3>

                            <div class="stat-icon restaurant-icon">
                                &#127860;
                            </div>

                        </div>

                        <div class="stat-value">
                            <%= stats.getTotalRestaurants() %>
                        </div>

                        <p class="stat-description">
                            Registered restaurants
                        </p>

                    </div>

                    <!-- TOTAL CUSTOMERS -->

                    <div class="stat-card">

                        <div class="stat-card-top">

                            <h3>Total Customers</h3>

                            <div class="stat-icon customer-icon">
                                &#128101;
                            </div>

                        </div>

                        <div class="stat-value">
                            <%= stats.getTotalCustomers() %>
                        </div>

                        <p class="stat-description">
                            Registered customers
                        </p>

                    </div>

                    <!-- TOTAL ORDERS -->

                    <div class="stat-card">

                        <div class="stat-card-top">

                            <h3>Total Orders</h3>

                            <div class="stat-icon order-icon">
                                &#128722;
                            </div>

                        </div>

                        <div class="stat-value">
                            <%= stats.getTotalOrders() %>
                        </div>

                        <p class="stat-description">

                            <%= stats.getActiveOrders()
                                + stats.getPreparingOrders() %>
                            active orders

                        </p>

                    </div>

                    <!-- COMPLETED ORDER VALUE -->

                    <div class="stat-card">

                        <div class="stat-card-top">

                            <h3>Completed Order Value</h3>

                            <div class="stat-icon revenue-icon">
                                &#8377;
                            </div>

                        </div>

                        <div class="stat-value">

                            <%= currencyFormat.format(
                                stats.getCompletedOrderValue()) %>

                        </div>

                        <p class="stat-description">

                            <%= stats.getDeliveredOrders() %>
                            delivered orders

                        </p>

                    </div>

                </section>

                <!-- CHARTS SECTION -->

                <section class="charts-grid">

                    <!-- WEEKLY ORDERS CHART -->

                    <div class="chart-card">

                        <div class="chart-header">

                            <h2>Weekly Orders</h2>

                            <p>Orders received in the last 7 days</p>

                        </div>

                        <div class="bar-chart">

                            <%
                                for (Map.Entry<LocalDate, Integer>
                                        entry : weeklyOrders.entrySet()) {

                                    LocalDate date = entry.getKey();

                                    int count = entry.getValue();

                                    double height =
                                        count * 100.0 / maxOrders;

                                    String barHeight =
                                        String.format(
                                            Locale.US,
                                            "%.2f",
                                            height
                                        );
                            %>

                            <div class="bar-column"
                                 title="<%= date.format(dateFormatter) %>">

                                <span class="bar-value">
                                    <%= count %>
                                </span>

                                <div class="bar-track">

                                    <div class="bar-fill"
                                     style='<%= "height: " + barHeight + "%;" %>'>
                                    </div>

                                </div>

                                <span class="bar-label">
                                    <%= date.format(dayFormatter) %>
                                </span>

                                <span class="bar-label">
                                    <%= date.format(dateFormatter) %>
                                </span>

                            </div>

                            <% } %>

                        </div>

                    </div>

                    <!-- ORDER STATUS DONUT CHART -->

                    <div class="chart-card">

                        <div class="chart-header">

                            <h2>Order Status</h2>

                            <p>Overall order distribution</p>

                        </div>

                        <div class="donut-container">

                           <div class="donut-chart"
                                 style='<%= donutStyle %>'>

                                <div class="donut-center">

                                    <h3>
                                        <%= stats.getTotalOrders() %>
                                    </h3>

                                    <p>Total Orders</p>

                                </div>

                            </div>

                            <div class="chart-legend">

                                <!-- DELIVERED -->

                                <div class="legend-item">

                                    <span class="legend-dot
                                                 legend-delivered">
                                    </span>

                                    <span>Delivered</span>

                                    <span class="legend-count">
                                        <%= stats.getDeliveredOrders() %>
                                    </span>

                                </div>

                                <!-- PREPARING -->

                                <div class="legend-item">

                                    <span class="legend-dot
                                                 legend-preparing">
                                    </span>

                                    <span>Preparing</span>

                                    <span class="legend-count">
                                        <%= stats.getPreparingOrders() %>
                                    </span>

                                </div>

                                <!-- ACTIVE -->

                                <div class="legend-item">

                                    <span class="legend-dot
                                                 legend-active">
                                    </span>

                                    <span>Other Active Orders</span>

                                    <span class="legend-count">
                                        <%= stats.getActiveOrders() %>
                                    </span>

                                </div>

                                <!-- CANCELLED -->

                                <div class="legend-item">

                                    <span class="legend-dot
                                                 legend-cancelled">
                                    </span>

                                    <span>Cancelled</span>

                                    <span class="legend-count">
                                        <%= stats.getCancelledOrders() %>
                                    </span>

                                </div>

                                <% if (otherOrders > 0) { %>

                                <div class="legend-item">

                                    <span class="legend-dot"
                                          style="background: #a8a29e;">
                                    </span>

                                    <span>Other / Unknown</span>

                                    <span class="legend-count">
                                        <%= otherOrders %>
                                    </span>

                                </div>

                                <% } %>

                            </div>

                        </div>

                    </div>

                </section>

                <!-- RECENT ORDERS -->

                <section class="recent-orders">

                    <div class="section-header">

                        <div>

                            <h2>Recent Orders</h2>

                            <p>
                                Latest customer orders across
                                all restaurants
                            </p>

                        </div>

                        <span class="view-all-btn disabled">
                            View All
                        </span>

                    </div>

                    <div class="table-wrapper">

                        <table class="orders-table">

                            <thead>

                                <tr>
                                    <th>Order ID</th>
                                    <th>Restaurant</th>
                                    <th>Customer</th>
                                    <th>Amount</th>
                                    <th>Status</th>
                                </tr>

                            </thead>

                            <tbody>

                            <% if (recentOrders.isEmpty()) { %>

                                <tr>

                                    <td colspan="5"
                                        class="empty-state">

                                        No orders available yet.

                                    </td>

                                </tr>

                            <% } else {

                                for (Order order : recentOrders) {

                                    String status =
                                            order.getOrderStatus();

                                    String statusClass = "";
                                    String statusText = "Unknown";

                                    if (status != null) {

                                        switch (status) {

                                            case "PLACED":
                                                statusClass =
                                                    "status-placed";
                                                statusText = "Placed";
                                                break;

                                            case "CONFIRMED":
                                                statusClass =
                                                    "status-confirmed";
                                                statusText = "Confirmed";
                                                break;

                                            case "PREPARING":
                                                statusClass =
                                                    "status-preparing";
                                                statusText = "Preparing";
                                                break;

                                            case "OUT_FOR_DELIVERY":
                                                statusClass =
                                                    "status-out-for-delivery";
                                                statusText =
                                                    "Out for Delivery";
                                                break;

                                            case "DELIVERED":
                                                statusClass =
                                                    "status-delivered";
                                                statusText = "Delivered";
                                                break;

                                            case "CANCELLED":
                                                statusClass =
                                                    "status-cancelled";
                                                statusText = "Cancelled";
                                                break;

                                            default:
                                                statusText = "Unknown";
                                        }
                                    }

                                    String customerName =
                                            order.getCustomerName();

                                    if (customerName == null ||
                                            customerName.trim().isEmpty()) {

                                        customerName = "Customer";
                                    }
                            %>

                                <tr>

                                    <td class="order-id">
                                        #<%= order.getOrderId() %>
                                    </td>

                                    <td>
                                        <%= escapeHtml(
                                            order.getRestaurantName()) %>
                                    </td>

                                    <td>
                                        <%= escapeHtml(customerName) %>
                                    </td>

                                    <td class="order-amount">

                                        <%= currencyFormat.format(
                                            order.getTotalAmount()) %>

                                    </td>

                                    <td>

                                        <span class="status-badge
                                                     <%= statusClass %>">

                                            <%= statusText %>

                                        </span>

                                    </td>

                                </tr>

                            <%
                                }
                            }
                            %>

                            </tbody>

                        </table>

                    </div>

                </section>

                <% } %>

            </main>

            <!-- FOOTER -->

            <%@ include file="/WEB-INF/admin/includes/footer.jsp" %>

        </div>

    </div>

</body>

</html>