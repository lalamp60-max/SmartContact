package servlet;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import model.Contact;
import model.ImportRow;
import service.ContactService;

@WebServlet("/import-preview")
@MultipartConfig(fileSizeThreshold = 1024 * 1024,
        maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
public class ImportPreviewServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final Pattern EMAIL = Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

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

        Part part = request.getPart("csvFile");
        if (part == null || part.getSize() == 0) {
            response.sendRedirect(request.getContextPath() + "/dashboard?importError=noFile");
            return;
        }
        String filename = part.getSubmittedFileName();
        if (filename == null || !filename.toLowerCase(Locale.ROOT).endsWith(".csv")) {
            response.sendRedirect(request.getContextPath() + "/dashboard?importError=invalidFile");
            return;
        }

        List<String> groups = service.getAllGroups();
        String defaultGroup = request.getParameter("defaultGroup");
        if (!containsIgnoreCase(groups, defaultGroup)) defaultGroup = "Others";
        String canonicalDefault = canonical(groups, defaultGroup);

        List<ImportRow> rows = new ArrayList<>();
        List<List<String>> records;
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(part.getInputStream(), StandardCharsets.UTF_8))) {
            records = parseCsv(reader);
        } catch (Exception ex) {
            response.sendRedirect(request.getContextPath() + "/dashboard?importError=invalidFile");
            return;
        }

        if (records.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/dashboard?importError=emptyFile");
            return;
        }

        Map<String, Integer> header = headerMap(records.get(0));
        boolean hasHeader = header.containsKey("name") && header.containsKey("phone");
        if (!hasHeader) {
            response.sendRedirect(request.getContextPath() + "/dashboard?importError=invalidHeaders");
            return;
        }

        Set<String> seenPhones = new HashSet<>();
        for (Contact existing : service.getAllContacts()) {
            if (existing.getPhoneNumber() != null) seenPhones.add(normalizePhone(existing.getPhoneNumber()));
        }

        for (int i = 1; i < records.size(); i++) {
            List<String> record = records.get(i);
            if (record.size() == 1 && record.get(0).trim().isEmpty()) continue;
            ImportRow row = new ImportRow();
            row.setRowNumber(i + 1);
            row.setName(value(record, header, "name"));
            row.setPhone(value(record, header, "phone"));
            row.setEmail(value(record, header, "email"));
            row.setAddress(value(record, header, "address"));
            row.setFavorite(isTrue(value(record, header, "favorite")));
            String csvGroup = value(record, header, "group");
            String chosenGroup = csvGroup.trim().isEmpty() ? canonicalDefault : canonical(groups, csvGroup);
            row.setGroupName(chosenGroup == null ? csvGroup : chosenGroup);

            validateRow(row, groups);
            String normalized = normalizePhone(row.getPhone());
            if (!normalized.isEmpty() && seenPhones.contains(normalized)) {
                row.setDuplicate(true);
                row.addError("Duplicate phone number (already exists or repeated in this CSV).");
            } else if (!normalized.isEmpty()) {
                seenPhones.add(normalized);
            }
            row.setValid(row.getErrors().isEmpty());
            row.setSelected(row.isValid());
            rows.add(row);
        }

        String token = UUID.randomUUID().toString();
        request.getSession().setAttribute("smartContactImportRows", rows);
        request.getSession().setAttribute("smartContactImportToken", token);
        request.getSession().setAttribute("smartContactImportDefaultGroup", canonicalDefault);
        request.setAttribute("importRows", rows);
        request.setAttribute("importGroups", groups);
        request.setAttribute("importToken", token);
        request.getRequestDispatcher("/preview-import.jsp").forward(request, response);
    }

    private void validateRow(ImportRow row, List<String> groups) {
        String name = safe(row.getName()).trim();
        String phone = safe(row.getPhone()).trim();
        String email = safe(row.getEmail()).trim();
        String address = safe(row.getAddress());
        if (name.isEmpty()) row.addError("Name is required.");
        else if (name.length() > 100) row.addError("Name must not exceed 100 characters.");
        if (phone.isEmpty()) row.addError("Phone number is required.");
        else if (!isValidIndianPhone(phone)) row.addError("Enter a valid Indian mobile number (10 digits, starting 6-9; +91 is accepted).");
        if (!email.isEmpty() && (email.length() > 150 || !EMAIL.matcher(email).matches())) row.addError("Enter a valid email address.");
        if (address.length() > 500) row.addError("Address must not exceed 500 characters.");
        if (row.getGroupName() == null || !containsIgnoreCase(groups, row.getGroupName())) row.addError("Contact group does not exist. Choose an existing group or leave Group blank to use the selected default group.");
    }

    private boolean isValidIndianPhone(String phone) {
        String digits = normalizePhone(phone);
        return digits.matches("[6-9][0-9]{9}");
    }
    private String normalizePhone(String phone) {
        String digits = safe(phone).replaceAll("[^0-9]", "");
        if (digits.length() == 12 && digits.startsWith("91")) digits = digits.substring(2);
        return digits;
    }
    private boolean isTrue(String value) {
        return "yes".equalsIgnoreCase(value.trim()) || "true".equalsIgnoreCase(value.trim()) || "1".equals(value.trim());
    }
    private String value(List<String> row, Map<String,Integer> map, String key) {
        Integer index = map.get(key);
        return index == null || index < 0 || index >= row.size() ? "" : row.get(index).trim();
    }
    private String safe(String value) { return value == null ? "" : value; }
    private boolean containsIgnoreCase(List<String> values, String target) {
        if (target == null) return false;
        for (String value : values) if (value.equalsIgnoreCase(target.trim())) return true;
        return false;
    }
    private String canonical(List<String> values, String target) {
        if (target == null) return null;
        for (String value : values) if (value.equalsIgnoreCase(target.trim())) return value;
        return null;
    }
    private String normalizeHeader(String value) {
        return value == null ? "" : value.replace("\uFEFF", "").trim().toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]", "");
    }
    private Map<String,Integer> headerMap(List<String> headerRow) {
        Map<String,Integer> map = new HashMap<>();
        for (int i=0; i<headerRow.size(); i++) {
            String h = normalizeHeader(headerRow.get(i));
            if (h.equals("name") || h.equals("contactname")) map.put("name", i);
            else if (h.equals("phone") || h.equals("phonenumber") || h.equals("mobile") || h.equals("mobilenumber")) map.put("phone", i);
            else if (h.equals("email") || h.equals("emailaddress")) map.put("email", i);
            else if (h.equals("address")) map.put("address", i);
            else if (h.equals("favorite") || h.equals("favourite") || h.equals("isfavorite")) map.put("favorite", i);
            else if (h.equals("group") || h.equals("groupname") || h.equals("contactgroup")) map.put("group", i);
        }
        return map;
    }

    /** RFC-4180-style parser; supports quoted commas and line breaks. */
    private List<List<String>> parseCsv(BufferedReader reader) throws IOException {
        List<List<String>> records = new ArrayList<>();
        List<String> row = new ArrayList<>();
        StringBuilder field = new StringBuilder();
        boolean quoted = false;
        int ch;
        while ((ch = reader.read()) != -1) {
            char c = (char) ch;
            if (quoted) {
                if (c == '"') {
                    reader.mark(1);
                    int next = reader.read();
                    if (next == '"') field.append('"');
                    else { quoted = false; if (next != -1) reader.reset(); }
                } else field.append(c);
            } else if (c == '"' && field.length() == 0) quoted = true;
            else if (c == ',') { row.add(field.toString()); field.setLength(0); }
            else if (c == '\n') { row.add(stripCR(field.toString())); field.setLength(0); records.add(row); row = new ArrayList<>(); }
            else field.append(c);
        }
        if (quoted) throw new IOException("Unclosed quoted CSV field");
        if (field.length() > 0 || !row.isEmpty()) { row.add(stripCR(field.toString())); records.add(row); }
        return records;
    }
    private String stripCR(String value) { return value.endsWith("\r") ? value.substring(0, value.length()-1) : value; }
}
