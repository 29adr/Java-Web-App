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
    // paginare
    int currentPage = 1;
    int recordsPerPage = 30;
    
    try {
        currentPage = Integer.parseInt(request.getParameter("page"));
    } catch (NumberFormatException e) {
        // default la pagina 1
    }
    
    // parametrii filtrare
    String selectedJudet = request.getParameter("judet") != null ? request.getParameter("judet") : "";
    String selectedCategory = request.getParameter("category") != null ? request.getParameter("category") : "";
    String minPriceParam = request.getParameter("minPrice");
    String maxPriceParam = request.getParameter("maxPrice");
    
    int minPrice = 0;
    int maxPrice = 1000;
    
    try {
        minPrice = minPriceParam != null ? Integer.parseInt(minPriceParam) : 0;
        maxPrice = maxPriceParam != null ? Integer.parseInt(maxPriceParam) : 1000;
    } catch (NumberFormatException e) {
    }
    
    // preluare anunturi totale filtrate
    AnuntHelper anuntHelper = new AnuntHelper();
    List<Map<String, String>> announcements = anuntHelper.getFilteredAnunturi(
        selectedJudet, selectedCategory, minPrice, maxPrice, currentPage, recordsPerPage
    );
    
    int totalRecords = anuntHelper.getTotalFilteredAnunturi(selectedJudet, selectedCategory, minPrice, maxPrice);
    int totalPages = (int) Math.ceil((double) totalRecords / recordsPerPage);
    
    // judetele unice folosite pentru filtrare
    List<String> judete = anuntHelper.getJudeteWithAnunturi();
    
    request.setAttribute("currentPage", currentPage);
    request.setAttribute("totalPages", totalPages);
    request.setAttribute("announcements", announcements);
    request.setAttribute("judete", judete);
    request.setAttribute("selectedJudet", selectedJudet);
    request.setAttribute("selectedCategory", selectedCategory);
    request.setAttribute("minPrice", minPrice);
    request.setAttribute("maxPrice", maxPrice);
%>
<html lang="ro">
<head>
    <title>Index</title>
    <link rel="stylesheet" type="text/css" href="style/indexPage.css">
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

<!-- Hero cu background video -->
<section class="hero-section">
    <div class="video-background">
        <video autoplay muted loop playsinline>
            <source src="pics/hero-background.mp4" type="video/mp4">
            <img src="pics/hero-background.jpg" alt="Background">
        </video>
        <div class="overlay"></div>
    </div>
    
    <div class="hero-content">
        <h1>Gaseste serviciul perfect pentru nevoile tale</h1>
        <p>Mii de profesionisti pregatiti sa te ajute</p>
        
		<div class="search-container">
		    <form action="search.jsp" method="get" class="search-form">
		        <input type="text" name="query" placeholder="Ce serviciu cauti?" class="search-input" value="${fn:escapeXml(param.query)}">
		        <button type="submit" class="search-button">
		            <i class="fas fa-search"></i>
		        </button>
		    </form>
		</div>
    </div>
</section>

<!-- Main Content -->
<main class="main-content">
    <div class="categories-container">
        <div class="categories-grid">
            <a href="categorie.jsp?category=constructii" class="category-card">
                <div class="card-icon">
                    <i class="fas fa-hammer"></i>
                </div>
                <h3>Constructii</h3>
            </a>
            
            <a href="categorie.jsp?category=instalatii" class="category-card">
                <div class="card-icon">
                    <i class="fas fa-tools"></i>
                </div>
                <h3>Instalatii</h3>
            </a>
            
            <a href="categorie.jsp?category=electricitate" class="category-card">
                <div class="card-icon">
                    <i class="fas fa-bolt"></i>
                </div>
                <h3>Electricitate</h3>
            </a>
            
            <a href="categorie.jsp?category=curatenie" class="category-card">
                <div class="card-icon">
                    <i class="fas fa-broom"></i>
                </div>
                <h3>Curatenie</h3>
            </a>
            
            <a href="categorie.jsp?category=gradinarit" class="category-card">
                <div class="card-icon">
                    <i class="fas fa-leaf"></i>
                </div>
                <h3>Gradinarit</h3>
            </a>
            
            <a href="categorie.jsp?category=transport" class="category-card">
                <div class="card-icon">
                    <i class="fas fa-truck"></i>
                </div>
                <h3>Transport</h3>
            </a>
            
            <a href="categorie.jsp?category=programare" class="category-card">
                <div class="card-icon">
                    <i class="fas fa-laptop-code"></i>
                </div>
                <h3>Programare</h3>
            </a>
        </div>
    </div>
    
    <!-- Sectiune anunturi cu filtrare -->
    <div class="announcements-container">
        <!-- Coloane filtrare -->
        <div class="filters-column">
            <form id="filterForm" method="get" action="index.jsp">
                <div class="filter-section">
                    <h3><i class="fas fa-filter"></i> Filtreaza anunturi</h3>
                    
                    <div class="filter-group">
                        <label for="judet"><i class="fas fa-map-marker-alt"></i> Judet</label>
                        <select id="judet" name="judet">
                            <option value="">Toate judetele</option>
                            <c:forEach var="judet" items="${judete}">
                                <option value="${fn:escapeXml(judet)}" ${fn:escapeXml(judet) eq selectedJudet ? 'selected' : ''}>
                                    ${fn:escapeXml(judet)}
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    
                    <div class="filter-group">
                        <label for="category"><i class="fas fa-layer-group"></i> Categorie</label>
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
                        <label for="priceRange"><i class="fas fa-money-bill-wave"></i> Interval pret (RON/ora)</label>
                        <div class="price-range">
                            <input type="number" id="minPrice" name="minPrice" placeholder="Min" min="0" value="${minPrice}">
                            <input type="number" id="maxPrice" name="maxPrice" placeholder="Max" min="0" value="${maxPrice}">
                        </div>
                    </div>
                    
                    <button type="submit" class="filter-button"><i class="fas fa-filter"></i> Aplica filtre</button>
                </div>
            </form>
        </div>
        
        <!-- Announcements Column -->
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
                        <p>Nu exista anunturi care sa corespunda filtrelor.</p>
                        <a href="index.jsp" class="back-btn">Reseteaza filtrele</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
    
    <!-- Paginare -->
    <div class="pagination-container">
    <div class="pagination">
        <c:if test="${currentPage > 1}">
            <a href="index.jsp?judet=${fn:escapeXml(selectedJudet)}&category=${fn:escapeXml(selectedCategory)}&minPrice=${minPrice}&maxPrice=${maxPrice}&page=${currentPage - 1}" class="page-link">
                <i class="fas fa-chevron-left"></i>
            </a>
        </c:if>
        
        <c:forEach begin="1" end="${totalPages}" var="i">
            <c:choose>
                <c:when test="${currentPage == i}">
                    <span class="page-link active">${i}</span>
                </c:when>
                <c:otherwise>
                    <a href="index.jsp?judet=${fn:escapeXml(selectedJudet)}&category=${fn:escapeXml(selectedCategory)}&minPrice=${minPrice}&maxPrice=${maxPrice}&page=${i}" class="page-link">${i}</a>
                </c:otherwise>
            </c:choose>
        </c:forEach>
        
        <c:if test="${currentPage < totalPages}">
            <a href="index.jsp?judet=${fn:escapeXml(selectedJudet)}&category=${fn:escapeXml(selectedCategory)}&minPrice=${minPrice}&maxPrice=${maxPrice}&page=${currentPage + 1}" class="page-link">
                <i class="fas fa-chevron-right"></i>
            </a>
        </c:if>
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
    
    document.getElementById('filterForm').addEventListener('submit', function() {
      sessionStorage.setItem('scrollPos', window.scrollY);
    });

    window.addEventListener('load', function() {
      const scrollPos = sessionStorage.getItem('scrollPos');
      if (scrollPos) {
        window.scrollTo(0, parseInt(scrollPos));
        sessionStorage.removeItem('scrollPos');
      }
    });
    
</script>
</body>
</html>