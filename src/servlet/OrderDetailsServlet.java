package servlet;

import java.io.IOException;
import java.util.List;
import java.math.BigDecimal;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.OrderDAO;
import daoImpl.OrderDAOImpl;

import model.Order;
import model.OrderItem;

@WebServlet("/orderDetails")
public class OrderDetailsServlet extends HttpServlet {

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Check customer login

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp");

            return;
        }

        int userId =
            (Integer) session.getAttribute("userId");

        // 2. Get order ID from URL

        int orderId;

        try {

            orderId = Integer.parseInt(
                request.getParameter("orderId"));

            if (orderId <= 0) {

                response.sendError(400, "Invalid Order ID");

                return;
            }

        } catch (NumberFormatException e) {

            response.sendError(400, "Invalid Order ID");

            return;
        }

        // 3. Create DAO object

        OrderDAO orderDAO = new OrderDAOImpl();

        // 4. Retrieve order details

        Order order =
            orderDAO.getOrderById(orderId, userId);

        if (order == null) {

            response.sendError(404, "Order not found");

            return;
        }

        // 5. Retrieve ordered food items

        List<OrderItem> orderItems =
            orderDAO.getOrderItems(orderId, userId);

        // 6. Calculate item total and quantity

        BigDecimal itemTotal = BigDecimal.ZERO;

        int totalQuantity = 0;

        for (int i = 0; i < orderItems.size(); i++) {

            OrderItem item = orderItems.get(i);

            itemTotal = itemTotal.add(
                item.getSubtotal());

            totalQuantity += item.getQuantity();
        }

        // 7. Send details to JSP

        request.setAttribute("order", order);

        request.setAttribute("orderItems", orderItems);

        request.setAttribute("itemTotal", itemTotal);

        request.setAttribute("totalQuantity", totalQuantity);

        // 8. Display terminal messages

        System.out.println(
            "Order Details loaded successfully!");

        System.out.println("User ID: " + userId);

        System.out.println("Order ID: " + orderId);

        System.out.println("Total Items: " + totalQuantity);

        System.out.println("Item Total: " + itemTotal);

        System.out.println(
            "Grand Total: " + order.getTotalAmount());

        // 9. Forward to JSP

        request.getRequestDispatcher("/orderDetails.jsp")
               .forward(request, response);
    }
}