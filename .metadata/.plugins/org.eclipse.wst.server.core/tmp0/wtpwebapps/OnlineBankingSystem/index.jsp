<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Magada Bank</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="hero-section">
        <div class="navbar">
            <div class="logo">
                <h2>MGD Bank</h2>
            </div>
            <div class="nav-links">
                <a href="${pageContext.request.contextPath}/views/login.jsp" class="btn-outline">Login</a>
                <a href="${pageContext.request.contextPath}/views/register.jsp" class="btn-primary">Register</a>
            </div>
        </div>
        
        <div class="hero-content">
            <h1>Welcome to Magada Bank</h1>
            <p>Your Trusted Banking Partner</p>
            <div class="hero-buttons">
                <a href="${pageContext.request.contextPath}/views/register.jsp" class="btn-primary">Open Account</a>
                <a href="${pageContext.request.contextPath}/views/login.jsp" class="btn-outline">Online Banking</a>
            </div>
        </div>
    </div>
</body>
</html>