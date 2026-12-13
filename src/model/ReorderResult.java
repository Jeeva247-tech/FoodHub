package model;

public class ReorderResult {

    private boolean success;
    private int cartId;
    private int addedQuantity;
    private int skippedItems;
    private String message;

    // Constructor

    public ReorderResult(boolean success, int cartId,
                         int addedQuantity, int skippedItems,
                         String message) {

        this.success = success;
        this.cartId = cartId;
        this.addedQuantity = addedQuantity;
        this.skippedItems = skippedItems;
        this.message = message;
    }

    // Getters

    public boolean isSuccess() {
        return success;
    }

    public int getCartId() {
        return cartId;
    }

    public int getAddedQuantity() {
        return addedQuantity;
    }

    public int getSkippedItems() {
        return skippedItems;
    }

    public String getMessage() {
        return message;
    }
}