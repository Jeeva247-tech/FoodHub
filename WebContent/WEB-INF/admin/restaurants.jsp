<%@ page contentType="text/html;charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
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

    // GET ADMIN NAME

    String adminName =
            (String) request.getAttribute("adminName");

    if (adminName == null || adminName.trim().isEmpty()) {
        adminName = "Admin";
    }

    // GET SUCCESS AND FAILURE MESSAGES

    String restaurantSuccess =
            (String) session.getAttribute("restaurantSuccess");

    String restaurantFailure =
            (String) session.getAttribute("restaurantFailure");

    // REMOVE SESSION MESSAGES

    session.removeAttribute("restaurantSuccess");
    session.removeAttribute("restaurantFailure");

    // ADD RESTAURANT SUCCESS MESSAGE

    if (restaurantSuccess == null &&
        "true".equals(request.getParameter("added"))) {

        restaurantSuccess =
                "Restaurant added successfully.";
    }

    // EDIT RESTAURANT SUCCESS MESSAGE

    if (restaurantSuccess == null &&
        "true".equals(request.getParameter("updated"))) {

        restaurantSuccess =
                "Restaurant updated successfully.";
    }

    // GET RESTAURANT DATA

    List<Restaurant> restaurants =
            (List<Restaurant>)
            request.getAttribute("restaurants");

    Integer totalRestaurants =
            (Integer) request.getAttribute("totalRestaurants");

    Integer activeRestaurants =
            (Integer) request.getAttribute("activeRestaurants");

    Integer inactiveRestaurants =
            (Integer) request.getAttribute("inactiveRestaurants");

    Integer resultCount =
            (Integer) request.getAttribute("resultCount");

    String keyword =
            (String) request.getAttribute("keyword");

    String restaurantError =
            (String) request.getAttribute("restaurantError");

    if (keyword == null) {
        keyword = "";
    }

    boolean dataAvailable =
            restaurants != null &&
            totalRestaurants != null &&
            activeRestaurants != null &&
            inactiveRestaurants != null &&
            resultCount != null &&
            restaurantError == null;
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Restaurant Management | FoodHub</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/admin.css?v=1">

    <link rel="stylesheet"
          href="<%= contextPath %>/css/admin/restaurants.css?v=2">

</head>

<body>

<div class="admin-layout">

    <!-- SIDEBAR -->

    <%@ include file="/WEB-INF/admin/includes/sidebar.jsp" %>

    <div class="admin-main">

        <!-- HEADER -->

        <%@ include file="/WEB-INF/admin/includes/header.jsp" %>

        <main class="admin-content">

            <!-- PAGE HEADING -->

            <div class="restaurant-page-heading">

                <div>

                    <span class="page-label">
                        RESTAURANT MANAGEMENT
                    </span>

                    <h1>Restaurants</h1>

                    <p>
                        Manage all registered restaurants
                        on the FoodHub platform.
                    </p>

                </div>

                <a href="<%= contextPath %>/admin/addRestaurant"
                   class="add-restaurant-btn">

                    + Add Restaurant

                </a>

            </div>


            <!-- SUCCESS MESSAGE -->

            <% if (restaurantSuccess != null) { %>

                <div class="restaurant-success" role="status">

                    &#10003;

                    <%= escapeHtml(restaurantSuccess) %>

                </div>

            <% } %>


            <!-- FAILURE MESSAGE -->

            <% if (restaurantFailure != null) { %>

                <div class="restaurant-failure" role="alert">

                    <%= escapeHtml(restaurantFailure) %>

                </div>

            <% } %>


            <!-- CHECK RESTAURANT DATA -->

            <% if (!dataAvailable) { %>

                <div class="restaurant-error" role="alert">

                    <%= escapeHtml(
                        restaurantError != null
                        ? restaurantError
                        : "Restaurant data is unavailable."
                    ) %>

                    <a href="<%= contextPath %>/admin/restaurants">

                        Try Again

                    </a>

                </div>

            <% } else { %>


            <!-- STATISTICS CARDS -->

            <section class="restaurant-stats">

                <!-- TOTAL RESTAURANTS -->

                <div class="restaurant-stat-card">

                    <div class="restaurant-stat-icon total-icon">

                        &#127860;

                    </div>

                    <div>

                        <p>Total Restaurants</p>

                        <h2><%= totalRestaurants %></h2>

                        <span>Registered restaurants</span>

                    </div>

                </div>


                <!-- ACTIVE RESTAURANTS -->

                <div class="restaurant-stat-card">

                    <div class="restaurant-stat-icon active-icon">

                        &#10003;

                    </div>

                    <div>

                        <p>Active Restaurants</p>

                        <h2><%= activeRestaurants %></h2>

                        <span>Currently active</span>

                    </div>

                </div>


                <!-- INACTIVE RESTAURANTS -->

                <div class="restaurant-stat-card">

                    <div class="restaurant-stat-icon inactive-icon">

                        &#10005;

                    </div>

                    <div>

                        <p>Inactive Restaurants</p>

                        <h2><%= inactiveRestaurants %></h2>

                        <span>Currently deactivated</span>

                    </div>

                </div>

            </section>


            <!-- RESTAURANT LIST -->

            <section class="restaurant-list-section">

                <div class="restaurant-list-header">

                    <div>

                        <h2>All Restaurants</h2>

                        <p>

                            <%= resultCount %>
                            restaurant(s) found

                        </p>

                    </div>


                    <!-- BACKEND SEARCH -->

                    <form action="<%= contextPath %>/admin/restaurants"
                          method="get"
                          class="restaurant-search-form">

                        <input type="search"
                               name="keyword"
                               placeholder="Search restaurants..."
                               aria-label="Search restaurants"
                               maxlength="100"
                               value="<%= escapeHtml(keyword) %>">

                        <button type="submit"
                                class="search-btn">

                            Search

                        </button>

                        <% if (!keyword.isEmpty()) { %>

                            <a href="<%= contextPath %>/admin/restaurants"
                               class="clear-btn">

                                Clear

                            </a>

                        <% } %>

                    </form>

                </div>


                <!-- RESTAURANT TABLE -->

                <div class="restaurant-table-wrapper">

                    <table class="restaurant-table">

                        <thead>

                            <tr>

                                <th>ID</th>
                                <th>Restaurant</th>
                                <th>Contact Details</th>
                                <th>Address</th>
                                <th>Status</th>
                                <th>Actions</th>

                            </tr>

                        </thead>

                        <tbody>

                        <% if (restaurants.isEmpty()) { %>

                            <tr>

                                <td colspan="6">

                                    <div class="restaurant-empty">

                                        <div class="empty-icon">

                                            &#127860;

                                        </div>

                                        <h3>No Restaurants Found</h3>

                                        <p>
                                            No restaurants match
                                            your search.
                                        </p>

                                        <a href="<%= contextPath %>/admin/restaurants">

                                            View All Restaurants

                                        </a>

                                    </div>

                                </td>

                            </tr>

                        <% } else {

                            for (Restaurant restaurant : restaurants) {

                                // GET RESTAURANT IMAGE

                                String image = restaurant.getImage();

                                if (image == null ||
                                    !image.matches(
                                    "[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)")) {

                                    image = "default.jpg";
                                }

                                if (application.getResource(
                                        "/images/" + image) == null) {

                                    image = "default.jpg";
                                }

                                // GET RESTAURANT STATUS

                                boolean active = restaurant.isActive();

                                String statusClass = active
                                        ? "status-active"
                                        : "status-inactive";

                                String statusText = active
                                        ? "Active"
                                        : "Inactive";

                                // GET PHONE NUMBER

                                String phone = restaurant.getPhone();

                                if (phone == null ||
                                    phone.trim().isEmpty()) {

                                    phone = "Not provided";
                                }

                                // GET EMAIL

                                String email = restaurant.getEmail();

                                if (email == null ||
                                    email.trim().isEmpty()) {

                                    email = "Not provided";
                                }
                        %>

                            <tr>

                                <!-- RESTAURANT ID -->

                                <td class="restaurant-id">

                                    #<%= restaurant.getRestaurantId() %>

                                </td>


                                <!-- RESTAURANT IMAGE AND NAME -->

                                <td>

                                    <div class="restaurant-info">

                                        <img src="<%= contextPath %>/images/<%= escapeHtml(image) %>"
                                             alt=""
                                             loading="lazy"
                                             class="restaurant-image">

                                        <div>

                                            <h3>

                                                <%= escapeHtml(
                                                    restaurant.getRestaurantName()) %>

                                            </h3>

                                            <p class="restaurant-description">

                                                <%= escapeHtml(
                                                    restaurant.getDescription()) %>

                                            </p>

                                        </div>

                                    </div>

                                </td>


                                <!-- CONTACT DETAILS -->

                                <td>

                                    <div class="restaurant-contact">

                                        <span>

                                            <%= escapeHtml(phone) %>

                                        </span>

                                        <span>

                                            <%= escapeHtml(email) %>

                                        </span>

                                    </div>

                                </td>


                                <!-- ADDRESS -->

                                <td class="restaurant-address">

                                    <%= escapeHtml(
                                        restaurant.getAddress()) %>

                                </td>


                                <!-- RESTAURANT STATUS -->

                                <td>

                                    <span class="restaurant-status <%= statusClass %>">

                                        <span class="status-dot"></span>

                                        <%= statusText %>

                                    </span>

                                </td>


                                <!-- MANAGEMENT ACTIONS -->

                                <td>

                                    <div class="restaurant-actions">

                                        <!-- EDIT RESTAURANT -->

                                        <a href="<%= contextPath %>/admin/editRestaurant?restaurantId=<%= restaurant.getRestaurantId() %>"
                                           class="edit-btn">

                                            Edit

                                        </a>


                                        <!-- STATUS UPDATE FORM -->

                                        <form action="<%= contextPath %>/admin/restaurantStatus"
                                              method="post"
                                              class="status-form">


                                            <!-- CSRF TOKEN -->

                                            <input type="hidden"
                                                   name="csrfToken"
                                                   value="<%= escapeHtml(csrfToken) %>">


                                            <!-- RESTAURANT ID -->

                                            <input type="hidden"
                                                   name="restaurantId"
                                                   value="<%= restaurant.getRestaurantId() %>">


                                            <% if (active) { %>


                                                <!-- DEACTIVATE -->

                                                <input type="hidden"
                                                       name="status"
                                                       value="INACTIVE">

                                                <button type="submit"
                                                        class="deactivate-btn">

                                                    Deactivate

                                                </button>


                                            <% } else { %>


                                                <!-- ACTIVATE -->

                                                <input type="hidden"
                                                       name="status"
                                                       value="ACTIVE">

                                                <button type="submit"
                                                        class="activate-btn">

                                                    Activate

                                                </button>


                                            <% } %>

                                        </form>

                                    </div>

                                </td>

                            </tr>

                        <%
                            }
                        }
                        %>

                        </tbody>

                    </table>

                </div>


                <!-- RESTAURANT LIST FOOTER -->

                <div class="restaurant-list-footer">

                    Showing <%= resultCount %> of
                    <%= totalRestaurants %> restaurants

                </div>

            </section>

            <% } %>

        </main>


        <!-- FOOTER -->

        <%@ include file="/WEB-INF/admin/includes/footer.jsp" %>

    </div>

</div>

</body>
</html>