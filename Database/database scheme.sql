-- Drop existing database if it exists
DROP DATABASE IF EXISTS bank_db;

-- Create the database
CREATE DATABASE bank_db;

-- Use the database
USE bank_db;

-- Table for user credentials
CREATE TABLE users (
    username VARCHAR(50) NOT NULL PRIMARY KEY,
    password VARCHAR(255) NOT NULL, -- Increased length for hashed passwords
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Table for user personal information
CREATE TABLE usersInfo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    firstName VARCHAR(50) NOT NULL,
    lastName VARCHAR(50) NOT NULL,
    phoneNumber CHAR(11) NOT NULL,
    address VARCHAR(255) NOT NULL, -- Increased length for detailed addresses
    email VARCHAR(255) NOT NULL UNIQUE,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (username) REFERENCES users (username) ON DELETE CASCADE,
    INDEX idx_username (username)
);

-- Table for bank account types
CREATE TABLE bankAccountTypes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    minimumBalanceInAccount DECIMAL(15,2) NOT NULL CHECK (minimumBalanceInAccount >= 0),
    fees DECIMAL(5,2) NOT NULL CHECK (fees >= 0),
    interest DECIMAL(5,2) NOT NULL CHECK (interest >= 0),
    minimumBalanceToInterest DECIMAL(15,2) NOT NULL CHECK (minimumBalanceToInterest >= 0),
    withdrawalLimit INT NOT NULL CHECK (withdrawalLimit >= 0)
);

-- Insert bank account types
INSERT INTO bankAccountTypes (name, minimumBalanceInAccount, fees, interest, minimumBalanceToInterest, withdrawalLimit)
VALUES 
    ('Basic', 0.00, 2.00, 4.00, 1000.00, 50),
    ('Saving', 500.00, 3.00, 5.00, 750.00, 150);

-- Table for account statuses
CREATE TABLE status (
    id TINYINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(10) NOT NULL UNIQUE
);

-- Insert account statuses
INSERT INTO status (name)
VALUES ('ACTIVE'), ('CLOSED'), ('PENDING');

-- Table for currencies
CREATE TABLE currencies (
    id TINYINT AUTO_INCREMENT PRIMARY KEY,
    symbol CHAR(3) NOT NULL UNIQUE,
    name VARCHAR(20) NOT NULL UNIQUE
);

-- Insert supported currencies
INSERT INTO currencies (name, symbol)
VALUES 
    ('Dollar', '$'),
    ('Euro', '€'),
    ('Japanese Yen', '¥'),
    ('Great British Pound', '£');

-- Table for user bank accounts
CREATE TABLE userBankAccount (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    typeID TINYINT NOT NULL,
    currencyID TINYINT NOT NULL,
    statusID TINYINT NOT NULL,
    balance DECIMAL(15,2) NOT NULL CHECK (balance >= 0),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    withdrawalLimit INT NOT NULL CHECK (withdrawalLimit >= 0),
    lastResetWithdrawalLimit TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (typeID) REFERENCES bankAccountTypes (id) ON DELETE RESTRICT,
    FOREIGN KEY (username) REFERENCES users (username) ON DELETE CASCADE,
    FOREIGN KEY (statusID) REFERENCES status (id) ON DELETE RESTRICT,
    FOREIGN KEY (currencyID) REFERENCES currencies (id) ON DELETE RESTRICT,
    INDEX idx_balance (balance),
    INDEX idx_lastResetWithdrawalLimit (lastResetWithdrawalLimit),
    INDEX idx_username (username)
);

-- Trigger to set default pending status for new accounts
CREATE TRIGGER set_bankAccount_pending_status
    BEFORE INSERT ON userBankAccount
    FOR EACH ROW
BEGIN
    SET NEW.statusID = (SELECT id FROM status WHERE name = 'PENDING');
END;

-- Trigger to set default withdrawal limit based on account type
CREATE TRIGGER set_default_withdrawalLimit
    BEFORE INSERT ON userBankAccount
    FOR EACH ROW
BEGIN
    SET NEW.withdrawalLimit = (SELECT withdrawalLimit FROM bankAccountTypes WHERE id = NEW.typeID);
END;

-- Trigger to decrease withdrawal limit on withdrawals
CREATE TRIGGER decrease_withdrawalLimit
    BEFORE UPDATE ON userBankAccount
    FOR EACH ROW
BEGIN
    IF (NEW.balance < OLD.balance AND NEW.withdrawalLimit > 0) THEN
        SET NEW.withdrawalLimit = NEW.withdrawalLimit - 1;
    END IF;
END;

-- Event to reset withdrawal limits monthly
CREATE EVENT reset_withdrawal_limit
    ON SCHEDULE EVERY 1 MONTH
    STARTS CURRENT_TIMESTAMP
    DO
    UPDATE userBankAccount uba
    SET 
        withdrawalLimit = (SELECT withdrawalLimit FROM bankAccountTypes WHERE id = uba.typeID),
        lastResetWithdrawalLimit = CURRENT_TIMESTAMP
    WHERE lastResetWithdrawalLimit <= DATE_SUB(CURRENT_TIMESTAMP, INTERVAL 30 DAY);

-- Table for transaction types
CREATE TABLE transactionTypes (
    id TINYINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(20) NOT NULL UNIQUE
);

-- Insert transaction types
INSERT INTO transactionTypes (name)
VALUES ('DEPOSIT'), ('WITHDRAWAL'), ('TRANSFER');

-- Table for transactions
CREATE TABLE transactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    sourceAccountID INT, -- Added for tracking source account
    destinationAccountID INT, -- Added for tracking destination account (for transfers)
    amount DECIMAL(15,2) NOT NULL CHECK (amount > 0),
    typeID TINYINT NOT NULL,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (username) REFERENCES users (username) ON DELETE CASCADE,
    FOREIGN KEY (typeID) REFERENCES transactionTypes (id) ON DELETE RESTRICT,
    FOREIGN KEY (sourceAccountID) REFERENCES userBankAccount (id) ON DELETE SET NULL,
    FOREIGN KEY (destinationAccountID) REFERENCES userBankAccount (id) ON DELETE SET NULL,
    INDEX idx_username (username),
    INDEX idx_createdAt (createdAt)
);

-- Table for activity types
CREATE TABLE activityTypes (
    id TINYINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

-- Insert activity types
INSERT INTO activityTypes (name)
VALUES 
    ('LOGIN'), 
    ('LOGOUT'), 
    ('ViewBankAccounts'), 
    ('ViewTransactionHistory'), 
    ('ChangePassword'), 
    ('UpdatePersonalInfo'), 
    ('OpenBankAccount'), 
    ('CloseBankAccount'), 
    ('DEPOSIT'), 
    ('WITHDRAWAL'), 
    ('TRANSFER');

-- Table for activity logs
CREATE TABLE logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    activityID TINYINT NOT NULL,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (username) REFERENCES users (username) ON DELETE CASCADE,
    FOREIGN KEY (activityID) REFERENCES activityTypes (id) ON DELETE RESTRICT,
    INDEX idx_username (username),
    INDEX idx_createdAt (createdAt)
);

-- Trigger to log password changes
CREATE TRIGGER insert_changePassword_log
    AFTER UPDATE ON users
    FOR EACH ROW
BEGIN
    IF NEW.password != OLD.password THEN
        INSERT INTO logs (username, activityID) 
        VALUES (NEW.username, (SELECT id FROM activityTypes WHERE name = 'ChangePassword'));
    END IF;
END;

-- Trigger to log personal info changes
CREATE TRIGGER insert_changePersonalInfo_log
    AFTER UPDATE ON usersInfo
    FOR EACH ROW
BEGIN
    INSERT INTO logs (username, activityID) 
    VALUES (NEW.username, (SELECT id FROM activityTypes WHERE name = 'UpdatePersonalInfo'));
END;

-- Trigger to log new bank account creation
CREATE TRIGGER insert_openBankAccount_log
    AFTER INSERT ON userBankAccount
    FOR EACH ROW
BEGIN
    INSERT INTO logs (username, activityID) 
    VALUES (NEW.username, (SELECT id FROM activityTypes WHERE name = 'OpenBankAccount'));
END;

-- Trigger to log bank account closure
CREATE TRIGGER insert_closeBankAccount_log
    AFTER UPDATE ON userBankAccount
    FOR EACH ROW
BEGIN
    IF NEW.statusID = (SELECT id FROM status WHERE name = 'CLOSED') THEN
        INSERT INTO logs (username, activityID) 
        VALUES (NEW.username, (SELECT id FROM activityTypes WHERE name = 'CloseBankAccount'));
    END IF;
END;

-- Stored Procedures
DELIMITER //

-- Procedure to insert a log entry
CREATE PROCEDURE insertLog(
    IN p_username VARCHAR(50), 
    IN p_activityName VARCHAR(50)
)
BEGIN
    INSERT INTO logs (username, activityID) 
    VALUES (p_username, (SELECT id FROM activityTypes WHERE name = p_activityName));
END //

-- Procedure to insert a transaction
CREATE PROCEDURE insertTransaction(
    IN p_username VARCHAR(50), 
    IN p_sourceAccountID INT, 
    IN p_destinationAccountID INT, 
    IN p_amount DECIMAL(15,2), 
    IN p_typeName VARCHAR(20)
)
BEGIN
    INSERT INTO transactions (username, sourceAccountID, destinationAccountID, amount, typeID) 
    VALUES (
        p_username, 
        p_sourceAccountID, 
        p_destinationAccountID, 
        p_amount, 
        (SELECT id FROM transactionTypes WHERE name = p_typeName)
    );
END //

-- Procedure to update bank account status
CREATE PROCEDURE updateBankAccountStatus(
    IN p_statusName VARCHAR(10), 
    IN p_id INT
)
BEGIN
    UPDATE userBankAccount 
    SET statusID = (SELECT id FROM status WHERE name = p_statusName) 
    WHERE id = p_id;
END //

-- Procedure to update bank account balance
CREATE PROCEDURE updateBankAccountBalance(
    IN p_amount DECIMAL(15,2), 
    IN p_id INT
)
BEGIN
    UPDATE userBankAccount 
    SET balance = balance + p_amount 
    WHERE id = p_id;
END //

-- Procedure to get user password
CREATE PROCEDURE getUserPassword(
    IN p_username VARCHAR(50)
)
BEGIN
    SELECT password 
    FROM users 
    WHERE username = p_username;
END //

-- Procedure to get user information
CREATE PROCEDURE getUserInfo(
    IN p_username VARCHAR(50)
)
BEGIN
    SELECT * 
    FROM usersInfo 
    WHERE username = p_username;
END //

-- Procedure to get the number of user logs
CREATE PROCEDURE getNumberOfUserLogs(
    IN p_username VARCHAR(50)
)
BEGIN
    SELECT COUNT(*) AS numberOfLogs 
    FROM logs 
    WHERE username = p_username;
END //

-- Procedure to get user logs with pagination
CREATE PROCEDURE getUserLogs(
    IN p_username VARCHAR(50), 
    IN p_limit INT, 
    IN p_offset INT
)
BEGIN
    SELECT activityID, createdAt 
    FROM logs 
    WHERE username = p_username 
    ORDER BY createdAt DESC 
    LIMIT p_limit OFFSET p_offset;
END //

-- Procedure to update user password
CREATE PROCEDURE updateUserPassword(
    IN p_password VARCHAR(255), 
    IN p_username VARCHAR(50)
)
BEGIN
    UPDATE users 
    SET password = p_password 
    WHERE username = p_username;
END //

-- Procedure to update user information dynamically
CREATE PROCEDURE updateUserInfo(
    IN p_columnName VARCHAR(30),
    IN p_columnValue VARCHAR(255),
    IN p_username VARCHAR(50)
)
BEGIN
    SET @query = CONCAT('UPDATE usersInfo SET ', p_columnName, ' = ? WHERE username = ?');
    PREPARE stmt FROM @query;
    SET @columnValue = p_columnValue;
    SET @username = p_username;
    EXECUTE stmt USING @columnValue, @username;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure to insert a new bank account
CREATE PROCEDURE insertBankAccount(
    IN p_username VARCHAR(50), 
    IN p_typeName VARCHAR(50), 
    IN p_currencyName VARCHAR(20), 
    IN p_balance DECIMAL(15,2)
)
BEGIN
    INSERT INTO userBankAccount (username, typeID, currencyID, balance)
    VALUES (
        p_username, 
        (SELECT id FROM bankAccountTypes WHERE name = p_typeName), 
        (SELECT id FROM currencies WHERE name = p_currencyName), 
        p_balance
    );
END //

-- Procedure to check if an email is unique
CREATE PROCEDURE checkUniqueEmail(
    IN p_email VARCHAR(255)
)
BEGIN
    SELECT NOT EXISTS (SELECT email FROM usersInfo WHERE email = p_email) AS isUniqueEmail;
END //

-- Procedure to insert a new user
CREATE PROCEDURE insertUser(
    IN p_username VARCHAR(50), 
    IN p_password VARCHAR(255)
)
BEGIN
    INSERT INTO users (username, password) 
    VALUES (p_username, p_password);
END //

-- Procedure to insert user information
CREATE PROCEDURE insertUserInfo(
    IN p_username VARCHAR(50), 
    IN p_firstName VARCHAR(50), 
    IN p_lastName VARCHAR(50),
    IN p_phoneNumber CHAR(11), 
    IN p_address VARCHAR(255), 
    IN p_email VARCHAR(255)
)
BEGIN
    INSERT INTO usersInfo (username, firstName, lastName, phoneNumber, address, email)
    VALUES (p_username, p_firstName, p_lastName, p_phoneNumber, p_address, p_email);
END //

-- Procedure to get user transactions with pagination
CREATE PROCEDURE getUserTransactions(
    IN p_username VARCHAR(50), 
    IN p_limit INT, 
    IN p_offset INT
)
BEGIN
    SELECT sourceAccountID, destinationAccountID, amount, typeID, createdAt
    FROM transactions
    WHERE username = p_username
    ORDER BY createdAt DESC
    LIMIT p_limit OFFSET p_offset;
END //

-- Procedure to get the number of user transactions
CREATE PROCEDURE getNumberOfUserTransactions(
    IN p_username VARCHAR(50)
)
BEGIN
    SELECT COUNT(*) AS numberOfTransactions 
    FROM transactions 
    WHERE username = p_username;
END //

-- Procedure to check if a bank account is valid
CREATE PROCEDURE checkValidBankAccount(
    IN p_id INT
)
BEGIN
    SELECT EXISTS (
        SELECT id 
        FROM userBankAccount 
        WHERE id = p_id AND statusID = (SELECT id FROM status WHERE name = 'ACTIVE')
    ) AS isValidBankAccount;
END //

-- Procedure to get user bank accounts
CREATE PROCEDURE getUserBankAccounts(
    IN p_username VARCHAR(50)
)
BEGIN
    SELECT id, typeID, currencyID, statusID, balance, withdrawalLimit, createdAt, updatedAt
    FROM userBankAccount
    WHERE username = p_username;
END //

DELIMITER ;