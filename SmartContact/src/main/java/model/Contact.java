package model;

import java.io.Serializable;

public class Contact implements Serializable {

    private static final long serialVersionUID = 1L;

    private int contactId;
    private String name;
    private String phoneNumber;
    private String email;
    private String address;
    private boolean favorite;
    private String groupName;

    // Phase 6: Timestamp fields
    private long createdAt;
    private long updatedAt;

    // Constructor without group
    public Contact(int contactId, String name, String phoneNumber,
                   String email, String address) {

        this(contactId, name, phoneNumber, email, address, "Others");
    }

    // Constructor with group
    public Contact(int contactId, String name, String phoneNumber,
                   String email, String address, String groupName) {

        this.contactId = contactId;
        this.name = name;
        this.phoneNumber = phoneNumber;
        this.email = email;
        this.address = address;
        this.favorite = false;

        setGroupName(groupName);

        // Record creation and update time
        long currentTime = System.currentTimeMillis();

        this.createdAt = currentTime;
        this.updatedAt = currentTime;
    }

    public int getContactId() {
        return contactId;
    }

    public String getName() {
        return name;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }

    public String getEmail() {
        return email;
    }

    public String getAddress() {
        return address;
    }

    public boolean isFavorite() {
        return favorite;
    }

    public String getGroupName() {
        return (groupName == null || groupName.trim().isEmpty())
                ? "Others" : groupName;
    }

    // Phase 6 getters
    public long getCreatedAt() {
        return createdAt;
    }

    public long getUpdatedAt() {
        return updatedAt;
    }

    // Existing setters
    public void setName(String name) {
        this.name = name;
    }

    public void setPhoneNumber(String phoneNumber) {
        this.phoneNumber = phoneNumber;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public void setFavorite(boolean favorite) {
        this.favorite = favorite;
    }

    public void setGroupName(String groupName) {
        this.groupName =
                (groupName == null || groupName.trim().isEmpty())
                ? "Others" : groupName.trim();
    }

    // Phase 6 setters
    public void setCreatedAt(long createdAt) {
        this.createdAt = createdAt;
    }

    public void setUpdatedAt(long updatedAt) {
        this.updatedAt = updatedAt;
    }
}