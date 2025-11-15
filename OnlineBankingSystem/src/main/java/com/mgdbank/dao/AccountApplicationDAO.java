package com.mgdbank.dao;

import com.mgdbank.model.AccountApplication;
import com.mgdbank.util.DatabaseUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;

public class AccountApplicationDAO {
    
    
    private String generateAccountNumber() {
        Random random = new Random();
        long accountNumber = 1000000000L + (long)(random.nextDouble() * 9000000000L);
        return String.valueOf(accountNumber);
    }
    
    
    private boolean isAccountNumberUnique(String accountNumber) {
        String sql = "SELECT COUNT(*) FROM accounts WHERE account_number = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, accountNumber);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1) == 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
   
    private String generateUniqueAccountNumber() {
        String accountNumber;
        do {
            accountNumber = generateAccountNumber();
        } while (!isAccountNumberUnique(accountNumber));
        return accountNumber;
    }
    
    
    public boolean applyForAccount(AccountApplication application) {
        String sql = "INSERT INTO account_applications (user_id, first_name, middle_name, last_name, " +
                    "account_type, permanent_address, pin_code, pan_card_number, initial_deposit, status) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, application.getUserId());
            pstmt.setString(2, application.getFirstName());
            pstmt.setString(3, application.getMiddleName());
            pstmt.setString(4, application.getLastName());
            pstmt.setString(5, application.getAccountType());
            pstmt.setString(6, application.getPermanentAddress());
            pstmt.setString(7, application.getPinCode());
            pstmt.setString(8, application.getPanCardNumber());
            pstmt.setDouble(9, application.getInitialDeposit());
            pstmt.setString(10, application.getStatus());
            
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            System.out.println("Error applying for account: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
  
    public boolean autoApproveAccount(int applicationId) {
        Connection conn = null;
        try {
            conn = DatabaseUtil.getConnection();
            conn.setAutoCommit(false);
            
           
            AccountApplication application = getApplicationById(applicationId, conn);
            if (application == null || !"PENDING".equals(application.getStatus())) {
                return false;
            }
            
         
            String accountNumber = generateUniqueAccountNumber();
            
            String createAccountSQL = "INSERT INTO accounts (account_number, balance, account_type, user_id) VALUES (?, ?, ?, ?)";
            try (PreparedStatement pstmt = conn.prepareStatement(createAccountSQL)) {
                pstmt.setString(1, accountNumber);
                pstmt.setDouble(2, application.getInitialDeposit());
                pstmt.setString(3, application.getAccountType());
                pstmt.setInt(4, application.getUserId());
                pstmt.executeUpdate();
            }
            
            if (application.getInitialDeposit() > 0) {
                String transactionSQL = "INSERT INTO transactions (to_account_id, amount, transaction_type, description) " +
                                       "VALUES ((SELECT account_id FROM accounts WHERE account_number = ?), ?, 'DEPOSIT', 'Initial account opening deposit')";
                try (PreparedStatement pstmt = conn.prepareStatement(transactionSQL)) {
                    pstmt.setString(1, accountNumber);
                    pstmt.setDouble(2, application.getInitialDeposit());
                    pstmt.executeUpdate();
                }
            }
            
            String updateAppSQL = "UPDATE account_applications SET status = 'APPROVED', account_number = ? WHERE application_id = ?";
            try (PreparedStatement pstmt = conn.prepareStatement(updateAppSQL)) {
                pstmt.setString(1, accountNumber);
                pstmt.setInt(2, applicationId);
                pstmt.executeUpdate();
            }
            
            conn.commit();
            System.out.println("Account auto-approved: " + accountNumber + " with initial deposit: " + application.getInitialDeposit());
            return true;
            
        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) {}
            }
            System.out.println("Error auto-approving account: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException e) {}
            }
        }
    }
    
    private AccountApplication getApplicationById(int applicationId, Connection conn) throws SQLException {
        String sql = "SELECT * FROM account_applications WHERE application_id = ?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, applicationId);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return extractApplicationFromResultSet(rs);
            }
        }
        return null;
    }
    
    public List<AccountApplication> getUserApplications(int userId) {
        List<AccountApplication> applications = new ArrayList<>();
        String sql = "SELECT * FROM account_applications WHERE user_id = ? ORDER BY applied_date DESC";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                applications.add(extractApplicationFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return applications;
    }
    
    private AccountApplication extractApplicationFromResultSet(ResultSet rs) throws SQLException {
        AccountApplication application = new AccountApplication();
        application.setApplicationId(rs.getInt("application_id"));
        application.setUserId(rs.getInt("user_id"));
        application.setFirstName(rs.getString("first_name"));
        application.setMiddleName(rs.getString("middle_name"));
        application.setLastName(rs.getString("last_name"));
        application.setAccountType(rs.getString("account_type"));
        application.setPermanentAddress(rs.getString("permanent_address"));
        application.setPinCode(rs.getString("pin_code"));
        application.setPanCardNumber(rs.getString("pan_card_number"));
        application.setInitialDeposit(rs.getDouble("initial_deposit"));
        application.setStatus(rs.getString("status"));
        application.setAppliedDate(rs.getTimestamp("applied_date").toLocalDateTime());
        application.setAccountNumber(rs.getString("account_number"));
        return application;
    }
}