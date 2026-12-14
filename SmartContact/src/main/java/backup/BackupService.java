package backup;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Base64;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;
import java.util.zip.ZipOutputStream;

import model.Contact;

public class BackupService {

    private static final String BACKUP_VERSION = "SMARTCONTACT_BACKUP_V1";

    private static final int MAX_BACKUP_SIZE = 10 * 1024 * 1024;
    private static final int MAX_CONTACTS = 100000;
    private static final int MAX_GROUPS = 1000;

    private BackupService() {
    }

    public static byte[] createBackup(
            List<Contact> contacts,
            List<String> groups) throws IOException {

        if (contacts == null || groups == null) {
            throw new IllegalArgumentException("Backup data cannot be null.");
        }

        ByteArrayOutputStream output = new ByteArrayOutputStream();

        try (ZipOutputStream zip = new ZipOutputStream(output)) {

            addEntry(zip, "version.txt", BACKUP_VERSION);

            StringBuilder groupData = new StringBuilder();

            for (String group : groups) {

                if (group == null || group.trim().isEmpty()) {
                    continue;
                }

                groupData.append(encode(group.trim()))
                         .append("\n");
            }

            addEntry(zip, "groups.txt", groupData.toString());

            StringBuilder contactData = new StringBuilder();

            for (Contact contact : contacts) {

                if (contact == null) {
                    continue;
                }

                contactData.append(contact.getContactId()).append("\t")
                        .append(encode(contact.getName())).append("\t")
                        .append(encode(contact.getPhoneNumber())).append("\t")
                        .append(encode(contact.getEmail())).append("\t")
                        .append(encode(contact.getAddress())).append("\t")
                        .append(contact.isFavorite()).append("\t")
                        .append(encode(contact.getGroupName())).append("\t")
                        .append(contact.getCreatedAt()).append("\t")
                        .append(contact.getUpdatedAt())
                        .append("\n");
            }

            addEntry(zip, "contacts.txt", contactData.toString());
        }

        byte[] result = output.toByteArray();

        if (result.length > MAX_BACKUP_SIZE) {
            throw new IOException("Backup file is too large.");
        }

        return result;
    }

    private static void addEntry(
            ZipOutputStream zip,
            String name,
            String content) throws IOException {

        zip.putNextEntry(new ZipEntry(name));

        zip.write(content.getBytes(StandardCharsets.UTF_8));

        zip.closeEntry();
    }

    private static String encode(String value) {

        if (value == null) {
            value = "";
        }

        return Base64.getEncoder().encodeToString(
                value.getBytes(StandardCharsets.UTF_8));
    }

    private static String decode(String value) {

        byte[] decoded = Base64.getDecoder().decode(value);

        return new String(decoded, StandardCharsets.UTF_8);
    }

    public static BackupData readBackup(byte[] backupBytes)
            throws IOException {

        if (backupBytes == null
                || backupBytes.length == 0
                || backupBytes.length > MAX_BACKUP_SIZE) {

            throw new IOException("Invalid backup file size.");
        }

        String version = null;
        String contactsText = null;
        String groupsText = null;

        Set<String> entryNames = new HashSet<>();

        try (ZipInputStream zip = new ZipInputStream(
                new ByteArrayInputStream(backupBytes))) {

            ZipEntry entry;

            while ((entry = zip.getNextEntry()) != null) {

                if (entry.isDirectory()) {
                    throw new IOException("Invalid backup archive.");
                }

                String name = entry.getName();

                if (!entryNames.add(name)) {
                    throw new IOException("Duplicate backup entry.");
                }

                if (!name.equals("version.txt")
                        && !name.equals("contacts.txt")
                        && !name.equals("groups.txt")) {

                    throw new IOException("Unexpected backup entry.");
                }

                ByteArrayOutputStream content = new ByteArrayOutputStream();

                byte[] buffer = new byte[4096];
                int count;

                while ((count = zip.read(buffer)) != -1) {

                    content.write(buffer, 0, count);

                    if (content.size() > MAX_BACKUP_SIZE) {
                        throw new IOException("Backup entry is too large.");
                    }
                }

                String text = content.toString(StandardCharsets.UTF_8);

                switch (name) {

                    case "version.txt":
                        version = text;
                        break;

                    case "contacts.txt":
                        contactsText = text;
                        break;

                    case "groups.txt":
                        groupsText = text;
                        break;
                }

                zip.closeEntry();
            }

        } catch (IllegalArgumentException e) {
            throw new IOException("Invalid backup archive.", e);
        }

        if (!BACKUP_VERSION.equals(version)
                || contactsText == null
                || groupsText == null) {

            throw new IOException(
                    "Backup is incomplete or has an unsupported version.");
        }

        List<String> groups = parseGroups(groupsText);

        List<Contact> contacts = parseContacts(contactsText, groups);

        return new BackupData(contacts, groups);
    }

    private static List<String> parseGroups(String text)
            throws IOException {

        List<String> groups = new ArrayList<>();
        Set<String> uniqueGroups = new HashSet<>();

        if (!text.isEmpty()) {

            String[] lines = text.split("\n", -1);

            for (String line : lines) {

                if (line.isEmpty()) {
                    continue;
                }

                String group;

                try {
                    group = decode(line).trim();
                } catch (IllegalArgumentException e) {
                    throw new IOException("Invalid group data.", e);
                }

                if (group.isEmpty() || group.length() > 100) {
                    throw new IOException("Invalid group name.");
                }

                if (!uniqueGroups.add(group.toLowerCase())) {
                    throw new IOException("Duplicate group name.");
                }

                groups.add(group);

                if (groups.size() > MAX_GROUPS) {
                    throw new IOException("Too many groups in backup.");
                }
            }
        }

        if (groups.isEmpty()) {
            throw new IOException("Backup contains no groups.");
        }

        return groups;
    }

    private static List<Contact> parseContacts(
            String text,
            List<String> groups) throws IOException {

        List<Contact> contacts = new ArrayList<>();

        Set<Integer> contactIds = new HashSet<>();
        Set<String> validGroups = new HashSet<>();

        for (String group : groups) {
            validGroups.add(group.toLowerCase());
        }

        if (text.isEmpty()) {
            return contacts;
        }

        String[] lines = text.split("\n", -1);

        for (String line : lines) {

            if (line.isEmpty()) {
                continue;
            }

            String[] fields = line.split("\t", -1);

            if (fields.length != 9) {
                throw new IOException("Invalid contact record.");
            }

            try {

                int id = Integer.parseInt(fields[0]);

                String name = decode(fields[1]);
                String phone = decode(fields[2]);
                String email = decode(fields[3]);
                String address = decode(fields[4]);

                if (!fields[5].equals("true")
                        && !fields[5].equals("false")) {
                    throw new IOException("Invalid favorite value.");
                }

                boolean favorite = Boolean.parseBoolean(fields[5]);

                String groupName = decode(fields[6]);

                long createdAt = Long.parseLong(fields[7]);
                long updatedAt = Long.parseLong(fields[8]);

                if (id <= 0 || !contactIds.add(id)) {
                    throw new IOException("Invalid or duplicate contact ID.");
                }

                if (name.trim().isEmpty()
                        || name.length() > 150
                        || phone.trim().isEmpty()
                        || phone.length() > 30
                        || email.length() > 150
                        || address.length() > 500) {

                    throw new IOException("Invalid contact information.");
                }

                if (!validGroups.contains(groupName.toLowerCase())) {
                    throw new IOException(
                            "Contact refers to a missing group.");
                }

                if (createdAt <= 0 || updatedAt <= 0) {
                    throw new IOException("Invalid contact timestamps.");
                }

                Contact contact = new Contact(
                        id,
                        name,
                        phone,
                        email,
                        address,
                        groupName
                );

                contact.setFavorite(favorite);
                contact.setCreatedAt(createdAt);
                contact.setUpdatedAt(updatedAt);

                contacts.add(contact);

                if (contacts.size() > MAX_CONTACTS) {
                    throw new IOException("Too many contacts in backup.");
                }

            } catch (IllegalArgumentException e) {

                throw new IOException("Invalid contact data.", e);
            }
        }

        return contacts;
    }

    public static class BackupData {

        private final List<Contact> contacts;
        private final List<String> groups;

        public BackupData(
                List<Contact> contacts,
                List<String> groups) {

            this.contacts = contacts;
            this.groups = groups;
        }

        public List<Contact> getContacts() {
            return contacts;
        }

        public List<String> getGroups() {
            return groups;
        }
    }
}