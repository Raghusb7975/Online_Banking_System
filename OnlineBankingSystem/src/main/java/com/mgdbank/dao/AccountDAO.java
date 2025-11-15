package com.mgdbank.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.mgdbank.model.Account;
import com.mgdbank.util.DatabaseUtil;

public class AccountDAO {
    
    public Account getAccountById(int accountId) {
        String sql = "SELECT * FROM accounts WHERE account_id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, accountId);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return extractAccountFromResultSet(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    public Account getAccountByNumber(String accountNumber) {
        String sql = "SELECT * FROM accounts WHERE account_number = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, accountNumber);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return extractAccountFromResultSet(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    public List<Account> getAccountsByUserId(int userId) {
        List<Account> accounts = new ArrayList<>();
        String sql = "SELECT * FROM accounts WHERE user_id = ? AND is_active = TRUE";
        
        System.out.println("DEBUG: Getting accounts for user_id: " + userId);
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            
            int count = 0;
            while (rs.next()) {
                accounts.add(extractAccountFromResultSet(rs));
                count++;
            }
            
            System.out.println("DEBUG: Found " + count + " accounts for user_id: " + userId);
            
        } catch (SQLException e) {
            System.out.println("ERROR in getAccountsByUserId: " + e.getMessage());
            e.printStackTrace();
        }
        return accounts;
    }
    
    public boolean updateAccountBalance(Connection conn, int accountId, double amount) throws SQLException {
        String sql = "UPDATE accounts SET balance = balance + ? WHERE account_id = ?";
        
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setDouble(1, amount);
            pstmt.setInt(2, accountId);
            
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
        }
    }
    
    public boolean recordTransaction(Connection conn, int fromAccountId, int toAccountId, 
                                   double amount, String type, String description) throws SQLException {
        String sql = "INSERT INTO transactions (from_account_id, to_account_id, amount, transaction_type, description) VALUES (?, ?, ?, ?, ?)";
        
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, fromAccountId);
            pstmt.setInt(2, toAccountId);
            pstmt.setDouble(3, amount);
            pstmt.setString(4, type);
            pstmt.setString(5, description);
            
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
        }
    }
    
    public double getAccountBalance(Connection conn, int accountId) throws SQLException {
        String sql = "SELECT balance FROM accounts WHERE account_id = ?";
        
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, accountId);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("balance");
            }
        }
        throw new SQLException("Account not found");
    }
    
    public boolean transferFunds(int fromAccountId, int toAccountId, double amount) {
        Connection conn = null;
        try {
            conn = DatabaseUtil.getConnection();
            conn.setAutoCommit(false); // Start transaction
            
            double currentBalance = getAccountBalance(conn, fromAccountId);
            if (currentBalance < amount) {
                System.out.println("Insufficient balance. Current: " + currentBalance + ", Required: " + amount);
                return false;
            }
            
            Account recipientAccount = getAccountById(toAccountId);
            if (recipientAccount == null) {
                System.out.println("Recipient account not found: " + toAccountId);
                return false;
            }
            
            boolean deductSuccess = updateAccountBalance(conn, fromAccountId, -amount);
            if (!deductSuccess) {
                conn.rollback();
                System.out.println("Failed to deduct from sender account");
                return false;
            }
            
            boolean addSuccess = updateAccountBalance(conn, toAccountId, amount);
            if (!addSuccess) {
                conn.rollback();
                System.out.println("Failed to add to recipient account");
                return false;
            }
            
            String description = "Fund transfer to Account: " + recipientAccount.getAccountNumber();
            boolean transactionRecorded = recordTransaction(conn, fromAccountId, toAccountId, amount, "TRANSFER", description);
            if (!transactionRecorded) {
                conn.rollback();
                System.out.println("Failed to record transaction");
                return false;
            }
            
            conn.commit(); // Commit transaction
            System.out.println("Transfer successful: " + amount + " from " + fromAccountId + " to " + toAccountId);
            return true;
            
        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) {}
            }
            System.out.println("Transfer failed: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException e) {}
            }
        }
    }
    
    private Account extractAccountFromResultSet(ResultSet rs) throws SQLException {
        Account account = new Account();
        account.setAccountId(rs.getInt("account_id"));
        account.setAccountNumber(rs.getString("account_number"));
        account.setBalance(rs.getDouble("balance"));
        account.setAccountType(rs.getString("account_type"));
        account.setUserId(rs.getInt("user_id"));
        account.setCreatedAt(rs.getString("created_at"));
        return account;
    }
}