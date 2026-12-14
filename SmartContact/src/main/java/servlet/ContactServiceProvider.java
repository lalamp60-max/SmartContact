package servlet;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import service.ContactService;

public final class ContactServiceProvider {

    private ContactServiceProvider() {
        // Utility class
    }

    public static ContactService get(HttpServletRequest request) {

        if (request == null) {
            throw new IllegalArgumentException(
                "Request cannot be null."
            );
        }

        HttpSession session = request.getSession(false);

        // User login avvakapothe service ivvakudadhu
        if (session == null ||
            session.getAttribute("loggedInUser") == null) {

            return null;
        }

        Object idValue = session.getAttribute("userId");

        if (!(idValue instanceof String)) {
            return null;
        }

        String userId = ((String) idValue).trim();

        // Invalid user ID check
        if (!userId.matches("[a-zA-Z0-9_-]{1,100}")) {
            return null;
        }

        synchronized (session) {

            Object existing =
                session.getAttribute("contactService");

            // Already existing user service ni reuse cheyyali
            if (existing instanceof ContactService) {

                ContactService service =
                    (ContactService) existing;

                if (userId.equals(service.getUserId())) {
                    return service;
                }
            }

            // New user ki separate ContactService
            ContactService service =
                new ContactService(userId);

            session.setAttribute(
                "contactService",
                service
            );

            return service;
        }
    }
}