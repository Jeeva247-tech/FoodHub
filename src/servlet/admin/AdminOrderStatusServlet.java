package servlet.admin;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Objects;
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

@WebServlet("/admin/updateOrderStatus")
public class AdminOrderStatusServlet extends HttpServlet {

    private final AdminOrderDAO orderDAO =
            new AdminOrderDAOImpl();

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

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


        // 3. Validate CSRF token

        String csrfToken =
                request.getParameter("csrfToken");

        Object sessionToken =
                session.getAttribute("csrfToken");

        if (csrfToken == null ||
            sessionToken == null ||
            !Objects.equals(csrfToken, sessionToken)) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Invalid security token");

            return;
        }


        // 4. Retrieve order ID

        int orderId;

        try {

            orderId = Integer.parseInt(
                request.getParameter("orderId"));

            if (orderId <= 0) {

                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid order ID");

            return;
        }


        // 5. Retrieve current and new status

        String currentStatus =
                request.getParameter("currentStatus");

        String newStatus =
                request.getParameter("newStatus");

        if (currentStatus == null ||
            newStatus == null) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Order status is required");

            return;
        }

        currentStatus = currentStatus.trim()
                                     .toUpperCase(Locale.ROOT);

        newStatus = newStatus.trim()
                             .toUpperCase(Locale.ROOT);


        // 6. Validate status transition

        if (!isValidTransition(currentStatus, newStatus)) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid order status transition");

            return;
        }


        try {

            // 7. Retrieve existing order

            Order order = orderDAO.getOrderById(orderId);

            if (order == null) {

                response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Order not found");

                return;
            }


            // 8. Check whether status has already changed

            if (!currentStatus.equals(
                    order.getOrderStatus())) {

                session.setAttribute(
                    "orderStatusFailure",
                    "Order status has already changed. "
                    + "Please check the current status.");

                response.sendRedirect(
                    contextPath
                    + "/admin/orderDetails?orderId="
                    + orderId);

                return;
            }


            // 9. Update order status in MySQL

            boolean updated = orderDAO.updateOrderStatus(
                    orderId,
                    currentStatus,
                    newStatus
            );


            // 10. Store success or failure message

            if (updated) {

                session.removeAttribute(
                    "orderStatusFailure");

                session.setAttribute(
                    "orderStatusSuccess",
                    "Order status updated successfully!");

            } else {

                session.removeAttribute(
                    "orderStatusSuccess");

                session.setAttribute(
                    "orderStatusFailure",
                    "Unable to update order status. "
                    + "The order may have already changed.");
            }


        } catch (SQLException e) {

            log("Unable to update order status", e);

            session.removeAttribute(
                "orderStatusSuccess");

            session.setAttribute(
                "orderStatusFailure",
                "Unable to update order status. "
                + "Please try again.");
        }


        // 11. Redirect to Order Details page

        response.sendRedirect(
            contextPath
            + "/admin/orderDetails?orderId="
            + orderId);
    }


    // Validate allowed status changes

    private boolean isValidTransition(
            String currentStatus,
            String newStatus) {

        switch (currentStatus) {

            case "PLACED":

                return "CONFIRMED".equals(newStatus) ||
                       "CANCELLED".equals(newStatus);


            case "CONFIRMED":

                return "PREPARING".equals(newStatus) ||
                       "CANCELLED".equals(newStatus);


            case "PREPARING":

                return "OUT_FOR_DELIVERY".equals(newStatus);


            case "OUT_FOR_DELIVERY":

                return "DELIVERED".equals(newStatus);


            default:

                return false;
        }
    }
}