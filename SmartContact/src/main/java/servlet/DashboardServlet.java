
package servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.Contact;
import service.ContactService;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // =========================================
        // GET USER-SPECIFIC CONTACT SERVICE
        // =========================================

        ContactService service =
                ContactServiceProvider.get(request);

        if (service == null) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp"
            );
            return;
        }

        // =========================================
        // GET REQUEST PARAMETERS
        // =========================================

        String search = request.getParameter("q");
        String searchBy = request.getParameter("searchBy");
        String sort = request.getParameter("sort");
        String view = request.getParameter("view");
        String group = request.getParameter("group");
        String favorite = request.getParameter("favorite");

        if (search == null) search = "";
        if (searchBy == null) searchBy = "all";
        if (sort == null) sort = "";
        if (view == null) view = "all";
        if (group == null) group = "all";
        if (favorite == null) favorite = "all";

        search = search.trim();

        // =========================================
        // PHASE 6: RECENTLY ADDED CONTACTS
        // =========================================

        List<Contact> recentlyAddedContacts =
                service.getRecentlyAddedContacts(5);

        // =========================================
        // PHASE 6: RECENTLY UPDATED CONTACTS
        // =========================================

        List<Contact> recentlyUpdatedContacts =
                service.getRecentlyUpdatedContacts(5);

        // =========================================
        // GET ALL CONTACTS
        // =========================================

        List<Contact> contacts = service.getAllContacts();

        // =========================================
        // SEARCH FILTER
        // =========================================

        if (!search.isEmpty()) {

            String keyword = search.toLowerCase();

            List<Contact> filtered = new ArrayList<>();

            for (Contact contact : contacts) {

                boolean matches = false;

                switch (searchBy) {

                    case "name":

                        matches = contact.getName()
                                .toLowerCase()
                                .contains(keyword);
                        break;

                    case "phone":

                        matches = contact.getPhoneNumber()
                                .toLowerCase()
                                .contains(keyword);
                        break;

                    case "email":

                        matches = contact.getEmail()
                                .toLowerCase()
                                .contains(keyword);
                        break;

                    case "id":

                        matches = String.valueOf(
                                contact.getContactId()
                        ).contains(keyword);
                        break;

                    case "address":

                        matches = contact.getAddress()
                                .toLowerCase()
                                .contains(keyword);
                        break;

                    case "all":
                    default:

                        matches =
                                contact.getName().toLowerCase()
                                .contains(keyword)

                                || contact.getPhoneNumber()
                                .toLowerCase()
                                .contains(keyword)

                                || contact.getEmail()
                                .toLowerCase()
                                .contains(keyword)

                                || contact.getAddress()
                                .toLowerCase()
                                .contains(keyword)

                                || String.valueOf(
                                        contact.getContactId()
                                ).contains(keyword);
                        break;
                }

                if (matches) {
                    filtered.add(contact);
                }
            }

            contacts = filtered;
        }

        // =========================================
        // FAVORITES VIEW
        // =========================================

        if ("favorites".equals(view)) {

            contacts.removeIf(contact -> !contact.isFavorite());
        }

        // =========================================
        // GROUP FILTER
        // =========================================

        if (!"all".equals(group)) {

            String selectedGroup = group;

            // Only accept an existing group
            if (service.getAllGroups().contains(selectedGroup)) {

                contacts.removeIf(contact ->
                        !contact.getGroupName()
                                .equalsIgnoreCase(selectedGroup)
                );

            } else {

                group = "all";
            }
        }

        // =========================================
        // FAVORITE STATUS FILTER
        // =========================================

        if ("yes".equals(favorite)) {

            contacts.removeIf(contact -> !contact.isFavorite());

        } else if ("no".equals(favorite)) {

            contacts.removeIf(Contact::isFavorite);

        } else if (!"all".equals(favorite)) {

            favorite = "all";
        }

        // =========================================
        // SORTING
        // =========================================

        switch (sort) {

            case "az":

                contacts.sort(
                        Comparator.comparing(
                                Contact::getName,
                                String.CASE_INSENSITIVE_ORDER
                        )
                );
                break;

            case "za":

                contacts.sort(
                        Comparator.comparing(
                                Contact::getName,
                                String.CASE_INSENSITIVE_ORDER
                        ).reversed()
                );
                break;

            case "phoneAsc":

                contacts.sort(
                        Comparator.comparing(
                                Contact::getPhoneNumber,
                                String.CASE_INSENSITIVE_ORDER
                        )
                );
                break;

            case "phoneDesc":

                contacts.sort(
                        Comparator.comparing(
                                Contact::getPhoneNumber,
                                String.CASE_INSENSITIVE_ORDER
                        ).reversed()
                );
                break;

            case "emailAsc":

                contacts.sort(
                        Comparator.comparing(
                                Contact::getEmail,
                                String.CASE_INSENSITIVE_ORDER
                        )
                );
                break;

            case "emailDesc":

                contacts.sort(
                        Comparator.comparing(
                                Contact::getEmail,
                                String.CASE_INSENSITIVE_ORDER
                        ).reversed()
                );
                break;

            case "idAsc":

                contacts.sort(
                        Comparator.comparingInt(
                                Contact::getContactId
                        )
                );
                break;

            case "idDesc":

                contacts.sort(
                        Comparator.comparingInt(
                                Contact::getContactId
                        ).reversed()
                );
                break;

            default:
                sort = "";
                break;
        }

        // =========================================
        // DASHBOARD STATISTICS
        // =========================================

        Map<String, Integer> statistics =
                service.getStatistics();

        // =========================================
        // SEND DATA TO JSP
        // =========================================

        request.setAttribute("contacts", contacts);

        request.setAttribute("statistics", statistics);

        request.setAttribute("search", search);

        request.setAttribute("searchBy", searchBy);

        request.setAttribute("sort", sort);

        request.setAttribute("view", view);

        request.setAttribute("group", group);

        request.setAttribute("favorite", favorite);

        request.setAttribute("groups", service.getAllGroups());

        request.setAttribute("resultCount", contacts.size());

        // =========================================
        // PHASE 6: SEND RECENT CONTACTS TO JSP
        // =========================================

        request.setAttribute(
                "recentlyAddedContacts",
                recentlyAddedContacts
        );

        request.setAttribute(
                "recentlyUpdatedContacts",
                recentlyUpdatedContacts
        );

        // =========================================
        // FORWARD TO DASHBOARD
        // =========================================

        request.getRequestDispatcher("/dashboard.jsp")
                .forward(request, response);
    }
}