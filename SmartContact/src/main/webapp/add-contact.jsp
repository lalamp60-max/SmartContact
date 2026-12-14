<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%
    String error = (String) request.getAttribute("error");

    String name = request.getAttribute("name") == null
            ? "" : (String) request.getAttribute("name");

    String phone = request.getAttribute("phone") == null
            ? "" : (String) request.getAttribute("phone");

    String email = request.getAttribute("email") == null
            ? "" : (String) request.getAttribute("email");

    String address = request.getAttribute("address") == null
            ? "" : (String) request.getAttribute("address");

    String selectedGroup = (String) request.getAttribute("selectedGroup");

    if (selectedGroup == null) {
        selectedGroup = "Others";
    }

    List<String> groups =
    	    (List<String>) request.getAttribute("groups");

    	if (groups == null) {
    	    groups = new java.util.ArrayList<>();
    	}

    String context = request.getContextPath();
%>

<%!
    public String escapeHtml(String value) {
        if (value == null) return "";

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<!DOCTYPE html>
<html>
<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Add Contact | Smart Contact</title>

    <link rel="stylesheet"
          href="<%= context %>/css/style.css">

    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap"
          rel="stylesheet">

    <style>

        .form-page {
            min-height: 100vh;
            padding: 45px 20px;
            background: linear-gradient(135deg, #eef2ff, #f8faff, #e0f2fe);
            font-family: 'Inter', sans-serif;
        }

        .form-container {
            max-width: 750px;
            margin: 0 auto;
            background: white;
            padding: 38px;
            border-radius: 22px;
            box-shadow: 0 15px 45px rgba(30, 64, 175, 0.10);
        }

        .form-heading {
            text-align: center;
            margin-bottom: 30px;
        }

        .form-icon {
            width: 75px;
            height: 75px;
            margin: 0 auto 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, #4f46e5, #7c3aed);
            color: white;
            font-size: 34px;
            border-radius: 22px;
        }

        .form-heading h1 {
            color: #172554;
            margin-bottom: 8px;
            font-size: 28px;
        }

        .form-heading p {
            color: #64748b;
        }

        .contact-form {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 22px;
        }

        .form-group {
            display: flex;
            flex-direction: column;
            gap: 9px;
        }

        .form-group.full-width {
            grid-column: 1 / -1;
        }

        .form-group label {
            font-weight: 600;
            color: #334155;
            font-size: 14px;
        }

        .form-group input,
        .form-group textarea,
        .form-group select {
            width: 100%;
            padding: 14px 15px;
            border: 1px solid #dbe3ef;
            border-radius: 11px;
            outline: none;
            font-size: 15px;
            font-family: inherit;
            box-sizing: border-box;
            background: white;
            color: #334155;
            transition: 0.3s;
        }

        .form-group input:focus,
        .form-group textarea:focus,
        .form-group select:focus {
            border-color: #6366f1;
            box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.12);
        }

        .form-group textarea {
            min-height: 110px;
            resize: vertical;
        }

        .required {
            color: #ef4444;
        }

        .error-message {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fecaca;
            padding: 13px 16px;
            border-radius: 10px;
            margin-bottom: 22px;
        }

        .form-actions {
            grid-column: 1 / -1;
            display: flex;
            gap: 14px;
            margin-top: 8px;
        }

        .submit-btn,
        .cancel-btn {
            flex: 1;
            padding: 14px;
            border: none;
            border-radius: 11px;
            font-size: 15px;
            font-weight: 700;
            text-align: center;
            text-decoration: none;
            cursor: pointer;
            transition: 0.3s;
        }

        .submit-btn {
            background: linear-gradient(135deg, #4f46e5, #7c3aed);
            color: white;
        }

        .cancel-btn {
            background: #f1f5f9;
            color: #334155;
        }

        .submit-btn:hover,
        .cancel-btn:hover {
            transform: translateY(-3px);
        }

        .back-link {
            display: inline-block;
            margin-bottom: 20px;
            color: #4f46e5;
            text-decoration: none;
            font-weight: 600;
        }

        @media(max-width: 600px) {

            .form-container {
                padding: 25px 18px;
            }

            .contact-form {
                grid-template-columns: 1fr;
            }

            .form-group.full-width,
            .form-actions {
                grid-column: auto;
            }

            .form-actions {
                flex-direction: column;
            }
        }

    </style>

</head>

<body>

<div class="form-page">

    <div class="form-container">

        <a href="<%= context %>/dashboard" class="back-link">
            ← Back to Dashboard
        </a>

        <div class="form-heading">

            <div class="form-icon">👤</div>

            <h1>Add New Contact</h1>

            <p>Save a new contact to your smart contact manager.</p>

        </div>

        <% if (error != null) { %>

            <div class="error-message">
                ⚠️ <%= escapeHtml(error) %>
            </div>

        <% } %>

        <form action="<%= context %>/add-contact"
              method="post"
              class="contact-form">

            <!-- NAME -->

            <div class="form-group full-width">

                <label for="name">
                    Full Name <span class="required">*</span>
                </label>

                <input type="text"
                       id="name"
                       name="name"
                       placeholder="Enter full name"
                       maxlength="100"
                       required
                       value="<%= escapeHtml(name) %>">

            </div>

            <!-- PHONE -->

            <div class="form-group">

                <label for="phone">
                    Phone Number <span class="required">*</span>
                </label>

                <input type="tel"
                       id="phone"
                       name="phone"
                       placeholder="Enter phone number"
                       maxlength="20"
                       required
                       value="<%= escapeHtml(phone) %>">

            </div>

            <!-- EMAIL -->

            <div class="form-group">

                <label for="email">
                    Email Address
                </label>

                <input type="email"
                       id="email"
                       name="email"
                       placeholder="example@gmail.com"
                       maxlength="150"
                       value="<%= escapeHtml(email) %>">

            </div>

            <!-- CONTACT GROUP -->

            <div class="form-group full-width">

                <label for="groupName">
                    Contact Group <span class="required">*</span>
                </label>

                <select id="groupName"
                        name="groupName"
                        required>

                    <% for (String group : groups) { %>

                        <option value="<%= group %>"
                            <%= group.equals(selectedGroup) ? "selected" : "" %>>

                            <%= group %>

                        </option>

                    <% } %>

                </select>

            </div>

            <!-- ADDRESS -->

            <div class="form-group full-width">

                <label for="address">
                    Address
                </label>

                <textarea id="address"
                          name="address"
                          maxlength="500"
                          placeholder="Enter contact address"><%= escapeHtml(address) %></textarea>

            </div>

            <!-- BUTTONS -->

            <div class="form-actions">

                <button type="submit" class="submit-btn">
                    + Save Contact
                </button>

                <a href="<%= context %>/dashboard"
                   class="cancel-btn">
                    Cancel
                </a>

            </div>

        </form>

    </div>

</div>

<script src="<%= context %>/js/script.js"></script>

</body>
</html>