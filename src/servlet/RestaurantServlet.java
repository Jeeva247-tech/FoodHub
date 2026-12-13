package servlet;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.RestaurantDAO;
import daoImpl.RestaurantDAOImpl;
import model.Restaurant;

@WebServlet("/restaurants")
public class RestaurantServlet extends HttpServlet {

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

        response.setHeader("Cache-Control", "no-store");


        // 2. Get search keyword

        String keyword = request.getParameter("search");

        if (keyword == null) {

            keyword = "";
        }

        keyword = keyword.trim();


        // 3. Get selected category

        String category = request.getParameter("category");

        if (category == null) {

            category = "";
        }

        category = category.trim();


        // 4. Validate search keyword

        if (keyword.length() > 100) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Search keyword is too long");

            return;
        }


        // 5. Create DAO object

        RestaurantDAO dao = new RestaurantDAOImpl();

        List<Restaurant> restaurants;

        List<String> categories;


        try {

            // Get all available food categories

            categories = dao.getAllCategories();


            // Validate selected category

            if (!category.isEmpty() &&
                !categories.contains(category)) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid category");

                return;
            }


            // 6. Retrieve restaurants with ratings and reviews

            if (keyword.isEmpty() && category.isEmpty()) {

                restaurants = dao.getAllRestaurants();

            } else {

                restaurants = dao.filterRestaurants(
                    keyword, category);
            }

        } catch (IllegalStateException e) {

            throw new ServletException(
                "Unable to load restaurants", e);
        }


        // 7. Send data to JSP

        // Restaurant objects already contain
        // averageRating and reviewCount

        request.setAttribute("restaurants", restaurants);

        request.setAttribute("keyword", keyword);

        request.setAttribute("categories", categories);

        request.setAttribute("selectedCategory", category);


        // 8. Forward to homepage

        request.getRequestDispatcher("/index.jsp")
               .forward(request, response);
    }
}