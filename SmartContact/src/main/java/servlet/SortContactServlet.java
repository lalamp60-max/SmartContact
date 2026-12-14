package servlet;

import java.io.IOException;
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

@WebServlet("/sort-contact")
public class SortContactServlet extends HttpServlet {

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

            String sort = request.getParameter("sort");

            List<Contact> contacts = service.getAllContacts();

            if ("az".equalsIgnoreCase(sort)) {

                contacts.sort(
                    Comparator.comparing(
                        Contact::getName,
                        String.CASE_INSENSITIVE_ORDER
                    )
                );

            } else if ("za".equalsIgnoreCase(sort)) {

                contacts.sort(
                    Comparator.comparing(
                        Contact::getName,
                        String.CASE_INSENSITIVE_ORDER
                    ).reversed()
                );
            }

            Map<String, Integer> statistics = service.getStatistics();

            request.setAttribute("contacts", contacts);
            request.setAttribute("statistics", statistics);
            request.setAttribute("sort", sort);

            request.getRequestDispatcher("/dashboard.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(
                    request.getContextPath() + "/error.jsp");
        }
    }
}