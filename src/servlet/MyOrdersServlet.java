package servlet;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.OrderDAO;
import daoImpl.OrderDAOImpl;
import model.Order;

@WebServlet("/myOrders")
public class MyOrdersServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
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

        // 2. Get logged-in user ID

        int userId = (Integer) session.getAttribute("userId");

        // 3. Create OrderDAO object

        OrderDAO orderDAO = new OrderDAOImpl();

        // 4. Retrieve customer orders

        List<Order> orders =
            orderDAO.getOrdersByUserId(userId);

        // 5. Count total orders

        int totalOrders = orders.size();

        // 6. Count active and completed orders

        int activeOrders = 0;
        int deliveredOrders = 0;
        int cancelledOrders = 0;

        for (int i = 0; i < orders.size(); i++) {

            Order order = orders.get(i);

            String status = order.getOrderStatus();

            if ("DELIVERED".equals(status)) {

                deliveredOrders++;

            } else if ("CANCELLED".equals(status)) {

                cancelledOrders++;

            } else {

                activeOrders++;
            }
        }

        // 7. Send details to JSP

        request.setAttribute("orders", orders);

        request.setAttribute("totalOrders", totalOrders);

        request.setAttribute("activeOrders", activeOrders);

        request.setAttribute("deliveredOrders", deliveredOrders);

        request.setAttribute("cancelledOrders", cancelledOrders);

        // 8. Display terminal messages

        System.out.println("My Orders loaded successfully!");

        System.out.println("User ID: " + userId);

        System.out.println("Total Orders: " + totalOrders);

        System.out.println("Active Orders: " + activeOrders);

        System.out.println("Delivered Orders: " + deliveredOrders);

        System.out.println("Cancelled Orders: " + cancelledOrders);

        // 9. Forward to JSP

        request.getRequestDispatcher("/myOrders.jsp")
               .forward(request, response);
    }
}