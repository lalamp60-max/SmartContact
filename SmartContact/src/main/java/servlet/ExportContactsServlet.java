package servlet;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Collectors;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.Contact;
import service.ContactService;

@WebServlet("/export-contacts")
public class ExportContactsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

    	ContactService service =
    		    ContactServiceProvider.get(request);

    		if (service == null) {
    		    response.sendRedirect(
    		        request.getContextPath() + "/login.jsp"
    		    );
    		    return;
    		}

        if (service == null) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Contact service unavailable");
            return;
        }

        String group = request.getParameter("group");
        String view = request.getParameter("view");
        String search = request.getParameter("q");
        String sort = request.getParameter("sort");

        List<Contact> contacts = new ArrayList<>();

        // Favorites or all contacts
        if ("favorites".equalsIgnoreCase(view)) {
            contacts.addAll(service.getFavoriteContacts());
        } else {
            contacts.addAll(service.getAllContacts());
        }

        // Filter by group
        if (group != null && !group.trim().isEmpty()) {
            contacts = contacts.stream()
                    .filter(c -> c.getGroupName()
                            .equalsIgnoreCase(group.trim()))
                    .collect(Collectors.toList());
        }

        // Search filter
        if (search != null && !search.trim().isEmpty()) {

            String keyword = search.trim().toLowerCase();

            contacts = contacts.stream()
                    .filter(c ->
                            String.valueOf(c.getContactId()).contains(keyword)
                            || c.getName().toLowerCase().contains(keyword)
                            || c.getPhoneNumber().toLowerCase().contains(keyword)
                            || c.getEmail().toLowerCase().contains(keyword))
                    .collect(Collectors.toList());
        }

        // Sorting
        if ("az".equalsIgnoreCase(sort)) {
            contacts.sort(Comparator.comparing(
                    Contact::getName,
                    String.CASE_INSENSITIVE_ORDER));
        } else if ("za".equalsIgnoreCase(sort)) {
            contacts.sort(Comparator.comparing(
                    Contact::getName,
                    String.CASE_INSENSITIVE_ORDER).reversed());
        }

        response.setContentType("text/csv");
        response.setCharacterEncoding("UTF-8");

        String fileName = "contacts";

        if (group != null && !group.trim().isEmpty()) {
            fileName = group.trim().toLowerCase() + "-contacts";
        }

        response.setHeader("Content-Disposition",
                "attachment; filename=\"" + fileName + ".csv\"");

        try (PrintWriter writer = response.getWriter()) {

            // CSV Header
            writer.println(
                "Contact ID,Name,Phone Number,Email,Address,Favorite,Group"
            );

            for (Contact c : contacts) {

                writer.println(
                    csv(c.getContactId()) + "," +
                    csv(c.getName()) + "," +
                    csv(c.getPhoneNumber()) + "," +
                    csv(c.getEmail()) + "," +
                    csv(c.getAddress()) + "," +
                    csv(c.isFavorite() ? "Yes" : "No") + "," +
                    csv(c.getGroupName())
                );
            }
        }
    }

    private String csv(Object value) {

        if (value == null) {
            return "\"\"";
        }

        String text = String.valueOf(value);
        text = text.replace("\"", "\"\"");

        return "\"" + text + "\"";
    }
}