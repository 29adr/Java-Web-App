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
    <title>Termeni și condiții - Multiman</title>
    <link rel="stylesheet" href="style/termeni.css">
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
        <a href="register.jsp" class="header-button">Inregistrare</a>
        <% } %>
    </div>
</header>

<!-- container termeni -->
<main class="terms-container">
    <h1>Termeni și Condiții</h1>

    <p>Bine ați venit pe platforma Multiman. Prin accesarea sau utilizarea acestui site, sunteți de acord cu următorii termeni și condiții:</p>

    <h2>1. Utilizarea platformei</h2>
    <p>Utilizatorii trebuie să aibă cel puțin 18 ani și să accepte responsabilitatea completă pentru conținutul publicat și interacțiunile avute prin intermediul site-ului.</p>

    <h2>2. Proprietatea intelectuală</h2>
    <p>Toate materialele de pe acest site (logo, imagini, conținut text etc.) sunt protejate prin drepturi de autor și nu pot fi copiate sau reutilizate fără acordul prealabil scris.</p>

    <h2>3. Răspundere</h2>
    <p>Multiman nu este responsabil pentru acuratețea informațiilor oferite de utilizatori sau pentru serviciile prestate de către aceștia.</p>

    <h2>4. Suspendarea contului</h2>
    <p>Ne rezervăm dreptul de a suspenda sau șterge conturi care încalcă acești termeni sau care afectează negativ experiența altor utilizatori.</p>

    <h2>5. Modificări</h2>
    <p>Putem modifica acești termeni în orice moment. Modificările vor fi comunicate pe site, iar continuarea utilizării platformei constituie acceptarea acestora.</p>

    <!-- <p>Pentru întrebări sau sesizări, vă rugăm să ne contactați la <a href="mailto:contact@multiman.ro">contact@multiman.ro</a>.</p>  -->
    <p>Pentru întrebări sau sesizări, vă rugăm să ne contactați la contact@multiman.ro</a>.</p>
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
