<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%@ page import="database.DatabaseHelper" %>
<%@ page import="helper.ProfilHelper" %>
<%@ page import="helper.AnuntHelper" %>
<%@ page import="java.util.*" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%
    String searchQuery = request.getParameter("query");
    if (searchQuery == null) searchQuery = "";

    int currentPage = 1;
    int recordsPerPage = 30;

    try {
        currentPage = Integer.parseInt(request.getParameter("page"));
    } catch (NumberFormatException e) {}

    String selectedJudet = request.getParameter("judet") != null ? request.getParameter("judet") : "";
    String selectedCategory = request.getParameter("category") != null ? request.getParameter("category") : "";
    String minPriceParam = request.getParameter("minPrice");
    String maxPriceParam = request.getParameter("maxPrice");

    int minPrice = 0;
    int maxPrice = 1000;

    try {
        minPrice = minPriceParam != null ? Integer.parseInt(minPriceParam) : 0;
        maxPrice = maxPriceParam != null ? Integer.parseInt(maxPriceParam) : 1000;
    } catch (NumberFormatException e) {}

    AnuntHelper anuntHelper = new AnuntHelper();
    List<Map<String, String>> announcements = anuntHelper.searchAnunturi(
        searchQuery, selectedJudet, selectedCategory, minPrice, maxPrice, currentPage, recordsPerPage
    );

    int totalRecords = anuntHelper.countSearchResults(searchQuery, selectedJudet, selectedCategory, minPrice, maxPrice);
    int totalPages = (int) Math.ceil((double) totalRecords / recordsPerPage);
    List<String> judete = anuntHelper.getJudeteWithAnunturi();

    request.setAttribute("searchQuery", searchQuery);
    request.setAttribute("currentPage", currentPage);
    request.setAttribute("totalPages", totalPages);
    request.setAttribute("announcements", announcements);
    request.setAttribute("judete", judete);
    request.setAttribute("selectedJudet", selectedJudet);
    request.setAttribute("selectedCategory", selectedCategory);
    request.setAttribute("minPrice", minPrice);
    request.setAttribute("maxPrice", maxPrice);
%>
<!DOCTYPE html>
<html lang="ro">
<head>
    <title>Cautare - <%= searchQuery %> | Multiman</title>
    <link rel="stylesheet" type="text/css" href="style/categorii.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="icon" href="pics/icon.png">
    <style>
    .container,
    .main-content {
        width: 100%;
        max-width: none;
        margin: 0 auto;
        box-sizing: border-box;
        padding: 0 20px 30px;
    }
    </style>
</head>
<body>

<header>
    <a href="index.jsp"><img src="pics/logo.png" alt="Logo" class="logo"></a>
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
        <% } else { %>
	        <a href="login.jsp" class="header-button"><i class="fa-solid fa-right-to-bracket"></i> Login</a>
	        <a href="register.jsp" class="header-button"><i class="fa-solid fa-user-plus"></i> Inregistrare</a>
        <% } %>
    </div>
</header>

<section class="category-hero">
    <div class="hero-overlay"></div>
    <div class="hero-content">
        <h1>Rezultate pentru: "${fn:escapeXml(searchQuery)}"</h1>
        <p>${totalRecords} anunturi gasite</p>
    </div>
    <img src="pics/search-hero.jpg" alt="Rezultate cautare" class="hero-image">
</section>

<main class="main-content">
    <div class="container">
        <div class="announcements-container">
            <div class="filters-column">
                <form id="filterForm" method="get" action="search.jsp">
                    <input type="hidden" name="query" value="${fn:escapeXml(searchQuery)}">
                    <div class="filter-section">
                        <h3>Filtreaza rezultate</h3>

                        <div class="filter-group">
                            <label for="judet">Judet</label>
                            <select id="judet" name="judet">
                                <option value="">Toate judetele</option>
                                <c:forEach var="judet" items="${judete}">
                                    <option value="${fn:escapeXml(judet)}" ${fn:escapeXml(judet) eq selectedJudet ? 'selected' : ''}>${fn:escapeXml(judet)}</option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="filter-group">
                            <label for="category">Categorie</label>
                            <select id="category" name="category">
                                <option value="">Toate categoriile</option>
                                <option value="constructii" ${selectedCategory eq 'constructii' ? 'selected' : ''}>Constructii</option>
                                <option value="instalatii" ${selectedCategory eq 'instalatii' ? 'selected' : ''}>Instalatii</option>
                                <option value="electricitate" ${selectedCategory eq 'electricitate' ? 'selected' : ''}>Electricitate</option>
                                <option value="curatenie" ${selectedCategory eq 'curatenie' ? 'selected' : ''}>Curatenie</option>
                                <option value="gradinarit" ${selectedCategory eq 'gradinarit' ? 'selected' : ''}>Gradinarit</option>
                                <option value="transport" ${selectedCategory eq 'transport' ? 'selected' : ''}>Transport</option>
                                <option value="programare" ${selectedCategory eq 'programare' ? 'selected' : ''}>Programare</option>
                            </select>
                        </div>

                        <div class="filter-group">
                            <label for="priceRange">Interval pret (RON/ora)</label>
                            <div class="price-range">
                                <input type="number" id="minPrice" name="minPrice" placeholder="Min" min="0" value="${minPrice}">
                                <input type="number" id="maxPrice" name="maxPrice" placeholder="Max" min="0" value="${maxPrice}">
                            </div>
                        </div>

                        <button type="submit" class="filter-button">Aplica filtre</button>
                    </div>
                </form>
            </div>

            <div class="announcements-column">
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
                            <p>Nu exista anunturi care sa corespunda cautarii.</p>
                            <a href="index.jsp" class="back-btn">Inapoi la pagina principala</a>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <c:if test="${not empty announcements}">
            <div class="pagination-container">
                <div class="pagination">
                    <c:if test="${currentPage > 1}">
                        <a href="search.jsp?query=${fn:escapeXml(searchQuery)}&judet=${fn:escapeXml(selectedJudet)}&category=${fn:escapeXml(selectedCategory)}&minPrice=${minPrice}&maxPrice=${maxPrice}&page=${currentPage - 1}" class="page-link">
                            <i class="fas fa-chevron-left"></i>
                        </a>
                    </c:if>

                    <c:forEach begin="1" end="${totalPages}" var="i">
                        <c:choose>
                            <c:when test="${currentPage == i}">
                                <span class="page-link active">${i}</span>
                            </c:when>
                            <c:otherwise>
                                <a href="search.jsp?query=${fn:escapeXml(searchQuery)}&judet=${fn:escapeXml(selectedJudet)}&category=${fn:escapeXml(selectedCategory)}&minPrice=${minPrice}&maxPrice=${maxPrice}&page=${i}" class="page-link">${i}</a>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>

                    <c:if test="${currentPage < totalPages}">
                        <a href="search.jsp?query=${fn:escapeXml(searchQuery)}&judet=${fn:escapeXml(selectedJudet)}&category=${fn:escapeXml(selectedCategory)}&minPrice=${minPrice}&maxPrice=${maxPrice}&page=${currentPage + 1}" class="page-link">
                            <i class="fas fa-chevron-right"></i>
                        </a>
                    </c:if>
                </div>
            </div>
        </c:if>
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
