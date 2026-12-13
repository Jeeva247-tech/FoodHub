package daoImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.LinkedHashMap;

import db.DBConnection;
import dao.AdminDashboardDAO;
import model.DashboardStats;
import model.Order;

public class AdminDashboardDAOImpl implements AdminDashboardDAO {

    // Database Connection
    private Connection getConnection() throws SQLException {

        Connection con = DBConnection.getConnection();

        if (con == null) {
            throw new SQLException("Database connection failed");
        }

        return con;
    }


    // 1. GET DASHBOARD STATISTICS

    @Override
    public DashboardStats getDashboardStats() throws SQLException {

        DashboardStats stats = new DashboardStats();

        String sql = """
            SELECT
                (SELECT COUNT(*) FROM restaurants)
                    AS total_restaurants,

                (SELECT COUNT(*) FROM users
                 WHERE role = 'CUSTOMER')
                    AS total_customers,

                COUNT(*) AS total_orders,

                COALESCE(SUM(
                    CASE WHEN order_status = 'DELIVERED'
                    THEN total_amount ELSE 0 END
                ), 0) AS completed_order_value,

                COUNT(CASE
                    WHEN order_status = 'DELIVERED'
                    THEN 1 END) AS delivered_orders,

                COUNT(CASE
                    WHEN order_status = 'PREPARING'
                    THEN 1 END) AS preparing_orders,

                COUNT(CASE
                    WHEN order_status IN
                    ('PLACED', 'CONFIRMED', 'OUT_FOR_DELIVERY')
                    THEN 1 END) AS active_orders,

                COUNT(CASE
                    WHEN order_status = 'CANCELLED'
                    THEN 1 END) AS cancelled_orders

            FROM orders
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {

                stats.setTotalRestaurants(
                    rs.getInt("total_restaurants"));

                stats.setTotalCustomers(
                    rs.getInt("total_customers"));

                stats.setTotalOrders(
                    rs.getInt("total_orders"));

                stats.setCompletedOrderValue(
                    rs.getBigDecimal("completed_order_value"));

                stats.setDeliveredOrders(
                    rs.getInt("delivered_orders"));

                stats.setPreparingOrders(
                    rs.getInt("preparing_orders"));

                stats.setActiveOrders(
                    rs.getInt("active_orders"));

                stats.setCancelledOrders(
                    rs.getInt("cancelled_orders"));
            }
        }

        return stats;
    }


    // 2. GET WEEKLY ORDERS

    @Override
    public Map<LocalDate, Integer> getWeeklyOrders()
            throws SQLException {

        Map<LocalDate, Integer> weeklyOrders =
                new LinkedHashMap<>();

        LocalDate today = LocalDate.now();
        LocalDate startDate = today.minusDays(6);

        // Initialize all seven days with zero orders

        for (int i = 0; i < 7; i++) {

            weeklyOrders.put(startDate.plusDays(i), 0);
        }

        String sql = """
            SELECT DATE(created_at) AS order_date,
                   COUNT(*) AS order_count
            FROM orders
            WHERE created_at >= ?
              AND created_at < ?
            GROUP BY DATE(created_at)
            ORDER BY order_date ASC
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setDate(1, java.sql.Date.valueOf(startDate));

            ps.setDate(2, java.sql.Date.valueOf(today.plusDays(1)));

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    LocalDate date = rs.getDate("order_date")
                                       .toLocalDate();

                    int count = rs.getInt("order_count");

                    if (weeklyOrders.containsKey(date)) {

                        weeklyOrders.put(date, count);
                    }
                }
            }
        }

        return weeklyOrders;
    }


    // 3. GET RECENT ORDERS

    @Override
    public List<Order> getRecentOrders() throws SQLException {

        List<Order> orders = new ArrayList<>();

        String sql = """
            SELECT
                o.order_id,
                o.user_id,
                o.restaurant_id,
                o.customer_name,
                o.total_amount,
                o.order_status,
                o.created_at,
                r.restaurant_name
            FROM orders o
            INNER JOIN restaurants r
                ON o.restaurant_id = r.restaurant_id
            ORDER BY o.created_at DESC, o.order_id DESC
            LIMIT 5
            """;

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Order order = new Order();

                order.setOrderId(
                    rs.getInt("order_id"));

                order.setUserId(
                    rs.getInt("user_id"));

                order.setRestaurantId(
                    rs.getInt("restaurant_id"));

                order.setCustomerName(
                    rs.getString("customer_name"));

                order.setRestaurantName(
                    rs.getString("restaurant_name"));

                order.setTotalAmount(
                    rs.getBigDecimal("total_amount"));

                order.setOrderStatus(
                    rs.getString("order_status"));

                order.setCreatedAt(
                    rs.getTimestamp("created_at"));

                orders.add(order);
            }
        }

        return orders;
    }
}