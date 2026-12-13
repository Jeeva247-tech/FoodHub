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

@WebServlet("/admin/customers")
public class AdminCustomerServlet extends HttpServlet {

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
                HttpServletResponse.SC_FORBIDDEN,
                "You are not authorized to access this page");

            return;
        }


        // 3. Get admin name

        request.setAttribute(
            "adminName",
            session.getAttribute("userName"));


        // 4. Receive search keyword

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

        request.setAttribute("keyword", keyword);


        try {

            // 5. Retrieve all customers

            List<CustomerDetails> allCustomers =
                    customerDAO.getAllCustomers();


            // 6. Calculate customer statistics

            int totalCustomers = allCustomers.size();

            int totalOrders = 0;

            int deliveredOrders = 0;

            int cancelledOrders = 0;


            for (int i = 0;
                 i < allCustomers.size(); i++) {

                CustomerDetails customer =
                        allCustomers.get(i);

                totalOrders += customer.getTotalOrders();

                deliveredOrders +=
                        customer.getDeliveredOrders();

                cancelledOrders +=
                        customer.getCancelledOrders();
            }


            // 7. Search customers

            List<CustomerDetails> customers;

            if (keyword.isEmpty()) {

                customers = allCustomers;

            } else {

                customers =
                    customerDAO.searchCustomers(keyword);
            }


            // 8. Send customer details to JSP

            request.setAttribute(
                "customers", customers);

            request.setAttribute(
                "totalCustomers", totalCustomers);

            request.setAttribute(
                "totalOrders", totalOrders);

            request.setAttribute(
                "deliveredOrders", deliveredOrders);

            request.setAttribute(
                "cancelledOrders", cancelledOrders);

            request.setAttribute(
                "resultCount", customers.size());


        } catch (SQLException e) {

            log("Unable to load customer details", e);

            response.setStatus(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR);

            request.setAttribute(
                "customerError",
                "Unable to load customers. Please try again.");
        }


        // 9. Forward to customers.jsp

        request.getRequestDispatcher(
            "/WEB-INF/admin/customers.jsp")
            .forward(request, response);
    }
}