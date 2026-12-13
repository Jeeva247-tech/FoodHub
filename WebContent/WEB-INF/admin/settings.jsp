<%@ page contentType="text/html;charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="model.User" %>
<%@ page import="java.util.Locale" %>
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

    private String displayValue(String value) {

        if (value == null || value.trim().isEmpty()) {
            return "Not available";
        }

        return escapeHtml(value);
    }
%>

<%
    String contextPath = request.getContextPath();

    response.setHeader("Cache-Control", "no-store");


    // Check admin login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");

        return;
    }


    // Check Super Admin role

    if (!"SUPER_ADMIN".equals(
            session.getAttribute("userRole"))) {

        response.sendError(403);

        return;
    }


    // Retrieve admin details

    User admin = (User) request.getAttribute("admin");

    if (admin == null) {

        response.sendError(500,
            "Admin information is unavailable");

        return;
    }


    // Admin name

    String adminDisplayName = admin.getName();

    if (adminDisplayName == null ||
        adminDisplayName.trim().isEmpty()) {

        adminDisplayName = "Admin";
    }

    String adminInitial =
        adminDisplayName.trim()
                        .substring(0, 1)
                        .toUpperCase(Locale.ROOT);


    // Format joining date

    SimpleDateFormat dateFormat =
        new SimpleDateFormat("dd MMM yyyy");

    String joinedDate = admin.getCreatedAt() != null

        ? dateFormat.format(admin.getCreatedAt())

        : "Not available";


    // CSRF token

    String settingsCsrfToken =
        (String) session.getAttribute("csrfToken");

    boolean tokenAvailable =
        settingsCsrfToken != null &&
        !settingsCsrfToken.isEmpty();


    // Profile messages

    String profileSuccess =
        (String) session.getAttribute("adminProfileSuccess");

    String profileFailure =
        (String) session.getAttribute("adminProfileFailure");


    // Password messages

    String passwordSuccess =
        (String) session.getAttribute("adminPasswordSuccess");

    String passwordFailure =
        (String) session.getAttribute("adminPasswordFailure");


    // Remove flash messages

    session.removeAttribute("adminProfileSuccess");
    session.removeAttribute("adminProfileFailure");

    session.removeAttribute("adminPasswordSuccess");
    session.removeAttribute("adminPasswordFailure");
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Settings | FoodHub Admin</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/admin.css?v=1">

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/settings.css?v=1">

</head>

<body>

<div class="admin-layout">


    <!-- Sidebar -->

    <%@ include file="/WEB-INF/admin/includes/sidebar.jsp" %>


    <div class="admin-main">


        <!-- Header -->

        <%@ include file="/WEB-INF/admin/includes/header.jsp" %>


        <main class="admin-content">


            <!-- Page Heading -->

            <div class="settings-page-heading">

                <span class="settings-page-label">

                    ACCOUNT MANAGEMENT

                </span>

                <h1>Settings</h1>

                <p>

                    Manage your admin profile and account security.

                </p>

            </div>


            <!-- Security Token Warning -->

            <% if (!tokenAvailable) { %>

                <div class="settings-alert failure"
                     role="alert">

                    Security token is unavailable.
                    Please log in again.

                </div>

            <% } %>


            <!-- Admin Profile Card -->

            <section class="settings-profile-card">


                <div class="settings-profile-cover"></div>


                <div class="settings-profile-content">


                    <div class="settings-profile-main">


                        <!-- Profile Avatar -->

                        <div class="settings-admin-avatar">

                            <%= escapeHtml(adminInitial) %>

                        </div>


                        <!-- Admin Name -->

                        <div class="settings-admin-info">

                            <h2>

                                <%= escapeHtml(adminDisplayName) %>

                            </h2>

                            <p>

                                <%= displayValue(admin.getEmail()) %>

                            </p>

                            <span class="settings-role-badge">

                                Super Admin

                            </span>

                        </div>

                    </div>


                    <!-- Account Information -->

                    <div class="settings-account-grid">


                        <div class="settings-account-field">

                            <span>Account ID</span>

                            <strong>

                                #<%= admin.getUserId() %>

                            </strong>

                        </div>


                        <div class="settings-account-field">

                            <span>Account Role</span>

                            <strong>Super Admin</strong>

                        </div>


                        <div class="settings-account-field">

                            <span>Phone Number</span>

                            <strong>

                                <%= displayValue(admin.getPhone()) %>

                            </strong>

                        </div>


                        <div class="settings-account-field">

                            <span>Member Since</span>

                            <strong>

                                <%= escapeHtml(joinedDate) %>

                            </strong>

                        </div>

                    </div>

                </div>

            </section>


            <!-- Settings Grid -->

            <div class="settings-grid">


                <!-- Edit Profile Section -->

                <section class="settings-card"
                         id="edit-profile">


                    <div class="settings-card-header">

                        <div class="settings-card-icon">

                            &#128100;

                        </div>

                        <div>

                            <h2>Edit Profile</h2>

                            <p>Update your personal information</p>

                        </div>

                    </div>


                    <!-- Profile Success Message -->

                    <% if (profileSuccess != null) { %>

                        <div class="settings-alert success"
                             role="status">

                            <%= escapeHtml(profileSuccess) %>

                        </div>

                    <% } %>


                    <!-- Profile Failure Message -->

                    <% if (profileFailure != null) { %>

                        <div class="settings-alert failure"
                             role="alert">

                            <%= escapeHtml(profileFailure) %>

                        </div>

                    <% } %>


                    <!-- Edit Profile Form -->

                    <form action="<%= contextPath %>/admin/updateProfile"
                          method="post"
                          class="settings-form">


                        <input type="hidden"
                               name="csrfToken"
                               value="<%= escapeHtml(settingsCsrfToken) %>">


                        <!-- Full Name -->

                        <div class="settings-form-group">

                            <label for="adminName">

                                Full Name

                            </label>

                            <input type="text"
                                   id="adminName"
                                   name="name"
                                   value="<%= escapeHtml(admin.getName()) %>"
                                   placeholder="Enter your full name"
                                   maxlength="100"
                                   autocomplete="name"
                                   required>

                        </div>


                        <!-- Email Address -->

                        <div class="settings-form-group">

                            <label for="adminEmail">

                                Email Address

                            </label>

                            <input type="email"
                                   id="adminEmail"
                                   name="email"
                                   value="<%= escapeHtml(admin.getEmail()) %>"
                                   placeholder="Enter your email"
                                   maxlength="100"
                                   autocomplete="email"
                                   required>

                        </div>


                        <!-- Phone Number -->

                        <div class="settings-form-group">

                            <label for="adminPhone">

                                Phone Number

                            </label>

                            <input type="tel"
                                   id="adminPhone"
                                   name="phone"
                                   value="<%= escapeHtml(admin.getPhone()) %>"
                                   placeholder="Enter phone number"
                                   pattern="[0-9]{10}"
                                   maxlength="10"
                                   inputmode="numeric"
                                   autocomplete="tel"
                                   required>

                            <small>

                                Enter a valid 10-digit mobile number.

                            </small>

                        </div>


                        <!-- Current Password for Profile Update -->

                        <div class="settings-form-group">

                            <label for="profileCurrentPassword">

                                Current Password

                            </label>

                            <input type="password"
                                   id="profileCurrentPassword"
                                   name="currentPassword"
                                   placeholder="Confirm your current password"
                                   autocomplete="current-password"
                                   required>

                            <small>

                                Confirm your identity before
                                updating account information.

                            </small>

                        </div>


                        <!-- Account Role -->

                        <div class="settings-form-group">

                            <label for="adminRole">

                                Account Role

                            </label>

                            <input type="text"
                                   id="adminRole"
                                   value="Super Admin"
                                   readonly>

                            <small>

                                Account role cannot be changed here.

                            </small>

                        </div>


                        <!-- Save Button -->

                        <div class="settings-form-actions">

                            <button type="submit"
        class="settings-save-btn"
        <%= tokenAvailable ? "" : "disabled" %>>

    Save Changes

</button>

                        </div>


                        <p class="settings-form-note">

                          Enter your current password to save
    changes to your profile.

                        </p>

                    </form>

                </section>


                <!-- Change Password Section -->

                <section class="settings-card"
                         id="change-password">


                    <div class="settings-card-header">

                        <div class="settings-card-icon">

                            &#128274;

                        </div>

                        <div>

                            <h2>Change Password</h2>

                            <p>Keep your admin account secure</p>

                        </div>

                    </div>


                    <!-- Password Success Message -->

                    <% if (passwordSuccess != null) { %>

                        <div class="settings-alert success"
                             role="status">

                            <%= escapeHtml(passwordSuccess) %>

                        </div>

                    <% } %>


                    <!-- Password Failure Message -->

                    <% if (passwordFailure != null) { %>

                        <div class="settings-alert failure"
                             role="alert">

                            <%= escapeHtml(passwordFailure) %>

                        </div>

                    <% } %>


                    <!-- Change Password Form -->

                    <form action="<%= contextPath %>/admin/changePassword"
                          method="post"
                          class="settings-form">


                        <input type="hidden"
                               name="csrfToken"
                               value="<%= escapeHtml(settingsCsrfToken) %>">


                        <!-- Current Password -->

                        <div class="settings-form-group">

                            <label for="currentPassword">

                                Current Password

                            </label>

                            <input type="password"
                                   id="currentPassword"
                                   name="oldPassword"
                                   placeholder="Enter current password"
                                   autocomplete="current-password"
                                   required>

                        </div>


                        <!-- New Password -->

                        <div class="settings-form-group">

                            <label for="newPassword">

                                New Password

                            </label>

                            <input type="password"
                                   id="newPassword"
                                   name="newPassword"
                                   placeholder="Enter new password"
                                   minlength="12"
                                   maxlength="72"
                                   autocomplete="new-password"
                                   required>

                        </div>


                        <!-- Confirm Password -->

                        <div class="settings-form-group">

                            <label for="confirmPassword">

                                Confirm New Password

                            </label>

                            <input type="password"
                                   id="confirmPassword"
                                   name="confirmPassword"
                                   placeholder="Confirm new password"
                                   minlength="12"
                                   maxlength="72"
                                   autocomplete="new-password"
                                   required>

                        </div>


                        <!-- Password Requirements -->

                        <div class="settings-password-rules">

                            <h4>Password Requirements</h4>

                            <ul>

                                <li>
                                    Minimum 12 characters
                                </li>

                                <li>
                                    Maximum 72 UTF-8 bytes
                                </li>

                                <li>
                                    Must be different from
                                    your current password
                                </li>

                                <li>
                                    New password and confirmation
                                    must match
                                </li>

                            </ul>

                        </div>


                        <!-- Change Password Button -->

                        <div class="settings-form-actions">

                           <button type="submit"
        class="settings-save-btn"
        <%= tokenAvailable ? "" : "disabled" %>>

    Change Password

</button>

                        </div>


                        <p class="settings-form-note">

                             After changing your password,
    you must log in again using your new password

                        </p>

                    </form>

                </section>

            </div>


            <!-- Security Information -->

            <section class="settings-security-card">

                <div class="settings-security-icon">

                    &#128737;

                </div>

                <div>

                    <h3>Account Security</h3>

                    <p>

                        Keep your login credentials private.
                        Use a strong password and always log out
                        when using a shared computer.

                    </p>

                </div>

            </section>

        </main>


        <!-- Footer -->

        <%@ include file="/WEB-INF/admin/includes/footer.jsp" %>

    </div>

</div>

</body>

</html>