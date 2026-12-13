<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="model.User" %>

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

    // Prevent caching

    response.setHeader("Cache-Control", "no-store");


    // Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }


    // Get customer information

    User user = (User) request.getAttribute("user");

    String csrfToken =
        (String) session.getAttribute("profileToken");

    if (user == null || csrfToken == null) {

        response.sendRedirect(contextPath + "/editProfile");
        return;
    }


    // Get first letter of customer name

    String initial = "U";

    if (user.getName() != null &&
        !user.getName().trim().isEmpty()) {

        initial = user.getName()
                      .trim()
                      .substring(0, 1)
                      .toUpperCase();
    }


    // Handle error messages

    String error = request.getParameter("error");

    String errorMessage = "";

    if ("empty".equals(error)) {

        errorMessage = "Please fill in all fields.";

    } else if ("invalidName".equals(error)) {

        errorMessage = "Please enter a valid name.";

    } else if ("invalidEmail".equals(error)) {

        errorMessage = "Please enter a valid email address.";

    } else if ("invalidPhone".equals(error)) {

        errorMessage =
            "Please enter a valid 10-digit mobile number.";

    } else if ("emailExists".equals(error)) {

        errorMessage =
            "This email address is already registered.";

    } else if ("updateFailed".equals(error)) {

        errorMessage =
            "Unable to update profile. Please try again.";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Edit Profile | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/editProfile.css?v=2">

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

                Hi, <%= escapeHtml(user.getName()) %>

            </span>

            <a href="<%= contextPath %>/cart"
               class="cart-link">

                &#128722; My Carts

            </a>

        </nav>

    </header>


    <!-- Main Container -->

    <main class="edit-profile-container">


        <!-- Back Link -->

        <a href="<%= contextPath %>/profile"
           class="back-link">

            &larr; Back to My Profile

        </a>


        <!-- Page Heading -->

        <div class="page-heading">

            <span class="section-label">

                UPDATE YOUR ACCOUNT

            </span>

            <h1>Edit Profile</h1>

            <p>

                Keep your personal information up to date.

            </p>

        </div>


        <!-- Edit Profile Card -->

        <section class="edit-profile-card">


            <!-- Card Heading -->

            <div class="card-heading">

                <div class="profile-avatar"
                     aria-hidden="true">

                    <%= escapeHtml(initial) %>

                </div>

                <div class="heading-content">

                    <h2>Personal Information</h2>

                    <p>Update your registered account details.</p>

                </div>

            </div>


            <!-- Error Message -->

            <% if (!errorMessage.isEmpty()) { %>

                <div class="error-message" role="alert">

                    <%= escapeHtml(errorMessage) %>

                </div>

            <% } %>


            <!-- Edit Profile Form -->

            <form action="<%= contextPath %>/editProfile"
                  method="post"
                  class="edit-profile-form">


                <!-- Security Token -->

                <input type="hidden"
                       name="csrfToken"
                       value="<%= escapeHtml(csrfToken) %>">


                <!-- Full Name -->

                <div class="form-group">

                    <label for="name">

                        Full Name

                        <span class="required-mark">*</span>

                    </label>

                    <div class="input-wrapper">

                        <span class="input-icon"
                              aria-hidden="true">

                            &#128100;

                        </span>

                        <input type="text"
                               id="name"
                               name="name"
                               value="<%= escapeHtml(user.getName()) %>"
                               placeholder="Enter your full name"
                               autocomplete="name"
                               maxlength="100"
                               required>

                    </div>

                </div>


                <!-- Email Address -->

                <div class="form-group">

                    <label for="email">

                        Email Address

                        <span class="required-mark">*</span>

                    </label>

                    <div class="input-wrapper">

                        <span class="input-icon"
                              aria-hidden="true">

                            &#9993;

                        </span>

                        <input type="email"
                               id="email"
                               name="email"
                               value="<%= escapeHtml(user.getEmail()) %>"
                               placeholder="Enter your email address"
                               autocomplete="email"
                               maxlength="100"
                               required>

                    </div>

                </div>


                <!-- Phone Number -->

                <div class="form-group">

                    <label for="phone">

                        Phone Number

                        <span class="required-mark">*</span>

                    </label>

                    <div class="input-wrapper">

                        <span class="input-icon"
                              aria-hidden="true">

                            &#128222;

                        </span>

                        <input type="tel"
                               id="phone"
                               name="phone"
                               value="<%= escapeHtml(user.getPhone()) %>"
                               placeholder="Enter your mobile number"
                               autocomplete="tel-national"
                               inputmode="numeric"
                               pattern="[6-9][0-9]{9}"
                               maxlength="10"
                               title="Enter a valid 10-digit Indian mobile number"
                               aria-describedby="phoneHelp"
                               required>

                    </div>

                    <small id="phoneHelp">

                        Enter a valid 10-digit mobile number.

                    </small>

                </div>


                <!-- Information Message -->

                <div class="info-message">

                    <span class="info-icon"
                          aria-hidden="true">

                        &#128274;

                    </span>

                    <div>

                        <strong>Account Information</strong>

                        <p>

                            If you change your email address,
                            use your updated email for future logins.

                        </p>

                    </div>

                </div>


                <!-- Action Buttons -->

                <div class="form-actions">

                    <a href="<%= contextPath %>/profile"
                       class="cancel-btn">

                        Cancel

                    </a>

                    <button type="submit"
                            class="save-btn">

                        &#10003; Save Changes

                    </button>

                </div>

            </form>

        </section>


        <!-- Required Field Information -->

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

</body>

</html>