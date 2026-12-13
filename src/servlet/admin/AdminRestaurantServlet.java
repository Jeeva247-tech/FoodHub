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

import dao.AdminRestaurantDAO;
import daoImpl.AdminRestaurantDAOImpl;
import model.Restaurant;

@WebServlet("/admin/restaurants")
public class AdminRestaurantServlet extends HttpServlet {

    private final AdminRestaurantDAO restaurantDAO =
            new AdminRestaurantDAOImpl();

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


        // 4. GET SEARCH KEYWORD

        String keyword = request.getParameter("keyword");

        if (keyword == null) {

            keyword = "";

        } else {

            keyword = keyword.trim();
        }

        if (keyword.length() > 100) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Search keyword is too long.");

            return;
        }

        request.setAttribute("keyword", keyword);


        try {

            // 5. GET ALL RESTAURANTS

            List<Restaurant> allRestaurants =
                    restaurantDAO.getAllRestaurants();


            // 6. CALCULATE RESTAURANT COUNTS

            int totalRestaurants = allRestaurants.size();

            int activeRestaurants = 0;

            int inactiveRestaurants = 0;

            for (Restaurant restaurant : allRestaurants) {

                if (restaurant.isActive()) {

                    activeRestaurants++;

                } else {

                    inactiveRestaurants++;
                }
            }


            // 7. SEARCH RESTAURANTS

            List<Restaurant> restaurants;

            if (keyword.isEmpty()) {

                restaurants = allRestaurants;

            } else {

                restaurants =
                        restaurantDAO.searchRestaurants(keyword);
            }


            // 8. SEND DATA TO JSP

            request.setAttribute("restaurants", restaurants);

            request.setAttribute("totalRestaurants",
                    totalRestaurants);

            request.setAttribute("activeRestaurants",
                    activeRestaurants);

            request.setAttribute("inactiveRestaurants",
                    inactiveRestaurants);

            request.setAttribute("resultCount",
                    restaurants.size());


        } catch (SQLException e) {

            log("Failed to retrieve restaurant data", e);

            response.setStatus(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR);

            request.setAttribute("restaurantError",
                    "Unable to load restaurants. Please try again.");
        }


        // 9. FORWARD TO JSP

        request.getRequestDispatcher(
                "/WEB-INF/admin/restaurants.jsp")
                .forward(request, response);
    }
}