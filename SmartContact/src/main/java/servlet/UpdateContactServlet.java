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

@WebServlet("/update-contact")
public class UpdateContactServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    // ==========================================
    // GET METHOD - OPEN EDIT CONTACT PAGE
    // ==========================================

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        ContactService service = ContactServiceProvider.get(request);

        if (service == null) {
            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );
            return;
        }

        try {

            String idParameter = request.getParameter("id");

            if (idParameter == null || idParameter.trim().isEmpty()) {
                response.sendRedirect(
                    request.getContextPath() + "/dashboard"
                );
                return;
            }

            int id = Integer.parseInt(idParameter);

            Contact contact = service.searchContactById(id);

            if (contact == null) {
                response.sendRedirect(
                    request.getContextPath() + "/dashboard"
                );
                return;
            }

            request.setAttribute("contact", contact);
            request.setAttribute("groups", service.getAllGroups());

            request.getRequestDispatcher("/edit-contact.jsp")
                   .forward(request, response);

        } catch (NumberFormatException e) {

            response.sendRedirect(
                request.getContextPath() + "/dashboard"
            );
        }
    }

    // ==========================================
    // POST METHOD - UPDATE CONTACT
    // ==========================================

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // IMPORTANT:
        // Get the logged-in user's ContactService.
        // Do not retrieve it from ServletContext.

        ContactService service = ContactServiceProvider.get(request);

        if (service == null) {
            response.sendRedirect(
                request.getContextPath() + "/login.jsp"
            );
            return;
        }

        try {

            // Get Form Data

            String idParameter = request.getParameter("id");

            if (idParameter == null || idParameter.trim().isEmpty()) {
                response.sendRedirect(
                    request.getContextPath() + "/dashboard"
                );
                return;
            }

            int id = Integer.parseInt(idParameter);

            String name = request.getParameter("name");
            String phone = request.getParameter("phone");
            String email = request.getParameter("email");
            String address = request.getParameter("address");
            String groupName = request.getParameter("groupName");

            // Find Existing Contact

            Contact existing = service.searchContactById(id);

            if (existing == null) {

                response.sendRedirect(
                    request.getContextPath() + "/dashboard"
                );

                return;
            }

            // Get Available Groups

            List<String> groups = service.getAllGroups();

            // Validate Contact Details

            String error = ContactValidation.validate(
                name,
                phone,
                email,
                address
            );

            // Validate Selected Group

            if (error == null &&
                (groupName == null || !groups.contains(groupName))) {

                error = "Please select a valid contact group.";
            }

            // Check Duplicate Phone Number

            if (error == null) {

                Contact duplicate =
                    service.searchContactByPhone(phone);

                if (duplicate != null &&
                    duplicate.getContactId() != id) {

                    error = "This phone number already belongs to another contact.";
                }
            }

            // If Validation Fails

            if (error != null) {

                request.setAttribute("contact", existing);
                request.setAttribute("error", error);
                request.setAttribute("groups", groups);
                request.setAttribute("selectedGroup", groupName);

                request.getRequestDispatcher("/edit-contact.jsp")
                       .forward(request, response);

                return;
            }

            // Update Contact Details

            boolean updated = service.updateContact(
                id,
                name,
                phone,
                email,
                address
            );

            // Update Contact Group

            if (updated) {

                updated = service.updateContactGroup(
                    id,
                    groupName
                );
            }

            // Successful Update

            if (updated) {

                response.sendRedirect(
                    request.getContextPath()
                    + "/dashboard?message=updated"
                );

                return;
            }

            // Update Failed

            request.setAttribute("contact", existing);
            request.setAttribute("groups", groups);
            request.setAttribute("selectedGroup", groupName);

            request.setAttribute(
                "error",
                "Unable to update contact. Please try again."
            );

            request.getRequestDispatcher("/edit-contact.jsp")
                   .forward(request, response);

        } catch (NumberFormatException e) {

            response.sendRedirect(
                request.getContextPath() + "/dashboard"
            );

        } catch (Exception e) {

            e.printStackTrace();

            request.setAttribute(
                "error",
                "An unexpected error occurred while updating the contact."
            );

            request.setAttribute(
                "contact",
                service.getAllContacts().stream()
                    .filter(c -> {
                        try {
                            return c.getContactId() ==
                                Integer.parseInt(request.getParameter("id"));
                        } catch (Exception ex) {
                            return false;
                        }
                    })
                    .findFirst()
                    .orElse(null)
            );

            request.setAttribute("groups", service.getAllGroups());

            request.getRequestDispatcher("/edit-contact.jsp")
                   .forward(request, response);
        }
    }
}