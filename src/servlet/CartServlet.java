package servlet;

import java.io.IOException;
import java.util.List;
import java.util.ArrayList;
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
    public void init() throws ServletException {

        System.out.println(
            "CartServlet initialized successfully!");
    }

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

        // 2. Create DAO object

        CartDAO cartDAO = new CartDAOImpl();

        // 3. Get customer cart

        Cart cart = cartDAO.getCartByUserId(userId);

        List<CartItem> cartItems = new ArrayList<>();

        BigDecimal totalAmount = BigDecimal.ZERO;

        int totalQuantity = 0;
        int restaurantCount = 0;

        // 4. Retrieve all cart items

        if (cart != null) {

            cartItems = cartDAO.getCartItems(
                cart.getCartId());

            totalAmount = cartDAO.calculateTotal(
                cart.getCartId());

            int previousRestaurantId = -1;

            for (int i = 0; i < cartItems.size(); i++) {

                CartItem item = cartItems.get(i);

                // Calculate total quantity

                totalQuantity += item.getQuantity();

                // Count different restaurants

                if (item.getRestaurantId()
                        != previousRestaurantId) {

                    restaurantCount++;

                    previousRestaurantId =
                        item.getRestaurantId();
                }
            }
        }

        // 5. Send data to JSP

        request.setAttribute("cart", cart);

        request.setAttribute("cartItems", cartItems);

        request.setAttribute("totalAmount", totalAmount);

        request.setAttribute("totalQuantity", totalQuantity);

        request.setAttribute(
            "restaurantCount", restaurantCount);

        // 6. Display details in terminal

        System.out.println("User ID: " + userId);

        System.out.println(
            "Total Quantity: " + totalQuantity);

        System.out.println(
            "Total Restaurants: " + restaurantCount);

        System.out.println(
            "Total Amount: " + totalAmount);

        // 7. Forward to cart page

        request.getRequestDispatcher("/cart.jsp")
               .forward(request, response);
    }
}