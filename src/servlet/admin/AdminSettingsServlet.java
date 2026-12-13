package servlet.admin;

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

@WebServlet("/admin/settings")
public class AdminSettingsServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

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


        // 3. Retrieve logged-in admin ID

        int userId = (Integer)
                session.getAttribute("userId");


        // 4. Retrieve admin details from database

        User admin = userDAO.getUserById(userId);


        // 5. Check whether account exists

        if (admin == null) {

            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Unable to retrieve admin account");

            return;
        }


        // 6. Verify current database role

        if (!"SUPER_ADMIN".equals(admin.getRole())) {

            session.invalidate();

            response.sendRedirect(
                contextPath + "/login.jsp");

            return;
        }


        // 7. Send admin information to JSP

        request.setAttribute("admin", admin);

        request.setAttribute("adminName", admin.getName());


        // 8. Forward to Settings page

        request.getRequestDispatcher(
            "/WEB-INF/admin/settings.jsp")
            .forward(request, response);
    }
}