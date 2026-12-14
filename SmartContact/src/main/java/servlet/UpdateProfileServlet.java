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

@WebServlet("/update-profile")
public class UpdateProfileServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (session == null ||
                session.getAttribute("userId") == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp"
            );
            return;
        }

        String userId = (String) session.getAttribute("userId");

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");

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

        String error = userService.updateProfile(
                userId,
                fullName,
                email
        );

        if (error != null) {

            session.setAttribute("profileError", error);

        } else {

            User updatedUser = userService.findById(userId);

            session.setAttribute("loggedInUser", updatedUser);
            session.setAttribute(
                    "userName",
                    updatedUser.getFullName()
            );
            session.setAttribute(
                    "userEmail",
                    updatedUser.getEmail()
            );

            session.setAttribute(
                    "profileSuccess",
                    "Your profile has been updated successfully!"
            );
        }

        response.sendRedirect(
                request.getContextPath() + "/profile"
        );
    }
}