<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="helper.AnuntHelper" %>
<%@ page import="java.sql.SQLException" %>
<%
    String idAnunt = request.getParameter("idAnunt");
    String username = (String) session.getAttribute("username");
    
    if (username != null && idAnunt != null) {
        try {
            AnuntHelper anuntHelper = new AnuntHelper();
            boolean success = anuntHelper.deleteAnnouncement(idAnunt);
            
            if (success) {
                session.setAttribute("message", "Anunțul a fost șters cu succes!");
            } else {
                session.setAttribute("error", "Nu s-a putut șterge anunțul");
            }
        } catch (SQLException e) {
            session.setAttribute("error", "Eroare la ștergere: " + e.getMessage());
        }
    } else {
        session.setAttribute("error", "Parametri invalizi");
    }
    
    response.sendRedirect("profil.jsp");
%>