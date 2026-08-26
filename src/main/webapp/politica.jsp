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
    <title>Politica de Confidențialitate - Multiman</title>
    <link rel="stylesheet" href="style/politica.css">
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

<!-- container politica -->
<main class="terms-container">
    <h1>Politica de Confidențialitate</h1>

    <p>La Multiman, respectăm dreptul tău la confidențialitate și ne angajăm să protejăm datele tale personale. Această politică explică ce informații colectăm și cum le folosim:</p>

    <h2>1. Colectarea datelor</h2>
    <p>Colectăm informații pe care ni le furnizezi direct, cum ar fi numele, adresa de email și alte date de profil.</p>

    <h2>2. Utilizarea datelor</h2>
    <p>Folosim datele pentru a îmbunătăți serviciile noastre, a personaliza experiența utilizatorului și a comunica oferte și informații relevante.</p>

    <h2>3. Securitatea datelor</h2>
    <p>Implementăm măsuri tehnice și organizaționale pentru a proteja datele tale împotriva accesului neautorizat sau pierderii.</p>

    <h2>4. Partajarea datelor</h2>
    <p>Nu vindem și nu distribuim informațiile personale către terți fără consimțământul tău, cu excepția cazurilor impuse de lege.</p>

    <h2>5. Drepturile tale</h2>
    <p>Ai dreptul să accesezi, să modifici sau să ștergi datele tale personale și să îți retragi consimțământul oricând.</p>

    <h2>6. Modificări ale politicii</h2>
    <p>Putem actualiza această politică periodic. Orice schimbare va fi comunicată pe site, iar utilizarea continuă implică acceptarea modificărilor.</p>

    <p>Pentru întrebări sau clarificări, ne puteți contacta la contact@multiman.ro.</p>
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
