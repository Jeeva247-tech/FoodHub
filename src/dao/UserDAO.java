package dao;

import model.User;

public interface UserDAO {

    boolean registerUser(User user);

    User getUserByEmail(String email);

    boolean loginUser(String email, String password);

    User getUserById(int userId);

    boolean updateProfile(User user);

    boolean changePassword(int userId,
                           String oldPassword,
                           String newPassword);
}