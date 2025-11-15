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

@WebServlet("/account")
public class AccountServlet extends HttpServlet {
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
            response.sendRedirect("views/login.jsp");
            return;
        }
        
        
        List<Account> accounts = accountDAO.getAccountsByUserId(user.getUserId());
        request.setAttribute("accounts", accounts);
        
        
        if (session.getAttribute("account") == null && accounts != null && !accounts.isEmpty()) {
            session.setAttribute("account", accounts.get(0));
        }
        
        
        request.getRequestDispatcher("/views/account.jsp").forward(request, response);
    }
}