package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.CartDAO;
import dao.RestaurantDAO;

import daoImpl.CartDAOImpl;
import daoImpl.RestaurantDAOImpl;

import model.Cart;
import model.CartItem;
import model.Restaurant;

@WebServlet("/addToCart")
public class AddToCartServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader("Cache-Control", "no-store");

        String contextPath = request.getContextPath();


        // 1. Check customer login

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                contextPath + "/login.jsp");

            return;
        }


        // 2. Check customer role

        if (!"CUSTOMER".equals(
                session.getAttribute("userRole"))) {

            response.sendError(403,
                "Only customers can add food to cart");

            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        try {

            // 3. Receive food and restaurant details

            int menuId = Integer.parseInt(
                request.getParameter("menuId"));

            int restaurantId = Integer.parseInt(
                request.getParameter("restaurantId"));

            if (menuId <= 0 || restaurantId <= 0) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST);

                return;
            }


            // 4. Retrieve restaurant details

            RestaurantDAO restaurantDAO =
                    new RestaurantDAOImpl();

            Restaurant restaurant =
                    restaurantDAO.getRestaurantById(restaurantId);


            // 5. Check whether restaurant exists

            if (restaurant == null) {

                response.sendError(
                    404, "Restaurant not found");

                return;
            }


            // 6. Check restaurant status

            if (!restaurant.isActive()) {

                response.sendRedirect(
                    contextPath + "/restaurants");

                return;
            }


            // 7. Create CartDAO object

            CartDAO cartDAO = new CartDAOImpl();


            // 8. Check restaurant-specific cart

            Cart cart = cartDAO.getCartByUserAndRestaurant(
                userId, restaurantId);

            int cartId;


            // 9. Create new cart if it does not exist

            if (cart == null) {

                Cart newCart = new Cart(
                    userId, restaurantId);

                cartId = cartDAO.createCart(newCart);

                if (cartId <= 0) {

                    response.sendRedirect(
                        contextPath
                        + "/menu?restaurantId=" + restaurantId
                        + "&error=cartFailed");

                    return;
                }

            } else {

                // Reuse existing restaurant cart

                cartId = cart.getCartId();
            }


            // 10. Create cart item object

            CartItem cartItem = new CartItem(
                cartId, menuId, 1);


            // 11. Add food to selected restaurant cart

            boolean success = cartDAO.addCartItem(cartItem);


            // 12. Check result

            if (success) {

                response.sendRedirect(
                    contextPath
                    + "/menu?restaurantId=" + restaurantId
                    + "&added=true");

            } else {

                response.sendRedirect(
                    contextPath
                    + "/menu?restaurantId=" + restaurantId
                    + "&error=addFailed");
            }

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid food details");

        } catch (IllegalStateException e) {

            throw new ServletException(
                "Unable to process cart request", e);
        }
    }
}