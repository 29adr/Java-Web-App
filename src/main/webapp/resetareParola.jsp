<%@ page import="helper.ResetPasswordHelper" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html lang="ro">
<head>
    <title>Resetare Parolă</title>
    <link rel="stylesheet" type="text/css" href="style/resetareParola.css">
   	<link rel="icon" href="pics/icon.png">
 	<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
</head>
<body>
    <header>
		<a href="index.jsp">
		    <img src="pics/logo.png" alt="Logo" class="logo">
		</a>
        <a href="index.jsp" class="home-button"><i class="fa-solid fa-house"></i> Home</a>
    </header>

    <div class="reset-container">
        <h2>Resetare parolă</h2>
        <form method="post" action="resetareParola.jsp">
            <label for="email">Email:</label>
            <input type="email" name="email" id="email" required>
            <button type="submit">Trimite link de resetare</button>
        </form>

        <%
            String mesaj = "";
            String messageClass = "";
            boolean redirect = false;

            if ("POST".equalsIgnoreCase(request.getMethod())) {
                String email = request.getParameter("email");
                ResetPasswordHelper helper = new ResetPasswordHelper();
                if (helper.trimiteLinkResetare(email)) {
                    mesaj = "Un link de resetare a fost trimis la adresa ta de email. Vei fi redirecționat către pagina de autentificare în 5 secunde...";
                    messageClass = "message success";
                    redirect = true;
                } else {
                    mesaj = "Adresa de email nu a fost găsită în sistem.";
                    messageClass = "message error";
                }
            }
        %>

        <% if (!mesaj.isEmpty()) { %>
            <p class="<%= messageClass %>"><%= mesaj %></p>
            <% if (redirect) { %>
                <script type="text/javascript">
                    setTimeout(function() {
                        window.location.href = "login.jsp";
                    }, 5000);
                </script>
            <% } %>
        <% } %>
    </div>

	<%@ include file="footer.jsp" %>
</body>
</html>