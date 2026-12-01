package dao;

import java.util.List;
import java.math.BigDecimal;

import model.Cart;
import model.CartItem;

public interface CartDAO {

    // Create a new cart
    int createCart(Cart cart);

    // Get cart using user ID
    Cart getCartByUserId(int userId);

    // Add food item to cart
    boolean addCartItem(CartItem cartItem);

    // Get all items in a cart
    List<CartItem> getCartItems(int cartId);

    // Update item quantity
    boolean updateQuantity(int cartItemId, int quantity);

    // Remove a particular item
    boolean removeCartItem(int cartItemId);

    // Calculate total amount
    BigDecimal calculateTotal(int cartId);

    // Remove all items from cart
    boolean clearCart(int cartId);
}