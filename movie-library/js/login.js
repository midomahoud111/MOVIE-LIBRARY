document.addEventListener('DOMContentLoaded', function () {

    const form = document.querySelector('.login-box form');
    if (!form) return;

    const email = document.getElementById('email');
    const password = document.getElementById('password');
    const errorBox = document.getElementById('js-error');

    function showError(message) {
        if (!errorBox) return;
        errorBox.textContent = message;
        errorBox.hidden = false;
    }

    function clearError() {
        if (!errorBox) return;
        errorBox.textContent = '';
        errorBox.hidden = true;
    }

    [email, password].forEach(function (field) {
        if (field) {
            field.addEventListener('input', clearError);
        }
    });

    form.addEventListener('submit', function (event) {

        clearError();

        const emailValue = email ? email.value.trim() : '';
        const passwordValue = password ? password.value : '';

        if (!emailValue || !passwordValue) {
            event.preventDefault();
            showError('Please enter your email and password.');
            return;
        }

        if (email && !email.checkValidity()) {
            event.preventDefault();
            showError('Please enter a valid email address.');
            email.focus();
            return;
        }

    });

});
