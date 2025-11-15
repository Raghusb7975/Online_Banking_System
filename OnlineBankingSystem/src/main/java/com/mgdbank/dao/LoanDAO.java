package com.mgdbank.dao;

import com.mgdbank.model.Loan;
import com.mgdbank.util.DatabaseUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class LoanDAO {
    
    public boolean applyForLoan(Loan loan) {
        String sql = "INSERT INTO loans (user_id, loan_type, loan_amount, interest_rate, tenure_months, emi_amount, status) VALUES (?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            // Calculate EMI and set interest rate based on loan type
            double interestRate = getInterestRateForLoanType(loan.getLoanType());
            double emi = calculateEMI(loan.getLoanAmount(), interestRate, loan.getTenureMonths());
            
            pstmt.setInt(1, loan.getUserId());
            pstmt.setString(2, loan.getLoanType());
            pstmt.setDouble(3, loan.getLoanAmount());
            pstmt.setDouble(4, interestRate);
            pstmt.setInt(5, loan.getTenureMonths());
            pstmt.setDouble(6, emi);
            pstmt.setString(7, "PENDING");
            
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public List<Loan> getLoansByUserId(int userId) {
        List<Loan> loans = new ArrayList<>();
        String sql = "SELECT * FROM loans WHERE user_id = ? ORDER BY applied_date DESC";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                loans.add(extractLoanFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return loans;
    }
    
    private double getInterestRateForLoanType(String loanType) {
        switch (loanType.toUpperCase()) {
            case "HOME": return 8.5;
            case "CAR": return 9.5;
            case "PERSONAL": return 12.5;
            case "BUSINESS": return 11.0;
            case "EDUCATION": return 7.5;
            default: return 12.0;
        }
    }
    
    private double calculateEMI(double principal, double annualRate, int tenureMonths) {
        double monthlyRate = annualRate / 12 / 100;
        return (principal * monthlyRate * Math.pow(1 + monthlyRate, tenureMonths)) 
                / (Math.pow(1 + monthlyRate, tenureMonths) - 1);
    }
    
    private Loan extractLoanFromResultSet(ResultSet rs) throws SQLException {
        Loan loan = new Loan();
        loan.setLoanId(rs.getInt("loan_id"));
        loan.setUserId(rs.getInt("user_id"));
        loan.setLoanType(rs.getString("loan_type"));
        loan.setLoanAmount(rs.getDouble("loan_amount"));
        loan.setInterestRate(rs.getDouble("interest_rate"));
        loan.setTenureMonths(rs.getInt("tenure_months"));
        loan.setEmiAmount(rs.getDouble("emi_amount"));
        loan.setStatus(rs.getString("status"));
        loan.setAppliedDate(rs.getTimestamp("applied_date").toLocalDateTime());
        if (rs.getTimestamp("approved_date") != null) {
            loan.setApprovedDate(rs.getTimestamp("approved_date").toLocalDateTime());
        }
        return loan;
    }
}