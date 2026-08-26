<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="helper.ProfilHelper" %>

<%
    String username = (String) session.getAttribute("username");
    String pozaProfil = "pics/default-profile.png";
    if (username != null) {
        ProfilHelper profilHelper = new ProfilHelper();
        pozaProfil = profilHelper.getPozaProfil(username);
    }
%>

<html lang="ro">
<head>
    <title>Politica Cookie-uri - Multiman</title>
    <link rel="stylesheet" href="style/cookie.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
   	<link rel="icon" href="pics/icon.png">
</head>
<body>

<!-- header -->
<header>
    <a href="index.jsp">
        <img src="pics/logo.png" alt="Logo" class="logo">
    </a>
    <div class="header-buttons">
        <%
            if (username != null) {
        %>
        <div class="profile-dropdown">
            <img src="<%= pozaProfil %>" alt="Profil" class="profile-pic" onclick="toggleDropdown()">
            <div class="dropdown-content" id="dropdown-menu">
                <a href="profil.jsp">Profil</a>
                <form action="logout.jsp" method="post">
                    <button type="submit" class="dropdown-button">Logout</button>
                </form>
            </div>
        </div>
        <%
            } else {
        %>
        <a href="login.jsp" class="header-button">Login</a>
        <a href="register.jsp" class="header-button">Înregistrare</a>
        <% } %>
    </div>
</header>

<!-- container cookies -->
<main class="terms-container">
    <h1>Politica Cookie-uri</h1>

    <p>Acest site folosește cookie-uri pentru a-ți oferi o experiență mai bună, personalizată și pentru a analiza traficul pe site. Continuarea utilizării site-ului implică acceptarea politicii noastre privind cookie-urile.</p>

    <h2>1. Ce sunt cookie-urile?</h2>
    <p>Cookie-urile sunt fișiere mici stocate pe dispozitivul tău atunci când vizitezi un site web. Ele ajută site-ul să rețină preferințele tale și să îmbunătățească funcționalitatea.</p>

    <h2>2. Tipuri de cookie-uri folosite</h2>
    <ul>
        <li><strong>Cookie-uri esențiale:</strong> necesare pentru funcționarea corectă a site-ului.</li>
        <li><strong>Cookie-uri de performanță:</strong> colectează informații despre modul în care utilizezi site-ul pentru a-l îmbunătăți.</li>
        <li><strong>Cookie-uri de marketing:</strong> ajută la afișarea reclamelor relevante pentru tine.</li>
    </ul>

    <h2>3. Gestionarea cookie-urilor</h2>
    <p>Poți controla și șterge cookie-urile din setările browser-ului tău. Reține că dezactivarea anumitor cookie-uri poate afecta funcționalitatea site-ului.</p>

    <h2>4. Modificări ale politicii de cookie-uri</h2>
    <p>Putem actualiza această politică periodic. Orice modificare va fi afișată pe această pagină.</p>

    <p>Dacă ai întrebări legate de politica noastră de cookie-uri, ne poți contacta la contact@multiman.ro.</p>
</main>

<!-- footer -->
<%@ include file="footer.jsp" %>

<!-- script pentru dropdown profil -->
<script>
    function toggleDropdown() {
        var dropdown = document.getElementById("dropdown-menu");
        dropdown.classList.toggle("show");
    }

    document.addEventListener('click', function(event) {
        if (!event.target.matches('.profile-pic') && !event.target.closest('.dropdown-content')) {
            var dropdowns = document.getElementsByClassName("dropdown-content");
            for (var i = 0; i < dropdowns.length; i++) {
                var openDropdown = dropdowns[i];
                if (openDropdown.classList.contains('show')) {
                    openDropdown.classList.remove('show');
                }
            }
        }
    });
</script>

</body>
</html>
