package servlet.admin;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Locale;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.AdminOrderDAO;
import daoImpl.AdminOrderDAOImpl;
import model.Order;

@WebServlet("/admin/orders")
public class AdminOrderServlet extends HttpServlet {

    private final AdminOrderDAO orderDAO =
            new AdminOrderDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        String contextPath = request.getContextPath();


        // 1. Check admin login

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                contextPath + "/login.jsp");

            return;
        }


        // 2. Check Super Admin role

        if (!"SUPER_ADMIN".equals(
                session.getAttribute("userRole"))) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN);

            return;
        }


        // 3. Receive search keyword

        String keyword = request.getParameter("keyword");

        if (keyword == null) {
            keyword = "";
        }

        keyword = keyword.trim();

        if (keyword.length() > 100) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Search keyword is too long");

            return;
        }


        // 4. Receive selected order status

        String status = request.getParameter("status");

        if (status == null || status.trim().isEmpty()) {

            status = "ALL";

        } else {

            status = status.trim().toUpperCase(Locale.ROOT);
        }


        // 5. Validate order status

        if (!isValidStatus(status)) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid order status");

            return;
        }


        request.setAttribute("keyword", keyword);

        request.setAttribute("selectedStatus", status);

        request.setAttribute(
            "adminName",
            session.getAttribute("userName"));


        try {

            // 6. Retrieve all orders

            List<Order> allOrders =
                    orderDAO.getAllOrders();


            // 7. Calculate order statistics

            int totalOrders = allOrders.size();

            int activeOrders = 0;

            int deliveredOrders = 0;

            int cancelledOrders = 0;


            for (int i = 0; i < allOrders.size(); i++) {

                Order order = allOrders.get(i);

                String orderStatus =
                        order.getOrderStatus();


                if ("DELIVERED".equals(orderStatus)) {

                    deliveredOrders++;

                } else if ("CANCELLED".equals(orderStatus)) {

                    cancelledOrders++;

                } else if (
                    "PLACED".equals(orderStatus) ||
                    "CONFIRMED".equals(orderStatus) ||
                    "PREPARING".equals(orderStatus) ||
                    "OUT_FOR_DELIVERY".equals(orderStatus)) {

                    activeOrders++;
                }
            }


            // 8. Search and filter orders

            List<Order> orders;

            if (keyword.isEmpty() &&
                "ALL".equals(status)) {

                orders = allOrders;

            } else {

                orders = orderDAO.filterOrders(
                    keyword, status);
            }


            // 9. Send data to JSP

            request.setAttribute("orders", orders);

            request.setAttribute(
                "totalOrders", totalOrders);

            request.setAttribute(
                "activeOrders", activeOrders);

            request.setAttribute(
                "deliveredOrders", deliveredOrders);

            request.setAttribute(
                "cancelledOrders", cancelledOrders);

            request.setAttribute(
                "resultCount", orders.size());


        } catch (SQLException e) {

            log("Unable to load admin orders", e);

            response.setStatus(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR);

            request.setAttribute(
                "orderError",
                "Unable to load orders. Please try again.");
        }


        // 10. Forward to Orders JSP

        request.getRequestDispatcher(
            "/WEB-INF/admin/orders.jsp")
            .forward(request, response);
    }


    // Validate selected status

    private boolean isValidStatus(String status) {

        switch (status) {

            case "ALL":
            case "PLACED":
            case "CONFIRMED":
            case "PREPARING":
            case "OUT_FOR_DELIVERY":
            case "DELIVERED":
            case "CANCELLED":

                return true;

            default:

                return false;
        }
    }
}