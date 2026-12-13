package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.ReviewDAO;
import dao.OrderDAO;

import daoImpl.ReviewDAOImpl;
import daoImpl.OrderDAOImpl;

import model.Review;
import model.Order;

@WebServlet("/review")
public class ReviewServlet extends HttpServlet {

    // 1. Open Rating and Review Page

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        String contextPath = request.getContextPath();

        // Check customer login

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(contextPath + "/login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {

            int orderId = Integer.parseInt(
                request.getParameter("orderId"));

            if (orderId <= 0) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid order ID");

                return;
            }

            OrderDAO orderDAO = new OrderDAOImpl();

            ReviewDAO reviewDAO = new ReviewDAOImpl();

            // Check order ownership

            Order order = orderDAO.getOrderById(
                orderId, userId);

            if (order == null) {

                response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Order not found");

                return;
            }

            // Allow only delivered orders

            if (!"DELIVERED".equals(order.getOrderStatus())) {

                response.sendRedirect(
                    contextPath + "/myOrders?error=notDelivered");

                return;
            }

            // Check existing review

            Review existingReview =
                reviewDAO.getReviewByOrderId(orderId, userId);

            boolean alreadyReviewed = existingReview != null;

            // Send data to JSP

            request.setAttribute("order", order);

            request.setAttribute(
                "existingReview", existingReview);

            request.setAttribute(
                "alreadyReviewed", alreadyReviewed);

            request.getRequestDispatcher("/review.jsp")
                   .forward(request, response);

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid order ID");

        } catch (IllegalStateException e) {

            throw new ServletException(
                "Unable to load review page", e);
        }
    }


    // 2. Submit Rating and Review

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        String contextPath = request.getContextPath();

        // Check customer login

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(contextPath + "/login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        // Validate CSRF token

        String sessionToken =
            (String) session.getAttribute("csrfToken");

        String requestToken =
            request.getParameter("csrfToken");

        if (sessionToken == null ||
            !sessionToken.equals(requestToken)) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Invalid security token");

            return;
        }

        try {

            // Receive order ID

            int orderId = Integer.parseInt(
                request.getParameter("orderId"));

            if (orderId <= 0) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid order ID");

                return;
            }

            String reviewUrl =
                contextPath + "/review?orderId=" + orderId;

            OrderDAO orderDAO = new OrderDAOImpl();

            ReviewDAO reviewDAO = new ReviewDAOImpl();

            // Verify order ownership

            Order order = orderDAO.getOrderById(
                orderId, userId);

            if (order == null) {

                response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Order not found");

                return;
            }

            // Verify delivered status

            if (!"DELIVERED".equals(order.getOrderStatus())) {

                response.sendRedirect(
                    contextPath + "/myOrders?error=notDelivered");

                return;
            }

            // Prevent duplicate reviews

            if (reviewDAO.hasReviewed(orderId, userId)) {

                response.sendRedirect(
                    reviewUrl + "&error=alreadyReviewed");

                return;
            }

            // Receive star rating

            int rating;

            try {

                rating = Integer.parseInt(
                    request.getParameter("rating"));

            } catch (NumberFormatException e) {

                response.sendRedirect(
                    reviewUrl + "&error=invalidRating");

                return;
            }

            // Validate rating

            if (rating < 1 || rating > 5) {

                response.sendRedirect(
                    reviewUrl + "&error=invalidRating");

                return;
            }

            // Receive customer feedback

            String reviewText =
                request.getParameter("reviewText");

            if (reviewText == null) {

                reviewText = "";
            }

            reviewText = reviewText.trim();

            // Validate review length

            if (reviewText.length() > 500) {

                response.sendRedirect(
                    reviewUrl + "&error=reviewTooLong");

                return;
            }

            // Create Review object

            Review review = new Review(
                orderId,
                userId,
                order.getRestaurantId(),
                rating,
                reviewText
            );

            // Save review in MySQL

            boolean success = reviewDAO.addReview(review);

            if (success) {

                response.sendRedirect(
                    contextPath + "/myOrders?reviewed=true");

            } else if (reviewDAO.hasReviewed(orderId, userId)) {

                response.sendRedirect(
                    reviewUrl + "&error=alreadyReviewed");

            } else {

                response.sendRedirect(
                    reviewUrl + "&error=reviewFailed");
            }

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid order ID");

        } catch (IllegalStateException e) {

            throw new ServletException(
                "Unable to submit review", e);
        }
    }
}