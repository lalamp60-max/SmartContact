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

@WebServlet("/favorites")
public class FavoritesServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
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
            response.sendError(500, "Contact service unavailable");
            return;
        }

        List<Contact> favorites =
            service.getFavoriteContacts();

        request.setAttribute("favorites", favorites);

        request.setAttribute(
            "favoriteCount",
            favorites.size()
        );

        request.getRequestDispatcher("/favorites.jsp")
               .forward(request, response);
    }
}