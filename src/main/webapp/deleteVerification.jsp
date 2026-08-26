<%@ page import="helper.ProfilHelper" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String idVerificareStr = request.getParameter("idVerificare");
    if (idVerificareStr == null) {
        session.setAttribute("error", "Parametru invalid!");
        response.sendRedirect("profil.jsp");
        return;
    }

    try {
        int idVerificare = Integer.parseInt(idVerificareStr);
        ProfilHelper profilHelper = new ProfilHelper();
        boolean success = profilHelper.deleteVerification(idVerificare);
        
        if (success) {
            session.setAttribute("message", "Cererea a fost ștearsă!");
        } else {
            session.setAttribute("error", "Eroare la ștergerea cererii!");
        }
    } catch (NumberFormatException e) {
        session.setAttribute("error", "ID invalid!");
    }
    
    response.sendRedirect("profil.jsp");
%>