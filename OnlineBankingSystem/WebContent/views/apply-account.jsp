<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.mgdbank.model.User, com.mgdbank.model.AccountApplication, java.util.List" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    User user = (User) session.getAttribute("user");
    List<AccountApplication> applications = (List<AccountApplication>) request.getAttribute("applications");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Open New Account - MGD Bank</title>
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
        .form-container {
            max-width: 800px;
            margin: 0 auto;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-row {
            display: flex;
            gap: 15px;
        }
        .form-row .form-group {
            flex: 1;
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
        }
        button:hover {
            background: #27ae60;
        }
        .alert {
            padding: 15px;
            margin-bottom: 20px;
            border-radius: 5px;
        }
        .success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        .error {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
        .application-card {
            background: white;
            border-radius: 10px;
            padding: 20px;
            margin: 15px 0;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            border-left: 4px solid;
        }
        .application-card.pending { border-left-color: #f39c12; }
        .application-card.approved { border-left-color: #2ecc71; }
        .application-card.rejected { border-left-color: #e74c3c; }
        .account-number {
            font-size: 18px;
            font-weight: bold;
            color: #2c3e50;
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
        .deposit-info {
            background: #e8f4fd;
            padding: 15px;
            border-radius: 5px;
            margin: 10px 0;
            border-left: 4px solid #3498db;
        }
        .amount-slider {
            margin: 10px 0;
        }
        .slider-value {
            font-weight: bold;
            color: #2ecc71;
            font-size: 18px;
            text-align: center;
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
                <li><a href="${pageContext.request.contextPath}/account">My Accounts</a></li>
                <li><a href="${pageContext.request.contextPath}/transfer">Transfer Funds</a></li>
                <li><a href="${pageContext.request.contextPath}/loan">Loan Services</a></li>
                <li class="active"><a href="${pageContext.request.contextPath}/apply-account">Open New Account</a></li>
                <li><a href="${pageContext.request.contextPath}/profile">Profile</a></li>
                <li><a href="${pageContext.request.contextPath}/transactions">Transaction History</a></li>
            </ul>
        </div>
        
        <div class="main-content">
            <h2>Create New Bank Account</h2>
            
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
            
            <div class="form-container">
                <form action="${pageContext.request.contextPath}/apply-account" method="post">
                    <h3>Personal Information</h3>
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label for="firstName">First Name *</label>
                            <input type="text" id="firstName" name="firstName" required 
                                   placeholder="Enter your first name">
                        </div>
                        
                        <div class="form-group">
                            <label for="middleName">Middle Name</label>
                            <input type="text" id="middleName" name="middleName" 
                                   placeholder="Enter your middle name (optional)">
                        </div>
                        
                        <div class="form-group">
                            <label for="lastName">Last Name *</label>
                            <input type="text" id="lastName" name="lastName" required 
                                   placeholder="Enter your last name">
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label for="accountType">Account Type *</label>
                        <select id="accountType" name="accountType" required>
                            <option value="">Select Account Type</option>
                            <option value="SAVINGS">Savings Account</option>
                            <option value="CURRENT">Current Account</option>
                            <option value="SALARY">Salary Account</option>
                            <option value="FIXED_DEPOSIT">Fixed Deposit</option>
                        </select>
                    </div>
                    
                    <div class="form-group">
                        <label for="initialDeposit">Initial Deposit (₹) *</label>
                        
                        <!-- Amount Slider -->
                        <div class="slider-value" id="sliderValue">₹500</div>
                        <input type="range" id="depositSlider" min="500" max="5000000" step="100" value="500" 
                               class="amount-slider" style="width: 100%;">
                        
                        <!-- Manual Input -->
                        <input type="number" id="initialDeposit" name="initialDeposit" required 
                               min="500" max="5000000" step="100"
                               placeholder="Enter initial deposit amount" 
                               value="500" style="margin-top: 10px;">
                        
                        <small style="color: #7f8c8d; display: block; margin-top: 5px;">
                            Minimum: ₹500 | Maximum: ₹50,00,000
                            <span id="depositRequirements" style="display: none;">
                                <br>Fixed Deposit requires minimum ₹5,000
                            </span>
                        </small>
                    </div>
                    
                    <div class="form-group">
                        <label for="permanentAddress">Permanent Address *</label>
                        <textarea id="permanentAddress" name="permanentAddress" required 
                                  placeholder="Enter your complete permanent address" rows="3"></textarea>
                    </div>
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label for="pinCode">PIN Code *</label>
                            <input type="text" id="pinCode" name="pinCode" required 
                                   placeholder="Enter 6-digit PIN code" 
                                   pattern="[0-9]{6}" maxlength="6">
                        </div>
                        
                        <div class="form-group">
                            <label for="panCardNumber">PAN Card Number *</label>
                            <input type="text" id="panCardNumber" name="panCardNumber" required 
                                   placeholder="Enter PAN card number (e.g., ABCDE1234F)"
                                   pattern="[A-Z]{5}[0-9]{4}[A-Z]{1}" 
                                   style="text-transform: uppercase">
                        </div>
                    </div>
                    
                    <div class="deposit-info">
                        <h4>💰 Account Opening Information</h4>
                        <p><strong>Savings Account:</strong> Minimum ₹500, earn 4% interest</p>
                        <p><strong>Current Account:</strong> Minimum ₹500, no interest</p>
                        <p><strong>Salary Account:</strong> Minimum ₹500, special benefits</p>
                        <p><strong>Fixed Deposit:</strong> Minimum ₹5,000, higher interest rates (6.5%)</p>
                        <p style="margin-top: 10px; font-weight: bold; color: #2c3e50;">
                            💡 Higher initial deposits earn better interest rates!
                        </p>
                    </div>
                    
                    <button type="submit">Submit Application</button>
                </form>
                
                <% if (applications != null && !applications.isEmpty()) { %>
                <div style="margin-top: 40px;">
                    <h3>Your Account Applications</h3>
                    <% for (AccountApplication app : applications) { %>
                    <div class="application-card <%= app.getStatus().toLowerCase() %>">
                        <h4><%= app.getAccountType() %> Account Application</h4>
                        <p><strong>Name:</strong> <%= app.getFullName() %></p>
                        <p><strong>Initial Deposit:</strong> ₹<%= String.format("%,.2f", app.getInitialDeposit()) %></p>
                        <p><strong>Applied Date:</strong> <%= app.getAppliedDate() %></p>
                        <p><strong>Status:</strong> 
                            <span style="font-weight: bold; 
                                color: <%= app.getStatus().equals("APPROVED") ? "#27ae60" : 
                                         app.getStatus().equals("PENDING") ? "#f39c12" : "#e74c3c" %>">
                                <%= app.getStatus() %>
                            </span>
                        </p>
                        <% if (app.getAccountNumber() != null) { %>
                        <div class="account-number">
                            🏦 Account Number: <strong><%= app.getAccountNumber() %></strong>
                        </div>
                        <p style="color: #27ae60; font-weight: bold;">
                            ✅ Account created successfully with initial balance: ₹<%= String.format("%,.2f", app.getInitialDeposit()) %>
                        </p>
                        <% } %>
                    </div>
                    <% } %>
                </div>
                <% } %>
            </div>
        </div>
    </div>

    <script>
        function formatCurrency(amount) {
            return '₹' + amount.toLocaleString('en-IN');
        }
        
        
        const depositSlider = document.getElementById('depositSlider');
        const initialDeposit = document.getElementById('initialDeposit');
        const sliderValue = document.getElementById('sliderValue');
        
        depositSlider.addEventListener('input', function() {
            const value = parseInt(this.value);
            initialDeposit.value = value;
            sliderValue.textContent = formatCurrency(value);
        });
        
        initialDeposit.addEventListener('input', function() {
            let value = parseInt(this.value) || 500;
            
            if (value < 500) value = 500;
            if (value > 5000000) value = 5000000;
            
            this.value = value;
            depositSlider.value = value;
            sliderValue.textContent = formatCurrency(value);
        });
        
        
        document.getElementById('accountType').addEventListener('change', function() {
            const initialDeposit = document.getElementById('initialDeposit');
            const depositSlider = document.getElementById('depositSlider');
            const depositRequirements = document.getElementById('depositRequirements');
            const accountType = this.value;
            
            if (accountType === 'FIXED_DEPOSIT') {
                initialDeposit.min = 5000;
                initialDeposit.value = 5000;
                depositSlider.min = 5000;
                depositSlider.value = 5000;
                sliderValue.textContent = formatCurrency(5000);
                depositRequirements.style.display = 'inline';
            } else {
                initialDeposit.min = 500;
                initialDeposit.value = 500;
                depositSlider.min = 500;
                depositSlider.value = 500;
                sliderValue.textContent = formatCurrency(500);
                depositRequirements.style.display = 'none';
            }
        });
        
        
        initialDeposit.addEventListener('blur', function() {
            let value = parseInt(this.value) || 500;
            
            
            if (value < 500) value = 500;
            if (value > 5000000) value = 5000000;
            
            this.value = value;
            depositSlider.value = value;
            sliderValue.textContent = formatCurrency(value);
        });
        
       
        document.getElementById('panCardNumber').addEventListener('input', function(e) {
            this.value = this.value.toUpperCase().replace(/[^A-Z0-9]/g, '');
        });
        
        
        document.getElementById('pinCode').addEventListener('input', function(e) {
            this.value = this.value.replace(/[^0-9]/g, '');
        });
        
        
        window.addEventListener('load', function() {
            sliderValue.textContent = formatCurrency(parseInt(initialDeposit.value));
        });
    </script>
</body>
</html>