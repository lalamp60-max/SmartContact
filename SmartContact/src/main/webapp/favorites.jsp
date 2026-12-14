<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.util.List" %>
<%@ page import="model.Contact" %>

<%!
    public String escapeHTML(String value) {

        if (value == null) return "";

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    List<Contact> favorites =
        (List<Contact>) request.getAttribute("favorites");

    Integer favoriteCount =
        (Integer) request.getAttribute("favoriteCount");

    if (favorites == null) {
        favorites = new java.util.ArrayList<Contact>();
    }

    if (favoriteCount == null) {
        favoriteCount = 0;
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Favorites | SmartContact</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

</head>

<body class="dashboard-body">

    <main class="favorites-main">

        <header class="favorites-header">

            <div>

                <span class="favorites-label">
                    SMARTCONTACT COLLECTION
                </span>

                <h1>⭐ Favorite Contacts</h1>

                <p>
                    Your most important connections in one place.
                </p>

            </div>

            <a href="${pageContext.request.contextPath}/dashboard"
               class="home-button">

                ← Dashboard

            </a>

        </header>


        <div class="favorites-count-card">

            <div class="favorites-count-icon">⭐</div>

            <div>

                <p>Total Favorite Contacts</p>

                <h2><%= favoriteCount %></h2>

            </div>

        </div>


        <% if (favorites.isEmpty()) { %>

            <div class="favorites-empty">

                <div>💛</div>

                <h2>No Favorite Contacts Yet</h2>

                <p>
                    You haven't added any contacts to your favorites.
                </p>

                <a href="${pageContext.request.contextPath}/dashboard">
                    Explore All Contacts
                </a>

            </div>

        <% } else { %>


            <section class="favorites-grid">

                <% for (Contact contact : favorites) { %>

                    <div class="favorite-contact-card">

                        <div class="favorite-card-top">

                            <div class="favorite-avatar">

                                <%= escapeHTML(
                                    contact.getName()
                                    .substring(0, 1)
                                    .toUpperCase()
                                ) %>

                            </div>

                            <span>⭐</span>

                        </div>


                        <h3>
                            <%= escapeHTML(contact.getName()) %>
                        </h3>

                        <p>
                            #<%= contact.getContactId() %>
                        </p>


                        <div class="favorite-contact-info">

                            <span>📞</span>

                            <%= escapeHTML(contact.getPhoneNumber()) %>

                        </div>


                        <div class="favorite-contact-info">

                            <span>✉️</span>

                            <%= (contact.getEmail() == null ||
     contact.getEmail().trim().isEmpty())
    ? "Not provided"
    : escapeHTML(contact.getEmail()) %>

                        </div>


                        <div class="favorite-card-actions">

                            <a href="${pageContext.request.contextPath}/contact-details?id=<%= contact.getContactId() %>"
                               class="favorite-view-button">

                                View Details

                            </a>


                            <form action="${pageContext.request.contextPath}/favorite-contact"
      method="post">

    <input type="hidden"
           name="id"
           value="<%= contact.getContactId() %>">

    <input type="hidden"
           name="action"
           value="remove">

    <input type="hidden"
           name="returnTo"
           value="favorites">

    <button type="submit"
            class="favorite-remove-button">
        ☆
    </button>

</form>

                        </div>

                    </div>

                <% } %>

            </section>

        <% } %>


        <footer class="dashboard-footer">

            © 2026 SmartContact | Favorites Management

        </footer>

    </main>
<script src="<%= request.getContextPath() %>/js/script.js"></script>
</body>
</html>