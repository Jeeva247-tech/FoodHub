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

    // CHECK LOGIN

    if (session.getAttribute("userId") == null) {

        response.sendRedirect(contextPath + "/login.jsp");
        return;
    }

    // CHECK ADMIN ROLE

    if (!"SUPER_ADMIN".equals(
            session.getAttribute("userRole"))) {

        response.sendError(403);
        return;
    }

    // GET CSRF TOKEN

    String csrfToken =
            (String) session.getAttribute("csrfToken");

    if (csrfToken == null) {

        response.sendError(403, "Invalid session");
        return;
    }

    // GET EXISTING RESTAURANT

    Restaurant restaurant =
            (Restaurant) request.getAttribute("restaurant");

    if (restaurant == null) {

        response.sendRedirect(
                contextPath + "/admin/restaurants");

        return;
    }

    // GET ERROR MESSAGE

    String error =
            (String) request.getAttribute("error");

    // GET RESTAURANT STATUS

    boolean active = restaurant.isActive();

    String statusText = active ? "Active" : "Inactive";

    String statusClass = active
            ? "active-status"
            : "inactive-status";

    // VALIDATE IMAGE

    String image = restaurant.getImage();

    if (image == null ||
        !image.matches(
            "[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)")) {

        image = "default.jpg";
    }

    if (application.getResource("/images/" + image) == null) {

        image = "default.jpg";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Edit Restaurant | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/admin.css?v=1">

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/restaurantForm.css?v=2">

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

                <h1>Edit Restaurant</h1>

                <p>
                    Update existing restaurant information.
                </p>

            </div>

            <!-- ERROR MESSAGE -->

            <% if (error != null) { %>

                <div class="form-error" role="alert">

                    <%= escapeHtml(error) %>

                </div>

            <% } %>

            <!-- EDIT RESTAURANT CARD -->

            <section class="restaurant-form-card">

                <div class="form-card-header">

                    <img src="<%= contextPath %>/images/<%= escapeHtml(image) %>"
                         class="edit-restaurant-image"
                         alt="Restaurant image">

                    <div class="edit-restaurant-heading">

                        <h2>
                            <%= escapeHtml(
                                restaurant.getRestaurantName()) %>
                        </h2>

                        <p>
                            Restaurant ID:
                            #<%= restaurant.getRestaurantId() %>
                        </p>

                    </div>

                    <span class="<%= statusClass %>">

                        &#9679; <%= statusText %>

                    </span>

                </div>

                <!-- EDIT FORM -->

                <form action="<%= contextPath %>/admin/editRestaurant"
                      method="post"
                      class="restaurant-form">

                    <!-- CSRF TOKEN -->

                    <input type="hidden"
                           name="csrfToken"
                           value="<%= escapeHtml(csrfToken) %>">

                    <!-- RESTAURANT ID -->

                    <input type="hidden"
                           name="restaurantId"
                           value="<%= restaurant.getRestaurantId() %>">

                    <!-- RESTAURANT NAME -->

                    <div class="form-group">

                        <label for="restaurantName">

                            Restaurant Name
                            <span class="required">*</span>

                        </label>

                        <input type="text"
                               id="restaurantName"
                               name="restaurantName"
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
                                  required><%= escapeHtml(
                                      restaurant.getAddress()) %></textarea>

                    </div>

                    <!-- CONTACT INFORMATION -->

                    <div class="form-section-title">

                        <h3>Contact Information</h3>

                        <p>Update restaurant contact details.</p>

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
                                   maxlength="100"
                                   value="<%= escapeHtml(
                                       restaurant.getEmail()) %>"
                                   required>

                        </div>

                    </div>

                    <!-- RESTAURANT IMAGE -->

                    <div class="form-section-title">

                        <h3>Restaurant Image</h3>

                        <p>
                            Update the existing restaurant image.
                        </p>

                    </div>

                    <div class="current-image-container">

                        <img src="<%= contextPath %>/images/<%= escapeHtml(image) %>"
                             alt="Current restaurant image"
                             class="current-restaurant-image">

                        <div>

                            <h4>Current Image</h4>

                            <p>
                                <%= escapeHtml(image) %>
                            </p>

                        </div>

                    </div>

                    <div class="form-group">

                        <label for="image">
                            Image Filename
                        </label>

                        <input type="text"
                               id="image"
                               name="image"
                               maxlength="255"
                               value="<%= escapeHtml(
                                   restaurant.getImage()) %>">

                        <span class="field-hint">

                            Enter an existing image filename from
                            the WebContent/images folder.

                            Leave empty to keep the existing image.

                        </span>

                    </div>

                    <!-- RESTAURANT STATUS -->

                    <div class="status-info <%= active ? "" : "inactive-info" %>">

                        <div>

                            <h4>Restaurant Status</h4>

                            <p>
                                Editing restaurant details will
                                not change its current status.
                            </p>

                        </div>

                        <span class="<%= statusClass %>">

                            &#9679; <%= statusText %>

                        </span>

                    </div>

                    <!-- FORM ACTIONS -->

                    <div class="form-actions">

                        <a href="<%= contextPath %>/admin/restaurants"
                           class="cancel-btn">

                            Cancel

                        </a>

                        <button type="submit"
                                class="save-btn">

                            Save Changes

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