package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        if (session != null) {

            // Get CSRF token from session

            String expectedToken =
                (String) session.getAttribute("csrfToken");

            // Get CSRF token from JSP form

            String actualToken =
                request.getParameter("csrfToken");

            // Temporary debugging

            System.out.println("Session token available: "
                + (expectedToken != null));

            System.out.println("Form token available: "
                + (actualToken != null &&
                   !actualToken.isBlank()));

            System.out.println("Tokens matching: "
                + (expectedToken != null &&
                   expectedToken.equals(actualToken)));

            // Verify CSRF token

            if (expectedToken == null ||
                !expectedToken.equals(actualToken)) {

                response.sendError(
                    403, "Invalid logout request");

                return;
            }

            // Destroy session

            session.invalidate();

            System.out.println("Logout successful!");
        }

        // Remove session cookie

        Cookie cookie = new Cookie("JSESSIONID", "");

        String path = request.getContextPath();

        cookie.setPath(path.isEmpty() ? "/" : path);

        cookie.setMaxAge(0);

        cookie.setHttpOnly(true);

        cookie.setSecure(request.isSecure());

        response.addCookie(cookie);

        // Redirect to login page

        response.sendRedirect(
            request.getContextPath()
            + "/login.jsp?logout=true");
    }
}