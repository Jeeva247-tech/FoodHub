package servlet.admin;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.AdminCustomerDAO;
import daoImpl.AdminCustomerDAOImpl;
import model.CustomerDetails;
import model.Order;

@WebServlet("/admin/customerDetails")
public class AdminCustomerDetailsServlet extends HttpServlet {

    private final AdminCustomerDAO customerDAO =
            new AdminCustomerDAOImpl();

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


        // 3. Receive customer ID

        int userId;

        try {

            userId = Integer.parseInt(
                request.getParameter("userId"));

            if (userId <= 0) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid customer ID");

                return;
            }

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid customer ID");

            return;
        }


        try {

            // 4. Retrieve customer details

            CustomerDetails customer =
                    customerDAO.getCustomerById(userId);


            // 5. Check whether customer exists

            if (customer == null) {

                response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Customer not found");

                return;
            }


            // 6. Retrieve customer order history

            List<Order> orders =
                    customerDAO.getCustomerOrders(userId);


            // 7. Send data to JSP

            request.setAttribute("customer", customer);

            request.setAttribute("orders", orders);

            request.setAttribute(
                "adminName",
                session.getAttribute("userName"));


            // 8. Forward to customer details page

            request.getRequestDispatcher(
                "/WEB-INF/admin/customerDetails.jsp")
                .forward(request, response);


        } catch (SQLException e) {

            log("Unable to load customer details", e);

            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Unable to load customer details");
        }
    }
}