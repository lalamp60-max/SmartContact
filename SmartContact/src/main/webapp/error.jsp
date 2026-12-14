<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">

<title>Error | Smart Contact Manager</title>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: Arial, sans-serif;
    min-height: 100vh;

    display: flex;
    justify-content: center;
    align-items: center;

    background: linear-gradient(135deg, #e0eaff, #f5e9ff);
}

.error-container {
    width: 90%;
    max-width: 500px;

    background: white;
    padding: 45px 35px;

    border-radius: 20px;
    text-align: center;

    box-shadow: 0 15px 40px rgba(0,0,0,0.12);
}

.error-icon {
    font-size: 65px;
    margin-bottom: 20px;
}

h1 {
    color: #e74c3c;
    margin-bottom: 15px;
}

p {
    color: #64748b;
    line-height: 1.6;
    margin-bottom: 25px;
}

.home-button {
    display: inline-block;

    padding: 13px 25px;

    background: linear-gradient(135deg, #2563eb, #7c3aed);

    color: white;
    text-decoration: none;

    border-radius: 10px;
    font-weight: bold;

    transition: 0.3s;
}

.home-button:hover {
    transform: translateY(-3px);
    box-shadow: 0 8px 18px rgba(37,99,235,0.25);
}

</style>
</head>

<body>

<div class="error-container">

    <div class="error-icon">⚠️</div>

    <h1>Oops! Something Went Wrong</h1>

    <p>
        Sorry! An unexpected error occurred.
        Please return to the dashboard and try again.
    </p>

    <a href="<%= request.getContextPath() %>/dashboard"
       class="home-button">
        Back to Dashboard
    </a>

</div>
<script src="<%= request.getContextPath() %>/js/script.js"></script>
</body>
</html>