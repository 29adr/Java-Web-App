<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page import="helper.ProfilHelper" %>

<%
    ProfilHelper profilHelper = new ProfilHelper();
    request.setAttribute("verifications", profilHelper.getAllPendingVerifications());
%>

<h3>Cereri de verificare</h3>
<div class="verification-filters">
    <button class="filter-btn active" data-status="all">Toate</button>
    <button class="filter-btn" data-status="În așteptare">În așteptare</button>
    <button class="filter-btn" data-status="Aprobat">Aprobate</button>
    <button class="filter-btn" data-status="Refuzat">Refuzate</button>
</div>

<div class="verifications-list">
    <c:choose>
        <c:when test="${not empty verifications}">
            <c:forEach var="verificare" items="${verifications}">
	            <div class="verification-card status-${fn:toLowerCase(fn:escapeXml(verificare.status))}" data-status="${fn:escapeXml(verificare.status)}">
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
	                </div>
	                <div class="verification-actions">
	                    <c:if test="${verificare.status eq 'În așteptare'}">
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
	                    <c:if test="${verificare.status ne 'În așteptare'}">
	                        <form method="post" action="deleteVerification.jsp" style="display:inline;">
	                            <input type="hidden" name="idVerificare" value="${fn:escapeXml(verificare.id)}">
	                            <button type="submit" class="action-btn delete-btn">Șterge</button>
	                        </form>
	                    </c:if>
	                </div>
	            </div>
            </c:forEach>
        </c:when>
        <c:otherwise>
            <p>Nu există cereri de verificare.</p>
        </c:otherwise>
    </c:choose>
</div>