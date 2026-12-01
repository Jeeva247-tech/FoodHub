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

        errorMessage = "Please enter a valid 10-digit mobile number.";

    } else if ("emailExists".equals(error)) {

        errorMessage = "This email address is already registered.";

    } else if ("updateFailed".equals(error)) {

        errorMessage = "Unable to update profile. Please try again.";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>FoodHub | Edit Profile</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/editProfile.css?v=1">

</head>

<body>

    <!-- Navigation Bar -->

    <header class="navbar">

        <a href="<%= contextPath %>/restaurants"
           class="logo">

            FoodHub

        </a>

        <nav>

            <a href="<%= contextPath %>/restaurants">
                Home
            </a>

            <a href="<%= contextPath %>/myOrders">
                My Orders
            </a>

            <a href="<%= contextPath %>/cart">
                Cart
            </a>

            <a href="<%= contextPath %>/profile"
               class="active-link">

                Profile

            </a>

        </nav>

    </header>


    <!-- Main Container -->

    <main class="edit-profile-container">

        <a href="<%= contextPath %>/profile"
           class="back-link">

            &larr; Back to My Profile

        </a>


        <!-- Edit Profile Card -->

        <div class="edit-profile-card">

            <div class="page-heading">

                <div class="profile-icon">👤</div>

                <h1>Edit Profile</h1>

                <p>Update your personal information.</p>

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

                    <label for="name">Full Name</label>

                    <input type="text"
                           id="name"
                           name="name"
                           value="<%= escapeHtml(user.getName()) %>"
                           placeholder="Enter your full name"
                           autocomplete="name"
                           maxlength="100"
                           required>

                </div>


                <!-- Email Address -->

                <div class="form-group">

                    <label for="email">Email Address</label>

                    <input type="email"
                           id="email"
                           name="email"
                           value="<%= escapeHtml(user.getEmail()) %>"
                           placeholder="Enter your email address"
                           autocomplete="email"
                           maxlength="100"
                           required>

                </div>


                <!-- Phone Number -->

                <div class="form-group">

                    <label for="phone">Phone Number</label>

                    <input type="tel"
                           id="phone"
                           name="phone"
                           value="<%= escapeHtml(user.getPhone()) %>"
                           placeholder="Enter your mobile number"
                           autocomplete="tel"
                           inputmode="numeric"
                           pattern="[6-9][0-9]{9}"
                           maxlength="10"
                           title="Enter a valid 10-digit Indian mobile number"
                           required>

                    <small>

                        Enter a valid 10-digit mobile number.

                    </small>

                </div>


                <!-- Information Message -->

                <div class="info-message">

                    If you change your email address,
                    use your updated email for future logins.

                </div>


                <!-- Action Buttons -->

                <div class="form-actions">

                    <a href="<%= contextPath %>/profile"
                       class="cancel-btn">

                        Cancel

                    </a>

                    <button type="submit"
                            class="save-btn">

                        Save Changes

                    </button>

                </div>

            </form>

        </div>

    </main>


    <!-- Footer -->

    <footer>

        <p>&copy; 2026 FoodHub. All rights reserved.</p>

    </footer>

</body>

</html>