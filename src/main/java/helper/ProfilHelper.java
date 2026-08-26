package helper;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import database.DatabaseHelper;

public class ProfilHelper {

    private DatabaseHelper dbHelper;

    public ProfilHelper() {
        dbHelper = new DatabaseHelper();
    }

    public boolean updateEmail(String username, String newEmail) {
        Connection connection = null;
        PreparedStatement statement = null;
        
        try {
            connection = dbHelper.getConnection();
            String query = "UPDATE conturi SET email = ? WHERE username = ?";
            statement = connection.prepareStatement(query);
            statement.setString(1, newEmail);
            statement.setString(2, username);
            int rowsAffected = statement.executeUpdate();
            
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            dbHelper.closeConnections(connection, statement, null);
        }
    }
    
    public String getAccountType(String username) {
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement("SELECT tipCont FROM conturi WHERE username = ?");
            stmt.setString(1, username);
            rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getString("tipCont").toLowerCase(); 
            }
            return "";
        } catch (SQLException e) {
            e.printStackTrace();
            return "";
        } finally {
            dbHelper.closeConnections(conn, stmt, rs);
        }
    }

    public String[] getUserData(String username) {
        String[] data = new String[4]; // email, telefon, nume, prenume
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement("SELECT idCont, email, telefon, tipCont FROM conturi WHERE username = ?");
            stmt.setString(1, username);
            rs = stmt.executeQuery();

            if (rs.next()) {
                int idCont = rs.getInt("idCont");
                data[0] = rs.getString("email");
                data[1] = rs.getString("telefon");
                String tipCont = rs.getString("tipCont");

                if ("client".equalsIgnoreCase(tipCont)) {
                    try (PreparedStatement clientStmt = conn.prepareStatement(
                        "SELECT nume, prenume FROM clienti WHERE idCont = ?")) {
                        clientStmt.setInt(1, idCont);
                        try (ResultSet clientRs = clientStmt.executeQuery()) {
                            if (clientRs.next()) {
                                data[2] = clientRs.getString("nume");
                                data[3] = clientRs.getString("prenume");
                            }
                        }
                    }
                } else if ("mester".equalsIgnoreCase(tipCont)) {
                    try (PreparedStatement mesterStmt = conn.prepareStatement(
                        "SELECT nume, prenume FROM mesteri WHERE idCont = ?")) {
                        mesterStmt.setInt(1, idCont);
                        try (ResultSet mesterRs = mesterStmt.executeQuery()) {
                            if (mesterRs.next()) {
                                data[2] = mesterRs.getString("nume");
                                data[3] = mesterRs.getString("prenume");
                            }
                        }
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            dbHelper.closeConnections(conn, stmt, rs);
        }
        return data;
    }

    public String getPozaProfil(String username) {
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        String pozaProfil = "pics/default-profile.png";
        
        try {
            connection = dbHelper.getConnection();
            String sql = "SELECT c.poza_profil FROM conturi c WHERE c.username = ?";
            statement = connection.prepareStatement(sql);
            statement.setString(1, username);
            resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                pozaProfil = resultSet.getString("poza_profil");
                if (pozaProfil == null || pozaProfil.trim().isEmpty()) {
                    pozaProfil = "pics/default-profile.png";
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.err.println("Eroare la obtinerea pozei de profil pentru utilizatorul: " + username);
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return pozaProfil;
    }
    
    public void updateUserData(String username, String email, String telefon, String nume, String prenume) {
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement("SELECT idCont, tipCont FROM conturi WHERE username = ?");
            stmt.setString(1, username);
            rs = stmt.executeQuery();
            
            if (!rs.next()) {
                throw new SQLException("Utilizatorul nu a fost gasit");
            }
            
            int idCont = rs.getInt("idCont");
            String accountType = rs.getString("tipCont").toLowerCase();
            
            stmt.close();
            stmt = conn.prepareStatement("UPDATE conturi SET email = ?, telefon = ? WHERE idCont = ?");
            stmt.setString(1, email);
            stmt.setString(2, telefon);
            stmt.setInt(3, idCont);
            stmt.executeUpdate();
            
            if ("client".equals(accountType)) {
                stmt = conn.prepareStatement("UPDATE clienti SET nume = ?, prenume = ? WHERE idCont = ?");
            } else if ("mester".equals(accountType)) {
                stmt = conn.prepareStatement("UPDATE mesteri SET nume = ?, prenume = ? WHERE idCont = ?");
            } else {
                throw new SQLException("Tip de cont necunoscut: " + accountType);
            }
            
            stmt.setString(1, nume);
            stmt.setString(2, prenume);
            stmt.setInt(3, idCont);
            stmt.executeUpdate();
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            dbHelper.closeConnections(conn, stmt, rs);
        }
    }
    
    public void actualizeazaPozaProfil(String username, String dbPath) throws SQLException {
    	DatabaseHelper dbHelper = new DatabaseHelper();
    	Connection connection = null;
    	PreparedStatement statement = null;
    	try {
    		connection = dbHelper.getConnection();
            statement = connection.prepareStatement("UPDATE conturi SET poza_profil = ? WHERE username = ?");
            statement.setString(1, dbPath);
            statement.setString(2, username);
            statement.executeUpdate();
        } catch (SQLException e){
        	e.printStackTrace();
        } finally {
        	dbHelper.closeConnections(connection, statement, null);
        }
    }
    
    public String getTipCont(String username) {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
    	String tipCont = null;
        try {
        	connection = dbHelper.getConnection();
            statement = connection.prepareStatement("SELECT tipCont FROM conturi WHERE username = ?");
            statement.setString(1, username);
            resultSet = statement.executeQuery();
            if (resultSet.next()) {
                tipCont = resultSet.getString("tipCont");
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
        	dbHelper.closeConnections(connection, statement, resultSet);
        }
        return tipCont;
    }
    
    public boolean isAdmin(String username) throws SQLException {
    	DatabaseHelper dbHelper = new DatabaseHelper();
        String sql = "SELECT COUNT(*) FROM admini a " +
                     "JOIN conturi c ON a.idCont = c.idCont " +
                     "JOIN clienti cl ON c.idCont = cl.idCont " +
                     "WHERE c.username = ?";
        
        try (Connection conn = dbHelper.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, username);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }
    
    
    
  

    public boolean hasVerifiedSpecialization(int idMester) {
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement("SELECT COUNT(*) FROM mesteri_specializari WHERE idMester = ? AND aprobat = 'Y'");
            stmt.setInt(1, idMester);
            rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
            return false;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            dbHelper.closeConnections(conn, stmt, rs);
        }
    }

    public boolean hasPendingVerification(int idMester) {
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement("SELECT COUNT(*) FROM mesteri_specializari WHERE idMester = ? AND aprobat IS NULL");
            stmt.setInt(1, idMester);
            rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
            return false;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            dbHelper.closeConnections(conn, stmt, rs);
        }
    }

    public List<Map<String, String>> getMesterVerifications(int idMester) {
        List<Map<String, String>> verifications = new ArrayList<>();
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement(
                "SELECT ms.idMesterSpecializare, s.denumire as specializare, ms.document, ms.aprobat, " +
                "a.username as adminUsername FROM mesteri_specializari ms " +
                "JOIN specializari s ON ms.idSpecializare = s.idSpecializare " +
                "LEFT JOIN admini ad ON ms.idAdmin = ad.idAdmin " +
                "LEFT JOIN conturi a ON ad.idCont = a.idCont " +
                "WHERE ms.idMester = ? ORDER BY ms.idMesterSpecializare DESC");
            stmt.setInt(1, idMester);
            rs = stmt.executeQuery();
            
            while (rs.next()) {
                Map<String, String> verification = new HashMap<>();
                verification.put("id", rs.getString("idMesterSpecializare"));
                verification.put("specializare", rs.getString("specializare"));
                verification.put("document", rs.getString("document"));
                verification.put("status", rs.getString("aprobat") == null ? "In asteptare" : 
                               rs.getString("aprobat").equals("Y") ? "Aprobat" : "Refuzat");
                verification.put("admin", rs.getString("adminUsername"));
                verifications.add(verification);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            dbHelper.closeConnections(conn, stmt, rs);
        }
        return verifications;
    }

    
    public List<Map<String, String>> getAllPendingVerifications() {
        List<Map<String, String>> verifications = new ArrayList<>();
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement(
                "SELECT ms.idMesterSpecializare, m.nume, m.prenume, s.denumire as specializare, " +
                "ms.document, c.username FROM mesteri_specializari ms " +
                "JOIN mesteri m ON ms.idMester = m.idMester " +
                "JOIN specializari s ON ms.idSpecializare = s.idSpecializare " +
                "JOIN conturi c ON m.idCont = c.idCont " +
                "WHERE ms.aprobat IS NULL ORDER BY ms.idMesterSpecializare DESC");
            rs = stmt.executeQuery();
            
            while (rs.next()) {
                Map<String, String> verification = new HashMap<>();
                verification.put("id", rs.getString("idMesterSpecializare"));
                verification.put("nume", rs.getString("nume"));
                verification.put("prenume", rs.getString("prenume"));
                verification.put("username", rs.getString("username"));
                verification.put("specializare", rs.getString("specializare"));
                verification.put("document", rs.getString("document"));
                verifications.add(verification);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            dbHelper.closeConnections(conn, stmt, rs);
        }
        return verifications;
    }

    
    public boolean submitVerification(int idMester, int idSpecializare, String documentPath) {
        Connection conn = null;
        PreparedStatement stmt = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement(
                "INSERT INTO mesteri_specializari (idSpecializare, idMester, document) VALUES (?, ?, ?)");
            stmt.setInt(1, idSpecializare);
            stmt.setInt(2, idMester);
            stmt.setString(3, documentPath);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            dbHelper.closeConnections(conn, stmt, null);
        }
    }

    public boolean processVerification(int idVerification, String action, int idAdmin) {
        Connection conn = null;
        PreparedStatement stmt = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement(
                "UPDATE mesteri_specializari SET aprobat = ?, idAdmin = ? WHERE idMesterSpecializare = ?");
            stmt.setString(1, action.equals("approve") ? "Y" : "N");
            stmt.setInt(2, idAdmin);
            stmt.setInt(3, idVerification);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            dbHelper.closeConnections(conn, stmt, null);
        }
    }

    public boolean deleteVerification(int idVerification) {
        Connection conn = null;
        PreparedStatement stmt = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement("DELETE FROM mesteri_specializari WHERE idMesterSpecializare = ?");
            stmt.setInt(1, idVerification);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            dbHelper.closeConnections(conn, stmt, null);
        }
    }
    
    
    public int getIdMesterByUsername(String username) {
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement("SELECT m.idMester FROM mesteri m JOIN conturi c ON m.idCont = c.idCont WHERE c.username = ?");
            stmt.setString(1, username);
            rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("idMester");
            }
            return -1;
        } catch (SQLException e) {
            e.printStackTrace();
            return -1;
        } finally {
            dbHelper.closeConnections(conn, stmt, rs);
        }
    }

    public int getIdAdminByUsername(String username) {
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = dbHelper.getConnection();
            stmt = conn.prepareStatement("SELECT a.idAdmin FROM admini a JOIN conturi c ON a.idCont = c.idCont WHERE c.username = ?");
            stmt.setString(1, username);
            rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("idAdmin");
            }
            return -1;
        } catch (SQLException e) {
            e.printStackTrace();
            return -1;
        } finally {
            dbHelper.closeConnections(conn, stmt, rs);
        }
    }
    
   
    public Map<Integer, String> getSpecializariVerificate(int idMester) {
    	DatabaseHelper dbHelper = new DatabaseHelper();
        Map<Integer, String> specializari = new HashMap<>();
        String sql = "SELECT s.idSpecializare, s.denumire, ms.aprobat " +
                     "FROM mesteri_specializari ms " +
                     "JOIN specializari s ON ms.idSpecializare = s.idSpecializare " +
                     "WHERE ms.idMester = ? AND (ms.aprobat = 'Y' OR ms.aprobat IS NULL)";
        
        try (Connection conn = dbHelper.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, idMester);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                int idSpecializare = rs.getInt("idSpecializare");
                String numeSpecializare = rs.getString("denumire");
                specializari.put(idSpecializare, numeSpecializare);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return specializari;
    }
    
    
    public boolean isMesterVerifiedForSpecialization(int idMester, int idSpecializare) {
    	DatabaseHelper dbHelper = new DatabaseHelper();
        String sql = "SELECT COUNT(*) FROM mesteri_specializari WHERE idMester = ? AND idSpecializare = ? AND aprobat = 'Y'";
        
        try (Connection conn = dbHelper.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, idMester);
            pstmt.setInt(2, idSpecializare);
            
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
}
