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
    <title>Despre noi - Multiman</title>
    <link rel="stylesheet" href="style/despre.css">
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

<!-- container sectiune despre -->
<main class="about-container">
    <h1>Despre Multiman</h1>

    <p>Multiman este o platformă dedicată conectării rapide și eficiente între meșteri calificați și clienți care au nevoie de diverse servicii în gospodărie, renovări, reparații sau întreținere.</p>

    <h2>Misiunea noastră</h2>
    <p>Ne propunem să facilităm procesul de găsire a profesioniștilor de încredere și să oferim o experiență sigură, rapidă și eficientă pentru toți utilizatorii noștri.</p>

    <h2>Cum funcționează?</h2>
    <ul>
        <li>Meșterii își creează conturi și postează anunțuri cu serviciile oferite.</li>
        <li>Clienții pot căuta după domenii și pot face programări direct din platformă.</li>
        <li>Comunicarea este directă, transparentă, iar sistemul nostru simplifică întregul proces.</li>
    </ul>

    <h2>De ce să alegi Multiman?</h2>
    <p>Suntem mai mult decât un simplu site de anunțuri. Oferim profiluri detaliate, recenzii reale și suport constant pentru a construi o comunitate bazată pe încredere.</p>

    <p>Îți mulțumim că faci parte din Multiman!</p>
</main>

<!-- footer -->
<%@ include file="footer.jsp" %>

<!-- script dropdown -->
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
