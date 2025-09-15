import com.bank.util.BankUtil;
import com.bank.views.BankApplication;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;


public class Main {
    
    private static final Logger LOGGER = Logger.getLogger(Main.class.getName());

    public static void main(String[] args) {
        try {
            
            Connection conn = BankUtil.getConnection();
            if (conn == null || conn.isClosed()) {
                LOGGER.severe("Failed to establish database connection.");
                System.err.println("Error: Unable to connect to the database. Please check configuration.");
                return;
            }

            LOGGER.info("Banking System Application starting...");
            
            BankApplication app = new BankApplication();
            app.run();

        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Database error occurred during application startup: {0}", e.getMessage());
            System.err.println("Database error: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Unexpected error occurred: {0}", e.getMessage());
            System.err.println("Unexpected error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            
            try {
                BankUtil.closeConnection();
                LOGGER.info("Database connection closed.");
            } catch (SQLException e) {
                LOGGER.log(Level.WARNING, "Error closing database connection: {0}", e.getMessage());
            }
        }
    }
}