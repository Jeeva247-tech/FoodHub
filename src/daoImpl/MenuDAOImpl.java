package daoImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import dao.MenuDAO;
import db.DBConnection;
import model.Menu;

public class MenuDAOImpl implements MenuDAO {

    // 1. Get all food items
    @Override
    public List<Menu> getAllMenus() {

        List<Menu> menus = new ArrayList<>();

        String sql = "SELECT * FROM menu";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                menus.add(mapMenu(rs));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return menus;
    }

    // 2. Get food items by restaurant ID
    @Override
    public List<Menu> getMenusByRestaurantId(int restaurantId) {

        List<Menu> menus = new ArrayList<>();

        String sql = "SELECT * FROM menu WHERE restaurant_id = ? AND is_available = true";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, restaurantId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    menus.add(mapMenu(rs));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return menus;
    }

    // 3. Get a single food item
    @Override
    public Menu getMenuById(int menuId) {

        String sql = "SELECT * FROM menu WHERE menu_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, menuId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return mapMenu(rs);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return null;
    }

    // 4. Add a new food item
    @Override
    public boolean addMenu(Menu menu) {

        String sql = "INSERT INTO menu "
                + "(restaurant_id, item_name, description, "
                + "price, image, category, is_available) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, menu.getRestaurantId());
            ps.setString(2, menu.getItemName());
            ps.setString(3, menu.getDescription());
            ps.setDouble(4, menu.getPrice());
            ps.setString(5, menu.getImage());
            ps.setString(6, menu.getCategory());
            ps.setBoolean(7, menu.isAvailable());

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // 5. Update food item details
    @Override
    public boolean updateMenu(Menu menu) {

        String sql = "UPDATE menu SET item_name = ?, "
                + "description = ?, price = ?, image = ?, "
                + "category = ?, is_available = ? "
                + "WHERE menu_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, menu.getItemName());
            ps.setString(2, menu.getDescription());
            ps.setDouble(3, menu.getPrice());
            ps.setString(4, menu.getImage());
            ps.setString(5, menu.getCategory());
            ps.setBoolean(6, menu.isAvailable());
            ps.setInt(7, menu.getMenuId());

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // 6. Remove food item from customer menu
    @Override
    public boolean deleteMenu(int menuId) {

        String sql = "UPDATE menu SET is_available = false "
                + "WHERE menu_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, menuId);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // 7. Convert MySQL records into Java objects
    private Menu mapMenu(ResultSet rs) throws Exception {

        Menu menu = new Menu();

        menu.setMenuId(rs.getInt("menu_id"));
        menu.setRestaurantId(rs.getInt("restaurant_id"));
        menu.setItemName(rs.getString("item_name"));
        menu.setDescription(rs.getString("description"));
        menu.setPrice(rs.getDouble("price"));
        menu.setImage(rs.getString("image"));
        menu.setCategory(rs.getString("category"));
        menu.setAvailable(rs.getBoolean("is_available"));

        return menu;
    }
}