<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.mgdbank.model.User, com.mgdbank.model.Account, java.util.List" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    User user = (User) session.getAttribute("user");
    List<Account> accounts = (List<Account>) request.getAttribute("accounts");
    Double totalBalance = (Double) request.getAttribute("totalBalance");
    Integer totalAccounts = (Integer) request.getAttribute("totalAccounts");
    Integer recentTransactions = (Integer) request.getAttribute("recentTransactions");
    
    // Set default values if null
    if (totalBalance == null) totalBalance = 0.0;
    if (totalAccounts == null) totalAccounts = 0;
    if (recentTransactions == null) recentTransactions = 0;
%>
<!DOCTYPE html>
<html>
<head>
    <title>Dashboard - MGD Bank</title>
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
        .dashboard-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 20px;
            margin: 20px 0;
        }
        .stat-card {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center;
            border-top: 4px solid;
        }
        .stat-card.balance {
            border-top-color: #2ecc71;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        .stat-card.accounts {
            border-top-color: #3498db;
        }
        .stat-card.transactions {
            border-top-color: #e74c3c;
        }
        .stat-number {
            font-size: 32px;
            font-weight: bold;
            margin: 15px 0;
        }
        .stat-card.balance .stat-number {
            color: white;
            font-size: 36px;
        }
        .stat-card.accounts .stat-number {
            color: #3498db;
        }
        .stat-card.transactions .stat-number {
            color: #e74c3c;
        }
        .quick-actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin: 30px 0;
        }
        .action-card {
            background: white;
            padding: 25px;
            border-radius: 10px;
            text-align: center;
            text-decoration: none;
            color: #333;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            border-top: 4px solid;
        }
        .action-card:hover {
            transform: translateY(-5px);
            text-decoration: none;
            color: #333;
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }
        .action-card.transfer {
            border-top-color: #2ecc71;
        }
        .action-card.loan {
            border-top-color: #e74c3c;
        }
        .action-card.profile {
            border-top-color: #f39c12;
        }
        .icon {
            font-size: 48px;
            margin-bottom: 15px;
        }
        .logout-btn {
            background: #e74c3c;
            color: white;
            padding: 8px 15px;
            text-decoration: none;
            border-radius: 4px;
            font-size: 14px;
        }
        .logout-btn:hover {
            background: #c0392b;
        }
        .welcome-section {
            background: linear-gradient(135deg, #74b9ff 0%, #0984e3 100%);
            color: white;
            padding: 30px;
            border-radius: 10px;
            margin-bottom: 30px;
            text-align: center;
        }
        .welcome-section h1 {
            margin: 0 0 10px 0;
            font-size: 28px;
        }
        .welcome-section p {
            margin: 0;
            opacity: 0.9;
            font-size: 16px;
        }
        .accounts-preview {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin: 20px 0;
        }
        .account-preview-card {
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            border-left: 4px solid #3498db;
        }
        .account-preview-card h4 {
            margin: 0 0 10px 0;
            color: #2c3e50;
        }
        .account-number {
            color: #7f8c8d;
            font-family: monospace;
            font-size: 14px;
            margin: 5px 0;
        }
        .balance-preview {
            font-size: 20px;
            font-weight: bold;
            color: #27ae60;
            margin: 10px 0;
        }
        .view-all-btn {
            display: inline-block;
            background: #3498db;
            color: white;
            padding: 10px 20px;
            text-decoration: none;
            border-radius: 5px;
            margin-top: 15px;
        }
        .rupee-symbol {
            font-weight: bold;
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
                <li class="active"><a href="${pageContext.request.contextPath}/dashboard">Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/account">My Accounts</a></li>
                <li><a href="${pageContext.request.contextPath}/apply-account">Open New Account</a></li>
                <li><a href="${pageContext.request.contextPath}/transfer">Transfer Funds</a></li>
                <li><a href="${pageContext.request.contextPath}/loan">Loans Services</a></li>
                <li><a href="${pageContext.request.contextPath}/profile">Profile</a></li>
                <li><a href="${pageContext.request.contextPath}/transactions">Transaction History</a></li>
            </ul>
        </div>
        
        <div class="main-content">
       
            <div class="welcome-section">
                <h1>Welcome back, <%= user.getFullName() %>! 👋</h1>
                <p>Here's your banking overview</p>
            </div>
            
            <h2>Banking Dashboard</h2>
            
           
            <div class="dashboard-stats">
                <div class="stat-card balance">
                    <h3>Total Balance</h3>
                    <div class="stat-number">₹<%= String.format("%,.2f", totalBalance) %></div>
                    <p>Across All Accounts</p>
                </div>
                
                <div class="stat-card accounts">
                    <h3>Total Accounts</h3>
                    <div class="stat-number"><%= totalAccounts %></div>
                    <p>Your Bank Accounts</p>
                </div>
                
               
<div class="stat-card transactions">
    <h3>Recent Activity</h3>
    <div class="stat-number">
        <a href="${pageContext.request.contextPath}/transactions" 
           style="text-decoration: none; color: inherit;">
           <%= recentTransactions %>
        </a>
    </div>
    <p>
        <a href="${pageContext.request.contextPath}/transactions" 
           style="text-decoration: none; color: inherit;">
           Last 30 Days
        </a>
    </p>
</div>
            </div>
            
            
            <h3>Quick Actions</h3>
            <div class="quick-actions">
                <a href="${pageContext.request.contextPath}/transfer" class="action-card transfer">
                    <div class="icon">💸</div>
                    <h4>Transfer Money</h4>
                    <p>Send money to other accounts securely</p>
                </a>
                
                <a href="${pageContext.request.contextPath}/loan" class="action-card loan">
                    <div class="icon">💰</div>
                    <h4>Loans Services</h4>
                    <p>Apply for personal, home, or business loans</p>
                </a>
                
                <a href="${pageContext.request.contextPath}/profile" class="action-card profile">
                    <div class="icon">👤</div>
                    <h4>Update Profile</h4>
                    <p>Manage your personal information</p>
                </a>
            </div>
            
            
            <% if (accounts != null && !accounts.isEmpty()) { %>
            <div style="margin-top: 40px;">
                <h3>Your Accounts</h3>
                <div class="accounts-preview">
                    <% for (int i = 0; i < Math.min(accounts.size(), 3); i++) { 
                        Account account = accounts.get(i);
                    %>
                    <div class="account-preview-card">
                        <h4><%= account.getAccountType() %> Account</h4>
                        <p class="account-number"><%= account.getAccountNumber() %></p>
                        <p class="balance-preview">₹<%= String.format("%,.2f", account.getBalance()) %></p>
                    </div>
                    <% } %>
                </div>
                <% if (accounts.size() > 3) { %>
                <div style="text-align: center; margin-top: 15px;">
                    <a href="${pageContext.request.contextPath}/account" class="view-all-btn">View All Accounts</a>
                </div>
                <% } %>
            </div>
            <% } else { %>
            <div style="text-align: center; padding: 40px; background: #f8f9fa; border-radius: 10px; margin: 30px 0;">
                <h3>📭 No Accounts Found</h3>
                <p>You don't have any active bank accounts yet.</p>
                <p>Please contact Raghu S B And Punit support to open your first account.</p>
            </div>
            <% } %>
            
       
            <div style="margin-top: 40px; padding: 15px; background: #f8f9fa; border-radius: 5px; font-size: 12px; color: #666;">
                <h4>Debug Information</h4>
                <p><strong>User ID:</strong> <%= user.getUserId() %> | <strong>Username:</strong> <%= user.getUsername() %></p>
                <p><strong>Accounts in Database:</strong> <%= accounts != null ? accounts.size() : 0 %></p>
                <p><strong>Total Balance Calculated:</strong> ₹<%= String.format("%,.2f", totalBalance) %></p>
            </div>
        </div>
    </div>
</body>
</html>