package com.bank.controller;

import com.bank.model.BankUtil;
import com.bank.view.BankApplicationView;

import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;


public class BankApplication {
    private static final Logger LOGGER = Logger.getLogger(BankApplication.class.getName());
    private boolean isRunning;

    // Enum for main menu options
    private enum MenuOption {
        LOGIN(1), REGISTER(2), EXIT(3);

        private final int value;

        MenuOption(int value) {
            this.value = value;
        }

        static MenuOption fromInt(int value) {
            for (MenuOption option : values()) {
                if (option.value == value) {
                    return option;
                }
            }
            return null;
        }
    }

    public BankApplication() {
        this.isRunning = true;
    }

    /**
     * Starts the application loop, displaying the main menu and handling user input.
     */
    public void run() {
        try {
            while (isRunning) {
                // Display the main menu
                BankApplicationView.displayMainWindow();
                // Process user selection
                processUserSelection();
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Database error in application loop: {0}", e.getMessage());
            System.err.println("Database error: " + e.getMessage());
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Unexpected error: {0}", e.getMessage());
            System.err.println("Unexpected error: " + e.getMessage());
        } finally {
            // Clean up resources
            cleanup();
        }
    }

    /**
     * Processes the user's menu selection.
     */
    private void processUserSelection() throws SQLException {
        MenuOption option = getValidMenuOption();
        if (option != null) {
            executeOption(option);
        }
    }

    /**
     * Retrieves and validates the user's menu choice.
     */
    private MenuOption getValidMenuOption() {
        while (true) {
            try {
                String input = BankApplicationView.takeOption();
                int optionValue = Integer.parseInt(input.trim());
                MenuOption option = MenuOption.fromInt(optionValue);
                if (option != null) {
                    return option;
                }
                System.out.println("Invalid option. Please enter 1, 2, or 3.");
            } catch (NumberFormatException e) {
                LOGGER.log(Level.WARNING, "Invalid input format: {0}", e.getMessage());
                System.out.println("Please enter a number between 1 and 3.");
            }
        }
    }

    /**
     * Executes the selected menu option.
     */
    private void executeOption(MenuOption option) throws SQLException {
        LOGGER.info("Executing option: " + option);
        switch (option) {
            case LOGIN:
                BankLogin.run();
                break;
            case REGISTER:
                BankRegistration.run();
                break;
            case EXIT:
                isRunning = false;
                LOGGER.info("Exiting application.");
                break;
        }
    }

    /**
     * Cleans up resources used by the application.
     */
    private void cleanup() {
        try {
            if (BankUtil.scanner != null) {
                BankUtil.scanner.close();
                LOGGER.info("Scanner closed.");
            }
            if (BankUtil.connection != null && !BankUtil.connection.isClosed()) {
                BankUtil.connection.close();
                LOGGER.info("Database connection closed.");
            }
        } catch (SQLException e) {
            LOGGER.log(Level.WARNING, "Error closing resources: {0}", e.getMessage());
            System.err.println("Error closing resources: " + e.getMessage());
        }
    }
}