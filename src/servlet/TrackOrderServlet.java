package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.OrderDAO;
import daoImpl.OrderDAOImpl;
import model.Order;

@WebServlet("/trackOrder")
public class TrackOrderServlet extends HttpServlet {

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

        // 2. Get order ID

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

        // 4. Retrieve customer order

        Order order =
            orderDAO.getOrderById(orderId, userId);

        if (order == null) {

            response.sendError(404, "Order not found");

            return;
        }

        // 5. Identify current order status

        String status = order.getOrderStatus();

        int currentStep = 0;

        boolean cancelled = false;

        switch (status) {

            case "PLACED":
                currentStep = 1;
                break;

            case "CONFIRMED":
                currentStep = 2;
                break;

            case "PREPARING":
                currentStep = 3;
                break;

            case "OUT_FOR_DELIVERY":
                currentStep = 4;
                break;

            case "DELIVERED":
                currentStep = 5;
                break;

            case "CANCELLED":
                cancelled = true;
                break;

            default:
                currentStep = 0;
        }

        // 6. Send data to JSP

        request.setAttribute("order", order);

        request.setAttribute("currentStep", currentStep);

        request.setAttribute("cancelled", cancelled);

        // Prevent browser from caching old status

        response.setHeader("Cache-Control", "no-store");

        // 7. Terminal output

        System.out.println("Order Tracking loaded!");

        System.out.println("Order ID: " + orderId);

        System.out.println("Order Status: " + status);

        System.out.println("Current Step: " + currentStep);

        // 8. Forward to JSP

        request.getRequestDispatcher("/trackOrder.jsp")
               .forward(request, response);
    }
}