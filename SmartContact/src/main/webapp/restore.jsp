<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Restore Backup | SmartContact</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, #e9efff, #f4eaff);
            font-family: Arial, sans-serif;
            padding: 20px;
        }

        .restore-card {
            width: 100%;
            max-width: 520px;
            background: white;
            padding: 35px;
            border-radius: 18px;
            box-shadow: 0 12px 35px rgba(40, 50, 100, 0.12);
        }

        h1 {
            color: #3157ee;
            margin-top: 0;
        }

        .description {
            color: #666;
            line-height: 1.6;
        }

        .upload-area {
            margin: 25px 0;
            padding: 25px;
            border: 2px dashed #9aa9ed;
            border-radius: 12px;
            background: #f7f8ff;
        }

        input[type="file"] {
            width: 100%;
            margin-top: 15px;
        }

        button {
            width: 100%;
            padding: 13px;
            border: none;
            border-radius: 9px;
            color: white;
            background: linear-gradient(135deg, #3157ee, #7042e8);
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
        }

        button:hover {
            opacity: 0.9;
        }

        .back-link {
            display: block;
            text-align: center;
            margin-top: 20px;
            color: #3157ee;
            text-decoration: none;
        }

        .error {
            background: #ffe8e8;
            color: #b42318;
            padding: 12px;
            border-radius: 8px;
            margin-bottom: 15px;
        }

        .warning {
            margin-top: 20px;
            color: #9a6700;
            background: #fff6d8;
            padding: 12px;
            border-radius: 8px;
            line-height: 1.5;
        }
    </style>
</head>

<body>

<div class="restore-card">

    <h1>Restore Backup</h1>

    <p class="description">
        Upload your previously downloaded SmartContact backup ZIP file.
        Your backup will be validated before restoration.
    </p>

    <%
        String errorMessage =
                (String) request.getAttribute("errorMessage");

        if ("expired".equals(request.getParameter("status"))) {
            errorMessage = "Your restore session expired. Please upload the backup again.";
        }

        if (errorMessage != null) {
    %>

        <div class="error">
            <%= errorMessage %>
        </div>

    <%
        }
    %>

    <form action="<%= request.getContextPath() %>/restore"
          method="post"
          enctype="multipart/form-data">

        <div class="upload-area">

            <strong>Select Backup ZIP File</strong>

            <input type="file"
                   name="backupFile"
                   accept=".zip,application/zip"
                   required>

        </div>

        <div class="warning">
            Important: Restoring a backup replaces your existing
            contacts and groups after confirmation.
        </div>

        <br>

        <button type="submit">
            Validate Backup
        </button>

    </form>

    <a class="back-link"
       href="<%= request.getContextPath() %>/dashboard.jsp">
        ← Back to Dashboard
    </a>

</div>

</body>
</html>