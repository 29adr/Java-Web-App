<%@ page import="java.io.*, java.util.*" %>
<%@ page import="org.apache.commons.fileupload.*, org.apache.commons.fileupload.disk.*, org.apache.commons.fileupload.servlet.*" %>
<%@ page import="org.apache.commons.io.FilenameUtils" %>
<%@ page import="helper.ProfilHelper" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    HttpSession sessionUpdate = request.getSession();
    String username = (String) sessionUpdate.getAttribute("username");

    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String email = null, telefon = null, nume = null, prenume = null;
    String pozaPath = null;

    boolean isMultipart = ServletFileUpload.isMultipartContent(request);
    if (isMultipart) {
        DiskFileItemFactory factory = new DiskFileItemFactory();
        ServletFileUpload upload = new ServletFileUpload(factory);

        try {
            List<FileItem> items = upload.parseRequest(request);
            for (FileItem item : items) {
                if (item.isFormField()) {
                    switch (item.getFieldName()) {
                        case "email": email = item.getString("UTF-8"); break;
                        case "telefon": telefon = item.getString("UTF-8"); break;
                        case "nume": nume = item.getString("UTF-8"); break;
                        case "prenume": prenume = item.getString("UTF-8"); break;
                    }
                } else if ("pozaProfil".equals(item.getFieldName()) && item.getSize() > 0) {
                    String ext = FilenameUtils.getExtension(item.getName());
                    String fileName = "profile_" + username + "." + ext;
                    String uploadPath = application.getRealPath("/") + "pics";

                    File dir = new File(uploadPath);
                    if (!dir.exists()) dir.mkdirs();

                    File uploadedFile = new File(uploadPath + File.separator + fileName);
                    item.write(uploadedFile);

                    pozaPath = "pics/" + fileName;
                }
            }

            // update date in db
            ProfilHelper profilHelper = new ProfilHelper();
            profilHelper.updateUserData(username, email, telefon, nume, prenume);
            if (pozaPath != null) {
                profilHelper.actualizeazaPozaProfil(username, pozaPath);
            }

            // actualizare sesiune
            sessionUpdate.setAttribute("email", email);
            sessionUpdate.setAttribute("telefon", telefon);
            sessionUpdate.setAttribute("nume", nume);
            sessionUpdate.setAttribute("prenume", prenume);
            if (pozaPath != null) {
                sessionUpdate.setAttribute("pozaProfil", pozaPath);
            }
            response.sendRedirect("profil.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            out.println("<p style='color:red;'>Eroare la actualizare: " + e.getMessage() + "</p>");
        }
    }
%>