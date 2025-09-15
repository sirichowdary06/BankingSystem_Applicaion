package com.bank.controller;

import com.bank.model.BankCloseAccountModel;
import com.bank.model.UserBankAccount;
import com.bank.view.BankCloseAccountView;

import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Controller for handling bank account closure operations.
 * Implements Singleton pattern to ensure a single instance.
 */
public class BankCloseAccount {
    private static final Logger LOGGER = Logger.getLogger(BankCloseAccount.class.getName());
    private static final BankCloseAccount INSTANCE = new BankCloseAccount();

    // Private constructor for Singleton pattern
    private BankCloseAccount() {
    }

    /**
     * Gets the singleton instance of BankCloseAccount.
     *
     * @return the singleton instance
     */
    public static BankCloseAccount getInstance() {
        return INSTANCE;
    }

    /**
     * Closes the specified user bank account if conditions are met.
     *
     * @param userBankAccount the account to close
     * @throws SQLException if a database error occurs
     * @throws IllegalArgumentException if the account is invalid or cannot be closed
     */
    public void closeAccount(UserBankAccount userBankAccount) throws SQLException {
        try {
            // Validate account before closure
            validateAccountForClosure(userBankAccount);
            
            LOGGER.info("Attempting to close account ID: " + userBankAccount.getId());
            
            // Perform account closure via model
            BankCloseAccountModel.closeAccount(userBankAccount);
            
            // Display success message via view
            BankCloseAccountView.showSuccessfulClosing();
            
            LOGGER.info("Account ID: " + userBankAccount.getId() + " closed successfully.");
        } catch (IllegalArgumentException e) {
            LOGGER.log(Level.WARNING, "Invalid account closure attempt: {0}", e.getMessage());
            throw e;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Database error while closing account: {0}", e.getMessage());
            throw e;
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Unexpected error while closing account: {0}", e.getMessage());
            throw new SQLException("Unexpected error during account closure", e);
        }
    }

    /**
     * Validates that the account is eligible for closure.
     *
     * @param userBankAccount the account to validate
     * @throws IllegalArgumentException if validation fails
     */
    private void validateAccountForClosure(UserBankAccount userBankAccount) {
        if (userBankAccount == null) {
            throw new IllegalArgumentException("User bank account cannot be null.");
        }
        if (!userBankAccount.isActive()) {
            throw new IllegalArgumentException("Account is not active and cannot be closed.");
        }
        if (userBankAccount.getBalance() != 0) {
            throw new IllegalArgumentException("Account balance must be zero before closure.");
        }
    }
}