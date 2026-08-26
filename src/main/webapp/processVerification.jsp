<%@ page import="helper.ProfilHelper" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String username = (String) session.getAttribute("username");
    boolean isAdmin = Boolean.TRUE.equals(session.getAttribute("isAdmin"));
    
    if (username == null || !isAdmin) {
        response.sendRedirect("login.jsp");
        return;
    }

    String idVerificareStr = request.getParameter("idVerificare");
    String action = request.getParameter("action");
    
    if (idVerificareStr == null || action == null) {
        session.setAttribute("error", "Parametri invalizi!");
        response.sendRedirect("profil.jsp");
        return;
    }

    try {
        int idVerificare = Integer.parseInt(idVerificareStr);
        int idAdmin = new ProfilHelper().getIdAdminByUsername(username);
        
        ProfilHelper profilHelper = new ProfilHelper();
        boolean success = profilHelper.processVerification(idVerificare, action, idAdmin);
        
        if (success) {
            session.setAttribute("message", "Cererea a fost procesată cu succes!");
        } else {
            session.setAttribute("error", "Eroare la procesarea cererii!");
        }
    } catch (NumberFormatException e) {
        session.setAttribute("error", "ID invalid!");
    }
    
    response.sendRedirect("profil.jsp");
%>