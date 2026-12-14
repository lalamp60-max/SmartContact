package utils;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class GroupFileHandler {

    // =====================================================
    // EXISTING STORAGE - PRESERVED
    // =====================================================

    private static final String DIRECTORY_PATH =
            System.getProperty("user.home")
            + File.separator + "SmartContactData";

    private static final String FILE_PATH =
            DIRECTORY_PATH + File.separator + "groups.dat";


    // =====================================================
    // NEW USER-WISE STORAGE
    // =====================================================

    private static final String USERS_DIRECTORY =
            DIRECTORY_PATH + File.separator + "users";


    // =====================================================
    // DEFAULT GROUPS - EXISTING FEATURE PRESERVED
    // =====================================================

    private static final List<String> DEFAULT_GROUPS =
            Arrays.asList(
                    "Family",
                    "Friends",
                    "Work",
                    "College",
                    "Others"
            );


    // =====================================================
    // EXISTING METHOD - PRESERVED
    // =====================================================

    /**
     * Loads groups from the existing global groups.dat file.
     * Existing functionality is retained for compatibility.
     */
    public static synchronized List<String> loadGroups() {

        List<String> groups =
                new ArrayList<>(DEFAULT_GROUPS);

        File file = new File(FILE_PATH);

        if (!file.exists()) {
            saveGroups(groups);
            return groups;
        }

        try (ObjectInputStream input =
                new ObjectInputStream(
                        new FileInputStream(file))) {

            Object object = input.readObject();

            if (object instanceof List<?>) {

                List<?> savedGroups = (List<?>) object;

                for (Object item : savedGroups) {

                    if (item instanceof String) {

                        String group = ((String) item).trim();

                        if (!group.isEmpty()
                                && !containsIgnoreCase(groups, group)) {

                            groups.add(group);
                        }
                    }
                }
            }

        } catch (Exception e) {

            System.out.println("Error loading groups:");
            e.printStackTrace();
        }

        saveGroups(groups);

        return groups;
    }


    /**
     * Saves groups into the existing global groups.dat file.
     */
    public static synchronized void saveGroups(
            List<String> groups) {

        saveToFile(
                new File(FILE_PATH),
                groups
        );
    }


    // =====================================================
    // NEW USER-WISE GROUP METHODS
    // =====================================================

    /**
     * Loads groups belonging to a particular user.
     */
    public static synchronized List<String> loadGroups(
            String userId) {

        validateUserId(userId);

        List<String> groups =
                new ArrayList<>(DEFAULT_GROUPS);

        File userDirectory = getUserDirectory(userId);

        File groupsFile = new File(
                userDirectory,
                "groups.dat"
        );

        if (!groupsFile.exists()) {
            saveGroups(userId, groups);
            return groups;
        }

        try (ObjectInputStream input =
                new ObjectInputStream(
                        new FileInputStream(groupsFile))) {

            Object object = input.readObject();

            if (object instanceof List<?>) {

                List<?> savedGroups = (List<?>) object;

                for (Object item : savedGroups) {

                    if (item instanceof String) {

                        String group = ((String) item).trim();

                        if (!group.isEmpty()
                                && !containsIgnoreCase(groups, group)) {

                            groups.add(group);
                        }
                    }
                }
            }

        } catch (Exception e) {

            System.out.println(
                    "Error loading groups for user: " + userId
            );

            e.printStackTrace();
        }

        return groups;
    }


    /**
     * Saves groups belonging to a particular user.
     */
    public static synchronized void saveGroups(
            String userId,
            List<String> groups) {

        validateUserId(userId);

        if (groups == null) {
            throw new IllegalArgumentException(
                    "Groups list cannot be null."
            );
        }

        File userDirectory = getUserDirectory(userId);

        File groupsFile = new File(
                userDirectory,
                "groups.dat"
        );

        saveToFile(groupsFile, groups);
    }


    // =====================================================
    // LEGACY DATA MIGRATION SUPPORT
    // =====================================================

    /**
     * Checks whether the old global groups.dat file exists.
     */
    public static synchronized boolean legacyGroupsExist() {

        return new File(FILE_PATH).exists();
    }


    /**
     * Checks whether the user already has a groups.dat file.
     */
    public static synchronized boolean userGroupsExist(
            String userId) {

        validateUserId(userId);

        File groupsFile = new File(
                getUserDirectory(userId),
                "groups.dat"
        );

        return groupsFile.exists();
    }


    /**
     * Copies old global groups into the selected user's storage.
     *
     * Original groups.dat is never deleted or modified.
     * Existing user groups are never overwritten.
     */
    public static synchronized boolean migrateLegacyGroups(
            String userId) {

        validateUserId(userId);

        File legacyFile = new File(FILE_PATH);

        if (!legacyFile.exists()) {
            return false;
        }

        File userFile = new File(
                getUserDirectory(userId),
                "groups.dat"
        );

        if (userFile.exists()) {
            return false;
        }

        List<String> legacyGroups = loadGroups();

        if (!saveToFile(userFile, legacyGroups)) {
            return false;
        }

        System.out.println(
                "Legacy groups copied successfully for user: "
                + userId
        );

        return true;
    }


    // =====================================================
    // EXISTING DEFAULT GROUP METHODS - PRESERVED
    // =====================================================

    public static boolean isDefaultGroup(String groupName) {

        if (groupName == null) {
            return false;
        }

        for (String group : DEFAULT_GROUPS) {

            if (group.equalsIgnoreCase(groupName.trim())) {
                return true;
            }
        }

        return false;
    }


    public static List<String> getDefaultGroups() {

        return new ArrayList<>(DEFAULT_GROUPS);
    }


    // =====================================================
    // EXISTING DUPLICATE CHECK - PRESERVED
    // =====================================================

    private static boolean containsIgnoreCase(
            List<String> groups,
            String name) {

        for (String group : groups) {

            if (group.equalsIgnoreCase(name)) {
                return true;
            }
        }

        return false;
    }


    // =====================================================
    // NEW USER DIRECTORY MANAGEMENT
    // =====================================================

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
     * Prevents unsafe file paths.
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


    // =====================================================
    // SAFE FILE SAVE
    // =====================================================

    private static synchronized boolean saveToFile(
            File file,
            List<String> groups) {

        if (groups == null) {

            throw new IllegalArgumentException(
                    "Groups list cannot be null."
            );
        }

        File parentDirectory = file.getParentFile();

        if (!parentDirectory.exists()
                && !parentDirectory.mkdirs()) {

            System.out.println(
                    "Unable to create groups directory."
            );

            return false;
        }

        File temporaryFile = new File(
                parentDirectory,
                file.getName() + ".tmp"
        );

        try {

            // Save into temporary file first.
            try (ObjectOutputStream output =
                    new ObjectOutputStream(
                            new FileOutputStream(temporaryFile))) {

                output.writeObject(
                        new ArrayList<>(groups)
                );
            }

            // Replace old file only after successful writing.
            try {

                Files.move(
                        temporaryFile.toPath(),
                        file.toPath(),
                        StandardCopyOption.REPLACE_EXISTING,
                        StandardCopyOption.ATOMIC_MOVE
                );

            } catch (
                    java.nio.file.AtomicMoveNotSupportedException e) {

                Files.move(
                        temporaryFile.toPath(),
                        file.toPath(),
                        StandardCopyOption.REPLACE_EXISTING
                );
            }

            System.out.println(
                    "Groups saved successfully: "
                    + file.getAbsolutePath()
            );

            return true;

        } catch (Exception e) {

            System.out.println("Error saving groups:");
            e.printStackTrace();

            try {
                Files.deleteIfExists(temporaryFile.toPath());
            } catch (Exception ignored) {
            }

            return false;
        }
    }

}