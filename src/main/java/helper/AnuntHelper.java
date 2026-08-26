package helper;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.fileupload.FileItem;

import database.DatabaseHelper;

public class AnuntHelper {
    public boolean adaugaAnunt(String titlu, String descriere, double pretOra, String username, String judet, List<FileItem> fileItems, 
        String uploadPath, String categoria) {  
		DatabaseHelper dbHelper = new DatabaseHelper();
		Connection connection = null;
		PreparedStatement statement = null;
		ResultSet resultSet = null;
		
		try {
			//int idAdresa = adaugaAdresa(judet);
			int idAdresa =  getOrCreateAdresaStrict(judet);
			if (idAdresa == -1) return false;
			
			int idMester = getIdMester(username);
			if (idMester == -1) return false;
			
			connection = dbHelper.getConnection();
			connection.setAutoCommit(false);
		
			String query = "INSERT INTO anunturi (titlu, descriere, pret_ora, idMester, idAdresa, data_postarii, status, categorie) " +
			     "VALUES (?, ?, ?, ?, ?, NOW(), 'activ', ?)";
			
			statement = connection.prepareStatement(query, Statement.RETURN_GENERATED_KEYS);
			statement.setString(1, titlu);
			statement.setString(2, descriere);
			statement.setDouble(3, pretOra);
			statement.setInt(4, idMester);
			statement.setInt(5, idAdresa);
			statement.setString(6, categoria);
		
			int affectedRows = statement.executeUpdate();
				if (affectedRows == 0) {
				connection.rollback();
				return false;
			}
		
			resultSet = statement.getGeneratedKeys();
				if (!resultSet.next()) {
				connection.rollback();
				return false;
			}
			int idAnunt = resultSet.getInt(1);
			
			if (fileItems != null && !fileItems.isEmpty()) {
				int pozeAdaugate = 0;
				for (FileItem item : fileItems) {
					if (!item.isFormField() && pozeAdaugate < 5) {
					    
					    String fileName = System.currentTimeMillis() + "_" + item.getName();
					    String filePath = uploadPath + java.io.File.separator + fileName;
					    
					    item.write(new java.io.File(filePath));
					    
					    String sqlPoza = "INSERT INTO imagini_anunturi (idAnunt, caleImagine) VALUES (?, ?)";
					    try (PreparedStatement psPoza = connection.prepareStatement(sqlPoza)) {
					        psPoza.setInt(1, idAnunt);
					        psPoza.setString(2, "uploads/anunturi/" + fileName);
					        psPoza.executeUpdate();
					        pozeAdaugate++;
					    }
					}
				}
			}	
			connection.commit();
			return true;
		} catch (Exception e) {
			if (connection != null) {
				try {
					connection.rollback();
				} catch (SQLException ex) {
					ex.printStackTrace();
				}
			}
			e.printStackTrace();
			return false;
		} finally {
			dbHelper.closeConnections(connection, statement, resultSet);
			}
		}
    
    public int getOrCreateAdresaStrict(String judet) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;

        try {
            connection = dbHelper.getConnection();

            String selectSql = "SELECT idAdresa FROM adrese WHERE judet = ? AND localitate IS NULL AND strada IS NULL";
            statement = connection.prepareStatement(selectSql);
            statement.setString(1, judet);
            resultSet = statement.executeQuery();

            if (resultSet.next()) {
                return resultSet.getInt("idAdresa");
            }

            resultSet.close();
            statement.close();

            String insertSql = "INSERT INTO adrese (judet, localitate, strada) VALUES (?, NULL, NULL)";
            statement = connection.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
            statement.setString(1, judet);
            int affectedRows = statement.executeUpdate();

            if (affectedRows == 0) {
                throw new SQLException("Inserarea noii adrese a esuat.");
            }

            resultSet = statement.getGeneratedKeys();
            if (resultSet.next()) {
                return resultSet.getInt(1);
            } else {
                throw new SQLException("Nu s-a putut obtine ID-ul noii adrese.");
            }
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
    }
    
    private int getIdMester(String username) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        String sql = "SELECT m.idMester FROM mesteri m " +
                    "JOIN conturi c ON m.idCont = c.idCont " +
                    "WHERE c.username = ?";
        
        try {
            connection = dbHelper.getConnection();
            statement = connection.prepareStatement(sql);
            statement.setString(1, username);
            resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                return resultSet.getInt(1);
            }
            return -1;
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
    }
    
    public List<String> getSpecializari() throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        List<String> specializari = new ArrayList<>();
        
        String sql = "SELECT denumire FROM specializari";
        
        try {
            connection = dbHelper.getConnection();
            statement = connection.prepareStatement(sql);
            resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                specializari.add(resultSet.getString("denumire"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new SQLException("Eroare la obtinerea specializarilor.");
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return specializari;
    }
    
    
    public List<Map<String, String>> getAnunturiByCategorie(String categorie, int currentPage, int recordsPerPage) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        List<Map<String, String>> announcements = new ArrayList<>();
        
        try {
            connection = dbHelper.getConnection();
            
            String query = "SELECT a.idAnunt, a.titlu, a.descriere, a.pret_ora, " +
                    "DATE_FORMAT(a.data_postarii, '%d/%m/%Y') AS data_postarii, " +
                    "m.nume, m.prenume, adrese.judet " +
                    "FROM anunturi a " +
                    "JOIN mesteri m ON a.idMester = m.idMester " +
                    "JOIN adrese ON adrese.idAdresa = a.idAdresa " +
                    "WHERE a.categorie = ? AND a.status = 'activ' " +
                    "ORDER BY a.data_postarii DESC " +
                    "LIMIT ? OFFSET ?";
            
            statement = connection.prepareStatement(query);
            statement.setString(1, categorie);
            statement.setInt(2, recordsPerPage);
            statement.setInt(3, (currentPage - 1) * recordsPerPage);
            
            resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                Map<String, String> ann = new HashMap<>();
                int idAnunt = resultSet.getInt("idAnunt");
                ann.put("idAnunt", String.valueOf(idAnunt));
                ann.put("titlu", resultSet.getString("titlu"));
                ann.put("descriere", resultSet.getString("descriere"));
                ann.put("pret_ora", resultSet.getString("pret_ora"));
                ann.put("data_postarii", resultSet.getString("data_postarii"));
                ann.put("nume_mester", resultSet.getString("nume") + " " + resultSet.getString("prenume"));
                ann.put("judet", resultSet.getString("judet"));

                // prima imagine
                try (PreparedStatement imgStmt = connection.prepareStatement(
                        "SELECT caleImagine FROM imagini_anunturi WHERE idAnunt = ? LIMIT 1")) {
                    imgStmt.setInt(1, idAnunt);
                    try (ResultSet imgResult = imgStmt.executeQuery()) {
                        if (imgResult.next()) {
                            ann.put("imagine", imgResult.getString("caleImagine"));
                        } else {
                            ann.put("imagine", "pics/default-service.png");
                        }
                    }
                }
                announcements.add(ann);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new SQLException("Eroare la preluarea anunturilor.");
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return announcements;
    }
    
    public int getTotalAnunturiByCategorie(String categorie) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        
        try {
            connection = dbHelper.getConnection();
            String sql = "SELECT COUNT(*) FROM anunturi WHERE categorie = ? AND status = 'activ'";
            statement = connection.prepareStatement(sql);
            statement.setString(1, categorie);
            resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                return resultSet.getInt(1);
            }
            return 0;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new SQLException("Eroare la calcularea totalului anunturilor.");
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
    }

    
    public Map<String, String> getAnuntById(String idAnunt) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        Map<String, String> anunt = new HashMap<>();

        try {
            connection = dbHelper.getConnection();
            String query = "SELECT a.*, m.idMester, m.nume, m.prenume, ad.judet " +
                           "FROM anunturi a " +
                           "JOIN mesteri m ON a.idMester = m.idMester " +
                           "JOIN adrese ad ON a.idAdresa = ad.idAdresa " +
                           "WHERE a.idAnunt = ? AND a.status = 'activ'";
            
            statement = connection.prepareStatement(query);
            statement.setString(1, idAnunt);
            resultSet = statement.executeQuery();

            if (resultSet.next()) {
                anunt.put("idAnunt", resultSet.getString("idAnunt"));
                anunt.put("titlu", resultSet.getString("titlu"));
                anunt.put("descriere", resultSet.getString("descriere"));
                anunt.put("pret_ora", resultSet.getString("pret_ora"));
                anunt.put("data_postarii", resultSet.getString("data_postarii"));
                anunt.put("categorie", resultSet.getString("categorie"));
                anunt.put("idMester", resultSet.getString("idMester"));
                anunt.put("nume", resultSet.getString("nume"));
                anunt.put("prenume", resultSet.getString("prenume"));
                anunt.put("judet", resultSet.getString("judet"));
                //anunt.put("localitate", resultSet.getString("localitate"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new SQLException("Eroare la preluarea anuntului.");
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return anunt;
    }

    public List<String> getImaginiAnunt(String idAnunt) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        List<String> imagini = new ArrayList<>();

        try {
            connection = dbHelper.getConnection();
            String query = "SELECT caleImagine FROM imagini_anunturi WHERE idAnunt = ? ORDER BY idImagine";
            
            statement = connection.prepareStatement(query);
            statement.setString(1, idAnunt);
            resultSet = statement.executeQuery();

            while (resultSet.next()) {
                imagini.add(resultSet.getString("caleImagine"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new SQLException("Eroare la preluarea imaginilor anuntului.");
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        
        // se seteaza imaginea default daca anuntul nu are imagini
        if (imagini.isEmpty()) {
            imagini.add("pics/default-anunt.jpg");
        }
        
        return imagini;
    }

    public Map<String, String> getMesterInfo(String idMester) throws SQLException {
    	System.out.println(idMester);
    	
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        Map<String, String> mesterInfo = new HashMap<>();

        try {
            connection = dbHelper.getConnection();
            String query = "SELECT m.nume, m.prenume, c.telefon, " +
            		"DATE_FORMAT(c.data_inregistrare, '%d/%m/%Y') AS data_inregistrare, " +
                    "(SELECT poza_profil FROM conturi WHERE idCont = m.idCont LIMIT 1) AS pozaProfil " +
                    "FROM mesteri m " +
                    "JOIN conturi c ON m.idCont = c.idCont " +
                    "WHERE m.idMester = ?";
            
            statement = connection.prepareStatement(query);
            statement.setString(1, idMester);
            resultSet = statement.executeQuery();

            if (resultSet.next()) {
                mesterInfo.put("nume", resultSet.getString("nume"));
                mesterInfo.put("prenume", resultSet.getString("prenume"));
                mesterInfo.put("telefon", resultSet.getString("telefon"));
                //mesterInfo.put("descriere", resultSet.getString("descriere"));
                mesterInfo.put("dataInregistrare", resultSet.getString("data_inregistrare"));
                mesterInfo.put("pozaProfil", resultSet.getString("pozaProfil"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new SQLException("Eroare la preluarea informatiilor mesterului.");
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return mesterInfo;
    }
    
    
    public boolean creazaLucrare(String idAnunt, String usernameClient, String startDate, String endDate, int orePeZi) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        
        try {
            connection = dbHelper.getConnection();
            connection.setAutoCommit(false);
            
            String getAnuntQuery = "SELECT a.pret_ora, a.idAdresa FROM anunturi a WHERE a.idAnunt = ?";
            statement = connection.prepareStatement(getAnuntQuery);
            statement.setString(1, idAnunt);
            resultSet = statement.executeQuery();
            
            if (!resultSet.next()) {
                return false; //anunt negasit
            }
            
            double pretOra = resultSet.getDouble("pret_ora");
            int idAdresa = resultSet.getInt("idAdresa");
            
            int idClient = getIdClient(usernameClient);
            if (idClient == -1) {
                return false; //client negasit
            }
            
            LocalDate startLocalDate = LocalDate.parse(startDate);  // format yyyy-MM-dd
            LocalDate endLocalDate = LocalDate.parse(endDate);
            
            long daysBetween = ChronoUnit.DAYS.between(startLocalDate, endLocalDate) + 1;
            double pretFinal = daysBetween * orePeZi * pretOra;
                
            /*long daysBetween = ChronoUnit.DAYS.between(
                LocalDate.parse(startDate),
                LocalDate.parse(endDate)
            );*/
            
            //long daysBetween = ChronoUnit.DAYS.between(LocalDate.parse(startDate), LocalDate.parse(endDate)) + 1;
            //double pretFinal = daysBetween * orePeZi * pretOra;
            
            String insertLucrareQuery = "INSERT INTO lucrari (data_inceput, data_finalizare, status, pret_final, idAnunt, idClient, idAdresa, ore_pe_zi) " +
                                       "VALUES (?, ?, 'in asteptare', ?, ?, ?, ?, ?)";
            
            try (PreparedStatement psLucrare = connection.prepareStatement(insertLucrareQuery)) {
                //psLucrare.setString(1, startDate);
                //psLucrare.setString(2, endDate);
            	psLucrare.setDate(1, Date.valueOf(startLocalDate));
            	psLucrare.setDate(2, Date.valueOf(endLocalDate));
                psLucrare.setDouble(3, pretFinal);
                psLucrare.setString(4, idAnunt);
                psLucrare.setInt(5, idClient);
                psLucrare.setInt(6, idAdresa);
                psLucrare.setInt(7, orePeZi);
                
                int affectedRows = psLucrare.executeUpdate();
                if (affectedRows == 0) {
                    connection.rollback();
                    return false;
                }
            }
            
            connection.commit();
            return true;
            
        } catch (Exception e) {
            if (connection != null) {
                try {
                    connection.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            return false;
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
    }

    private int getIdClient(String username) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        
        try {
            connection = dbHelper.getConnection();
            String sql = "SELECT idClient FROM clienti WHERE idCont = (SELECT idCont FROM conturi WHERE username = ?)";
            statement = connection.prepareStatement(sql);
            statement.setString(1, username);
            resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                return resultSet.getInt(1);
            }
            return -1;
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
    }

    public boolean updateLucrareStatus(String idLucrare, String status, String username) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        
        try {
            connection = dbHelper.getConnection();
            String query = "UPDATE lucrari l " +
                           "JOIN anunturi a ON l.idAnunt = a.idAnunt " +
                           "JOIN mesteri m ON a.idMester = m.idMester " +
                           "JOIN conturi c ON m.idCont = c.idCont " +
                           "SET l.status = ? " +
                           "WHERE l.idLucrare = ? AND c.username = ?";
            
            statement = connection.prepareStatement(query);
            statement.setString(1, status);
            statement.setString(2, idLucrare);
            statement.setString(3, username);
            
            int affectedRows = statement.executeUpdate();
            return affectedRows > 0;
        } finally {
            dbHelper.closeConnections(connection, statement, null);
        }
    }

    public List<Map<String, String>> getLucrariMester(String username) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        List<Map<String, String>> lucrari = new ArrayList<>();
        
        try {
            connection = dbHelper.getConnection();
            
            String query = "SELECT l.idLucrare, " +
                    "DATE_FORMAT(l.data_inceput, '%d/%m/%Y') AS dataInceput, " +
                    "DATE_FORMAT(l.data_finalizare, '%d/%m/%Y') AS dataFinalizare, " +
                    "l.pret_final, l.status, " +
                    "a.titlu AS titluAnunt, " +
                    "CONCAT(cl.nume, ' ', cl.prenume) AS numeClient " +
                    "FROM lucrari l " +
                    "JOIN anunturi a ON l.idAnunt = a.idAnunt " +
                    "JOIN mesteri m ON a.idMester = m.idMester " +
                    "JOIN conturi cont ON m.idCont = cont.idCont " +
                    "JOIN clienti cl ON l.idClient = cl.idClient " +
                    "JOIN conturi c ON cl.idCont = c.idCont " +
                    "WHERE cont.username = ? " +
                    "ORDER BY CASE WHEN l.status = 'in asteptare' THEN 1 " +
                    "WHEN l.status = 'activ' THEN 2 " +
                    "ELSE 3 END, l.data_inceput DESC";
            
            statement = connection.prepareStatement(query);
            statement.setString(1, username);
            resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                Map<String, String> lucrare = new HashMap<>();
                lucrare.put("idLucrare", resultSet.getString("idLucrare"));
                lucrare.put("dataInceput", resultSet.getString("dataInceput"));
                lucrare.put("dataFinalizare", resultSet.getString("dataFinalizare"));
                lucrare.put("pretFinal", resultSet.getString("pret_final"));
                lucrare.put("status", resultSet.getString("status"));
                lucrare.put("titluAnunt", resultSet.getString("titluAnunt"));
                lucrare.put("numeClient", resultSet.getString("numeClient"));
                lucrari.add(lucrare);
            }
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return lucrari;
    }
    
    public boolean updateLucrareStatus(String idLucrare, String status, String dataInceput, String dataFinalizare, String username) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        
        try {
            connection = dbHelper.getConnection();
            
            String query = "UPDATE lucrari l " +
                           "JOIN anunturi a ON l.idAnunt = a.idAnunt " +
                           "JOIN mesteri m ON a.idMester = m.idMester " +
                           "JOIN conturi c1 ON m.idCont = c1.idCont " +
                           "JOIN clienti cl ON l.idClient = cl.idClient " +
                           "JOIN conturi c2 ON cl.idCont = c2.idCont " +
                           "SET l.status = ? " +
                           (dataInceput != null ? ", l.data_inceput = ? " : "") +
                           (dataFinalizare != null ? ", l.data_finalizare = ? " : "") +
                           "WHERE l.idLucrare = ? AND (c1.username = ? OR c2.username = ?)";
            
            statement = connection.prepareStatement(query);
            int paramIndex = 1;
            statement.setString(paramIndex++, status);
            
            if (dataInceput != null) {
                statement.setString(paramIndex++, dataInceput);
            }
            if (dataFinalizare != null) {
                statement.setString(paramIndex++, dataFinalizare);
            }
            
            statement.setString(paramIndex++, idLucrare);
            statement.setString(paramIndex++, username);
            statement.setString(paramIndex, username);
            
            int affectedRows = statement.executeUpdate();
            return affectedRows > 0;
        } finally {
            dbHelper.closeConnections(connection, statement, null);
        }
    }
    
    public List<Map<String, String>> getProgramariClient(String username) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        List<Map<String, String>> programari = new ArrayList<>();

        try {
            connection = dbHelper.getConnection();
            
            String query = "SELECT l.idLucrare, l.status, l.pret_final, l.ore_pe_zi, " +
                    "DATE_FORMAT(l.data_inceput, '%d/%m/%Y') AS dataInceput, " +
                    "DATE_FORMAT(l.data_finalizare, '%d/%m/%Y') AS dataFinalizare, " +
                    "a.titlu AS titluAnunt, " +
                    "CONCAT(m.nume, ' ', m.prenume) AS numeMester " +
                    "FROM lucrari l " +
                    "JOIN anunturi a ON l.idAnunt = a.idAnunt " +
                    "JOIN mesteri m ON a.idMester = m.idMester " +
                    "JOIN clienti c ON l.idClient = c.idClient " +
                    "JOIN conturi cont ON c.idCont = cont.idCont " +
                    "WHERE cont.username = ? " +
                    "ORDER BY CASE WHEN l.status = 'in asteptare' THEN 1 " +
                    "WHEN l.status = 'activ' THEN 2 " +
                    "ELSE 3 END, l.data_inceput DESC";
            
            statement = connection.prepareStatement(query);
            statement.setString(1, username);
            resultSet = statement.executeQuery();

            while (resultSet.next()) {
                Map<String, String> programare = new HashMap<>();
                programare.put("idLucrare", resultSet.getString("idLucrare"));
                programare.put("status", resultSet.getString("status"));
                programare.put("pretFinal", resultSet.getString("pret_final"));
                programare.put("orePeZi", resultSet.getString("ore_pe_zi"));
                programare.put("dataInceput", resultSet.getString("dataInceput"));
                programare.put("dataFinalizare", resultSet.getString("dataFinalizare"));
                programare.put("titluAnunt", resultSet.getString("titluAnunt"));
                programare.put("numeMester", resultSet.getString("numeMester"));
                programari.add(programare);
            }
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return programari;
    }
    
    public List<Map<String, String>> getAnunturiMester(String username) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        List<Map<String, String>> anunturi = new ArrayList<>();

        try {
            connection = dbHelper.getConnection();
            String query = "SELECT a.* FROM anunturi a " +
                           "JOIN mesteri m ON a.idMester = m.idMester " +
                           "JOIN conturi c ON m.idCont = c.idCont " +
                           "WHERE c.username = ? ORDER BY a.data_postarii DESC";
            
            statement = connection.prepareStatement(query);
            statement.setString(1, username);
            resultSet = statement.executeQuery();

            while (resultSet.next()) {
                Map<String, String> anunt = new HashMap<>();
                anunt.put("idAnunt", resultSet.getString("idAnunt"));
                anunt.put("titlu", resultSet.getString("titlu"));
                anunt.put("pret_ora", resultSet.getString("pret_ora"));
                anunt.put("data_postarii", resultSet.getString("data_postarii"));
                anunt.put("categorie", resultSet.getString("categorie"));
                anunt.put("status", resultSet.getString("status"));
                anunturi.add(anunt);
            }
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return anunturi;
    }

    public boolean renewAnnouncement(String idAnunt) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        
        try {
            connection = dbHelper.getConnection();
            String query = "UPDATE anunturi SET data_postarii = NOW() WHERE idAnunt = ?";
            
            statement = connection.prepareStatement(query);
            statement.setString(1, idAnunt);
            
            int affectedRows = statement.executeUpdate();
            return affectedRows > 0;
        } finally {
            dbHelper.closeConnections(connection, statement, null);
        }
    }

    public boolean deleteAnnouncement(String idAnunt) throws SQLException {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        
        try {
            connection = dbHelper.getConnection();
            connection.setAutoCommit(false);
            
            String deleteImages = "DELETE FROM imagini_anunturi WHERE idAnunt = ?";
            statement = connection.prepareStatement(deleteImages);
            statement.setString(1, idAnunt);
            statement.executeUpdate();
            
            statement.close();
            String deleteAnnouncement = "DELETE FROM anunturi WHERE idAnunt = ?";
            statement = connection.prepareStatement(deleteAnnouncement);
            statement.setString(1, idAnunt);
            int affectedRows = statement.executeUpdate();
            
            connection.commit();
            return affectedRows > 0;
        } catch (SQLException e) {
            if (connection != null) {
                connection.rollback();
            }
            throw e;
        } finally {
            dbHelper.closeConnections(connection, statement, null);
        }
    }
    
    public List<Map<String, String>> getFilteredAnunturi(String judet, String category, int minPrice, int maxPrice, 
            int page, int recordsPerPage) throws SQLException {
    		DatabaseHelper dbHelper = new DatabaseHelper();
			Connection connection = null;
			PreparedStatement statement = null;
			ResultSet resultSet = null;
			List<Map<String, String>> announcements = new ArrayList<>();
			
			try {
				connection = dbHelper.getConnection();
				String query = "SELECT a.idAnunt, a.titlu, a.descriere, a.pret_ora, " +
								"DATE_FORMAT(a.data_postarii, '%d/%m/%Y') AS data_postarii, " +
								"m.nume, m.prenume, ad.judet, a.categorie " +
								"FROM anunturi a " +
								"JOIN mesteri m ON a.idMester = m.idMester " +
								"JOIN adrese ad ON a.idAdresa = ad.idAdresa " +
								"WHERE a.pret_ora BETWEEN ? AND ? AND a.status = 'activ' ";
			
				if (judet != null && !judet.isEmpty()) {
					query += "AND ad.judet = ? ";
				}
				if (category != null && !category.isEmpty()) {
					query += "AND a.categorie = ? ";
				}
				
				query += "ORDER BY a.data_postarii DESC LIMIT ? OFFSET ?";
				
				statement = connection.prepareStatement(query);
				
				int paramIndex = 1;
				statement.setInt(paramIndex++, minPrice);
				statement.setInt(paramIndex++, maxPrice);
			
				if (judet != null && !judet.isEmpty()) {
					statement.setString(paramIndex++, judet);
				}
				if (category != null && !category.isEmpty()) {
					statement.setString(paramIndex++, category);
				}
				
				statement.setInt(paramIndex++, recordsPerPage);
				statement.setInt(paramIndex++, (page - 1) * recordsPerPage);
				
				resultSet = statement.executeQuery();
			
				while (resultSet.next()) {
					Map<String, String> announcement = new HashMap<>();
					int idAnunt = resultSet.getInt("idAnunt");
					announcement.put("idAnunt", String.valueOf(idAnunt));
					announcement.put("titlu", resultSet.getString("titlu"));
					announcement.put("descriere", resultSet.getString("descriere"));
					announcement.put("pret_ora", resultSet.getString("pret_ora"));
					announcement.put("data_postarii", resultSet.getString("data_postarii"));
					announcement.put("nume_mester", resultSet.getString("nume") + " " + resultSet.getString("prenume"));
					announcement.put("judet", resultSet.getString("judet"));
					announcement.put("categorie", resultSet.getString("categorie"));
				
				// se ia prima imagine pentru anunt
					try (PreparedStatement imgStmt = connection.prepareStatement(
					"SELECT caleImagine FROM imagini_anunturi WHERE idAnunt = ? LIMIT 1")) {
						imgStmt.setInt(1, idAnunt);
						try (ResultSet imgResult = imgStmt.executeQuery()) {
							if (imgResult.next()) {
								announcement.put("imagine", imgResult.getString("caleImagine"));
							} else {
								announcement.put("imagine", "pics/default-service.png");
								}
							}
						}
						announcements.add(announcement);
						}
					} finally {
						dbHelper.closeConnections(connection, statement, resultSet);
					}
					return announcements;
				}

    public int getTotalFilteredAnunturi(String judet, String category, int minPrice, int maxPrice) throws SQLException {
    	DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        int count = 0;
        
        try {
            connection = dbHelper.getConnection();
            String query = "SELECT COUNT(*) as total FROM anunturi a " +
                    "JOIN adrese ad ON a.idAdresa = ad.idAdresa " +
                    "WHERE a.pret_ora BETWEEN ? AND ? AND a.status = 'activ' ";
            
            if (judet != null && !judet.isEmpty()) {
                query += "AND ad.judet = ? ";
            }
            if (category != null && !category.isEmpty()) {
                query += "AND a.categorie = ? ";
            }
            
            statement = connection.prepareStatement(query);
            
            int paramIndex = 1;
            statement.setInt(paramIndex++, minPrice);
            statement.setInt(paramIndex++, maxPrice);
            
            if (judet != null && !judet.isEmpty()) {
                statement.setString(paramIndex++, judet);
            }
            if (category != null && !category.isEmpty()) {
                statement.setString(paramIndex++, category);
            }
            
            resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                count = resultSet.getInt("total");
            }
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return count;
    }

    
    public List<String> getJudeteWithAnunturi() throws SQLException {
    	DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        List<String> judete = new ArrayList<>();
        
        try {
            connection = dbHelper.getConnection();
            String query = "SELECT DISTINCT ad.judet " +
                          "FROM adrese ad " +
                          "JOIN anunturi a ON ad.idAdresa = a.idAdresa " +
                          "WHERE ad.judet IS NOT NULL AND ad.judet != '' " +
                          "ORDER BY ad.judet ASC";
            
            statement = connection.prepareStatement(query);
            resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                judete.add(resultSet.getString("judet"));
            }
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return judete;
    }
    
    public List<Map<String, String>> searchAnunturi(String searchTerm, String judet, String category, int minPrice, int maxPrice, int page, 
        int recordsPerPage) throws SQLException {
    	
    	DatabaseHelper dbHelper = new DatabaseHelper();
		Connection connection = null;
		PreparedStatement statement = null;
		ResultSet resultSet = null;
		List<Map<String, String>> announcements = new ArrayList<>();
		
		try {
			connection = dbHelper.getConnection();
			String query = "SELECT a.idAnunt, a.titlu, a.descriere, a.pret_ora, " +
							"DATE_FORMAT(a.data_postarii, '%d/%m/%Y') AS data_postarii, " +
							"m.nume, m.prenume, ad.judet, a.categorie " +
							"FROM anunturi a " +
							"JOIN mesteri m ON a.idMester = m.idMester " +
							"JOIN adrese ad ON a.idAdresa = ad.idAdresa " +
							"WHERE (a.titlu LIKE ? OR a.descriere LIKE ?) " +
							"AND a.pret_ora BETWEEN ? AND ? AND a.status = 'activ' ";
		
		if (judet != null && !judet.isEmpty()) {
			query += "AND ad.judet = ? ";
		}
		
		if (category != null && !category.isEmpty()) {
			query += "AND a.categorie = ? ";
		}
		
		query += "ORDER BY a.data_postarii DESC LIMIT ? OFFSET ?";
		
		statement = connection.prepareStatement(query);
		
		String searchParam = "%" + searchTerm + "%";
		int paramIndex = 1;
		statement.setString(paramIndex++, searchParam);
		statement.setString(paramIndex++, searchParam);
		statement.setInt(paramIndex++, minPrice);
		statement.setInt(paramIndex++, maxPrice);
		
		if (judet != null && !judet.isEmpty()) {
			statement.setString(paramIndex++, judet);
		}
		
		if (category != null && !category.isEmpty()) {
			statement.setString(paramIndex++, category);
		}
		
		statement.setInt(paramIndex++, recordsPerPage);
		statement.setInt(paramIndex++, (page - 1) * recordsPerPage);
		
		resultSet = statement.executeQuery();
		
		while (resultSet.next()) {
			Map<String, String> announcement = createAnnouncementMap(resultSet);
			announcements.add(announcement);
			}
		} finally {
			dbHelper.closeConnections(connection, statement, resultSet);
		}
			return announcements;
		}

public int countSearchResults(String searchTerm, String judet, String category, int minPrice, int maxPrice) throws SQLException {
	
	DatabaseHelper dbHelper = new DatabaseHelper();
	Connection connection = null;
	PreparedStatement statement = null;
	ResultSet resultSet = null;
	int count = 0;
	
	try {
		connection = dbHelper.getConnection();
		String query = "SELECT COUNT(*) as total FROM anunturi a " +
					"JOIN adrese ad ON a.idAdresa = ad.idAdresa " +
					"WHERE (a.titlu LIKE ? OR a.descriere LIKE ?) " +
					"AND a.pret_ora BETWEEN ? AND ? AND a.status = 'activ' ";
		
		if (judet != null && !judet.isEmpty()) {
			query += "AND ad.judet = ? ";
		}
		
		if (category != null && !category.isEmpty()) {
			query += "AND a.categorie = ? ";
		}
	
		statement = connection.prepareStatement(query);
		
		String searchParam = "%" + searchTerm + "%";
		int paramIndex = 1;
		statement.setString(paramIndex++, searchParam);
		statement.setString(paramIndex++, searchParam);
		statement.setInt(paramIndex++, minPrice);
		statement.setInt(paramIndex++, maxPrice);
		
		if (judet != null && !judet.isEmpty()) {
			statement.setString(paramIndex++, judet);
		}
		
		if (category != null && !category.isEmpty()) {
			statement.setString(paramIndex++, category);
		}
	
		resultSet = statement.executeQuery();
	
		if (resultSet.next()) {
			count = resultSet.getInt("total");
		}
		} finally {
			dbHelper.closeConnections(connection, statement, resultSet);
		}
		return count;
	}

private Map<String, String> createAnnouncementMap(ResultSet resultSet) throws SQLException {
	
	DatabaseHelper dbHelper = new DatabaseHelper();
	
	Map<String, String> announcement = new HashMap<>();
	int idAnunt = resultSet.getInt("idAnunt");
	announcement.put("idAnunt", String.valueOf(idAnunt));
	announcement.put("titlu", resultSet.getString("titlu"));
	announcement.put("descriere", resultSet.getString("descriere"));
	announcement.put("pret_ora", resultSet.getString("pret_ora"));
	announcement.put("data_postarii", resultSet.getString("data_postarii"));
	announcement.put("nume_mester", resultSet.getString("nume") + " " + resultSet.getString("prenume"));
	announcement.put("judet", resultSet.getString("judet"));
	announcement.put("categorie", resultSet.getString("categorie"));
	
	//se ia prima imagine
	try (Connection conn = dbHelper.getConnection();
			
	PreparedStatement imgStmt = conn.prepareStatement("SELECT caleImagine FROM imagini_anunturi WHERE idAnunt = ? LIMIT 1")) {
		imgStmt.setInt(1, idAnunt);
		try (ResultSet imgResult = imgStmt.executeQuery()) {
				announcement.put("imagine", 
				imgResult.next() ? imgResult.getString("caleImagine") : "pics/default-service.png");
			}
		}
		return announcement;
	}

	public Map<Integer, String> getSpecializariMap() throws SQLException {
	    DatabaseHelper dbHelper = new DatabaseHelper();
	    Connection connection = null;
	    PreparedStatement statement = null;
	    ResultSet resultSet = null;
	    Map<Integer, String> specializari = new LinkedHashMap<>(); 
	    
	    String sql = "SELECT idSpecializare, denumire FROM specializari";
	    
	    try {
	        connection = dbHelper.getConnection();
	        statement = connection.prepareStatement(sql);
	        resultSet = statement.executeQuery();
	        
	        while (resultSet.next()) {
	            specializari.put(resultSet.getInt("idSpecializare"), 
	                           resultSet.getString("denumire"));
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	        throw new SQLException("Eroare la obtinerea specializarilor.");
	    } finally {
	        dbHelper.closeConnections(connection, statement, resultSet);
	    }
	    return specializari;
	}
	
	
	public int getIdSpecializareByNume(String numeSpecializare) {
		DatabaseHelper dbHelper = new DatabaseHelper();
	    String sql = "SELECT idSpecializare FROM specializari WHERE denumire = ?";
	    
	    try (Connection conn = dbHelper.getConnection();
	         PreparedStatement pstmt = conn.prepareStatement(sql)) {
	        pstmt.setString(1, numeSpecializare);
	        
	        ResultSet rs = pstmt.executeQuery();
	        if (rs.next()) {
	            return rs.getInt("idSpecializare");
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }
	    return -1;
	}
	
}