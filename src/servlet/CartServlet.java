package servlet;

import java.io.IOException;
import java.util.List;
import java.util.ArrayList;
import java.util.Map;
import java.util.LinkedHashMap;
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

@WebServlet(urlPatterns = "/cart", loadOnStartup = 1)
public class CartServlet extends HttpServlet {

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

            // 2. Create DAO object

            CartDAO cartDAO = new CartDAOImpl();

            // 3. Retrieve all customer carts

            List<Cart> carts =
                cartDAO.getCartsByUserId(userId);

            List<Cart> activeCarts = new ArrayList<>();

            // Store restaurant name for each cart

            Map<Integer, String> restaurantNamesMap =
                new LinkedHashMap<>();

            // Store total price for each cart

            Map<Integer, BigDecimal> cartTotalsMap =
                new LinkedHashMap<>();

            // Store quantity for each cart

            Map<Integer, Integer> cartQuantityMap =
                new LinkedHashMap<>();

            int totalQuantity = 0;

            // 4. Process each restaurant cart

            for (int i = 0; i < carts.size(); i++) {

                Cart cart = carts.get(i);

                int cartId = cart.getCartId();

                List<CartItem> items =
                    cartDAO.getCartItems(cartId);

                // Skip empty carts

                if (items.isEmpty()) {
                    continue;
                }

                activeCarts.add(cart);

                // Get restaurant name

                String restaurantName =
                    items.get(0).getRestaurantName();

                if (restaurantName == null ||
                    restaurantName.trim().isEmpty()) {

                    restaurantName =
                        "Restaurant #" + cart.getRestaurantId();
                }

                BigDecimal cartTotal = BigDecimal.ZERO;

                int cartQuantity = 0;

                // Calculate total price and quantity

                for (int j = 0; j < items.size(); j++) {

                    CartItem item = items.get(j);

                    BigDecimal subtotal =
                        item.getPrice().multiply(
                            BigDecimal.valueOf(
                                item.getQuantity()));

                    cartTotal = cartTotal.add(subtotal);

                    cartQuantity += item.getQuantity();
                }

                // 5. Store cart summary details

                restaurantNamesMap.put(
                    cartId, restaurantName);

                cartTotalsMap.put(
                    cartId, cartTotal);

                cartQuantityMap.put(
                    cartId, cartQuantity);

                totalQuantity += cartQuantity;
            }

            // 6. Send cart summary to JSP

            request.setAttribute(
                "carts", activeCarts);

            request.setAttribute(
                "restaurantNamesMap", restaurantNamesMap);

            request.setAttribute(
                "cartTotalsMap", cartTotalsMap);

            request.setAttribute(
                "cartQuantityMap", cartQuantityMap);

            request.setAttribute(
                "totalQuantity", totalQuantity);

            request.setAttribute(
                "restaurantCount", activeCarts.size());

            // 7. Forward to restaurant cart listing

            request.getRequestDispatcher("/cart.jsp")
                   .forward(request, response);

        } catch (IllegalStateException e) {

            throw new ServletException(
                "Unable to retrieve customer carts", e);
        }
    }
}