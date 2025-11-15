package com.mgdbank.model;

import java.time.LocalDateTime;

public class Transaction {
    private int transactionId;
    private int fromAccountId;
    private int toAccountId;
    private double amount;
    private String transactionType;
    private String description;
    private LocalDateTime transactionDate;
    private String status;
    private String referenceNumber;
    private String fromAccountNumber;
    private String toAccountNumber;
    private String fromUserName;
    private String toUserName;
    
    public Transaction() {}
    
    public Transaction(int fromAccountId, int toAccountId, double amount, String transactionType, String description) {
        this.fromAccountId = fromAccountId;
        this.toAccountId = toAccountId;
        this.amount = amount;
        this.transactionType = transactionType;
        this.description = description;
        this.transactionDate = LocalDateTime.now();
        this.status = "SUCCESS";
    }
    
    public int getTransactionId() { return transactionId; }
    public void setTransactionId(int transactionId) { this.transactionId = transactionId; }
    
    public int getFromAccountId() { return fromAccountId; }
    public void setFromAccountId(int fromAccountId) { this.fromAccountId = fromAccountId; }
    
    public int getToAccountId() { return toAccountId; }
    public void setToAccountId(int toAccountId) { this.toAccountId = toAccountId; }
    
    public double getAmount() { return amount; }
    public void setAmount(double amount) { this.amount = amount; }
    
    public String getTransactionType() { return transactionType; }
    public void setTransactionType(String transactionType) { this.transactionType = transactionType; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public LocalDateTime getTransactionDate() { return transactionDate; }
    public void setTransactionDate(LocalDateTime transactionDate) { this.transactionDate = transactionDate; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public String getReferenceNumber() { return referenceNumber; }
    public void setReferenceNumber(String referenceNumber) { this.referenceNumber = referenceNumber; }
    
    public String getFromAccountNumber() { return fromAccountNumber; }
    public void setFromAccountNumber(String fromAccountNumber) { this.fromAccountNumber = fromAccountNumber; }
    
    public String getToAccountNumber() { return toAccountNumber; }
    public void setToAccountNumber(String toAccountNumber) { this.toAccountNumber = toAccountNumber; }
    
    public String getFromUserName() { return fromUserName; }
    public void setFromUserName(String fromUserName) { this.fromUserName = fromUserName; }
    
    public String getToUserName() { return toUserName; }
    public void setToUserName(String toUserName) { this.toUserName = toUserName; }
    

    public String getDisplayText(User currentUser) {
        if (currentUser == null) {
            return transactionType;
        }
        
        boolean isFromCurrentUser = fromUserName != null && fromUserName.equals(currentUser.getFullName());
        boolean isToCurrentUser = toUserName != null && toUserName.equals(currentUser.getFullName());
        
        switch (transactionType) {
            case "TRANSFER":
                if (isFromCurrentUser && !isToCurrentUser) {
                    return "Transfer to " + (toAccountNumber != null ? toAccountNumber : "another account");
                } else if (!isFromCurrentUser && isToCurrentUser) {
                    return "Transfer from " + (fromAccountNumber != null ? fromAccountNumber : "another account");
                } else {
                    return "Transfer between accounts";
                }
            case "DEPOSIT":
                return "Cash Deposit";
            case "WITHDRAWAL":
                return "Cash Withdrawal";
            case "INTEREST":
                return "Interest Credit";
            default:
                return transactionType;
        }
    }

    public String getTransactionIcon(User currentUser) {
        if (currentUser == null) {
            return "📊";
        }
        
        boolean isFromCurrentUser = fromUserName != null && fromUserName.equals(currentUser.getFullName());
        boolean isToCurrentUser = toUserName != null && toUserName.equals(currentUser.getFullName());
        
        switch (transactionType) {
            case "TRANSFER":
                if (isFromCurrentUser && !isToCurrentUser) {
                    return "📤"; // Money going out
                } else if (!isFromCurrentUser && isToCurrentUser) {
                    return "📥"; // Money coming in
                } else {
                    return "💸"; // Internal transfer
                }
            case "DEPOSIT":
                return "💰";
            case "WITHDRAWAL":
                return "💳";
            case "INTEREST":
                return "🎁";
            default:
                return "📊";
        }
    }
}