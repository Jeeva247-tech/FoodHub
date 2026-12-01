package servlet;

import java.io.IOException;
import java.util.UUID;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.UserDAO;
import daoImpl.UserDAOImpl;
import model.User;

@WebServlet("/editProfile")
public class EditProfileServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAOImpl();

    // 1. DISPLAY EXISTING CUSTOMER DETAILS

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp");

            return;
        }

        int userId =
            (Integer) session.getAttribute("userId");

        User user = userDAO.getUserById(userId);

        if (user == null) {

            response.sendError(500,
                "Unable to retrieve customer information.");

            return;
        }

        // Generate security token

        if (session.getAttribute("profileToken") == null) {

            session.setAttribute(
                "profileToken",
                UUID.randomUUID().toString()
            );
        }

        response.setHeader("Cache-Control", "no-store");

        request.setAttribute("user", user);

        request.getRequestDispatcher("/editProfile.jsp")
               .forward(request, response);
    }


    // 2. UPDATE CUSTOMER DETAILS

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp");

            return;
        }

        int userId =
            (Integer) session.getAttribute("userId");

        // Verify security token

        String expectedToken =
            (String) session.getAttribute("profileToken");

        String actualToken =
            request.getParameter("csrfToken");

        if (expectedToken == null ||
            !expectedToken.equals(actualToken)) {

            response.sendError(403, "Invalid request");

            return;
        }

        // Get form values

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");

        // Check empty fields

        if (name == null || name.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            phone == null || phone.trim().isEmpty()) {

            response.sendRedirect(
                request.getContextPath()
                + "/editProfile?error=empty");

            return;
        }

        name = name.trim();
        email = email.trim();
        phone = phone.trim();

        // Validate name

        if (name.length() > 100) {

            response.sendRedirect(
                request.getContextPath()
                + "/editProfile?error=invalidName");

            return;
        }

        // Validate email

        if (email.length() > 100 ||
            !email.matches(
                "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {

            response.sendRedirect(
                request.getContextPath()
                + "/editProfile?error=invalidEmail");

            return;
        }

        // Validate phone number

        if (!phone.matches("[6-9][0-9]{9}")) {

            response.sendRedirect(
                request.getContextPath()
                + "/editProfile?error=invalidPhone");

            return;
        }

        // Check duplicate email

        User existingUser = userDAO.getUserByEmail(email);

        if (existingUser != null &&
            existingUser.getUserId() != userId) {

            response.sendRedirect(
                request.getContextPath()
                + "/editProfile?error=emailExists");

            return;
        }

        // Create User object

        User user = new User();

        user.setUserId(userId);
        user.setName(name);
        user.setEmail(email);
        user.setPhone(phone);

        // Update database

        boolean updated = userDAO.updateProfile(user);

        if (updated) {

            // Update session name

            session.setAttribute("userName", name);

            session.removeAttribute("profileToken");

            System.out.println(
                "Profile updated successfully!");

            response.sendRedirect(
                request.getContextPath()
                + "/profile?updated=true");

        } else {

            response.sendRedirect(
                request.getContextPath()
                + "/editProfile?error=updateFailed");
        }
    }
}