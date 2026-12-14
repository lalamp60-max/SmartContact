<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%@ page import="backup.BackupService.BackupData" %>

<%
    BackupData backupData =
            (BackupData) request.getAttribute("backupData");

    if (backupData == null) {
        response.sendRedirect(
                request.getContextPath() + "/restore.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Confirm Restore | SmartContact</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
            background: linear-gradient(135deg, #e9efff, #f4eaff);
            font-family: Arial, sans-serif;
        }

        .confirmation-card {
            background: white;
            width: 100%;
            max-width: 540px;
            padding: 35px;
            border-radius: 18px;
            box-shadow: 0 12px 35px rgba(40, 50, 100, 0.12);
        }

        h1 {
            color: #3157ee;
        }

        .details {
            background: #f5f6ff;
            padding: 20px;
            border-radius: 12px;
            margin: 20px 0;
        }

        .details p {
            color: #444;
            margin: 12px 0;
        }

        .warning {
            background: #fff2d8;
            color: #9a6700;
            padding: 15px;
            border-radius: 9px;
            line-height: 1.6;
        }

        .actions {
            display: flex;
            gap: 12px;
            margin-top: 25px;
        }

        button, .cancel {
            flex: 1;
            padding: 13px;
            border: none;
            border-radius: 9px;
            font-size: 15px;
            font-weight: bold;
            cursor: pointer;
            text-align: center;
            text-decoration: none;
        }

        .confirm {
            background: #3157ee;
            color: white;
        }

        .cancel {
            background: #eeeeee;
            color: #333;
        }
    </style>
</head>

<body>

<div class="confirmation-card">

    <h1>Confirm Backup Restore</h1>

    <p>Your backup file has passed validation.</p>

    <div class="details">

        <h3>Backup Information</h3>

        <p>
            <strong>Total Contacts:</strong>
            <%= backupData.getContacts().size() %>
        </p>

        <p>
            <strong>Total Groups:</strong>
            <%= backupData.getGroups().size() %>
        </p>

        <p>
            <strong>Backup Status:</strong>
            Valid
        </p>

    </div>

    <div class="warning">
        Warning: Continuing will replace your existing contacts
        and groups with the contents of this backup.
        This action cannot be undone through the application.
    </div>

    <form action="<%= request.getContextPath() %>/restore"
          method="post">

        <input type="hidden"
               name="action"
               value="confirm">

        <input type="hidden"
               name="confirmation"
               value="yes">

        <div class="actions">

            <button class="confirm" type="submit">
                Confirm Restore
            </button>

            <a class="cancel"
               href="<%= request.getContextPath() %>/dashboard.jsp">
                Cancel
            </a>

        </div>

    </form>

</div>

</body>
</html>