<%@ page contentType="text/html;charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="model.CustomerDetails" %>

<%!
    // Prevent HTML injection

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


    // Check admin login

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


    // Retrieve customer list

    List<CustomerDetails> customers =
        (List<CustomerDetails>)
        request.getAttribute("customers");


    // Retrieve statistics

    Integer totalCustomers =
        (Integer) request.getAttribute("totalCustomers");

    Integer totalOrders =
        (Integer) request.getAttribute("totalOrders");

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


    // Retrieve error message

    String customerError =
        (String) request.getAttribute("customerError");


    // Check whether data is available

    boolean dataAvailable =
        customers != null &&
        totalCustomers != null &&
        totalOrders != null &&
        deliveredOrders != null &&
        cancelledOrders != null &&
        resultCount != null;


    // Date format

    SimpleDateFormat dateFormat =
        new SimpleDateFormat("dd MMM yyyy");
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Customers | FoodHub Admin</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/admin.css?v=1">

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/customers.css?v=1">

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

            <div class="customer-page-heading">

                <div>

                    <span class="customer-page-label">
                        CUSTOMER MANAGEMENT
                    </span>

                    <h1>Customers</h1>

                    <p>
                        View and manage registered FoodHub customers.
                    </p>

                </div>

            </div>


            <% if (!dataAvailable) { %>


                <!-- Error Message -->

                <div class="customer-error">

                    <h3>Unable to load customers</h3>

                    <p>
                        <%= escapeHtml(
                            customerError != null
                            ? customerError
                            : "Customer information is unavailable."
                        ) %>
                    </p>

                    <a href="<%= contextPath %>/admin/customers"
                       class="retry-btn">

                        Try Again

                    </a>

                </div>


            <% } else { %>


                <!-- Statistics Cards -->

                <div class="customer-stats">


                    <!-- Total Customers -->

                    <div class="customer-stat-card">

                        <div class="customer-stat-icon orange">
                            &#128101;
                        </div>

                        <div class="customer-stat-info">

                            <p>Total Customers</p>

                            <h2><%= totalCustomers %></h2>

                            <span>Registered customers</span>

                        </div>

                    </div>


                    <!-- Total Orders -->

                    <div class="customer-stat-card">

                        <div class="customer-stat-icon blue">
                            &#128722;
                        </div>

                        <div class="customer-stat-info">

                            <p>Total Orders</p>

                            <h2><%= totalOrders %></h2>

                            <span>Orders placed by customers</span>

                        </div>

                    </div>


                    <!-- Delivered Orders -->

                    <div class="customer-stat-card">

                        <div class="customer-stat-icon green">
                            &#10003;
                        </div>

                        <div class="customer-stat-info">

                            <p>Delivered Orders</p>

                            <h2><%= deliveredOrders %></h2>

                            <span>Successfully delivered</span>

                        </div>

                    </div>


                    <!-- Cancelled Orders -->

                    <div class="customer-stat-card">

                        <div class="customer-stat-icon red">
                            &#10005;
                        </div>

                        <div class="customer-stat-info">

                            <p>Cancelled Orders</p>

                            <h2><%= cancelledOrders %></h2>

                            <span>Cancelled customer orders</span>

                        </div>

                    </div>

                </div>


                <!-- Customer List Section -->

                <section class="customer-list-card">


                    <!-- List Header -->

                    <div class="customer-list-header">

                        <div>

                            <h2>All Customers</h2>

                            <p>
                                View registered customers and
                                their order activity.
                            </p>

                        </div>


                        <!-- Search Form -->

                        <form
                            action="<%= contextPath %>/admin/customers"
                            method="get"
                            class="customer-search-form">

                            <input
                                type="search"
                                name="keyword"
                                placeholder="Search name, email or phone..."
                                aria-label="Search customers"
                                maxlength="100"
                                value="<%= escapeHtml(keyword) %>">

                            <button type="submit"
                                    class="customer-search-btn">

                                Search

                            </button>


                            <% if (!keyword.isEmpty()) { %>

                                <a href="<%= contextPath %>/admin/customers"
                                   class="customer-clear-btn">

                                    Clear

                                </a>

                            <% } %>

                        </form>

                    </div>


                    <!-- Search Result Information -->

                    <div class="customer-result-info">

                        <% if (!keyword.isEmpty()) { %>

                            <p>

                                <strong><%= resultCount %></strong>

                                result(s) found for

                                "<%= escapeHtml(keyword) %>"

                            </p>

                        <% } else { %>

                            <p>

                                Showing

                                <strong><%= resultCount %></strong>

                                registered customer(s)

                            </p>

                        <% } %>

                    </div>


                    <% if (customers.isEmpty()) { %>


                        <!-- Empty State -->

                        <div class="customer-empty-state">

                            <div class="empty-customer-icon">
                                &#128101;
                            </div>

                            <h3>No customers found</h3>

                            <% if (!keyword.isEmpty()) { %>

                                <p>
                                    Try searching with a different
                                    name, email or phone number.
                                </p>

                                <a href="<%= contextPath %>/admin/customers"
                                   class="retry-btn">

                                    View All Customers

                                </a>

                            <% } else { %>

                                <p>
                                    No customers have registered yet.
                                </p>

                            <% } %>

                        </div>


                    <% } else { %>


                        <!-- Customer Table -->

                        <div class="customer-table-wrapper">

                            <table class="customer-table">

                                <thead>

                                    <tr>

                                        <th scope="col">ID</th>

                                        <th scope="col">Customer</th>

                                        <th scope="col">Contact</th>

                                        <th scope="col">Joined Date</th>

                                        <th scope="col">Total Orders</th>

                                        <th scope="col">Delivered</th>

                                        <th scope="col">Cancelled</th>

                                        <th scope="col">Action</th>

                                    </tr>

                                </thead>


                                <tbody>

                                <%
                                    for (int i = 0;
                                         i < customers.size(); i++) {

                                        CustomerDetails customer =
                                            customers.get(i);


                                        String customerName =
                                            customer.getName();

                                        if (customerName == null ||
                                            customerName.trim().isEmpty()) {

                                            customerName = "Customer";
                                        }


                                        String initial =
                                            customerName.trim()
                                                .substring(0, 1)
                                                .toUpperCase();


                                        String phone =
                                            customer.getPhone();

                                        if (phone == null ||
                                            phone.trim().isEmpty()) {

                                            phone = "Not provided";
                                        }


                                        String joinedDate =
                                            customer.getCreatedAt() != null

                                            ? dateFormat.format(
                                                customer.getCreatedAt())

                                            : "Not available";
                                %>

                                    <tr>


                                        <!-- Customer ID -->

                                        <td>

                                            <span class="customer-id">

                                                #<%= customer.getUserId() %>

                                            </span>

                                        </td>


                                        <!-- Customer Name -->

                                        <td>

                                            <div class="customer-profile">

                                                <div class="customer-avatar">

                                                    <%= escapeHtml(initial) %>

                                                </div>

                                                <div class="customer-name">

                                                    <h4>

                                                        <%= escapeHtml(
                                                            customerName) %>

                                                    </h4>

                                                    <span>Customer</span>

                                                </div>

                                            </div>

                                        </td>


                                        <!-- Contact Details -->

                                        <td>

                                            <div class="customer-contact">

                                                <span class="customer-email">

                                                    <%= escapeHtml(
                                                        customer.getEmail()) %>

                                                </span>

                                                <span class="customer-phone">

                                                    <%= escapeHtml(phone) %>

                                                </span>

                                            </div>

                                        </td>


                                        <!-- Joined Date -->

                                        <td>

                                            <span class="customer-date">

                                                <%= escapeHtml(joinedDate) %>

                                            </span>

                                        </td>


                                        <!-- Total Orders -->

                                        <td>

                                            <span class="order-count">

                                                <%= customer.getTotalOrders() %>

                                            </span>

                                        </td>


                                        <!-- Delivered Orders -->

                                        <td>

                                            <span class="delivered-count">

                                                <%= customer.getDeliveredOrders() %>

                                            </span>

                                        </td>


                                        <!-- Cancelled Orders -->

                                        <td>

                                            <span class="cancelled-count">

                                                <%= customer.getCancelledOrders() %>

                                            </span>

                                        </td>


                                        <!-- View Details -->

                                        <td>

                                        <a href="<%= contextPath %>/admin/customerDetails?userId=<%= customer.getUserId() %>"
                                             class="view-customer-btn">

                                                      View Details

                                         </a>

                                    </td>

                                    </tr>

                                <% } %>

                                </tbody>

                            </table>

                        </div>


                        <!-- Table Footer -->

                        <div class="customer-table-footer">

                            <p>

                                Showing <%= resultCount %>

                                of <%= totalCustomers %> customers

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