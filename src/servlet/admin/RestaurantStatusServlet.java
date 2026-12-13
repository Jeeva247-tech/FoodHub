package servlet.admin;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Objects;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.AdminRestaurantDAO;
import daoImpl.AdminRestaurantDAOImpl;

@WebServlet("/admin/restaurantStatus")
public class RestaurantStatusServlet extends HttpServlet {

    private final AdminRestaurantDAO restaurantDAO =
            new AdminRestaurantDAOImpl();

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader("Cache-Control", "no-store");

        String contextPath = request.getContextPath();

        HttpSession session = request.getSession(false);


        // 1. CHECK LOGIN

        if (session == null ||
                session.getAttribute("userId") == null) {

            response.sendRedirect(contextPath + "/login.jsp");

            return;
        }


        // 2. CHECK ADMIN ROLE

        if (!"SUPER_ADMIN".equals(
                session.getAttribute("userRole"))) {

            response.sendError(403);

            return;
        }


        // 3. CHECK CSRF TOKEN

        String csrfToken = request.getParameter("csrfToken");

        if (csrfToken == null ||
            !Objects.equals(csrfToken,
                    session.getAttribute("csrfToken"))) {

            response.sendError(403, "Invalid security token");

            return;
        }


        // 4. GET RESTAURANT ID

        int restaurantId;

        try {

            restaurantId = Integer.parseInt(
                    request.getParameter("restaurantId"));

            if (restaurantId <= 0) {

                response.sendError(400, "Invalid restaurant ID");

                return;
            }

        } catch (NumberFormatException e) {

            response.sendError(400, "Invalid restaurant ID");

            return;
        }


        // 5. GET RESTAURANT STATUS

        String status = request.getParameter("status");


        // 6. VALIDATE STATUS

        if (!"ACTIVE".equals(status) &&
            !"INACTIVE".equals(status)) {

            response.sendError(400, "Invalid restaurant status");

            return;
        }


        // 7. UPDATE RESTAURANT STATUS

        try {

            boolean success =
                    restaurantDAO.updateRestaurantStatus(
                            restaurantId, status);


            if (success) {

                if ("ACTIVE".equals(status)) {

                    session.setAttribute(
                            "restaurantSuccess",
                            "Restaurant activated successfully.");

                } else {

                    session.setAttribute(
                            "restaurantSuccess",
                            "Restaurant deactivated successfully.");
                }

            } else {

                session.setAttribute(
                        "restaurantFailure",
                        "Unable to update restaurant status.");
            }


        } catch (SQLException e) {

            log("Failed to update restaurant status", e);

            session.setAttribute(
                    "restaurantFailure",
                    "Database error. Please try again.");
        }


        // 8. REDIRECT TO RESTAURANTS PAGE

        response.sendRedirect(
                contextPath + "/admin/restaurants");
    }
}