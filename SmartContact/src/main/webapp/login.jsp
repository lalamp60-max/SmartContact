<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    if (session.getAttribute("loggedInUser") != null) {
        response.sendRedirect(request.getContextPath() + "/dashboard");
        return;
    }

    String errorMessage = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Login | SmartContact</title>

<link rel="stylesheet"
    href="<%=request.getContextPath()%>/css/style.css">

<style>
.auth-wrapper {
    min-height: 100vh;
    display: flex;
    justify-content: center;
    align-items: center;
    background: linear-gradient(135deg,#3157ee,#7042e8);
    font-family: Arial,sans-serif;
}
.auth-card {
    width: 390px;
    max-width: 90%;
    background: white;
    padding: 38px;
    border-radius: 18px;
    box-shadow: 0 15px 45px rgba(0,0,0,.18);
}
.auth-card h1 {
    text-align: center;
    color: #3157ee;
    margin-bottom: 8px;
}
.auth-card p {
    text-align: center;
    color: #777;
    margin-bottom: 25px;
}
.auth-card label {
    display: block;
    margin: 15px 0 7px;
    font-weight: 600;
}
.auth-card input {
    width: 100%;
    padding: 12px;
    border: 1px solid #ddd;
    border-radius: 8px;
    box-sizing: border-box;
}
.auth-card button {
    width: 100%;
    margin-top: 22px;
    padding: 13px;
    border: none;
    border-radius: 8px;
    color: white;
    background: linear-gradient(90deg,#3157ee,#7042e8);
    font-size: 16px;
    cursor: pointer;
}
.auth-card button:hover {
    opacity: .9;
}
.auth-link {
    margin-top: 20px;
    text-align: center;
}
.auth-link a {
    color: #3157ee;
    text-decoration: none;
    font-weight: bold;
}
.message {
    padding: 11px;
    border-radius: 7px;
    margin-bottom: 15px;
    text-align: center;
}
.error {
    background: #ffe5e5;
    color: #b00020;
}
.success {
    background: #e4f8e9;
    color: #18733a;
}
</style>
</head>

<body>

<div class="auth-wrapper">
    <div class="auth-card">

        <h1>SmartContact</h1>
        <p>Login to manage your contacts</p>

        <% if (errorMessage != null) { %>
            <div class="message error">
                <%= errorMessage %>
            </div>
        <% } %>

        <% if (successMessage != null) { %>
            <div class="message success">
                <%= successMessage %>
            </div>
        <% } %>

        <form action="<%=request.getContextPath()%>/login"
              method="post">

            <label>Email Address</label>
            <input type="email"
                   name="email"
                   required
                   autocomplete="username">

            <label>Password</label>
            <input type="password"
                   name="password"
                   required
                   autocomplete="current-password">

            <button type="submit">Login</button>
        </form>

        <div class="auth-link">
            Don't have an account?
            <a href="<%=request.getContextPath()%>/register.jsp">
                Register
            </a>
        </div>

    </div>
</div>

</body>
</html>