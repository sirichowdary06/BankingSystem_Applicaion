Banking System Application
The Banking System Application is a robust Java-based project designed to implement a comprehensive banking system using object-oriented programming (OOP) principles and clean code practices. It leverages a MySQL database for persistent storage and retrieval of user data, ensuring scalability and data integrity. The application follows the Model-View-Controller (MVC) design pattern to separate concerns, enhancing maintainability and modularity.
Table of Contents

Overview
File Structure
Enum Classes
Model Classes
Utility Classes
View Classes
Key Features
Database Integration
Design Pattern
Installation and Setup
Usage
Conclusion

Overview
The Banking System Application provides a user-friendly interface for managing banking activities, including user registration, authentication, account management, transactions, and activity logging. It supports multiple account types, currencies, and transaction operations, all while maintaining a clean and modular codebase.
File Structure
The project is organized into several packages, each containing classes with specific responsibilities:

enums: Contains enum classes for defining constant values.

ActivityType: Enumerates user activities for logging (e.g., Login, Logout, Deposit).
BankAccountStatus: Defines account statuses (Active, Closed, Pending).
BankAccountType: Specifies account types (Basic, Saving) with associated rules.
Currency: Lists supported currencies (Dollar, Euro, Japanese Yen, Great British Pound).
TransactionType: Categorizes transactions (Deposit, Withdrawal, Transfer).


models: Contains classes representing data entities.

Log: Stores user activity logs for auditing and display.
Transaction: Records transaction details for processing and storage.
User: Manages user profile information.
UserBankAccount: Handles bank account details for each user.


util: Contains utility classes for common operations.

BankUtil: Provides methods for banking operations like balance checks and transaction validation.


views: Contains classes for user interaction and application logic.

BankApplication: Main entry point with a menu for Login, Register, or Exit.
BankChangeUserProfileInfo: Manages updates to user profile information.
BankCloseAccount: Facilitates account closure.
BankDeposit: Handles deposit operations.
BankLogin: Manages user authentication.
BankLogs: Displays user activity logs.
BankOpenAccount: Supports opening new bank accounts.
BankRegistration: Handles new user registration.
BankTransactions: Displays transaction history.
BankTransfer: Facilitates money transfers between accounts.
BankUserProfile: Displays user profile and account management options.
BankViewAccounts: Lists user accounts and supports account-specific operations.



Enum Classes
ActivityType
Defines user activities for logging purposes, including:

Login
Logout
View bank account
View transaction history
Change password
Update personal information
Open new bank account
Close bank account
Deposit
Withdrawal
Transfer

BankAccountStatus
Represents possible account statuses:

Active: Account is operational.
Closed: Account is deactivated.
Pending: Account is awaiting approval.

BankAccountType
Defines account types with specific rules:

Basic Bank Account:
Minimum balance: $0
Transaction fees: 2%
Interest rate: 4% (requires minimum balance of $1,000)
Withdrawal limit: 50 per month


Saving Bank Account:
Minimum balance: $500
Transaction fees: 3%
Interest rate: 5% (requires minimum balance of $750)
Withdrawal limit: 150 per month



Currency
Supported currencies:

Dollar (USD)
Euro (EUR)
Japanese Yen (JPY)
Great British Pound (GBP)

TransactionType
Categorizes transactions:

Deposit
Withdrawal
Transfer

Model Classes

Log: Stores timestamped activity records, including user ID, activity type, and details.
Transaction: Records transaction details like amount, type, currency, and associated accounts.
User: Stores user data such as username, password (hashed), first name, last name, phone number, email, and address.
UserBankAccount: Manages account details like account number, type, status, balance, and currency.

Utility Classes

BankUtil: Provides reusable methods for:
Validating transactions (e.g., sufficient balance, withdrawal limits).
Calculating fees and interest.
Converting currencies (if applicable).
Generating unique account numbers.



View Classes
BankApplication
The main class that initializes the application and presents a menu for:

Login: Redirects to BankLogin.
Register: Redirects to BankRegistration.
Exit: Terminates the application.

BankLogin
Handles user authentication by:

Prompting for username and password.
Validating credentials against the MySQL database.
Redirecting to BankUserProfile upon successful login.

BankRegistration
Manages new user registration by:

Collecting user details (username, password, first name, last name, phone number, email, address).
Validating input (e.g., unique username, valid email format).
Storing user data in the MySQL database.

BankUserProfile
Serves as the user dashboard, offering options to:

Update profile information (BankChangeUserProfileInfo).
View accounts (BankViewAccounts).
Open a new account (BankOpenAccount).
View activity logs (BankLogs).

BankChangeUserProfileInfo
Allows users to update:

Password (with validation for strength).
First name, last name, phone number, address, and email.

BankViewAccounts
Displays all user accounts and allows selection of an active account to:

Deposit money (BankDeposit).
Withdraw money (subject to limits and fees).
Transfer funds (BankTransfer).
View transaction history (BankTransactions).
Close the account (BankCloseAccount).

BankOpenAccount
Guides users through opening a new account by:

Displaying available account types and their rules.
Collecting account type, currency, and initial deposit.
Validating the initial deposit against the account type’s minimum balance.
Creating the account in the database.

BankDeposit
Processes deposits by:

Validating the deposit amount.
Updating the account balance in the database.
Logging the transaction.

BankTransfer
Handles fund transfers by:

Validating the source and destination accounts.
Checking sufficient balance and applying fees.
Updating balances and logging the transaction.

BankCloseAccount
Manages account closure by:

Verifying the account is active and has a zero balance.
Updating the account status to Closed.
Logging the closure.

BankLogs
Displays all user activity logs, including timestamps and activity details.
BankTransactions
Shows the transaction history for a selected account, including type, amount, and date.
Key Features

User Management: Secure registration and login with password hashing.
Account Management: Support for multiple account types with distinct rules.
Transaction Processing: Deposits, withdrawals, and transfers with fee and limit validation.
Activity Logging: Comprehensive logging of user actions for auditing.
Currency Support: Multi-currency accounts with potential for conversion (via BankUtil).
Scalability: MySQL database ensures efficient data management.

Database Integration
The application uses a MySQL database with the following schema:

Users: Stores user information (ID, username, hashed password, personal details).
Accounts: Stores account details (ID, user ID, account type, status, balance, currency).
Transactions: Records transactions (ID, account ID, type, amount, timestamp, currency).
Logs: Stores activity logs (ID, user ID, activity type, timestamp, details).

The database is accessed using JDBC for secure and efficient connectivity.
Design Pattern
The application adheres to the MVC (Model-View-Controller) pattern:

Model: Log, Transaction, User, UserBankAccount classes represent data and business logic.
View: BankApplication, BankLogin, BankUserProfile, etc., handle user interaction.
Controller: BankUtil and view classes manage the flow between models and views.

This separation ensures clean code, modularity, and ease of maintenance.
Installation and Setup

Prerequisites:

Java Development Kit (JDK) 8 or higher.
MySQL Server 5.7 or higher.
MySQL Connector/J for JDBC connectivity.


Database Setup:

Create a MySQL database (e.g., banking_system).
Execute the provided SQL script to create tables (users, accounts, transactions, logs).
Update the JDBC connection settings (URL, username, password) in the configuration file.


Project Setup:

Clone the repository or download the source code.
Import the project into an IDE (e.g., IntelliJ IDEA, Eclipse).
Add the MySQL Connector/J library to the project dependencies.
Compile and run the BankApplication class.



Usage

Launch the application by running BankApplication.
Choose an option from the main menu:
Register: Create a new user account.
Login: Authenticate and access the user profile.
Exit: Close the application.


After login, navigate the user profile to manage accounts, perform transactions, or view logs.
Follow on-screen prompts to interact with the system.

Conclusion
The Banking System Application is a comprehensive and well-structured Java application that demonstrates the power of OOP, clean code, and database integration. It provides a robust platform for managing banking activities, including user registration, account management, and transaction processing. The use of the MVC pattern and MySQL ensures scalability, maintainability, and data integrity. This project serves as an excellent example for developers learning Java, database connectivity, and software design patterns.