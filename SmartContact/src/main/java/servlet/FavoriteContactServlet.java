package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import service.ContactService;

@WebServlet("/favorite-contact")
public class FavoriteContactServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String contextPath = request.getContextPath();

        String returnTo = request.getParameter("returnTo");

        // Allow only known destinations
        String redirectPage = "favorites".equals(returnTo)
                ? "/favorites"
                : "/dashboard";

        try {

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

            String idValue = request.getParameter("id");
            String action = request.getParameter("action");

            if (idValue == null || action == null) {
                response.sendRedirect(
                        contextPath + redirectPage + "?status=error"
                );
                return;
            }

            int contactId = Integer.parseInt(idValue);

            boolean success = false;

            if ("add".equalsIgnoreCase(action)) {

                success = service.addToFavorites(contactId);

            } else if ("remove".equalsIgnoreCase(action)) {

                success = service.removeFromFavorites(contactId);

            } else {

                response.sendRedirect(
                        contextPath + redirectPage + "?status=error"
                );
                return;
            }

            if (success) {

                response.sendRedirect(
                        contextPath + redirectPage + "?status=success"
                );

            } else {

                response.sendRedirect(
                        contextPath + redirectPage + "?status=error"
                );

            }

        } catch (NumberFormatException e) {

            response.sendRedirect(
                    contextPath + redirectPage + "?status=error"
            );

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    contextPath + redirectPage + "?status=error"
            );
        }
    }
}