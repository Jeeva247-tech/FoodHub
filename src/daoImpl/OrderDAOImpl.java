package daoImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.LinkedHashMap;

import java.math.BigDecimal;

import db.DBConnection;
import dao.OrderDAO;
import model.Order;
import model.OrderItem;

public class OrderDAOImpl implements OrderDAO {

    // 1. Place Order

    @Override
    public List<Integer> placeOrder(
            int userId,
            String customerName,
            String customerPhone,
            String deliveryAddress,
            String paymentMethod) {

        List<Integer> orderIds = new ArrayList<>();

        String cartSql =
            "SELECT cart_id FROM cart "
            + "WHERE user_id = ? FOR UPDATE";

        String cartItemsSql =
            "SELECT ci.menu_id, ci.quantity, "
            + "m.restaurant_id, m.price, m.is_available "
            + "FROM cart_items ci "
            + "JOIN menu m ON ci.menu_id = m.menu_id "
            + "WHERE ci.cart_id = ? "
            + "ORDER BY m.restaurant_id, ci.cart_item_id "
            + "FOR UPDATE";

        String orderSql =
            "INSERT INTO orders "
            + "(user_id, restaurant_id, total_amount, "
            + "order_status, delivery_address, "
            + "payment_method, payment_status, "
            + "customer_name, customer_phone, delivery_fee) "
            + "VALUES (?, ?, ?, 'PLACED', ?, ?, "
            + "'PENDING', ?, ?, ?)";

        String orderItemSql =
            "INSERT INTO order_items "
            + "(order_id, menu_id, quantity, price, subtotal) "
            + "VALUES (?, ?, ?, ?, ?)";

        String clearCartSql =
            "DELETE FROM cart_items WHERE cart_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return orderIds;
            }

            con.setAutoCommit(false);

            try {

                // Get customer's cart ID

                int cartId = 0;

                try (PreparedStatement ps =
                        con.prepareStatement(cartSql)) {

                    ps.setInt(1, userId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next()) {

                            cartId = rs.getInt("cart_id");
                        }
                    }
                }

                if (cartId == 0) {

                    con.rollback();

                    return orderIds;
                }

                // Group cart items by restaurant

                Map<Integer, List<OrderItem>> restaurantItems =
                    new LinkedHashMap<>();

                try (PreparedStatement ps =
                        con.prepareStatement(cartItemsSql)) {

                    ps.setInt(1, cartId);

                    try (ResultSet rs = ps.executeQuery()) {

                        while (rs.next()) {

                            int menuId =
                                rs.getInt("menu_id");

                            int restaurantId =
                                rs.getInt("restaurant_id");

                            int quantity =
                                rs.getInt("quantity");

                            BigDecimal price =
                                rs.getBigDecimal("price");

                            boolean available =
                                rs.getBoolean("is_available");

                            if (!available || quantity <= 0) {

                                throw new SQLException(
                                    "Invalid or unavailable menu item");
                            }

                            OrderItem item = new OrderItem(
                                0,
                                menuId,
                                quantity,
                                price
                            );

                            if (!restaurantItems.containsKey(
                                    restaurantId)) {

                                restaurantItems.put(
                                    restaurantId,
                                    new ArrayList<>());
                            }

                            restaurantItems.get(
                                restaurantId).add(item);
                        }
                    }
                }

                // Check empty cart

                if (restaurantItems.isEmpty()) {

                    con.rollback();

                    return orderIds;
                }

                // Split Rs.40 delivery fee among restaurants

                int restaurantCount = restaurantItems.size();

                int feeInPaise = 4000;

                int feePerRestaurant =
                    feeInPaise / restaurantCount;

                int remainingPaise =
                    feeInPaise % restaurantCount;

                // Create separate order for each restaurant

                for (Map.Entry<Integer, List<OrderItem>> entry
                        : restaurantItems.entrySet()) {

                    int restaurantId = entry.getKey();

                    List<OrderItem> items = entry.getValue();

                    BigDecimal itemTotal = BigDecimal.ZERO;

                    for (int i = 0; i < items.size(); i++) {

                        itemTotal = itemTotal.add(
                            items.get(i).getSubtotal());
                    }

                    int currentFee = feePerRestaurant;

                    if (remainingPaise > 0) {

                        currentFee++;

                        remainingPaise--;
                    }

                    BigDecimal deliveryFee =
                        BigDecimal.valueOf(currentFee, 2);

                    BigDecimal totalAmount =
                        itemTotal.add(deliveryFee);

                    int orderId = 0;

                    // Insert order

                    try (PreparedStatement ps =
                            con.prepareStatement(
                                orderSql,
                                Statement.RETURN_GENERATED_KEYS)) {

                        ps.setInt(1, userId);

                        ps.setInt(2, restaurantId);

                        ps.setBigDecimal(3, totalAmount);

                        ps.setString(4, deliveryAddress);

                        ps.setString(5, paymentMethod);

                        ps.setString(6, customerName);

                        ps.setString(7, customerPhone);

                        ps.setBigDecimal(8, deliveryFee);

                        int rows = ps.executeUpdate();

                        if (rows != 1) {

                            throw new SQLException(
                                "Order insertion failed");
                        }

                        try (ResultSet rs =
                                ps.getGeneratedKeys()) {

                            if (rs.next()) {

                                orderId = rs.getInt(1);
                            }
                        }
                    }

                    if (orderId == 0) {

                        throw new SQLException(
                            "Order ID generation failed");
                    }

                    // Insert order items

                    try (PreparedStatement ps =
                            con.prepareStatement(orderItemSql)) {

                        for (int i = 0; i < items.size(); i++) {

                            OrderItem item = items.get(i);

                            ps.setInt(1, orderId);

                            ps.setInt(2, item.getMenuId());

                            ps.setInt(3, item.getQuantity());

                            ps.setBigDecimal(
                                4, item.getPrice());

                            ps.setBigDecimal(
                                5, item.getSubtotal());

                            int rows = ps.executeUpdate();

                            if (rows != 1) {

                                throw new SQLException(
                                    "Order item insertion failed");
                            }
                        }
                    }

                    orderIds.add(orderId);
                }

                // Clear cart after successful order placement

                try (PreparedStatement ps =
                        con.prepareStatement(clearCartSql)) {

                    ps.setInt(1, cartId);

                    ps.executeUpdate();
                }

                // Commit transaction

                con.commit();

                System.out.println(
                    "Orders placed successfully: " + orderIds);

            } catch (SQLException | RuntimeException e) {

                orderIds.clear();

                con.rollback();

                e.printStackTrace();

                System.out.println(
                    "Order failed. Transaction rolled back!");
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return orderIds;
    }


    // 2. Get Order By ID

    @Override
    public Order getOrderById(int orderId, int userId) {

        String sql =
            "SELECT o.*, r.restaurant_name "
            + "FROM orders o "
            + "JOIN restaurants r "
            + "ON o.restaurant_id = r.restaurant_id "
            + "WHERE o.order_id = ? AND o.user_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {

                throw new IllegalStateException(
                    "Database connection failed");
            }

            try (PreparedStatement ps =
                    con.prepareStatement(sql)) {

                ps.setInt(1, orderId);

                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        return mapOrder(rs);
                    }
                }
            }

        } catch (SQLException e) {

            throw new IllegalStateException(
                "Failed to retrieve order", e);
        }

        return null;
    }


    // 3. Get All Orders By User ID

    @Override
    public List<Order> getOrdersByUserId(int userId) {

        List<Order> orders = new ArrayList<>();

        String sql =
            "SELECT o.*, r.restaurant_name "
            + "FROM orders o "
            + "JOIN restaurants r "
            + "ON o.restaurant_id = r.restaurant_id "
            + "WHERE o.user_id = ? "
            + "ORDER BY o.created_at DESC, o.order_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {

                throw new IllegalStateException(
                    "Database connection failed");
            }

            try (PreparedStatement ps =
                    con.prepareStatement(sql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        orders.add(mapOrder(rs));
                    }
                }
            }

        } catch (SQLException e) {

            throw new IllegalStateException(
                "Failed to retrieve customer orders", e);
        }

        return orders;
    }


    // 4. Get All Orders By Restaurant ID

    @Override
    public List<Order> getOrdersByRestaurantId(
            int restaurantId) {

        List<Order> orders = new ArrayList<>();

        String sql =
            "SELECT o.*, r.restaurant_name "
            + "FROM orders o "
            + "JOIN restaurants r "
            + "ON o.restaurant_id = r.restaurant_id "
            + "WHERE o.restaurant_id = ? "
            + "ORDER BY o.created_at DESC, o.order_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {

                throw new IllegalStateException(
                    "Database connection failed");
            }

            try (PreparedStatement ps =
                    con.prepareStatement(sql)) {

                ps.setInt(1, restaurantId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        orders.add(mapOrder(rs));
                    }
                }
            }

        } catch (SQLException e) {

            throw new IllegalStateException(
                "Failed to retrieve restaurant orders", e);
        }

        return orders;
    }


    // 5. Get Order Items - Newly Updated Method

    @Override
    public List<OrderItem> getOrderItems(
            int orderId, int userId) {

        List<OrderItem> orderItems = new ArrayList<>();

        String sql =
            "SELECT oi.*, m.item_name, m.image "
            + "FROM order_items oi "
            + "JOIN orders o "
            + "ON oi.order_id = o.order_id "
            + "JOIN menu m "
            + "ON oi.menu_id = m.menu_id "
            + "WHERE oi.order_id = ? AND o.user_id = ? "
            + "ORDER BY oi.order_item_id";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {

                throw new IllegalStateException(
                    "Database connection failed");
            }

            try (PreparedStatement ps =
                    con.prepareStatement(sql)) {

                ps.setInt(1, orderId);

                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        OrderItem item = new OrderItem();

                        item.setOrderItemId(
                            rs.getInt("order_item_id"));

                        item.setOrderId(
                            rs.getInt("order_id"));

                        item.setMenuId(
                            rs.getInt("menu_id"));

                        item.setQuantity(
                            rs.getInt("quantity"));

                        item.setPrice(
                            rs.getBigDecimal("price"));

                        item.setSubtotal(
                            rs.getBigDecimal("subtotal"));

                        // Newly added food name

                        item.setItemName(
                            rs.getString("item_name"));

                        // Newly added food image

                        item.setImage(
                            rs.getString("image"));

                        orderItems.add(item);
                    }
                }
            }

        } catch (SQLException e) {

            throw new IllegalStateException(
                "Failed to retrieve order items", e);
        }

        return orderItems;
    }


    // 6. Update Order Status

    @Override
    public boolean updateOrderStatus(
            int orderId,
            int restaurantId,
            String orderStatus) {

        // Validate order status

        if (!"PLACED".equals(orderStatus)
                && !"CONFIRMED".equals(orderStatus)
                && !"PREPARING".equals(orderStatus)
                && !"OUT_FOR_DELIVERY".equals(orderStatus)
                && !"DELIVERED".equals(orderStatus)
                && !"CANCELLED".equals(orderStatus)) {

            return false;
        }

        String sql =
            "UPDATE orders SET order_status = ? "
            + "WHERE order_id = ? AND restaurant_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {

                return false;
            }

            try (PreparedStatement ps =
                    con.prepareStatement(sql)) {

                ps.setString(1, orderStatus);

                ps.setInt(2, orderId);

                ps.setInt(3, restaurantId);

                int rows = ps.executeUpdate();

                return rows > 0;
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }


    // 7. Convert ResultSet Into Order Object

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

        order.setTotalAmount(
            rs.getBigDecimal("total_amount"));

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

        order.setCustomerName(
            rs.getString("customer_name"));

        order.setCustomerPhone(
            rs.getString("customer_phone"));

        order.setDeliveryFee(
            rs.getBigDecimal("delivery_fee"));

        return order;
    }
    @Override
public boolean cancelOrder(int orderId, int userId) {

    String sql = "UPDATE orders SET order_status = 'CANCELLED' "
               + "WHERE order_id = ? AND user_id = ? "
               + "AND order_status = 'PLACED'";

    try (Connection con = DBConnection.getConnection()) {

        if (con == null) {
            return false;
        }

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            ps.setInt(2, userId);

            int rows = ps.executeUpdate();

            if (rows > 0) {

                System.out.println("Order cancelled successfully!");

                return true;
            }
        }

    } catch (SQLException e) {

        e.printStackTrace();
    }

    return false;
}
}