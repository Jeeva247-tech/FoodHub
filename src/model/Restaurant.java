package model;

public class Restaurant {

    private int restaurantId;
    private String restaurantName;
    private String description;
    private String address;
    private String phone;
    private String email;
    private String image;
    private String status = "ACTIVE";

    // Rating and Review fields
    private double averageRating;
    private int reviewCount;

    // Default constructor
    public Restaurant() {
    }

    // Parameterized constructor
    public Restaurant(String restaurantName,
                      String description,
                      String address,
                      String phone,
                      String email,
                      String image) {

        this.restaurantName = restaurantName;
        this.description = description;
        this.address = address;
        this.phone = phone;
        this.email = email;
        this.image = image;
    }

    // Getters and Setters

    public int getRestaurantId() {
        return restaurantId;
    }

    public void setRestaurantId(int restaurantId) {
        this.restaurantId = restaurantId;
    }

    public String getRestaurantName() {
        return restaurantName;
    }

    public void setRestaurantName(String restaurantName) {
        this.restaurantName = restaurantName;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getImage() {
        return image;
    }

    public void setImage(String image) {
        this.image = image;
    }

    // Average Rating

    public double getAverageRating() {
        return averageRating;
    }

    public void setAverageRating(double averageRating) {
        this.averageRating = averageRating;
    }

    // Review Count

    public int getReviewCount() {
        return reviewCount;
    }

    public void setReviewCount(int reviewCount) {
        this.reviewCount = reviewCount;
    }
    public String getStatus() {
    return status;
}

public void setStatus(String status) {
    this.status = status;
}

public boolean isActive() {
    return "ACTIVE".equals(status);
}
}