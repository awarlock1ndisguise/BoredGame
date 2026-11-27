
// Get game ID from the URL

const params = new URLSearchParams(window.location.search);
const gameId = Number(params.get("id"));

// Load game details from the database

async function loadGameDetails() {
    try {
        const response = await fetch("http://127.0.0.1:5000/api/games");

        if (!response.ok) {
            throw new Error("Could not load games");
        }

        const data = await response.json();

        const game = data.games.find(game => game.id === gameId);

        if (!game) {
            document.getElementById("gameName").textContent = "Game not found";
            return;
        }

        document.getElementById("gameName").textContent = game.name;
        document.getElementById("gameCategory").textContent = game.category || "Board Game";
        document.getElementById("gameDescription").textContent = game.description || "No description available";
        document.getElementById("gamePlayers").textContent = formatPlayers(game);
        document.getElementById("gameTime").textContent = `${game.playTime} min`;

        document.getElementById("gameCountry").textContent= game.country || "Unknown"
        document.getElementById("gameRules").textContent= game.rules || "No rules on this game"


        // Display store information

        const stores = game.stores || [];

        document.getElementById("gameStore").textContent =
            stores.length ? stores.map(s => s.store).join(", ") : "Not available";

        document.getElementById("storeLocation").textContent =
            stores.length ? [...new Set(stores.map(s => s.location).filter(Boolean))].join(", ") : "Not available";


        // Display store website links

        const websites = stores
            .filter(s => s.website)
            .map(s => s.website);
        const websiteBox = document.getElementById("storeWeb");
        websiteBox.replaceChildren();
        if (websites.length) {
            websites.forEach((url) => {
                const link = document.createElement("a");
                link.href = url;
                link.target = "_blank";
                link.rel = "noopener noreferrer";
                link.textContent = stores.find(s => s.website === url)?.store || "Visit website";
                link.className = "block underline hover:text-purple-900";
                websiteBox.appendChild(link);
            });
        } else {
            websiteBox.textContent = "Not available";
        }


    // Display game image

        if (game.image) {
    const img = document.getElementById("gameImage");
    img.src = gameImageUrl(game);
    img.alt = game.name;
    img.classList.remove("hidden");
    document.getElementById("gameImagePlaceholder").classList.add("hidden");
}

    } catch (error) {
        console.error("Error loading game details:", error);
        document.getElementById("gameName").textContent = "Could not load game";
    }
}

loadGameDetails();
