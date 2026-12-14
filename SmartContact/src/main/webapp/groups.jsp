<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="model.Contact" %>

<%
    List<String> groups =
        (List<String>) request.getAttribute("groups");

    List<Contact> contacts =
        (List<Contact>) request.getAttribute("groupContacts");

    Map<String, Integer> groupCounts =
        (Map<String, Integer>) request.getAttribute("groupCounts");

    String selectedGroup =
        (String) request.getAttribute("selectedGroup");

    String search =
        (String) request.getAttribute("search");

    if (search == null) {
        search = "";
    }

    String message =
        (String) session.getAttribute("groupMessage");

    session.removeAttribute("groupMessage");

    String context = request.getContextPath();
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Contact Groups | Smart Contact</title>

    <link rel="stylesheet"
          href="<%= context %>/css/style.css">

    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap"
          rel="stylesheet">

    <style>

        .groups-page {
            padding: 30px;
            font-family: 'Inter', sans-serif;
        }

        /* Back to Dashboard */

        .groups-top-bar {
            display: flex;
            justify-content: flex-start;
            margin-bottom: 22px;
        }

        .back-dashboard-btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 11px 20px;
            background: linear-gradient(135deg, #4f46e5, #7c3aed);
            color: #ffffff;
            text-decoration: none;
            font-size: 14px;
            font-weight: 700;
            border-radius: 10px;
            box-shadow: 0 5px 14px rgba(79, 70, 229, 0.18);
            transition: all 0.3s ease;
        }

        .back-dashboard-btn:hover {
            background: linear-gradient(135deg, #4338ca, #6d28d9);
            transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(79, 70, 229, 0.25);
            color: white;
        }

        /* Header */

        .groups-header {
            margin-bottom: 25px;
        }

        .groups-header h1 {
            font-size: 28px;
            color: #172554;
            margin-bottom: 8px;
        }

        .groups-header p {
            color: #64748b;
            font-size: 14px;
        }

        /* Group Cards */

        .group-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(160px, 1fr));
            gap: 18px;
            margin-bottom: 30px;
        }

        .group-card {
            background: white;
            border-radius: 15px;
            padding: 20px;
            text-decoration: none;
            color: #1e293b;
            border: 2px solid transparent;
            box-shadow: 0 5px 18px rgba(0,0,0,0.05);
            transition: 0.25s;
        }

        .group-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 25px rgba(0,0,0,0.09);
        }

        .group-card.active {
            border-color: #4f46e5;
            background: #eef2ff;
        }

        .group-icon {
            font-size: 28px;
            margin-bottom: 12px;
        }

        .group-card h3 {
            font-size: 15px;
            margin-bottom: 8px;
        }

        .group-count {
            color: #64748b;
            font-size: 13px;
        }

        /* Group Content */

        .group-content {
            background: white;
            border-radius: 16px;
            padding: 25px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.05);
        }

        .group-content-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
            flex-wrap: wrap;
            margin-bottom: 22px;
        }

        .group-content-header h2 {
            color: #1e293b;
            font-size: 20px;
        }

        /* Search */

        .group-search {
            display: flex;
            gap: 8px;
        }

        .group-search input {
            padding: 11px 14px;
            border: 1px solid #dbe3f0;
            border-radius: 9px;
            outline: none;
        }

        .group-search button {
            border: none;
            padding: 11px 18px;
            border-radius: 9px;
            color: white;
            background: #4f46e5;
            cursor: pointer;
        }

        /* Export Button */

        .group-export-section {
            display: flex;
            justify-content: flex-end;
            margin-bottom: 20px;
        }

        .group-export-btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 12px 22px;
            border: none;
            border-radius: 10px;
            background: linear-gradient(135deg, #2563eb, #7c3aed);
            color: white;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .group-export-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 15px rgba(79, 70, 229, 0.25);
        }

        /* Table */

        .group-table {
            width: 100%;
            border-collapse: collapse;
        }

        .group-table th,
        .group-table td {
            padding: 15px 12px;
            text-align: left;
            border-bottom: 1px solid #edf0f5;
            font-size: 13px;
        }

        .group-table th {
            background: #f8fafc;
            color: #64748b;
        }

        .group-table td {
            color: #334155;
        }

        .group-select {
            padding: 9px;
            border: 1px solid #dbe3f0;
            border-radius: 8px;
            outline: none;
        }

        .move-btn {
            padding: 9px 13px;
            border: none;
            background: #4f46e5;
            color: white;
            border-radius: 8px;
            cursor: pointer;
            transition: 0.3s;
        }

        .move-btn:hover {
            background: #3730a3;
        }

        /* Empty State */

        .empty-groups {
            text-align: center;
            padding: 45px 15px;
            color: #64748b;
        }

        .empty-groups h2 {
            margin-bottom: 10px;
        }

        /* Success Message */

        .group-message {
            background: #dcfce7;
            color: #166534;
            padding: 13px 16px;
            border-radius: 9px;
            margin-bottom: 20px;
        }

        /* Responsive */

        @media(max-width: 768px) {

            .groups-page {
                padding: 15px;
            }

            .group-content {
                overflow-x: auto;
            }

            .group-table {
                min-width: 750px;
            }

            .group-content-header {
                align-items: flex-start;
            }

            .group-search {
                width: 100%;
            }

            .group-search input {
                flex: 1;
                min-width: 0;
            }

            .group-export-section {
                justify-content: flex-start;
            }
        }

        @media(max-width: 600px) {

            .back-dashboard-btn {
                width: 100%;
                justify-content: center;
            }

            .group-export-btn {
                width: 100%;
            }
        }
        .group-management-panel {
    background: #ffffff;
    padding: 28px;
    margin: 25px 0;
    border-radius: 18px;
    box-shadow: 0 8px 25px rgba(30, 64, 175, 0.08);
}

.group-management-panel h2 {
    color: #172554;
    margin-bottom: 8px;
}

.group-management-panel p {
    color: #64748b;
    margin-bottom: 22px;
}

.group-management-form {
    display: flex;
    gap: 12px;
    margin-bottom: 25px;
}

.group-management-form input,
.group-management-actions input {
    padding: 12px 14px;
    border: 1px solid #dbe3ef;
    border-radius: 9px;
    outline: none;
    min-width: 0;
}

.group-management-form input {
    flex: 1;
}

.group-management-form button,
.group-management-actions button {
    padding: 11px 17px;
    border: none;
    border-radius: 9px;
    background: linear-gradient(135deg, #3157ee, #7042e8);
    color: white;
    font-weight: 600;
    cursor: pointer;
}

.group-management-list {
    display: grid;
    gap: 12px;
}

.group-management-item {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 18px;
    padding: 17px;
    background: #f8faff;
    border: 1px solid #e5eaf5;
    border-radius: 12px;
}

.group-management-item strong {
    display: block;
    color: #1e293b;
    margin-bottom: 5px;
}

.group-management-item span {
    color: #64748b;
    font-size: 13px;
}

.group-management-actions {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
    gap: 10px;
}

.group-management-actions form {
    display: flex;
    gap: 7px;
}

.group-management-actions .delete-group-btn {
    background: #ef4444;
}

.default-group-label {
    background: #e0e7ff;
    color: #4338ca !important;
    padding: 7px 12px;
    border-radius: 20px;
    font-weight: 600;
}

@media(max-width: 700px) {

    .group-management-form {
        flex-direction: column;
    }

    .group-management-item {
        align-items: flex-start;
        flex-direction: column;
    }

    .group-management-actions {
        width: 100%;
        flex-direction: column;
        align-items: stretch;
    }

    .group-management-actions form {
        width: 100%;
    }

    .group-management-actions input {
        flex: 1;
    }
}

    </style>
</head>

<body>

<div class="groups-page">

    <!-- BACK TO DASHBOARD -->

    <div class="groups-top-bar">

        <a href="<%= context %>/dashboard"
           class="back-dashboard-btn">

            ← Back to Dashboard

        </a>

    </div>

    <!-- PAGE HEADER -->

    <div class="groups-header">

        <h1>🗂️ Contact Groups</h1>

        <p>Organize and manage your contacts by categories.</p>

    </div>

    <!-- SUCCESS MESSAGE -->

    <% if (message != null) { %>

        <div class="group-message">
            <%= message %>
        </div>

    <% } %>
    
    <div class="group-management-panel">

    <h2>⚙️ Manage Contact Groups</h2>

    <p>Create and manage your contact groups.</p>

    <!-- Add Group -->
    <form action="<%= context %>/group-action"
          method="post"
          class="group-management-form">

        <input type="hidden"
               name="action"
               value="add">

        <input type="text"
               name="groupName"
               placeholder="Enter new group name"
               maxlength="30"
               required>

        <button type="submit">
            + Create Group
        </button>

    </form>

    <div class="group-management-list">

        <% for (String group : groups) { %>

            <div class="group-management-item">

                <div>
                    <strong><%= group %></strong>

                    <span>
                        <%= groupCounts.getOrDefault(group, 0) %>
                        Contacts
                    </span>
                </div>

                <% if (!utils.GroupFileHandler.isDefaultGroup(group)) { %>

                    <div class="group-management-actions">

                        <!-- Rename Group -->
                        <form action="<%= context %>/group-action"
                              method="post">

                            <input type="hidden"
                                   name="action"
                                   value="rename">

                            <input type="hidden"
                                   name="oldGroupName"
                                   value="<%= group %>">

                            <input type="text"
                                   name="newGroupName"
                                   placeholder="New group name"
                                   maxlength="30"
                                   required>

                            <button type="submit">
                                Rename
                            </button>

                        </form>

                        <!-- Delete Group -->
                        <form action="<%= context %>/group-action"
                              method="post"
                              onsubmit="return confirm('Delete this group? Its contacts will be moved to Others.');">

                            <input type="hidden"
                                   name="action"
                                   value="delete">

                            <input type="hidden"
                                   name="groupName"
                                   value="<%= group %>">

                            <button type="submit"
                                    class="delete-group-btn">
                                Delete
                            </button>

                        </form>

                    </div>

                <% } else { %>

                    <span class="default-group-label">
                        Default Group
                    </span>

                <% } %>

            </div>

        <% } %>

    </div>

</div>

    <!-- GROUP CARDS -->

    <div class="group-cards">

        <% for (String group : groups) {

            String icon = "📁";

            switch(group) {

                case "Family":
                    icon = "👨‍👩‍👧";
                    break;

                case "Friends":
                    icon = "👥";
                    break;

                case "Work":
                    icon = "💼";
                    break;

                case "College":
                    icon = "🎓";
                    break;

                case "Others":
                    icon = "📁";
                    break;
            }

            int count = groupCounts.get(group);
        %>

            <a class="group-card <%= group.equals(selectedGroup) ? "active" : "" %>"
               href="<%= context %>/groups?group=<%= java.net.URLEncoder.encode(group, "UTF-8") %>">

                <div class="group-icon">
                    <%= icon %>
                </div>

                <h3><%= group %></h3>

                <div class="group-count">
                    <%= count %> Contacts
                </div>

            </a>

        <% } %>

    </div>

    <!-- SELECTED GROUP CONTENT -->

    <div class="group-content">

        <div class="group-content-header">

            <h2>
                <%= selectedGroup %> Contacts
                (<%= contacts.size() %>)
            </h2>

            <!-- SEARCH FORM -->

            <form action="<%= context %>/groups"
                  method="get"
                  class="group-search">

                <input type="hidden"
                       name="group"
                       value="<%= selectedGroup %>">

                <input type="text"
                       name="q"
                       placeholder="Search contacts..."
                       value="<%= search %>">

                <button type="submit">
                    Search
                </button>

            </form>

        </div>

        <!-- EXPORT SELECTED GROUP -->

        <div class="group-export-section">

            <form action="<%= context %>/export-contacts"
                  method="get">

                <input type="hidden"
                       name="group"
                       value="<%= selectedGroup %>">

                <button type="submit"
                        class="group-export-btn">

                    📥 Export <%= selectedGroup %> Contacts

                </button>

            </form>

        </div>

        <!-- CONTACTS TABLE -->

        <% if (contacts.isEmpty()) { %>

            <div class="empty-groups">

                <h2>📭 No Contacts Found</h2>

                <p>No contacts available in this group.</p>

            </div>

        <% } else { %>

            <table class="group-table">

                <thead>

                    <tr>

                        <th>ID</th>
                        <th>Name</th>
                        <th>Phone</th>
                        <th>Email</th>
                        <th>Current Group</th>
                        <th>Change Group</th>

                    </tr>

                </thead>

                <tbody>

                    <% for (Contact contact : contacts) { %>

                        <tr>

                            <td>
                                <%= contact.getContactId() %>
                            </td>

                            <td>
                                <%= contact.getName() %>
                            </td>

                            <td>
                                <%= contact.getPhoneNumber() %>
                            </td>

                            <td>
                                <%= contact.getEmail() %>
                            </td>

                            <td>
                                <%= contact.getGroupName() %>
                            </td>

                            <td>

                                <form action="<%= context %>/assign-contact-group"
                                      method="post">

                                    <input type="hidden"
                                           name="contactId"
                                           value="<%= contact.getContactId() %>">

                                    <select name="groupName"
                                            class="group-select">

                                        <% for (String group : groups) { %>

                                            <option value="<%= group %>"
                                                <%= group.equals(contact.getGroupName())
                                                    ? "selected" : "" %>>

                                                <%= group %>

                                            </option>

                                        <% } %>

                                    </select>

                                    <button type="submit"
                                            class="move-btn">

                                        Move

                                    </button>

                                </form>

                            </td>

                        </tr>

                    <% } %>

                </tbody>

            </table>

        <% } %>

    </div>

</div>

</body>
</html>