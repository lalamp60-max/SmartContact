// ========================================
// SMART CONTACT MANAGEMENT SYSTEM
// JavaScript
// ========================================


// 1. Delete Contact Confirmation

document.addEventListener("submit", function (event) {

    const form = event.target;

    if (form.matches('form[data-confirm="delete"]')) {

        const confirmed = confirm(
            "Are you sure you want to delete this contact?"
        );

        if (!confirmed) {
            event.preventDefault();
        }
    }

});


// 2. Clear Search Input

document.addEventListener("click", function (event) {

    const clearButton = event.target.closest("[data-clear-search]");

    if (clearButton) {

        const input = document.querySelector(
            clearButton.dataset.clearSearch
        );

        if (input) {
            input.value = "";
            input.focus();
        }
    }

});


// 3. Disable Button After Form Submission

document.addEventListener("submit", function (event) {

    const form = event.target;

    if (!form.matches("form[data-prevent-double-submit]")) {
        return;
    }

    if (form.dataset.submitted === "true") {
        event.preventDefault();
        return;
    }

    form.dataset.submitted = "true";

    const buttons = form.querySelectorAll(
        'button[type="submit"], input[type="submit"]'
    );

    buttons.forEach(function (button) {
        button.disabled = true;
    });

});


// 4. Console Message

console.log(
    "Smart Contact Management System JavaScript Loaded Successfully!"
);