package daoImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.nio.charset.StandardCharsets;

import org.mindrot.jbcrypt.BCrypt;

import dao.UserDAO;
import db.DBConnection;
import model.User;

public class UserDAOImpl implements UserDAO {

    // 1. REGISTER USER

    @Override
    public boolean registerUser(User user) {

        String sql = "INSERT INTO users "
                + "(name, email, phone, password, role) "
                + "VALUES (?, ?, ?, ?, ?)";

        try {

            String hashedPassword = BCrypt.hashpw(
                user.getPassword(),
                BCrypt.gensalt(12)
            );

            try (Connection con = DBConnection.getConnection()) {

                if (con == null) {
                    return false;
                }

                try (PreparedStatement ps = con.prepareStatement(sql)) {

                    ps.setString(1, user.getName());
                    ps.setString(2, user.getEmail());
                    ps.setString(3, user.getPhone());
                    ps.setString(4, hashedPassword);
                    ps.setString(5, user.getRole());

                    return ps.executeUpdate() > 0;
                }
            }

        } catch (Exception e) {

            e.printStackTrace();
        }

        return false;
    }


    // 2. GET USER BY EMAIL

    @Override
    public User getUserByEmail(String email) {

        String sql = "SELECT * FROM users WHERE email = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return null;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, email);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        User user = new User();

                        user.setUserId(rs.getInt("user_id"));
                        user.setName(rs.getString("name"));
                        user.setEmail(rs.getString("email"));
                        user.setPhone(rs.getString("phone"));
                        user.setPassword(rs.getString("password"));
                        user.setRole(rs.getString("role"));
                        user.setCreatedAt(rs.getTimestamp("created_at"));

                        return user;
                    }
                }
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return null;
    }


    // 3. LOGIN USER

    @Override
    public boolean loginUser(String email, String password) {

        User user = getUserByEmail(email);

        if (user == null || password == null) {

            return false;
        }

        String storedHash = user.getPassword();

        if (storedHash == null) {

            return false;
        }

        try {

            return BCrypt.checkpw(password, storedHash);

        } catch (IllegalArgumentException e) {

            return false;
        }
    }


    // 4. GET USER BY ID

    @Override
    public User getUserById(int userId) {

        String sql = "SELECT user_id, name, email, phone, "
                   + "role, created_at FROM users "
                   + "WHERE user_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {

                return null;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        User user = new User();

                        user.setUserId(rs.getInt("user_id"));
                        user.setName(rs.getString("name"));
                        user.setEmail(rs.getString("email"));
                        user.setPhone(rs.getString("phone"));
                        user.setRole(rs.getString("role"));
                        user.setCreatedAt(rs.getTimestamp("created_at"));

                        return user;
                    }
                }
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return null;
    }


    // 5. UPDATE CUSTOMER PROFILE

    @Override
    public boolean updateProfile(User user) {

        String sql = "UPDATE users "
                   + "SET name = ?, email = ?, phone = ? "
                   + "WHERE user_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {

                return false;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, user.getName());
                ps.setString(2, user.getEmail());
                ps.setString(3, user.getPhone());
                ps.setInt(4, user.getUserId());

                int rows = ps.executeUpdate();

                if (rows > 0) {

                    System.out.println(
                        "Profile updated successfully!");

                    return true;
                }
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }


    // 6. CHANGE PASSWORD

    @Override
    public boolean changePassword(int userId,
                                  String oldPassword,
                                  String newPassword) {

        // Validate password

        if (oldPassword == null ||
            newPassword == null ||
            newPassword.length() < 8 ||
            newPassword.getBytes(StandardCharsets.UTF_8).length > 72) {

            return false;
        }

        String selectSql = "SELECT password FROM users "
                         + "WHERE user_id = ?";

        String updateSql = "UPDATE users SET password = ? "
                         + "WHERE user_id = ? AND password = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {

                return false;
            }

            String storedPassword;

            // Retrieve existing password

            try (PreparedStatement ps =
                     con.prepareStatement(selectSql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {

                        return false;
                    }

                    storedPassword = rs.getString("password");
                }
            }

            // Verify old password

            if (storedPassword == null ||
                !BCrypt.checkpw(oldPassword, storedPassword)) {

                System.out.println("Incorrect old password!");

                return false;
            }

            // Hash new password

            String hashedPassword = BCrypt.hashpw(
                newPassword,
                BCrypt.gensalt(12)
            );

            // Update password

            try (PreparedStatement ps =
                     con.prepareStatement(updateSql)) {

                ps.setString(1, hashedPassword);
                ps.setInt(2, userId);
                ps.setString(3, storedPassword);

                int rows = ps.executeUpdate();

                if (rows > 0) {

                    System.out.println(
                        "Password changed successfully!");

                    return true;
                }
            }

        } catch (SQLException | IllegalArgumentException e) {

            e.printStackTrace();
        }

        return false;
    }
}