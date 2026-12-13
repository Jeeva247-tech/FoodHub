package servlet;

import java.io.IOException;
import java.util.List;
import java.math.BigDecimal;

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

@WebServlet("/cartDetails")
public class CartDetailsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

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

            // 2. Get selected cart ID

            int cartId = Integer.parseInt(
                request.getParameter("cartId"));

            if (cartId <= 0) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid cart ID");

                return;
            }

            // 3. Create DAO object

            CartDAO cartDAO = new CartDAOImpl();

            // 4. Verify cart ownership

            Cart cart = cartDAO.getCartByIdAndUserId(
                cartId, userId);

            if (cart == null) {

                response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Cart not found");

                return;
            }

            // 5. Retrieve selected cart items

            List<CartItem> cartItems =
                cartDAO.getCartItems(cartId);

            // Redirect if cart is empty

            if (cartItems.isEmpty()) {

                response.sendRedirect(
                    request.getContextPath() + "/cart");

                return;
            }

            // 6. Get restaurant name

            String restaurantName =
                cartItems.get(0).getRestaurantName();

            if (restaurantName == null ||
                restaurantName.trim().isEmpty()) {

                restaurantName =
                    "Restaurant #" + cart.getRestaurantId();
            }

            // 7. Calculate total price and quantity

            BigDecimal cartTotal = BigDecimal.ZERO;

            int totalQuantity = 0;

            for (int i = 0; i < cartItems.size(); i++) {

                CartItem item = cartItems.get(i);

                BigDecimal subtotal =
                    item.getPrice().multiply(
                        BigDecimal.valueOf(
                            item.getQuantity()));

                cartTotal = cartTotal.add(subtotal);

                totalQuantity += item.getQuantity();
            }

            // 8. Send selected cart details to JSP

            request.setAttribute("cart", cart);

            request.setAttribute("cartId", cartId);

            request.setAttribute(
                "restaurantId", cart.getRestaurantId());

            request.setAttribute(
                "restaurantName", restaurantName);

            request.setAttribute(
                "cartItems", cartItems);

            request.setAttribute(
                "cartTotal", cartTotal);

            request.setAttribute(
                "totalQuantity", totalQuantity);

            // 9. Forward to individual cart page

            request.getRequestDispatcher("/cartDetails.jsp")
                   .forward(request, response);

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid cart ID");

        } catch (IllegalStateException e) {

            throw new ServletException(
                "Unable to retrieve cart details", e);
        }
    }
}