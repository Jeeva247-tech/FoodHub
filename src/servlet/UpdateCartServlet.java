package servlet;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.CartDAO;
import daoImpl.CartDAOImpl;
import model.Cart;
import model.CartItem;

@WebServlet("/updateCart")
public class UpdateCartServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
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

        int userId = (Integer) session.getAttribute("userId");

        try {

            // 2. Receive values from JSP

            int cartId = Integer.parseInt(
                request.getParameter("cartId"));

            int cartItemId = Integer.parseInt(
                request.getParameter("cartItemId"));

            String action = request.getParameter("action");

            if (cartId <= 0 || cartItemId <= 0) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST);

                return;
            }

            // Selected cart page URL

            String cartDetailsUrl =
                request.getContextPath()
                + "/cartDetails?cartId=" + cartId;

            CartDAO cartDAO = new CartDAOImpl();

            // 3. Verify selected cart ownership

            Cart cart = cartDAO.getCartByIdAndUserId(
                cartId, userId);

            if (cart == null) {

                response.sendError(
                    HttpServletResponse.SC_FORBIDDEN);

                return;
            }

            // 4. Get selected cart items

            List<CartItem> items =
                cartDAO.getCartItems(cartId);

            CartItem selectedItem = null;

            // 5. Find selected food item

            for (int i = 0; i < items.size(); i++) {

                if (items.get(i).getCartItemId() == cartItemId) {

                    selectedItem = items.get(i);

                    break;
                }
            }

            // Verify item belongs to selected cart

            if (selectedItem == null) {

                response.sendError(
                    HttpServletResponse.SC_FORBIDDEN);

                return;
            }

            int quantity = selectedItem.getQuantity();

            boolean success;

            // 6. Increase quantity

            if ("increase".equals(action)) {

                if (quantity >= 99) {

                    response.sendRedirect(
                        cartDetailsUrl + "&error=maxQuantity");

                    return;
                }

                quantity++;

                success = cartDAO.updateQuantity(
                    cartItemId, quantity);

            }

            // 7. Decrease quantity

            else if ("decrease".equals(action)) {

                quantity--;

                if (quantity <= 0) {

                    success = cartDAO.removeCartItem(
                        cartItemId);

                } else {

                    success = cartDAO.updateQuantity(
                        cartItemId, quantity);
                }

            }

            // 8. Remove food item completely

            else if ("remove".equals(action)) {

                success = cartDAO.removeCartItem(
                    cartItemId);

            }

            // Invalid action

            else {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST);

                return;
            }

            // 9. Check operation result

            if (success) {

                // Retrieve remaining items

                List<CartItem> remainingItems =
                    cartDAO.getCartItems(cartId);

                // If selected cart becomes empty

                if (remainingItems.isEmpty()) {

                    response.sendRedirect(
                        request.getContextPath() + "/cart");

                } else {

                    // Stay on selected restaurant cart

                    response.sendRedirect(cartDetailsUrl);
                }

            } else {

                response.sendRedirect(
                    cartDetailsUrl + "&error=updateFailed");
            }

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid cart details");

        } catch (IllegalStateException e) {

            throw new ServletException(
                "Unable to update cart", e);
        }
    }
}