package dao;

import java.util.List;
import java.math.BigDecimal;

import model.Cart;
import model.CartItem;
import model.ReorderResult;

public interface CartDAO {

    // Create a new restaurant-specific cart
    int createCart(Cart cart);

    // Get cart using user ID and restaurant ID
    Cart getCartByUserAndRestaurant(int userId, int restaurantId);

    // Get all carts belonging to a customer
    List<Cart> getCartsByUserId(int userId);

    // Get a particular cart belonging to a customer
    Cart getCartByIdAndUserId(int cartId, int userId);

    // Add food item to cart
    boolean addCartItem(CartItem cartItem);

    // Get all items in a particular cart
    List<CartItem> getCartItems(int cartId);

    // Update item quantity
    boolean updateQuantity(int cartItemId, int quantity);

    // Remove a particular item
    boolean removeCartItem(int cartItemId);

    // Calculate total amount of a particular cart
    BigDecimal calculateTotal(int cartId);

    // Remove all items from a particular cart
    boolean clearCart(int cartId);

    // Reorder previously delivered food items
    ReorderResult reorderItems(int userId, int orderId);
}