package daoImpl;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.math.BigDecimal;

import dao.CartDAO;
import db.DBConnection;
import model.Cart;
import model.CartItem;

public class CartDAOImpl implements CartDAO {

    // 1. Create Cart

    @Override
    public int createCart(Cart cart) {

        String sql = "INSERT INTO cart (user_id) VALUES (?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                 sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, cart.getUserId());

            ps.executeUpdate();

            try (ResultSet rs = ps.getGeneratedKeys()) {

                if (rs.next()) {
                    return rs.getInt(1);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return 0;
    }


    // 2. Get Cart By User ID

    @Override
    public Cart getCartByUserId(int userId) {

        String sql = "SELECT * FROM cart WHERE user_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    Cart cart = new Cart();

                    cart.setCartId(rs.getInt("cart_id"));
                    cart.setUserId(rs.getInt("user_id"));
                    cart.setCreatedAt(rs.getTimestamp("created_at"));

                    return cart;
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return null;
    }


    // 3. Add Food Item To Cart

    @Override
    public boolean addCartItem(CartItem cartItem) {

        if (cartItem.getQuantity() <= 0) {
            return false;
        }

        String sql =
            "INSERT INTO cart_items (cart_id, menu_id, quantity) " +
            "SELECT c.cart_id, m.menu_id, ? " +
            "FROM cart c CROSS JOIN menu m " +
            "WHERE c.cart_id = ? AND m.menu_id = ? " +
            "AND m.is_available = TRUE " +
            "ON DUPLICATE KEY UPDATE " +
            "quantity = cart_items.quantity + ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartItem.getQuantity());
            ps.setInt(2, cartItem.getCartId());
            ps.setInt(3, cartItem.getMenuId());
            ps.setInt(4, cartItem.getQuantity());

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return false;
    }


    // 4. Get All Cart Items From Multiple Restaurants

    @Override
    public List<CartItem> getCartItems(int cartId) {

        List<CartItem> items = new ArrayList<>();

        String sql =
            "SELECT ci.cart_item_id, ci.cart_id, " +
            "ci.menu_id, ci.quantity, " +
            "m.item_name, m.image, m.price, " +
            "m.restaurant_id, r.restaurant_name " +
            "FROM cart_items ci " +
            "JOIN menu m ON ci.menu_id = m.menu_id " +
            "JOIN restaurants r " +
            "ON m.restaurant_id = r.restaurant_id " +
            "WHERE ci.cart_id = ? " +
            "ORDER BY r.restaurant_id, ci.cart_item_id";

        try (Connection con = DBConnection.getConnection();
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

                    // Restaurant Details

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


    // 5. Update Quantity

    @Override
    public boolean updateQuantity(int cartItemId, int quantity) {

        if (quantity <= 0) {
            return false;
        }

        String sql =
            "UPDATE cart_items SET quantity = ? " +
            "WHERE cart_item_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, quantity);
            ps.setInt(2, cartItemId);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return false;
    }


    // 6. Remove Cart Item

    @Override
    public boolean removeCartItem(int cartItemId) {

        String sql =
            "DELETE FROM cart_items WHERE cart_item_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartItemId);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return false;
    }


    // 7. Calculate Total Amount

    @Override
    public BigDecimal calculateTotal(int cartId) {

        String sql =
            "SELECT COALESCE(SUM(m.price * ci.quantity), 0) AS total " +
            "FROM cart_items ci " +
            "JOIN menu m ON ci.menu_id = m.menu_id " +
            "WHERE ci.cart_id = ?";

        try (Connection con = DBConnection.getConnection();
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


    // 8. Clear Cart

    @Override
    public boolean clearCart(int cartId) {

        String sql =
            "DELETE FROM cart_items WHERE cart_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, cartId);

            ps.executeUpdate();

            return true;

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return false;
    }
}