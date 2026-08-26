package helper;

import java.sql.*;
import java.util.*;
import database.DatabaseHelper;

public class ReviewHelper {
    private DatabaseHelper dbHelper = new DatabaseHelper();

    public Map<String, Object> getReviewStats(String idAnunt) throws SQLException {
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        Map<String, Object> stats = new HashMap<>();
        Map<Integer, Integer> ratingCounts = new HashMap<>(); 
        
        try {
            connection = dbHelper.getConnection();
            
            String query = "SELECT AVG(rating) as avgRating, COUNT(*) as totalReviews " +
                          "FROM recenzii WHERE idAnunt = ?";
            statement = connection.prepareStatement(query);
            statement.setString(1, idAnunt);
            resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                double avgRating = resultSet.getDouble("avgRating");
                stats.put("averageRating", resultSet.wasNull() ? 0.0 : avgRating);
                stats.put("totalReviews", resultSet.getInt("totalReviews"));
            } else {
                stats.put("averageRating", 0.0);
                stats.put("totalReviews", 0);
            }
            
            for (int i = 1; i <= 5; i++) {
                ratingCounts.put(i, 0);
            }
            
            statement.close();
            resultSet.close();
            // count pentru fiecare star rating
            query = "SELECT rating, COUNT(*) as count FROM recenzii WHERE idAnunt = ? GROUP BY rating";
            statement = connection.prepareStatement(query);
            statement.setString(1, idAnunt);
            resultSet = statement.executeQuery();
            
            while (resultSet.next()) {
                int rating = resultSet.getInt("rating");
                ratingCounts.put(rating, resultSet.getInt("count"));
            }
            
            stats.put("ratingCounts", ratingCounts); 
            
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return stats;
    }

    public boolean addReview(String idAnunt, String username, int rating, String comentariu) throws SQLException {
        Connection connection = null;
        PreparedStatement statement = null;
        
        try {
            connection = dbHelper.getConnection();
            
            String query = "SELECT cl.idClient FROM clienti cl " +
                          "JOIN conturi c ON cl.idCont = c.idCont " +
                          "WHERE c.username = ?";
            statement = connection.prepareStatement(query);
            statement.setString(1, username);
            ResultSet resultSet = statement.executeQuery();
            
            if (resultSet.next()) {
                String idClient = resultSet.getString("idClient");
                
                statement.close();
                query = "INSERT INTO recenzii (comentariu, rating, idAnunt, idClient, data_recenzie) VALUES (?, ?, ?, ?, CURRENT_DATE)";
                statement = connection.prepareStatement(query);
                statement.setString(1, comentariu);
                statement.setInt(2, rating);
                statement.setString(3, idAnunt);
                statement.setString(4, idClient);
                
                int rowsAffected = statement.executeUpdate();
                return rowsAffected > 0;
            }
            return false;
        } finally {
            dbHelper.closeConnections(connection, statement, null);
        }
    }
    
    public List<Map<String, String>> getReviewsForAnunt(String idAnunt) {
    	DatabaseHelper dbHelper = new DatabaseHelper();
        List<Map<String, String>> reviews = new ArrayList<>();
        String sql = "SELECT r.idRecenzie, r.comentariu, r.rating, r.idAnunt, r.idClient, DATE_FORMAT(r.data_recenzie, '%d/%m/%Y') AS data_recenzie, cl.nume, cl.prenume, c.poza_profil, c.username, " +
                "EXISTS(SELECT 1 FROM lucrari l WHERE l.idAnunt = r.idAnunt AND l.idClient = r.idClient) AS verified " +
                "FROM recenzii r " +
                "JOIN clienti cl ON r.idClient = cl.idClient " +
                "JOIN conturi c ON cl.idCont = c.idCont " +
                "WHERE r.idAnunt = ? " +
                "ORDER BY r.data_recenzie DESC";
        
        try (Connection conn = dbHelper.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, idAnunt);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Map<String, String> review = new HashMap<>();
                review.put("idRecenzie", rs.getString("idRecenzie"));
                review.put("comentariu", rs.getString("comentariu"));
                review.put("dataRecenzie", rs.getString("data_recenzie"));
                review.put("rating", String.valueOf(rs.getInt("rating")));
                review.put("nume", rs.getString("nume"));
                review.put("prenume", rs.getString("prenume"));
                review.put("idClient", rs.getString("idClient"));
                review.put("username", rs.getString("username"));
                
                String pozaProfil = rs.getString("poza_profil");
                if (pozaProfil == null || pozaProfil.trim().isEmpty()) {
                    pozaProfil = "pics/default-profile.png";
                }
                review.put("pozaProfil", pozaProfil);
                
                boolean verified = checkIfReviewIsVerified(idAnunt, rs.getString("idClient"));
                review.put("verified", String.valueOf(verified));
                
                reviews.add(review);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return reviews;
    }

	private boolean checkIfReviewIsVerified(String idAnunt, String idClient) {
		
		DatabaseHelper dbHelper = new DatabaseHelper();
	    String sql = "SELECT COUNT(*) FROM lucrari " +
	                 "WHERE idAnunt = ? AND idClient = ? AND status = 'finalizat'";
	    
	    try (Connection conn = dbHelper.getConnection();
	         PreparedStatement pstmt = conn.prepareStatement(sql)) {
	        
	        pstmt.setString(1, idAnunt);
	        pstmt.setString(2, idClient);
	        ResultSet rs = pstmt.executeQuery();
	        
	        if (rs.next()) {
	            return rs.getInt(1) > 0;
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }
	    return false;
	}
	
	public boolean deleteReview(String idRecenzie, String username) throws SQLException {
	    Connection connection = null;
	    PreparedStatement statement = null;
	    
	    try {
	        connection = dbHelper.getConnection();
	        String query = "DELETE r FROM recenzii r " +
	                     "WHERE r.idRecenzie = ? AND r.idClient = (SELECT idClient FROM conturi WHERE username = ?)";
	        
	        statement = connection.prepareStatement(query);
	        statement.setString(1, idRecenzie);
	        statement.setString(2, username);
	        
	        int rowsAffected = statement.executeUpdate();
	        return rowsAffected > 0;
	    } finally {
	        dbHelper.closeConnections(connection, statement, null);
	    }
	}
	
	
	public List<Map<String, String>> getReviewsForAnuntPaginated(String idAnunt, int page, int pageSize) throws SQLException {
		DatabaseHelper dbHelper = new DatabaseHelper();
	    List<Map<String, String>> reviews = new ArrayList<>();
	    String sql = "SELECT r.idRecenzie, r.comentariu, r.rating, r.idAnunt, r.idClient, DATE_FORMAT(r.data_recenzie, '%d/%m/%Y') AS data_recenzie, cl.nume, cl.prenume, c.poza_profil, c.username " +
	                "FROM recenzii r " +
	                "JOIN clienti cl ON r.idClient = cl.idClient " +
	                "JOIN conturi c ON cl.idCont = c.idCont " +
	                "WHERE r.idAnunt = ? " +
	                "ORDER BY r.data_recenzie DESC " +
	                "LIMIT ? OFFSET ?";
	    
	    try (Connection conn = dbHelper.getConnection();
	         PreparedStatement pstmt = conn.prepareStatement(sql)) {
	        
	        int offset = (page - 1) * pageSize;
	        pstmt.setString(1, idAnunt);
	        pstmt.setInt(2, pageSize);
	        pstmt.setInt(3, offset);
	        
	        ResultSet rs = pstmt.executeQuery();
	        
	        while (rs.next()) {
	            Map<String, String> review = new HashMap<>();
	            review.put("idRecenzie", rs.getString("idRecenzie"));
	            review.put("comentariu", rs.getString("comentariu"));
	            review.put("dataRecenzie", rs.getString("data_recenzie"));
	            review.put("rating", String.valueOf(rs.getInt("rating")));
	            review.put("nume", rs.getString("nume"));
	            review.put("prenume", rs.getString("prenume"));
	            review.put("username", rs.getString("username"));
	            
	            String pozaProfil = rs.getString("poza_profil");
                if (pozaProfil == null || pozaProfil.trim().isEmpty()) {
                    pozaProfil = "pics/default-profile.png";
                }
                review.put("pozaProfil", pozaProfil);
                
                boolean verified = checkIfReviewIsVerified(idAnunt, rs.getString("idClient"));
                review.put("verified", String.valueOf(verified));
	            
	            reviews.add(review);
	        }
	    }
	    return reviews;
	}

	public int getTotalReviewsCount(String idAnunt) throws SQLException {
		DatabaseHelper dbHelper = new DatabaseHelper();
	    String sql = "SELECT COUNT(*) as total FROM recenzii WHERE idAnunt = ?";
	    try (Connection conn = dbHelper.getConnection();
	         PreparedStatement pstmt = conn.prepareStatement(sql)) {
	        pstmt.setString(1, idAnunt);
	        ResultSet rs = pstmt.executeQuery();
	        return rs.next() ? rs.getInt("total") : 0;
	    }
	}
}