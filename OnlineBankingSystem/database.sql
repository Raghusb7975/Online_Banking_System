-- Create Database
CREATE DATABASE IF NOT EXISTS onlinebanking;
USE onlinebanking;

-- Users Table (if not exists)
CREATE TABLE IF NOT EXISTS users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

-- Accounts Table (updated with enhancements)
CREATE TABLE IF NOT EXISTS accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    account_number VARCHAR(20) UNIQUE NOT NULL,
    balance DECIMAL(15,2) DEFAULT 0.00,
    account_type VARCHAR(20) DEFAULT 'SAVINGS',
    user_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Transactions Table (using your existing structure)
CREATE TABLE IF NOT EXISTS transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    from_account_id INT,
    to_account_id INT,
    amount DECIMAL(15,2) NOT NULL,
    transaction_type VARCHAR(20) NOT NULL,
    description TEXT,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (from_account_id) REFERENCES accounts(account_id),
    FOREIGN KEY (to_account_id) REFERENCES accounts(account_id)
);

ALTER TABLE transactions 
ADD COLUMN reference_number VARCHAR(50) UNIQUE AFTER description;

-- Update existing transactions with reference numbers
UPDATE transactions SET reference_number = CONCAT('TXN', transaction_id, 'REF') 
WHERE reference_number IS NULL;

CREATE TABLE IF NOT EXISTS loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    loan_type VARCHAR(20) NOT NULL,
    loan_amount DECIMAL(15,2) NOT NULL,
    interest_rate DECIMAL(5,2) NOT NULL,
    tenure_months INT NOT NULL,
    emi_amount DECIMAL(15,2) NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING',
    applied_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    approved_date TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Account Applications Table
CREATE TABLE IF NOT EXISTS account_applications (
    application_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    last_name VARCHAR(50) NOT NULL,
    account_type VARCHAR(20) NOT NULL,
    permanent_address TEXT NOT NULL,
    pin_code VARCHAR(10) NOT NULL,
    pan_card_number VARCHAR(10) NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING',
    applied_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    account_number VARCHAR(20) UNIQUE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);


INSERT IGNORE INTO loans (loan_id, user_id, loan_type, loan_amount, interest_rate, tenure_months, emi_amount, status, applied_date) VALUES
(1, 1, 'HOME', 5000000.00, 8.5, 240, 43438.00, 'APPROVED', '2024-11-01 10:00:00'),
(2, 1, 'PERSONAL', 200000.00, 12.5, 36, 6680.00, 'PENDING', '2024-11-10 14:30:00'),
(3, 2, 'CAR', 800000.00, 9.5, 60, 16820.00, 'APPROVED', '2024-10-15 09:15:00'),
(4, 2, 'EDUCATION', 300000.00, 7.5, 48, 7250.00, 'DISBURSED', '2024-09-20 11:45:00'),
(5, 3, 'BUSINESS', 1000000.00, 11.0, 84, 17350.00, 'APPROVED', '2024-11-05 16:20:00'),
(6, 3, 'PERSONAL', 150000.00, 12.5, 24, 7100.00, 'REJECTED', '2024-10-25 13:10:00'),
(7, 4, 'HOME', 3000000.00, 8.5, 180, 29450.00, 'PENDING', '2024-11-12 08:45:00'),
(8, 4, 'EDUCATION', 500000.00, 7.5, 60, 10020.00, 'APPROVED', '2024-11-08 15:30:00');

-- Insert Sample Users (if needed)
INSERT IGNORE INTO users (user_id, username, password, email, full_name, phone) VALUES
(1, 'john_doe', 'password123', 'john.doe@email.com', 'John Doe', '9876543210'),
(2, 'jane_smith', 'password123', 'jane.smith@email.com', 'Jane Smith', '9876543211'),
(3, 'rohit_sharma', 'password123', 'rohit.sharma@email.com', 'Rohit Sharma', '9876543212');

-- Insert/Update Sample Accounts (using INSERT IGNORE to avoid duplicates)
INSERT IGNORE INTO accounts (account_id, account_number, balance, account_type, user_id) VALUES
(1, '1234567890', 50000.00, 'SAVINGS', 1),
(2, '9876543210', 25000.00, 'CURRENT', 1),
(3, '5555555555', 75000.00, 'SAVINGS', 2),
(4, '1111111111', 100000.00, 'SAVINGS', 3),
(5, '2222222222', 50000.00, 'CURRENT', 3);

-- Insert Sample Transactions (FIXED - without reference_number)
INSERT IGNORE INTO transactions (from_account_id, to_account_id, amount, transaction_type, description) VALUES
(1, 3, 5000.00, 'TRANSFER', 'Fund transfer to Jane Smith'),
(2, 4, 10000.00, 'TRANSFER', 'Business payment to Rohit'),
(3, 1, 2500.00, 'TRANSFER', 'Loan repayment from Jane'),
(NULL, 2, 30000.00, 'DEPOSIT', 'Cash deposit'),
(1, NULL, 5000.00, 'WITHDRAWAL', 'ATM withdrawal');



SELECT 'Transactions:' as '';
SELECT 
    t.transaction_id,
    t.transaction_date,
    t.amount,
    t.transaction_type,
    t.description,
    fa.account_number as from_account,
    ta.account_number as to_account,
    fu.username as from_user,
    tu.username as to_user
FROM transactions t
LEFT JOIN accounts fa ON t.from_account_id = fa.account_id
LEFT JOIN accounts ta ON t.to_account_id = ta.account_id
LEFT JOIN users fu ON fa.user_id = fu.user_id
LEFT JOIN users tu ON ta.user_id = tu.user_id
ORDER BY t.transaction_date DESC;

-- Check which transactions will appear for each user
SELECT 'User 1 Transactions:' as '';
SELECT 
    t.transaction_id,
    t.transaction_type,
    t.amount,
    fa.account_number as from_account,
    ta.account_number as to_account
FROM transactions t
LEFT JOIN accounts fa ON t.from_account_id = fa.account_id
LEFT JOIN accounts ta ON t.to_account_id = ta.account_id
WHERE fa.user_id = 1 OR ta.user_id = 1
ORDER BY t.transaction_date DESC;



INSERT INTO transactions (from_account_id, to_account_id, amount, transaction_type, description, transaction_date, reference_number) VALUES
-- Transactions for user_id 1 (from account 1 to account 3)
(1, 3, 5000.00, 'TRANSFER', 'Fund transfer to Jane Smith', NOW(), 'TXN001'),
(1, NULL, 2000.00, 'WITHDRAWAL', 'ATM withdrawal', DATE_SUB(NOW(), INTERVAL 1 DAY), 'TXN002'),
(NULL, 1, 10000.00, 'DEPOSIT', 'Cash deposit', DATE_SUB(NOW(), INTERVAL 2 DAY), 'TXN003'),

-- Transactions for user_id 2 (from account 3 to account 1)
(3, 1, 3000.00, 'TRANSFER', 'Loan repayment', DATE_SUB(NOW(), INTERVAL 3 DAY), 'TXN004'),
(3, NULL, 1500.00, 'WITHDRAWAL', 'Shopping', DATE_SUB(NOW(), INTERVAL 4 DAY), 'TXN005'),

-- More transactions
(2, 4, 8000.00, 'TRANSFER', 'Business payment', DATE_SUB(NOW(), INTERVAL 5 DAY), 'TXN006'),
(NULL, 2, 5000.00, 'DEPOSIT', 'Salary credit', DATE_SUB(NOW(), INTERVAL 6 DAY), 'TXN007'),

-- Initial deposit transactions for new accounts
(NULL, 1, 150000.00, 'DEPOSIT', 'Initial account opening deposit', DATE_SUB(NOW(), INTERVAL 7 DAY), 'TXN008'),
(NULL, 2, 75000.00, 'DEPOSIT', 'Initial account opening deposit', DATE_SUB(NOW(), INTERVAL 7 DAY), 'TXN009'),
(NULL, 3, 250000.00, 'DEPOSIT', 'Initial account opening deposit', DATE_SUB(NOW(), INTERVAL 7 DAY), 'TXN010'),
(NULL, 4, 50000.00, 'DEPOSIT', 'Initial account opening deposit', DATE_SUB(NOW(), INTERVAL 7 DAY), 'TXN011');
