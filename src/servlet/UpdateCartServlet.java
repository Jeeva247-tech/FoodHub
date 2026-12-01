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

        // Check customer login

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp");

            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {

            // Receive values from JSP

            int cartItemId = Integer.parseInt(
                request.getParameter("cartItemId"));

            String action = request.getParameter("action");

            CartDAO cartDAO = new CartDAOImpl();

            // Get customer's cart

            Cart cart = cartDAO.getCartByUserId(userId);

            if (cart == null) {

                response.sendRedirect(
                    request.getContextPath() + "/cart");

                return;
            }

            List<CartItem> items =
                cartDAO.getCartItems(cart.getCartId());

            CartItem selectedItem = null;

            // Find the selected item in customer's cart

            for (int i = 0; i < items.size(); i++) {

                if (items.get(i).getCartItemId() == cartItemId) {

                    selectedItem = items.get(i);

                    break;
                }
            }

            if (selectedItem == null) {

                response.sendError(
                    HttpServletResponse.SC_FORBIDDEN);

                return;
            }

            int quantity = selectedItem.getQuantity();

            boolean success;

            // 1. Increase quantity

            if ("increase".equals(action)) {

                if (quantity >= 99) {

                    response.sendRedirect(
                        request.getContextPath()
                        + "/cart?error=maxQuantity");

                    return;
                }

                quantity++;

                success = cartDAO.updateQuantity(
                    cartItemId, quantity);

            }

            // 2. Decrease quantity

            else if ("decrease".equals(action)) {

                quantity--;

                if (quantity <= 0) {

                    success = cartDAO.removeCartItem(cartItemId);

                } else {

                    success = cartDAO.updateQuantity(
                        cartItemId, quantity);
                }

            }

            // 3. Remove food item completely

            else if ("remove".equals(action)) {

                success = cartDAO.removeCartItem(cartItemId);

            }

            // Invalid action

            else {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST);

                return;
            }

            // Check operation result

            if (success) {

                System.out.println("Cart updated successfully!");

                response.sendRedirect(
                    request.getContextPath() + "/cart");

            } else {

                response.sendRedirect(
                    request.getContextPath()
                    + "/cart?error=updateFailed");
            }

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST);
        }
    }
}