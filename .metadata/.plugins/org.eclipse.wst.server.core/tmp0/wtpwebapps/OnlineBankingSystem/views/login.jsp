<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Login - MGD Bank</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="container">
        <div class="form-container">
            <h2>Login to MGD Bank</h2>
            
            <%
                String error = request.getParameter("error");
                String message = request.getParameter("message");
                if (error != null) {
            %>
                <div class="alert alert-error"><%= error %></div>
            <%
                }
                if (message != null) {
            %>
                <div class="alert alert-success"><%= message %></div>
            <%
                }
            %>
            
            <form action="${pageContext.request.contextPath}/auth" method="post">
                <input type="hidden" name="action" value="login">
                
                <div class="form-group">
                    <label>Username:</label>
                    <input type="text" name="username" value="john_doe" required>
                </div>
                
                <div class="form-group">
                    <label>Password:</label>
                    <input type="password" name="password" value="password123" required>
                </div>
                
                <button type="submit" class="btn btn-primary">Login</button>
            </form>
            
            <div class="form-footer">
                <p>Don't have an account? <a href="register.jsp">Register here</a></p>
                <p><a href="${pageContext.request.contextPath}/">Back to Home</a></p>
            </div>
            
            <div class="demo-accounts">
                <strong>Demo Accounts:</strong><br>
                Username: <strong>john_doe</strong> | Password: <strong>password123</strong>
            </div>
        </div>
    </div>
    
    <script src="${pageContext.request.contextPath}/js/script.js"></script>
</body>
</html>