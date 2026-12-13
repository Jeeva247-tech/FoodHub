package daoImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

import dao.AdminOrderDAO;
import db.DBConnection;
import model.Order;
import model.OrderItem;

public class AdminOrderDAOImpl implements AdminOrderDAO {


    // Common SQL query

    private static final String ORDER_QUERY =
        "SELECT o.*, r.restaurant_name " +
        "FROM orders o " +
        "INNER JOIN restaurants r " +
        "ON o.restaurant_id = r.restaurant_id ";


    // Database connection

    private Connection getConnection() throws SQLException {

        Connection con = DBConnection.getConnection();

        if (con == null) {
            throw new SQLException("Database connection failed");
        }

        return con;
    }


    // 1. Retrieve all orders

    @Override
    public List<Order> getAllOrders() throws SQLException {

        List<Order> orders = new ArrayList<>();

        String sql = ORDER_QUERY +
                     "ORDER BY o.order_id DESC";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                orders.add(mapOrder(rs));

            }
        }

        return orders;
    }


    // 2. Search and filter orders

    @Override
    public List<Order> filterOrders(String keyword,
                                    String status)
            throws SQLException {

        List<Order> orders = new ArrayList<>();

        if (keyword == null) {
            keyword = "";
        }

        if (status == null || status.trim().isEmpty()) {
            status = "ALL";
        }

        keyword = keyword.trim();
        status = status.trim();

        String sql = ORDER_QUERY +
            "WHERE (CAST(o.order_id AS CHAR) LIKE ? " +
            "OR o.customer_name LIKE ? " +
            "OR r.restaurant_name LIKE ?) " +
            "AND (? = 'ALL' OR o.order_status = ?) " +
            "ORDER BY o.order_id DESC";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            String search = "%" + keyword + "%";

            ps.setString(1, search);
            ps.setString(2, search);
            ps.setString(3, search);
            ps.setString(4, status);
            ps.setString(5, status);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    orders.add(mapOrder(rs));

                }
            }
        }

        return orders;
    }


    // 3. Retrieve a particular order

    @Override
    public Order getOrderById(int orderId)
            throws SQLException {

        String sql = ORDER_QUERY +
                     "WHERE o.order_id = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return mapOrder(rs);

                }
            }
        }

        return null;
    }


    // 4. Retrieve purchased order items

    @Override
    public List<OrderItem> getOrderItems(int orderId)
            throws SQLException {

        List<OrderItem> items = new ArrayList<>();

        String sql =
            "SELECT oi.*, m.item_name, m.image " +
            "FROM order_items oi " +
            "INNER JOIN menu m " +
            "ON oi.menu_id = m.menu_id " +
            "WHERE oi.order_id = ? " +
            "ORDER BY oi.order_item_id ASC";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    OrderItem item = new OrderItem();

                    item.setOrderItemId(
                        rs.getInt("order_item_id"));

                    item.setOrderId(
                        rs.getInt("order_id"));

                    item.setMenuId(
                        rs.getInt("menu_id"));

                    item.setItemName(
                        rs.getString("item_name"));

                    item.setQuantity(
                        rs.getInt("quantity"));

                    item.setPrice(
                        rs.getBigDecimal("price"));

                    item.setSubtotal(
                        rs.getBigDecimal("subtotal"));

                    item.setImage(
                        rs.getString("image"));

                    items.add(item);
                }
            }
        }

        return items;
    }


    // 5. Update order status

    @Override
    public boolean updateOrderStatus(int orderId,
                                     String currentStatus,
                                     String newStatus)
            throws SQLException {

        if (orderId <= 0 ||
            !isValidTransition(currentStatus, newStatus)) {

            return false;
        }

        String sql =
            "UPDATE orders " +
            "SET order_status = ? " +
            "WHERE order_id = ? " +
            "AND order_status = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, newStatus);
            ps.setInt(2, orderId);
            ps.setString(3, currentStatus);

            int rows = ps.executeUpdate();

            return rows == 1;
        }
    }


    // 6. Validate order status transition

    private boolean isValidTransition(String currentStatus,
                                      String newStatus) {

        if (currentStatus == null || newStatus == null) {
            return false;
        }

        switch (currentStatus) {

            case "PLACED":

                return "CONFIRMED".equals(newStatus) ||
                       "CANCELLED".equals(newStatus);

            case "CONFIRMED":

                return "PREPARING".equals(newStatus) ||
                       "CANCELLED".equals(newStatus);

            case "PREPARING":

                return "OUT_FOR_DELIVERY".equals(newStatus);

            case "OUT_FOR_DELIVERY":

                return "DELIVERED".equals(newStatus);

            default:

                return false;
        }
    }


    // 7. Convert database record into Order object

    private Order mapOrder(ResultSet rs)
            throws SQLException {

        Order order = new Order();

        order.setOrderId(
            rs.getInt("order_id"));

        order.setUserId(
            rs.getInt("user_id"));

        order.setRestaurantId(
            rs.getInt("restaurant_id"));

        order.setRestaurantName(
            rs.getString("restaurant_name"));

        order.setCustomerName(
            rs.getString("customer_name"));

        order.setCustomerPhone(
            rs.getString("customer_phone"));

        order.setTotalAmount(
            rs.getBigDecimal("total_amount"));

        order.setDeliveryFee(
            rs.getBigDecimal("delivery_fee"));

        order.setOrderStatus(
            rs.getString("order_status"));

        order.setDeliveryAddress(
            rs.getString("delivery_address"));

        order.setPaymentMethod(
            rs.getString("payment_method"));

        order.setPaymentStatus(
            rs.getString("payment_status"));

        order.setCreatedAt(
            rs.getTimestamp("created_at"));

        return order;
    }

}