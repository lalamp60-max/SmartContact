package listener;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

import service.UserService;

@WebListener
public class ApplicationListener
        implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent event) {

        // UserService application-wide ga initialize avutundi
        UserService userService = new UserService();

        event.getServletContext().setAttribute(
            "userService",
            userService
        );

        System.out.println(
            "Smart Contact Management System Started!"
        );

        System.out.println(
            "UserService Initialized Successfully!"
        );

        System.out.println(
            "User-wise ContactService is ready!"
        );
    }

    @Override
    public void contextDestroyed(ServletContextEvent event) {

        System.out.println(
            "Smart Contact Management System Stopped!"
        );
    }
}