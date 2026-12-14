package service;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.regex.Pattern;

import model.User;
import utils.PasswordUtil;
import utils.UserFileHandler;

public class UserService {

    private final List<User> users;

    private static final Pattern EMAIL_PATTERN =
            Pattern.compile(
                    "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
            );

    public UserService() {
        users = UserFileHandler.loadUsers();
    }

    // =====================================================
    // USER REGISTRATION
    // =====================================================

    public synchronized User registerUser(
            String fullName,
            String email,
            String password) {

        if (fullName == null || email == null || password == null) {
            return null;
        }

        fullName = fullName.trim();
        email = email.trim().toLowerCase();

        if (fullName.length() < 2 || fullName.length() > 60) {
            return null;
        }

        if (!EMAIL_PATTERN.matcher(email).matches()) {
            return null;
        }

        if (password.length() < 8 || password.length() > 128) {
            return null;
        }

        if (findByEmail(email) != null) {
            return null;
        }

        String passwordHash =
                PasswordUtil.hashPassword(password);

        User user = new User(
                UUID.randomUUID().toString(),
                fullName,
                email,
                passwordHash
        );

        users.add(user);

        if (!UserFileHandler.saveUsers(users)) {
            users.remove(user);
            return null;
        }

        return user;
    }

    // =====================================================
    // USER LOGIN
    // =====================================================

    public synchronized User loginUser(
            String email,
            String password) {

        if (email == null || password == null) {
            return null;
        }

        User user = findByEmail(
                email.trim().toLowerCase()
        );

        if (user == null) {
            return null;
        }

        if (!PasswordUtil.verifyPassword(
                password,
                user.getPasswordHash())) {

            return null;
        }

        return user;
    }

    // =====================================================
    // FIND USER BY EMAIL
    // =====================================================

    public synchronized User findByEmail(String email) {

        if (email == null) {
            return null;
        }

        for (User user : users) {

            if (user.getEmail().equalsIgnoreCase(email.trim())) {
                return user;
            }
        }

        return null;
    }

    // =====================================================
    // FIND USER BY ID
    // =====================================================

    public synchronized User findById(String userId) {

        if (userId == null) {
            return null;
        }

        for (User user : users) {

            if (user.getUserId().equals(userId)) {
                return user;
            }
        }

        return null;
    }

    // =====================================================
    // PHASE 5 - UPDATE PROFILE
    // =====================================================

    public synchronized String updateProfile(
            String userId,
            String fullName,
            String email) {

        if (userId == null || fullName == null || email == null) {
            return "Please fill in all fields.";
        }

        fullName = fullName.trim();
        email = email.trim().toLowerCase();

        if (fullName.length() < 2 || fullName.length() > 60) {
            return "Name must contain 2 to 60 characters.";
        }

        if (!EMAIL_PATTERN.matcher(email).matches()) {
            return "Please enter a valid email address.";
        }

        User user = findById(userId);

        if (user == null) {
            return "User account not found.";
        }

        // Check whether another account already uses this email.
        User existingUser = findByEmail(email);

        if (existingUser != null
                && !existingUser.getUserId().equals(userId)) {

            return "This email address is already registered.";
        }

        // Store old values for rollback.
        String oldName = user.getFullName();
        String oldEmail = user.getEmail();

        user.setFullName(fullName);
        user.setEmail(email);

        if (!UserFileHandler.saveUsers(users)) {

            // Restore original values if saving fails.
            user.setFullName(oldName);
            user.setEmail(oldEmail);

            return "Unable to save profile changes. Please try again.";
        }

        return null;
    }

    // =====================================================
    // PHASE 5 - CHANGE PASSWORD
    // =====================================================

    public synchronized String changePassword(
            String userId,
            String currentPassword,
            String newPassword,
            String confirmPassword) {

        if (userId == null
                || currentPassword == null
                || newPassword == null
                || confirmPassword == null) {

            return "Please fill in all password fields.";
        }

        User user = findById(userId);

        if (user == null) {
            return "User account not found.";
        }

        // Verify current password.
        if (!PasswordUtil.verifyPassword(
                currentPassword,
                user.getPasswordHash())) {

            return "Current password is incorrect.";
        }

        if (newPassword.length() < 8
                || newPassword.length() > 128) {

            return "New password must contain 8 to 128 characters.";
        }

        if (!newPassword.equals(confirmPassword)) {

            return "New password and confirm password do not match.";
        }

        if (currentPassword.equals(newPassword)) {

            return "New password must be different from current password.";
        }

        // Generate a fresh secure password hash.
        String oldPasswordHash = user.getPasswordHash();

        String newPasswordHash =
                PasswordUtil.hashPassword(newPassword);

        user.setPasswordHash(newPasswordHash);

        if (!UserFileHandler.saveUsers(users)) {

            // Restore old hash if saving fails.
            user.setPasswordHash(oldPasswordHash);

            return "Unable to update password. Please try again.";
        }

        return null;
    }

    // =====================================================
    // USER COUNT
    // =====================================================

    public synchronized int getUserCount() {
        return users.size();
    }
}