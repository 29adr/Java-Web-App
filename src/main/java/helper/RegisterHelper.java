package helper;

import database.DatabaseHelper;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.*;

public class RegisterHelper {

    public boolean usernameExista(String username) {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        try {
        	connection = dbHelper.getConnection();
            statement = connection.prepareStatement("SELECT idCont FROM conturi WHERE username = ?");
            statement.setString(1, username);
            resultSet = statement.executeQuery();
            return resultSet.next();

        } catch (Exception e) {
            e.printStackTrace();
        } finally {
        	dbHelper.closeConnections(connection, statement, resultSet);
        }
        return false;
    }

    public boolean emailExista(String email) {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statement = null;
        ResultSet resultSet = null;
        try {
        	connection = dbHelper.getConnection();
            statement = connection.prepareStatement("SELECT idCont FROM conturi WHERE email = ?");
            statement.setString(1, email);
            resultSet = statement.executeQuery();
            return resultSet.next();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
        	dbHelper.closeConnections(connection, statement, resultSet);
        }
        return false;
    }

    public boolean inregistrareCont(String username, String nume, String prenume, String email, String parola, String telefon, String judet, String localitate, String strada, String tipCont) {
        DatabaseHelper dbHelper = new DatabaseHelper();
        Connection connection = null;
        PreparedStatement statementAdresa = null;
        PreparedStatement statementCont = null;
        PreparedStatement statementTip = null;
        ResultSet resultSet = null;

        try {
            connection = dbHelper.getConnection();

            String querySelectAdresa = "SELECT idAdresa FROM adrese WHERE judet = ? AND localitate = ? AND strada = ?";
            statementAdresa = connection.prepareStatement(querySelectAdresa);
            statementAdresa.setString(1, judet);
            statementAdresa.setString(2, localitate);
            statementAdresa.setString(3, strada);
            resultSet = statementAdresa.executeQuery();

            int idAdresa = 0;
            if (resultSet.next()) {
                idAdresa = resultSet.getInt("idAdresa");
            } else {
                resultSet.close();
                statementAdresa.close();

                String queryInsertAdresa = "INSERT INTO adrese (judet, localitate, strada) VALUES (?, ?, ?)";
                statementAdresa = connection.prepareStatement(queryInsertAdresa, Statement.RETURN_GENERATED_KEYS);
                statementAdresa.setString(1, judet);
                statementAdresa.setString(2, localitate);
                statementAdresa.setString(3, strada);
                statementAdresa.executeUpdate();

                resultSet = statementAdresa.getGeneratedKeys();
                if (resultSet.next()) {
                    idAdresa = resultSet.getInt(1);
                }
            }

            if (idAdresa == 0) return false;

            String queryInsertCont = "INSERT INTO conturi (username, email, parola, telefon, data_inregistrare, idAdresa, tipCont) VALUES (?, ?, ?, ?, NOW(), ?, ?)";
            statementCont = connection.prepareStatement(queryInsertCont, Statement.RETURN_GENERATED_KEYS);
            statementCont.setString(1, username);
            statementCont.setString(2, email);
            String hashedPassword = BCrypt.hashpw(parola, BCrypt.gensalt());
            statementCont.setString(3, hashedPassword);
            statementCont.setString(4, telefon);
            statementCont.setInt(5, idAdresa);
            statementCont.setString(6, tipCont);
            statementCont.executeUpdate();

            resultSet.close();
            resultSet = statementCont.getGeneratedKeys();
            int idCont = 0;
            if (resultSet.next()) {
                idCont = resultSet.getInt(1);
            }

            if (idCont == 0) return false;

            if (tipCont.equalsIgnoreCase("Client")) {
                String query = "INSERT INTO clienti (nume, prenume, idCont) VALUES (?, ?, ?)";
                statementTip = connection.prepareStatement(query);
                statementTip.setString(1, nume);
                statementTip.setString(2, prenume);
                statementTip.setInt(3, idCont);
                statementTip.executeUpdate();
            } else if (tipCont.equalsIgnoreCase("Mester")) {
                String query = "INSERT INTO mesteri (nume, prenume, idCont) VALUES (?, ?, ?)";
                statementTip = connection.prepareStatement(query);
                statementTip.setString(1, nume);
                statementTip.setString(2, prenume);
                statementTip.setInt(3, idCont);
                statementTip.executeUpdate();
            }

            return true;
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            dbHelper.closeConnections(connection, statementTip, resultSet);
        }
        return false;
    }
}
