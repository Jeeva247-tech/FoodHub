<%
    String sidebarContextPath = request.getContextPath();

    String sidebarPath = request.getServletPath();

    String sidebarCsrfToken =
        (String) session.getAttribute("csrfToken");

    boolean dashboardActive =
        "/admin/dashboard".equals(sidebarPath) ||
        "/WEB-INF/admin/dashboard.jsp".equals(sidebarPath);

    boolean restaurantsActive =
        "/admin/restaurants".equals(sidebarPath) ||
        "/admin/addRestaurant".equals(sidebarPath) ||
        "/admin/editRestaurant".equals(sidebarPath) ||
        "/WEB-INF/admin/restaurants.jsp".equals(sidebarPath) ||
        "/WEB-INF/admin/addRestaurant.jsp".equals(sidebarPath) ||
        "/WEB-INF/admin/editRestaurant.jsp".equals(sidebarPath);

    boolean customersActive =
        "/admin/customers".equals(sidebarPath) ||
        "/admin/customerDetails".equals(sidebarPath) ||
        "/WEB-INF/admin/customers.jsp".equals(sidebarPath) ||
        "/WEB-INF/admin/customerDetails.jsp".equals(sidebarPath);

    boolean ordersActive =
        "/admin/orders".equals(sidebarPath) ||
        "/admin/orderDetails".equals(sidebarPath) ||
        "/WEB-INF/admin/orders.jsp".equals(sidebarPath) ||
        "/WEB-INF/admin/adminOrderDetails.jsp".equals(sidebarPath);

    boolean settingsActive =
        "/admin/settings".equals(sidebarPath) ||
        "/WEB-INF/admin/settings.jsp".equals(sidebarPath);
%>

<aside class="admin-sidebar">

    <!-- Brand -->

    <div class="sidebar-brand">

        <h1>FoodHub<span>.</span></h1>

        <p>ADMIN PORTAL</p>

    </div>


    <!-- Sidebar Menu -->

    <div class="sidebar-menu">

        <p class="menu-label">MAIN MENU</p>


        <!-- Dashboard -->

        <a href="<%= sidebarContextPath %>/admin/dashboard"
           class="sidebar-link <%= dashboardActive ? "active" : "" %>">

            Dashboard

        </a>


        <!-- Restaurants -->

        <a href="<%= sidebarContextPath %>/admin/restaurants"
           class="sidebar-link <%= restaurantsActive ? "active" : "" %>">

            Restaurants

        </a>


        <!-- Customers -->

        <a href="<%= sidebarContextPath %>/admin/customers"
           class="sidebar-link <%= customersActive ? "active" : "" %>">

            Customers

        </a>


        <!-- Orders -->

        <a href="<%= sidebarContextPath %>/admin/orders"
           class="sidebar-link <%= ordersActive ? "active" : "" %>">

            Orders

        </a>

        <!-- Settings -->

        <a href="<%= sidebarContextPath %>/admin/settings"
           class="sidebar-link <%= settingsActive ? "active" : "" %>">

            Settings

        </a>

    </div>


    <!-- Logout -->

    <div class="sidebar-bottom">

        <form action="<%= sidebarContextPath %>/logout"
              method="post">

            <input type="hidden"
                   name="csrfToken"
                   value="<%= sidebarCsrfToken != null
                       ? sidebarCsrfToken.replace("&", "&amp;")
                                         .replace("\"", "&quot;")
                                         .replace("<", "&lt;")
                                         .replace(">", "&gt;")
                       : "" %>">

            <button type="submit"
                    class="logout-btn">

                Logout

            </button>

        </form>

    </div>

</aside>