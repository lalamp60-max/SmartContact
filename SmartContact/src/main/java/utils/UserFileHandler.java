package utils;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.util.ArrayList;
import java.util.List;

import model.User;

public class UserFileHandler {

    private static final String DIRECTORY_PATH =
            System.getProperty("user.home")
            + File.separator + "SmartContactData";

    private static final String FILE_PATH =
            DIRECTORY_PATH + File.separator + "users.dat";

    public static synchronized List<User> loadUsers() {

        File file = new File(FILE_PATH);

        if (!file.exists()) {
            return new ArrayList<>();
        }

        try (ObjectInputStream input =
                new ObjectInputStream(
                        new FileInputStream(file))) {

            Object object = input.readObject();

            if (object instanceof List<?>) {

                List<?> savedUsers = (List<?>) object;
                List<User> users = new ArrayList<>();

                for (Object item : savedUsers) {

                    if (item instanceof User) {
                        users.add((User) item);
                    }
                }

                return users;
            }

        } catch (Exception e) {

            System.out.println("Error loading users:");
            e.printStackTrace();
        }

        return new ArrayList<>();
    }

    public static synchronized boolean saveUsers(
            List<User> users) {

        try {

            File directory = new File(DIRECTORY_PATH);

            if (!directory.exists() && !directory.mkdirs()) {
                return false;
            }

            File temporaryFile =
                    new File(DIRECTORY_PATH, "users.tmp");

            try (ObjectOutputStream output =
                    new ObjectOutputStream(
                            new FileOutputStream(temporaryFile))) {

                output.writeObject(new ArrayList<>(users));
            }

            File originalFile = new File(FILE_PATH);

            if (originalFile.exists() && !originalFile.delete()) {
                return false;
            }

            if (!temporaryFile.renameTo(originalFile)) {
                return false;
            }

            return true;

        } catch (Exception e) {

            System.out.println("Error saving users:");
            e.printStackTrace();

            return false;
        }
    }
}