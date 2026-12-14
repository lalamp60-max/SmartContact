package servlet;

import java.io.IOException;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.Contact;
import service.ContactService;

@WebServlet("/groups")
public class GroupsServlet extends HttpServlet {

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
            response.sendError(500, "Contact service unavailable.");
            return;
        }

        List<String> groups = service.getAllGroups();

        String selectedGroup = request.getParameter("group");

        if (selectedGroup == null ||
                !groups.contains(selectedGroup)) {

            selectedGroup = "Family";
        }

        String search = request.getParameter("q");

        List<Contact> groupContacts =
                service.getContactsByGroup(selectedGroup);

        if (search != null && !search.trim().isEmpty()) {

            String keyword = search.trim().toLowerCase();

            groupContacts.removeIf(contact ->

                    !contact.getName().toLowerCase().contains(keyword)
                    && !contact.getPhoneNumber().toLowerCase().contains(keyword)
                    && !contact.getEmail().toLowerCase().contains(keyword)
                    && !contact.getAddress().toLowerCase().contains(keyword)
            );
        }

        Map<String, Integer> groupCounts = service.getGroupCounts();

        request.setAttribute("groups", groups);
        request.setAttribute("selectedGroup", selectedGroup);
        request.setAttribute("groupContacts", groupContacts);
        request.setAttribute("groupCount", groupContacts.size());
        request.setAttribute("groupCounts", groupCounts);
        request.setAttribute("search", search);

        request.getRequestDispatcher("/groups.jsp")
                .forward(request, response);
    }
}