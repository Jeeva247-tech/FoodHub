<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>

<%
    String contextPath = request.getContextPath();

    response.setHeader("Cache-Control", "no-store");
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Login | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/auth.css">

</head>

<body>

    <div class="auth-container">

        <!-- Left Side -->

        <section class="auth-banner">

            <div class="banner-content">

                <h1 class="brand">FoodHub.</h1>

                <img class="banner-image"
                     src="<%= contextPath %>/images/chicken_biryani.jpg"
                     alt="Delicious Chicken Biryani">

                <h2>Good food.<br>Great mood.</h2>

                <p>
                    Discover delicious food from your
                    favourite restaurants.
                </p>

                <div class="statistics">

                    <div>
                        <h3>10+</h3>
                        <span>Restaurants</span>
                    </div>

                    <div>
                        <h3>100+</h3>
                        <span>Food Items</span>
                    </div>

                </div>

            </div>

        </section>


        <!-- Right Side -->

        <section class="auth-form-section">

            <div class="auth-form-box">

                <span class="welcome-text">
                    WELCOME TO FOODHUB
                </span>

                <h1>Welcome back!</h1>

                <p class="subtitle">
                    Sign in to continue your food journey.
                </p>


                <!-- Registration Success Message -->

                <%
                    if ("true".equals(
                        request.getParameter("registered"))) {
                %>

                    <div class="success-message" role="status">

                        <strong>Registration Successful!</strong>

                        <p>
                            Your account has been created.
                            Please sign in to continue.
                        </p>

                    </div>

                <% } %>


                <!-- NEW: Password Change Success Message -->

                <%
                    if ("true".equals(
                        request.getParameter("passwordChanged"))) {
                %>

                    <div class="success-message" role="status">

                        <strong>Password Changed Successfully!</strong>

                        <p>
                            Your password has been updated.
                            Please sign in using your new password.
                        </p>

                    </div>

                <% } %>


                <!-- Login Error Message -->

                <%
                    String error = request.getParameter("error");

                    if ("invalid".equals(error)) {
                %>

                    <div class="error-message" role="alert">

                        Invalid email or password.
                        Please try again.

                    </div>

                <% } else if ("empty".equals(error)) { %>

                    <div class="error-message" role="alert">

                        Please enter your email and password.

                    </div>

                <% } %>


                <!-- Logout Success Message -->

                <%
                    if ("true".equals(
                        request.getParameter("logout"))) {
                %>

                    <div class="success-message" role="status">

                        <strong>Logout Successful!</strong>

                        <p>Thank you for visiting FoodHub.</p>

                    </div>

                <% } %>


                <!-- Login Form -->

                <form action="<%= contextPath %>/login"
                      method="post">

                    <!-- Email -->

                    <div class="form-group">

                        <label for="email">
                            Email Address
                        </label>

                        <input type="email"
                               id="email"
                               name="email"
                               placeholder="Enter your email"
                               autocomplete="email"
                               maxlength="100"
                               required>

                    </div>


                    <!-- Password -->

                    <div class="form-group">

                        <label for="password">
                            Password
                        </label>

                        <div class="password-box">

                            <input type="password"
                                   id="password"
                                   name="password"
                                   placeholder="Enter your password"
                                   autocomplete="current-password"
                                   required>

                            <button type="button"
                                    class="toggle-password"
                                    onclick="togglePassword('password', this)">
                                Show
                            </button>

                        </div>

                    </div>


                    <!-- Login Button -->

                    <button type="submit"
                            class="auth-btn">

                        Sign In &rarr;

                    </button>

                </form>


                <!-- Registration Link -->

                <p class="switch-page">

                    Don't have an account?

                    <a href="<%= contextPath %>/register.jsp">
                        Register now
                    </a>

                </p>

                <div class="secure-text">
                    Secure Login | FoodHub
                </div>

            </div>

        </section>

    </div>

    <script src="<%= contextPath %>/js/auth.js"></script>

</body>

</html>