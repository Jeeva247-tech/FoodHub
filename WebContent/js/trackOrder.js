document.addEventListener("DOMContentLoaded", function () {

    const trackingPage =
        document.getElementById("trackingPage");

    if (!trackingPage) {
        return;
    }

    const orderStatus = trackingPage.dataset.status;

    // Stop refreshing for completed or cancelled orders

    if (orderStatus === "DELIVERED" ||
        orderStatus === "CANCELLED") {

        return;
    }

    // Refresh the page every 10 seconds

    setTimeout(function () {

        window.location.reload();

    }, 10000);

});