package filter;

import java.io.IOException;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebFilter("/admin/*")
public class AdminAuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request,
                         ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req =
            (HttpServletRequest) request;

        HttpServletResponse res =
            (HttpServletResponse) response;

        res.setHeader("Cache-Control", "no-store");

        // Retrieve existing session

        HttpSession session = req.getSession(false);

        // Check whether user is logged in

        if (session == null ||
            session.getAttribute("userId") == null) {

            res.sendRedirect(
                req.getContextPath() + "/login.jsp");

            return;
        }

        // Retrieve user role

        String role =
            (String) session.getAttribute("userRole");

        // Check Super Admin permission

        if (!"SUPER_ADMIN".equals(role)) {

            res.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "You are not authorized to access this page.");

            return;
        }

        // Allow authorized request

        chain.doFilter(request, response);
    }
}