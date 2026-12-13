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
import dao.ReviewDAO;

import daoImpl.RestaurantDAOImpl;
import daoImpl.ReviewDAOImpl;

import model.Restaurant;
import model.Review;

@WebServlet("/restaurantReviews")
public class RestaurantReviewsServlet extends HttpServlet {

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


        try {

            // 2. Get restaurant ID

            int restaurantId = Integer.parseInt(
                request.getParameter("restaurantId"));


            // 3. Validate restaurant ID

            if (restaurantId <= 0) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid restaurant ID");

                return;
            }


            // 4. Create DAO objects

            RestaurantDAO restaurantDAO =
                new RestaurantDAOImpl();

            ReviewDAO reviewDAO =
                new ReviewDAOImpl();


            // 5. Get restaurant details

            Restaurant restaurant =
                restaurantDAO.getRestaurantById(
                    restaurantId);


            // Check restaurant exists

            if (restaurant == null) {

                response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Restaurant not found");

                return;
            }


            // 6. Get customer reviews

            List<Review> reviews =
                reviewDAO.getReviewsByRestaurantId(
                    restaurantId);


            // 7. Get average rating and review count

            double averageRating =
                restaurant.getAverageRating();

            int reviewCount =
                restaurant.getReviewCount();


            // 8. Send data to JSP

            request.setAttribute(
                "restaurant", restaurant);

            request.setAttribute(
                "reviews", reviews);

            request.setAttribute(
                "averageRating", averageRating);

            request.setAttribute(
                "reviewCount", reviewCount);


            // 9. Forward to reviews page

            request.getRequestDispatcher(
                "/restaurantReviews.jsp")
                .forward(request, response);


        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid restaurant ID");

        } catch (IllegalStateException e) {

            throw new ServletException(
                "Unable to load restaurant reviews", e);
        }
    }
}