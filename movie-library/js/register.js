document.addEventListener('DOMContentLoaded', function () {

    const form = document.querySelector('.register-box form');
    if (!form) return;

    const username = document.getElementById('username');
    const email = document.getElementById('email');
    const password = document.getElementById('password');
    const confirmPassword = document.getElementById('confirm');
    const strengthBox = document.getElementById('strength');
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

    function setValidity(field, valid) {
        if (!field) return;

        field.classList.toggle('is-invalid', !valid);
        field.classList.toggle(
            'is-valid',
            valid && field.value.length > 0
        );

        field.setAttribute('aria-invalid', valid ? 'false' : 'true');
    }

    function passwordStrength(value) {
        let score = 0;

        if (value.length >= 8) score++;
        if (/[a-z]/.test(value) && /[A-Z]/.test(value)) score++;
        if (/\d/.test(value)) score++;
        if (/[^A-Za-z0-9]/.test(value)) score++;

        return score;
    }

    function updateStrength() {
        if (!strengthBox || !password) return;

        const value = password.value;

        if (!value) {
            strengthBox.textContent = '';
            return;
        }

        const score = passwordStrength(value);

        const levels = [
            { label: 'Very weak', color: '#ef4444', width: '20%' },
            { label: 'Weak', color: '#f97316', width: '40%' },
            { label: 'Fair', color: '#eab308', width: '60%' },
            { label: 'Good', color: '#22c55e', width: '80%' },
            { label: 'Strong', color: '#16a34a', width: '100%' }
        ];

        const level = levels[score];

        strengthBox.innerHTML =
            '<div class="strength-track"><span class="strength-fill"></span></div><span class="strength-label"></span>';

        const fill = strengthBox.querySelector('.strength-fill');
        const label = strengthBox.querySelector('.strength-label');

        fill.style.width = level.width;
        fill.style.backgroundColor = level.color;

        label.textContent = 'Password strength: ' + level.label;
        label.style.color = level.color;
    }

    if (password) {
        password.addEventListener('input', function () {
            updateStrength();

            if (confirmPassword && confirmPassword.value) {
                setValidity(
                    confirmPassword,
                    confirmPassword.value === password.value
                );
            }

            clearError();
        });
    }

    if (confirmPassword) {
        confirmPassword.addEventListener('input', function () {
            setValidity(
                confirmPassword,
                confirmPassword.value === (password ? password.value : '')
            );

            clearError();
        });
    }

    [username, email].forEach(function (field) {
        if (field) {
            field.addEventListener('input', clearError);
        }
    });

    form.addEventListener('submit', function (event) {

        clearError();

        const nameValue = username ? username.value.trim() : '';
        const emailValue = email ? email.value.trim() : '';
        const passwordValue = password ? password.value : '';
        const confirmValue = confirmPassword ? confirmPassword.value : '';

        const usernamePattern = /^[\p{L}\p{N}_]{3,50}$/u;

        if (!usernamePattern.test(nameValue)) {
            event.preventDefault();

            showError(
                'Username must be 3 to 50 characters: letters, numbers or underscore only.'
            );

            if (username) {
                setValidity(username, false);
                username.focus();
            }

            return;
        }

        if (
            !emailValue ||
            emailValue.length > 100 ||
            !email ||
            !email.checkValidity()
        ) {
            event.preventDefault();

            showError(
                'Please enter a valid email address (maximum 100 characters).'
            );

            if (email) {
                setValidity(email, false);
                email.focus();
            }

            return;
        }

        if (passwordValue.length < 8 || passwordValue.length > 72) {
            event.preventDefault();

            showError(
                'Password must be between 8 and 72 characters.'
            );

            if (password) password.focus();

            return;
        }

        if (passwordValue !== confirmValue) {
            event.preventDefault();

            showError('The two passwords do not match.');

            if (confirmPassword) {
                setValidity(confirmPassword, false);
                confirmPassword.focus();
            }

            return;
        }

    });

});
