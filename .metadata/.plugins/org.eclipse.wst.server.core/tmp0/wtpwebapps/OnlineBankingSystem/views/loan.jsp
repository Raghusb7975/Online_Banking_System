<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.mgdbank.model.User, com.mgdbank.model.Loan, java.util.List" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    User user = (User) session.getAttribute("user");
    List<Loan> loans = (List<Loan>) request.getAttribute("loans");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Loan Services - MGD Bank</title>
    <style>
        .loan-types {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin: 20px 0;
        }
        .loan-type-card {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center;
            border-top: 4px solid;
        }
        .loan-type-card.home { border-top-color: #3498db; }
        .loan-type-card.car { border-top-color: #e74c3c; }
        .loan-type-card.personal { border-top-color: #2ecc71; }
        .loan-type-card.business { border-top-color: #f39c12; }
        .loan-type-card.education { border-top-color: #9b59b6; }
        
        .interest-rate {
            font-size: 24px;
            font-weight: bold;
            color: #2ecc71;
            margin: 10px 0;
        }
        .loan-form {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin: 30px 0;
        }
        .form-group {
            margin-bottom: 20px;
        }
        label {
            display: block;
            margin-bottom: 5px;
            font-weight: bold;
        }
        input, select {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 16px;
        }
        button {
            background: #2ecc71;
            color: white;
            padding: 12px 30px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 16px;
        }
        .loan-list {
            margin-top: 40px;
        }
        .loan-item {
            background: white;
            padding: 20px;
            margin: 10px 0;
            border-radius: 8px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            border-left: 4px solid;
        }
        .loan-item.pending { border-left-color: #f39c12; }
        .loan-item.approved { border-left-color: #2ecc71; }
        .loan-item.rejected { border-left-color: #e74c3c; }
    </style>
</head>
<body>
    <div class="header">
        <div class="container">
            <h1>MGD Bank</h1>
            <div class="user-info">
                <span>Welcome, ${user.fullName}</span>
                <a href="${pageContext.request.contextPath}/auth?action=logout" class="logout-btn">Logout</a>
            </div>
        </div>
    </div>
    
    <div class="dashboard">
        <div class="sidebar">
    <ul>
        <li><a href="${pageContext.request.contextPath}/dashboard">Dashboard</a></li>
        <li><a href="${pageContext.request.contextPath}/account">My Accounts</a></li>
        <li><a href="${pageContext.request.contextPath}/apply-account">Open New Account</a></li>
        <li><a href="${pageContext.request.contextPath}/transfer">Transfer Funds</a></li>
        <li><a href="${pageContext.request.contextPath}/loan">Loan Services</a></li>
        <li><a href="${pageContext.request.contextPath}/profile">Profile</a></li>
        <li><a href="${pageContext.request.contextPath}/transactions">Transaction History</a></li>
    </ul>
</div>
        
        <div class="main-content">
            <h2>Loan Services</h2>
            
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
            
            
            <h3>Available Loan Types</h3>
            <div class="loan-types">
                <div class="loan-type-card home">
                    <h4>🏠 Home Loan</h4>
                    <div class="interest-rate">8.5%</div>
                    <p>Buy your dream home with flexible repayment options</p>
                </div>
                
                <div class="loan-type-card car">
                    <h4>🚗 Car Loan</h4>
                    <div class="interest-rate">9.5%</div>
                    <p>Drive home your favorite car with easy EMIs</p>
                </div>
                
                <div class="loan-type-card personal">
                    <h4>👤 Personal Loan</h4>
                    <div class="interest-rate">12.5%</div>
                    <p>Meet your personal needs with instant approval</p>
                </div>
                
                <div class="loan-type-card business">
                    <h4>💼 Business Loan</h4>
                    <div class="interest-rate">11.0%</div>
                    <p>Grow your business with customized loan solutions</p>
                </div>
                
                <div class="loan-type-card education">
                    <h4>🎓 Education Loan</h4>
                    <div class="interest-rate">7.5%</div>
                    <p>Invest in your future with special education loans</p>
                </div>
            </div>
            
            
            <div class="loan-form">
                <h3>Apply for Loan</h3>
                <form action="loan" method="post">
                    <div class="form-group">
                        <label for="loanType">Loan Type:</label>
                        <select id="loanType" name="loanType" required>
                            <option value="">Select Loan Type</option>
                            <option value="HOME">Home Loan</option>
                            <option value="CAR">Car Loan</option>
                            <option value="PERSONAL">Personal Loan</option>
                            <option value="BUSINESS">Business Loan</option>
                            <option value="EDUCATION">Education Loan</option>
                        </select>
                    </div>
                    
                    <div class="form-group">
                        <label for="loanAmount">Loan Amount (₹):</label>
                        <input type="number" id="loanAmount" name="loanAmount" 
                               min="10000" max="10000000" step="1000" 
                               placeholder="Enter loan amount" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="tenureMonths">Tenure (Months):</label>
                        <input type="number" id="tenureMonths" name="tenureMonths" 
                               min="12" max="360" 
                               placeholder="Loan tenure in months" required>
                    </div>
                    
                    <button type="submit">Apply for Loan</button>
                </form>
            </div>
            
            
            <% if (loans != null && !loans.isEmpty()) { %>
            <div class="loan-list">
                <h3>Your Loan Applications</h3>
                <% for (Loan loan : loans) { %>
                <div class="loan-item <%= loan.getStatus().toLowerCase() %>">
                    <h4><%= loan.getLoanType() %> Loan</h4>
                    <p><strong>Amount:</strong> ₹<%= String.format("%,.2f", loan.getLoanAmount()) %></p>
                    <p><strong>Interest Rate:</strong> <%= loan.getInterestRate() %>%</p>
                    <p><strong>EMI:</strong> ₹<%= String.format("%,.2f", loan.getEmiAmount()) %> for <%= loan.getTenureMonths() %> months</p>
                    <p><strong>Status:</strong> <span class="status-<%= loan.getStatus().toLowerCase() %>"><%= loan.getStatus() %></span></p>
                    <p><strong>Applied Date:</strong> <%= loan.getAppliedDate() %></p>
                </div>
                <% } %>
            </div>
            <% } %>
        </div>
    </div>
</body>
</html>