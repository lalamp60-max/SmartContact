package servlet;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.ImportRow;

@WebServlet("/invalid-import-report")
public class InvalidImportReportServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        @SuppressWarnings("unchecked")
        List<ImportRow> rows = (List<ImportRow>) request.getSession().getAttribute("smartContactImportRows");
        String savedToken = (String) request.getSession().getAttribute("smartContactImportToken");
        if (rows == null || savedToken == null || !savedToken.equals(request.getParameter("token"))) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Import preview has expired.");
            return;
        }
        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=smartcontact-invalid-rows.csv");
        try (PrintWriter out = response.getWriter()) {
            out.write('\uFEFF');
            out.println("CSV Row,Name,Phone,Email,Address,Favorite,Group,Error Reasons");
            for (ImportRow row : rows) {
                if (row.isValid()) continue;
                out.println(csv(row.getRowNumber()) + "," + csv(row.getName()) + "," + csv(row.getPhone()) + ","
                        + csv(row.getEmail()) + "," + csv(row.getAddress()) + "," + csv(row.isFavorite() ? "Yes" : "No")
                        + "," + csv(row.getGroupName()) + "," + csv(row.getErrorMessage()));
            }
        }
    }
    private String csv(Object value) {
        String text = value == null ? "" : String.valueOf(value);
        return "\"" + text.replace("\"", "\"\"") + "\"";
    }
}
