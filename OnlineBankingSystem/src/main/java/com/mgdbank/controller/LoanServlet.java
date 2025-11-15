package com.mgdbank.controller;

import com.mgdbank.dao.LoanDAO;
import com.mgdbank.model.Loan;
import com.mgdbank.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/loan")
public class LoanServlet extends HttpServlet {
    private LoanDAO loanDAO;
    
    @Override
    public void init() throws ServletException {
        loanDAO = new LoanDAO();
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        
        List<Loan> userLoans = loanDAO.getLoansByUserId(user.getUserId());
        request.setAttribute("loans", userLoans);
        
        request.getRequestDispatcher("views/loan.jsp").forward(request, response);
    }
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        try {
            String loanType = request.getParameter("loanType");
            double loanAmount = Double.parseDouble(request.getParameter("loanAmount"));
            int tenureMonths = Integer.parseInt(request.getParameter("tenureMonths"));
            
            Loan loan = new Loan(user.getUserId(), loanType, loanAmount, tenureMonths);
            boolean success = loanDAO.applyForLoan(loan);
            
            if (success) {
                request.setAttribute("message", "Loan application submitted successfully!");
            } else {
                request.setAttribute("error", "Failed to submit loan application. Please try again.");
            }
            
           
            List<Loan> userLoans = loanDAO.getLoansByUserId(user.getUserId());
            request.setAttribute("loans", userLoans);
            
            request.getRequestDispatcher("/views/loan.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid input format");
            doGet(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "System error: " + e.getMessage());
            doGet(request, response);
        }
    }
}