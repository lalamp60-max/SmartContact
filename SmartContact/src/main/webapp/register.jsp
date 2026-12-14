<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    if (session.getAttribute("loggedInUser") != null) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }

    String errorMessage = (String) request.getAttribute("errorMessage");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Register | SmartContact</title>

<style>
* {
    box-sizing: border-box;
}
body {
    margin: 0;
    font-family: Arial,sans-serif;
}
.auth-wrapper {
    min-height: 100vh;
    display: flex;
    justify-content: center;
    align-items: center;
    background: linear-gradient(135deg,#3157ee,#7042e8);
}
.auth-card {
    width: 410px;
    max-width: 92%;
    padding: 38px;
    background: white;
    border-radius: 18px;
    box-shadow: 0 15px 45px rgba(0,0,0,.18);
}
.auth-card h1 {
    text-align: center;
    color: #3157ee;
}
.auth-card p {
    text-align: center;
    color: #777;
}
.auth-card label {
    display: block;
    margin: 15px 0 7px;
    font-weight: bold;
}
.auth-card input {
    width: 100%;
    padding: 12px;
    border: 1px solid #ddd;
    border-radius: 8px;
}
.auth-card button {
    width: 100%;
    padding: 13px;
    margin-top: 22px;
    border: none;
    border-radius: 8px;
    color: white;
    background: linear-gradient(90deg,#3157ee,#7042e8);
    cursor: pointer;
    font-size: 16px;
}
.auth-link {
    text-align: center;
    margin-top: 20px;
}
.auth-link a {
    color: #3157ee;
    text-decoration: none;
    font-weight: bold;
}
.error {
    background: #ffe5e5;
    color: #b00020;
    padding: 11px;
    border-radius: 7px;
}
</style>
</head>

<body>

<div class="auth-wrapper">
    <div class="auth-card">

        <h1>Create Account</h1>
        <p>Join SmartContact Management System</p>

        <% if (errorMessage != null) { %>
            <div class="error"><%=errorMessage%></div>
        <% } %>

        <form action="<%=request.getContextPath()%>/register"
              method="post">

            <label>Full Name</label>
            <input type="text"
                   name="fullName"
                   minlength="2"
                   maxlength="60"
                   required>

            <label>Email Address</label>
            <input type="email"
                   name="email"
                   required>

            <label>Password</label>
            <input type="password"
                   name="password"
                   minlength="8"
                   maxlength="128"
                   required>

            <label>Confirm Password</label>
            <input type="password"
                   name="confirmPassword"
                   minlength="8"
                   maxlength="128"
                   required>

            <button type="submit">Create Account</button>
        </form>

        <div class="auth-link">
            Already have an account?
            <a href="<%=request.getContextPath()%>/login.jsp">
                Login
            </a>
        </div>

    </div>
</div>

</body>
</html>