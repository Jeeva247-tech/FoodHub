package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.UserDAO;
import daoImpl.UserDAOImpl;
import model.User;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Check customer login

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp");

            return;
        }

        // 2. Get logged-in user ID

        int userId =
            (Integer) session.getAttribute("userId");

        // 3. Create DAO object

        UserDAO userDAO = new UserDAOImpl();

        // 4. Retrieve customer information

        User user = userDAO.getUserById(userId);

        // 5. Check whether user information is available

        if (user == null) {

            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Unable to retrieve customer profile.");

            return;
        }

        // 6. Prevent caching of personal information

        response.setHeader("Cache-Control", "no-store");

        // 7. Send user information to JSP

        request.setAttribute("user", user);

        System.out.println("Profile loaded successfully!");
        System.out.println("User ID: " + userId);

        // 8. Forward to profile page

        request.getRequestDispatcher("/profile.jsp")
               .forward(request, response);
    }
}