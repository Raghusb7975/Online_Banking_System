
document.addEventListener('DOMContentLoaded', function() {
    console.log('MGD Bank System Initialized');
    initializeBankingSystem();
});

function initializeBankingSystem() {
    initPasswordStrength();
    initFormValidations();
}

function initPasswordStrength() {
    const passwordInputs = document.querySelectorAll('input[type="password"]');
    passwordInputs.forEach(input => {
        input.addEventListener('input', function() {
            checkPasswordStrength(this.value);
        });
    });
}

function checkPasswordStrength(password) {
    const indicator = document.getElementById('passwordStrength');
    if (!indicator) return;
    
    let strength = 0;
    if (password.length >= 8) strength++;
    if (/[A-Z]/.test(password)) strength++;
    if (/[a-z]/.test(password)) strength++;
    if (/\d/.test(password)) strength++;
    
    let message = 'Weak';
    let color = 'red';
    
    if (strength === 4) {
        message = 'Strong';
        color = 'green';
    } else if (strength >= 2) {
        message = 'Medium';
        color = 'orange';
    }
    
    indicator.textContent = message;
    indicator.style.color = color;
}

function initFormValidations() {
    const forms = document.querySelectorAll('form');
    forms.forEach(form => {
        form.addEventListener('submit', function(e) {
            const password = form.querySelector('input[type="password"]');
            if (password && password.value.length < 6) {
                e.preventDefault();
                alert('Password must be at least 6 characters long');
                return false;
            }
            return true;
        });
    });
}


window.formatCurrency = function(amount) {
    return new Intl.NumberFormat('en-US', {
        style: 'currency',
        currency: 'USD'
    }).format(amount);
};

console.log('MGD Bank JavaScript loaded successfully');