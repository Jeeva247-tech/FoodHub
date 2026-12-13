// Search and Category Filter

function filterMenu() {

    let search = document.getElementById("foodSearch")
                         .value.toLowerCase().trim();

    let category = document.getElementById("categoryFilter")
                           .value;

    let cards = document.querySelectorAll(".food-card");

    let count = 0;

    for (let i = 0; i < cards.length; i++) {

        let name = cards[i].querySelector(".food-name")
                           .textContent.toLowerCase();

        let foodCategory = cards[i].dataset.category;

        let matchesSearch = name.includes(search);

        let matchesCategory =
            category === "all" || foodCategory === category;

        if (matchesSearch && matchesCategory) {

            cards[i].hidden = false;
            count++;

        } else {

            cards[i].hidden = true;
        }
    }

    document.getElementById("itemCount").textContent =
        count + (count === 1 ? " Item" : " Items");

    document.getElementById("noResults").hidden =
        count !== 0;
}


// Automatically hide success message

setTimeout(function () {

    let message = document.querySelector(".cart-success");

    if (message) {

        message.hidden = true;
    }

}, 3000);