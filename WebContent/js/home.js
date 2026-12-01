// Search Restaurants

function searchRestaurants() {

    let search = document.getElementById("search")
                         .value.toLowerCase();

    let cards = document.querySelectorAll(".restaurant-card");

    for (let i = 0; i < cards.length; i++) {

        let name = cards[i]
            .querySelector(".restaurant-name")
            .textContent.toLowerCase();

        if (name.includes(search)) {

            cards[i].style.display = "";

        } else {

            cards[i].style.display = "none";
        }
    }
}


// Open Logout Popup

function openLogoutPopup() {

    let popup = document.getElementById("logoutPopup");

    popup.showModal();
}


// Close Logout Popup

function closeLogoutPopup() {

    let popup = document.getElementById("logoutPopup");

    popup.close();
}