package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.User;
import service.UserService;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.sendRedirect(
                request.getContextPath() + "/register.jsp"
        );
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword =
                request.getParameter("confirmPassword");

        if (fullName == null || email == null
                || password == null || confirmPassword == null) {

            request.setAttribute(
                    "errorMessage",
                    "Please fill in all fields."
            );

            request.getRequestDispatcher("/register.jsp")
                    .forward(request, response);
            return;
        }

        if (!password.equals(confirmPassword)) {

            request.setAttribute(
                    "errorMessage",
                    "Passwords do not match."
            );

            request.getRequestDispatcher("/register.jsp")
                    .forward(request, response);
            return;
        }

        UserService userService =
                (UserService) getServletContext()
                .getAttribute("userService");

        User user = userService.registerUser(
                fullName, email, password
        );

        if (user == null) {

            request.setAttribute(
                    "errorMessage",
                    "Registration failed. Check your details or use another email."
            );

            request.getRequestDispatcher("/register.jsp")
                    .forward(request, response);
            return;
        }

        request.setAttribute(
                "successMessage",
                "Registration successful! Please login."
        );

        request.getRequestDispatcher("/login.jsp")
                .forward(request, response);
    }
}