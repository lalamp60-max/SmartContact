<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    String success = (String) session.getAttribute("passwordSuccess");
    String error = (String) session.getAttribute("passwordError");

    session.removeAttribute("passwordSuccess");
    session.removeAttribute("passwordError");

    String contextPath = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Change Password | Smart Contact</title>

<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap"
      rel="stylesheet">

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Inter', sans-serif;
    background: #f4f6fc;
    color: #26324b;
    min-height: 100vh;
}

.navbar {
    height: 72px;
    background: #ffffff;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 0 6%;
    box-shadow: 0 3px 18px rgba(30, 45, 90, 0.06);
}

.brand {
    font-size: 21px;
    font-weight: 800;
    color: #3157ee;
    text-decoration: none;
}

.nav-links {
    display: flex;
    align-items: center;
    gap: 24px;
}

.nav-links a {
    color: #59657c;
    text-decoration: none;
    font-size: 14px;
    font-weight: 600;
}

.nav-links a:hover {
    color: #3157ee;
}

.logout {
    background: #fff0f0;
    color: #d64545 !important;
    padding: 10px 17px;
    border-radius: 9px;
}

.container {
    max-width: 850px;
    margin: 48px auto;
    padding: 0 22px;
}

.heading {
    margin-bottom: 25px;
}

.heading h1 {
    font-size: 29px;
    font-weight: 800;
    color: #202c46;
    margin-bottom: 8px;
}

.heading p {
    color: #8490a5;
    font-size: 14px;
    line-height: 1.6;
}

.password-card {
    background: #ffffff;
    border-radius: 17px;
    padding: 35px;
    box-shadow: 0 8px 30px rgba(38, 54, 100, 0.06);
}

.icon-box {
    width: 58px;
    height: 58px;
    border-radius: 15px;
    background: linear-gradient(135deg, #e9edff, #f1eaff);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 27px;
    margin-bottom: 20px;
}

.card-title {
    font-size: 20px;
    font-weight: 800;
    color: #26324b;
    margin-bottom: 8px;
}

.card-description {
    color: #929caf;
    font-size: 13px;
    line-height: 1.6;
    margin-bottom: 25px;
}

.alert {
    padding: 13px 15px;
    border-radius: 10px;
    font-size: 13px;
    margin-bottom: 20px;
    line-height: 1.5;
}

.alert-success {
    background: #eafaf1;
    color: #16834b;
    border: 1px solid #c9f0d9;
}

.alert-error {
    background: #fff0f0;
    color: #c83d3d;
    border: 1px solid #ffd6d6;
}

.form-group {
    margin-bottom: 21px;
}

.form-group label {
    display: block;
    font-size: 13px;
    font-weight: 700;
    color: #46536d;
    margin-bottom: 9px;
}

.password-wrapper {
    position: relative;
}

.password-wrapper input {
    width: 100%;
    height: 49px;
    border: 1px solid #e0e5ef;
    border-radius: 9px;
    padding: 0 75px 0 14px;
    font-family: inherit;
    font-size: 14px;
    color: #34415c;
    outline: none;
    transition: 0.2s;
}

.password-wrapper input:focus {
    border-color: #5573f1;
    box-shadow: 0 0 0 3px rgba(49, 87, 238, 0.09);
}

.toggle-password {
    position: absolute;
    right: 13px;
    top: 50%;
    transform: translateY(-50%);
    border: none;
    background: transparent;
    color: #3157ee;
    font-size: 11px;
    font-weight: 700;
    cursor: pointer;
    font-family: inherit;
}

.password-hint {
    color: #929caf;
    font-size: 11px;
    margin-top: 8px;
    line-height: 1.5;
}

.security-note {
    background: #f8f9ff;
    border: 1px solid #e9ecfb;
    padding: 17px;
    border-radius: 11px;
    margin-top: 24px;
}

.security-note h3 {
    font-size: 13px;
    color: #34415c;
    margin-bottom: 7px;
}

.security-note p {
    font-size: 12px;
    color: #929caf;
    line-height: 1.7;
}

.button-row {
    display: flex;
    gap: 12px;
    flex-wrap: wrap;
    margin-top: 27px;
}

.btn {
    display: inline-flex;
    justify-content: center;
    align-items: center;
    min-height: 46px;
    padding: 0 22px;
    border: none;
    border-radius: 9px;
    font-family: inherit;
    font-size: 13px;
    font-weight: 700;
    text-decoration: none;
    cursor: pointer;
    transition: 0.2s;
}

.btn-primary {
    background: linear-gradient(135deg, #3157ee, #7042e8);
    color: #ffffff;
    box-shadow: 0 5px 13px rgba(69, 83, 220, 0.19);
}

.btn-primary:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 17px rgba(69, 83, 220, 0.25);
}

.btn-secondary {
    background: #f0f2f8;
    color: #526078;
}

.btn-secondary:hover {
    background: #e5e9f3;
}

@media(max-width: 600px) {
    .navbar {
        height: auto;
        min-height: 68px;
        padding: 15px 18px;
        flex-wrap: wrap;
        gap: 13px;
    }

    .nav-links {
        gap: 13px;
        flex-wrap: wrap;
    }

    .nav-links a {
        font-size: 12px;
    }

    .container {
        margin-top: 28px;
    }

    .heading h1 {
        font-size: 24px;
    }

    .password-card {
        padding: 23px;
    }

    .button-row .btn {
        width: 100%;
    }
}
</style>
</head>

<body>

<header class="navbar">

    <a class="brand" href="<%= contextPath %>/dashboard">
        Smart Contact
    </a>

    <nav class="nav-links">
        <a href="<%= contextPath %>/dashboard">Dashboard</a>
        <a href="<%= contextPath %>/profile">My Profile</a>
        <a href="<%= contextPath %>/logout" class="logout">Logout</a>
    </nav>

</header>

<main class="container">

    <div class="heading">
        <h1>Change Password</h1>
        <p>Update your password to keep your Smart Contact account secure.</p>
    </div>

    <section class="password-card">

        <div class="icon-box">🔐</div>

        <h2 class="card-title">Update Your Password</h2>

        <p class="card-description">
            Enter your current password and choose a new secure password.
        </p>

        <% if (success != null) { %>
            <div class="alert alert-success">
                <%= success %>
            </div>
        <% } %>

        <% if (error != null) { %>
            <div class="alert alert-error">
                <%= error %>
            </div>
        <% } %>

        <form action="<%= contextPath %>/change-password"
              method="post"
              id="passwordForm">

            <div class="form-group">

                <label for="currentPassword">Current Password</label>

                <div class="password-wrapper">
                    <input
                        type="password"
                        id="currentPassword"
                        name="currentPassword"
                        placeholder="Enter your current password"
                        required
                        autocomplete="current-password">

                    <button type="button"
                            class="toggle-password"
                            onclick="togglePassword('currentPassword', this)">
                        Show
                    </button>
                </div>

            </div>

            <div class="form-group">

                <label for="newPassword">New Password</label>

                <div class="password-wrapper">
                    <input
                        type="password"
                        id="newPassword"
                        name="newPassword"
                        placeholder="Enter your new password"
                        minlength="8"
                        maxlength="128"
                        required
                        autocomplete="new-password">

                    <button type="button"
                            class="toggle-password"
                            onclick="togglePassword('newPassword', this)">
                        Show
                    </button>
                </div>

                <p class="password-hint">
                    Password must contain at least 8 characters.
                </p>

            </div>

            <div class="form-group">

                <label for="confirmPassword">Confirm New Password</label>

                <div class="password-wrapper">
                    <input
                        type="password"
                        id="confirmPassword"
                        name="confirmPassword"
                        placeholder="Re-enter your new password"
                        minlength="8"
                        maxlength="128"
                        required
                        autocomplete="new-password">

                    <button type="button"
                            class="toggle-password"
                            onclick="togglePassword('confirmPassword', this)">
                        Show
                    </button>
                </div>

            </div>

            <div class="button-row">

                <button type="submit" class="btn btn-primary">
                    Update Password
                </button>

                <a href="<%= contextPath %>/profile"
                   class="btn btn-secondary">
                    Back to Profile
                </a>

            </div>

        </form>

        <div class="security-note">
            <h3>🛡️ Security Reminder</h3>
            <p>
                Never share your password with anyone. Choose a password
                that is difficult to guess. Your password is securely
                hashed before it is stored.
            </p>
        </div>

    </section>

</main>

<script>
function togglePassword(inputId, button) {

    const input = document.getElementById(inputId);

    if (input.type === "password") {
        input.type = "text";
        button.textContent = "Hide";
    } else {
        input.type = "password";
        button.textContent = "Show";
    }
}

document.getElementById("passwordForm").addEventListener("submit", function(event) {

    const newPassword = document.getElementById("newPassword").value;
    const confirmPassword = document.getElementById("confirmPassword").value;

    if (newPassword !== confirmPassword) {
        event.preventDefault();
        alert("New Password and Confirm Password do not match.");
        return;
    }

    if (newPassword.length < 8) {
        event.preventDefault();
        alert("New password must contain at least 8 characters.");
    }
});
</script>

</body>
</html>