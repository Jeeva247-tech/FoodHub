package servlet;

import java.io.IOException;

import dao.UserDAO;
import daoImpl.UserDAOImpl;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 1. Get registration details

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");

        String confirmPassword =
                request.getParameter("confirmPassword");

        // 2. Validate required fields

        if (name == null || name.isBlank() ||
            email == null || email.isBlank() ||
            phone == null || phone.isBlank() ||
            password == null || password.isBlank()) {

            response.sendRedirect(
                request.getContextPath() +
                "/register.jsp?error=empty"
            );

            return;
        }

        name = name.trim();
        email = email.trim();
        phone = phone.trim();

        // 3. Validate email

        if (email.length() > 100 ||
            !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {

            response.sendRedirect(
                request.getContextPath() +
                "/register.jsp?error=email"
            );

            return;
        }

        // 4. Validate mobile number

        if (!phone.matches("[6-9][0-9]{9}")) {

            response.sendRedirect(
                request.getContextPath() +
                "/register.jsp?error=phone"
            );

            return;
        }

        // 5. Validate password length

        if (password.length() < 8 ||
            password.getBytes(java.nio.charset.StandardCharsets.UTF_8).length > 72) {

            response.sendRedirect(
                request.getContextPath() +
                "/register.jsp?error=password"
            );

            return;
        }

        // 6. Check confirm password

        if (!password.equals(confirmPassword)) {

            response.sendRedirect(
                request.getContextPath() +
                "/register.jsp?error=mismatch"
            );

            return;
        }

        // 7. Create DAO object

        UserDAO userDAO = new UserDAOImpl();

        // 8. Check existing email

        if (userDAO.getUserByEmail(email) != null) {

            response.sendRedirect(
                request.getContextPath() +
                "/register.jsp?error=duplicate"
            );

            return;
        }

        // 9. Create User object

        User user = new User(
            name, email, phone, password, "CUSTOMER"
        );

        // 10. Register user

        boolean result = userDAO.registerUser(user);

        // 11. Registration result

        if (result) {

            System.out.println("Registration Successful!");

            response.sendRedirect(
                request.getContextPath() +
                "/login.jsp?registered=true"
            );

        } else {

            response.sendRedirect(
                request.getContextPath() +
                "/register.jsp?error=failed"
            );
        }
    }
}