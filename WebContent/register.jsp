
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>

<%
    String contextPath = request.getContextPath();

    String error = request.getParameter("error");

    String message = "";

    if ("empty".equals(error)) {

        message = "Please fill in all required fields.";

    } else if ("email".equals(error)) {

        message = "Please enter a valid email address.";

    } else if ("phone".equals(error)) {

        message = "Please enter a valid 10-digit mobile number.";

    } else if ("password".equals(error)) {

        message = "Password must contain at least 8 characters "
                + "and must not exceed 72 UTF-8 bytes.";

    } else if ("mismatch".equals(error)) {

        message = "Passwords do not match.";

    } else if ("duplicate".equals(error)) {

        message = "This email is already registered. Please sign in.";

    } else if ("failed".equals(error)) {

        message = "Registration failed. Please try again.";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Register | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/auth.css">

</head>

<body>

    <div class="auth-container">

        <!-- Left Side Banner -->

        <section class="auth-banner">

            <div class="banner-content">

                <h1 class="brand">FoodHub.</h1>

                <img class="banner-image"
                     src="<%= contextPath %>/images/chicken_burger.jpg"
                     alt="Delicious Chicken Burger">

                <h2>Your cravings.<br>Our priority.</h2>

                <p>
                    Discover delicious meals from your
                    favourite restaurants.
                </p>

                <div class="banner-features">

                    <p>✓ Explore 10 restaurants</p>

                    <p>✓ Choose from 100 food items</p>

                    <p>✓ Easy online ordering</p>

                </div>

            </div>

        </section>


        <!-- Registration Form -->

        <section class="auth-form-section">

            <div class="auth-form-box register-box">

                <span class="welcome-text">
                    JOIN FOODHUB
                </span>

                <h1>Create account</h1>

                <p class="subtitle">
                    Start your delicious journey today.
                </p>


                <!-- Server-Side Error Message -->

                <% if (!message.isEmpty()) { %>

                    <div class="error-message" role="alert">

                        <%= message %>

                    </div>

                <% } %>


                <!-- Registration Form -->

                <form action="<%= contextPath %>/register"
                      method="post"
                      onsubmit="return validateRegistration()">

                    <!-- Full Name -->

                    <div class="form-group">

                        <label for="name">
                            Full Name
                        </label>

                        <input type="text"
                               id="name"
                               name="name"
                               placeholder="Enter your full name"
                               autocomplete="name"
                               maxlength="100"
                               required>

                    </div>


                    <!-- Email Address -->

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


                    <!-- Phone Number -->

                    <div class="form-group">

                        <label for="phone">
                            Phone Number
                        </label>

                        <input type="tel"
                               id="phone"
                               name="phone"
                               placeholder="Enter your mobile number"
                               autocomplete="tel"
                               inputmode="numeric"
                               pattern="[6-9][0-9]{9}"
                               maxlength="10"
                               title="Enter a valid 10-digit Indian mobile number"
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
                                   placeholder="Create your password"
                                   autocomplete="new-password"
                                   minlength="8"
                                   required>

                            <button type="button"
                                    class="toggle-password"
                                    onclick="togglePassword('password', this)">

                                Show

                            </button>

                        </div>

                        <small class="password-hint">

                            Use at least 8 characters.

                        </small>

                    </div>


                    <!-- Confirm Password -->

                    <div class="form-group">

                        <label for="confirmPassword">
                            Confirm Password
                        </label>

                        <div class="password-box">

                            <input type="password"
                                   id="confirmPassword"
                                   name="confirmPassword"
                                   placeholder="Confirm your password"
                                   autocomplete="new-password"
                                   required>

                            <button type="button"
                                    class="toggle-password"
                                    onclick="togglePassword('confirmPassword', this)">

                                Show

                            </button>

                        </div>

                    </div>


                    <!-- JavaScript Validation Error -->

                    <p id="errorMessage"
                       class="error-message"
                       role="alert"
                       hidden>
                    </p>


                    <!-- Register Button -->

                    <button type="submit"
                            class="auth-btn">

                        Create Account &rarr;

                    </button>

                </form>


                <!-- Login Link -->

                <p class="switch-page">

                    Already have an account?

                    <a href="<%= contextPath %>/login.jsp">

                        Sign In

                    </a>

                </p>

                <div class="secure-text">

                    Secure Registration | FoodHub

                </div>

            </div>

        </section>

    </div>

    <script src="<%= contextPath %>/js/auth.js"></script>

</body>

</html>
