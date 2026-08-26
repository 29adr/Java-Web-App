<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page import="database.DatabaseHelper" %>
<%@ page import="java.sql.*" %>
<%@ page import="helper.ProfilHelper" %>
<%@ page import="java.util.*" %>
<%@ page import="helper.AnuntHelper" %>
<%@ page import="helper.ReviewHelper" %>
<%
    String tipCont = (String) session.getAttribute("tipCont");
    request.setAttribute("tipCont", tipCont);

    String idAnunt = request.getParameter("id");
    if (idAnunt == null) idAnunt = "";
    
    Map<String, String> anunt = new HashMap<>();
    List<String> imaginiAnunt = new ArrayList<>();
    Map<String, String> mesterInfo = new HashMap<>();
    List<Map<String, String>> reviews = new ArrayList<>();
    Map<String, Object> reviewStats = new HashMap<>();
    
    // parametrii pentru paginare
    int currentPage = 1;
    String pageParam = request.getParameter("page");
    if (pageParam != null && !pageParam.isEmpty()) {
        try {
            currentPage = Integer.parseInt(pageParam);
        } catch (NumberFormatException e) {
            currentPage = 1;
        }
    }
    
    int reviewsPerPage = 10; // nr de recenzii pe pagina
    
    if (!idAnunt.isEmpty()) {
        AnuntHelper anuntHelper = new AnuntHelper();
        ReviewHelper reviewHelper = new ReviewHelper();
        
        anunt = anuntHelper.getAnuntById(idAnunt);
        
        if (!anunt.isEmpty()) {
            imaginiAnunt = anuntHelper.getImaginiAnunt(idAnunt);
            mesterInfo = anuntHelper.getMesterInfo(anunt.get("idMester"));
            
            // obtinerea recenziilor paginate
            reviews = reviewHelper.getReviewsForAnuntPaginated(idAnunt, currentPage, reviewsPerPage);
            reviewStats = reviewHelper.getReviewStats(idAnunt);
            
            // calcul nr total anunturi
            int totalReviews = reviewHelper.getTotalReviewsCount(idAnunt);
            int totalPages = (int) Math.ceil((double)totalReviews / reviewsPerPage);
            
            // setare atribute paginare
            request.setAttribute("currentPage", currentPage);
            request.setAttribute("totalPages", totalPages);
            request.setAttribute("reviewsPerPage", reviewsPerPage);
        }
    }
    
    request.setAttribute("anunt", anunt);
    request.setAttribute("imaginiAnunt", imaginiAnunt);
    request.setAttribute("mesterInfo", mesterInfo);
    request.setAttribute("reviews", reviews);
    request.setAttribute("reviewStats", reviewStats);
    
    boolean isLoggedIn = session.getAttribute("username") != null;
    request.setAttribute("isLoggedIn", isLoggedIn);
    
    String pozaProfil = "pics/default-profile.png";
    if (isLoggedIn) {
        ProfilHelper profilHelper = new ProfilHelper();
        pozaProfil = profilHelper.getPozaProfil((String) session.getAttribute("username"));
    }
    request.setAttribute("pozaProfil", pozaProfil);
    
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String action = request.getParameter("action");
        String username = (String) session.getAttribute("username");
        
        if (username != null && !idAnunt.isEmpty()) {
            AnuntHelper anuntHelper = new AnuntHelper();
            ReviewHelper reviewHelper = new ReviewHelper();
            
            if ("programare".equals(action)) {
                String startDate = request.getParameter("startDate");
                String endDate = request.getParameter("endDate");
                int orePeZi = Integer.parseInt(request.getParameter("orePeZi"));
                
                boolean success = anuntHelper.creazaLucrare(idAnunt, username, startDate, endDate, orePeZi);
                
                if (success) {
                    request.setAttribute("successMessage", "Programarea a fost creată cu succes!");
                } else {
                    request.setAttribute("errorMessage", "A apărut o eroare la crearea programării");
                }
            } 
            else if ("review".equals(action)) {
                int rating = Integer.parseInt(request.getParameter("rating"));
                String comentariu = request.getParameter("comentariu");
                
                boolean success = reviewHelper.addReview(idAnunt, username, rating, comentariu);
                
                if (success) {
                    request.setAttribute("successMessage", "Recenzia a fost adăugată cu succes!");
                } else {
                    request.setAttribute("errorMessage", "A apărut o eroare la adăugarea recenziei");
                }
            }
            
            // refresh la date
            anunt = anuntHelper.getAnuntById(idAnunt);
            if (!anunt.isEmpty()) {
                imaginiAnunt = anuntHelper.getImaginiAnunt(idAnunt);
                mesterInfo = anuntHelper.getMesterInfo(anunt.get("idMester"));
                reviews = reviewHelper.getReviewsForAnunt(idAnunt);
                reviewStats = reviewHelper.getReviewStats(idAnunt);
            }
            
            request.setAttribute("anunt", anunt);
            request.setAttribute("imaginiAnunt", imaginiAnunt);
            request.setAttribute("mesterInfo", mesterInfo);
            request.setAttribute("reviews", reviews);
            request.setAttribute("reviewStats", reviewStats);
        }
        
        if (username != null && !idAnunt.isEmpty()) {
            ReviewHelper reviewHelper = new ReviewHelper();
            
            if ("deleteReview".equals(action)) {
                String idRecenzie = request.getParameter("idRecenzie");
                
                if (idRecenzie != null) {
                    boolean success = reviewHelper.deleteReview(idRecenzie, username);
                    
                    if (success) {
                        request.setAttribute("successMessage", "Recenzia a fost ștearsă cu succes!");
                    } else {
                        request.setAttribute("errorMessage", "Nu aveți permisiunea de a șterge această recenzie");
                    }
                    
                    // Reîmprospătare date
                    reviews = reviewHelper.getReviewsForAnunt(idAnunt);
                    reviewStats = reviewHelper.getReviewStats(idAnunt);
                    request.setAttribute("reviews", reviews);
                    request.setAttribute("reviewStats", reviewStats);
                }
            }
        }
    }
    
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String action = request.getParameter("action");
        String username = (String) session.getAttribute("username");
        
        if (username != null && !idAnunt.isEmpty()) {
            // dupa procesare se redirectioneaza la pagina curenta
            String redirectPage = "anunt.jsp?id=" + idAnunt;
            if (currentPage > 1) {
                redirectPage += "&page=" + currentPage;
            }
            response.sendRedirect(redirectPage);
            return;
        }
    }
    
    
    boolean isVerifiedForCategory = false;
    if (!anunt.isEmpty()) {
    	AnuntHelper anuntHelper = new AnuntHelper();
        ProfilHelper profilHelper = new ProfilHelper();
        int idMester = Integer.parseInt(anunt.get("idMester"));
        int idSpecializare = anuntHelper.getIdSpecializareByNume(anunt.get("categorie"));
        isVerifiedForCategory = profilHelper.isMesterVerifiedForSpecialization(idMester, idSpecializare);
    }
    request.setAttribute("isVerifiedForCategory", isVerifiedForCategory);
    
    
%>

<html lang="ro">
<head>
    <title>${fn:escapeXml(anunt.titlu)} - Multiman</title>
    <link rel="stylesheet" type="text/css" href="style/anunt.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">	
    <link rel="icon" href="pics/icon.png">
    <style>
        .alert {
            padding: 15px;
            margin: 20px auto;
            max-width: 1200px;
            border-radius: 5px;
            text-align: center;
        }
        
        .alert-success {
            background-color: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        
        .alert-danger {
            background-color: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
        
	    .review-section {
	        margin-top: 40px;
	        padding: 20px;
	        background-color: #f9f9f9;
	        border-radius: 8px;
	        box-shadow: 0 2px 4px rgba(0,0,0,0.1);
	    }
    
	    .review-stats {
	        display: flex;
	        justify-content: space-between;
	        margin-bottom: 30px;
	    }
	    
	    .overall-rating {
	    	margin-top: 40px;
	        flex: 1;
	        text-align: center;
	    }
	    
	    .rating-breakdown {
	        flex: 2;
	    }
	    
	    .average-rating {
	        font-size: 48px;
	        font-weight: bold;
	        color: #333;
	        margin-bottom: 5px;
	    }
	    
	    .star-rating {
	        font-size: 24px;
	        color: #FFD700;
	        margin-bottom: 10px;
	    }
	    
	    .total-reviews {
	        color: #666;
	    }
	    
	    .rating-bar-container {
	        margin-bottom: 10px;
	    }
	    
	    .rating-label {
	        display: flex;
	        align-items: center;
	        margin-bottom: 5px;
	    }
	    
	    .rating-stars {
	        color: #FFD700;
	        margin-right: 10px;
	        width: 120px;
	    }
	    
	    .rating-count {
	        margin-left: 10px;
	        color: #666;
	    }
	    
	    .rating-bar {
	        height: 10px;
	        background-color: #e0e0e0;
	        border-radius: 5px;
	        overflow: hidden;
	    }
	    
	    .rating-bar-fill {
	        height: 100%;
	    }
	    
	    .rating-5 .rating-bar-fill { background-color: #4CAF50; }
	    .rating-4 .rating-bar-fill { background-color: #8BC34A; }
	    .rating-3 .rating-bar-fill { background-color: #FFC107; }
	    .rating-2 .rating-bar-fill { background-color: #FF9800; }
	    .rating-1 .rating-bar-fill { background-color: #F44336; }
	    
	    .add-review {
	        margin-bottom: 30px;
	        padding: 20px;
	        background-color: white;
	        border-radius: 8px;
	        box-shadow: 0 1px 3px rgba(0,0,0,0.1);
	    }
	    
	    .add-review h3 {
	        margin-top: 0;
	    }
	    
	    .review-form {
	        display: flex;
	        flex-direction: column;
	    }
	    
	    .rating-input {
	        margin-bottom: 15px;
	    }
	    
	    .stars-input {
	    	margin-top: 10px;
	        display: flex;
	        direction: rtl;
	        justify-content: flex-end;
	    }
	    
	    .stars-input input[type="radio"] {
	        display: none;
	    }
	    
	    .stars-input label {
	        font-size: 24px;
	        color: #ccc;
	        cursor: pointer;
	        padding: 0 2px;
	    }
	    
	    .stars-input input[type="radio"]:checked ~ label,
	    .stars-input input[type="radio"]:hover ~ label,
	    .stars-input label:hover,
	    .stars-input label:hover ~ label {
	        color: #FFD700;
	    }
	    
	    .review-textarea {
	        width: 100%;
	        padding: 10px;
	        border: 1px solid #ddd;
	        border-radius: 4px;
	        min-height: 100px;
	        margin-bottom: 15px;
	        resize: vertical;
	    }
	    
	    .submit-review-btn {
	        align-self: flex-end;
	        padding: 8px 20px;
	        background-color: #6a1b9a;
	        color: white;
	        border: none;
	        border-radius: 4px;
	        cursor: pointer;
	        font-size: 16px;
	    }
	    
	    .submit-review-btn:hover {
	        background-color: #8e24aa;
	    }
	    
	    .reviews-list {
	        margin-top: 20px;
	    }
	    
	    .review-card {
	        padding: 20px;
	        margin-bottom: 20px;
	        background-color: white;
	        border-radius: 8px;
	        box-shadow: 0 1px 3px rgba(0,0,0,0.1);
	    }
	    
	    .review-header {
	        display: flex;
	        align-items: center;
	        margin-bottom: 10px;
	    }
	    
	    .reviewer-avatar {
	        width: 50px;
	        height: 50px;
	        border-radius: 50%;
	        margin-right: 15px;
	        object-fit: cover;
	    }
	    
	    .reviewer-info {
	        flex: 1;
	    }
	    
	    .reviewer-name {
	        font-weight: bold;
	        margin-bottom: 3px;
	    }
	    
	    .review-date {
	        color: #666;
	        font-size: 14px;
	    }
	    
	    .review-rating {
	        color: #FFD700;
	        font-size: 18px;
	    }
	    
	    .review-content {
	        margin-top: 10px;
	    }
	    
	    .verified-badge {
	        display: inline-flex;
	        align-items: center;
	        background-color: #e3f2fd;
	        color: #1976d2;
	        padding: 3px 8px;
	        border-radius: 4px;
	        font-size: 12px;
	        margin-left: 10px;
	    }
	    
	    .verified-badge i {
	        margin-right: 5px;
	    }
       
       .pagination {
		    display: flex;
		    justify-content: center;
		    margin-top: 20px;
		    padding: 15px 0;
		    border-top: 1px solid #eee;
		}

		.page-link {
		    padding: 8px 12px;
		    margin: 0 5px;
		    border: 1px solid #ddd;
		    border-radius: 4px;
		    color: #6a1b9a;
		    text-decoration: none;
		    transition: all 0.3s;
		}
		
		.page-link:hover {
		    background-color: #f3e5f5;
		    border-color: #6a1b9a;
		}
		
		.page-link.current {
		    background-color: #6a1b9a;
		    color: white;
		    border-color: #6a1b9a;
		    font-weight: bold;
		}
    </style>
</head>
<body>

<header>
    <a href="index.jsp">
        <img src="pics/logo.png" alt="Logo" class="logo">
    </a>
    <div class="header-buttons">
        <c:choose>
            <c:when test="${isLoggedIn}">
                <div class="profile-dropdown">
                    <img src="${pozaProfil}" alt="Profil" class="profile-pic" onclick="toggleDropdown()">
                    <div class="dropdown-content" id="dropdown-menu">
                        <a href="profil.jsp">Profil</a>
                        <form action="logout.jsp" method="post">
                            <button type="submit" class="dropdown-button">Logout</button>
                        </form>
                    </div>
                </div>
            </c:when>
            <c:otherwise>
                <a href="login.jsp" class="header-button"><i class="fa-solid fa-right-to-bracket"></i> Login</a>
                <a href="register.jsp" class="header-button"><i class="fa-solid fa-user-plus"></i> Inregistrare</a>
            </c:otherwise>
        </c:choose>
    </div>
</header>

<main class="anunt-container">
    <c:if test="${not empty successMessage}">
        <div class="alert alert-success">
            ${successMessage}
        </div>
    </c:if>
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger">
            ${errorMessage}
        </div>
    </c:if>
    
    <c:choose>
        <c:when test="${not empty anunt}">
            <div class="anunt-content">
                <div class="anunt-left">
                    <h1 class="anunt-title">${fn:escapeXml(anunt.titlu)}</h1>
                    
                    <div class="image-gallery">
                        <div class="main-image">
                            <c:choose>
                                <c:when test="${not empty imaginiAnunt}">
                                    <img id="mainImage" src="${fn:escapeXml(imaginiAnunt[0])}" alt="${fn:escapeXml(anunt.titlu)}">
                                </c:when>
                                <c:otherwise>
                                    <img id="mainImage" src="pics/default-anunt.jpg" alt="Default image">
                                </c:otherwise>
                            </c:choose>
                        </div>
                        
                        <c:if test="${fn:length(imaginiAnunt) > 1}">
                            <div class="thumbnail-container">
                                <c:forEach var="imagine" items="${imaginiAnunt}" varStatus="loop">
                                    <div class="thumbnail ${loop.index == 0 ? 'active' : ''}" onclick="changeImage('${fn:escapeXml(imagine)}', this)">
                                        <img src="${fn:escapeXml(imagine)}" alt="Thumbnail ${loop.index + 1}">
                                    </div>
                                </c:forEach>
                            </div>
                        </c:if>
                    </div>
                    
                    <div class="anunt-details">
                        <h2><i class="fas fa-info-circle"></i> Detalii anunt</h2>
                        <div class="details-grid">
                            <div class="detail-item">
                                <span class="detail-label"><i class="fas fa-money-bill-wave"></i> Pret:</span>
                                <span class="detail-value">${fn:escapeXml(anunt.pret_ora)} RON/ora</span>
                            </div>
                            <div class="detail-item">
                                <span class="detail-label"><i class="fas fa-tag"></i> Categorie:</span>
                                <span class="detail-value">${fn:escapeXml(anunt.categorie)}</span>
                            </div>
                            <div class="detail-item">
                                <span class="detail-label"><i class="fas fa-map-marker-alt"></i> Judet:</span>
                                <span class="detail-value">${fn:escapeXml(anunt.judet)}</span>
                            </div>
                            <div class="detail-item">
                                <span class="detail-label"><i class="fas fa-calendar-alt"></i> Data postarii:</span>
                                <span class="detail-value">${fn:escapeXml(anunt.data_postarii)}</span>
                            </div>
                        </div>
                    </div>
                    
                    <div class="anunt-description">
                        <h2><i class="fas fa-align-left"></i> Descriere</h2>
                        <p>${fn:escapeXml(anunt.descriere)}</p>
                    </div>
                </div>
   
                
                <div class="anunt-right">
					<div class="mester-card">
					    <div class="mester-header">
					        <div class="mester-photo">
					            <img src="${not empty mesterInfo.pozaProfil ? fn:escapeXml(mesterInfo.pozaProfil) : 'pics/default-profile.png'}" alt="Poza mester">
					        </div>
					        <div class="mester-info">
					            <h3>${fn:escapeXml(mesterInfo.nume)} ${fn:escapeXml(mesterInfo.prenume)}
					                <c:if test="${isVerifiedForCategory}">
					                    <span class="verified-badge">
					                        <i class="fas fa-check-circle"></i> Mester verificat
					                    </span>
					                </c:if>
					            </h3>
					            <p class="mester-member-since">Membru din ${fn:escapeXml(mesterInfo.dataInregistrare)}</p>
					        </div>
					    </div>
                        
                        <div class="contact-section">
                            <div class="phone-container">
                                <c:choose>
                                    <c:when test="${isLoggedIn}">
                                        <a href="tel:${fn:escapeXml(mesterInfo.telefon)}" class="phone-button">
                                            <i class="fas fa-phone"></i> ${fn:escapeXml(mesterInfo.telefon)}
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="phone-button blurred" onclick="redirectToLogin()">
                                            <i class="fas fa-phone"></i> 07XX XXX XXX
                                        </div>
                                        <div class="login-message">Logheaza-te pentru a vedea numarul</div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            
                            <c:choose>
                                <c:when test="${isLoggedIn && tipCont ne 'Mester'}">
                                    <form method="post" action="anunt.jsp?id=${fn:escapeXml(anunt.idAnunt)}" id="programareForm">
                                        <input type="hidden" name="action" value="programare">
                                        <button type="button" class="programare-button" onclick="confirmProgramare()">
                                            <i class="fas fa-calendar-alt"></i> Programeaza
                                        </button>
                                    </form>
                                </c:when>
                                <c:when test="${isLoggedIn && tipCont eq 'Mester'}">
                                    <button class="programare-button disabled" disabled>
                                        <i class="fas fa-calendar-alt"></i> Programare indisponibila - Nu puteti face programari fiind mester
                                    </button>
                                </c:when>
                                <c:otherwise>
                                    <button class="programare-button" onclick="redirectToLogin()">
                                        <i class="fas fa-calendar-alt"></i> Programeaza
                                    </button>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                    
                    <div class="safety-tips">
                        <h3>Sfaturi de siguranta</h3>
                        <ul>
                            <li><i class="fas fa-check-circle"></i> Intalniti-va in locatii publice</li>
                            <li><i class="fas fa-check-circle"></i> Verificati datele mesterului</li>
                            <li><i class="fas fa-check-circle"></i> Nu platiti in avans fara garantii</li>
                            <li><i class="fas fa-check-circle"></i> Cereti factura pentru serviciile prestate</li>
                        </ul>
                    </div>
                </div>
            </div>
            
            
                         
<!-- Review Section -->
<div class="review-section">
    <h2><i class="fas fa-star"></i> Recenzii</h2>
    
    <!-- Review Statistics -->
<div class="review-stats">
    <div class="overall-rating">
        <div class="average-rating">
            <c:choose>
                <c:when test="${not empty reviewStats.averageRating}">
                    <fmt:formatNumber value="${reviewStats.averageRating}" pattern="0.0"/>
                </c:when>
                <c:otherwise>
                    0.0
                </c:otherwise>
            </c:choose>
        </div>
        <div class="star-rating">
            <c:set var="averageRating" value="${not empty reviewStats.averageRating ? reviewStats.averageRating : 0}"/>
            <c:set var="fullStars" value="${Math.floor(averageRating)}"/>
            <c:set var="hasHalfStar" value="${averageRating - fullStars >= 0.5}"/>
            
            <c:forEach begin="1" end="5" var="i">
                <c:choose>
                    <c:when test="${i <= fullStars}">
                        <i class="fas fa-star"></i>
                    </c:when>
                    <c:when test="${i == fullStars + 1 && hasHalfStar}">
                        <i class="fas fa-star-half-alt"></i>
                    </c:when>
                    <c:otherwise>
                        <i class="far fa-star"></i>
                    </c:otherwise>
                </c:choose>
            </c:forEach>
        </div>
        <div class="total-reviews">
            <c:choose>
                <c:when test="${not empty reviewStats.totalReviews}">
                    ${reviewStats.totalReviews} recenzii
                </c:when>
                <c:otherwise>
                    0 recenzii
                </c:otherwise>
            </c:choose>
        </div>
    </div>
    
<div class="rating-breakdown">
    <c:set var="ratings" value="5,4,3,2,1" />
    <c:forTokens items="${ratings}" delims="," var="ratingStr">
        <c:set var="rating" value="${Integer.parseInt(ratingStr)}"/>
        <div class="rating-bar-container rating-${rating}">
            <div class="rating-label">
                <div class="rating-stars">
                    <c:forEach begin="1" end="${rating}">
                        <i class="fas fa-star"></i>
                    </c:forEach>
                </div>
                <div class="rating-count">
                    <c:set var="ratingCount" value="${reviewStats.ratingCounts[rating]}"/>
                    ${not empty ratingCount ? ratingCount : 0}
                </div>
            </div>
            <div class="rating-bar">
                <div class="rating-bar-fill" 
                     style="width: ${not empty reviewStats.totalReviews && reviewStats.totalReviews > 0 ? 
                                   (ratingCount / reviewStats.totalReviews * 100) : 0}%">
                </div>
            </div>
        </div>
    </c:forTokens>
</div>
</div>
    
    <!-- Add Review Form -->
    <c:if test="${isLoggedIn && tipCont ne 'Mester'}">
        <div class="add-review">
            <h3>Adaugă o recenzie</h3>
            <form method="post" action="anunt.jsp?id=${fn:escapeXml(anunt.idAnunt)}" class="review-form">
                <input type="hidden" name="action" value="review">
                
                <div class="rating-input">
                    <label>Rating:</label>
                    <div class="stars-input">
                        <input type="radio" id="star5" name="rating" value="5" required>
                        <label for="star5" title="Excelent"><i class="fa-solid fa-star"></i></label>
                        <input type="radio" id="star4" name="rating" value="4">
                        <label for="star4" title="Foarte bun"><i class="fa-solid fa-star"></i></label>
                        <input type="radio" id="star3" name="rating" value="3">
                        <label for="star3" title="Bun"><i class="fa-solid fa-star"></i></label>
                        <input type="radio" id="star2" name="rating" value="2">
                        <label for="star2" title="Slab"><i class="fa-solid fa-star"></i></label>
                        <input type="radio" id="star1" name="rating" value="1">
                        <label for="star1" title="Foarte slab"><i class="fa-solid fa-star"></i></label>
                    </div>
                </div>
                
                <textarea name="comentariu" class="review-textarea" 
                          placeholder="Spune-ne părerea ta despre acest serviciu..." required></textarea>
                
                <button type="submit" class="submit-review-btn">Postează recenzia</button>
            </form>
        </div>
    </c:if>
    
    <!-- Reviews List -->
    <div class="reviews-list">
        <h3>Recenzii</h3>
        
        <c:choose>
            <c:when test="${not empty reviews}">
                <c:forEach items="${reviews}" var="review">
                    <div class="review-card">
                        <div class="review-header">
                            <img src="${not empty review.pozaProfil ? fn:escapeXml(review.pozaProfil) : 'pics/default-profile.png'}" 
                                 alt="Poza utilizator" class="reviewer-avatar">
                            
                            <div class="reviewer-info">
                                <div class="reviewer-name">
                                    ${fn:escapeXml(review.nume)} ${fn:escapeXml(review.prenume)}
                                    <c:if test="${review.verified}">
                                        <span class="verified-badge">
                                            <i class="fas fa-check-circle"></i> Recenzie verificată
                                        </span>
                                    </c:if>
                                </div>
                                <div class="review-date">
                                    ${fn:escapeXml(review.dataRecenzie)}
                                </div>
                                                            <div class="review-rating">
                                <c:forEach begin="1" end="5" var="i">
                                    <c:choose>
                                        <c:when test="${i <= review.rating}">
                                            <i class="fas fa-star"></i>
                                        </c:when>
                                        <c:otherwise>
                                            <i class="far fa-star"></i>
                                        </c:otherwise>
                                    </c:choose>
                                </c:forEach>
                            </div>
                            </div>
                           
                            
						<c:if test="${isLoggedIn && sessionScope.username == review.username}">
							<c:if test="${isLoggedIn && sessionScope.username == review.username}">
							    <button type="button" class="delete-review-btn" 
							            onclick="showDeleteModal('${review.idRecenzie}', ${currentPage})">
							        <i class="fas fa-trash-alt"></i> 
							    </button>
							</c:if>
						</c:if>
                        </div>
                        
                        <div class="review-content">
                            <p>${fn:escapeXml(review.comentariu)}</p>
                        </div>
                    </div>
                </c:forEach>
                
                <c:if test="${totalPages > 1}">
				    <div class="pagination">
				        <!-- Săgeată înapoi -->
				        <c:if test="${currentPage > 1}">
				            <a href="anunt.jsp?id=${anunt.idAnunt}&page=${currentPage - 1}" class="page-link">
				                &laquo; Anterior
				            </a>
				        </c:if>
				        
				        <!-- Pagini numerotate -->
				        <c:forEach begin="1" end="${totalPages}" var="i">
				            <c:choose>
				                <c:when test="${i == currentPage}">
				                    <span class="page-link current">${i}</span>
				                </c:when>
				                <c:otherwise>
				                    <a href="anunt.jsp?id=${anunt.idAnunt}&page=${i}" class="page-link">${i}</a>
				                </c:otherwise>
				            </c:choose>
				        </c:forEach>
				        
				        <!-- Săgeată înainte -->
				        <c:if test="${currentPage < totalPages}">
				            <a href="anunt.jsp?id=${anunt.idAnunt}&page=${currentPage + 1}" class="page-link">
				                Următor &raquo;
				            </a>
				        </c:if>
				    </div>
				</c:if>
            </c:when>
            <c:otherwise>
                <p>Nu există recenzii pentru acest anunț.</p>
            </c:otherwise>
        </c:choose>
    </div>
    
     </div>       
            
        </c:when>
        <c:otherwise>
            <div class="no-anunt">
                <i class="fas fa-exclamation-circle"></i>
                <h2>Anuntul nu a fost gasit</h2>
                <p>Anuntul pe care incercati sa il accesati nu exista sau a fost eliminat.</p>
                <a href="index.jsp" class="back-btn">Inapoi la pagina principala</a>
            </div>
        </c:otherwise>
    </c:choose>
</main>

<%@ include file="footer.jsp" %>

<!-- Confirmare -->
<div id="confirmationModal" class="modal">
  <div class="modal-content">
    <div class="modal-header">
      <h3>Confirmare programare</h3>
      <span class="close-modal">&times;</span>
    </div>
    <div class="modal-body">
      <p>Sunteți sigur că doriți să faceți programarea pentru acest serviciu?</p>
      <div class="service-details">
        <p><strong>Serviciu:</strong> ${fn:escapeXml(anunt.titlu)}</p>
        <p><strong>Preț pe oră:</strong> ${fn:escapeXml(anunt.pret_ora)} RON/oră</p>
        <p><strong>Meșter:</strong> ${fn:escapeXml(mesterInfo.nume)} ${fn:escapeXml(mesterInfo.prenume)}</p>
      </div>
      
      <div class="date-selection">
        <div class="form-group">
          <label for="startDate">Data început:</label>
          <input type="date" id="startDate" name="startDate" min="" required>
        </div>
        <div class="form-group">
          <label for="endDate">Data finalizare estimată:</label>
          <input type="date" id="endDate" name="endDate" min="" required>
        </div>
        <div class="form-group">
          <label for="orePeZi">Ore de lucru pe zi:</label>
          <input type="number" id="orePeZi" name="orePeZi" min="1" max="12" value="4" required>
        </div>
        <div class="form-group">
          <label>Total estimat:</label>
          <span id="totalEstimativ">0 RON</span>
        </div>
      </div>
    </div>
    <div class="modal-footer">
      <button type="button" class="modal-btn cancel-btn">Anulează</button>
      <button type="button" class="modal-btn confirm-btn">Confirmă</button>
    </div>
  </div>
</div>

<!-- Modal pentru confirmare stergere -->
<div id="deleteReviewModal" class="modal">
  <div class="modal-content">
    <div class="modal-header">
      <h3>Confirmare ștergere</h3>
      <span class="close-modal">&times;</span>
    </div>
    <div class="modal-body">
      <p>Sigur doriți să ștergeți această recenzie?</p>
    </div>
    <div class="modal-footer">
      <button type="button" class="modal-btn cancel-btn">Anulează</button>
      <form id="deleteReviewForm" method="post" action="anunt.jsp?id=${anunt.idAnunt}">
        <input type="hidden" name="action" value="deleteReview">
        <input type="hidden" name="idRecenzie" id="reviewIdToDelete">
        <button type="submit" class="modal-btn confirm-btn">Șterge</button>
      </form>
    </div>
  </div>
</div>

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

    function changeImage(src, element) {
        document.getElementById('mainImage').src = src;
        
        // sterge clasa activ de la poza selectata
        var thumbnails = document.querySelectorAll('.thumbnail');
        thumbnails.forEach(function(thumb) {
            thumb.classList.remove('active');
        });
        
        // adauga clasa activ la poza selectata
        element.classList.add('active');
    }

    function redirectToLogin() {
        window.location.href = 'login.jsp?redirect=' + encodeURIComponent(window.location.pathname + window.location.search);
    }
   
    //	elementele modal
    const modal = document.getElementById("confirmationModal");
    const closeModal = document.querySelector(".close-modal");
    const cancelBtn = document.querySelector(".cancel-btn");
    const confirmBtn = document.querySelector(".confirm-btn");
    
    // afisare element modal
	function showConfirmationModal() {
	    // setare data minima la ziua curenta + 1 (maine)
	    const today = new Date();
	    const tomorrow = new Date(today);
	    tomorrow.setDate(tomorrow.getDate() + 1);
	    
	    const minDate = tomorrow.toISOString().split('T')[0];
	    document.getElementById('startDate').min = minDate;
	    document.getElementById('endDate').min = minDate;
	    
	    // resetare valori
	    document.getElementById('startDate').value = '';
	    document.getElementById('endDate').value = '';
	    document.getElementById('orePeZi').value = '4';
	    document.getElementById('totalEstimativ').textContent = '0 RON';
	    
	    modal.style.display = "block";
	}
    
	function calculateTotal() {
	    const startDate = document.getElementById('startDate').value;
	    const endDate = document.getElementById('endDate').value;
	    const orePeZi = parseInt(document.getElementById('orePeZi').value);
	    const pretOra = parseFloat('${fn:escapeXml(anunt.pret_ora)}');
	    
	    if (startDate && endDate && orePeZi && pretOra) {
	        const start = new Date(startDate);
	        const end = new Date(endDate);
	        const days = Math.ceil((end - start) / (1000 * 60 * 60 * 24)) + 1;
	        const total = days * orePeZi * pretOra;
	        document.getElementById('totalEstimativ').textContent = total.toFixed(2) + ' RON';
	    }
	}
	
	document.getElementById('startDate').addEventListener('change', calculateTotal);
	document.getElementById('endDate').addEventListener('change', calculateTotal);
	document.getElementById('orePeZi').addEventListener('input', calculateTotal);
    
    // ascundere element
    function hideConfirmationModal() {
        modal.style.display = "none";
    }
    
    // evenimentele pentru modal
    closeModal.addEventListener("click", hideConfirmationModal);
    cancelBtn.addEventListener("click", hideConfirmationModal);
    
    confirmBtn.addEventListener("click", function() {
        const startDate = document.getElementById('startDate').value;
        const endDate = document.getElementById('endDate').value;
        const orePeZi = document.getElementById('orePeZi').value;
        
        if (!startDate || !endDate || !orePeZi) {
            alert('Vă rugăm să completați toate câmpurile');
            return;
        }
        
        if (new Date(endDate) < new Date(startDate)) {
            alert('Data finalizării trebuie să fie după data începerii');
            return;
        }
        
        if (parseInt(orePeZi) < 1 || parseInt(orePeZi) > 12) {
            alert('Numărul de ore pe zi trebuie să fie între 1 și 12');
            return;
        }
        
        // Add hidden fields to form
        const form = document.getElementById("programareForm");
        addHiddenField(form, 'startDate', startDate);
        addHiddenField(form, 'endDate', endDate);
        addHiddenField(form, 'orePeZi', orePeZi);
        
        form.submit();
        hideConfirmationModal();
    });
    
    // se inchide si cand se apasa in afara lui
    window.addEventListener("click", function(event) {
        if (event.target === modal) {
            hideConfirmationModal();
        }
    });
    
    // afisare confirmare - fara trimiterea directa
    function confirmProgramare() {
        showConfirmationModal();
    }
    
    function addHiddenField(form, name, value) {
        let input = document.createElement('input');
        input.type = 'hidden';
        input.name = name;
        input.value = value;
        form.appendChild(input);
    }

    
    const deleteModal = document.getElementById("deleteReviewModal");
    const deleteCloseModal = deleteModal.querySelector(".close-modal");
    const deleteCancelBtn = deleteModal.querySelector(".cancel-btn");

    function showDeleteModal(reviewId, currentPage) {
        document.getElementById("reviewIdToDelete").value = reviewId;
        
        // pagina curenta ca parametru hidden pe formular
        var pageInput = document.createElement("input");
        pageInput.type = "hidden";
        pageInput.name = "page";
        pageInput.value = currentPage;
        document.getElementById("deleteReviewForm").appendChild(pageInput);
        
        deleteModal.style.display = "block";
    }

    function hideDeleteModal() {
        deleteModal.style.display = "none";
    }

    // listenere evenimente
	deleteCloseModal.addEventListener("click", hideDeleteModal);
	deleteCancelBtn.addEventListener("click", hideDeleteModal);
	
	// inchidere modal cand se da click in afara acestuia
	window.addEventListener("click", function(event) {
	    if (event.target === deleteModal) {
	        hideDeleteModal();
	    }
	});
	
	
	document.querySelectorAll('.page-link').forEach(link => {
	    link.addEventListener('click', function() {
	        localStorage.setItem('scrollPosition', window.pageYOffset);
	    });
	});

	// restaurare pozitia paginii dupa reincarcare
	window.addEventListener('load', function() {
	    const scrollPosition = localStorage.getItem('scrollPosition');
	    if (scrollPosition) {
	        window.scrollTo(0, scrollPosition);
	        localStorage.removeItem('scrollPosition');
	    }
	    
	    // daca exista anchor în URL, lasa browserul sa faca scroll automat
	    if (window.location.hash) {
	        return;
	    }
	});
	
</script>
</body>
</html>