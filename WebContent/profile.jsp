<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="model.User" %>
<%@ page import="java.text.SimpleDateFormat" %>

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

    // Get user information from servlet

    User user = (User) request.getAttribute("user");

    if (user == null) {

        response.sendRedirect(contextPath + "/profile");
        return;
    }

    // Format account creation date

    SimpleDateFormat sdf =
        new SimpleDateFormat("dd MMMM yyyy");

    String memberSince = user.getCreatedAt() != null
        ? sdf.format(user.getCreatedAt())
        : "Not available";

    // Get first letter of customer name

    String initial = "U";

    if (user.getName() != null &&
        !user.getName().trim().isEmpty()) {

        initial = user.getName()
                      .trim()
                      .substring(0, 1)
                      .toUpperCase();
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>FoodHub | My Profile</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/profile.css?v=1">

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

    <main class="profile-container">
<% if ("true".equals(request.getParameter("updated"))) { %>

    <div class="success-message" role="status">

        Your profile has been updated successfully!

    </div>

<% } %>
        <div class="page-heading">

            <h1>My Profile</h1>

            <p>
                Manage your personal information
                and account settings.
            </p>

        </div>


        <!-- Profile Header -->

        <div class="profile-header">

            <div class="profile-avatar">

                <%= escapeHtml(initial) %>

            </div>

            <h2>

                <%= escapeHtml(user.getName()) %>

            </h2>

            <p>FoodHub Member</p>

            <span class="member-badge">

                <%= escapeHtml(user.getRole()) %>

            </span>

        </div>


        <!-- Profile Layout -->

        <div class="profile-layout">


            <!-- Personal Information -->

            <section class="profile-card">

                <h2>Personal Information</h2>

                <div class="info-row">

                    <div class="info-icon">👤</div>

                    <div class="info-content">

                        <span>Full Name</span>

                        <strong>

                            <%= escapeHtml(user.getName()) %>

                        </strong>

                    </div>

                </div>


                <div class="info-row">

                    <div class="info-icon">✉</div>

                    <div class="info-content">

                        <span>Email Address</span>

                        <strong>

                            <%= escapeHtml(user.getEmail()) %>

                        </strong>

                    </div>

                </div>


                <div class="info-row">

                    <div class="info-icon">📞</div>

                    <div class="info-content">

                        <span>Phone Number</span>

                        <strong>

                            <%= user.getPhone() != null &&
                                !user.getPhone().trim().isEmpty()
                                ? escapeHtml(user.getPhone())
                                : "Not provided" %>

                        </strong>

                    </div>

                </div>


                <div class="info-row">

                    <div class="info-icon">📅</div>

                    <div class="info-content">

                        <span>Member Since</span>

                        <strong>

                            <%= memberSince %>

                        </strong>

                    </div>

                </div>


               <a href="<%= contextPath %>/editProfile"
   class="edit-profile-btn">

    Edit Profile

</a>

            </section>


            <!-- Account Settings -->

            <section class="profile-card">

                <h2>Account Settings</h2>


                <!-- Change Password -->

                <button type="button"
                        class="setting-item"
                        disabled>

                    <div class="setting-icon">🔒</div>

                    <div class="setting-content">

                        <h3>Change Password</h3>

                        <p>Keep your account secure</p>

                    </div>

                    <span class="arrow">&rsaquo;</span>

                </button>


                <!-- My Orders -->

                <a href="<%= contextPath %>/myOrders"
                   class="setting-item">

                    <div class="setting-icon">📦</div>

                    <div class="setting-content">

                        <h3>My Orders</h3>

                        <p>View your order history</p>

                    </div>

                    <span class="arrow">&rsaquo;</span>

                </a>


                <!-- Shopping Cart -->

                <a href="<%= contextPath %>/cart"
                   class="setting-item">

                    <div class="setting-icon">🛒</div>

                    <div class="setting-content">

                        <h3>My Cart</h3>

                        <p>View your selected food items</p>

                    </div>

                    <span class="arrow">&rsaquo;</span>

                </a>


                <!-- Continue Shopping -->

                <a href="<%= contextPath %>/restaurants"
                   class="setting-item">

                    <div class="setting-icon">🍴</div>

                    <div class="setting-content">

                        <h3>Explore Restaurants</h3>

                        <p>Discover your favourite food</p>

                    </div>

                    <span class="arrow">&rsaquo;</span>

                </a>

            </section>

        </div>

    </main>


    <!-- Footer -->

    <footer>

        <p>&copy; 2026 FoodHub. All rights reserved.</p>

    </footer>

</body>

</html>