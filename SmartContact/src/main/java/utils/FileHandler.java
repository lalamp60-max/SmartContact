package utils;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.List;

import model.Contact;

public class FileHandler {

    // Main application data directory
    private static final String DIRECTORY_PATH =
            System.getProperty("user.home")
            + File.separator + "SmartContactData";

    // Existing global contacts file
    // Preserved for backward compatibility
    private static final String LEGACY_FILE_PATH =
            DIRECTORY_PATH + File.separator + "contacts.dat";

    // New user-wise storage directory
    private static final String USERS_DIRECTORY =
            DIRECTORY_PATH + File.separator + "users";


    // =====================================================
    // EXISTING METHOD - PRESERVED
    // =====================================================

    /**
     * Saves contacts into the existing global contacts file.
     * This method is retained so existing project code
     * continues working until user-wise integration.
     */
    public static synchronized void saveContacts(
            List<Contact> contacts) {

        saveToFile(
                new File(LEGACY_FILE_PATH),
                contacts
        );
    }


    /**
     * Loads contacts from the existing global contacts file.
     */
    public static synchronized List<Contact> loadContacts() {

        return loadFromFile(
                new File(LEGACY_FILE_PATH)
        );
    }


    // =====================================================
    // NEW USER-WISE STORAGE METHODS
    // =====================================================

    /**
     * Saves contacts belonging to a particular user.
     */
    public static synchronized void saveContacts(
            String userId,
            List<Contact> contacts) {

        validateUserId(userId);

        File userDirectory = getUserDirectory(userId);

        File contactsFile = new File(
                userDirectory,
                "contacts.dat"
        );

        saveToFile(contactsFile, contacts);
    }


    /**
     * Loads contacts belonging to a particular user.
     */
    public static synchronized List<Contact> loadContacts(
            String userId) {

        validateUserId(userId);

        File userDirectory = getUserDirectory(userId);

        File contactsFile = new File(
                userDirectory,
                "contacts.dat"
        );

        return loadFromFile(contactsFile);
    }


    // =====================================================
    // LEGACY DATA MIGRATION SUPPORT
    // =====================================================

    /**
     * Checks whether old global contacts exist.
     */
    public static synchronized boolean legacyContactsExist() {

        return new File(LEGACY_FILE_PATH).exists();
    }


    /**
     * Checks whether a user already has a contacts file.
     */
    public static synchronized boolean userContactsExist(
            String userId) {

        validateUserId(userId);

        File contactsFile = new File(
                getUserDirectory(userId),
                "contacts.dat"
        );

        return contactsFile.exists();
    }


    /**
     * Copies existing global contacts into a user's storage.
     *
     * The original contacts.dat is NOT deleted or modified.
     *
     * This method must be called only after an explicit
     * migration decision.
     */
    public static synchronized boolean migrateLegacyContacts(
            String userId) {

        validateUserId(userId);

        File legacyFile = new File(LEGACY_FILE_PATH);

        if (!legacyFile.exists()) {
            return false;
        }

        File userFile = new File(
                getUserDirectory(userId),
                "contacts.dat"
        );

        // Never overwrite existing user contacts.
        if (userFile.exists()) {
            return false;
        }

        List<Contact> legacyContacts =
                loadFromFile(legacyFile);

        if (!saveToFile(userFile, legacyContacts)) {
            return false;
        }

        System.out.println(
                "Legacy contacts copied successfully for user: "
                + userId
        );

        return true;
    }


    // =====================================================
    // INTERNAL FILE HANDLING
    // =====================================================

    /**
     * Creates and returns a user's storage directory.
     */
    private static File getUserDirectory(String userId) {

        validateUserId(userId);

        File usersDirectory = new File(USERS_DIRECTORY);

        if (!usersDirectory.exists()
                && !usersDirectory.mkdirs()) {

            throw new IllegalStateException(
                    "Unable to create users directory."
            );
        }

        File userDirectory = new File(
                usersDirectory,
                userId
        );

        if (!userDirectory.exists()
                && !userDirectory.mkdirs()) {

            throw new IllegalStateException(
                    "Unable to create user directory."
            );
        }

        return userDirectory;
    }


    /**
     * Validates user ID to prevent unsafe file paths.
     */
    private static void validateUserId(String userId) {

        if (userId == null
                || !userId.matches(
                        "[a-zA-Z0-9_-]{1,100}"
                )) {

            throw new IllegalArgumentException(
                    "Invalid user ID."
            );
        }
    }


    /**
     * Saves contacts safely using a temporary file.
     */
    private static synchronized boolean saveToFile(
            File file,
            List<Contact> contacts) {

        if (contacts == null) {
            throw new IllegalArgumentException(
                    "Contacts list cannot be null."
            );
        }

        File parentDirectory = file.getParentFile();

        if (!parentDirectory.exists()
                && !parentDirectory.mkdirs()) {

            System.out.println(
                    "Unable to create storage directory."
            );

            return false;
        }

        File temporaryFile = new File(
                parentDirectory,
                file.getName() + ".tmp"
        );

        try {

            // Write new data into temporary file first.
            try (ObjectOutputStream output =
                    new ObjectOutputStream(
                            new FileOutputStream(temporaryFile))) {

                output.writeObject(
                        new ArrayList<>(contacts)
                );
            }

            // Replace original file only after successful write.
            try {

                Files.move(
                        temporaryFile.toPath(),
                        file.toPath(),
                        StandardCopyOption.REPLACE_EXISTING,
                        StandardCopyOption.ATOMIC_MOVE
                );

            } catch (java.nio.file.AtomicMoveNotSupportedException e) {

                Files.move(
                        temporaryFile.toPath(),
                        file.toPath(),
                        StandardCopyOption.REPLACE_EXISTING
                );
            }

            System.out.println(
                    "Contacts saved successfully: "
                    + file.getAbsolutePath()
            );

            return true;

        } catch (Exception e) {

            System.out.println(
                    "Error while saving contacts!"
            );

            e.printStackTrace();

            try {
                Files.deleteIfExists(temporaryFile.toPath());
            } catch (Exception ignored) {
            }

            return false;
        }
    }


    /**
     * Loads contacts from a specified file.
     */
    private static synchronized List<Contact> loadFromFile(
            File file) {

        List<Contact> contacts = new ArrayList<>();

        if (!file.exists()) {
            return contacts;
        }

        try (ObjectInputStream input =
                new ObjectInputStream(
                        new FileInputStream(file))) {

            Object object = input.readObject();

            if (!(object instanceof List<?>)) {

                throw new IllegalStateException(
                        "Invalid contacts data format."
                );
            }

            List<?> savedContacts = (List<?>) object;

            for (Object item : savedContacts) {

                if (item instanceof Contact) {

                    contacts.add((Contact) item);
                }
            }

            System.out.println(
                    "Contacts loaded successfully: "
                    + file.getAbsolutePath()
            );

        } catch (Exception e) {

            System.out.println(
                    "Error while loading contacts!"
            );

            e.printStackTrace();
        }

        return contacts;
    }
}