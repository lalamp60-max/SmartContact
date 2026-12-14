package utils;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.ObjectOutputStream;
import java.nio.file.AtomicMoveNotSupportedException;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.List;

import model.Contact;

public final class BackupStorage {

    private static final String DIRECTORY_PATH =
            System.getProperty("user.home")
            + File.separator + "SmartContactData";

    private static final String USERS_DIRECTORY =
            DIRECTORY_PATH + File.separator + "users";

    private BackupStorage() {
    }

    /**
     * Replaces a user's contacts and groups together.
     *
     * Both replacement files are prepared before existing
     * files are changed. If replacement fails, rollback
     * attempts to restore the original files.
     */
    public static synchronized void replaceUserData(
            String userId,
            List<Contact> contacts,
            List<String> groups) throws IOException {

        validateUserId(userId);

        if (contacts == null || groups == null) {
            throw new IllegalArgumentException(
                    "Contacts and groups cannot be null.");
        }

        File userDirectory = new File(
                USERS_DIRECTORY, userId);

        if (!userDirectory.exists()
                && !userDirectory.mkdirs()) {

            throw new IOException(
                    "Unable to create user storage directory.");
        }

        File contactsFile = new File(
                userDirectory, "contacts.dat");

        File groupsFile = new File(
                userDirectory, "groups.dat");

        File contactsTemp = new File(
                userDirectory, "contacts.restore.tmp");

        File groupsTemp = new File(
                userDirectory, "groups.restore.tmp");

        File contactsOld = new File(
                userDirectory, "contacts.restore.old");

        File groupsOld = new File(
                userDirectory, "groups.restore.old");

        boolean contactsExisted = contactsFile.exists();
        boolean groupsExisted = groupsFile.exists();

        boolean contactsReplaced = false;
        boolean groupsReplaced = false;

        try {

            // Step 1: Prepare both new files.
            writeObjectFile(
                    contactsTemp,
                    new ArrayList<>(contacts));

            writeObjectFile(
                    groupsTemp,
                    new ArrayList<>(groups));

            // Step 2: Back up existing files.
            if (contactsExisted) {
                Files.copy(
                        contactsFile.toPath(),
                        contactsOld.toPath(),
                        StandardCopyOption.REPLACE_EXISTING);
            }

            if (groupsExisted) {
                Files.copy(
                        groupsFile.toPath(),
                        groupsOld.toPath(),
                        StandardCopyOption.REPLACE_EXISTING);
            }

            // Step 3: Replace contacts.
            moveFile(contactsTemp, contactsFile);
            contactsReplaced = true;

            // Step 4: Replace groups.
            moveFile(groupsTemp, groupsFile);
            groupsReplaced = true;

            // Step 5: Remove temporary rollback copies.
            Files.deleteIfExists(contactsOld.toPath());
            Files.deleteIfExists(groupsOld.toPath());

            System.out.println(
                    "Backup restored successfully for user: "
                    + userId);

        } catch (Exception e) {

            // Roll back changed files if necessary.
            IOException rollbackError = null;

            try {

                if (contactsReplaced) {
                    restoreOriginal(
                            contactsFile,
                            contactsOld,
                            contactsExisted);
                }

                if (groupsReplaced) {
                    restoreOriginal(
                            groupsFile,
                            groupsOld,
                            groupsExisted);
                }

            } catch (IOException rollbackException) {
                rollbackError = rollbackException;
            }

            if (rollbackError != null) {
                e.addSuppressed(rollbackError);
            }

            if (e instanceof IOException) {
                throw (IOException) e;
            }

            throw new IOException(
                    "Unable to restore backup.", e);

        } finally {

            Files.deleteIfExists(contactsTemp.toPath());
            Files.deleteIfExists(groupsTemp.toPath());

            // Keep rollback copies if rollback itself failed.
            // They may be needed for manual recovery.
        }
    }

    private static void writeObjectFile(
            File file,
            Object data) throws IOException {

        try (ObjectOutputStream output =
                new ObjectOutputStream(
                        new FileOutputStream(file))) {

            output.writeObject(data);
            output.flush();
        }
    }

    private static void moveFile(
            File source,
            File destination) throws IOException {

        try {

            Files.move(
                    source.toPath(),
                    destination.toPath(),
                    StandardCopyOption.REPLACE_EXISTING,
                    StandardCopyOption.ATOMIC_MOVE);

        } catch (AtomicMoveNotSupportedException e) {

            Files.move(
                    source.toPath(),
                    destination.toPath(),
                    StandardCopyOption.REPLACE_EXISTING);
        }
    }

    private static void restoreOriginal(
            File currentFile,
            File backupFile,
            boolean originallyExisted) throws IOException {

        if (originallyExisted) {

            if (!backupFile.exists()) {
                throw new IOException(
                        "Original backup file is missing: "
                        + backupFile.getName());
            }

            Files.copy(
                    backupFile.toPath(),
                    currentFile.toPath(),
                    StandardCopyOption.REPLACE_EXISTING);

        } else {

            Files.deleteIfExists(currentFile.toPath());
        }
    }

    private static void validateUserId(String userId) {

        if (userId == null
                || !userId.matches(
                        "[a-zA-Z0-9_-]{1,100}")) {

            throw new IllegalArgumentException(
                    "Invalid user ID.");
        }
    }
}