<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="helper.AnuntHelper" %>
<%@ page import="java.sql.SQLException" %>
<%
    String idAnunt = request.getParameter("idAnunt");
    String username = (String) session.getAttribute("username");
    
    if (username != null && idAnunt != null) {
        try {
            AnuntHelper anuntHelper = new AnuntHelper();
            boolean success = anuntHelper.renewAnnouncement(idAnunt);
            
            if (success) {
                session.setAttribute("message", "Anunțul a fost reactualizat cu succes!");
            } else {
                session.setAttribute("error", "Nu s-a putut reactualiza anunțul");
            }
        } catch (SQLException e) {
            session.setAttribute("error", "Eroare la reactualizare: " + e.getMessage());
        }
    } else {
        session.setAttribute("error", "Parametri invalizi");
    }
    
    response.sendRedirect("profil.jsp");
%>