package com.mgdbank.controller;

import com.mgdbank.dao.TransactionDAO;
import com.mgdbank.model.Transaction;
import com.mgdbank.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/transactions")
public class TransactionHistoryServlet extends HttpServlet {
    private TransactionDAO transactionDAO;
    
    @Override
    public void init() throws ServletException {
        transactionDAO = new TransactionDAO();
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/views/login.jsp");
            return;
        }
        
        System.out.println("=== TRANSACTION HISTORY SERVLET ===");
        System.out.println("DEBUG: User: " + user.getUsername() + " (ID: " + user.getUserId() + ")");
        
        
        List<Transaction> allTransactions = transactionDAO.getTransactionHistory(user.getUserId());
        
       
        List<Transaction> userTransactions = transactionDAO.getUserSpecificTransactions(user.getUserId());
        
        System.out.println("DEBUG: All transactions count: " + (allTransactions != null ? allTransactions.size() : 0));
        System.out.println("DEBUG: User transactions count: " + (userTransactions != null ? userTransactions.size() : 0));
        
        
        request.setAttribute("transactions", allTransactions);
        request.setAttribute("userTransactions", userTransactions);
        request.setAttribute("debugUserId", user.getUserId());
        request.setAttribute("debugAllTransactionCount", allTransactions != null ? allTransactions.size() : 0);
        request.setAttribute("debugUserTransactionCount", userTransactions != null ? userTransactions.size() : 0);
        
        request.getRequestDispatcher("/views/transaction-history.jsp").forward(request, response);
    }
}