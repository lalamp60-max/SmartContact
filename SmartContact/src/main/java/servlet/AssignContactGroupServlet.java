package servlet;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import service.ContactService;

@WebServlet("/assign-contact-group")
public class AssignContactGroupServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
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

        try {

            int contactId = Integer.parseInt(
                    request.getParameter("contactId")
            );

            String groupName = request.getParameter("groupName");

            boolean updated = service.updateContactGroup(
                    contactId, groupName
            );

            if (updated) {

                request.getSession().setAttribute(
                        "groupMessage",
                        "Contact successfully moved to " + groupName + "!"
                );

            } else {

                request.getSession().setAttribute(
                        "groupMessage",
                        "Unable to update contact group."
                );
            }

            String redirectGroup = "Family";

            if (updated) {
                redirectGroup = groupName;
            }

            response.sendRedirect(
                    request.getContextPath()
                    + "/groups?group="
                    + URLEncoder.encode(
                            redirectGroup,
                            StandardCharsets.UTF_8
                    )
            );

        } catch (NumberFormatException e) {

            response.sendError(400, "Invalid contact ID.");
        }
    }
}