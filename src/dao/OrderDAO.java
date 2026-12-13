package dao;

import java.util.List;

import model.Order;
import model.OrderItem;

public interface OrderDAO {

    // Place order from selected restaurant cart

    List<Integer> placeOrder(int userId,
                             int cartId,
                             String customerName,
                             String customerPhone,
                             String deliveryAddress,
                             String paymentMethod);

    // Get a particular order

    Order getOrderById(int orderId, int userId);

    // Get all orders of a customer

    List<Order> getOrdersByUserId(int userId);

    // Get all orders of a restaurant

    List<Order> getOrdersByRestaurantId(int restaurantId);

    // Get individual food items of an order

    List<OrderItem> getOrderItems(int orderId, int userId);

    // Update order status

    boolean updateOrderStatus(int orderId,
                              int restaurantId,
                              String orderStatus);

    // Cancel customer order

    boolean cancelOrder(int orderId, int userId);
}