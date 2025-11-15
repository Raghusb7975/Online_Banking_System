<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.mgdbank.model.User, com.mgdbank.model.Transaction, java.util.List" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    User user = (User) session.getAttribute("user");
    List<Transaction> transactions = (List<Transaction>) request.getAttribute("transactions");
    List<Transaction> userTransactions = (List<Transaction>) request.getAttribute("userTransactions");
    Integer debugUserId = (Integer) request.getAttribute("debugUserId");
    Integer debugAllTransactionCount = (Integer) request.getAttribute("debugAllTransactionCount");
    Integer debugUserTransactionCount = (Integer) request.getAttribute("debugUserTransactionCount");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Transaction History - MGD Bank</title>
    <style>
        body { 
            font-family: Arial, sans-serif; 
            margin: 0; 
            padding: 0; 
            background: #f5f5f5; 
        }
        .header {
            background: #2c3e50;
            color: white;
            padding: 15px 0;
        }
        .header .container {
            max-width: 1200px;
            margin: 0 auto;
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0 20px;
        }
        .dashboard {
            display: flex;
            max-width: 1200px;
            margin: 20px auto;
            background: white;
            border-radius: 10px;
            box-shadow: 0 0 10px rgba(0,0,0,0.1);
            min-height: 600px;
        }
        .sidebar {
            width: 250px;
            background: #34495e;
            padding: 20px 0;
            border-radius: 10px 0 0 10px;
        }
        .sidebar ul {
            list-style: none;
            padding: 0;
            margin: 0;
        }
        .sidebar li {
            margin: 0;
        }
        .sidebar a {
            display: block;
            padding: 15px 25px;
            color: #ecf0f1;
            text-decoration: none;
            border-left: 4px solid transparent;
            transition: all 0.3s ease;
        }
        .sidebar a:hover {
            background: #2c3e50;
            border-left-color: #3498db;
        }
        .sidebar .active a {
            background: #2c3e50;
            border-left-color: #2ecc71;
            font-weight: bold;
        }
        .main-content {
            flex: 1;
            padding: 30px;
        }
        .logout-btn {
            background: #e74c3c;
            color: white;
            padding: 8px 15px;
            text-decoration: none;
            border-radius: 4px;
            font-size: 14px;
        }
        .transaction-card {
            background: white;
            border-radius: 10px;
            padding: 20px;
            margin: 15px 0;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            border-left: 4px solid #3498db;
            transition: transform 0.2s ease;
        }
        .transaction-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }
        .transaction-card.credit { border-left-color: #2ecc71; }
        .transaction-card.debit { border-left-color: #e74c3c; }
        .transaction-card.internal { border-left-color: #3498db; }
        .transaction-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 10px;
        }
        .transaction-icon {
            font-size: 24px;
            margin-right: 10px;
        }
        .transaction-amount {
            font-size: 20px;
            font-weight: bold;
        }
        .transaction-amount.credit { color: #2ecc71; }
        .transaction-amount.debit { color: #e74c3c; }
        .transaction-amount.internal { color: #3498db; }
        .transaction-details {
            color: #7f8c8d;
            font-size: 14px;
            margin: 5px 0;
        }
        .transaction-date {
            color: #95a5a6;
            font-size: 12px;
            margin-top: 10px;
        }
        .transaction-status {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: bold;
        }
        .status-success { background: #d4edda; color: #155724; }
        .status-pending { background: #fff3cd; color: #856404; }
        .status-failed { background: #f8d7da; color: #721c24; }
        .no-transactions {
            text-align: center;
            padding: 40px;
            color: #7f8c8d;
        }
        .debug-info {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 5px;
            margin: 15px 0;
            border-left: 4px solid #f39c12;
            font-size: 14px;
            color: #666;
        }
        .debug-info h4 {
            margin-top: 0;
            color: #e67e22;
        }
        .account-badge {
            display: inline-block;
            background: #3498db;
            color: white;
            padding: 2px 8px;
            border-radius: 10px;
            font-size: 11px;
            margin-left: 5px;
        }
        .account-badge.own { background: #2ecc71; }
        .account-badge.other { background: #e74c3c; }
        .test-buttons {
            margin: 20px 0;
            text-align: center;
        }
        .test-btn {
            background: #9b59b6;
            color: white;
            padding: 10px 20px;
            text-decoration: none;
            border-radius: 5px;
            margin: 0 10px;
            display: inline-block;
        }
    </style>
</head>
<body>
    <div class="header">
        <div class="container">
            <h1>MGD Bank</h1>
            <div class="user-info">
                <span>Welcome, <%= user.getFullName() %></span>
                <a href="${pageContext.request.contextPath}/auth?action=logout" class="logout-btn">Logout</a>
            </div>
        </div>
    </div>
    
    <div class="dashboard">
        <div class="sidebar">
            <ul>
                <li><a href="${pageContext.request.contextPath}/dashboard">Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/account">My Accounts</a></li>
                <li><a href="${pageContext.request.contextPath}/transfer">Transfer Funds</a></li>
                <li><a href="${pageContext.request.contextPath}/loan">Loan Services</a></li>
                <li><a href="${pageContext.request.contextPath}/apply-account">Open New Account</a></li>
                <li class="active"><a href="${pageContext.request.contextPath}/transactions">Transaction History</a></li>
                <li><a href="${pageContext.request.contextPath}/profile">Profile</a></li>
            </ul>
        </div>
        
        <div class="main-content">
            <h2>📊 Transaction History</h2>
            <p>View all banking transactions</p>
            
          

            
            <div class="test-buttons">
                <a href="${pageContext.request.contextPath}/transfer" class="test-btn">
                    💸 Create Test Transfer
                </a>
                <a href="${pageContext.request.contextPath}/account" class="test-btn">
                    🏦 Check Accounts
                </a>
                <button onclick="location.reload()" class="test-btn">
                    🔄 Refresh Page
                </button>
            </div>
            
            
            <% if (transactions != null && !transactions.isEmpty()) { %>
                <h3>All Transactions in Database (<%= transactions.size() %> found)</h3>
                <div id="transactionsList">
                    <% for (Transaction transaction : transactions) { 
                        
                        boolean isFromCurrentUser = transaction.getFromUserName() != null && 
                                                  transaction.getFromUserName().equals(user.getUsername());
                        boolean isToCurrentUser = transaction.getToUserName() != null && 
                                                transaction.getToUserName().equals(user.getUsername());
                        
                        boolean involvesCurrentUser = isFromCurrentUser || isToCurrentUser;
                        String cardClass = involvesCurrentUser ? "internal" : "debit";
                        String amountClass = involvesCurrentUser ? "internal" : "debit";
                        String amountSign = involvesCurrentUser ? "↔" : "−";
                        
                        // Determine display text
                        String displayText = transaction.getTransactionType();
                        String transactionIcon = "📊";
                        
                        if (transaction.getTransactionType().equals("TRANSFER")) {
                            if (isFromCurrentUser && isToCurrentUser) {
                                displayText = "Internal Transfer (Your Accounts)";
                                transactionIcon = "💸";
                            } else if (isFromCurrentUser) {
                                displayText = "Transfer Sent";
                                transactionIcon = "📤";
                                cardClass = "debit";
                                amountClass = "debit";
                                amountSign = "−";
                            } else if (isToCurrentUser) {
                                displayText = "Transfer Received";
                                transactionIcon = "📥";
                                cardClass = "credit";
                                amountClass = "credit";
                                amountSign = "+";
                            } else {
                                displayText = "Transfer (Other Users)";
                                transactionIcon = "💸";
                            }
                        } else if (transaction.getTransactionType().equals("DEPOSIT")) {
                            displayText = "Cash Deposit";
                            transactionIcon = "💰";
                            if (isToCurrentUser) {
                                cardClass = "credit";
                                amountClass = "credit";
                                amountSign = "+";
                            }
                        } else if (transaction.getTransactionType().equals("WITHDRAWAL")) {
                            displayText = "Cash Withdrawal";
                            transactionIcon = "💳";
                            if (isFromCurrentUser) {
                                cardClass = "debit";
                                amountClass = "debit";
                                amountSign = "−";
                            }
                        }
                    %>
                    <div class="transaction-card <%= cardClass %>">
                        <div class="transaction-header">
                            <div style="display: flex; align-items: center;">
                                <span class="transaction-icon"><%= transactionIcon %></span>
                                <div>
                                    <h4 style="margin: 0; color: #2c3e50;"><%= displayText %></h4>
                                    <p class="transaction-details">
                                        <%= transaction.getDescription() != null ? transaction.getDescription() : "No description" %>
                                        <% if (involvesCurrentUser) { %>
                                            <span class="account-badge own">Your Transaction</span>
                                        <% } else { %>
                                            <span class="account-badge other">Other Users</span>
                                        <% } %>
                                    </p>
                                </div>
                            </div>
                            <div class="transaction-amount <%= amountClass %>">
                                <%= amountSign %>₹<%= String.format("%,.2f", transaction.getAmount()) %>
                            </div>
                        </div>
                        
                        <div class="transaction-details">
                            <!-- From Account -->
                            <% if (transaction.getFromAccountId() > 0 && transaction.getFromAccountNumber() != null) { %>
                                <div style="margin-bottom: 5px;">
                                    <strong>From Account:</strong> 
                                    <%= transaction.getFromAccountNumber() %>
                                    <% if (transaction.getFromUserName() != null) { %>
                                        <span class="account-badge <%= isFromCurrentUser ? "own" : "other" %>">
                                            <%= transaction.getFromUserName() %> <%= isFromCurrentUser ? "(You)" : "" %>
                                        </span>
                                    <% } %>
                                </div>
                            <% } else if (transaction.getTransactionType().equals("DEPOSIT")) { %>
                                <div style="margin-bottom: 5px;">
                                    <strong>From:</strong> External Source
                                </div>
                            <% } %>
                            
                            <!-- To Account -->
                            <% if (transaction.getToAccountId() > 0 && transaction.getToAccountNumber() != null) { %>
                                <div style="margin-bottom: 5px;">
                                    <strong>To Account:</strong> 
                                    <%= transaction.getToAccountNumber() %>
                                    <% if (transaction.getToUserName() != null) { %>
                                        <span class="account-badge <%= isToCurrentUser ? "own" : "other" %>">
                                            <%= transaction.getToUserName() %> <%= isToCurrentUser ? "(You)" : "" %>
                                        </span>
                                    <% } %>
                                </div>
                            <% } else if (transaction.getTransactionType().equals("WITHDRAWAL")) { %>
                                <div style="margin-bottom: 5px;">
                                    <strong>To:</strong> External
                                </div>
                            <% } %>
                            
                            <!-- Transaction Details -->
                            <div style="margin-bottom: 5px;">
                                <strong>Type:</strong> <%= transaction.getTransactionType() %>
                                | <strong>ID:</strong> <%= transaction.getTransactionId() %>
                                <% if (transaction.getReferenceNumber() != null) { %>
                                    | <strong>Ref:</strong> <%= transaction.getReferenceNumber() %>
                                <% } %>
                            </div>
                        </div>
                        
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 10px;">
                            <span class="transaction-date">
                                📅 <%= transaction.getTransactionDate() != null ? transaction.getTransactionDate() : "Date not set" %>
                            </span>
                            <span class="transaction-status status-<%= transaction.getStatus() != null ? transaction.getStatus().toLowerCase() : "success" %>">
                                <%= transaction.getStatus() != null ? transaction.getStatus() : "SUCCESS" %>
                                <%= involvesCurrentUser ? " • YOURS" : "" %>
                            </span>
                        </div>
                    </div>
                    <% } %>
                </div>
                
                <!-- User-Specific Transactions Summary -->
                <% if (userTransactions != null && !userTransactions.isEmpty()) { %>
                    <div style="margin-top: 40px; padding: 20px; background: #e8f4fd; border-radius: 10px;">
                        <h3>✅ Your Personal Transactions (<%= userTransactions.size() %> found)</h3>
                        <p>These transactions directly involve your accounts:</p>
                        <ul>
                            <% for (Transaction userTx : userTransactions) { %>
                                <li>
                                    <strong><%= userTx.getTransactionType() %>:</strong> 
                                    ₹<%= String.format("%,.2f", userTx.getAmount()) %> - 
                                    <%= userTx.getDescription() %>
                                    (<%= userTx.getTransactionDate() != null ? userTx.getTransactionDate() : "No date" %>)
                                </li>
                            <% } %>
                        </ul>
                    </div>
                <% } %>
                
            <% } else { %>
                <div class="no-transactions">
                    <h3>❌ NO TRANSACTIONS FOUND IN DATABASE</h3>
                   
                    <div style="margin-top: 20px;">
                        <a href="${pageContext.request.contextPath}/transfer" 
                           style="background: #2ecc71; color: white; padding: 12px 25px; text-decoration: none; border-radius: 5px; font-weight: bold; display: inline-block; margin-right: 10px;">
                           💸 Create Test Transaction
                        </a>
                        <a href="${pageContext.request.contextPath}/dashboard" 
                           style="background: #3498db; color: white; padding: 12px 25px; text-decoration: none; border-radius: 5px; font-weight: bold; display: inline-block;">
                           📊 Back to Dashboard
                        </a>
                    </div>
                </div>
            <% } %>
        </div>
    </div>

    <script>

        document.getElementById('pageLoadTime').textContent = new Date().toLocaleString();
        
        // Add console logging
        console.log('Transaction History Page Loaded');
        console.log('User:', '<%= user.getUsername() %>');
        console.log('Transaction Count:', <%= transactions != null ? transactions.size() : 0 %>);
        
       
        setInterval(() => {
            console.log('Auto-refreshing transaction history...');
            location.reload();
        }, 30000);
    </script>
</body>
</html>