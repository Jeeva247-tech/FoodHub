package servlet;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.UUID;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.UserDAO;
import daoImpl.UserDAOImpl;

@WebServlet("/changePassword")
public class ChangePasswordServlet extends HttpServlet {

    // 1. Display Change Password Page

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Check customer login

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp");

            return;
        }

        response.setHeader("Cache-Control", "no-store");


        // Generate CSRF token

        String passwordToken =
            UUID.randomUUID().toString();

        session.setAttribute(
            "passwordToken", passwordToken);


        // Open Change Password page

        request.getRequestDispatcher(
            "/changePassword.jsp")
            .forward(request, response);
    }


    // 2. Process Change Password Form

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader("Cache-Control", "no-store");

        String contextPath = request.getContextPath();

        HttpSession session = request.getSession(false);


        // Check customer login

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                contextPath + "/login.jsp");

            return;
        }


        // 3. Validate CSRF token

        String sessionToken =
            (String) session.getAttribute("passwordToken");

        String requestToken =
            request.getParameter("passwordToken");

        if (sessionToken == null ||
            requestToken == null ||
            !sessionToken.equals(requestToken)) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Invalid security token");

            return;
        }


        // 4. Get logged-in customer ID

        int userId =
            (Integer) session.getAttribute("userId");


        // 5. Get form values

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
            oldPassword.isBlank() ||
            newPassword.isBlank() ||
            confirmPassword.isBlank()) {

            response.sendRedirect(
                contextPath + "/changePassword?error=empty");

            return;
        }


        // 7. Validate minimum password length

        if (newPassword.length() < 8) {

            response.sendRedirect(
                contextPath + "/changePassword?error=shortPassword");

            return;
        }


        // 8. Validate BCrypt password byte limit

        if (newPassword.getBytes(
                StandardCharsets.UTF_8).length > 72) {

            response.sendRedirect(
                contextPath + "/changePassword?error=longPassword");

            return;
        }


        // 9. Check new password confirmation

        if (!newPassword.equals(confirmPassword)) {

            response.sendRedirect(
                contextPath + "/changePassword?error=mismatch");

            return;
        }


        // 10. Prevent reuse of current password

        if (oldPassword.equals(newPassword)) {

            response.sendRedirect(
                contextPath + "/changePassword?error=samePassword");

            return;
        }


        // 11. Create UserDAO object

        UserDAO userDAO = new UserDAOImpl();


        // 12. Change password

        boolean updated = userDAO.changePassword(
            userId,
            oldPassword,
            newPassword
        );


        // 13. Check update result

        if (updated) {

            // Destroy current login session

            session.invalidate();


            // Redirect customer to login page

            response.sendRedirect(
                contextPath + "/login.jsp?passwordChanged=true");

        } else {

            response.sendRedirect(
                contextPath + "/changePassword?error=updateFailed");
        }
    }
}