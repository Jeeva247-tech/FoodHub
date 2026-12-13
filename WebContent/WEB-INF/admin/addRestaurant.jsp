<%@ page contentType="text/html;charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="model.Restaurant" %>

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

    // Check Login

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    // Check Admin Role

    if (!"SUPER_ADMIN".equals(
            session.getAttribute("userRole"))) {

        response.sendError(403);
        return;
    }

    // Get CSRF Token

    String csrfToken =
            (String) session.getAttribute("csrfToken");

    if (csrfToken == null) {

        response.sendError(403, "Invalid session");
        return;
    }

    // Get Restaurant Object

    Restaurant restaurant =
            (Restaurant) request.getAttribute("restaurant");

    if (restaurant == null) {

        restaurant = new Restaurant();
    }

    // Get Error Message

    String error =
            (String) request.getAttribute("error");
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Add Restaurant | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/admin.css?v=1">

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/restaurantForm.css?v=1">

</head>

<body>

<div class="admin-layout">

    <!-- SIDEBAR -->

    <%@ include file="/WEB-INF/admin/includes/sidebar.jsp" %>

    <div class="admin-main">

        <!-- HEADER -->

        <%@ include file="/WEB-INF/admin/includes/header.jsp" %>

        <main class="admin-content">

            <!-- BACK LINK -->

            <a href="<%= contextPath %>/admin/restaurants"
               class="back-link">

                &larr; Back to Restaurants

            </a>

            <!-- PAGE HEADING -->

            <div class="form-page-heading">

                <span class="page-label">
                    RESTAURANT MANAGEMENT
                </span>

                <h1>Add Restaurant</h1>

                <p>
                    Register a new restaurant on the FoodHub platform.
                </p>

            </div>

            <!-- ERROR MESSAGE -->

            <% if (error != null) { %>

                <div class="form-error" role="alert">

                    <%= escapeHtml(error) %>

                </div>

            <% } %>

            <!-- RESTAURANT FORM -->

            <section class="restaurant-form-card">

                <div class="form-card-header">

                    <div class="form-header-icon">
                        &#127860;
                    </div>

                    <div>

                        <h2>Restaurant Information</h2>

                        <p>
                            Enter the details of the new restaurant.
                        </p>

                    </div>

                </div>

                <form action="<%= contextPath %>/admin/addRestaurant"
                      method="post"
                      class="restaurant-form">

                    <!-- SECURITY TOKEN -->

                    <input type="hidden"
                           name="csrfToken"
                           value="<%= escapeHtml(csrfToken) %>">

                    <!-- RESTAURANT NAME -->

                    <div class="form-group">

                        <label for="restaurantName">

                            Restaurant Name
                            <span class="required">*</span>

                        </label>

                        <input type="text"
                               id="restaurantName"
                               name="restaurantName"
                               placeholder="Enter restaurant name"
                               maxlength="100"
                               value="<%= escapeHtml(
                                   restaurant.getRestaurantName()) %>"
                               required>

                    </div>

                    <!-- DESCRIPTION -->

                    <div class="form-group">

                        <label for="description">

                            Description
                            <span class="required">*</span>

                        </label>

                        <textarea id="description"
                                  name="description"
                                  rows="4"
                                  maxlength="1000"
                                  placeholder="Describe the restaurant..."
                                  required><%= escapeHtml(
                                      restaurant.getDescription()) %></textarea>

                        <span class="field-hint">
                            Maximum 1000 characters.
                        </span>

                    </div>

                    <!-- ADDRESS -->

                    <div class="form-group">

                        <label for="address">

                            Restaurant Address
                            <span class="required">*</span>

                        </label>

                        <textarea id="address"
                                  name="address"
                                  rows="3"
                                  maxlength="255"
                                  placeholder="Enter complete address"
                                  required><%= escapeHtml(
                                      restaurant.getAddress()) %></textarea>

                    </div>

                    <!-- CONTACT INFORMATION -->

                    <div class="form-section-title">

                        <h3>Contact Information</h3>

                        <p>Enter restaurant contact details.</p>

                    </div>

                    <div class="form-row">

                        <!-- PHONE NUMBER -->

                        <div class="form-group">

                            <label for="phone">

                                Phone Number
                                <span class="required">*</span>

                            </label>

                            <input type="tel"
                                   id="phone"
                                   name="phone"
                                   placeholder="Enter 10-digit number"
                                   pattern="[0-9]{10}"
                                   maxlength="10"
                                   inputmode="numeric"
                                   value="<%= escapeHtml(
                                       restaurant.getPhone()) %>"
                                   required>

                        </div>

                        <!-- EMAIL -->

                        <div class="form-group">

                            <label for="email">

                                Email Address
                                <span class="required">*</span>

                            </label>

                            <input type="email"
                                   id="email"
                                   name="email"
                                   placeholder="restaurant@example.com"
                                   maxlength="100"
                                   value="<%= escapeHtml(
                                       restaurant.getEmail()) %>"
                                   required>

                        </div>

                    </div>

                    <!-- RESTAURANT IMAGE -->

                    <div class="form-section-title">

                        <h3>Restaurant Image</h3>

                        <p>Choose an existing restaurant image.</p>

                    </div>

                    <div class="form-group">

                        <label for="image">
                            Image Filename
                        </label>

                        <input type="text"
                               id="image"
                               name="image"
                               maxlength="255"
                               placeholder="Example: restaurant.jpg"
                               value="<%= escapeHtml(
                                   restaurant.getImage()) %>">

                        <span class="field-hint">

                            Enter an existing filename from the
                            WebContent/images folder.

                            Leave empty to use default.jpg.

                        </span>

                    </div>

                    <!-- DEFAULT STATUS -->

                    <div class="status-info">

                        <div>

                            <h4>Restaurant Status</h4>

                            <p>
                                New restaurants are active by default.
                            </p>

                        </div>

                        <span class="active-status">
                            &#9679; Active
                        </span>

                    </div>

                    <!-- FORM BUTTONS -->

                    <div class="form-actions">

                        <a href="<%= contextPath %>/admin/restaurants"
                           class="cancel-btn">

                            Cancel

                        </a>

                        <button type="submit"
                                class="save-btn">

                            + Add Restaurant

                        </button>

                    </div>

                </form>

            </section>

        </main>

        <!-- FOOTER -->

        <%@ include file="/WEB-INF/admin/includes/footer.jsp" %>

    </div>

</div>

</body>
</html>