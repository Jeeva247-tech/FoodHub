package db;

import java.sql.Connection;
import java.sql.DriverManager;
import java.util.Properties;
import java.io.FileInputStream;
import java.nio.file.Path;

public class DBConnection {

    public static Connection getConnection() {

        Properties properties = new Properties();

        String filePath = Path.of(
            System.getProperty("user.home"),
            "db.properties"
        ).toString();

        System.out.println("NEW DB CONFIGURATION LOADED");
        System.out.println("Config path: " + filePath);

        try (FileInputStream fis =
                new FileInputStream(filePath)) {

            properties.load(fis);

            String url = properties.getProperty("db.url");
            String user = properties.getProperty("db.user");
            String password = properties.getProperty("db.password");

            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection con = DriverManager.getConnection(
                url, user, password
            );

            System.out.println("Database connected successfully!");

            return con;

        } catch (Exception e) {

            System.out.println("Database connection failed!");
            System.out.println("Error: " + e.getMessage());
        }

        return null;
    }
}