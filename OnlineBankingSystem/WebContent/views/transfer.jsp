<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mgdbank.model.User, com.mgdbank.model.Account, java.util.List" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    User user = (User) session.getAttribute("user");
    List<Account> accounts = (List<Account>) request.getAttribute("accounts");
    Account currentAccount = (Account) session.getAttribute("account");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Fund Transfer - MGD Bank</title>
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
        .container { 
            max-width: 600px; 
            background: white; 
            padding: 30px; 
            border-radius: 10px; 
            box-shadow: 0 0 10px rgba(0,0,0,0.1); 
        }
        .form-group { 
            margin-bottom: 20px; 
        }
        label { 
            display: block; 
            margin-bottom: 5px; 
            font-weight: bold; 
            color: #333; 
        }
        input, select, textarea { 
            width: 100%; 
            padding: 12px; 
            border: 1px solid #ddd; 
            border-radius: 5px; 
            font-size: 16px; 
            box-sizing: border-box;
        }
        input:focus, select:focus, textarea:focus {
            border-color: #3498db;
            outline: none;
            box-shadow: 0 0 5px rgba(52, 152, 219, 0.3);
        }
        button { 
            background: #2ecc71; 
            color: white; 
            padding: 15px 40px; 
            border: none; 
            border-radius: 5px; 
            cursor: pointer; 
            font-size: 16px; 
            font-weight: bold;
            width: 100%;
            transition: background 0.3s ease;
        }
        button:hover { 
            background: #27ae60; 
        }
        .alert { 
            padding: 15px; 
            margin-bottom: 20px; 
            border-radius: 5px; 
            border: 1px solid;
        }
        .success { 
            background: #d4edda; 
            color: #155724; 
            border-color: #c3e6cb; 
        }
        .error { 
            background: #f8d7da; 
            color: #721c24; 
            border-color: #f5c6cb; 
        }
        .rupee-symbol { 
            font-weight: bold; 
            color: #2ecc71; 
        }
        .balance { 
            font-size: 18px; 
            color: #27ae60; 
            font-weight: bold; 
            margin: 10px 0; 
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
        .back-link {
            display: inline-block;
            margin-top: 20px;
            color: #3498db;
            text-decoration: none;
            font-weight: bold;
        }
        .back-link:hover {
            text-decoration: underline;
        }
        .account-info {
            background: #ecf0f1;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
        }
        .form-header {
            text-align: center;
            margin-bottom: 30px;
        }
        .form-header h1 {
            color: #2c3e50;
            margin-bottom: 10px;
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header">
        <div class="container">
            <h1>MGD Bank</h1>
            <div class="user-info">
                <span>Welcome, <%= user.getFullName() %></span>
                <a href="${pageContext.request.contextPath}/auth?action=logout" class="logout-btn">Logout</a>
            </div>
        </div>
    </div>
    
    <!-- Main Content -->
    <div class="dashboard">
        <!-- Sidebar Navigation -->
        <div class="sidebar">
            <ul>
                <li><a href="${pageContext.request.contextPath}/dashboard">Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/account">My Accounts</a></li>
                <li><a href="${pageContext.request.contextPath}/apply-account">Open New Account</a></li>
                <li class="active"><a href="${pageContext.request.contextPath}/transfer">Transfer Funds</a></li>
                <li><a href="${pageContext.request.contextPath}/loan">Loan Services</a></li>
                <li><a href="${pageContext.request.contextPath}/profile">Profile</a></li>
                <li><a href="${pageContext.request.contextPath}/transactions">Transaction History</a></li>
            </ul>
        </div>
        
        
        <div class="main-content">
            <div class="form-header">
                <h1>💰 Fund Transfer</h1>
                <p>Transfer money securely to any account</p>
            </div>
            
            <!-- Success/Error Messages -->
            <% if (request.getAttribute("message") != null) { %>
                <div class="alert success">
                    ✅ ${message}
                </div>
            <% } %>
            
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert error">
                    ❌ ${error}
                </div>
            <% } %>
            
            
            <% if (currentAccount != null) { %>
                <div class="account-info">
                    <h3>Account Information</h3>
                    <p><strong>Account Number:</strong> <%= currentAccount.getAccountNumber() %></p>
                    <p class="balance">Available Balance: <span class="rupee-symbol">₹<%= String.format("%,.2f", currentAccount.getBalance()) %></span></p>
                </div>
            <% } %>
            
            
            <form action="${pageContext.request.contextPath}/transfer" method="post">
                <div class="form-group">
                    <label for="fromAccount">From Account:</label>
                    <select id="fromAccount" name="fromAccount" required>
                        <option value="">Select Your Account</option>
                        <% 
                            if (accounts != null && !accounts.isEmpty()) {
                                for (Account account : accounts) {
                        %>
                            <option value="<%= account.getAccountId() %>" 
                                    <%= currentAccount != null && currentAccount.getAccountId() == account.getAccountId() ? "selected" : "" %>>
                                <%= account.getAccountNumber() %> - ₹<%= String.format("%,.2f", account.getBalance()) %> (<%= account.getAccountType() %>)
                            </option>
                        <% 
                                }
                            } else {
                        %>
                            <option value="" disabled>No accounts available</option>
                        <% } %>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="toAccount">To Account Number:</label>
                    <input type="text" id="toAccount" name="toAccount" 
                           placeholder="Enter recipient's account number (e.g., 1234567890)" 
                           pattern="[0-9]{10}" 
                           title="Please enter a valid 10-digit account number"
                           required>
                </div>
                
                <div class="form-group">
                    <label for="amount">Amount <span class="rupee-symbol">(₹)</span>:</label>
                    <input type="number" id="amount" name="amount" 
                           step="0.01" min="1" max="1000000"
                           placeholder="Enter amount in Rupees" 
                           required>
                    <small style="color: #7f8c8d;">Minimum: ₹1, Maximum: ₹10,00,000</small>
                </div>
                
                <div class="form-group">
                    <label for="description">Description (Optional):</label>
                    <textarea id="description" name="description" 
                             placeholder="Add a note for this transfer (e.g., Rent payment, Loan repayment, etc.)" 
                             rows="3"
                             maxlength="255"></textarea>
                    <small style="color: #7f8c8d;">Maximum 255 characters</small>
                </div>
                
                <button type="submit">Transfer Funds</button>
            </form>
            
            <!-- Quick Links -->
            <div style="text-align: center; margin-top: 30px;">
                <a href="${pageContext.request.contextPath}/dashboard" class="back-link">← Back to Dashboard</a> | 
                <a href="${pageContext.request.contextPath}/account" class="back-link">View All Accounts</a>
            </div>
            
            <!-- Security Notice -->
            <div style="margin-top: 30px; padding: 15px; background: #fff3cd; border: 1px solid #ffeaa7; border-radius: 5px;">
                <h4 style="margin-top: 0; color: #856404;">🔒 Security Notice</h4>
                <p style="margin: 5px 0; color: #856404; font-size: 14px;">
                    • Always verify the recipient's account number before transferring<br>
                    • Transactions are processed instantly and cannot be reversed<br>
                    • Contact customer support for any suspicious activity
                </p>
            </div>
        </div>
    </div>
    
    <script>
        // Real-time balance update when account selection changes
        document.getElementById('fromAccount').addEventListener('change', function() {
            const selectedOption = this.options[this.selectedIndex];
            if (selectedOption.value) {
                const balanceText = selectedOption.textContent;
                const balanceMatch = balanceText.match(/₹([\d,]+\.\d{2})/);
                if (balanceMatch) {
                    // You can update the balance display here if needed
                    console.log('Selected account balance:', balanceMatch[1]);
                }
            }
        });
        
        // Amount validation
        document.querySelector('form').addEventListener('submit', function(e) {
            const amount = parseFloat(document.getElementById('amount').value);
            const fromAccount = document.getElementById('fromAccount').value;
            
            if (!fromAccount) {
                alert('Please select a source account');
                e.preventDefault();
                return;
            }
            
            if (amount <= 0) {
                alert('Amount must be greater than zero');
                e.preventDefault();
                return;
            }
            
            if (amount > 1000000) {
                alert('Maximum transfer amount is ₹10,00,000');
                e.preventDefault();
                return;
            }
        });
        
       
        document.getElementById('toAccount').addEventListener('input', function(e) {
            this.value = this.value.replace(/[^0-9]/g, '');
        });
    </script>
</body>
</html>