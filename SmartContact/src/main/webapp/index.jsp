<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Smart Contact Management System</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

</head>

<body>

    <!-- NAVBAR -->

    <nav class="navbar">

        <a href="index.jsp" class="logo">

            <div class="logo-icon">📇</div>

            SmartContact

        </a>

        <div class="nav-links">

            <a href="#home">Home</a>

            <a href="#features">Features</a>

            <a href="#about">About</a>

            <a href="${pageContext.request.contextPath}/dashboard"
   class="nav-button">
    Get Started
</a>

        </div>

    </nav>


    <!-- HERO SECTION -->

    <section class="hero" id="home">

        <div class="hero-content">

            <div class="hero-badge">
                ✨ Your Contacts, Organized Smarter
            </div>

            <h1>
                Manage Your Contacts
                <span>Smartly & Easily</span>
            </h1>

            <p>
                Welcome to SmartContact – your simple and
                powerful contact management solution.

                Store, organize, search, update and manage
                all your important contacts in one place.
            </p>

            <div class="hero-buttons">

                <a href="#features" class="primary-button">
                    Explore Features →
                </a>

                <a href="#about" class="secondary-button">
                    Learn More
                </a>

            </div>

        </div>


        <div class="hero-visual">

            <div class="visual-circle">
                📇
            </div>

            <div class="floating-card card-one">
                👥 Easy Contact Management
            </div>

            <div class="floating-card card-two">
                ⭐ Favorite Contacts
            </div>

        </div>

    </section>


    <!-- STATISTICS -->

    <section class="stats">

        <div class="stat-card">

            <h2>01</h2>

            <p>Easy Contact Storage</p>

        </div>

        <div class="stat-card">

            <h2>02</h2>

            <p>Smart Searching</p>

        </div>

        <div class="stat-card">

            <h2>03</h2>

            <p>Quick Organization</p>

        </div>

    </section>


    <!-- FEATURES -->

    <section class="features" id="features">

        <div class="section-label">
            OUR FEATURES
        </div>

        <h2 class="section-title">
            Everything You Need
        </h2>

        <p class="section-description">

            Manage your personal and professional contacts
            with useful features designed to make your work
            easier and faster.

        </p>


        <div class="feature-grid">


            <div class="feature-card">

                <div class="feature-icon">➕</div>

                <h3>Add Contacts</h3>

                <p>
                    Easily add new contacts with name,
                    phone number, email and address.
                </p>

            </div>


            <div class="feature-card">

                <div class="feature-icon">🔍</div>

                <h3>Smart Search</h3>

                <p>
                    Quickly find contacts using their
                    name, phone number or contact ID.
                </p>

            </div>


            <div class="feature-card">

                <div class="feature-icon">✏️</div>

                <h3>Update Contacts</h3>

                <p>
                    Edit contact information whenever
                    you need to make changes.
                </p>

            </div>


            <div class="feature-card">

                <div class="feature-icon">🗑️</div>

                <h3>Delete Contacts</h3>

                <p>
                    Remove unwanted contacts from
                    your contact collection.
                </p>

            </div>


            <div class="feature-card">

                <div class="feature-icon">⭐</div>

                <h3>Favorite Contacts</h3>

                <p>
                    Mark important contacts as favorites
                    and access them easily.
                </p>

            </div>


            <div class="feature-card">

                <div class="feature-icon">🔠</div>

                <h3>Sort Contacts</h3>

                <p>
                    Organize your contacts alphabetically
                    from A-Z or Z-A.
                </p>

            </div>

        </div>

    </section>


    <!-- ABOUT -->

    <section class="cta" id="about">

        <h2>One Place for All Your Contacts</h2>

        <p>
            Keep your contacts organized, accessible
            and easy to manage with SmartContact.
        </p>

        <a href="${pageContext.request.contextPath}/dashboard">
    Get Started Now →
</a>

    </section>


    <!-- FOOTER -->

    <footer class="footer" id="contact">

        <p>
            📇 SmartContact – Smart Contact Management System
        </p>

        <p>
            Built with Java, JSP, Servlets, HTML, CSS and DSA Concepts
        </p>

        <p>
            © 2026 SmartContact. All Rights Reserved.
        </p>

    </footer>

<script src="<%= request.getContextPath() %>/js/script.js"></script>
</body>

</html>