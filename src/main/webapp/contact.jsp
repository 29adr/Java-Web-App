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
    <title>Contact - Multiman</title>
    <link rel="stylesheet" href="style/contact.css">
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

<!-- container contact -->
<main class="contact-container">
    <h1>Contactați-ne</h1>
    <p>Dacă aveți întrebări sau sugestii, ne puteți contacta folosind formularul de mai jos sau prin alte metode.</p>

    <div class="contact-info">
        <div>
            <i class="fas fa-envelope"></i>
            <p class="mail">contact@multiman.ro</a></p>
        </div>
        <div>
            <i class="fas fa-phone"></i>
            <p class="telefon">+40 000 000 000</p>
        </div>
        <div>
            <i class="fas fa-map-marker-alt"></i>
            <p class="adresa">Str. Mesterilor, Nr. 10, Galati, România</p>
        </div>
    </div>
	<!--  
    <form action="sendMessage.jsp" method="post" class="contact-form">
        <label for="name">Nume complet</label>
        <input type="text" id="name" name="name" required>

        <label for="email">Adresă de email</label>
        <input type="email" id="email" name="email" required>

        <label for="message">Mesaj</label>
        <textarea id="message" name="message" rows="6" required></textarea>

        <button type="submit">Trimite</button>
    </form>
    -->
</main>

<!-- footer -->
<%@ include file="footer.jsp" %>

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
