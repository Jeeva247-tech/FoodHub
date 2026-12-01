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

        // 1. Check customer login

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp");

            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        CartDAO cartDAO = new CartDAOImpl();

        // 2. Get customer's cart

        Cart cart = cartDAO.getCartByUserId(userId);

        if (cart == null) {

            response.sendRedirect(
                request.getContextPath() + "/cart");

            return;
        }

        // 3. Get all cart items

        List<CartItem> cartItems =
            cartDAO.getCartItems(cart.getCartId());

        // 4. Check whether cart is empty

        if (cartItems == null || cartItems.isEmpty()) {

            response.sendRedirect(
                request.getContextPath() + "/cart");

            return;
        }

        // 5. Calculate item total

        BigDecimal itemTotal =
            cartDAO.calculateTotal(cart.getCartId());

        // 6. Calculate total quantity and restaurants

        int totalQuantity = 0;
        int restaurantCount = 0;
        int previousRestaurantId = -1;

        for (int i = 0; i < cartItems.size(); i++) {

            CartItem item = cartItems.get(i);

            totalQuantity += item.getQuantity();

            if (item.getRestaurantId() != previousRestaurantId) {

                restaurantCount++;

                previousRestaurantId =
                    item.getRestaurantId();
            }
        }

        // 7. Calculate delivery fee

        BigDecimal deliveryFee = BigDecimal.valueOf(40);

        // 8. Calculate final amount

        BigDecimal totalAmount = itemTotal.add(deliveryFee);

        // 9. Send details to checkout.jsp

        request.setAttribute("cart", cart);
        request.setAttribute("cartItems", cartItems);
        request.setAttribute("itemTotal", itemTotal);
        request.setAttribute("deliveryFee", deliveryFee);
        request.setAttribute("totalAmount", totalAmount);
        request.setAttribute("totalQuantity", totalQuantity);
        request.setAttribute("restaurantCount", restaurantCount);

        System.out.println("Checkout loaded successfully!");
        System.out.println("Total items: " + totalQuantity);
        System.out.println("Restaurants: " + restaurantCount);
        System.out.println("Total amount: " + totalAmount);

        // 10. Forward to checkout page

        request.getRequestDispatcher("/checkout.jsp")
               .forward(request, response);
    }
}