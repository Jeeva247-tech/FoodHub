package servlet;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import dao.MenuDAO;
import dao.RestaurantDAO;
import daoImpl.MenuDAOImpl;
import daoImpl.RestaurantDAOImpl;

import model.Menu;
import model.Restaurant;

@WebServlet("/menu")
public class MenuServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Get restaurant ID from URL
        String id = request.getParameter("restaurantId");

        int restaurantId;

        // 2. Validate restaurant ID
        try {
            restaurantId = Integer.parseInt(id);

            if (restaurantId <= 0) {
                response.sendError(400, "Invalid restaurant ID");
                return;
            }

        } catch (NumberFormatException e) {

            response.sendError(400, "Invalid restaurant ID");
            return;
        }

        // 3. Create DAO objects
        RestaurantDAO restaurantDAO = new RestaurantDAOImpl();

        MenuDAO menuDAO = new MenuDAOImpl();

        // 4. Retrieve restaurant details
        Restaurant restaurant =
                restaurantDAO.getRestaurantById(restaurantId);

        if (restaurant == null) {
            response.sendError(404, "Restaurant not found");
            return;
        }

        // 5. Retrieve restaurant food items
        List<Menu> menus =
                menuDAO.getMenusByRestaurantId(restaurantId);

        // 6. Send data to JSP
        request.setAttribute("restaurant", restaurant);
        request.setAttribute("menus", menus);

        // Testing message
        System.out.println("Restaurant: "
                + restaurant.getRestaurantName());

        System.out.println("Total Food Items: " + menus.size());

        // 7. Forward to menu.jsp
        request.getRequestDispatcher("/menu.jsp")
               .forward(request, response);
    }
}