package servlet.admin;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.AdminOrderDAO;
import daoImpl.AdminOrderDAOImpl;
import model.Order;
import model.OrderItem;

@WebServlet("/admin/orderDetails")
public class AdminOrderDetailsServlet extends HttpServlet {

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


        // 3. Retrieve order ID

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


        try {

            // 4. Retrieve order information

            Order order = orderDAO.getOrderById(orderId);


            // 5. Check whether order exists

            if (order == null) {

                response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Order not found");

                return;
            }


            // 6. Retrieve purchased food items

            List<OrderItem> orderItems =
                    orderDAO.getOrderItems(orderId);


            // 7. Calculate item total and quantity

            BigDecimal itemTotal = BigDecimal.ZERO;

            int totalQuantity = 0;

            for (int i = 0; i < orderItems.size(); i++) {

                OrderItem item = orderItems.get(i);

                itemTotal = itemTotal.add(
                    item.getSubtotal());

                totalQuantity += item.getQuantity();
            }


            // 8. Send information to JSP

            request.setAttribute("order", order);

            request.setAttribute("orderItems", orderItems);

            request.setAttribute("itemTotal", itemTotal);

            request.setAttribute("totalQuantity", totalQuantity);

            request.setAttribute(
                "adminName",
                session.getAttribute("userName"));


            // 9. Forward to order details page

            request.getRequestDispatcher(
                "/WEB-INF/admin/adminOrderDetails.jsp")
                .forward(request, response);


        } catch (SQLException e) {

            log("Unable to retrieve order details", e);

            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Unable to load order details");
        }
    }
}