package daoImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

import dao.AdminCustomerDAO;
import db.DBConnection;
import model.CustomerDetails;
import model.Order;

public class AdminCustomerDAOImpl implements AdminCustomerDAO {


    // Common SQL query for customer details and order statistics

    private static final String CUSTOMER_SQL =

        "SELECT u.user_id, u.name, u.email, " +
        "u.phone, u.created_at, " +

        "COALESCE(o.total_orders, 0) AS total_orders, " +

        "COALESCE(o.delivered_orders, 0) AS delivered_orders, " +

        "COALESCE(o.cancelled_orders, 0) AS cancelled_orders " +

        "FROM users u " +

        "LEFT JOIN ( " +

        "SELECT user_id, " +

        "COUNT(*) AS total_orders, " +

        "SUM(CASE WHEN order_status = 'DELIVERED' " +
        "THEN 1 ELSE 0 END) AS delivered_orders, " +

        "SUM(CASE WHEN order_status = 'CANCELLED' " +
        "THEN 1 ELSE 0 END) AS cancelled_orders " +

        "FROM orders " +

        "GROUP BY user_id " +

        ") o ON u.user_id = o.user_id " +

        "WHERE u.role = 'CUSTOMER' ";


    // Database Connection

    private Connection getConnection() throws SQLException {

        Connection con = DBConnection.getConnection();

        if (con == null) {

            throw new SQLException(
                "Database connection failed");
        }

        return con;
    }


    // 1. Get All Customers

    @Override
    public List<CustomerDetails> getAllCustomers()
            throws SQLException {

        List<CustomerDetails> customers =
                new ArrayList<>();

        String sql = CUSTOMER_SQL
                   + "ORDER BY u.user_id DESC";

        try (
            Connection con = getConnection();
            PreparedStatement ps =
                con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery()
        ) {

            while (rs.next()) {

                customers.add(mapCustomer(rs));
            }
        }

        return customers;
    }


    // 2. Search Customers

    @Override
    public List<CustomerDetails> searchCustomers(
            String keyword) throws SQLException {

        if (keyword == null ||
            keyword.trim().isEmpty()) {

            return getAllCustomers();
        }

        List<CustomerDetails> customers =
                new ArrayList<>();

        String sql = CUSTOMER_SQL

                   + "AND (u.name LIKE ? "
                   + "OR u.email LIKE ? "
                   + "OR u.phone LIKE ?) "

                   + "ORDER BY u.user_id DESC";

        try (
            Connection con = getConnection();
            PreparedStatement ps =
                con.prepareStatement(sql)
        ) {

            String searchValue =
                    "%" + keyword.trim() + "%";

            ps.setString(1, searchValue);
            ps.setString(2, searchValue);
            ps.setString(3, searchValue);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    customers.add(mapCustomer(rs));
                }
            }
        }

        return customers;
    }


    // 3. Get Particular Customer Details

    @Override
    public CustomerDetails getCustomerById(
            int userId) throws SQLException {

        String sql = CUSTOMER_SQL
                   + "AND u.user_id = ?";

        try (
            Connection con = getConnection();
            PreparedStatement ps =
                con.prepareStatement(sql)
        ) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return mapCustomer(rs);
                }
            }
        }

        return null;
    }


    // 4. Get Customer Order History

    @Override
    public List<Order> getCustomerOrders(
            int userId) throws SQLException {

        List<Order> orders = new ArrayList<>();

        String sql =

            "SELECT o.order_id, o.user_id, " +
            "o.restaurant_id, o.customer_name, " +
            "o.total_amount, o.delivery_fee, " +
            "o.order_status, o.payment_method, " +
            "o.payment_status, o.created_at, " +
            "r.restaurant_name " +

            "FROM orders o " +

            "INNER JOIN restaurants r " +
            "ON o.restaurant_id = r.restaurant_id " +

            "INNER JOIN users u " +
            "ON o.user_id = u.user_id " +

            "WHERE o.user_id = ? " +
            "AND u.role = 'CUSTOMER' " +

            "ORDER BY o.created_at DESC, " +
            "o.order_id DESC";

        try (
            Connection con = getConnection();
            PreparedStatement ps =
                con.prepareStatement(sql)
        ) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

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

                    order.setDeliveryFee(
                        rs.getBigDecimal("delivery_fee"));

                    order.setOrderStatus(
                        rs.getString("order_status"));

                    order.setPaymentMethod(
                        rs.getString("payment_method"));

                    order.setPaymentStatus(
                        rs.getString("payment_status"));

                    order.setCreatedAt(
                        rs.getTimestamp("created_at"));

                    orders.add(order);
                }
            }
        }

        return orders;
    }


    // 5. Convert ResultSet into CustomerDetails Object

    private CustomerDetails mapCustomer(ResultSet rs)
            throws SQLException {

        CustomerDetails customer =
                new CustomerDetails();

        customer.setUserId(
            rs.getInt("user_id"));

        customer.setName(
            rs.getString("name"));

        customer.setEmail(
            rs.getString("email"));

        customer.setPhone(
            rs.getString("phone"));

        customer.setCreatedAt(
            rs.getTimestamp("created_at"));

        customer.setTotalOrders(
            rs.getInt("total_orders"));

        customer.setDeliveredOrders(
            rs.getInt("delivered_orders"));

        customer.setCancelledOrders(
            rs.getInt("cancelled_orders"));

        return customer;
    }
}