package helper;

import database.DatabaseHelper;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.UUID;

public class ResetPasswordHelper {

    public boolean trimiteLinkResetare(String email) {
    	DatabaseHelper dbHelper = new DatabaseHelper();
    	Connection connection = null;
    	PreparedStatement statement = null;
    	ResultSet resultSet = null;
        try {
        	connection = dbHelper.getConnection();
            statement = connection.prepareStatement("SELECT * FROM conturi WHERE email = ?");
            statement.setString(1, email);
            resultSet = statement.executeQuery();

            if (resultSet.next()) {
                String token = UUID.randomUUID().toString();
                LocalDateTime expirare = LocalDateTime.now().plusMinutes(30);

                PreparedStatement update = connection.prepareStatement(
                    "UPDATE conturi SET reset_token = ?, reset_token_expirare = ? WHERE email = ?"
                );
                update.setString(1, token);
                update.setTimestamp(2, Timestamp.valueOf(expirare));
                update.setString(3, email);
                update.executeUpdate();

                String link = "http://localhost:12887/Multiman/setareParolaNoua.jsp?token=" + token;
                String mesaj = "Apasa pe linkul de mai jos pentru a reseta parola:\n" + link;

                return EmailSenderHelper.trimiteEmail(email, "Resetare parola", mesaj);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
        	dbHelper.closeConnections(connection, statement, resultSet);
        }
        return false;
    }
}
