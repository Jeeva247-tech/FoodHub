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

@WebServlet("/cancelOrder")
public class CancelOrderServlet extends HttpServlet {

    @Override
    protected void doPost(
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

        // 2. Get logged-in customer ID

        int userId =
            (Integer) session.getAttribute("userId");

        // 3. Get order ID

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

        // 4. Create DAO object

        OrderDAO orderDAO = new OrderDAOImpl();

        // 5. Cancel the order

        boolean cancelled =
            orderDAO.cancelOrder(orderId, userId);

        // 6. Check cancellation result

        if (cancelled) {

            System.out.println("Order cancelled successfully!");

            System.out.println("Order ID: " + orderId);

            System.out.println("User ID: " + userId);

            response.sendRedirect(
                request.getContextPath()
                + "/myOrders?cancelled=true");

        } else {

            System.out.println("Order cancellation failed!");

            response.sendRedirect(
                request.getContextPath()
                + "/orderDetails?orderId=" + orderId
                + "&error=cancelFailed");
        }
    }
}