<%@ page import="helper.AnuntHelper" %>
<%@ page import="org.apache.commons.fileupload.FileItem" %>
<%@ page import="org.apache.commons.fileupload.disk.DiskFileItemFactory" %>
<%@ page import="org.apache.commons.fileupload.servlet.ServletFileUpload" %>
<%@ page import="java.util.List" %>
<%@ page import="java.io.File" %>

<%
String uploadPath = getServletContext().getRealPath("") + File.separator + "uploads" + File.separator + "anunturi";

File uploadDir = new File(uploadPath);
if (!uploadDir.exists()) {
    uploadDir.mkdirs();
}

if (ServletFileUpload.isMultipartContent(request)) {
    DiskFileItemFactory factory = new DiskFileItemFactory();
    factory.setSizeThreshold(1024 * 1024); // 1MB buffer
    factory.setRepository(new File(System.getProperty("java.io.tmpdir")));
    
    ServletFileUpload upload = new ServletFileUpload(factory);
    upload.setSizeMax(10 * 1024 * 1024); // 10MB max
    
    try {
        List<FileItem> formItems = upload.parseRequest(request);
        String titlu = null, descriere = null, judet = null, categoria = null;
        double pretOra = 0;
        List<FileItem> fileItems = new java.util.ArrayList<>();
        

        for (FileItem item : formItems) {
            if (item.isFormField()) {
                String fieldName = item.getFieldName();
                String fieldValue = item.getString("UTF-8");
                
                switch (fieldName) {
                    case "title":
                        titlu = fieldValue;
                        break;
                    case "description":
                        descriere = fieldValue;
                        break;
                    case "price":
                        pretOra = Double.parseDouble(fieldValue.replace(",", "."));
                        break;
                    case "address":
                        judet = fieldValue;
                        break;
                    case "category":
                        categoria = fieldValue;
                        break;
                }
            } else {
                if (!item.getName().isEmpty()) {
                    fileItems.add(item);
                }
            }
        }
        
     
        if (fileItems.size() > 5) {
            session.setAttribute("error", "Puteti incarca maxim 5 poze.");
            response.sendRedirect("profil.jsp");
            return;
        }
        
  
        if (categoria == null || categoria.isEmpty()) {
            session.setAttribute("error", "Selectati o categorie.");
            response.sendRedirect("profil.jsp");
            return;
        }
        
        
        AnuntHelper anuntHelper = new AnuntHelper();
        String username = (String) session.getAttribute("username");
        boolean success = anuntHelper.adaugaAnunt(titlu, descriere, pretOra, username, judet, fileItems, uploadPath, categoria);
        
        if (success) {
            session.setAttribute("message", "Anuntul a fost adaugat cu succes!");
        } else {
            session.setAttribute("error", "A aparut o eroare la adaugarea anuntului.");
        }
        
    } catch (Exception ex) {
        session.setAttribute("error", "Eroare la incarcarea fisierelor: " + ex.getMessage());
    }
} else {
    session.setAttribute("error", "Formularul trebuie sa fie multipart/form-data.");
}

response.sendRedirect("profil.jsp");
%>