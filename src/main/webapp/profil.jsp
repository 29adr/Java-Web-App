<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page import="helper.AnuntHelper" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="helper.ProfilHelper" %>
<html lang="ro">
<head>
    <title>Profil</title>
    <link rel="stylesheet" type="text/css" href="style/profil.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
   	<link rel="icon" href="pics/icon.png">
</head>
<body>
<%
    String username = (String) session.getAttribute("username");
    if (username != null && session.getAttribute("email") == null) {
        helper.ProfilHelper profilHelper = new helper.ProfilHelper();
        String pozaProfil = profilHelper.getPozaProfil(username);
        String[] userData = profilHelper.getUserData(username);

        session.setAttribute("pozaProfil", pozaProfil);
        session.setAttribute("email", userData[0]);
        session.setAttribute("telefon", userData[1]);
        session.setAttribute("nume", userData[2]);
        session.setAttribute("prenume", userData[3]);
        
        // veriricare daca userul e mester
        String tipCont = profilHelper.getTipCont(username);
        session.setAttribute("tipCont", tipCont);
        
        // verificare daca userul e admin
        boolean isAdmin = profilHelper.isAdmin(username);
        session.setAttribute("isAdmin", isAdmin);
    }

    if (session.getAttribute("specializari") == null && session.getAttribute("username") != null) {
        try {
            AnuntHelper anuntHelper = new AnuntHelper();
            List<String> specializari = anuntHelper.getSpecializari();
            Map<Integer, String> specializariMap = anuntHelper.getSpecializariMap();
            session.setAttribute("specializari", specializari);
            session.setAttribute("specializariMap", specializariMap);
        } catch (SQLException e) {
            session.setAttribute("error", "Eroare la încărcarea specializărilor: " + e.getMessage());
        }
    }
    
    if (session.getAttribute("tipCont") != null && session.getAttribute("tipCont").equals("Mester")) {
        try {
            AnuntHelper anuntHelper = new AnuntHelper();
            List<Map<String, String>> lucrari = anuntHelper.getLucrariMester(username);
            request.setAttribute("lucrari", lucrari);
        } catch (SQLException e) {
            session.setAttribute("error", "Eroare la încărcarea lucrărilor: " + e.getMessage());
        }
        
        try {
            AnuntHelper anuntHelper = new AnuntHelper();
            
            // pentru lucrari (exista deja)
            List<Map<String, String>> lucrari = anuntHelper.getLucrariMester(username);
            request.setAttribute("lucrari", lucrari);
            
            // pentru anunturile postate (nou)
            List<Map<String, String>> anunturiMester = anuntHelper.getAnunturiMester(username);
            request.setAttribute("anunturiMester", anunturiMester);
            
        } catch (SQLException e) {
            session.setAttribute("error", "Eroare la încărcarea datelor: " + e.getMessage());
        }
    }
    
    if (session.getAttribute("tipCont") != null && session.getAttribute("tipCont").equals("Client")) {
        try {
            AnuntHelper anuntHelper = new AnuntHelper();
            List<Map<String, String>> programari = anuntHelper.getProgramariClient(username);
            request.setAttribute("programari", programari);
        } catch (SQLException e) {
            session.setAttribute("error", "Eroare la încărcarea programărilor: " + e.getMessage());
        }
    }
    
    if (username == null) {
        // user nu este logat, redirect la login
        response.sendRedirect("login.jsp");
        return;
    }
    
    
    boolean hasVerified = false;
    boolean hasPending = false;
    if (session.getAttribute("username") != null && "Mester".equals(session.getAttribute("tipCont"))) {
        ProfilHelper profilHelper = new ProfilHelper();
        int idMester = profilHelper.getIdMesterByUsername((String) session.getAttribute("username"));
        hasVerified = profilHelper.hasVerifiedSpecialization(idMester);
        hasPending = profilHelper.hasPendingVerification(idMester);
    }
    request.setAttribute("hasVerified", hasVerified);
    request.setAttribute("hasPending", hasPending);
    
    
    if (session.getAttribute("username") != null && "Mester".equals(session.getAttribute("tipCont"))) {
        ProfilHelper profilHelper = new ProfilHelper();
        int idMester = profilHelper.getIdMesterByUsername((String) session.getAttribute("username"));
        List<Map<String, String>> verifications = profilHelper.getMesterVerifications(idMester);
        request.setAttribute("verifications", verifications);
    }
%>

<c:if test="${not empty sessionScope.message}">
    <div class="alert success">
        ${sessionScope.message}
        <c:remove var="message" scope="session"/>
    </div>
</c:if>
<c:if test="${not empty sessionScope.error}">
    <div class="alert error">
        ${sessionScope.error}
        <c:remove var="error" scope="session"/>
    </div>
</c:if>

<header>
    <a href="index.jsp">
        <img src="pics/logo.png" alt="Logo" class="logo">
    </a>
    <div class="header-buttons">
        <c:choose>
            <c:when test="${not empty sessionScope.username}">
                <div class="profile-dropdown">
                    <img src="${fn:escapeXml(sessionScope.pozaProfil != null ? sessionScope.pozaProfil : 'pics/default-profile.png')}" 
                         alt="Profil" class="profile-pic" onclick="toggleDropdown()">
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

<div class="profile-container">
    <div class="profile-card">
        <h2>Profilul tau</h2>

        <img src="${fn:escapeXml(sessionScope.pozaProfil != null ? sessionScope.pozaProfil : 'pics/default-profile.png')}" 
             class="profile-pic" alt="Poza profil">
             
        <!-- Status tags -->
        <div class="status-tags">
            <c:if test="${sessionScope.tipCont eq 'Client'}">
                <span class="status-tag client-tag">
                    <span class="status-dot client-dot"></span>
                    Client
                </span>
            </c:if>
            <c:if test="${sessionScope.tipCont eq 'Mester'}">
                <span class="status-tag mester-tag">
                    <span class="status-dot mester-dot"></span>
                    Mester
                </span>
            </c:if>
            <c:if test="${sessionScope.isAdmin}">
                <span class="status-tag admin-tag">
                    <span class="status-dot admin-dot"></span>
                    Admin
                </span>
            </c:if>
        </div>
        
        <p><b>Username:</b> ${fn:escapeXml(sessionScope.username)}</p>
        <p><b>Email:</b> ${fn:escapeXml(sessionScope.email)}</p>
        <p><b>Telefon:</b> ${fn:escapeXml(sessionScope.telefon)}</p>
        <p><b>Nume:</b> ${fn:escapeXml(sessionScope.nume)}</p>
        <p><b>Prenume:</b> ${fn:escapeXml(sessionScope.prenume)}</p>

        <button id="editButton" onclick="toggleEditForm()">Editeaza datele</button>

        <div id="editForm" style="display:none;">
            <h3>Editeaza datele</h3>
            <form id="editProfileForm" method="post" action="updateProfile.jsp" enctype="multipart/form-data">
                <label for="editUsername">Username:</label>
                <input type="text" id="editUsername" name="username" value="${fn:escapeXml(sessionScope.username)}" disabled /><br>

                <label for="editEmail">Email:</label>
                <input type="email" id="editEmail" name="email" value="${fn:escapeXml(sessionScope.email)}" required /><br>

                <label for="editTelefon">Telefon:</label>
                <input type="tel" id="editTelefon" name="telefon" value="${fn:escapeXml(sessionScope.telefon)}" required /><br>

                <label for="editNume">Nume:</label>
                <input type="text" id="editNume" name="nume" value="${fn:escapeXml(sessionScope.nume)}" required /><br>

                <label for="editPrenume">Prenume:</label>
                <input type="text" id="editPrenume" name="prenume" value="${fn:escapeXml(sessionScope.prenume)}" required /><br>

                <label for="editPoza">Poza de profil:</label>
                <input type="file" id="editPoza" name="pozaProfil" accept="image/*"><br>

                <button type="button" id="saveButton" onclick="confirmChanges()">Salveaza modificarile</button>
            </form>
        </div>
    </div>

    <div class="right-panel">
        <c:choose>
            <c:when test="${sessionScope.tipCont eq 'Mester'}">
                <div class="panel-content">
                    <h2>Panou Mester</h2>
			        <div class="mester-buttons">
			            <button id="addAnnouncementBtn" onclick="showAnnouncementForm()">Adauga Anunt</button>
			            <button id="viewWorksBtn" onclick="showWorks()">Vizualizare Lucrari</button>
			            <button id="viewPostedBtn" onclick="showPostedAnnouncements()">Anunturile mele</button>
			            <c:if test="${sessionScope.tipCont eq 'Mester' and not profilHelper.hasVerifiedSpecialization(profilHelper.getIdMesterByUsername(sessionScope.username)) and not profilHelper.hasPendingVerification(profilHelper.getIdMesterByUsername(sessionScope.username))}">
						    <button id="verifyBtn" onclick="showVerificationForm()">Cerere Verificare</button>
						</c:if>
						<c:if test="${sessionScope.tipCont eq 'Mester' and (hasVerified or hasPending)}">
						    <button id="viewVerificationsBtn" onclick="showVerifications()">Cererile Mele</button>
						</c:if>
			        </div>
                    <div id="announcementForm" style="display:none;">
                        <h3>Adauga Anunt Nou</h3>
                        <form id="newAnnouncementForm" method="post" action="adaugareAnunt.jsp" enctype="multipart/form-data">                                
                            <label for="announcementCategory">Categorie:</label>
                            <select id="announcementCategory" name="category" required>
                                <option value="">-- Selectează o categorie --</option>
                                <c:forEach var="specializare" items="${specializari}">
                                    <option value="${fn:escapeXml(specializare)}">${fn:escapeXml(specializare)}</option>
                                </c:forEach>
                            </select><br>
                        
                            <label for="announcementTitle">Titlu:</label>
                            <input type="text" id="announcementTitle" name="title" required><br>
                            
                            <label for="announcementDesc">Descriere:</label>
                            <textarea id="announcementDesc" name="description" required></textarea><br>
                            
                            <label for="announcementPrice">Pret pe ora:</label>
                            <input type="text" id="announcementPrice" name="price" 
                                   pattern="[0-9]+([,\.][0-9]+)?" 
                                   title="Introduceți un număr valid (ex: 50 sau 50.5 sau 50,5)" 
                                   required><br>
                            
                            <label for="announcementAddress">Județ:</label>
                            <input type="text" id="announcementAddress" name="address" required><br>
                            
                            <label for="announcementPhotos">Poze (maxim 5):</label>
                            <input type="file" id="announcementPhotos" name="photos" multiple accept="image/*"><br>
                            
                            <div id="filePreview"></div>
                            
                            <button type="submit" class="submit-announcement">Publica Anunt</button>
                        </form>
                    </div>
                
					<div id="worksSection" style="display:none;">
					    <h3>Lucrările tale</h3>
					    
					    <div class="work-filters">
					        <button class="filter-btn active" data-status="all">Toate</button>
					        <button class="filter-btn" data-status="in asteptare">În așteptare</button>
					        <button class="filter-btn" data-status="activ">Active</button>
					        <button class="filter-btn" data-status="finalizat">Finalizate</button>
					        <button class="filter-btn" data-status="refuzat">Refuzate</button>
					    </div>
					    
					    <div class="works-list">
					        <c:forEach var="lucrare" items="${lucrari}">
					            <div class="work-card status-${fn:escapeXml(lucrare.status)}" data-status="${fn:escapeXml(lucrare.status)}">
					                <div class="work-header">
					                    <span class="work-id">#${fn:escapeXml(lucrare.idLucrare)}</span>
					                    <span class="work-status">${fn:escapeXml(lucrare.status)}</span>
					                </div>
					                <div class="work-details">
					                    <p><strong>Client:</strong> ${fn:escapeXml(lucrare.numeClient)}</p>
					                    <p><strong>Data început:</strong> 
					                        <c:choose>
					                            <c:when test="${not empty lucrare.dataInceput}">
					                                ${fn:escapeXml(lucrare.dataInceput)}
					                            </c:when>
					                            <c:otherwise>
					                                Nu a început
					                            </c:otherwise>
					                        </c:choose>
					                    </p>
					                    <p><strong>Data finalizare:</strong> 
					                        <c:choose>
					                            <c:when test="${not empty lucrare.dataFinalizare}">
					                                ${fn:escapeXml(lucrare.dataFinalizare)}
					                            </c:when>
					                            <c:otherwise>
					                                În curs
					                            </c:otherwise>
					                        </c:choose>
					                    </p>
					                    <p><strong>Preț:</strong> ${fn:escapeXml(lucrare.pretFinal)} RON</p>
					                    <p><strong>Anunț:</strong> ${fn:escapeXml(lucrare.titluAnunt)}</p>
					                </div>
					                <div class="work-actions">
					                    <c:choose>
					                        <c:when test="${lucrare.status eq 'in asteptare'}">
					                            <form method="post" action="updateLucrare.jsp" style="display:inline;">
					                                <input type="hidden" name="idLucrare" value="${fn:escapeXml(lucrare.idLucrare)}">
					                                <input type="hidden" name="status" value="activ">
					                                <button type="submit" class="action-btn accept-btn">Acceptă</button>
					                            </form>
					                            <form method="post" action="updateLucrare.jsp" style="display:inline;">
					                                <input type="hidden" name="idLucrare" value="${fn:escapeXml(lucrare.idLucrare)}">
					                                <input type="hidden" name="status" value="refuzat">
					                                <button type="submit" class="action-btn reject-btn">Refuză</button>
					                            </form>
					                        </c:when>
					                        <c:when test="${lucrare.status eq 'activ'}">
					                            <form method="post" action="updateLucrare.jsp" style="display:inline;">
					                                <input type="hidden" name="idLucrare" value="${fn:escapeXml(lucrare.idLucrare)}">
					                                <input type="hidden" name="status" value="finalizat">
					                                <button type="submit" class="action-btn complete-btn">Finalizează</button>
					                            </form>
					                        </c:when>
					                    </c:choose>
					                </div>
					            </div>
					        </c:forEach>
					    </div>
					</div>   
					       
			       <div id="postedAnnouncements" style="display:none;">
		            <h3>Anunturile mele</h3>
		            <div class="works-list">
		                <c:forEach var="anunt" items="${anunturiMester}">
		                    <div class="work-card">
		                        <div class="work-header">
		                            <span class="work-id">#${fn:escapeXml(anunt.idAnunt)}</span>
		                            <span class="work-status">${fn:escapeXml(anunt.status)}</span>
		                        </div>
		                        <div class="work-details">
		                            <p><strong>Titlu:</strong> ${fn:escapeXml(anunt.titlu)}</p>
		                            <p><strong>Pret/oră:</strong> ${fn:escapeXml(anunt.pret_ora)} RON</p>
		                            <p><strong>Data postării:</strong> ${fn:escapeXml(anunt.data_postarii)}</p>
		                            <p><strong>Categorie:</strong> ${fn:escapeXml(anunt.categorie)}</p>
		                        </div>
		                        <div class="work-actions">
		                            <form method="post" action="renewAnnouncement.jsp" style="display:inline;">
		                                <input type="hidden" name="idAnunt" value="${fn:escapeXml(anunt.idAnunt)}">
		                                <button type="submit" class="action-btn renew-btn">
		                                    <i class="fas fa-sync-alt"></i> Reactualizează
		                                </button>
		                            </form>
		                            <form method="post" action="deleteAnnouncement.jsp" style="display:inline;">
		                                <input type="hidden" name="idAnunt" value="${fn:escapeXml(anunt.idAnunt)}">
										<button type="button" class="action-btn delete-btn" onclick="confirmDelete(event, this)">
										    <i class="fas fa-trash-alt"></i> Șterge
										</button>
		                            </form>
		                        </div>
		                    </div>
		                </c:forEach>
		            </div>
		        </div>
		        
		        <c:set var="profilHelper" value="<%=new ProfilHelper()%>"/>
				<c:set var="idMester" value="${profilHelper.getIdMesterByUsername(sessionScope.username)}"/>
				<c:set var="specializariVerificate" value="${profilHelper.getSpecializariVerificate(idMester)}"/>
		        
				<div id="verificationForm" style="display:none;">
				    <h3>Cerere Verificare</h3>
				    <form id="newVerificationForm" method="post" action="verificareDocument.jsp" enctype="multipart/form-data">                                
				        <label for="verificationCategory">Specializare:</label>
				        <select id="verificationCategory" name="category" required>
				            <option value="">-- Selectează o categorie --</option>
				            <c:forEach var="entry" items="${specializariMap}">
				                <c:if test="${!specializariVerificate.containsKey(entry.key)}">
				                    <option value="${entry.key}">${fn:escapeXml(entry.value)}</option>
				                </c:if>
				            </c:forEach>
				        </select>
				        
				        <c:if test="${empty specializariVerificate}">
				            <p class="info-text">Nu ai nicio specializare verificată.</p>
				        </c:if>
				        
				        <br><label for="verificationDocument">Document justificativ:</label>
				        <input type="file" id="verificationDocument" name="document" accept=".pdf,.jpg,.jpeg,.png" required><br>
				        
				        <button type="submit" class="submit-verification">Trimite Cerere</button>
				    </form>
				    <iframe name="hiddenFrame" style="display:none;"></iframe>
				</div>

<div id="verificationsSection" style="display:none;">
    <h3>Cererile tale de verificare</h3>
    
    <div class="verifications-list">
        <c:set var="profilHelper" value="<%=new ProfilHelper()%>"/>
        <c:set var="idMester" value="${profilHelper.getIdMesterByUsername(sessionScope.username)}"/>
        <c:forEach var="verificare" items="${profilHelper.getMesterVerifications(idMester)}">
            <div class="verification-card status-${fn:toLowerCase(fn:escapeXml(verificare.status))}">
                <div class="verification-header">
                    <span class="verification-id">#${fn:escapeXml(verificare.id)}</span>
                    <span class="verification-status">${fn:escapeXml(verificare.status)}</span>
                    <c:if test="${not empty verificare.admin}">
                        <span class="verification-admin">Procesat de: ${fn:escapeXml(verificare.admin)}</span>
                    </c:if>
                </div>
                <div class="verification-details">
                    <p><strong>Specializare:</strong> ${fn:escapeXml(verificare.specializare)}</p>
                    <p><strong>Document:</strong> 
                        <a href="${fn:escapeXml(verificare.document)}" download>Descarcă document</a>
                    </p>
                </div>
                <div class="verification-actions">
                    <c:if test="${verificare.status eq 'In asteptare'}">
                        <form method="post" action="deleteVerification.jsp" style="display:inline;">
                            <input type="hidden" name="idVerificare" value="${fn:escapeXml(verificare.id)}">
                            <button type="submit" class="action-btn delete-btn">Șterge cererea</button>
                        </form>
                    </c:if>
                </div>
            </div>
        </c:forEach>
    </div>
</div>
		        
		        

                </div>
            </c:when>
			<c:otherwise>
			    <div class="panel-content">
			        <h2>Bine ai venit!</h2>
			        <p class="textclient">Aici vei putea vedea activitatea ta recenta si alte informatii relevante.</p>
			        
			        <c:if test="${sessionScope.tipCont eq 'Client'}">
			            <button id="viewAppointmentsBtn" onclick="showAppointments()">Vizualizează programările tale</button>
			            <c:if test="${sessionScope.tipCont eq 'Client' and sessionScope.isAdmin}">
						    <button id="adminVerifyBtn" onclick="showAdminVerifications()">Verifică Cereri</button>
						</c:if>
			            
			            <div id="appointmentsSection" style="display:none;">
			                <h3>Programările tale</h3>
			                
			                <div class="work-filters">
			                    <button class="filter-btn active" data-status="all">Toate</button>
			                    <button class="filter-btn" data-status="in asteptare">În așteptare</button>
			                    <button class="filter-btn" data-status="activ">Active</button>
			                    <button class="filter-btn" data-status="finalizat">Finalizate</button>
			                    <button class="filter-btn" data-status="refuzat">Refuzate</button>
			                </div>
			                
			                <div class="works-list">
			                    <c:forEach var="programare" items="${programari}">
			                        <div class="work-card status-${fn:escapeXml(programare.status)}" data-status="${fn:escapeXml(programare.status)}">
			                            <div class="work-header">
			                                <span class="work-id">#${fn:escapeXml(programare.idLucrare)}</span>
			                                <span class="work-status">${fn:escapeXml(programare.status)}</span>
			                            </div>
			                            <div class="work-details">
			                                <p><strong>Meșter:</strong> ${fn:escapeXml(programare.numeMester)}</p>
			                                <p><strong>Data început:</strong> 
			                                    <c:choose>
			                                        <c:when test="${not empty programare.dataInceput}">
			                                            ${fn:escapeXml(programare.dataInceput)}
			                                        </c:when>
			                                        <c:otherwise>
			                                            Nu a început
			                                        </c:otherwise>
			                                    </c:choose>
			                                </p>
			                                <p><strong>Data finalizare:</strong> 
			                                    <c:choose>
			                                        <c:when test="${not empty programare.dataFinalizare}">
			                                            ${fn:escapeXml(programare.dataFinalizare)}
			                                        </c:when>
			                                        <c:otherwise>
			                                            În curs
			                                        </c:otherwise>
			                                    </c:choose>
			                                </p>
			                                <p><strong>Preț:</strong> ${fn:escapeXml(programare.pretFinal)} RON</p>
			                                <p><strong>Serviciu:</strong> ${fn:escapeXml(programare.titluAnunt)}</p>
			                            </div>
			                            <div class="work-actions">
			                                <c:if test="${programare.status eq 'in asteptare'}">
			                                    <form method="post" action="updateLucrare.jsp" style="display:inline;">
			                                        <input type="hidden" name="idLucrare" value="${fn:escapeXml(programare.idLucrare)}">
			                                        <input type="hidden" name="status" value="refuzat">
			                                        <button type="submit" class="action-btn reject-btn">Anulează programarea</button>
			                                    </form>
			                                </c:if>
			                            </div>
			                        </div>
			                    </c:forEach>
			                </div>
			            </div>
			            
			            
<div id="adminVerificationsSection" style="display:none;">
    <h3>Cereri de verificare</h3>
    

    
    <div class="verifications-list">
        <c:set var="profilHelper" value="<%=new ProfilHelper()%>"/>
        <c:set var="currentAdmin" value="${sessionScope.username}"/>
        <c:forEach var="verificare" items="${profilHelper.getAllPendingVerifications()}">
            <div class="verification-card status-${fn:toLowerCase(fn:escapeXml(verificare.status))}" 
                 data-status="${fn:escapeXml(verificare.status)}"
                 data-admin="${fn:escapeXml(verificare.idAdmin)}">
                <div class="verification-header">
                    <span class="verification-id">#${fn:escapeXml(verificare.id)}</span>
                    <span class="verification-status">${fn:escapeXml(verificare.status)}</span>
                </div>
                <div class="verification-details">
                    <p><strong>Meșter:</strong> ${fn:escapeXml(verificare.nume)} ${fn:escapeXml(verificare.prenume)} (${fn:escapeXml(verificare.username)})</p>
                    <p><strong>Specializare:</strong> ${fn:escapeXml(verificare.specializare)}</p>
                    <p><strong>Document:</strong> 
                        <a href="${fn:escapeXml(verificare.document)}" download>Descarcă document</a>
                    </p>
                    <c:if test="${not empty verificare.idAdmin}">
                        <p><strong>Procesat de:</strong> ${fn:escapeXml(verificare.idAdmin)}</p>
                    </c:if>
                </div>
                <div class="verification-actions">
                         <c:if test="${verificare.status == null}">
                        <form method="post" action="processVerification.jsp" style="display:inline;">
                            <input type="hidden" name="idVerificare" value="${fn:escapeXml(verificare.id)}">
                            <input type="hidden" name="action" value="approve">
                            <button type="submit" class="action-btn accept-btn">Aprobă</button>
                        </form>
                        <form method="post" action="processVerification.jsp" style="display:inline;">
                            <input type="hidden" name="idVerificare" value="${fn:escapeXml(verificare.id)}">
                            <input type="hidden" name="action" value="reject">
                            <button type="submit" class="action-btn reject-btn">Refuză</button>
                        </form>
                    </c:if>
                </div>
            </div>
        </c:forEach>
    </div>
</div>



			        </c:if>
			    </div>
			</c:otherwise>
        </c:choose>
    </div>
</div>

<div id="confirmBox" class="confirm-box" style="display:none;">
    <p>Esti sigur ca vrei sa salvezi modificarile?</p>
    <button onclick="saveChanges()">Da</button>
    <button onclick="cancelChanges()">Nu</button>
</div>

<div class="overlay-blur" id="overlayBlur"></div>
<div id="confirmAnnouncementBox" class="confirm-box" style="display:none;">
    <p>Sigur doriți să adăugați acest anunț?</p>
    <button onclick="submitAnnouncementForm()">Da</button>
    <button onclick="cancelAnnouncement()">Nu</button>
</div>

<div id="deleteModal" class="modal" style="display:none;">
    <div class="modal-content">
        <p>Sigur doriți să ștergeți acest anunț?</p>
        <div class="modal-buttons">
            <button id="confirmDeleteBtn" class="modal-btn confirm-btn">Da</button>
            <button id="cancelDeleteBtn" class="modal-btn cancel-btn">Nu</button>
        </div>
    </div>
</div>

<%@ include file="footer.jsp" %>
<script>
// formularul temporar pana la send
let pendingForm = null;
let currentVisibleSection = null;

function toggleDropdown() {
    var dropdown = document.getElementById("dropdown-menu");
    dropdown.classList.toggle("show");
}

function toggleEditForm() {
    var form = document.getElementById("editForm");
    form.style.display = form.style.display === "none" ? "block" : "none";
}

function confirmChanges() {
    document.getElementById("confirmBox").style.display = "block";
}

function saveChanges() {
    document.getElementById("editProfileForm").submit();
}

function cancelChanges() {
    document.getElementById("confirmBox").style.display = "none";
}

function showAnnouncementForm() {
    toggleSection("announcementForm");
}

function showWorks() {
    toggleSection("worksSection", initFilters, () => sortWorks());
}

function showAppointments() {
    toggleSection("appointmentsSection", initFilters, () => sortWorks('#appointmentsSection .works-list'));
}

function showPostedAnnouncements() {
    toggleSection("postedAnnouncements");
}

function showVerificationForm() {
    toggleSection("verificationForm");
}

function showVerifications() {
    toggleSection("verificationsSection");
}

function showAdminVerifications() {
    toggleSection("adminVerificationsSection");
}

function toggleSection(sectionId, initFunc = null, afterFunc = null) {
    if (currentVisibleSection === sectionId) {
        document.getElementById(sectionId).style.display = "none";
        currentVisibleSection = null;
    } else {
        hideAllSections();
        document.getElementById(sectionId).style.display = "block";
        currentVisibleSection = sectionId;
        if (initFunc) initFunc();
        if (afterFunc) afterFunc();
    }
}

function hideAllSections() {
    const sections = [
        "announcementForm", 
        "worksSection", 
        "postedAnnouncements",
        "verificationForm",
        "verificationsSection",
        "adminVerificationsSection",
        "appointmentsSection"
    ];
    
    sections.forEach(id => {
        const element = document.getElementById(id);
        if (element) {
            element.style.display = "none";
        }
    });

    currentVisibleSection = null;
}

function prepareAnnouncementSubmission(event) {
    event.preventDefault();
    
    const priceInput = document.getElementById("announcementPrice");
    priceInput.value = priceInput.value.replace(",", ".");
    
    if (isNaN(priceInput.value) || parseFloat(priceInput.value) <= 0) {
        alert("Introduceți un preț valid mai mare decât 0");
        return;
    }
    
    const categorySelect = document.getElementById("announcementCategory");
    if (categorySelect.value === "") {
        alert("Selectați o categorie");
        return;
    }
    
    const photoInput = document.getElementById("announcementPhotos");
    if (photoInput.files.length > 5) {
        alert("Puteți încărca maxim 5 poze");
        return;
    }
    
    pendingForm = event.target;
    document.getElementById("confirmAnnouncementBox").style.display = "block";
    document.getElementById('overlayBlur').style.display = 'block';
    document.querySelector('.profile-container').classList.add('blur-background');
}

function submitAnnouncementForm() {
    if (pendingForm) {
        document.body.classList.remove('blur-background');
        document.getElementById('overlayBlur').style.display = 'none';
        pendingForm.submit();
    }
    hideAnnouncementConfirmation();
}

function cancelAnnouncement() {
    hideAnnouncementConfirmation();
}

function hideAnnouncementConfirmation() {
    document.getElementById("confirmAnnouncementBox").style.display = "none";
    document.getElementById('overlayBlur').style.display = 'none';
    document.querySelector('.profile-container').classList.remove('blur-background');
    pendingForm = null;
}

document.getElementById("announcementPhotos").addEventListener("change", function(e) {
    const previewContainer = document.getElementById("filePreview");
    previewContainer.innerHTML = "";
    
    const files = e.target.files;
    for (let i = 0; i < files.length && i < 5; i++) {
        const file = files[i];
        if (!file.type.match('image.*')) continue;
        
        const reader = new FileReader();
        reader.onload = function(e) {
            const previewItem = document.createElement("div");
            previewItem.className = 'filePreviewItem';
            
            const img = document.createElement("img");
            img.src = e.target.result;
            
            const removeBtn = document.createElement("button");
            removeBtn.className = 'removeBtn';
            removeBtn.innerHTML = '×';
            removeBtn.onclick = function() {
                previewItem.remove();
                const dataTransfer = new DataTransfer();
                const files = document.getElementById("announcementPhotos").files;
                for (let j = 0; j < files.length; j++) {
                    if (j !== i) {
                        dataTransfer.items.add(files[j]);
                    }
                }
                document.getElementById("announcementPhotos").files = dataTransfer.files;
            }; 
            previewItem.appendChild(img);
            previewItem.appendChild(removeBtn);
            previewContainer.appendChild(previewItem);
        }
        reader.readAsDataURL(file);
    }
});

window.onclick = function(event) {
    if (!event.target.matches('.profile-pic')) {
        var dropdowns = document.getElementsByClassName("dropdown-content");
        for (var i = 0; i < dropdowns.length; i++) {
            dropdowns[i].classList.remove("show");
        }
    }
}

document.getElementById("newAnnouncementForm").addEventListener("submit", prepareAnnouncementSubmission);

document.querySelectorAll('.filter-btn').forEach(btn => {
    btn.addEventListener('click', function() {
        document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
        this.classList.add('active');
        
        const status = this.dataset.status;
        const container = this.closest('.panel-content') ? 
            this.closest('.panel-content').querySelector('.works-list') : 
            document.querySelector('.works-list');
        filterWorks(status, container);
    });
});

function filterWorks(status, container) {
    if (!container) return;
    
    const allWorks = container.querySelectorAll('.work-card');
    
    allWorks.forEach(work => {
        if (status === 'all') {
            work.classList.remove('hidden');
        } else {
            if (work.dataset.status === status) {
                work.classList.remove('hidden');
            } else {
                work.classList.add('hidden');
            }
        }
    });
}

function sortWorks(containerSelector = '.works-list') {
    const worksList = document.querySelector(containerSelector);
    if (!worksList) return;
    
    const works = Array.from(worksList.querySelectorAll('.work-card'));
    
    const statusOrder = {
        'in asteptare': 1,
        'activ': 2,
        'finalizat': 3,
        'refuzat': 4
    };
    
    works.sort((a, b) => {
        const statusA = a.dataset.status;
        const statusB = b.dataset.status;
        
        if (statusOrder[statusA] !== statusOrder[statusB]) {
            return statusOrder[statusA] - statusOrder[statusB];
        }
        
        const dateA = a.querySelector('.work-details').textContent;
        const dateB = b.querySelector('.work-details').textContent;
        return new Date(dateB) - new Date(dateA);
    });
    
    works.forEach(work => worksList.appendChild(work));
}

function initFilters() {
    const mesterFilters = document.querySelectorAll('#worksSection .filter-btn');
    if (mesterFilters.length > 0) {
        mesterFilters.forEach(btn => {
            btn.addEventListener('click', function() {
                document.querySelectorAll('#worksSection .filter-btn').forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                filterWorks(this.dataset.status, document.querySelector('#worksSection .works-list'));
            });
        });
    }
    
    const clientFilters = document.querySelectorAll('#appointmentsSection .filter-btn');
    if (clientFilters.length > 0) {
        clientFilters.forEach(btn => {
            btn.addEventListener('click', function() {
                document.querySelectorAll('#appointmentsSection .filter-btn').forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                filterWorks(this.dataset.status, document.querySelector('#appointmentsSection .works-list'));
            });
        });
    }
}

let currentDeleteForm = null;

function confirmDelete(event, button) {
    event.preventDefault();
    currentDeleteForm = button.closest('form');
    document.getElementById('deleteModal').style.display = 'flex';
}

document.getElementById('confirmDeleteBtn').addEventListener('click', function() {
    if (currentDeleteForm) {
        const confirmInput = document.createElement('input');
        confirmInput.type = 'hidden';
        confirmInput.name = 'confirmDelete';
        confirmInput.value = 'true';
        currentDeleteForm.appendChild(confirmInput);
        
        currentDeleteForm.submit();
    }
    document.getElementById('deleteModal').style.display = 'none';
});

document.getElementById('cancelDeleteBtn').addEventListener('click', function() {
    document.getElementById('deleteModal').style.display = 'none';
    currentDeleteForm = null;
});

window.addEventListener('click', function(event) {
    const modal = document.getElementById('deleteModal');
    if (event.target === modal) {
        modal.style.display = 'none';
        currentDeleteForm = null;
    }
});

document.addEventListener('DOMContentLoaded', function() {
    initFilters();
    sortWorks();
    sortWorks('#appointmentsSection .works-list');
    sortWorks('#verificationsSection .verifications-list');
    sortWorks('#adminVerificationsSection .verifications-list');
});
</script>

</body>
</html>