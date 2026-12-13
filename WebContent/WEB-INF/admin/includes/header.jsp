<%
    // Retrieve admin name from session

    String headerAdminName =
        (String) session.getAttribute("userName");


    // Default name

    if (headerAdminName == null ||
        headerAdminName.trim().isEmpty()) {

        headerAdminName = "Admin";
    }


    // Retrieve first letter of admin name

    String headerAdminInitial =
        headerAdminName.trim()
                       .substring(0, 1)
                       .toUpperCase(java.util.Locale.ROOT);


    // Escape HTML characters for security

    String safeHeaderAdminName =
        headerAdminName.replace("&", "&amp;")
                       .replace("<", "&lt;")
                       .replace(">", "&gt;")
                       .replace("\"", "&quot;")
                       .replace("'", "&#39;");


    String safeHeaderAdminInitial =
        headerAdminInitial.replace("&", "&amp;")
                          .replace("<", "&lt;")
                          .replace(">", "&gt;")
                          .replace("\"", "&quot;")
                          .replace("'", "&#39;");
%>


<header class="admin-header">


    <!-- Header Left -->

    <div class="header-left">

        <h2>Admin Dashboard</h2>

        <p>Manage your FoodHub platform</p>

    </div>


    <!-- Header Right -->

    <div class="header-right">


        <!-- Dynamic Admin Avatar -->

        <div class="admin-avatar">

            <%= safeHeaderAdminInitial %>

        </div>


        <!-- Dynamic Admin Information -->

        <div class="admin-info">

            <h4>

                <%= safeHeaderAdminName %>

            </h4>

            <span>Super Admin</span>

        </div>

    </div>

</header>