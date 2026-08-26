<%@ page import="java.io.*, java.util.*, java.sql.*" %>
<%@ page import="javax.servlet.*, javax.servlet.http.*" %>
<%@ page import="org.apache.commons.fileupload.*, org.apache.commons.fileupload.disk.*, org.apache.commons.fileupload.servlet.*" %>
<%@ page import="org.apache.commons.io.FilenameUtils" %>
<%@ page import="database.DatabaseHelper" %>
<%@ page import="helper.ProfilHelper" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    HttpSession sessionUpload = request.getSession();
    String username = (String) sessionUpload.getAttribute("username");
    String tipCont = (String) sessionUpload.getAttribute("tipCont");

    if (username == null || !"Mester".equals(tipCont)) {
        response.sendRedirect("login.jsp");
        return;
    }

    ProfilHelper profilHelper = new ProfilHelper();
    int idMester = profilHelper.getIdMesterByUsername(username);

    boolean isMultipart = ServletFileUpload.isMultipartContent(request);
    if (isMultipart) {
        DiskFileItemFactory factory = new DiskFileItemFactory();
        ServletFileUpload upload = new ServletFileUpload(factory);

        try {
            Map<String, String> fields = new HashMap<>();
            String documentPath = null;
            
            List<FileItem> items = upload.parseRequest(request);
            for (FileItem item : items) {
                if (item.isFormField()) {
                    fields.put(item.getFieldName(), item.getString("UTF-8"));
                } else if (item.getFieldName().equals("document")) {
                    String ext = FilenameUtils.getExtension(item.getName());
                    String fileName = "verify_" + username + "_" + System.currentTimeMillis() + "." + ext;

                    String uploadPath = application.getRealPath("/") + "docs";
                    File uploadDir = new File(uploadPath);
                    if (!uploadDir.exists()) uploadDir.mkdirs();

                    File uploadedFile = new File(uploadPath + File.separator + fileName);
                    item.write(uploadedFile);

                    documentPath = "docs/" + fileName;
                }
            }

            if (documentPath != null && fields.containsKey("category")) {
                try {
                    int idSpecializare = Integer.parseInt(fields.get("category"));
                    boolean success = profilHelper.submitVerification(idMester, idSpecializare, documentPath);
                    
                    if (success) {
                        session.setAttribute("message", "Cererea de verificare a fost trimisă cu succes!");
                    } else {
                        session.setAttribute("error", "Eroare la trimiterea cererii!");
                    }
                } catch (NumberFormatException e) {
                    session.setAttribute("error", "Specializare invalidă selectată!");
                }
            }
        } catch (Exception e) {
            session.setAttribute("error", "Eroare la upload: " + e.getMessage());
        }
    }
    response.sendRedirect("profil.jsp");
%>