package servlet;

import java.io.IOException;

import backup.BackupService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import service.ContactService;

@WebServlet("/backup")
public class BackupServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // Get the currently logged-in user's ContactService.
        ContactService contactService =
                ContactServiceProvider.get(request);

        if (contactService == null) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        try {

            // Get this user's contacts and groups.
            byte[] backupFile = BackupService.createBackup(
                    contactService.getAllContacts(),
                    contactService.getAllGroups()
            );

            // Configure ZIP download.
            response.setContentType("application/zip");

            response.setHeader(
                    "Content-Disposition",
                    "attachment; filename=\"SmartContact_Backup.zip\""
            );

            response.setContentLength(backupFile.length);

            // Send ZIP file to the browser.
            response.getOutputStream().write(backupFile);
            response.getOutputStream().flush();

        } catch (IOException e) {

            throw new ServletException(
                    "Unable to create SmartContact backup.", e);
        }
    }
}