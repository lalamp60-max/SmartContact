package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import service.ContactService;

@WebServlet("/delete-contact")
public class DeleteContactServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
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

            boolean deleted = service.deleteContact(id);

            if (deleted) {

                response.sendRedirect(
                    request.getContextPath()
                    + "/dashboard?message=deleted"
                );

            } else {

                response.sendRedirect(
                    request.getContextPath() + "/dashboard"
                );
            }

        } catch (NumberFormatException e) {

            response.sendRedirect(
                request.getContextPath() + "/dashboard"
            );
        }
    }
}