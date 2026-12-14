package servlet;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.Contact;
import service.ContactService;
import utils.ContactValidation;

@WebServlet("/add-contact")
public class AddContactServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // Get logged-in user's ContactService
        ContactService service =
                ContactServiceProvider.get(request);

        if (service == null) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp"
            );
            return;
        }

        request.setAttribute(
                "groups",
                service.getAllGroups()
        );

        request.getRequestDispatcher("/add-contact.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Get form values
        String name = request.getParameter("name");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String address = request.getParameter("address");
        String groupName = request.getParameter("groupName");

        // IMPORTANT: Use user-wise ContactService
        ContactService service =
                ContactServiceProvider.get(request);

        if (service == null) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp"
            );
            return;
        }

        List<String> groups = service.getAllGroups();

        // Validate contact details
        String error = ContactValidation.validate(
                name,
                phone,
                email,
                address
        );

        // Validate group
        if (error == null &&
                (groupName == null ||
                 !groups.contains(groupName))) {

            error = "Please select a valid contact group.";
        }

        // Check duplicate phone number
        if (error == null &&
                service.searchContactByPhone(phone) != null) {

            error = "This phone number already exists.";
        }

        // Display validation error
        if (error != null) {

            request.setAttribute("error", error);
            request.setAttribute("name", name);
            request.setAttribute("phone", phone);
            request.setAttribute("email", email);
            request.setAttribute("address", address);
            request.setAttribute("selectedGroup", groupName);
            request.setAttribute("groups", groups);

            request.getRequestDispatcher("/add-contact.jsp")
                    .forward(request, response);

            return;
        }

        // Add contact to logged-in user's storage
        Contact contact = service.addContact(
                name,
                phone,
                email,
                address,
                groupName
        );

        if (contact != null) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/dashboard?message=added"
            );

        } else {

            request.setAttribute(
                    "error",
                    "Unable to add contact. Please check the details and try again."
            );

            request.setAttribute("name", name);
            request.setAttribute("phone", phone);
            request.setAttribute("email", email);
            request.setAttribute("address", address);
            request.setAttribute("selectedGroup", groupName);
            request.setAttribute("groups", groups);

            request.getRequestDispatcher("/add-contact.jsp")
                    .forward(request, response);
        }
    }
}