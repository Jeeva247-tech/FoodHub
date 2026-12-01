<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.math.BigDecimal" %>

<%@ page import="model.Order" %>
<%@ page import="dao.OrderDAO" %>
<%@ page import="daoImpl.OrderDAOImpl" %>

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

    // 1. Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");

        return;
    }

    int userId =
        (Integer) session.getAttribute("userId");

    String userName =
        (String) session.getAttribute("userName");

    // 2. Get recently placed order IDs

    List<Integer> placedOrderIds =
        (List<Integer>) session.getAttribute("placedOrderIds");

    if (placedOrderIds == null ||
        placedOrderIds.isEmpty()) {

        response.sendRedirect(
            contextPath + "/restaurants");

        return;
    }

    // 3. Retrieve order details

    OrderDAO orderDAO = new OrderDAOImpl();

    List<Order> orders = new ArrayList<>();

    BigDecimal grandTotal = BigDecimal.ZERO;

    BigDecimal totalDeliveryFee = BigDecimal.ZERO;

    for (int i = 0; i < placedOrderIds.size(); i++) {

        int orderId = placedOrderIds.get(i);

        Order order =
            orderDAO.getOrderById(orderId, userId);

        if (order != null) {

            orders.add(order);

            grandTotal = grandTotal.add(
                order.getTotalAmount());

            totalDeliveryFee = totalDeliveryFee.add(
                order.getDeliveryFee());
        }
    }

    // 4. Check whether orders exist

    if (orders.isEmpty()) {

        response.sendRedirect(
            contextPath + "/restaurants");

        return;
    }

    // 5. Get customer delivery details

    Order firstOrder = orders.get(0);

    // 6. Calculate food item total

    BigDecimal itemTotal =
        grandTotal.subtract(totalDeliveryFee);
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>FoodHub | Order Successful</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/orderSuccess.css?v=2">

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

            <a href="<%= contextPath %>/myOrders">

                My Orders

            </a>

            <span class="user-name">

                Hi, <%= escapeHtml(userName) %>

            </span>

        </nav>

    </header>


    <!-- Main Success Container -->

    <main class="success-container">

        <!-- Success Message -->

        <div class="success-header">

            <div class="success-icon">

                &#10003;

            </div>

            <h1>Order Placed Successfully!</h1>

            <p>
                Thank you for ordering with FoodHub.
                Your order has been placed successfully.
            </p>

            <span class="status-badge">

                Order Placed

            </span>

        </div>


        <!-- Order Details -->

        <section class="details-card">

            <h2>Order Details</h2>

            <p>

                You have placed <%= orders.size() %>
                restaurant order(s).

            </p>

            <% for (int i = 0; i < orders.size(); i++) {

                Order order = orders.get(i);

                String restaurantName =
                    order.getRestaurantName();

                if (restaurantName == null ||
                    restaurantName.trim().isEmpty()) {

                    restaurantName =
                        "Restaurant #" +
                        order.getRestaurantId();
                }
            %>

                <div class="order-row">

                    <div class="order-info">

                        <h3>

                            <%= escapeHtml(
                                restaurantName) %>

                        </h3>

                        <p>

                            Order ID:
                            #<%= order.getOrderId() %>

                        </p>

                        <p>

                            Status:

                            <span class="order-status">

                                <%= escapeHtml(
                                    order.getOrderStatus()) %>

                            </span>

                        </p>

                    </div>

                    <div class="order-amount">

                        <strong>

                            ₹<%= order.getTotalAmount() %>

                        </strong>

                    </div>

                </div>

            <% } %>

        </section>


        <!-- Delivery Details -->

        <section class="details-card">

            <h2>Delivery Details</h2>

            <div class="detail-row">

                <span>Customer Name</span>

                <strong>

                    <%= escapeHtml(
                        firstOrder.getCustomerName()) %>

                </strong>

            </div>

            <div class="detail-row">

                <span>Phone Number</span>

                <strong>

                    <%= escapeHtml(
                        firstOrder.getCustomerPhone()) %>

                </strong>

            </div>

            <div class="detail-row">

                <span>Delivery Address</span>

                <strong>

                    <%= escapeHtml(
                        firstOrder.getDeliveryAddress()) %>

                </strong>

            </div>

        </section>


        <!-- Payment Summary -->

        <section class="details-card">

            <h2>Payment Summary</h2>

            <div class="detail-row">

                <span>Item Total</span>

                <strong>

                    ₹<%= itemTotal %>

                </strong>

            </div>

            <div class="detail-row">

                <span>Delivery Fee</span>

                <strong>

                    ₹<%= totalDeliveryFee %>

                </strong>

            </div>

            <div class="detail-row">

                <span>Payment Method</span>

                <strong>

                    <%= "COD".equals(
                        firstOrder.getPaymentMethod())
                        ? "Cash on Delivery"
                        : escapeHtml(
                            firstOrder.getPaymentMethod()) %>

                </strong>

            </div>

            <div class="detail-row">

                <span>Payment Status</span>

                <strong class="payment-pending">

                    <%= escapeHtml(
                        firstOrder.getPaymentStatus()) %>

                </strong>

            </div>

            <div class="detail-row grand-total">

                <span>Grand Total</span>

                <strong>

                    ₹<%= grandTotal %>

                </strong>

            </div>

        </section>


        <!-- Action Buttons -->

        <div class="action-buttons">

            <a href="<%= contextPath %>/restaurants"
               class="continue-btn">

                Continue Shopping

            </a>

            <!-- Newly Added My Orders Button -->

            <a href="<%= contextPath %>/myOrders"
               class="my-orders-btn">

                My Orders

            </a>

        </div>

    </main>


    <!-- Footer -->

    <footer>

        <p>&copy; 2026 FoodHub. All rights reserved.</p>

    </footer>

</body>

</html>