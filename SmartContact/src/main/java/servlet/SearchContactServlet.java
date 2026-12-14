package servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.Contact;
import service.ContactService;

@WebServlet("/search-contact")
public class SearchContactServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private ContactService getContactService() {
        return (ContactService) getServletContext()
                .getAttribute("contactService");
    }

    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        try {
        	ContactService service =
        		    ContactServiceProvider.get(request);

        		if (service == null) {
        		    response.sendRedirect(
        		        request.getContextPath() + "/login.jsp"
        		    );
        		    return;
        		}

            String query = request.getParameter("q");

            if (query == null) {
                query = "";
            }

            query = query.trim().toLowerCase();

            List<Contact> allContacts = service.getAllContacts();
            List<Contact> filteredContacts = new ArrayList<>();

            for (Contact contact : allContacts) {

                boolean matches =
                        String.valueOf(contact.getContactId()).contains(query)
                        || contact.getName().toLowerCase().contains(query)
                        || contact.getPhoneNumber().toLowerCase().contains(query)
                        || contact.getEmail().toLowerCase().contains(query);

                if (matches) {
                    filteredContacts.add(contact);
                }
            }

            Map<String, Integer> statistics = service.getStatistics();

            request.setAttribute("contacts", filteredContacts);
            request.setAttribute("statistics", statistics);
            request.setAttribute("search", query);

            request.getRequestDispatcher("/dashboard.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(
                    request.getContextPath() + "/error.jsp");
        }
    }
}