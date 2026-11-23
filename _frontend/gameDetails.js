
const params = new URLSearchParams(window.location.search);
const gameId = Number(params.get("id"));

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
        document.getElementById("gameStore").textContent = `${game.store}`;
        document.getElementById("storeLocation").textContent = `${game.location}`;
        document.getElementById("storeWeb").textContent = `${game.website}`;

        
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
