package daoImpl;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.math.BigDecimal;

import dao.CartDAO;
import db.DBConnection;
import model.Cart;
import model.CartItem;
import model.ReorderResult;

public class CartDAOImpl implements CartDAO {

    // DATABASE CONNECTION

    private Connection getConnection() throws SQLException {

        Connection con = DBConnection.getConnection();

        if (con == null) {
            throw new SQLException("Database connection failed");
        }

        return con;
    }


    // CHECK AND LOCK RESTAURANT STATUS

    private boolean isRestaurantActive(
            Connection con, int restaurantId)
            throws SQLException {

        String sql =
            "SELECT status FROM restaurants " +
            "WHERE restaurant_id = ? FOR UPDATE";

        try (PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, restaurantId);

            try (ResultSet rs = ps.executeQuery()) {

                return rs.next() &&
                    "ACTIVE".equals(rs.getString("status"));
            }
        }
    }


    // 1. CREATE RESTAURANT-SPECIFIC CART

    @Override
    public int createCart(Cart cart) {

        String sql =
            "INSERT INTO cart (user_id, restaurant_id) " +
            "VALUES (?, ?) " +
            "ON DUPLICATE KEY UPDATE " +
            "cart_id = LAST_INSERT_ID(cart_id)";

        String getCartSql =
            "SELECT cart_id FROM cart " +
            "WHERE user_id = ? AND restaurant_id = ?";

        try (Connection con = getConnection()) {

            con.setAutoCommit(false);

            try {

                // Check restaurant status

                if (!isRestaurantActive(
                        con, cart.getRestaurantId())) {

                    con.rollback();

                    return 0;
                }

                try (PreparedStatement ps =
                         con.prepareStatement(sql)) {

                    ps.setInt(1, cart.getUserId());
                    ps.setInt(2, cart.getRestaurantId());

                    ps.executeUpdate();
                }

                int cartId = 0;

                try (PreparedStatement ps =
                         con.prepareStatement(getCartSql)) {

                    ps.setInt(1, cart.getUserId());
                    ps.setInt(2, cart.getRestaurantId());

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next()) {

                            cartId = rs.getInt("cart_id");
                        }
                    }
                }

                if (cartId <= 0) {

                    con.rollback();

                    return 0;
                }

                con.commit();

                return cartId;

            } catch (SQLException | RuntimeException e) {

                con.rollback();

                throw e;
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return 0;
    }


    // 2. GET CART BY USER ID AND RESTAURANT ID

    @Override
    public Cart getCartByUserAndRestaurant(
            int userId, int restaurantId) {

        String sql =
            "SELECT * FROM cart " +
            "WHERE user_id = ? AND restaurant_id = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setInt(2, restaurantId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return mapCart(rs);
                }
            }

        } catch (SQLException e) {

            throw new IllegalStateException(
                "Unable to retrieve cart", e);
        }

        return null;
    }


    // 3. GET ALL CUSTOMER CARTS

    @Override
    public List<Cart> getCartsByUserId(int userId) {

        List<Cart> carts = new ArrayList<>();

        String sql =
            "SELECT * FROM cart " +
            "WHERE user_id = ? " +
            "ORDER BY cart_id";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    carts.add(mapCart(rs));
                }
            }

        } catch (SQLException e) {

            throw new IllegalStateException(
                "Unable to retrieve customer carts", e);
        }

        return carts;
    }


    // 4. GET PARTICULAR CART AND VERIFY OWNERSHIP

    @Override
    public Cart getCartByIdAndUserId(
            int cartId, int userId) {

        String sql =
            "SELECT * FROM cart " +
            "WHERE cart_id = ? AND user_id = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);
            ps.setInt(2, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return mapCart(rs);
                }
            }

        } catch (SQLException e) {

            throw new IllegalStateException(
                "Unable to retrieve selected cart", e);
        }

        return null;
    }


    // 5. ADD FOOD ITEM TO RESTAURANT-SPECIFIC CART

    @Override
    public boolean addCartItem(CartItem cartItem) {

        if (cartItem.getQuantity() <= 0 ||
            cartItem.getQuantity() > 99) {

            return false;
        }

        String getRestaurantSql =
            "SELECT restaurant_id FROM cart " +
            "WHERE cart_id = ?";

        String sql =
            "INSERT INTO cart_items " +
            "(cart_id, menu_id, quantity) " +

            "SELECT c.cart_id, m.menu_id, ? " +

            "FROM cart c " +

            "JOIN menu m " +
            "ON c.restaurant_id = m.restaurant_id " +

            "JOIN restaurants r " +
            "ON c.restaurant_id = r.restaurant_id " +

            "WHERE c.cart_id = ? " +
            "AND m.menu_id = ? " +
            "AND m.is_available = TRUE " +
            "AND r.status = 'ACTIVE' " +

            "ON DUPLICATE KEY UPDATE " +
            "quantity = LEAST(cart_items.quantity + ?, 99)";

        try (Connection con = getConnection()) {

            con.setAutoCommit(false);

            try {

                int restaurantId = 0;

                try (PreparedStatement ps =
                         con.prepareStatement(getRestaurantSql)) {

                    ps.setInt(1, cartItem.getCartId());

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next()) {

                            restaurantId =
                                rs.getInt("restaurant_id");
                        }
                    }
                }

                // Check and lock restaurant

                if (restaurantId <= 0 ||
                    !isRestaurantActive(con, restaurantId)) {

                    con.rollback();

                    return false;
                }

                boolean success;

                try (PreparedStatement ps =
                         con.prepareStatement(sql)) {

                    ps.setInt(1, cartItem.getQuantity());
                    ps.setInt(2, cartItem.getCartId());
                    ps.setInt(3, cartItem.getMenuId());
                    ps.setInt(4, cartItem.getQuantity());

                    success = ps.executeUpdate() > 0;
                }

                if (success) {

                    con.commit();

                } else {

                    con.rollback();
                }

                return success;

            } catch (SQLException | RuntimeException e) {

                con.rollback();

                throw e;
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }


    // 6. GET ALL ITEMS FROM A PARTICULAR CART

    @Override
    public List<CartItem> getCartItems(int cartId) {

        List<CartItem> items = new ArrayList<>();

        String sql =
            "SELECT ci.cart_item_id, ci.cart_id, " +
            "ci.menu_id, ci.quantity, " +
            "m.item_name, m.image, m.price, " +
            "m.restaurant_id, r.restaurant_name " +

            "FROM cart_items ci " +

            "JOIN cart c " +
            "ON ci.cart_id = c.cart_id " +

            "JOIN menu m " +
            "ON ci.menu_id = m.menu_id " +
            "AND c.restaurant_id = m.restaurant_id " +

            "JOIN restaurants r " +
            "ON c.restaurant_id = r.restaurant_id " +

            "WHERE ci.cart_id = ? " +

            "ORDER BY ci.cart_item_id";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    CartItem item = new CartItem();

                    item.setCartItemId(
                        rs.getInt("cart_item_id"));

                    item.setCartId(
                        rs.getInt("cart_id"));

                    item.setMenuId(
                        rs.getInt("menu_id"));

                    item.setQuantity(
                        rs.getInt("quantity"));

                    item.setItemName(
                        rs.getString("item_name"));

                    item.setImage(
                        rs.getString("image"));

                    item.setPrice(
                        rs.getBigDecimal("price"));

                    item.setRestaurantId(
                        rs.getInt("restaurant_id"));

                    item.setRestaurantName(
                        rs.getString("restaurant_name"));

                    items.add(item);
                }
            }

        } catch (SQLException e) {

            throw new IllegalStateException(
                "Unable to retrieve cart items", e);
        }

        return items;
    }


    // 7. UPDATE QUANTITY

    @Override
    public boolean updateQuantity(
            int cartItemId, int quantity) {

        if (quantity <= 0 || quantity > 99) {

            return false;
        }

        String getRestaurantSql =
            "SELECT c.restaurant_id " +
            "FROM cart_items ci " +
            "JOIN cart c ON ci.cart_id = c.cart_id " +
            "WHERE ci.cart_item_id = ?";

        String sql =
            "UPDATE cart_items ci " +

            "JOIN cart c " +
            "ON ci.cart_id = c.cart_id " +

            "JOIN restaurants r " +
            "ON c.restaurant_id = r.restaurant_id " +

            "JOIN menu m " +
            "ON ci.menu_id = m.menu_id " +
            "AND m.restaurant_id = c.restaurant_id " +

            "SET ci.quantity = ? " +

            "WHERE ci.cart_item_id = ? " +

            "AND ( ? <= ci.quantity OR " +
            "(r.status = 'ACTIVE' " +
            "AND m.is_available = TRUE))";

        try (Connection con = getConnection()) {

            con.setAutoCommit(false);

            try {

                int restaurantId = 0;

                try (PreparedStatement ps =
                         con.prepareStatement(getRestaurantSql)) {

                    ps.setInt(1, cartItemId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next()) {

                            restaurantId =
                                rs.getInt("restaurant_id");
                        }
                    }
                }

                if (restaurantId <= 0) {

                    con.rollback();

                    return false;
                }

                // Lock restaurant before updating quantity

                isRestaurantActive(con, restaurantId);

                boolean success;

                try (PreparedStatement ps =
                         con.prepareStatement(sql)) {

                    ps.setInt(1, quantity);
                    ps.setInt(2, cartItemId);
                    ps.setInt(3, quantity);

                    success = ps.executeUpdate() > 0;
                }

                if (success) {

                    con.commit();

                } else {

                    con.rollback();
                }

                return success;

            } catch (SQLException | RuntimeException e) {

                con.rollback();

                throw e;
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }


    // 8. REMOVE PARTICULAR CART ITEM

    @Override
    public boolean removeCartItem(int cartItemId) {

        String sql =
            "DELETE FROM cart_items " +
            "WHERE cart_item_id = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartItemId);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }


    // 9. CALCULATE TOTAL FOR A PARTICULAR CART

    @Override
    public BigDecimal calculateTotal(int cartId) {

        String sql =
            "SELECT COALESCE(" +
            "SUM(m.price * ci.quantity), 0) AS total " +

            "FROM cart_items ci " +

            "JOIN cart c " +
            "ON ci.cart_id = c.cart_id " +

            "JOIN menu m " +
            "ON ci.menu_id = m.menu_id " +
            "AND c.restaurant_id = m.restaurant_id " +

            "WHERE ci.cart_id = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return rs.getBigDecimal("total");
                }
            }

        } catch (SQLException e) {

            throw new IllegalStateException(
                "Unable to calculate cart total", e);
        }

        return BigDecimal.ZERO;
    }


    // 10. CLEAR ONLY THE SELECTED CART

    @Override
    public boolean clearCart(int cartId) {

        String sql =
            "DELETE FROM cart_items WHERE cart_id = ?";

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);

            ps.executeUpdate();

            return true;

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }


    // 11. REORDER PREVIOUSLY DELIVERED FOOD ITEMS

    @Override
    public ReorderResult reorderItems(
            int userId, int orderId) {

        if (userId <= 0 || orderId <= 0) {

            return new ReorderResult(
                false, 0, 0, 0,
                "Invalid order details");
        }

        String orderSql =
            "SELECT restaurant_id FROM orders " +
            "WHERE order_id = ? AND user_id = ? " +
            "AND order_status = 'DELIVERED'";

        String lockOrderSql =
            orderSql + " FOR UPDATE";

        String cartSql =
            "INSERT INTO cart (user_id, restaurant_id) " +
            "VALUES (?, ?) " +
            "ON DUPLICATE KEY UPDATE " +
            "cart_id = LAST_INSERT_ID(cart_id)";

        String getCartSql =
            "SELECT cart_id FROM cart " +
            "WHERE user_id = ? AND restaurant_id = ? " +
            "FOR UPDATE";

        String itemsSql =
            "SELECT oi.menu_id, oi.quantity, " +
            "m.restaurant_id, m.is_available, m.price " +
            "FROM order_items oi " +
            "JOIN menu m ON oi.menu_id = m.menu_id " +
            "WHERE oi.order_id = ? " +
            "ORDER BY oi.menu_id FOR UPDATE";

        String quantitySql =
            "SELECT quantity FROM cart_items " +
            "WHERE cart_id = ? AND menu_id = ? FOR UPDATE";

        String addItemSql =
            "INSERT INTO cart_items " +
            "(cart_id, menu_id, quantity) " +
            "VALUES (?, ?, ?) " +
            "ON DUPLICATE KEY UPDATE " +
            "quantity = LEAST(cart_items.quantity + ?, 99)";

        try (Connection con = getConnection()) {

            // START TRANSACTION

            con.setAutoCommit(false);

            try {

                int restaurantId = 0;
                int cartId = 0;
                int addedQuantity = 0;
                int skippedItems = 0;


                // 1. VERIFY ORDER OWNERSHIP AND STATUS

                try (PreparedStatement ps =
                         con.prepareStatement(orderSql)) {

                    ps.setInt(1, orderId);
                    ps.setInt(2, userId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next()) {

                            restaurantId =
                                rs.getInt("restaurant_id");
                        }
                    }
                }

                if (restaurantId <= 0) {

                    con.rollback();

                    return new ReorderResult(
                        false, 0, 0, 0,
                        "Order not found or not delivered");
                }


                // 2. CHECK AND LOCK RESTAURANT STATUS

                if (!isRestaurantActive(
                        con, restaurantId)) {

                    con.rollback();

                    return new ReorderResult(
                        false, 0, 0, 0,
                        "This restaurant is currently unavailable");
                }


                // 3. RECHECK AND LOCK THE ORDER

                try (PreparedStatement ps =
                         con.prepareStatement(lockOrderSql)) {

                    ps.setInt(1, orderId);
                    ps.setInt(2, userId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next() ||
                            rs.getInt("restaurant_id")
                                != restaurantId) {

                            con.rollback();

                            return new ReorderResult(
                                false, 0, 0, 0,
                                "Order is no longer eligible for reorder");
                        }
                    }
                }


                // 4. CREATE OR REUSE RESTAURANT CART

                try (PreparedStatement ps =
                         con.prepareStatement(cartSql)) {

                    ps.setInt(1, userId);
                    ps.setInt(2, restaurantId);

                    ps.executeUpdate();
                }


                // 5. RETRIEVE SELECTED CART ID

                try (PreparedStatement ps =
                         con.prepareStatement(getCartSql)) {

                    ps.setInt(1, userId);
                    ps.setInt(2, restaurantId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next()) {

                            cartId = rs.getInt("cart_id");
                        }
                    }
                }

                if (cartId <= 0) {

                    throw new SQLException(
                        "Unable to retrieve restaurant cart");
                }


                // 6. RETRIEVE PREVIOUSLY ORDERED FOOD ITEMS

                List<CartItem> reorderItems =
                        new ArrayList<>();

                try (PreparedStatement ps =
                         con.prepareStatement(itemsSql)) {

                    ps.setInt(1, orderId);

                    try (ResultSet rs = ps.executeQuery()) {

                        while (rs.next()) {

                            int menuId =
                                rs.getInt("menu_id");

                            int quantity =
                                rs.getInt("quantity");

                            int menuRestaurantId =
                                rs.getInt("restaurant_id");

                            boolean available =
                                rs.getBoolean("is_available");

                            BigDecimal price =
                                rs.getBigDecimal("price");


                            // SKIP INVALID OR UNAVAILABLE ITEMS

                            if (!available ||
                                menuRestaurantId != restaurantId ||
                                quantity <= 0 ||
                                price == null ||
                                price.signum() < 0) {

                                skippedItems++;

                                continue;
                            }

                            CartItem item = new CartItem();

                            item.setCartId(cartId);
                            item.setMenuId(menuId);
                            item.setQuantity(quantity);

                            reorderItems.add(item);
                        }
                    }
                }


                // 7. ADD AVAILABLE FOOD ITEMS

                try (PreparedStatement quantityPs =
                         con.prepareStatement(quantitySql);

                     PreparedStatement addPs =
                         con.prepareStatement(addItemSql)) {

                    for (int i = 0;
                         i < reorderItems.size(); i++) {

                        CartItem item = reorderItems.get(i);

                        int existingQuantity = 0;

                        quantityPs.setInt(1, cartId);

                        quantityPs.setInt(
                            2, item.getMenuId());

                        try (ResultSet rs =
                                 quantityPs.executeQuery()) {

                            if (rs.next()) {

                                existingQuantity =
                                    rs.getInt("quantity");
                            }
                        }


                        // MAXIMUM QUANTITY IS 99

                        int remainingQuantity =
                            Math.max(0, 99 - existingQuantity);

                        int quantityToAdd =
                            Math.min(item.getQuantity(),
                                     remainingQuantity);

                        if (quantityToAdd <= 0) {

                            skippedItems++;

                            continue;
                        }


                        // INSERT OR UPDATE FOOD ITEM

                        addPs.setInt(1, cartId);

                        addPs.setInt(
                            2, item.getMenuId());

                        addPs.setInt(3, quantityToAdd);

                        addPs.setInt(4, quantityToAdd);

                        int rows = addPs.executeUpdate();

                        if (rows <= 0) {

                            throw new SQLException(
                                "Unable to add reorder item");
                        }

                        addedQuantity += quantityToAdd;

                        if (quantityToAdd <
                                item.getQuantity()) {

                            skippedItems++;
                        }
                    }
                }


                // 8. CHECK WHETHER ANY FOOD WAS ADDED

                if (addedQuantity == 0) {

                    con.rollback();

                    return new ReorderResult(
                        false, 0, 0, skippedItems,
                        "No items could be added to your cart");
                }


                // 9. COMMIT TRANSACTION

                con.commit();

                String message;

                if (skippedItems > 0) {

                    message =
                        "Available items added. Some items " +
                        "were skipped or limited due to " +
                        "availability or quantity restrictions.";

                } else {

                    message =
                        "Previous order items added successfully";
                }

                return new ReorderResult(
                    true,
                    cartId,
                    addedQuantity,
                    skippedItems,
                    message
                );

            } catch (SQLException | RuntimeException e) {

                try {

                    con.rollback();

                } catch (SQLException rollbackError) {

                    e.addSuppressed(rollbackError);
                }

                e.printStackTrace();

                return new ReorderResult(
                    false, 0, 0, 0,
                    "Unable to reorder items. Please try again");
            }

        } catch (SQLException e) {

            e.printStackTrace();

            return new ReorderResult(
                false, 0, 0, 0,
                "Database error. Please try again");
        }
    }


    // 12. CONVERT RESULTSET INTO CART OBJECT

    private Cart mapCart(ResultSet rs)
            throws SQLException {

        Cart cart = new Cart();

        cart.setCartId(
            rs.getInt("cart_id"));

        cart.setUserId(
            rs.getInt("user_id"));

        cart.setRestaurantId(
            rs.getInt("restaurant_id"));

        cart.setCreatedAt(
            rs.getTimestamp("created_at"));

        return cart;
    }
}