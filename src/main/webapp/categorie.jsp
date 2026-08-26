<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page import="database.DatabaseHelper" %>
<%@ page import="java.sql.*" %>
<%@ page import="helper.ProfilHelper" %>
<%@ page import="java.util.*" %>
<%@ page import="helper.AnuntHelper" %>
<%
    String category = request.getParameter("category");
    if (category == null) category = "";
    
    // paginare
    int currentPage = 1;
    int recordsPerPage = 30;
    
    try {
        currentPage = Integer.parseInt(request.getParameter("page"));
    } catch (NumberFormatException e) {
    	
    }
    
    // map cu anunturile din db
    List<Map<String, String>> announcements = new ArrayList<>();
    //int totalRecords = 0;
    AnuntHelper anuntHelper = new AnuntHelper();
    int totalRecords = anuntHelper.getTotalAnunturiByCategorie(category);
    announcements = anuntHelper.getAnunturiByCategorie(category, currentPage, recordsPerPage);
   
    int totalPages = (int) Math.ceil((double) totalRecords / recordsPerPage);
    request.setAttribute("currentPage", currentPage);
    request.setAttribute("totalPages", totalPages);
    request.setAttribute("currentCategory", category);
    request.setAttribute("announcements", announcements);
    
    // titlul paginii
    String pageTitle = "";
    switch(category.toLowerCase()) {
        case "constructii": pageTitle = "Constructii"; break;
        case "instalatii": pageTitle = "Instalatii"; break;
        case "electricitate": pageTitle = "Electricitate"; break;
        case "curatenie": pageTitle = "Curatenie"; break;
        case "gradinarit": pageTitle = "Gradinarit"; break;
        case "transport": pageTitle = "Transport"; break;
        case "programare": pageTitle = "Programare"; break;
        default: pageTitle = "Toate categoriile";
    }
    request.setAttribute("pageTitle", pageTitle);
%>

<%
    Map<String, String> categoryImages = new HashMap<>();
    categoryImages.put("constructii", "pics/constructii-hero.jpg");
    categoryImages.put("instalatii", "pics/instalatii-hero.jpg");
    categoryImages.put("electricitate", "pics/electricitate-hero.jpg");
    categoryImages.put("curatenie", "pics/curatenie-hero.jpg");
    categoryImages.put("gradinarit", "pics/gradinarit-hero.jpg");
    categoryImages.put("transport", "pics/transport-hero.jpg");
    categoryImages.put("programare", "pics/programare-hero.jpg");

    String heroImage = categoryImages.getOrDefault(category, "pics/default-hero.png");
%>

<html lang="ro">
<head>
    <title>${pageTitle} - Multiman</title>
    <link rel="stylesheet" type="text/css" href="style/categorii.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
   	<link rel="icon" href="pics/icon.png">
</head>
<body>

<header>
    <a href="index.jsp">
        <img src="pics/logo.png" alt="Logo" class="logo">
    </a>
    <div class="header-buttons">
        <%
            String username = (String) session.getAttribute("username");
            String pozaProfil = "pics/default-profile.png"; 
            if (username != null) {
                ProfilHelper profilHelper = new ProfilHelper();
                pozaProfil = profilHelper.getPozaProfil(username);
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
        <a href="login.jsp" class="header-button"><i class="fa-solid fa-right-to-bracket"></i> Login</a>
        <a href="register.jsp" class="header-button"><i class="fa-solid fa-user-plus"></i> Inregistrare</a>
        <% } %>
    </div>
</header>

<!-- Hero -->
<section class="category-hero">
    <div class="hero-overlay"></div>
    <div class="hero-content">
        <h1>${pageTitle}</h1>
        <p>Gaseste mesteri profesionisti in domeniul ${pageTitle}</p>
    </div>
    <img src="<%= heroImage %>" alt="${pageTitle}" class="hero-image">
</section>

<!-- Main Content -->
<main class="main-content">
    <div class="container">
        <div class="announcements-container">
            <c:choose>
                <c:when test="${not empty announcements}">
                    <div class="announcements-grid">
                        <c:forEach var="ann" items="${announcements}">
                            <div class="announcement-card">
                                <div class="announcement-image">
                                    <img src="${fn:escapeXml(ann.imagine)}" alt="${fn:escapeXml(ann.titlu)}">
                                </div>
                                <div class="announcement-content">
                                    <h3>${fn:escapeXml(ann.titlu)}</h3>
                                    <div class="announcement-meta">
                                        <span class="price"><i class="fas fa-money-bill-wave"></i> ${fn:escapeXml(ann.pret_ora)} RON/ora</span>
                                        <span class="location"><i class="fas fa-map-marker-alt"></i> ${fn:escapeXml(ann.judet)}</span>
                                    </div>
                                    <p class="announcement-desc">${fn:escapeXml(ann.descriere)}</p>
                                    <div class="announcement-footer">
                                        <span class="post-date"><i class="far fa-calendar-alt"></i> ${fn:escapeXml(ann.data_postarii)}</span>
                                        <span class="author"><i class="fas fa-user"></i> ${fn:escapeXml(ann.nume_mester)}</span>
                                    </div>
                                    <a href="anunt.jsp?id=${fn:escapeXml(ann.idAnunt)}" class="view-btn">Vezi detalii</a>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="no-results">
                        <i class="fas fa-exclamation-circle"></i>
                        <p>Nu exista anunturi in aceasta categorie momentan.</p>
                        <a href="index.jsp" class="back-btn">Inapoi la pagina principala</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
        <!-- Paginare -->
        <div class="pagination-container">
            <div class="pagination">
                <c:if test="${currentPage > 1}">
                    <a href="categorie.jsp?category=${fn:escapeXml(currentCategory)}&page=${currentPage - 1}" class="page-link">
                        <i class="fas fa-chevron-left"></i>
                    </a>
                </c:if>
                
                <c:forEach begin="1" end="${totalPages}" var="i">
                    <c:choose>
                        <c:when test="${currentPage == i}">
                            <span class="page-link active">${i}</span>
                        </c:when>
                        <c:otherwise>
                            <a href="categorie.jsp?category=${fn:escapeXml(currentCategory)}&page=${i}" class="page-link">${i}</a>
                        </c:otherwise>
                    </c:choose>
                </c:forEach>
                
                <c:if test="${currentPage < totalPages}">
                    <a href="categorie.jsp?category=${fn:escapeXml(currentCategory)}&page=${currentPage + 1}" class="page-link">
                        <i class="fas fa-chevron-right"></i>
                    </a>
                </c:if>
            </div>
        </div>
    </div>
</main>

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