package dao;

import java.util.List;
import java.sql.SQLException;

import model.Order;
import model.OrderItem;

public interface AdminOrderDAO {

    // 1. Retrieve all orders

    List<Order> getAllOrders()
            throws SQLException;


    // 2. Search and filter orders

    List<Order> filterOrders(String keyword, String status)
            throws SQLException;


    // 3. Retrieve a particular order

    Order getOrderById(int orderId)
            throws SQLException;


    // 4. Retrieve items belonging to an order

    List<OrderItem> getOrderItems(int orderId)
            throws SQLException;


    // 5. Update order status

    boolean updateOrderStatus(int orderId,
                              String currentStatus,
                              String newStatus)
            throws SQLException;

}