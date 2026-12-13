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

    // Prevent caching

    response.setHeader("Cache-Control", "no-store");


    // Check customer login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }


    // Receive user information from ProfileServlet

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


    // Mask customer phone number

    String phone = user.getPhone();

    String maskedPhone = "Not provided";

    if (phone != null && !phone.trim().isEmpty()) {

        phone = phone.trim();

        if (phone.matches("[0-9]{10}")) {

            maskedPhone = phone.substring(0, 2)
                        + "XXXXXX"
                        + phone.substring(8);

        } else {

            maskedPhone = "Hidden for privacy";
        }
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>My Profile | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/profile.css?v=2">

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
               class="active-link"
               aria-current="page">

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

    <main class="profile-container">


        <!-- Back Link -->

        <a href="<%= contextPath %>/restaurants"
           class="back-link">

            &larr; Back to Home

        </a>


        <!-- Compact Page Heading -->

        <div class="page-heading">

            <span class="section-label">

                MANAGE YOUR ACCOUNT

            </span>

            <h1>My Profile</h1>

            <p>

                Manage your personal information
                and account settings.

            </p>

        </div>


        <!-- Profile Update Success Message -->

        <% if ("true".equals(
                request.getParameter("updated"))) { %>

            <div class="success-message" role="status">

                &#10003; Your profile has been updated
                successfully!

            </div>

        <% } %>


        <!-- Profile Header -->

        <section class="profile-header">

            <div class="profile-identity">


                <!-- Profile Avatar -->

                <div class="profile-avatar"
                     aria-hidden="true">

                    <%= escapeHtml(initial) %>

                </div>


                <!-- Customer Information -->

                <div class="profile-summary">

                    <h2>

                        <%= escapeHtml(user.getName()) %>

                    </h2>

                    <p>FoodHub Member</p>

                    <span class="member-badge">

                        <%= escapeHtml(user.getRole()) %>

                    </span>

                </div>

            </div>


            <!-- Edit Profile Button -->

            <a href="<%= contextPath %>/editProfile"
               class="edit-profile-btn">

                &#9998; Edit Profile

            </a>

        </section>


        <!-- Profile Layout -->

        <div class="profile-layout">


            <!-- Personal Information -->

            <section class="profile-card">

                <div class="card-heading">

                    <div class="card-icon"
                         aria-hidden="true">

                        &#128100;

                    </div>

                    <div>

                        <h2>Personal Information</h2>

                        <p>Your registered account details</p>

                    </div>

                </div>


                <!-- Full Name -->

                <div class="info-row">

                    <div class="info-icon"
                         aria-hidden="true">

                        &#128100;

                    </div>

                    <div class="info-content">

                        <span>Full Name</span>

                        <strong>

                            <%= escapeHtml(user.getName()) %>

                        </strong>

                    </div>

                </div>


                <!-- Email Address -->

                <div class="info-row">

                    <div class="info-icon"
                         aria-hidden="true">

                        &#9993;

                    </div>

                    <div class="info-content">

                        <span>Email Address</span>

                        <strong>

                            <%= escapeHtml(user.getEmail()) %>

                        </strong>

                    </div>

                </div>


                <!-- Phone Number -->

                <div class="info-row">

                    <div class="info-icon"
                         aria-hidden="true">

                        &#128222;

                    </div>

                    <div class="info-content">

                        <span>Phone Number</span>

                        <strong>

                            <%= escapeHtml(maskedPhone) %>

                        </strong>

                    </div>

                </div>


                <!-- Account Creation Date -->

                <div class="info-row">

                    <div class="info-icon"
                         aria-hidden="true">

                        &#128197;

                    </div>

                    <div class="info-content">

                        <span>Member Since</span>

                        <strong>

                            <%= memberSince %>

                        </strong>

                    </div>

                </div>


                <!-- Privacy Information -->

                <div class="privacy-note">

                    <span aria-hidden="true">&#128274;</span>

                    <p>

                        Your phone number is partially hidden
                        for privacy. You can view or update it
                        in Edit Profile.

                    </p>

                </div>

            </section>


            <!-- Account Settings -->

            <section class="profile-card">

                <div class="card-heading">

                    <div class="card-icon"
                         aria-hidden="true">

                        &#9881;

                    </div>

                    <div>

                        <h2>Account Settings</h2>

                        <p>Manage your FoodHub account</p>

                    </div>

                </div>


                <!-- Change Password -->

                <a href="<%= contextPath %>/changePassword"
                   class="setting-item">

                    <div class="setting-icon"
                         aria-hidden="true">

                        &#128274;

                    </div>

                    <div class="setting-content">

                        <h3>Change Password</h3>

                        <p>Keep your account secure</p>

                    </div>

                    <span class="arrow"
                          aria-hidden="true">

                        &rsaquo;

                    </span>

                </a>


                <!-- My Orders -->

                <a href="<%= contextPath %>/myOrders"
                   class="setting-item">

                    <div class="setting-icon"
                         aria-hidden="true">

                        &#128230;

                    </div>

                    <div class="setting-content">

                        <h3>My Orders</h3>

                        <p>View your order history</p>

                    </div>

                    <span class="arrow"
                          aria-hidden="true">

                        &rsaquo;

                    </span>

                </a>


                <!-- My Carts -->

                <a href="<%= contextPath %>/cart"
                   class="setting-item">

                    <div class="setting-icon"
                         aria-hidden="true">

                        &#128722;

                    </div>

                    <div class="setting-content">

                        <h3>My Carts</h3>

                        <p>View your selected food items</p>

                    </div>

                    <span class="arrow"
                          aria-hidden="true">

                        &rsaquo;

                    </span>

                </a>


                <!-- Explore Restaurants -->

                <a href="<%= contextPath %>/restaurants"
                   class="setting-item">

                    <div class="setting-icon"
                         aria-hidden="true">

                        &#127860;

                    </div>

                    <div class="setting-content">

                        <h3>Explore Restaurants</h3>

                        <p>Discover your favourite food</p>

                    </div>

                    <span class="arrow"
                          aria-hidden="true">

                        &rsaquo;

                    </span>

                </a>

            </section>

        </div>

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