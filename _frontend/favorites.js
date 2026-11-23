
let favorites = JSON.parse(localStorage.getItem("favoriteGames") || "[]").map(String);

function saveFavorites() {
    localStorage.setItem("favoriteGames", JSON.stringify(favorites));
}

function isFavorite(gameId) {
    return favorites.includes(String(gameId));
}

function toggleFavorite(gameId) {
    gameId = String(gameId);

    if (isFavorite(gameId)) {
        favorites = favorites.filter(id => id !== gameId);
    } else {
        favorites.push(gameId);
    }

saveFavorites();


    if (document.getElementById("favoritesList")) {
        loadFavoritesPage();
    } else if (typeof showGames === "function") {
        showGames();
    }
}



async function loadFavoritesPage() {
    const favoriteList = document.getElementById("favoritesList");

    if (!favoriteList) return;

    try {
        const response = await fetch("http://127.0.0.1:5000/api/games");

        if (!response.ok) {
            throw new Error("Could not load games");
        }

        const data = await response.json();

        const searchText = document.getElementById("gameSearch").value.toLowerCase().trim();

        const savedGames = data.games.filter(game =>
            isFavorite(game.id) &&
            game.name.toLowerCase().includes(searchText)
        );

        favoriteList.innerHTML = "";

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

            card.querySelector(".favorite-btn").addEventListener("click", () => {
                toggleFavorite(game.id);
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
}


const favoritesSearch = document.getElementById("gameSearch");

if (favoritesSearch) {
    favoritesSearch.addEventListener("input", () => {
        loadFavoritesPage();
    });
}