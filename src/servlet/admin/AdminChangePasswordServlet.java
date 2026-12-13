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

import dao.UserDAO;
import daoImpl.UserDAOImpl;
import model.User;

@WebServlet("/admin/changePassword")
public class AdminChangePasswordServlet extends HttpServlet {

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

        session.removeAttribute("adminPasswordSuccess");

        session.removeAttribute("adminPasswordFailure");


        // 4. Retrieve admin ID

        int userId =
                (Integer) session.getAttribute("userId");


        // 5. Retrieve password values

        String oldPassword =
                request.getParameter("oldPassword");

        String newPassword =
                request.getParameter("newPassword");

        String confirmPassword =
                request.getParameter("confirmPassword");


        // 6. Validate empty fields

        if (oldPassword == null ||
            newPassword == null ||
            confirmPassword == null ||
            oldPassword.isEmpty() ||
            newPassword.isEmpty() ||
            confirmPassword.isEmpty()) {

            redirectWithError(
                request,
                response,
                session,
                "All password fields are required.");

            return;
        }


        // 7. Validate minimum password length

        if (newPassword.length() < 12) {

            redirectWithError(
                request,
                response,
                session,
                "New password must contain at least 12 characters.");

            return;
        }


        // 8. Validate BCrypt password length limit

        if (oldPassword.getBytes(
                StandardCharsets.UTF_8).length > 72 ||

            newPassword.getBytes(
                StandardCharsets.UTF_8).length > 72 ||

            confirmPassword.getBytes(
                StandardCharsets.UTF_8).length > 72) {

            redirectWithError(
                request,
                response,
                session,
                "Password must not exceed 72 UTF-8 bytes.");

            return;
        }


        // 9. Check password confirmation

        if (!newPassword.equals(confirmPassword)) {

            redirectWithError(
                request,
                response,
                session,
                "New password and confirm password do not match.");

            return;
        }


        // 10. Check old and new password

        if (oldPassword.equals(newPassword)) {

            redirectWithError(
                request,
                response,
                session,
                "New password must be different from current password.");

            return;
        }


        // 11. Retrieve admin account

        User admin = userDAO.getUserById(userId);

        if (admin == null) {

            redirectWithError(
                request,
                response,
                session,
                "Unable to retrieve admin account.");

            return;
        }


        // 12. Verify current database role

        if (!"SUPER_ADMIN".equals(admin.getRole())) {

            session.invalidate();

            response.sendRedirect(
                contextPath + "/login.jsp");

            return;
        }


        // 13. Change password using existing DAO

        boolean updated = userDAO.changePassword(
                userId,
                oldPassword,
                newPassword
        );


        // 14. Check password update result

        if (updated) {

            // Destroy current login session

            session.invalidate();


            // Redirect to login page

            response.sendRedirect(
                contextPath
                + "/login.jsp?passwordChanged=true");

        } else {

            redirectWithError(
                request,
                response,
                session,
                "Current password is incorrect or password update failed.");
        }
    }


    // Common method for validation errors

    private void redirectWithError(
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession session,
            String message) throws IOException {

        session.removeAttribute("adminPasswordSuccess");

        session.setAttribute(
            "adminPasswordFailure",
            message);

        response.sendRedirect(
            request.getContextPath()
            + "/admin/settings#change-password");
    }
}