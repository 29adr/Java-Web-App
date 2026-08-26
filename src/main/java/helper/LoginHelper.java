package helper;

import database.DatabaseHelper;
import java.sql.*;
import org.mindrot.jbcrypt.BCrypt;

public class LoginHelper {    
    public boolean verificaLogin(String username, String parola) {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        boolean esteValid = false;
        
        try {
            connection = dbHelper.getConnection();
            String query = "SELECT parola FROM conturi WHERE username = ?";
            statement = connection.prepareStatement(query);
            statement.setString(1, username);
            resultSet = statement.executeQuery();

            if (resultSet.next()) {
                String hashSalvat = resultSet.getString("parola");
                
                if (BCrypt.checkpw(parola, hashSalvat)) {
                    esteValid = true;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            dbHelper.closeConnections(connection, statement, resultSet);
        }
        return esteValid;
    }
}