<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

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
    Contact contact =
        (Contact) request.getAttribute("contact");

    if (contact == null) {
        response.sendRedirect(
            request.getContextPath() + "/dashboard"
        );
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Contact Details | SmartContact</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

</head>

<body class="details-page">

    <div class="details-container">

        <a href="${pageContext.request.contextPath}/dashboard"
           class="details-back">

            ← Back to Dashboard

        </a>


        <div class="details-card">

            <div class="details-profile-header">

                <div class="details-avatar">

                    <%= escapeHTML(
                        contact.getName().substring(0, 1).toUpperCase()
                    ) %>

                </div>

                <h1>
                    <%= escapeHTML(contact.getName()) %>
                </h1>

                <p>Contact ID: #<%= contact.getContactId() %></p>

                <% if (contact.isFavorite()) { %>

                    <span class="details-favorite">
                        ⭐ Favorite Contact
                    </span>

                <% } else { %>

                    <span class="details-regular">
                        Regular Contact
                    </span>

                <% } %>

            </div>


            <div class="details-information">

                <div class="detail-item">

                    <span>📞</span>

                    <div>
                        <label>Phone Number</label>

                        <h3>
                            <%= escapeHTML(contact.getPhoneNumber()) %>
                        </h3>
                    </div>

                </div>


                <div class="detail-item">

                    <span>✉️</span>

                    <div>
                        <label>Email Address</label>

                        <h3>
                            <%= contact.getEmail().isEmpty()
                                ? "Not provided"
                                : escapeHTML(contact.getEmail()) %>
                        </h3>
                    </div>

                </div>


                <div class="detail-item">

                    <span>📍</span>

                    <div>
                        <label>Address</label>

                        <h3>
                            <%= contact.getAddress().isEmpty()
                                ? "Not provided"
                                : escapeHTML(contact.getAddress()) %>
                        </h3>
                    </div>

                </div>

            </div>


            <div class="details-actions">

                <a href="${pageContext.request.contextPath}/update-contact?id=<%= contact.getContactId() %>"
                   class="details-edit">

                    ✏️ Edit Contact

                </a>


                <form action="${pageContext.request.contextPath}/favorite-contact"
                      method="post">

                    <input type="hidden"
                           name="id"
                           value="<%= contact.getContactId() %>">

                    <% if (contact.isFavorite()) { %>

                        <input type="hidden"
                               name="action"
                               value="remove">

                        <button class="details-favorite-button"
                                type="submit">

                            ☆ Remove Favorite

                        </button>

                    <% } else { %>

                        <input type="hidden"
                               name="action"
                               value="add">

                        <button class="details-favorite-button"
                                type="submit">

                            ⭐ Add Favorite

                        </button>

                    <% } %>

                </form>

            </div>

        </div>

    </div>
<script src="<%= request.getContextPath() %>/js/script.js"></script>
</body>
</html>