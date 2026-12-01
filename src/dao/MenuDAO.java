package dao;

import java.util.List;
import model.Menu;

public interface MenuDAO {

    List<Menu> getAllMenus();

    List<Menu> getMenusByRestaurantId(int restaurantId);

    Menu getMenuById(int menuId);

    boolean addMenu(Menu menu);

    boolean updateMenu(Menu menu);

    boolean deleteMenu(int menuId);
}