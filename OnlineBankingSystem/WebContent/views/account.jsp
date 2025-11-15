<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.mgdbank.model.User, com.mgdbank.model.Account, java.util.List" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    User user = (User) session.getAttribute("user");
    List<Account> accounts = (List<Account>) request.getAttribute("accounts");
    Account primaryAccount = (Account) session.getAttribute("account");
%>
<!DOCTYPE html>
<html>
<head>
    <title>My Accounts - MGD Bank</title>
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
        .account-card {
            background: white;
            border-radius: 10px;
            padding: 20px;
            margin: 15px 0;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            border-left: 4px solid #3498db;
        }
        .balance-amount {
            font-size: 24px;
            font-weight: bold;
            color: #27ae60;
            margin: 10px 0;
        }
        .account-number {
            color: #7f8c8d;
            font-family: monospace;
            font-size: 16px;
        }
        .account-type {
            background: #3498db;
            color: white;
            padding: 4px 12px;
            border-radius: 15px;
            font-size: 12px;
            display: inline-block;
            margin-bottom: 10px;
        }
        .primary-account {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-left: 4px solid #2ecc71;
        }
        .primary-account .balance-amount {
            color: white;
            font-size: 32px;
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
        .debug-info {
            background: #f8f9fa;
            padding: 15px;
            margin: 15px 0;
            border-radius: 5px;
            border-left: 4px solid #f39c12;
            font-size: 14px;
        }
        .debug-info h4 {
            margin-top: 0;
            color: #e67e22;
        }
        .quick-actions {
            display: flex;
            gap: 15px;
            margin-top: 30px;
        }
        .action-btn {
            background: #2ecc71;
            color: white;
            padding: 12px 25px;
            text-decoration: none;
            border-radius: 5px;
            font-weight: bold;
            text-align: center;
            flex: 1;
        }
        .action-btn.secondary {
            background: #3498db;
        }
        .no-accounts {
            text-align: center;
            padding: 40px;
            color: #7f8c8d;
            background: #f8f9fa;
            border-radius: 10px;
            margin: 20px 0;
        }
        .account-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin: 20px 0;
        }
        .stat-card {
            background: white;
            padding: 20px;
            border-radius: 10px;
            text-align: center;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        .stat-number {
            font-size: 24px;
            font-weight: bold;
            color: #2c3e50;
            margin: 10px 0;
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
                <li class="active"><a href="${pageContext.request.contextPath}/account">My Accounts</a></li>
                <li><a href="${pageContext.request.contextPath}/apply-account">Open New Account</a></li>
                <li><a href="${pageContext.request.contextPath}/transfer">Transfer Funds</a></li>
                <li><a href="${pageContext.request.contextPath}/loan">Loan Services</a></li>
                <li><a href="${pageContext.request.contextPath}/profile">Profile</a></li>
 				<li><a href="${pageContext.request.contextPath}/transactions">Transaction History</a></li>           
            </ul>
        </div>
        
        <div class="main-content">
            <h2>My Accounts</h2>
            

            
            <% if (accounts != null && !accounts.isEmpty()) { %>
            <div class="account-stats">
                <div class="stat-card">
                    <h4>Total Accounts</h4>
                    <div class="stat-number"><%= accounts.size() %></div>
                </div>
                <div class="stat-card">
                    <h4>Total Balance</h4>
                    <div class="stat-number">
                        ₹<%= String.format("%,.2f", accounts.stream().mapToDouble(Account::getBalance).sum()) %>
                    </div>
                </div>
                <div class="stat-card">
                    <h4>Account Types</h4>
                    <div class="stat-number">
                        <%= accounts.stream().map(Account::getAccountType).distinct().count() %>
                    </div>
                </div>
            </div>
            <% } %>
            
            <% if (primaryAccount != null) { %>
                <div class="account-card primary-account">
                    <h3>🏦 Primary Account Balance</h3>
                    <div class="balance-amount">₹<%= String.format("%,.2f", primaryAccount.getBalance()) %></div>
                    <p><strong>Account Number:</strong> <%= primaryAccount.getAccountNumber() %></p>
                    <p><strong>Account Type:</strong> 
                        <span class="account-type" style="background: rgba(255,255,255,0.3);">
                            <%= primaryAccount.getAccountType() %>
                        </span>
                    </p>
                    <% if (primaryAccount.getCreatedAt() != null) { %>
                        <p><strong>Opened:</strong> <%= primaryAccount.getCreatedAt() %></p>
                    <% } %>
                </div>
            <% } %>
            
            <div class="accounts-list">
                <% if (accounts != null && !accounts.isEmpty()) { %>
                    <h3>All Your Accounts</h3>
                    <% for (Account account : accounts) { 
                        boolean isPrimary = primaryAccount != null && primaryAccount.getAccountId() == account.getAccountId();
                        if (!isPrimary) {
                    %>
                        <div class="account-card">
                            <span class="account-type"><%= account.getAccountType() %></span>
                            <h3><%= account.getAccountType() %> Account</h3>
                            <p class="account-number"><strong>Account No:</strong> <%= account.getAccountNumber() %></p>
                            <p class="balance-amount">₹<%= String.format("%,.2f", account.getBalance()) %></p>
                            <% if (account.getCreatedAt() != null) { %>
                                <p style="color: #7f8c8d; font-size: 12px; margin: 5px 0;">
                                    <strong>Created:</strong> <%= account.getCreatedAt() %>
                                </p>
                            <% } %>
                        </div>
                    <% } 
                       } %>
         <% } else { %>
    <div class="no-accounts">
        <h3>📭 No Accounts Found</h3>
        <p>You don't have any active bank accounts yet.</p>
        <div style="margin-top: 20px;">
            <a href="${pageContext.request.contextPath}/apply-account" 
               style="background: #2ecc71; color: white; padding: 12px 25px; text-decoration: none; border-radius: 5px; font-weight: bold; display: inline-block;">
               🏦 Open Your First Account
            </a>
        </div>
        <div style="margin-top: 15px; font-size: 14px; color: #7f8c8d;">
            <p>Open a new account with minimum initial deposit of ₹500</p>
            <p>Higher deposits earn better interest rates!</p>
        </div>
    </div>
<% } %>
            </div>
            
            <div class="quick-actions">
                <a href="${pageContext.request.contextPath}/transfer" class="action-btn">
                    💸 Transfer Funds
                </a>
                <a href="${pageContext.request.contextPath}/dashboard" class="action-btn secondary">
                    📊 Back to Dashboard
                </a>
            </div>

            <% if (accounts == null || accounts.isEmpty()) { %>
            <div style="margin-top: 30px; padding: 20px; background: #e8f4fd; border-radius: 10px; border-left: 4px solid #3498db;">
                <h4 style="margin-top: 0; color: #2c3e50;">💡 Need Help?</h4>
                <p style="margin: 10px 0; color: #2c3e50;">
                    If you're seeing "No Accounts Found" but expect to have accounts, this could be because:
                </p>
                <ul style="color: #2c3e50;">
                    <li>Your user account is not linked to any bank accounts in the database</li>
                    <li>The database doesn't have sample data for your user ID</li>
                    <li>There might be a connection issue with the database</li>
                </ul>
                <p style="margin: 10px 0; color: #2c3e50;">
                    <strong>Solution:</strong> Run the SQL script to add sample accounts to the database.
                </p>
            </div>
            <% } %>
        </div>
    </div>

    <script>
        <% if (accounts == null || accounts.isEmpty()) { %>
            console.log("No accounts found for user: <%= user.getUsername() %> (ID: <%= user.getUserId() %>)");
        <% } else { %>
            console.log("Found <%= accounts.size() %> accounts for user: <%= user.getUsername() %>");
        <% } %>
    </script>
</body>
</html>