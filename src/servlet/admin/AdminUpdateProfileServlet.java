package servlet.admin;

import java.io.IOException;
import java.util.Objects;
import java.nio.charset.StandardCharsets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.mindrot.jbcrypt.BCrypt;

import dao.UserDAO;
import daoImpl.UserDAOImpl;
import model.User;

@WebServlet("/admin/updateProfile")
public class AdminUpdateProfileServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAOImpl();

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader("Cache-Control", "no-store");

        String contextPath = request.getContextPath();


        // 1. Check admin login

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                contextPath + "/login.jsp");

            return;
        }


        // 2. Check Super Admin role

        if (!"SUPER_ADMIN".equals(
                session.getAttribute("userRole"))) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN);

            return;
        }


        // 3. Validate CSRF token

        String csrfToken =
                request.getParameter("csrfToken");

        Object sessionToken =
                session.getAttribute("csrfToken");

        if (csrfToken == null ||
            csrfToken.isEmpty() ||
            sessionToken == null ||
            !Objects.equals(csrfToken, sessionToken)) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Invalid security token");

            return;
        }


        // Remove previous messages

        session.removeAttribute("adminProfileSuccess");

        session.removeAttribute("adminProfileFailure");


        // 4. Retrieve admin ID

        int userId =
                (Integer) session.getAttribute("userId");


        // 5. Retrieve form values

        String name = request.getParameter("name");

        String email = request.getParameter("email");

        String phone = request.getParameter("phone");

        String currentPassword =
                request.getParameter("currentPassword");


        // 6. Check empty fields

        if (name == null ||
            email == null ||
            phone == null ||
            currentPassword == null) {

            redirectWithError(
                request,
                response,
                session,
                "All fields are required.");

            return;
        }

        name = name.trim();

        email = email.trim();

        phone = phone.trim();


        if (name.isEmpty() ||
            email.isEmpty() ||
            phone.isEmpty() ||
            currentPassword.isEmpty()) {

            redirectWithError(
                request,
                response,
                session,
                "All fields are required.");

            return;
        }


        // 7. Validate name

        if (name.length() > 100) {

            redirectWithError(
                request,
                response,
                session,
                "Name must not exceed 100 characters.");

            return;
        }


        // 8. Validate email

        if (email.length() > 100 ||
            !email.matches(
                "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {

            redirectWithError(
                request,
                response,
                session,
                "Please enter a valid email address.");

            return;
        }


        // 9. Validate phone number

        if (!phone.matches("[0-9]{10}")) {

            redirectWithError(
                request,
                response,
                session,
                "Please enter a valid 10-digit phone number.");

            return;
        }


        // 10. Validate password length

        if (currentPassword.getBytes(
                StandardCharsets.UTF_8).length > 72) {

            redirectWithError(
                request,
                response,
                session,
                "Invalid current password.");

            return;
        }


        // 11. Retrieve existing admin account

        User existingAdmin =
                userDAO.getUserById(userId);

        if (existingAdmin == null) {

            redirectWithError(
                request,
                response,
                session,
                "Unable to retrieve admin account.");

            return;
        }


        // 12. Verify current database role

        if (!"SUPER_ADMIN".equals(
                existingAdmin.getRole())) {

            session.invalidate();

            response.sendRedirect(
                contextPath + "/login.jsp");

            return;
        }


        // 13. Retrieve account with password hash

        User authenticatedAdmin =
                userDAO.getUserByEmail(
                    existingAdmin.getEmail());


        if (authenticatedAdmin == null ||
            authenticatedAdmin.getUserId() != userId ||
            !"SUPER_ADMIN".equals(
                authenticatedAdmin.getRole())) {

            redirectWithError(
                request,
                response,
                session,
                "Unable to verify admin account.");

            return;
        }


        // 14. Verify current password

        boolean passwordValid = false;

        try {

            if (authenticatedAdmin.getPassword() != null) {

                passwordValid = BCrypt.checkpw(
                    currentPassword,
                    authenticatedAdmin.getPassword()
                );
            }

        } catch (IllegalArgumentException e) {

            log("Invalid admin password hash", e);
        }


        if (!passwordValid) {

            redirectWithError(
                request,
                response,
                session,
                "Current password is incorrect.");

            return;
        }


        // 15. Check duplicate email

        User emailUser =
                userDAO.getUserByEmail(email);

        if (emailUser != null &&
            emailUser.getUserId() != userId) {

            redirectWithError(
                request,
                response,
                session,
                "This email address is already registered.");

            return;
        }


        // 16. Set updated profile information

        existingAdmin.setName(name);

        existingAdmin.setEmail(email);

        existingAdmin.setPhone(phone);


        // 17. Update profile in MySQL

        boolean updated =
                userDAO.updateProfile(existingAdmin);


        // 18. Check update result

        if (updated) {

            session.setAttribute("userName", name);

            session.setAttribute(
                "adminProfileSuccess",
                "Profile updated successfully!");

        } else {

            session.setAttribute(
                "adminProfileFailure",
                "Unable to update profile. Please try again.");
        }


        // 19. Redirect to Settings page

        response.sendRedirect(
            contextPath + "/admin/settings#edit-profile");
    }


    // Common method for validation errors

    private void redirectWithError(
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession session,
            String message) throws IOException {

        session.removeAttribute("adminProfileSuccess");

        session.setAttribute(
            "adminProfileFailure",
            message);

        response.sendRedirect(
            request.getContextPath()
            + "/admin/settings#edit-profile");
    }
}