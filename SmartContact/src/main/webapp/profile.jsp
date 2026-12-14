<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>

<%
    User user = (User) request.getAttribute("user");

    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/profile");
        return;
    }

    String success = (String) session.getAttribute("profileSuccess");
    String error = (String) session.getAttribute("profileError");

    session.removeAttribute("profileSuccess");
    session.removeAttribute("profileError");

    String createdDate = "Not available";
    if (user.getCreatedAt() > 0) {
        createdDate = new SimpleDateFormat("dd MMM yyyy")
                .format(new Date(user.getCreatedAt()));
    }

    String initial = user.getFullName() != null && !user.getFullName().isEmpty()
            ? user.getFullName().substring(0, 1).toUpperCase()
            : "U";

    String contextPath = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>My Profile | Smart Contact</title>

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
    position: sticky;
    top: 0;
    z-index: 10;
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
    transition: 0.2s;
}

.nav-links a:hover,
.nav-links a.active {
    color: #3157ee;
}

.logout {
    background: #fff0f0;
    color: #d64545 !important;
    padding: 10px 17px;
    border-radius: 9px;
}

.container {
    max-width: 1100px;
    margin: 42px auto;
    padding: 0 22px;
}

.page-heading {
    margin-bottom: 27px;
}

.page-heading h1 {
    font-size: 29px;
    font-weight: 800;
    color: #202c46;
    margin-bottom: 8px;
}

.page-heading p {
    color: #8490a5;
    font-size: 14px;
}

.profile-layout {
    display: grid;
    grid-template-columns: 320px 1fr;
    gap: 25px;
    align-items: start;
}

.card {
    background: #ffffff;
    border-radius: 17px;
    padding: 28px;
    box-shadow: 0 8px 30px rgba(38, 54, 100, 0.06);
}

.profile-summary {
    text-align: center;
}

.avatar {
    width: 100px;
    height: 100px;
    margin: 0 auto 18px;
    border-radius: 50%;
    background: linear-gradient(135deg, #3157ee, #8a4de8);
    display: flex;
    align-items: center;
    justify-content: center;
    color: white;
    font-size: 39px;
    font-weight: 800;
    box-shadow: 0 8px 22px rgba(76, 82, 220, 0.22);
}

.profile-summary h2 {
    font-size: 20px;
    margin-bottom: 7px;
    color: #26324b;
}

.profile-summary .email {
    color: #8993a7;
    font-size: 13px;
    overflow-wrap: anywhere;
}

.badge {
    display: inline-block;
    margin-top: 17px;
    padding: 7px 13px;
    border-radius: 30px;
    background: #eaf0ff;
    color: #3157ee;
    font-size: 11px;
    font-weight: 700;
}

.summary-divider {
    height: 1px;
    background: #edf0f6;
    margin: 25px 0;
}

.account-info {
    text-align: left;
}

.info-row {
    display: flex;
    justify-content: space-between;
    gap: 10px;
    margin-bottom: 17px;
    font-size: 12px;
}

.info-row:last-child {
    margin-bottom: 0;
}

.info-row span:first-child {
    color: #929caf;
}

.info-row span:last-child {
    color: #34415c;
    font-weight: 600;
    text-align: right;
}

.section-title {
    font-size: 19px;
    font-weight: 800;
    margin-bottom: 7px;
    color: #26324b;
}

.section-subtitle {
    font-size: 13px;
    color: #929caf;
    margin-bottom: 25px;
    line-height: 1.6;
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
    margin-bottom: 20px;
}

.form-group label {
    display: block;
    font-size: 13px;
    font-weight: 700;
    color: #46536d;
    margin-bottom: 9px;
}

.form-group input {
    width: 100%;
    height: 47px;
    border: 1px solid #e0e5ef;
    border-radius: 9px;
    padding: 0 14px;
    font-family: inherit;
    font-size: 14px;
    color: #34415c;
    outline: none;
    transition: 0.2s;
}

.form-group input:focus {
    border-color: #5573f1;
    box-shadow: 0 0 0 3px rgba(49, 87, 238, 0.09);
}

.form-group input:disabled {
    background: #f5f6fa;
    color: #8791a5;
    cursor: not-allowed;
}

.form-help {
    color: #98a1b2;
    font-size: 11px;
    margin-top: 7px;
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
    min-height: 45px;
    padding: 0 21px;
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
    color: white;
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

.security-card {
    margin-top: 22px;
    background: #f8f9ff;
    border: 1px solid #e9ecfb;
    border-radius: 12px;
    padding: 18px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 15px;
}

.security-card h3 {
    font-size: 13px;
    margin-bottom: 5px;
    color: #34415c;
}

.security-card p {
    font-size: 11px;
    color: #929caf;
    line-height: 1.5;
}

.security-link {
    white-space: nowrap;
    color: #3157ee;
    font-size: 12px;
    font-weight: 700;
    text-decoration: none;
}

.security-link:hover {
    text-decoration: underline;
}

@media(max-width: 760px) {
    .navbar {
        padding: 0 18px;
        height: auto;
        min-height: 68px;
        flex-wrap: wrap;
        gap: 12px;
        padding-top: 14px;
        padding-bottom: 14px;
    }

    .nav-links {
        gap: 13px;
        flex-wrap: wrap;
    }

    .nav-links a {
        font-size: 12px;
    }

    .profile-layout {
        grid-template-columns: 1fr;
    }

    .container {
        margin-top: 28px;
    }

    .page-heading h1 {
        font-size: 24px;
    }
}

@media(max-width: 420px) {
    .security-card {
        align-items: flex-start;
        flex-direction: column;
    }

    .button-row .btn {
        width: 100%;
    }
}
</style>
</head>

<body>

<header class="navbar">
    <a class="brand" href="<%= contextPath %>/dashboard">Smart Contact</a>

    <nav class="nav-links">
        <a href="<%= contextPath %>/dashboard">Dashboard</a>
        <a href="<%= contextPath %>/profile" class="active">My Profile</a>
        <a href="<%= contextPath %>/logout" class="logout">Logout</a>
    </nav>
</header>

<main class="container">

    <div class="page-heading">
        <h1>My Profile</h1>
        <p>View and manage your personal account information.</p>
    </div>

    <div class="profile-layout">

        <!-- LEFT: PROFILE SUMMARY -->
        <section class="card profile-summary">

            <div class="avatar"><%= initial %></div>

            <h2><%= user.getFullName() %></h2>
            <p class="email"><%= user.getEmail() %></p>

            <span class="badge">ACTIVE ACCOUNT</span>

            <div class="summary-divider"></div>

            <div class="account-info">
                <div class="info-row">
                    <span>Account Status</span>
                    <span>Active</span>
                </div>

                <div class="info-row">
                    <span>Member Since</span>
                    <span><%= createdDate %></span>
                </div>
            </div>

        </section>

        <!-- RIGHT: EDIT PROFILE -->
        <section class="card">

            <h2 class="section-title">Personal Information</h2>
            <p class="section-subtitle">
                Update your name and email address. Your changes will be saved to your account.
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

            <form action="<%= contextPath %>/update-profile" method="post">

                <div class="form-group">
                    <label for="fullName">Full Name</label>
                    <input
                        type="text"
                        id="fullName"
                        name="fullName"
                        value="<%= user.getFullName() %>"
                        minlength="2"
                        maxlength="60"
                        required
                        autocomplete="name">
                </div>

                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input
                        type="email"
                        id="email"
                        name="email"
                        value="<%= user.getEmail() %>"
                        maxlength="120"
                        required
                        autocomplete="email">
                    <p class="form-help">
                        Make sure you enter a valid email address.
                    </p>
                </div>

                <div class="button-row">
                    <button type="submit" class="btn btn-primary">
                        Save Changes
                    </button>

                    <a href="<%= contextPath %>/dashboard"
                       class="btn btn-secondary">
                        Cancel
                    </a>
                </div>

            </form>

            <div class="security-card">
                <div>
                    <h3>Account Security</h3>
                    <p>Change your password regularly to keep your account secure.</p>
                </div>

                <a class="security-link"
                   href="<%= contextPath %>/change-password">
                    Change Password →
                </a>
            </div>

        </section>

    </div>

</main>

</body>
</html>
