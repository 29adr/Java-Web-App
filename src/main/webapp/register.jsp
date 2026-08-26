<%@ page import="helper.RegisterHelper" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="org.apache.commons.text.StringEscapeUtils" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<html lang="ro">
<head>
    <title>Register</title>
    <link rel="stylesheet" type="text/css" href="style/register.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
   	<link rel="icon" href="pics/icon.png">
</head>
<body>
<header>
	<a href="index.jsp">
	    <img src="pics/logo.png" alt="Logo" class="logo">
	</a>
    <a href="index.jsp" class="home-button"><i class="fa-solid fa-house"></i> Home</a>
</header>

<div class="login-container">
<form action="register.jsp" method="post">
    <h2>Creare cont</h2>

    <label for="tipCont">Tip cont:</label>
    <select name="tipCont" id="tipCont" required>
        <option value="Client">Client</option>
        <option value="Mester">Mester</option>
    </select>

    <label for="username">Username:</label>
    <input type="text" name="username" id="username" required>

    <label for="nume">Nume:</label>
    <input type="text" name="nume" id="nume" required>

    <label for="prenume">Prenume:</label>
    <input type="text" name="prenume" id="prenume" required>

    <label for="email">Email:</label>
    <input type="email" name="email" id="email" required>

    <label for="parola">Parola:</label>
    <input type="password" name="parola" id="parola" required>

    <label for="telefon">Telefon:</label>
    <input type="text" name="telefon" id="telefon" required>

    <label for="judet">Judet:</label>
    <input type="text" name="judet" id="judet" required>

    <label for="localitate">Localitate:</label>
    <input type="text" name="localitate" id="localitate" required>

    <label for="strada">Strada:</label>
    <input type="text" name="strada" id="strada" required>

    <button type="submit">Inregistreaza-te</button>
</form>

<div class="reset-link">
    Ai deja cont? <a href="login.jsp">Autentifica-te</a>
</div>

<%
    String mesaj = "";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String username = request.getParameter("username");
        String nume = request.getParameter("nume");
        String prenume = request.getParameter("prenume");
        String email = request.getParameter("email");
        String parola = request.getParameter("parola");
        String telefon = request.getParameter("telefon");
        String judet = request.getParameter("judet");
        String localitate = request.getParameter("localitate");
        String strada = request.getParameter("strada");
        String tipCont = request.getParameter("tipCont");

        if (username != null && parola != null) {
            RegisterHelper registerHelper = new RegisterHelper();
            if (registerHelper.usernameExista(username)) {
                mesaj = "Username-ul exista deja!";
            } else if (registerHelper.emailExista(email)) {
                mesaj = "Acest email este deja utilizat!";
            } else {
                boolean succes = registerHelper.inregistrareCont(
                        username, nume, prenume, email, parola,
                        telefon, judet, localitate, strada, tipCont);
                if (succes) {
                    request.getSession().setAttribute("username", username);
                    response.sendRedirect("index.jsp");
                    return;
                } else {
                    mesaj = "Eroare la inregistrare! Incearca din nou.";
                }
            }
        }
        request.setAttribute("mesaj", mesaj);
    }
%>

<c:if test="${not empty mesaj}">
    <p class="error">${fn:escapeXml(mesaj)}</p>
</c:if>

</div>

<%@ include file="footer.jsp" %>

</body>
</html>
