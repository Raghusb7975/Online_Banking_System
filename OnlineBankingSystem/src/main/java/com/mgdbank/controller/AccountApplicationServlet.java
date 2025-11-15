package com.mgdbank.controller;

import com.mgdbank.dao.AccountApplicationDAO;
import com.mgdbank.model.AccountApplication;
import com.mgdbank.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/apply-account")
public class AccountApplicationServlet extends HttpServlet {
    private AccountApplicationDAO applicationDAO;
    
    @Override
    public void init() throws ServletException {
        applicationDAO = new AccountApplicationDAO();
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/views/login.jsp");
            return;
        }
        
        List<AccountApplication> applications = applicationDAO.getUserApplications(user.getUserId());
        request.setAttribute("applications", applications);
        
        request.getRequestDispatcher("/views/apply-account.jsp").forward(request, response);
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

            String firstName = request.getParameter("firstName");
            String middleName = request.getParameter("middleName");
            String lastName = request.getParameter("lastName");
            String accountType = request.getParameter("accountType");
            String permanentAddress = request.getParameter("permanentAddress");
            String pinCode = request.getParameter("pinCode");
            String panCardNumber = request.getParameter("panCardNumber");
            double initialDeposit = Double.parseDouble(request.getParameter("initialDeposit"));
            
            
            if (firstName == null || firstName.trim().isEmpty() ||
                lastName == null || lastName.trim().isEmpty() ||
                accountType == null || accountType.trim().isEmpty() ||
                permanentAddress == null || permanentAddress.trim().isEmpty() ||
                pinCode == null || pinCode.trim().isEmpty() ||
                panCardNumber == null || panCardNumber.trim().isEmpty()) {
                
                request.setAttribute("error", "All fields except Middle Name are required");
                doGet(request, response);
                return;
            }
            
          
            if (initialDeposit < 500) {
                request.setAttribute("error", "Minimum initial deposit is ₹500");
                doGet(request, response);
                return;
            }
            
           
            if (initialDeposit > 5000000) {
                request.setAttribute("error", "Initial deposit cannot exceed ₹50,00,000");
                doGet(request, response);
                return;
            }
            
        
            if ("FIXED_DEPOSIT".equals(accountType) && initialDeposit < 5000) {
                request.setAttribute("error", "Fixed Deposit requires minimum ₹5,000 initial deposit");
                doGet(request, response);
                return;
            }
            
            
            if (!panCardNumber.matches("[A-Z]{5}[0-9]{4}[A-Z]{1}")) {
                request.setAttribute("error", "Invalid PAN card number format");
                doGet(request, response);
                return;
            }
            
           
            AccountApplication application = new AccountApplication(
                user.getUserId(), firstName, middleName, lastName, 
                accountType, permanentAddress, pinCode, panCardNumber, initialDeposit
            );
            
            boolean success = applicationDAO.applyForAccount(application);
            
            if (success) {
                
                List<AccountApplication> apps = applicationDAO.getUserApplications(user.getUserId());
                if (!apps.isEmpty()) {
                    int latestAppId = apps.get(0).getApplicationId();
                    applicationDAO.autoApproveAccount(latestAppId);
                }
                
                String message = "Account application submitted successfully! ";
                message += "Initial deposit of ₹" + String.format("%,.2f", initialDeposit) + " has been added to your account.";
                request.setAttribute("message", message);
            } else {
                request.setAttribute("error", "Failed to submit application. Please try again.");
            }
            
            
            List<AccountApplication> applications = applicationDAO.getUserApplications(user.getUserId());
            request.setAttribute("applications", applications);
            
            request.getRequestDispatcher("/views/apply-account.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Please enter a valid initial deposit amount");
            doGet(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "System error: " + e.getMessage());
            doGet(request, response);
        }
    }
}