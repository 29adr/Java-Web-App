<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page import="helper.ProfilHelper" %>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Map"%>

<%
    String username = (String) session.getAttribute("username");
    if (username != null && "Mester".equals(session.getAttribute("tipCont"))) {
        ProfilHelper profilHelper = new ProfilHelper();
        int idMester = profilHelper.getIdMesterByUsername(username);
        List<Map<String, String>> verifications = profilHelper.getMesterVerifications(idMester);
        request.setAttribute("verifications", verifications);
    }
%>

<h3>Cererile tale de verificare</h3>
<div class="verifications-list">
    <c:choose>
        <c:when test="${not empty verifications}">
            <c:forEach var="verificare" items="${verifications}">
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
        </c:when>
        <c:otherwise>
            <p>Nu ai nicio cerere de verificare.</p>
        </c:otherwise>
    </c:choose>
</div>