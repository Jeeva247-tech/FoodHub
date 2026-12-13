<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%!
    private String escapeHtml(String value) {

        if (value == null) {
            return "";
        }

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    String contextPath = request.getContextPath();

    response.setHeader("Cache-Control", "no-store");


    // Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }


    // Get customer name

    String userName =
        (String) session.getAttribute("userName");


    // Get CSRF token

    String passwordToken =
        (String) session.getAttribute("passwordToken");


    // Prevent direct JSP access without token

    if (passwordToken == null) {

        response.sendRedirect(
            contextPath + "/changePassword");

        return;
    }


    // Handle error messages

    String error = request.getParameter("error");

    String errorMessage = "";


    if ("empty".equals(error)) {

        errorMessage =
            "Please fill in all password fields.";

    } else if ("shortPassword".equals(error)) {

        errorMessage =
            "New password must contain at least 8 characters.";

    } else if ("longPassword".equals(error)) {

        errorMessage =
            "New password must not exceed 72 UTF-8 bytes.";

    } else if ("mismatch".equals(error)) {

        errorMessage =
            "New password and confirm password do not match.";

    } else if ("samePassword".equals(error)) {

        errorMessage =
            "New password must be different from your current password.";

    } else if ("updateFailed".equals(error)) {

        errorMessage =
            "Unable to change password. Check your current password and try again.";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Change Password | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/changePassword.css?v=2">

</head>

<body>

    <!-- Navigation Bar -->

    <header class="navbar">

        <a href="<%= contextPath %>/restaurants"
           class="logo">

            FoodHub<span>.</span>

        </a>

        <nav class="nav-links"
             aria-label="Main navigation">

            <a href="<%= contextPath %>/restaurants">

                Home

            </a>

            <a href="<%= contextPath %>/myOrders">

                My Orders

            </a>

            <a href="<%= contextPath %>/profile"
               class="active-link">

                My Profile

            </a>

            <span class="user-name">

                Hi, <%= escapeHtml(userName) %>

            </span>

            <a href="<%= contextPath %>/cart"
               class="cart-link">

                &#128722; My Carts

            </a>

        </nav>

    </header>


    <!-- Main Container -->

    <main class="password-container">


        <!-- Back Link -->

        <a href="<%= contextPath %>/profile"
           class="back-link">

            &larr; Back to My Profile

        </a>


        <!-- Page Heading -->

        <div class="page-heading">

            <span class="section-label">

                ACCOUNT SECURITY

            </span>

            <h1>Change Password</h1>

            <p>

                Keep your FoodHub account safe and secure.

            </p>

        </div>


        <!-- Change Password Card -->

        <section class="password-card">


            <!-- Card Heading -->

            <div class="password-heading">

                <div class="password-icon"
                     aria-hidden="true">

                    &#128274;

                </div>

                <div class="heading-content">

                    <h2>Update Password</h2>

                    <p>Choose a strong and secure password.</p>

                </div>

            </div>


            <!-- Error Message -->

            <% if (!errorMessage.isEmpty()) { %>

                <div class="password-error"
                     role="alert">

                    <%= escapeHtml(errorMessage) %>

                </div>

            <% } %>


            <!-- Change Password Form -->

            <form action="<%= contextPath %>/changePassword"
                  method="post"
                  class="password-form">


                <!-- CSRF Token -->

                <input type="hidden"
                       name="passwordToken"
                       value="<%= escapeHtml(passwordToken) %>">


                <!-- Current Password -->

                <div class="form-group">

                    <label for="oldPassword">

                        Current Password

                        <span class="required-mark">*</span>

                    </label>

                    <div class="password-input">

                        <span class="input-icon"
                              aria-hidden="true">

                            &#128274;

                        </span>

                        <input type="password"
                               id="oldPassword"
                               name="oldPassword"
                               placeholder="Enter current password"
                               autocomplete="current-password"
                               required>

                        <button type="button"
                                class="toggle-password"
                                data-target="oldPassword"
                                aria-label="Show current password"
                                aria-controls="oldPassword"
                                aria-pressed="false">

                            Show

                        </button>

                    </div>

                </div>


                <!-- New Password -->

                <div class="form-group">

                    <label for="newPassword">

                        New Password

                        <span class="required-mark">*</span>

                    </label>

                    <div class="password-input">

                        <span class="input-icon"
                              aria-hidden="true">

                            &#128274;

                        </span>

                        <input type="password"
                               id="newPassword"
                               name="newPassword"
                               placeholder="Enter new password"
                               autocomplete="new-password"
                               minlength="8"
                               maxlength="72"
                               aria-describedby="passwordHint"
                               required>

                        <button type="button"
                                class="toggle-password"
                                data-target="newPassword"
                                aria-label="Show new password"
                                aria-controls="newPassword"
                                aria-pressed="false">

                            Show

                        </button>

                    </div>

                    <small class="password-hint"
                           id="passwordHint">

                        Use at least 8 characters and
                        no more than 72 UTF-8 bytes.

                    </small>

                </div>


                <!-- Confirm New Password -->

                <div class="form-group">

                    <label for="confirmPassword">

                        Confirm New Password

                        <span class="required-mark">*</span>

                    </label>

                    <div class="password-input">

                        <span class="input-icon"
                              aria-hidden="true">

                            &#128274;

                        </span>

                        <input type="password"
                               id="confirmPassword"
                               name="confirmPassword"
                               placeholder="Confirm new password"
                               autocomplete="new-password"
                               minlength="8"
                               maxlength="72"
                               required>

                        <button type="button"
                                class="toggle-password"
                                data-target="confirmPassword"
                                aria-label="Show confirmation password"
                                aria-controls="confirmPassword"
                                aria-pressed="false">

                            Show

                        </button>

                    </div>

                </div>


                <!-- Password Requirements -->

                <div class="password-requirements">

                    <h3>Password Requirements</h3>

                    <ul>

                        <li>
                            Minimum 8 characters
                        </li>

                        <li>
                            Maximum 72 UTF-8 bytes
                        </li>

                        <li>
                            Different from your current password
                        </li>

                        <li>
                            New password and confirmation must match
                        </li>

                    </ul>

                </div>


                <!-- Security Information -->

                <div class="security-note">

                    <span class="security-icon"
                          aria-hidden="true">

                        &#128737;

                    </span>

                    <div>

                        <strong>Security Note</strong>

                        <p>

                            After changing your password,
                            you will be logged out of your
                            current session. Please log in
                            again using your new password.

                        </p>

                    </div>

                </div>


                <!-- Form Buttons -->

                <div class="form-actions">

                    <a href="<%= contextPath %>/profile"
                       class="cancel-btn">

                        Cancel

                    </a>

                    <button type="submit"
                            class="update-password-btn">

                        &#10003; Update Password

                    </button>

                </div>

            </form>

        </section>


        <p class="required-note">

            Fields marked with * are required.

        </p>

    </main>


    <!-- Footer -->

    <footer>

        <div class="footer-content">

            <div class="footer-brand">

                <h2>FoodHub<span>.</span></h2>

                <p>Good food, delivered.</p>

            </div>

            <div class="footer-links">

                <a href="<%= contextPath %>/restaurants">

                    Home

                </a>

                <a href="<%= contextPath %>/myOrders">

                    My Orders

                </a>

                <a href="<%= contextPath %>/cart">

                    My Cart

                </a>

                <a href="<%= contextPath %>/profile">

                    My Profile

                </a>

            </div>

        </div>

        <div class="footer-bottom">

            &copy; 2026 FoodHub. All rights reserved.

        </div>

    </footer>


    <!-- JavaScript: Password Visibility Only -->

    <script src="<%= contextPath %>/js/changePassword.js?v=2"></script>

</body>

</html>