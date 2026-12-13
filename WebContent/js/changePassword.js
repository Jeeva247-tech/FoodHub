document.addEventListener("DOMContentLoaded", function () {

    // Get all password toggle buttons

    const buttons =
        document.querySelectorAll(".toggle-password");


    // Loop through each button

    for (let i = 0; i < buttons.length; i++) {

        buttons[i].addEventListener("click", function () {


            // Get the corresponding password input

            const targetId = this.dataset.target;

            const passwordInput =
                document.getElementById(targetId);

            if (!passwordInput) {
                return;
            }


            // Get password field name

            let fieldName = "password";

            if (targetId === "oldPassword") {

                fieldName = "current password";

            } else if (targetId === "newPassword") {

                fieldName = "new password";

            } else if (targetId === "confirmPassword") {

                fieldName = "confirmation password";
            }


            // Show password

            if (passwordInput.type === "password") {

                passwordInput.type = "text";

                this.textContent = "Hide";

                this.setAttribute("aria-pressed", "true");

                this.setAttribute(
                    "aria-label",
                    "Hide " + fieldName
                );


            // Hide password

            } else {

                passwordInput.type = "password";

                this.textContent = "Show";

                this.setAttribute("aria-pressed", "false");

                this.setAttribute(
                    "aria-label",
                    "Show " + fieldName
                );
            }
        });
    }
});