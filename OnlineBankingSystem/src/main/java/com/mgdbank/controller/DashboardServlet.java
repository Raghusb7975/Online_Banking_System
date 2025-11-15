package com.mgdbank.controller;

import com.mgdbank.dao.AccountDAO;
import com.mgdbank.dao.TransactionDAO;
import com.mgdbank.model.Account;
import com.mgdbank.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/dashboard")  // ✅ This mapping should be "/dashboard"
public class DashboardServlet extends HttpServlet {
    private AccountDAO accountDAO;
    private TransactionDAO transactionDAO;
    
    @Override
    public void init() throws ServletException {
        accountDAO = new AccountDAO();
        transactionDAO = new TransactionDAO();
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        
        List<Account> accounts = accountDAO.getAccountsByUserId(user.getUserId());
        double totalBalance = 0.0;
        int totalAccounts = 0;
        int recentTransactions = 0;
        
        if (accounts != null) {
            totalBalance = accounts.stream().mapToDouble(Account::getBalance).sum();
            totalAccounts = accounts.size();
            recentTransactions = transactionDAO.getRecentTransactionsCount(user.getUserId());
        }
        
       
        request.setAttribute("accounts", accounts);
        request.setAttribute("totalBalance", totalBalance);
        request.setAttribute("totalAccounts", totalAccounts);
        request.setAttribute("recentTransactions", recentTransactions);
        request.setAttribute("user", user);
        
        request.getRequestDispatcher("/views/dashboard.jsp").forward(request, response);
    }
}