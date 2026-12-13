package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.CartDAO;
import daoImpl.CartDAOImpl;
import model.ReorderResult;

@WebServlet("/reorder")
public class ReorderServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Check customer login

        HttpSession session = request.getSession(false);

        String contextPath = request.getContextPath();

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(contextPath + "/login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        // 2. Validate CSRF token

        String sessionToken =
            (String) session.getAttribute("csrfToken");

        String requestToken =
            request.getParameter("csrfToken");

        if (sessionToken == null ||
            !sessionToken.equals(requestToken)) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN);

            return;
        }

        try {

            // 3. Receive previous order ID

            int orderId = Integer.parseInt(
                request.getParameter("orderId"));

            if (orderId <= 0) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid order ID");

                return;
            }

            // 4. Call DAO business logic

            CartDAO cartDAO = new CartDAOImpl();

            ReorderResult result =
                cartDAO.reorderItems(userId, orderId);

            // 5. Check Reorder result

            if (result.isSuccess()) {

                session.setAttribute(
                    "reorderMessage", result.getMessage());

                session.setAttribute(
                    "reorderAddedQuantity",
                    result.getAddedQuantity());

                session.setAttribute(
                    "reorderSkippedItems",
                    result.getSkippedItems());

                // Redirect to selected restaurant cart

                response.sendRedirect(
                    contextPath + "/cartDetails?cartId="
                    + result.getCartId());

            } else {

                session.setAttribute(
                    "reorderError", result.getMessage());

                response.sendRedirect(
                    contextPath + "/myOrders");
            }

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid order ID");

        } catch (IllegalStateException e) {

            throw new ServletException(
                "Unable to reorder food items", e);
        }
    }
}