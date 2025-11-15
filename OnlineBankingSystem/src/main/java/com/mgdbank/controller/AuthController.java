package com.mgdbank.controller;

import com.mgdbank.dao.UserDAO;
import com.mgdbank.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/auth")
public class AuthController extends HttpServlet {
    private UserDAO userDAO;
    
    @Override
    public void init() {
        userDAO = new UserDAO();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        if ("register".equals(action)) {
            registerUser(request, response);
        } else if ("login".equals(action)) {
            loginUser(request, response);
        } else {
            response.sendRedirect("views/login.jsp?error=Invalid action");
        }
    }
    
    private void registerUser(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String fullName = request.getParameter("fullName");
        String phone = request.getParameter("phone");
        
        System.out.println("Registration attempt - Username: " + username + ", Email: " + email);
        
        
        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            fullName == null || fullName.trim().isEmpty()) {
            
            System.out.println("Validation failed: Missing required fields");
            response.sendRedirect("views/register.jsp?error=All fields are required");
            return;
        }
        
       
        if (userDAO.isUsernameTaken(username)) {
            System.out.println("Registration failed: Username already taken - " + username);
            response.sendRedirect("views/register.jsp?error=Username already taken");
            return;
        }
        
        
        User user = new User(username, password, email, fullName, phone);
        boolean success = userDAO.registerUser(user);
        
        if (success) {
            System.out.println("Registration successful for user: " + username);
            response.sendRedirect("views/login.jsp?message=Registration successful! Please login.");
        } else {
            System.out.println("Registration failed in DAO for user: " + username);
            response.sendRedirect("views/register.jsp?error=Registration failed. Please try again.");
        }
    }
    
    private void loginUser(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        
        User user = userDAO.loginUser(username, password);
        
        if (user != null) {
            HttpSession session = request.getSession();
            session.setAttribute("user", user);
            session.setAttribute("username", user.getUsername());
            session.setMaxInactiveInterval(30 * 60); // 30 minutes
            
            response.sendRedirect("views/dashboard.jsp");
        } else {
            response.sendRedirect("views/login.jsp?error=Invalid username or password");
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        if ("logout".equals(action)) {
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            response.sendRedirect("views/login.jsp?message=Logged out successfully");
        } else {
            response.sendRedirect("views/login.jsp");
        }
    }
}