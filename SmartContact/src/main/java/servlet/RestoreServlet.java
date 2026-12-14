package servlet;

import java.io.IOException;
import java.io.InputStream;

import backup.BackupService;
import backup.BackupService.BackupData;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import service.ContactService;

@WebServlet("/restore")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 10 * 1024 * 1024,
        maxRequestSize = 12 * 1024 * 1024
)
public class RestoreServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final String PENDING_BACKUP =
            "pendingRestoreBackup";

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("/restore.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        ContactService contactService =
                ContactServiceProvider.get(request);

        if (contactService == null) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("confirm".equals(action)) {
            confirmRestore(request, response, contactService);
        } else {
            previewBackup(request, response);
        }
    }

    private void previewBackup(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        Part filePart;

        try {
            filePart = request.getPart("backupFile");
        } catch (IllegalStateException e) {
            request.setAttribute(
                    "errorMessage",
                    "The uploaded file exceeds the allowed size.");
            request.getRequestDispatcher("/restore.jsp")
                   .forward(request, response);
            return;
        }

        if (filePart == null
                || filePart.getSize() == 0
                || filePart.getSize() > 10 * 1024 * 1024) {

            request.setAttribute(
                    "errorMessage",
                    "Please select a valid backup ZIP file.");
            request.getRequestDispatcher("/restore.jsp")
                   .forward(request, response);
            return;
        }

        byte[] backupBytes;

        try (InputStream input = filePart.getInputStream()) {
            backupBytes = input.readNBytes(
                    10 * 1024 * 1024 + 1);
        }

        if (backupBytes.length > 10 * 1024 * 1024) {
            request.setAttribute(
                    "errorMessage",
                    "Backup file is too large.");
            request.getRequestDispatcher("/restore.jsp")
                   .forward(request, response);
            return;
        }

        try {

            BackupData backupData =
                    BackupService.readBackup(backupBytes);

            // Store only validated backup data in the session.
            request.getSession().setAttribute(
                    PENDING_BACKUP,
                    backupData);

            request.setAttribute(
                    "backupData",
                    backupData);

            request.getRequestDispatcher(
                    "/restore-confirm.jsp")
                   .forward(request, response);

        } catch (IOException e) {

            request.setAttribute(
                    "errorMessage",
                    "Invalid backup file: " + e.getMessage());

            request.getRequestDispatcher("/restore.jsp")
                   .forward(request, response);
        }
    }

    private void confirmRestore(
            HttpServletRequest request,
            HttpServletResponse response,
            ContactService contactService)
            throws ServletException, IOException {

        Object pending = request.getSession().getAttribute(
                PENDING_BACKUP);

        if (!(pending instanceof BackupData)) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/restore.jsp?status=expired");

            return;
        }

        if (!"yes".equals(request.getParameter("confirmation"))) {

            request.getSession().removeAttribute(PENDING_BACKUP);

            response.sendRedirect(
                    request.getContextPath()
                    + "/dashboard.jsp?status=restore_cancelled");

            return;
        }

        BackupData backupData = (BackupData) pending;

        try {

            contactService.replaceAllData(
                    backupData.getContacts(),
                    backupData.getGroups());

            request.getSession().removeAttribute(PENDING_BACKUP);

            response.sendRedirect(
                    request.getContextPath()
                    + "/dashboard.jsp?status=restore_success");

        } catch (IllegalArgumentException
                | IllegalStateException e) {

            request.getSession().removeAttribute(PENDING_BACKUP);

            request.setAttribute(
                    "errorMessage",
                    "Restore failed: " + e.getMessage());

            request.getRequestDispatcher("/restore.jsp")
                   .forward(request, response);
        }
    }
}