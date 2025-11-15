package com.mgdbank.dao;

import com.mgdbank.model.Transaction;
import com.mgdbank.util.DatabaseUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class TransactionDAO {
    
    public int getRecentTransactionsCount(int userId) {
        String sql = "SELECT COUNT(DISTINCT t.transaction_id) as transaction_count " +
                    "FROM transactions t " +
                    "WHERE (t.from_account_id IN (SELECT account_id FROM accounts WHERE user_id = ?) " +
                    "   OR t.to_account_id IN (SELECT account_id FROM accounts WHERE user_id = ?)) " +
                    "AND t.transaction_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            pstmt.setInt(2, userId);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                int count = rs.getInt("transaction_count");
                System.out.println("DEBUG: Found " + count + " recent transactions for user_id: " + userId);
                return count;
            }
        } catch (SQLException e) {
            System.out.println("ERROR in getRecentTransactionsCount: " + e.getMessage());
            e.printStackTrace();
        }
        return 0;
    }
    
    public List<Transaction> getTransactionHistory(int userId) {
        List<Transaction> transactions = new ArrayList<>();
        
        System.out.println("=== DEBUG: Starting getTransactionHistory for user_id: " + userId + " ===");
        
        String sql = "SELECT t.*, " +
                    "fa.account_number as from_account_number, " +
                    "ta.account_number as to_account_number, " +
                    "fu.username as from_user_name, " +
                    "tu.username as to_user_name " +
                    "FROM transactions t " +
                    "LEFT JOIN accounts fa ON t.from_account_id = fa.account_id " +
                    "LEFT JOIN accounts ta ON t.to_account_id = ta.account_id " +
                    "LEFT JOIN users fu ON fa.user_id = fu.user_id " +
                    "LEFT JOIN users tu ON ta.user_id = tu.user_id " +
                    "ORDER BY t.transaction_date DESC " +
                    "LIMIT 50";
        
        System.out.println("DEBUG: Using SIMPLE query - getting ALL transactions");
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            ResultSet rs = pstmt.executeQuery();
            
            int count = 0;
            while (rs.next()) {
                Transaction transaction = extractTransactionFromResultSet(rs);
                transactions.add(transaction);
                count++;
                
                System.out.println("DEBUG: Transaction " + count + 
                                  " - ID: " + transaction.getTransactionId() +
                                  " - Type: " + transaction.getTransactionType() +
                                  " - Amount: " + transaction.getAmount() +
                                  " - From Acc: " + transaction.getFromAccountNumber() +
                                  " - To Acc: " + transaction.getToAccountNumber() +
                                  " - From User: " + transaction.getFromUserName() +
                                  " - To User: " + transaction.getToUserName());
            }
            
            System.out.println("DEBUG: Retrieved " + count + " total transactions from database");
            
        } catch (SQLException e) {
            System.out.println("ERROR in getTransactionHistory: " + e.getMessage());
            e.printStackTrace();
        }
        
        return transactions;
    }
    
    public List<Transaction> getUserSpecificTransactions(int userId) {
        List<Transaction> transactions = new ArrayList<>();
        
        System.out.println("=== DEBUG: Getting user-specific transactions for user_id: " + userId + " ===");
        
        List<Integer> accountIds = new ArrayList<>();
        String accountSql = "SELECT account_id FROM accounts WHERE user_id = ?";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(accountSql)) {
            
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                accountIds.add(rs.getInt("account_id"));
            }
            
            System.out.println("DEBUG: User " + userId + " has accounts: " + accountIds);
            
        } catch (SQLException e) {
            System.out.println("ERROR getting user accounts: " + e.getMessage());
            return transactions;
        }
        
        if (accountIds.isEmpty()) {
            System.out.println("DEBUG: User has no accounts, no transactions to show");
            return transactions;
        }
        
        StringBuilder sql = new StringBuilder(
            "SELECT t.*, " +
            "fa.account_number as from_account_number, " +
            "ta.account_number as to_account_number, " +
            "fu.username as from_user_name, " +
            "tu.username as to_user_name " +
            "FROM transactions t " +
            "LEFT JOIN accounts fa ON t.from_account_id = fa.account_id " +
            "LEFT JOIN accounts ta ON t.to_account_id = ta.account_id " +
            "LEFT JOIN users fu ON fa.user_id = fu.user_id " +
            "LEFT JOIN users tu ON ta.user_id = tu.user_id " +
            "WHERE "
        );
        
        for (int i = 0; i < accountIds.size(); i++) {
            if (i > 0) {
                sql.append(" OR ");
            }
            sql.append("t.from_account_id = ? OR t.to_account_id = ?");
        }
        
        sql.append(" ORDER BY t.transaction_date DESC LIMIT 50");
        
        System.out.println("DEBUG: User-specific query: " + sql.toString());
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {
            
            int paramIndex = 1;
            for (Integer accountId : accountIds) {
                pstmt.setInt(paramIndex++, accountId);
                pstmt.setInt(paramIndex++, accountId);
            }
            
            ResultSet rs = pstmt.executeQuery();
            
            int count = 0;
            while (rs.next()) {
                Transaction transaction = extractTransactionFromResultSet(rs);
                transactions.add(transaction);
                count++;
                
                System.out.println("DEBUG: User-specific Transaction " + count + 
                                  " - ID: " + transaction.getTransactionId() +
                                  " - Type: " + transaction.getTransactionType());
            }
            
            System.out.println("DEBUG: Retrieved " + count + " user-specific transactions");
            
        } catch (SQLException e) {
            System.out.println("ERROR in getUserSpecificTransactions: " + e.getMessage());
            e.printStackTrace();
        }
        
        return transactions;
    }
    
    private Transaction extractTransactionFromResultSet(ResultSet rs) throws SQLException {
        Transaction transaction = new Transaction();
        transaction.setTransactionId(rs.getInt("transaction_id"));
        transaction.setFromAccountId(rs.getInt("from_account_id"));
        transaction.setToAccountId(rs.getInt("to_account_id"));
        transaction.setAmount(rs.getDouble("amount"));
        transaction.setTransactionType(rs.getString("transaction_type"));
        transaction.setDescription(rs.getString("description"));
        
        Timestamp timestamp = rs.getTimestamp("transaction_date");
        if (timestamp != null) {
            transaction.setTransactionDate(timestamp.toLocalDateTime());
        }
        
        transaction.setStatus(rs.getString("status"));
        transaction.setReferenceNumber(rs.getString("reference_number"));
        
        transaction.setFromAccountNumber(rs.getString("from_account_number"));
        transaction.setToAccountNumber(rs.getString("to_account_number"));
        transaction.setFromUserName(rs.getString("from_user_name"));
        transaction.setToUserName(rs.getString("to_user_name"));
        
        return transaction;
    }
}