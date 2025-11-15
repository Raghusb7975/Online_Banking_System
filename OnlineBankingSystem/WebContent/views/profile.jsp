<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    com.mgdbank.model.User user = (com.mgdbank.model.User) session.getAttribute("user");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Profile - MGD Bank</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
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
            <h2>User Profile</h2>
            <div class="profile-info">
                <div class="info-item">
                    <label>Full Name:</label>
                    <span><%= user.getFullName() %></span>
                </div>
                <div class="info-item">
                    <label>Username:</label>
                    <span><%= user.getUsername() %></span>
                </div>
                <div class="info-item">
                    <label>Email:</label>
                    <span><%= user.getEmail() %></span>
                </div>
                <div class="info-item">
                    <label>Phone:</label>
                    <span><%= user.getPhone() != null ? user.getPhone() : "Not provided" %></span>
                </div>
                <div class="info-item">
                    <label>Member Since:</label>
                    <span><%= user.getCreatedAt() != null ? user.getCreatedAt().toString() : "N/A" %></span>
                </div>
            </div>
        </div>
    </div>
</body>
</html>