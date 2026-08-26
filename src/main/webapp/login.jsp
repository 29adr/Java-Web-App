<%@ page import="helper.LoginHelper" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html lang="ro">
<head>
    <title>Login</title>
    <link rel="stylesheet" type="text/css" href="style/login.css">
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
        <h2>Autentificare</h2>

        <form action="login.jsp" method="post">
            <label>Username:</label>
            <input type="text" name="username" required>

            <label>Parola:</label>
            <input type="password" name="parola" required>

            <button type="submit">Login</button>
        </form>

        <div class="reset-link">
            <a href="resetareParola.jsp">Ai uitat parola?</a>
        </div>

        <div class="register-link">
            <span>Nu ai un cont? <a href="register.jsp">Inregistrează-te</a>.</span>
        </div>
        <% 
            String mesaj = "";
            if ("POST".equalsIgnoreCase(request.getMethod())) {
                String username = request.getParameter("username");
                String parola = request.getParameter("parola");
                if (username != null && parola != null) {
                    LoginHelper loginHelper = new LoginHelper();
                    if (loginHelper.verificaLogin(username, parola)) {
                       	request.getSession().setAttribute("username", username);

                        response.sendRedirect("index.jsp");
                    } else {
                        mesaj = "Username sau parola incorecta!";
                    }
                }
            }
        %>
        <% if (!mesaj.isEmpty()) { %>
            <p class="error"><%= mesaj %></p>
        <% } %>
    </div>
   	<%@ include file="footer.jsp" %>
</body>
</html>
