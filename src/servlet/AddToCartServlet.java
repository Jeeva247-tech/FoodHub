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
import model.Cart;
import model.CartItem;

@WebServlet("/addToCart")
public class AddToCartServlet extends HttpServlet {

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

            // 2. Receive food details

            int menuId = Integer.parseInt(
                request.getParameter("menuId"));

            int restaurantId = Integer.parseInt(
                request.getParameter("restaurantId"));

            if (menuId <= 0 || restaurantId <= 0) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST);

                return;
            }

            CartDAO cartDAO = new CartDAOImpl();

            // 3. Check existing customer cart

            Cart cart = cartDAO.getCartByUserId(userId);

            int cartId;

            // 4. Create cart if it does not exist

            if (cart == null) {

                Cart newCart = new Cart(userId);

                cartId = cartDAO.createCart(newCart);

                if (cartId <= 0) {

                    response.sendRedirect(
                        request.getContextPath()
                        + "/menu?restaurantId=" + restaurantId
                        + "&error=cartFailed");

                    return;
                }

            } else {

                cartId = cart.getCartId();
            }

            // 5. Create cart item

            CartItem cartItem = new CartItem(
                cartId, menuId, 1);

            // 6. Add food to cart

            boolean success = cartDAO.addCartItem(cartItem);

            // 7. Check result

            if (success) {

                System.out.println(
                    "Food added to cart successfully!");

                response.sendRedirect(
                    request.getContextPath()
                    + "/menu?restaurantId=" + restaurantId
                    + "&added=true");

            } else {

                response.sendRedirect(
                    request.getContextPath()
                    + "/menu?restaurantId=" + restaurantId
                    + "&error=addFailed");
            }

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid food details");
        }
    }
}