function openCancelPopup() {

    const popup = document.getElementById("cancelPopup");

    if (popup && !popup.open) {

        popup.showModal();

    }
}

function closeCancelPopup() {

    const popup = document.getElementById("cancelPopup");

    if (popup && popup.open) {

        popup.close();

    }
}