package service;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import model.Contact;
import utils.FileHandler;
import utils.GroupFileHandler;
import java.io.IOException;
import java.util.HashMap;
import java.util.HashSet;
import java.util.ArrayList;
import java.util.List;

import model.Contact;
import utils.BackupStorage;
public class ContactService {

    private final HashMap<Integer, Contact> contacts = new HashMap<>();
    private final ArrayList<Contact> contactList = new ArrayList<>();
    private final ArrayList<String> groups = new ArrayList<>();

    private int nextId = 101;

    private static final String DEFAULT_GROUP = "Others";

    /*
     * null = legacy/global storage
     * non-null = user-specific storage
     */
    private final String userId;

    // =====================================================
    // CONSTRUCTORS
    // =====================================================

    @Deprecated
    public ContactService() {
        this.userId = null;
        initializeService();
    }

    public ContactService(String userId) {

        if (userId == null || userId.trim().isEmpty()) {
            throw new IllegalArgumentException("Valid user ID is required.");
        }

        String cleanedUserId = userId.trim();

        if (!cleanedUserId.matches("[a-zA-Z0-9_-]{1,100}")) {
            throw new IllegalArgumentException("Invalid user ID format.");
        }

        this.userId = cleanedUserId;

        initializeService();
    }

    // =====================================================
    // INITIALIZATION
    // =====================================================

    private void initializeService() {

        // Load groups
        if (userId == null) {
            groups.addAll(GroupFileHandler.loadGroups());
        } else {
            groups.addAll(GroupFileHandler.loadGroups(userId));
        }

        // Ensure default groups exist
        addMissingDefaultGroups();

        // Load contacts
        List<Contact> savedContacts;

        if (userId == null) {
            savedContacts = FileHandler.loadContacts();
        } else {
            savedContacts = FileHandler.loadContacts(userId);
        }

        if (savedContacts != null) {

            for (Contact contact : savedContacts) {

                if (contact == null) {
                    continue;
                }

                if (contact.getGroupName() == null ||
                        contact.getGroupName().trim().isEmpty()) {

                    contact.setGroupName(DEFAULT_GROUP);
                }

                // Move invalid groups to Others
                String savedGroup = getCanonicalGroup(
                        contact.getGroupName()
                );

                contact.setGroupName(savedGroup);

                contacts.put(contact.getContactId(), contact);
                contactList.add(contact);

                if (contact.getContactId() >= nextId) {
                    nextId = contact.getContactId() + 1;
                }
            }
        }

        saveGroups();

        System.out.println("ContactService initialized.");
        System.out.println("User ID: " +
                (userId == null ? "Legacy Storage" : userId));
        System.out.println("Total contacts loaded: " + contactList.size());
        System.out.println("Total groups loaded: " + groups.size());
    }

    // =====================================================
    // STORAGE METHODS
    // =====================================================

    private void saveGroups() {

        if (userId == null) {
            GroupFileHandler.saveGroups(groups);
        } else {
            GroupFileHandler.saveGroups(userId, groups);
        }
    }

    private void saveContacts() {

        if (userId == null) {
            FileHandler.saveContacts(contactList);
        } else {
            FileHandler.saveContacts(userId, contactList);
        }
    }

    // Update contact modification timestamp
    private void markUpdated(Contact contact) {

        if (contact != null) {
            contact.setUpdatedAt(System.currentTimeMillis());
        }
    }

    // Returns the owner of this ContactService
    public String getUserId() {
        return userId;
    }

    // =====================================================
    // CONTACT MANAGEMENT
    // =====================================================

    // Add Contact - backward compatibility
    public synchronized Contact addContact(
            String name,
            String phone,
            String email,
            String address) {

        return addContact(
                name,
                phone,
                email,
                address,
                DEFAULT_GROUP
        );
    }

    // Add Contact with Group
    public synchronized Contact addContact(
            String name,
            String phone,
            String email,
            String address,
            String groupName) {

        if (name == null || name.trim().isEmpty()
                || phone == null || phone.trim().isEmpty()) {

            return null;
        }

        if (isPhoneExists(phone, -1)) {
            return null;
        }

        String selectedGroup = normalizeGroup(groupName);

        Contact contact = new Contact(
                nextId++,
                name.trim(),
                phone.trim(),
                email == null ? "" : email.trim(),
                address == null ? "" : address.trim(),
                selectedGroup
        );

        long currentTime = System.currentTimeMillis();

        contact.setCreatedAt(currentTime);
        contact.setUpdatedAt(currentTime);

        contacts.put(contact.getContactId(), contact);
        contactList.add(contact);

        saveContacts();

        return contact;
    }

    // Get All Contacts
    public synchronized List<Contact> getAllContacts() {

        return new ArrayList<>(contactList);
    }

    // Search By ID
    public synchronized Contact searchContactById(int id) {

        return contacts.get(id);
    }

    // Search By Name
    public synchronized List<Contact> searchContactByName(String name) {

        List<Contact> result = new ArrayList<>();

        if (name == null || name.trim().isEmpty()) {
            return result;
        }

        for (Contact contact : contactList) {

            if (contact.getName() != null &&
                    contact.getName().toLowerCase()
                            .contains(name.trim().toLowerCase())) {

                result.add(contact);
            }
        }

        return result;
    }

    // Search By Phone
    public synchronized Contact searchContactByPhone(String phone) {

        if (phone == null) {
            return null;
        }

        for (Contact contact : contactList) {

            if (contact.getPhoneNumber() != null &&
                    contact.getPhoneNumber().equals(phone.trim())) {

                return contact;
            }
        }

        return null;
    }

    // Update Contact
    public synchronized boolean updateContact(
            int id,
            String name,
            String phone,
            String email,
            String address) {

        Contact contact = contacts.get(id);

        if (contact == null
                || name == null || name.trim().isEmpty()
                || phone == null || phone.trim().isEmpty()) {

            return false;
        }

        if (isPhoneExists(phone, id)) {
            return false;
        }

        contact.setName(name.trim());
        contact.setPhoneNumber(phone.trim());
        contact.setEmail(email == null ? "" : email.trim());
        contact.setAddress(address == null ? "" : address.trim());

        markUpdated(contact);

        saveContacts();

        return true;
    }

    // Delete Contact
    public synchronized boolean deleteContact(int id) {

        Contact contact = contacts.remove(id);

        if (contact != null) {

            contactList.remove(contact);

            saveContacts();

            return true;
        }

        return false;
    }

    // =====================================================
    // SEARCH AND SORT
    // =====================================================

    // Sort A-Z
    public synchronized List<Contact> sortContacts() {

        List<Contact> sortedList = new ArrayList<>(contactList);

        Collections.sort(
                sortedList,
                Comparator.comparing(
                        Contact::getName,
                        String.CASE_INSENSITIVE_ORDER
                )
        );

        return sortedList;
    }

    // Sort Z-A
    public synchronized List<Contact> sortContactsDescending() {

        List<Contact> sortedList = sortContacts();

        Collections.reverse(sortedList);

        return sortedList;
    }

    // =====================================================
    // FAVORITES
    // =====================================================

    // Add Favorite
    public synchronized boolean addToFavorites(int id) {

        Contact contact = contacts.get(id);

        if (contact != null) {

            if (!contact.isFavorite()) {
                contact.setFavorite(true);
                markUpdated(contact);
                saveContacts();
            }

            return true;
        }

        return false;
    }

    // Remove Favorite
    public synchronized boolean removeFromFavorites(int id) {

        Contact contact = contacts.get(id);

        if (contact != null) {

            if (contact.isFavorite()) {
                contact.setFavorite(false);
                markUpdated(contact);
                saveContacts();
            }

            return true;
        }

        return false;
    }

    // Get Favorites
    public synchronized List<Contact> getFavoriteContacts() {

        List<Contact> favorites = new ArrayList<>();

        for (Contact contact : contactList) {

            if (contact.isFavorite()) {
                favorites.add(contact);
            }
        }

        return favorites;
    }

    // =====================================================
    // DASHBOARD STATISTICS
    // =====================================================

    public synchronized Map<String, Integer> getStatistics() {

        int total = contactList.size();
        int favorites = 0;

        for (Contact contact : contactList) {

            if (contact.isFavorite()) {
                favorites++;
            }
        }

        Map<String, Integer> statistics = new HashMap<>();

        statistics.put("total", total);
        statistics.put("favorites", favorites);
        statistics.put("others", total - favorites);

        return statistics;
    }

    // =====================================================
    // PHASE 6: RECENTLY ADDED CONTACTS
    // =====================================================

    public synchronized List<Contact> getRecentlyAddedContacts(int limit) {

        List<Contact> recentContacts = new ArrayList<>(contactList);

        recentContacts.sort(
                Comparator.comparingLong(Contact::getCreatedAt)
                        .reversed()
        );

        if (limit <= 0) {
            return new ArrayList<>();
        }

        if (recentContacts.size() > limit) {

            recentContacts = new ArrayList<>(
                    recentContacts.subList(0, limit)
            );
        }

        return recentContacts;
    }

    // =====================================================
    // PHASE 6: RECENTLY UPDATED CONTACTS
    // =====================================================

    public synchronized List<Contact> getRecentlyUpdatedContacts(int limit) {

        List<Contact> recentContacts = new ArrayList<>(contactList);

        recentContacts.sort(
                Comparator.comparingLong(Contact::getUpdatedAt)
                        .reversed()
        );

        if (limit <= 0) {
            return new ArrayList<>();
        }

        if (recentContacts.size() > limit) {

            recentContacts = new ArrayList<>(
                    recentContacts.subList(0, limit)
            );
        }

        return recentContacts;
    }

    // =====================================================
    // GROUP MANAGEMENT
    // =====================================================

    // Get All Groups
    public synchronized List<String> getAllGroups() {

        return new ArrayList<>(groups);
    }

    // Add New Group
    public synchronized boolean addGroup(String groupName) {

        if (!isValidGroupName(groupName)) {
            return false;
        }

        String newGroup = groupName.trim();

        if (containsGroup(newGroup)) {
            return false;
        }

        groups.add(newGroup);

        saveGroups();

        return true;
    }

    // Rename Existing Group
    public synchronized boolean renameGroup(
            String oldGroupName,
            String newGroupName) {

        if (oldGroupName == null || newGroupName == null) {
            return false;
        }

        String oldName = oldGroupName.trim();
        String newName = newGroupName.trim();

        if (oldName.isEmpty() || newName.isEmpty()) {
            return false;
        }

        if (!isValidGroupName(newName)) {
            return false;
        }

        // Default groups cannot be renamed
        if (GroupFileHandler.isDefaultGroup(oldName)) {
            return false;
        }

        int index = findGroupIndex(oldName);

        if (index == -1) {
            return false;
        }

        // Avoid duplicate group names
        if (containsGroup(newName)) {
            return false;
        }

        String actualOldName = groups.get(index);

        groups.set(index, newName);

        // Update contacts belonging to this group
        for (Contact contact : contactList) {

            if (contact.getGroupName() != null &&
                    contact.getGroupName().equalsIgnoreCase(actualOldName)) {

                contact.setGroupName(newName);
                markUpdated(contact);
            }
        }

        saveGroups();
        saveContacts();

        return true;
    }

    // Delete Group
    public synchronized boolean deleteGroup(String groupName) {

        if (groupName == null || groupName.trim().isEmpty()) {
            return false;
        }

        String name = groupName.trim();

        // Default groups cannot be deleted
        if (GroupFileHandler.isDefaultGroup(name)) {
            return false;
        }

        int index = findGroupIndex(name);

        if (index == -1) {
            return false;
        }

        String actualGroupName = groups.get(index);

        // Move contacts to Others before deleting group
        for (Contact contact : contactList) {

            if (contact.getGroupName() != null &&
                    contact.getGroupName().equalsIgnoreCase(actualGroupName)) {

                contact.setGroupName(DEFAULT_GROUP);
                markUpdated(contact);
            }
        }

        groups.remove(index);

        saveGroups();
        saveContacts();

        return true;
    }

    // Assign or Update Contact Group
    public synchronized boolean updateContactGroup(
            int contactId,
            String groupName) {

        Contact contact = contacts.get(contactId);

        if (contact == null || groupName == null) {
            return false;
        }

        String selectedGroup = null;

        for (String group : groups) {

            if (group.equalsIgnoreCase(groupName.trim())) {
                selectedGroup = group;
                break;
            }
        }

        if (selectedGroup == null) {
            return false;
        }

        if (!selectedGroup.equals(contact.getGroupName())) {
            contact.setGroupName(selectedGroup);
            markUpdated(contact);
            saveContacts();
        }

        return true;
    }

    // Get Contacts By Group
    public synchronized List<Contact> getContactsByGroup(
            String groupName) {

        List<Contact> groupContacts = new ArrayList<>();

        if (groupName == null || groupName.trim().isEmpty()) {
            return groupContacts;
        }

        for (Contact contact : contactList) {

            if (contact.getGroupName() != null &&
                    contact.getGroupName().equalsIgnoreCase(
                            groupName.trim())) {

                groupContacts.add(contact);
            }
        }

        return groupContacts;
    }

    // Get Group-wise Contact Counts
    public synchronized Map<String, Integer> getGroupCounts() {

        Map<String, Integer> groupCounts = new HashMap<>();

        for (String group : groups) {

            groupCounts.put(group, 0);
        }

        for (Contact contact : contactList) {

            String groupName = getCanonicalGroup(
                    contact.getGroupName()
            );

            if (groupName != null) {

                groupCounts.put(
                        groupName,
                        groupCounts.get(groupName) + 1
                );
            }
        }

        return groupCounts;
    }

    // Get Contact Count of Particular Group
    public synchronized int getGroupContactCount(String groupName) {

        if (groupName == null) {
            return 0;
        }

        int count = 0;

        for (Contact contact : contactList) {

            if (contact.getGroupName() != null &&
                    contact.getGroupName().equalsIgnoreCase(
                            groupName.trim())) {

                count++;
            }
        }

        return count;
    }

    // =====================================================
    // HELPER METHODS
    // =====================================================

    // Check Duplicate Phone
    private boolean isPhoneExists(String phone, int excludeId) {

        for (Contact contact : contactList) {

            if (contact.getPhoneNumber() != null &&
                    contact.getPhoneNumber().equals(phone.trim())
                    && contact.getContactId() != excludeId) {

                return true;
            }
        }

        return false;
    }

    // Validate Group Name
    private boolean isValidGroupName(String groupName) {

        if (groupName == null) {
            return false;
        }

        String name = groupName.trim();

        if (name.isEmpty() || name.length() > 30) {
            return false;
        }

        return true;
    }

    // Check whether group exists
    private boolean containsGroup(String groupName) {

        for (String group : groups) {

            if (group.equalsIgnoreCase(groupName.trim())) {
                return true;
            }
        }

        return false;
    }

    // Find Group Index
    private int findGroupIndex(String groupName) {

        for (int i = 0; i < groups.size(); i++) {

            if (groups.get(i).equalsIgnoreCase(groupName.trim())) {
                return i;
            }
        }

        return -1;
    }

    // Get Canonical Group Name
    private String getCanonicalGroup(String groupName) {

        if (groupName == null) {
            return DEFAULT_GROUP;
        }

        for (String group : groups) {

            if (group.equalsIgnoreCase(groupName.trim())) {
                return group;
            }
        }

        return DEFAULT_GROUP;
    }

    // Normalize Group
    private String normalizeGroup(String groupName) {

        return getCanonicalGroup(groupName);
    }

    // Add Missing Default Groups
    private void addMissingDefaultGroups() {

        List<String> defaultGroups =
                GroupFileHandler.getDefaultGroups();

        for (String defaultGroup : defaultGroups) {

            if (!containsGroup(defaultGroup)) {

                groups.add(defaultGroup);
            }
        }
    }
    public synchronized void replaceAllData(
            List<Contact> restoredContacts,
            List<String> restoredGroups) {

        if (restoredContacts == null || restoredGroups == null) {
            throw new IllegalArgumentException(
                    "Backup data cannot be null.");
        }

        if (userId == null || userId.trim().isEmpty()) {
            throw new IllegalStateException(
                    "User-wise storage is required for backup restoration.");
        }

        if (restoredGroups.isEmpty()) {
            throw new IllegalArgumentException(
                    "At least one group is required.");
        }

        // Validate groups.
        HashSet<String> uniqueGroups = new HashSet<>();

        for (String group : restoredGroups) {

            if (group == null || group.trim().isEmpty()
                    || group.length() > 100) {

                throw new IllegalArgumentException(
                        "Invalid group name.");
            }

            if (!uniqueGroups.add(group.trim().toLowerCase())) {
                throw new IllegalArgumentException(
                        "Duplicate group names found.");
            }
        }

        // Validate contacts and prepare replacement collections.
        HashSet<Integer> uniqueIds = new HashSet<>();

        HashMap<Integer, Contact> newContacts = new HashMap<>();

        ArrayList<Contact> newContactList = new ArrayList<>();

        int maximumId = 100;

        for (Contact contact : restoredContacts) {

            if (contact == null
                    || contact.getContactId() <= 0
                    || contact.getName() == null
                    || contact.getPhoneNumber() == null
                    || contact.getName().trim().isEmpty()
                    || contact.getPhoneNumber().trim().isEmpty()) {

                throw new IllegalArgumentException(
                        "Invalid contact information.");
            }

            if (!uniqueIds.add(contact.getContactId())) {
                throw new IllegalArgumentException(
                        "Duplicate contact IDs found.");
            }

            String groupName = contact.getGroupName();

            if (groupName == null
                    || !uniqueGroups.contains(
                            groupName.trim().toLowerCase())) {

                throw new IllegalArgumentException(
                        "Contact refers to a missing group.");
            }

            newContacts.put(contact.getContactId(), contact);
            newContactList.add(contact);

            maximumId = Math.max(
                    maximumId,
                    contact.getContactId());
        }

        if (maximumId == Integer.MAX_VALUE) {
            throw new IllegalArgumentException(
                    "Contact ID limit exceeded.");
        }

        ArrayList<String> newGroups =
                new ArrayList<>(restoredGroups);

        /*
         * Save both files before modifying in-memory collections.
         */
        try {

            BackupStorage.replaceUserData(
                    userId,
                    newContactList,
                    newGroups);

        } catch (IOException e) {

            throw new IllegalStateException(
                    "Backup restoration failed. Existing data was not intentionally replaced.",
                    e);
        }

        /*
         * Update in-memory data after successful storage replacement.
         */
        contacts.clear();
        contacts.putAll(newContacts);

        contactList.clear();
        contactList.addAll(newContactList);

        groups.clear();
        groups.addAll(newGroups);

        nextId = maximumId + 1;

        System.out.println(
                "Contacts and groups restored for user: " + userId);
    }
}