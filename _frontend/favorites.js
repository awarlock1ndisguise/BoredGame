
let favorites = [];

// Load favorites from the database

async function fetchFavorites() {
    const userId = Number(localStorage.getItem("boredgame_user_id"));

    if (!userId) {
        favorites = [];
        return;
    }

    const response = await fetch(`http://127.0.0.1:5000/api/favorites/${userId}`);

    if (!response.ok) {
        throw new Error("Could not load favorites");
    }

    const data = await response.json();
    favorites = data.favorites.map(game => String(game.id));
}

// Check if a game is saved

function isFavorite(gameId) {
    return favorites.includes(String(gameId));
}


// Add or remove favorites

async function toggleFavorite(gameId) {
    const userId = Number(localStorage.getItem("boredgame_user_id"));

    if (!userId) {
    const oldMessage = document.getElementById("favoriteMessage");
    if (oldMessage) oldMessage.remove();

    const message = document.createElement("div");
    message.id = "favoriteMessage";
    message.textContent = "Please log in to save favorites.";

    message.className = "fixed top-64 left-1/2 -translate-x-1/2 bg-[#FFFF00] text-black px-6 py-3 rounded-lg shadow-lg z-50 text-sm font-bold";
    document.body.appendChild(message);

    setTimeout(() => message.remove(), 3000);
    return;
}

    const alreadyFavorite = isFavorite(gameId);

    try {
        const response = await fetch("http://127.0.0.1:5000/api/favorites", {
            method: alreadyFavorite ? "DELETE" : "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({
                user_id: userId,
                game_id: Number(gameId)
            })
        });

        if (!response.ok) {
            throw new Error("Could not update favorite");
        }

        await fetchFavorites();

        if (document.getElementById("favoritesList")) {
            await loadFavoritesPage();
        } else if (typeof showGames === "function") {
            showGames();
        }

    } catch (error) {
        console.error("Favorites error:", error);
        alert("Could not update favorites.");
    }
}

// Load the favorites page

async function loadFavoritesPage() {
    const favoriteList = document.getElementById("favoritesList");

    if (!favoriteList) return;

    try {
        await fetchFavorites();

        const response = await fetch("http://127.0.0.1:5000/api/games");

        if (!response.ok) {
            throw new Error("Could not load games");
        }

        const data = await response.json();

        const searchText = (document.getElementById("gameSearch")?.value || "")
            .toLowerCase()
            .trim();

        const savedGames = data.games.filter(game =>
            isFavorite(game.id) &&
            game.name.toLowerCase().includes(searchText)
        );

        favoriteList.innerHTML = "";


        // Display empty favorites message

        if (savedGames.length === 0) {
            favoriteList.innerHTML = `
                <div class="col-span-full text-center py-20">
                    <i class="fa-regular fa-heart text-6xl text-[#FF0000] mb-6"></i>
                    <h2 class="text-2xl font-bold text-white mb-3">
                        No favorite games yet!
                    </h2>
                    <p class="text-[#DFD9D8]">
                        Browse games and click the heart to save your favorites.
                    </p>
                </div>
            `;
            return;
        }

        // Display favorite game cards

        savedGames.forEach(game => {
            const card = document.createElement("div");

            card.className = "bg-[#dcd0ff] rounded shadow-[6px_6px_1px_#9D00FF] p-5 relative border-4 border-black";

            card.innerHTML = `
                <button
                    type="button"
                    class="favorite-btn absolute top-0 right-5 w-12 h-16 bg-[#FFFF00] hover:bg-[#7C3AED] text-white flex items-start justify-center pt-4 shadow-md transition-colors duration-200"
                    style="clip-path: polygon(0 0, 100% 0, 100% 100%, 50% 78%, 0 100%);"
                    aria-label="Remove ${game.name} from favorites"
                    aria-pressed="true"
                >
                    <i class="fa-solid fa-heart text-2xl transition-transform duration-200"
                    style="color: #FF0000;"></i>
                </button>

                <div class="h-40 bg-purple-100 rounded-lg mb-4 border-2 border-purple-700 flex items-center justify-center overflow-hidden">
                    ${gameImageHtml(game, "h-full w-full object-contain")}
                </div>

                <p class="text-sm text-purple-600">${game.category || "Board Game"}</p>

                <h2 class="text-xl font-bold mt-2 text-black uppercase">${game.name}</h2>

                <p class="text-gray-500 mt-3">
                    ${formatPlayers(game)} players
                </p>

                <p class="text-gray-500">
                    🕒 ${game.playTime} min
                </p>

                <button class="view-game-btn group relative inline-flex text-purple-800 h-12 items-center underline justify-center overflow-hidden font-medium text-neutral-200">
                    <span>About game</span>
                    <div class="w-0 translate-x-[100%] pl-0 opacity-0 transition-all duration-200 group-hover:w-5 group-hover:translate-x-0 group-hover:pl-1 group-hover:opacity-100">
                        <i class="fa-solid fa-arrow-right"></i>
                    </div>
                </button>
            `;

            card.querySelector(".view-game-btn").addEventListener("click", () => {
                window.location.href = `GameDetails.html?id=${game.id}`;
            });

            card.querySelector(".favorite-btn").addEventListener("click", async () => {
                await toggleFavorite(game.id);
            });

            favoriteList.appendChild(card);
        });

    } catch (error) {
        console.error("Error loading favorites:", error);
        favoriteList.innerHTML = `
            <p class="text-white">Could not load favorite games.</p>
        `;
    }
}

if (document.getElementById("favoritesList")) {
    loadFavoritesPage();
} else {
    fetchFavorites()
        .then(() => {
            if (typeof showGames === "function") {
                showGames();
            }
        })
        .catch(error => console.error("Error loading favorites:", error));
}

// Search favorite games

const favoritesSearch = document.getElementById("gameSearch");

if (favoritesSearch) {
    favoritesSearch.addEventListener("input", () => {
        loadFavoritesPage();
    });
}
