// Show and Hide Password

function togglePassword(inputId, button) {

    let password = document.getElementById(inputId);

    if (password.type === "password") {

        password.type = "text";
        button.textContent = "Hide";

    } else {

        password.type = "password";
        button.textContent = "Show";
    }
}


// Registration Validation

function validateRegistration() {

    let name = document.getElementById("name").value.trim();

    let phone = document.getElementById("phone").value.trim();

    let password = document.getElementById("password").value;

    let confirmPassword =
        document.getElementById("confirmPassword").value;

    let error = document.getElementById("errorMessage");

    error.hidden = true;


    if (name.length === 0) {

        error.textContent = "Please enter your full name.";
        error.hidden = false;

        return false;
    }


    if (!/^[6-9][0-9]{9}$/.test(phone)) {

        error.textContent = "Enter a valid mobile number.";
        error.hidden = false;

        return false;
    }


    if (password.length < 8) {

        error.textContent =
            "Password must contain at least 8 characters.";

        error.hidden = false;

        return false;
    }


    if (password !== confirmPassword) {

        error.textContent = "Passwords do not match.";
        error.hidden = false;

        return false;
    }


    return true;
}