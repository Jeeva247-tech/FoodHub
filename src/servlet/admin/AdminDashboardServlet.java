package servlet.admin;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.AdminDashboardDAO;
import daoImpl.AdminDashboardDAOImpl;

import model.DashboardStats;
import model.Order;

@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private final AdminDashboardDAO dashboardDAO =
            new AdminDashboardDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        // 1. CHECK LOGIN

        if (session == null ||
                session.getAttribute("userId") == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");

            return;
        }


        // 2. CHECK ADMIN ROLE

        if (!"SUPER_ADMIN".equals(
                session.getAttribute("userRole"))) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "You are not authorized to access this page.");

            return;
        }


        // 3. GET ADMIN NAME

        String adminName =
                (String) session.getAttribute("userName");

        request.setAttribute("adminName", adminName);


        try {

            // 4. GET DASHBOARD STATISTICS

            DashboardStats stats =
                    dashboardDAO.getDashboardStats();


            // 5. GET WEEKLY ORDERS

            Map<LocalDate, Integer> weeklyOrders =
                    dashboardDAO.getWeeklyOrders();


            // 6. GET RECENT ORDERS

            List<Order> recentOrders =
                    dashboardDAO.getRecentOrders();


            // 7. SEND DATA TO JSP

            request.setAttribute("stats", stats);

            request.setAttribute("weeklyOrders", weeklyOrders);

            request.setAttribute("recentOrders", recentOrders);


        } catch (SQLException e) {

            log("Failed to retrieve admin dashboard data", e);

            response.setStatus(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR);

            request.setAttribute(
                    "dashboardError",
                    "Unable to load dashboard data. Please try again later.");
        }


        // 8. FORWARD TO DASHBOARD JSP

        request.getRequestDispatcher(
                "/WEB-INF/admin/dashboard.jsp")
                .forward(request, response);
    }
}