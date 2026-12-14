package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.User;
import service.UserService;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Check login session
        if (session == null ||
                session.getAttribute("userId") == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp"
            );
            return;
        }

        String userId = (String) session.getAttribute("userId");

        // Get UserService from application scope
        UserService userService =
                (UserService) getServletContext()
                .getAttribute("userService");

        if (userService == null) {

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "User service unavailable."
            );
            return;
        }

        // Retrieve logged-in user's latest details
        User user = userService.findById(userId);

        if (user == null) {

            session.invalidate();

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp"
            );
            return;
        }

        // Refresh session details
        session.setAttribute("loggedInUser", user);
        session.setAttribute("userName", user.getFullName());
        session.setAttribute("userEmail", user.getEmail());

        // Send profile details to JSP
        request.setAttribute("user", user);

        request.getRequestDispatcher("/profile.jsp")
                .forward(request, response);
    }
}