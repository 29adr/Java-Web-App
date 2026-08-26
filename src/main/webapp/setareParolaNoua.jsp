<%@ page import="java.sql.*, java.time.*, org.mindrot.jbcrypt.BCrypt" %>
<%@ page import="database.DatabaseHelper" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html lang="ro">
<head>
    <title>Setare Parolă Nouă</title>
    <link rel="stylesheet" type="text/css" href="style/setareParolaNoua.css">
   	<link rel="icon" href="pics/icon.png">
   	<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
</head>
<body>
    <header>
		<a href="index.jsp">
		    <img src="pics/logo.png" alt="Logo" class="logo">
		</a>
    </header>

    <div class="password-container">
        <h2>Setează o parolă nouă</h2>
        <%
            String token = request.getParameter("token");
            String mesaj = "";
            boolean valid = false;
            boolean success = false;
            String email = "";

            if ("POST".equalsIgnoreCase(request.getMethod())) {
                String parolaNoua = request.getParameter("parola");
                if (parolaNoua != null && !parolaNoua.isEmpty()) {
                    try (Connection conn = new DatabaseHelper().getConnection()) {
                        PreparedStatement stmt = conn.prepareStatement(
                            "SELECT email FROM conturi WHERE reset_token = ? AND reset_token_expirare > NOW()");
                        stmt.setString(1, token);
                        ResultSet rs = stmt.executeQuery();

                        if (rs.next()) {
                            email = rs.getString("email");
                            String hashed = BCrypt.hashpw(parolaNoua, BCrypt.gensalt());
                            PreparedStatement update = conn.prepareStatement(
                                "UPDATE conturi SET parola = ?, reset_token = NULL, reset_token_expirare = NULL WHERE email = ?");
                            update.setString(1, hashed);
                            update.setString(2, email);
                            update.executeUpdate();
                            mesaj = "Parola a fost resetată cu succes!";
                            success = true;
                        } else {
                            mesaj = "Token invalid sau expirat.";
                        }
                    } catch (Exception e) {
                        mesaj = "Eroare la salvarea noii parole: " + e.getMessage();
                    }
                }
            }

            // verificare token pentru get
            if (token != null && !"POST".equalsIgnoreCase(request.getMethod())) {
                try (Connection conn = new DatabaseHelper().getConnection()) {
                    PreparedStatement stmt = conn.prepareStatement(
                        "SELECT email, reset_token_expirare FROM conturi WHERE reset_token = ?");
                    stmt.setString(1, token);
                    ResultSet rs = stmt.executeQuery();

                    if (rs.next()) {
                        Timestamp expirare = rs.getTimestamp("reset_token_expirare");
                        if (expirare != null && expirare.toInstant().isAfter(Instant.now())) {
                            valid = true;
                            email = rs.getString("email");
                        } else {
                            mesaj = "Linkul de resetare a expirat.";
                        }
                    } else {
                        mesaj = "Token invalid.";
                    }
                } catch (Exception e) {
                    mesaj = "Eroare la verificare token: " + e.getMessage();
                }
            }
        %>

        <% if (valid && !success) { %>
            <form method="post" action="setareParolaNoua.jsp?token=<%= token %>">
                <label for="parola">Parolă nouă:</label>
                <input type="password" name="parola" id="parola" required minlength="6">
                <button type="submit">Salvează parola</button>
            </form>
        <% } %>

        <% if (!mesaj.isEmpty()) { %>
            <div class="message-box <%= success ? "success" : "error" %>">
                <%= mesaj %>
                <% if (success) { %>
                    <p><a href="login.jsp">Mergi la pagina de autentificare</a></p>
                <% } %>
            </div>
        <% } %>
    </div>

	<%@ include file="footer.jsp" %>
</body>
</html>