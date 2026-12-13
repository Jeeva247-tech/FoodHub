package servlet;

import java.io.IOException;
import java.util.UUID;

import dao.UserDAO;
import daoImpl.UserDAOImpl;
import model.User;

import org.mindrot.jbcrypt.BCrypt;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader("Cache-Control", "no-store");

        String contextPath = request.getContextPath();

        // Get login details

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // Validate empty fields

        if (email == null || email.isBlank() ||
            password == null || password.isBlank()) {

            response.sendRedirect(
                contextPath + "/login.jsp?error=empty");

            return;
        }

        email = email.trim();

        // Validate input length

        if (email.length() > 100 ||
            password.length() > 1024) {

            response.sendRedirect(
                contextPath + "/login.jsp?error=invalid");

            return;
        }

        // Retrieve user details

        UserDAO userDAO = new UserDAOImpl();

        User user = userDAO.getUserByEmail(email);

        boolean validPassword = false;

        // Verify password using BCrypt

        if (user != null && user.getPassword() != null) {

            try {

                validPassword = BCrypt.checkpw(
                    password,
                    user.getPassword()
                );

            } catch (IllegalArgumentException e) {

                validPassword = false;
            }
        }

        // Invalid login

        if (!validPassword) {

            response.sendRedirect(
                contextPath + "/login.jsp?error=invalid");

            return;
        }

        // Get user role from database

        String role = user.getRole();

        // Validate user role

        if (role == null) {

            response.sendRedirect(
                contextPath + "/login.jsp?error=invalid");

            return;
        }

        String redirectPath;

        // Role-based redirection

        switch (role) {

            case "SUPER_ADMIN":

                redirectPath = "/admin/dashboard";
                break;

            case "RESTAURANT_ADMIN":

                redirectPath = "/restaurantAdmin/dashboard";
                break;

            case "DELIVERY_PARTNER":

                redirectPath = "/delivery/dashboard";
                break;

            case "CUSTOMER":

                redirectPath = "/restaurants";
                break;

            default:

                response.sendRedirect(
                    contextPath + "/login.jsp?error=invalid");

                return;
        }

        // Destroy old session

        HttpSession oldSession =
            request.getSession(false);

        if (oldSession != null) {

            oldSession.invalidate();
        }

        // Create new session

        HttpSession session =
            request.getSession(true);

        session.setAttribute(
            "userId", user.getUserId());

        session.setAttribute(
            "userName", user.getName());

        session.setAttribute(
            "userRole", role);

        // Generate CSRF token

        String csrfToken =
            UUID.randomUUID().toString();

        session.setAttribute(
            "csrfToken", csrfToken);

        // Session timeout

        session.setMaxInactiveInterval(30 * 60);

        // Redirect based on user role

        response.sendRedirect(
            contextPath + redirectPath);
    }
}