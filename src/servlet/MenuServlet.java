package servlet;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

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

        response.setHeader("Cache-Control", "no-store");

        String contextPath = request.getContextPath();


        // 1. Check customer login

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(contextPath + "/login.jsp");
            return;
        }


        // 2. Get restaurant ID from URL

        String id = request.getParameter("restaurantId");

        int restaurantId;


        // 3. Validate restaurant ID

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


        // 4. Create DAO objects

        RestaurantDAO restaurantDAO = new RestaurantDAOImpl();

        MenuDAO menuDAO = new MenuDAOImpl();


        // 5. Retrieve restaurant details

        Restaurant restaurant =
                restaurantDAO.getRestaurantById(restaurantId);

        if (restaurant == null) {

            response.sendError(404, "Restaurant not found");
            return;
        }


        // 6. Check restaurant status

        if (!restaurant.isActive()) {

            response.sendRedirect(
                    contextPath + "/restaurants");

            return;
        }


        // 7. Retrieve restaurant food items

        List<Menu> menus =
                menuDAO.getMenusByRestaurantId(restaurantId);


        // 8. Send data to JSP

        request.setAttribute("restaurant", restaurant);

        request.setAttribute("menus", menus);


        // 9. Forward to menu.jsp

        request.getRequestDispatcher("/menu.jsp")
               .forward(request, response);
    }
}