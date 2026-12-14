package servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Contact;
import model.ImportRow;
import service.ContactService;

/** Commits only the valid rows selected on the CSV preview page. */
@WebServlet("/import-contacts")
public class ImportContactsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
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
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Contact service unavailable");
            return;
        }

        @SuppressWarnings("unchecked")
        List<ImportRow> rows = (List<ImportRow>) request.getSession().getAttribute("smartContactImportRows");
        String savedToken = (String) request.getSession().getAttribute("smartContactImportToken");
        String submittedToken = request.getParameter("importToken");
        if (rows == null || savedToken == null || !savedToken.equals(submittedToken)) {
            response.sendRedirect(request.getContextPath() + "/dashboard?importError=sessionExpired");
            return;
        }

        String[] selectedValues = request.getParameterValues("selectedRows");
        List<Integer> selected = new ArrayList<>();
        if (selectedValues != null) {
            for (String value : selectedValues) {
                try { selected.add(Integer.parseInt(value)); } catch (NumberFormatException ignored) { }
            }
        }

        int imported = 0, duplicates = 0, invalid = 0, notSelected = 0;
        for (int i = 0; i < rows.size(); i++) {
            ImportRow row = rows.get(i);
            if (!row.isValid()) { invalid++; continue; }
            if (!selected.contains(i)) { notSelected++; continue; }

            Contact contact = service.addContact(row.getName(), row.getPhone(), row.getEmail(), row.getAddress(), row.getGroupName());
            if (contact == null) {
                duplicates++;
                continue;
            }
            if (row.isFavorite()) service.addToFavorites(contact.getContactId());
            imported++;
        }

        request.getSession().removeAttribute("smartContactImportRows");
        request.getSession().removeAttribute("smartContactImportToken");
        request.getSession().removeAttribute("smartContactImportDefaultGroup");
        response.sendRedirect(request.getContextPath() + "/dashboard?imported=" + imported
                + "&duplicates=" + duplicates + "&invalid=" + invalid
                + "&notSelected=" + notSelected + "&skipped=" + (duplicates + invalid + notSelected));
    }
}
