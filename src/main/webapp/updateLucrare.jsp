<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="helper.AnuntHelper" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%
    String idLucrare = request.getParameter("idLucrare");
    String status = request.getParameter("status");
    String username = (String) session.getAttribute("username");
    
    if (username != null && idLucrare != null && status != null) {
        try {
            AnuntHelper anuntHelper = new AnuntHelper();
            boolean success;
            
            // doar actualizam statusul pentru anulare, fara a modifica datele
            success = anuntHelper.updateLucrareStatus(idLucrare, status, null, null, username);
            
            if (success) {
                session.setAttribute("message", "Statusul lucrării a fost actualizat cu succes!");
            } else {
                session.setAttribute("error", "Nu aveți permisiunea să actualizați această lucrare");
            }
        } catch (SQLException e) {
            session.setAttribute("error", "Eroare la actualizarea statusului: " + e.getMessage());
        }
    } else {
        session.setAttribute("error", "Parametri invalizi");
    }
    
    response.sendRedirect("profil.jsp");
%>