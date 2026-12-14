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

@WebServlet("/group-action")
public class GroupActionServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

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

        String action = request.getParameter("action");
        String message;
        String selectedGroup = "Family";

        if ("add".equals(action)) {

            String groupName = request.getParameter("groupName");

            if (service.addGroup(groupName)) {

                message = "New group created successfully!";
                selectedGroup = groupName.trim();

            } else {

                message = "Invalid or duplicate group name.";
            }

        } else if ("rename".equals(action)) {

            String oldName = request.getParameter("oldGroupName");
            String newName = request.getParameter("newGroupName");

            if (service.renameGroup(oldName, newName)) {

                message = "Group renamed successfully!";
                selectedGroup = newName.trim();

            } else {

                message = "Unable to rename group. Default groups cannot be renamed.";
                selectedGroup = oldName;
            }

        } else if ("delete".equals(action)) {

            String groupName = request.getParameter("groupName");

            if (service.deleteGroup(groupName)) {

                message = "Group deleted successfully. Its contacts were moved to Others.";
                selectedGroup = "Others";

            } else {

                message = "Unable to delete group. Default groups cannot be deleted.";
                selectedGroup = groupName;
            }

        } else {

            message = "Invalid group operation.";
        }

        request.getSession().setAttribute("groupMessage", message);

        response.sendRedirect(
                request.getContextPath()
                + "/groups?group="
                + URLEncoder.encode(selectedGroup, StandardCharsets.UTF_8)
        );
    }
}