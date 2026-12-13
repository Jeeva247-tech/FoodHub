package servlet.admin;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Objects;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.AdminRestaurantDAO;
import daoImpl.AdminRestaurantDAOImpl;
import model.Restaurant;

@WebServlet("/admin/addRestaurant")
public class AddRestaurantServlet extends HttpServlet {

    private final AdminRestaurantDAO restaurantDAO =
            new AdminRestaurantDAOImpl();


    // 1. DISPLAY ADD RESTAURANT PAGE

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        request.setAttribute("adminName",
                request.getSession().getAttribute("userName"));

        request.getRequestDispatcher(
                "/WEB-INF/admin/addRestaurant.jsp")
                .forward(request, response);
    }


    // 2. ADD RESTAURANT TO DATABASE

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader("Cache-Control", "no-store");

        String contextPath = request.getContextPath();

        HttpSession session = request.getSession(false);


        // CHECK LOGIN

        if (session == null ||
                session.getAttribute("userId") == null) {

            response.sendRedirect(contextPath + "/login.jsp");
            return;
        }


        // CHECK ADMIN ROLE

        if (!"SUPER_ADMIN".equals(
                session.getAttribute("userRole"))) {

            response.sendError(403);
            return;
        }


        // CHECK CSRF TOKEN

        String csrfToken = request.getParameter("csrfToken");

        if (csrfToken == null ||
            !Objects.equals(csrfToken,
                    session.getAttribute("csrfToken"))) {

            response.sendError(403, "Invalid security token");
            return;
        }


        // GET FORM DATA

        String name = getValue(request, "restaurantName");

        String description = getValue(request, "description");

        String address = getValue(request, "address");

        String phone = getValue(request, "phone");

        String email = getValue(request, "email");

        String image = getValue(request, "image");


        // CREATE RESTAURANT OBJECT

        Restaurant restaurant = new Restaurant();

        restaurant.setRestaurantName(name);
        restaurant.setDescription(description);
        restaurant.setAddress(address);
        restaurant.setPhone(phone);
        restaurant.setEmail(email);
        restaurant.setImage(image);
        restaurant.setStatus("ACTIVE");

        request.setAttribute("restaurant", restaurant);

        request.setAttribute("adminName",
                session.getAttribute("userName"));


        // VALIDATE REQUIRED FIELDS

        if (name.isEmpty() ||
            description.isEmpty() ||
            address.isEmpty() ||
            phone.isEmpty() ||
            email.isEmpty()) {

            showError(request, response,
                    "Please fill all required fields.");

            return;
        }


        // VALIDATE FIELD LENGTH

        if (name.length() > 100 ||
            description.length() > 1000 ||
            address.length() > 255 ||
            email.length() > 100 ||
            image.length() > 255) {

            showError(request, response,
                    "One or more fields exceed the allowed length.");

            return;
        }


        // VALIDATE PHONE NUMBER

        if (!phone.matches("[0-9]{10}")) {

            showError(request, response,
                    "Enter a valid 10-digit phone number.");

            return;
        }


        // VALIDATE EMAIL

        if (!email.matches(
                "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {

            showError(request, response,
                    "Enter a valid email address.");

            return;
        }


        // VALIDATE IMAGE NAME

        if (image.isEmpty()) {

            image = "default.jpg";
        }

        if (!image.matches(
                "[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)")) {

            showError(request, response,
                    "Enter a valid image filename.");

            return;
        }

        restaurant.setImage(image);


        // CHECK IMAGE EXISTS

        if (getServletContext().getResource(
                "/images/" + image) == null) {

            showError(request, response,
                    "Image not found in the images folder.");

            return;
        }


        // SAVE RESTAURANT

        try {

            boolean success =
                    restaurantDAO.addRestaurant(restaurant);

            if (success) {

                response.sendRedirect(
                        contextPath +
                        "/admin/restaurants?added=true");

            } else {

                showError(request, response,
                        "Unable to add restaurant.");
            }

        } catch (SQLException e) {

            log("Failed to add restaurant", e);

            response.setStatus(500);

            showError(request, response,
                    "Database error. Please try again.");
        }
    }


    // HANDLE NULL AND EMPTY VALUES

    private String getValue(HttpServletRequest request,
                            String parameter) {

        String value = request.getParameter(parameter);

        return value == null ? "" : value.trim();
    }


    // DISPLAY ERROR MESSAGE

    private void showError(HttpServletRequest request,
                           HttpServletResponse response,
                           String message)
            throws ServletException, IOException {

        request.setAttribute("error", message);

        request.getRequestDispatcher(
                "/WEB-INF/admin/addRestaurant.jsp")
                .forward(request, response);
    }
}