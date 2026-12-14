package model;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

/** Temporary representation of one CSV record during preview/import. */
public class ImportRow implements Serializable {
    private static final long serialVersionUID = 1L;
    private int rowNumber;
    private String name;
    private String phone;
    private String email;
    private String address;
    private boolean favorite;
    private String groupName;
    private boolean valid;
    private boolean duplicate;
    private boolean selected;
    private List<String> errors = new ArrayList<>();

    public ImportRow() { }

    public int getRowNumber() { return rowNumber; }
    public void setRowNumber(int rowNumber) { this.rowNumber = rowNumber; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    public boolean isFavorite() { return favorite; }
    public void setFavorite(boolean favorite) { this.favorite = favorite; }
    public String getGroupName() { return groupName; }
    public void setGroupName(String groupName) { this.groupName = groupName; }
    public boolean isValid() { return valid; }
    public void setValid(boolean valid) { this.valid = valid; }
    public boolean isDuplicate() { return duplicate; }
    public void setDuplicate(boolean duplicate) { this.duplicate = duplicate; }
    public boolean isSelected() { return selected; }
    public void setSelected(boolean selected) { this.selected = selected; }
    public List<String> getErrors() { return errors; }
    public void setErrors(List<String> errors) {
        this.errors = errors == null ? new ArrayList<>() : new ArrayList<>(errors);
    }
    public void addError(String error) {
        if (error != null && !error.trim().isEmpty()) errors.add(error);
        valid = false;
    }
    public String getErrorMessage() { return String.join("; ", errors); }
}
