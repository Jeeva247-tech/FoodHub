package dao;

import java.util.List;
import java.sql.SQLException;

import model.CustomerDetails;
import model.Order;

public interface AdminCustomerDAO {

    // 1. Get all registered customers

    List<CustomerDetails> getAllCustomers()
            throws SQLException;


    // 2. Search customers

    List<CustomerDetails> searchCustomers(String keyword)
            throws SQLException;


    // 3. Get particular customer details

    CustomerDetails getCustomerById(int userId)
            throws SQLException;


    // 4. Get particular customer's order history

    List<Order> getCustomerOrders(int userId)
            throws SQLException;

}