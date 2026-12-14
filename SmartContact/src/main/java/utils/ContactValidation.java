package utils;

import java.util.regex.Pattern;

public class ContactValidation {

    private static final Pattern PHONE_PATTERN =
        Pattern.compile("^[0-9+()\\- ]{7,20}$");

    private static final Pattern EMAIL_PATTERN =
        Pattern.compile(
            "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        );

    public static String validate(
            String name,
            String phone,
            String email,
            String address) {

        if (name == null || name.trim().isEmpty()) {
            return "Name is required.";
        }

        if (name.trim().length() > 100) {
            return "Name must not exceed 100 characters.";
        }

        if (phone == null || phone.trim().isEmpty()) {
            return "Phone number is required.";
        }

        if (!PHONE_PATTERN.matcher(phone.trim()).matches()) {
            return "Enter a valid phone number (7-20 characters).";
        }

        if (email != null && !email.trim().isEmpty()) {

            if (email.trim().length() > 150 ||
                !EMAIL_PATTERN.matcher(email.trim()).matches()) {

                return "Enter a valid email address.";
            }
        }

        if (address != null && address.length() > 500) {
            return "Address must not exceed 500 characters.";
        }

        return null;
    }
}