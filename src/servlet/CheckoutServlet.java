package servlet;

import java.io.IOException;
import java.math.BigDecimal;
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

@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {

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

            // 2. Receive selected cart ID

            int cartId = Integer.parseInt(
                request.getParameter("cartId"));

            if (cartId <= 0) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid cart ID");

                return;
            }

            CartDAO cartDAO = new CartDAOImpl();

            // 3. Get selected cart and verify ownership

            Cart cart = cartDAO.getCartByIdAndUserId(
                cartId, userId);

            if (cart == null) {

                response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Cart not found");

                return;
            }

            // 4. Get selected restaurant cart items

            List<CartItem> cartItems =
                cartDAO.getCartItems(cartId);

            // 5. Check whether selected cart is empty

            if (cartItems.isEmpty()) {

                response.sendRedirect(
                    request.getContextPath() + "/cart");

                return;
            }

            // 6. Calculate item total and quantity

            BigDecimal itemTotal = BigDecimal.ZERO;

            int totalQuantity = 0;

            for (int i = 0; i < cartItems.size(); i++) {

                CartItem item = cartItems.get(i);

                BigDecimal subtotal =
                    item.getPrice().multiply(
                        BigDecimal.valueOf(
                            item.getQuantity()));

                itemTotal = itemTotal.add(subtotal);

                totalQuantity += item.getQuantity();
            }

            // 7. Get restaurant details

            String restaurantName =
                cartItems.get(0).getRestaurantName();

            int restaurantCount = 1;

            // 8. Calculate delivery fee

            BigDecimal deliveryFee =
                BigDecimal.valueOf(40);

            // 9. Calculate final amount

            BigDecimal totalAmount =
                itemTotal.add(deliveryFee);

            // 10. Send details to checkout.jsp

            request.setAttribute("cart", cart);

            request.setAttribute("cartId", cartId);

            request.setAttribute("restaurantId",
                cart.getRestaurantId());

            request.setAttribute("restaurantName",
                restaurantName);

            request.setAttribute("cartItems", cartItems);

            request.setAttribute("itemTotal", itemTotal);

            request.setAttribute("deliveryFee", deliveryFee);

            request.setAttribute("totalAmount", totalAmount);

            request.setAttribute("totalQuantity",
                totalQuantity);

            request.setAttribute("restaurantCount",
                restaurantCount);

            // 11. Forward to checkout page

            request.getRequestDispatcher("/checkout.jsp")
                   .forward(request, response);

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid cart ID");

        } catch (IllegalStateException e) {

            throw new ServletException(
                "Unable to load checkout", e);
        }
    }
}