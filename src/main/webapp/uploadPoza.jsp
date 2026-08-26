<%@ page import="java.io.*, java.util.*, java.sql.*" %>
<%@ page import="javax.servlet.*, javax.servlet.http.*" %>
<%@ page import="org.apache.commons.fileupload.*, org.apache.commons.fileupload.disk.*, org.apache.commons.fileupload.servlet.*" %>
<%@ page import="org.apache.commons.io.FilenameUtils" %>
<%@ page import="database.DatabaseHelper" %>
<%@ page import="helper.ProfilHelper" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<html>
<head>
    <title>Incarca Poza Profil</title>
</head>
<body>
<%
    HttpSession sessionUpload = request.getSession();
    String username = (String) sessionUpload.getAttribute("username");

    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    boolean isMultipart = ServletFileUpload.isMultipartContent(request);
    if (isMultipart) {
        DiskFileItemFactory factory = new DiskFileItemFactory();
        ServletFileUpload upload = new ServletFileUpload(factory);

        try {
            List<FileItem> items = upload.parseRequest(request);
            for (FileItem item : items) {
                if (!item.isFormField() && item.getFieldName().equals("poza")) {
                    String ext = FilenameUtils.getExtension(item.getName());
                    String fileName = "profile_" + username + "." + ext;

                    String uploadPath = application.getRealPath("/") + "pics";
                    //System.out.println("Calea aplicației: " + uploadPath);
                    //System.out.println("Calea completă a fișierului: " + uploadPath + File.separator + fileName);

                    File uploadDir = new File(uploadPath);
                    if (!uploadDir.exists()) uploadDir.mkdirs();

                    File oldFile = new File(uploadPath + File.separator + "profile_" + username + "." + ext);
                    if (oldFile.exists()) {
                        oldFile.delete();
                        System.out.println("Fișierul vechi a fost șters: " + oldFile.getAbsolutePath());
                    }

                    File uploadedFile = new File(uploadPath + File.separator + fileName);
                    item.write(uploadedFile);

                    String dbPath = "pics/" + fileName;

                    ProfilHelper profilHelper = new ProfilHelper();
					profilHelper.actualizeazaPozaProfil(username, dbPath);

                    response.sendRedirect("index.jsp");
                    return;
                }
            }
        } catch (Exception e) {
            out.println("<p style='color:red;'>Eroare la upload: " + e.getMessage() + "</p>");
        }
    }
%>

<h2>Incarca o noua poza de profil</h2>
<form method="post" enctype="multipart/form-data">
    <input type="file" name="poza" accept="image/*" required>
    <button type="submit">Incarca</button>
</form>
</body>
</html>
