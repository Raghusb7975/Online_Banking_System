package com.mgdbank.controller;

import com.mgdbank.dao.AccountDAO;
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

@WebServlet("/transfer")
public class TransferServlet extends HttpServlet {
    private AccountDAO accountDAO;
    
    @Override
    public void init() throws ServletException {
        accountDAO = new AccountDAO();
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/views/login.jsp");
            return;
        }
        
        
        List<Account> userAccounts = accountDAO.getAccountsByUserId(user.getUserId());
        request.setAttribute("accounts", userAccounts);
        
        
        request.getRequestDispatcher("/views/transfer.jsp").forward(request, response);
    }
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/views/login.jsp");
            return;
        }
        
        try {
            int fromAccountId = Integer.parseInt(request.getParameter("fromAccount"));
            String toAccountNumber = request.getParameter("toAccount");
            double amount = Double.parseDouble(request.getParameter("amount"));
            String description = request.getParameter("description");
            
            
            if (amount <= 0) {
                request.setAttribute("error", "Amount must be greater than zero");
                doGet(request, response);
                return;
            }
            
            if (amount > 1000000) {
                request.setAttribute("error", "Transfer amount cannot exceed ₹10,00,000");
                doGet(request, response);
                return;
            }
            
            
            Account recipientAccount = accountDAO.getAccountByNumber(toAccountNumber);
            if (recipientAccount == null) {
                request.setAttribute("error", "Recipient account not found");
                doGet(request, response);
                return;
            }
            
            
            if (fromAccountId == recipientAccount.getAccountId()) {
                request.setAttribute("error", "Cannot transfer to the same account");
                doGet(request, response);
                return;
            }
            
            
            boolean success = accountDAO.transferFunds(fromAccountId, recipientAccount.getAccountId(), amount);
            
            if (success) {
                
                Account updatedAccount = accountDAO.getAccountById(fromAccountId);
                session.setAttribute("account", updatedAccount);
                
                request.setAttribute("message", "Transfer of ₹" + amount + " to account " + toAccountNumber + " was successful!");
                request.setAttribute("success", true);
            } else {
                request.setAttribute("error", "Transfer failed. Please check your balance and try again.");
            }
            
            
            List<Account> userAccounts = accountDAO.getAccountsByUserId(user.getUserId());
            request.setAttribute("accounts", userAccounts);
            
            
            request.getRequestDispatcher("/views/transfer.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid input format. Please check account numbers and amount.");
            doGet(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "System error: " + e.getMessage());
            doGet(request, response);
        }
    }
}