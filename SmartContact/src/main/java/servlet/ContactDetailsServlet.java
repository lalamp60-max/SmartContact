package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.Contact;
import service.ContactService;

@WebServlet("/contact-details")
public class ContactDetailsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        try {

            int id = Integer.parseInt(
                request.getParameter("id")
            );

            ContactService service =
            	    ContactServiceProvider.get(request);

            	if (service == null) {
            	    response.sendRedirect(
            	        request.getContextPath() + "/login.jsp"
            	    );
            	    return;
            	}

            if (service == null) {
                response.sendError(500, "Contact service unavailable");
                return;
            }

            Contact contact = service.searchContactById(id);

            if (contact == null) {

                response.sendRedirect(
                    request.getContextPath() + "/dashboard"
                );

                return;
            }

            request.setAttribute("contact", contact);

            request.getRequestDispatcher("/contact-details.jsp")
                   .forward(request, response);

        } catch (NumberFormatException e) {

            response.sendRedirect(
                request.getContextPath() + "/dashboard"
            );
        }
    }
}