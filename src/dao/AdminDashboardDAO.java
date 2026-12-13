package dao;

import java.util.List;
import java.util.Map;
import java.time.LocalDate;
import java.sql.SQLException;

import model.DashboardStats;
import model.Order;

public interface AdminDashboardDAO {

    DashboardStats getDashboardStats() throws SQLException;

    Map<LocalDate, Integer> getWeeklyOrders() throws SQLException;

    List<Order> getRecentOrders() throws SQLException;

}