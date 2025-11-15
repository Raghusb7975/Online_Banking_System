package com.mgdbank.model;

import java.time.LocalDateTime;

public class AccountApplication {
    private int applicationId;
    private int userId;
    private String firstName;
    private String middleName;
    private String lastName;
    private String accountType;
    private String permanentAddress;
    private String pinCode;
    private String panCardNumber;
    private String status;
    private LocalDateTime appliedDate;
    private String accountNumber; // Generated after approval
    private double initialDeposit;
    
    public AccountApplication() {}
    
    public AccountApplication(int userId, String firstName, String middleName, String lastName, 
                            String accountType, String permanentAddress, String pinCode, String panCardNumber,double initialDeposit) {
        this.userId = userId;
        this.firstName = firstName;
        this.middleName = middleName;
        this.lastName = lastName;
        this.accountType = accountType;
        this.permanentAddress = permanentAddress;
        this.pinCode = pinCode;
        this.panCardNumber = panCardNumber;
        this.initialDeposit = initialDeposit;
        this.status = "PENDING";
        this.appliedDate = LocalDateTime.now();
    }
    
    // Getters and Setters
    public int getApplicationId() { return applicationId; }
    public void setApplicationId(int applicationId) { this.applicationId = applicationId; }
    
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    
    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }
    
    public String getMiddleName() { return middleName; }
    public void setMiddleName(String middleName) { this.middleName = middleName; }
    
    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }
    
    public String getAccountType() { return accountType; }
    public void setAccountType(String accountType) { this.accountType = accountType; }
    
    public String getPermanentAddress() { return permanentAddress; }
    public void setPermanentAddress(String permanentAddress) { this.permanentAddress = permanentAddress; }
    
    public String getPinCode() { return pinCode; }
    public void setPinCode(String pinCode) { this.pinCode = pinCode; }
    
    public String getPanCardNumber() { return panCardNumber; }
    public void setPanCardNumber(String panCardNumber) { this.panCardNumber = panCardNumber; }
    
    public double getInitialDeposit() { return initialDeposit; }
    public void setInitialDeposit(double initialDeposit) { this.initialDeposit = initialDeposit; }

    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public LocalDateTime getAppliedDate() { return appliedDate; }
    public void setAppliedDate(LocalDateTime appliedDate) { this.appliedDate = appliedDate; }
    
    public String getAccountNumber() { return accountNumber; }
    public void setAccountNumber(String accountNumber) { this.accountNumber = accountNumber; }
    
    // Helper method
    public String getFullName() {
        if (middleName == null || middleName.isEmpty()) {
            return firstName + " " + lastName;
        }
        return firstName + " " + middleName + " " + lastName;
    }
}