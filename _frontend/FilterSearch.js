document.addEventListener("DOMContentLoaded", () => {
    let games = [];

    // 1. Sync favorites with localStorage (matches your Library page)
    let favorites = JSON.parse(localStorage.getItem("favoriteGames") || "[]").map(String);

    function saveFavorites() {
        localStorage.setItem("favoriteGames", JSON.stringify(favorites));
    }

    const gameList = document.getElementById("gameList");
    const filterBtn = document.getElementById("submit_game");
    const allRadios = document.querySelectorAll('input[type="radio"]');

    if (!gameList) {
        console.error('Error: Could not find an element with id="gameList" in your HTML.');
        return;
    }

    // Helper: Parse ranges like "2-8", "30-60", "2", or "7+" into { min, max }
    function parseRange(value, defaultMin = 1, defaultMax = 999) {
        if (value === null || value === undefined || value === "") {
            return { min: defaultMin, max: defaultMax };
        }

        const str = String(value).trim();

        if (str.endsWith("+")) {
            const min = parseInt(str, 10) || defaultMin;
            return { min, max: defaultMax };
        }

        const numbers = str.match(/\d+/g);
        if (!numbers) return { min: defaultMin, max: defaultMax };

        const min = parseInt(numbers[0], 10);
        const max = numbers.length > 1 ? parseInt(numbers[1], 10) : min;

        return { min, max };
    }

    //  Fetch games 
    async function loadGames() {
        try {
            const response = await fetch("http://127.0.0.1:5000/api/games");

            if (!response.ok) {
                throw new Error("Could not load games from database");
            }

            const data = await response.json();
            // Handles both { "games": [...] } and a direct [...] array response
            const rawGames = Array.isArray(data) ? data : data.games;

            games = rawGames.map(game => {
                const playerRange = parseRange(game.players, 1, 99);
                const durationRange = parseRange(game.playTime, 1, 999);

                return {
                    id: game.id,
                    name: game.name,
                    image: game.image,
                    description: game.description,
                    rules: game.rules,
                    country: game.country,
                    type: game.category || "Board Game",
                    players: game.players || "1-4",
                    minPlayers: playerRange.min,
                    maxPlayers: playerRange.max,
                    durationDisplay: game.playTime != null ? `${game.playTime} min` : "N/A",
                    minDuration: durationRange.min,
                    maxDuration: durationRange.max
                };
            });

            filterGames();

        } catch (error) {
            console.error("Error loading games:", error);
            gameList.innerHTML = `
                <div class="col-span-full bg-black/80 border-2 border-[#FFFF00] p-4 text-[#FFF9A6] font-mono">
                    &gt; CONNECTION ERROR: Could not fetch games from the server. Make sure your Flask backend is running!
                </div>
            `;
        }
    }

    // Helper: Check if game.players overlaps with selected radio ("1-3", "4-6", "7+")
    function matchesPlayers(game, selectedPlayers) {
        if (!selectedPlayers) return true;
        if (selectedPlayers === "1-3") return game.minPlayers <= 3 && game.maxPlayers >= 1;
        if (selectedPlayers === "4-6") return game.minPlayers <= 6 && game.maxPlayers >= 4;
        if (selectedPlayers === "7+") return game.maxPlayers >= 7;
        return true;
    }

    // Helper: Check if game.duration overlaps with selected radio ("0-30", "31-60", "61+")
    function matchesDuration(game, selectedDuration) {
        if (!selectedDuration) return true;
        if (selectedDuration === "0-30") return game.minDuration <= 30;
        if (selectedDuration === "31-60") return game.minDuration <= 60 && game.maxDuration >= 31;
        if (selectedDuration === "61+") return game.maxDuration >= 61;
        return true;
    }

    // 3. Filter games and render cards
    function filterGames() {
        gameList.innerHTML = "";

        const selectedPlayers = document.querySelector('input[name="players"]:checked')?.value;
        const selectedType = document.querySelector('input[name="GameType"]:checked')?.value;
        const selectedDuration = document.querySelector('input[name="Duration"]:checked')?.value;

        const results = games.filter(game => {
            const playerMatch = matchesPlayers(game, selectedPlayers);
            const typeMatch = !selectedType || game.type.toLowerCase().includes(selectedType.toLowerCase());
            const durationMatch = matchesDuration(game, selectedDuration);

            return playerMatch && typeMatch && durationMatch;
        });

        if (results.length === 0) {
            gameList.innerHTML = `
                <div class="col-span-full bg-black/80 border-2 border-[#FFFF00] p-4 text-[#FFF9A6] font-mono">
                    &gt; ERROR 404: No boardgames match those exact filters. Try resetting or picking fewer options!
                </div>
            `;
            return;
        }

        results.forEach(game => {
            const isSaved = favorites.includes(String(game.id));
            const card = document.createElement("div");

            card.className = "bg-[#dcd0ff] rounded shadow-[6px_6px_1px_#9D00FF] p-5 relative border border-4 border-black";

            card.innerHTML = `
            <button
                type="button"
                class="favorite-btn absolute top-0 right-5 w-12 h-16 bg-[#FFFF00] hover:bg-[#7C3AED] text-white flex items-start justify-center pt-4 shadow-md transition-colors duration-200"
                style="clip-path: polygon(0 0, 100% 0, 100% 100%, 50% 78%, 0 100%);"
                aria-label="Add ${game.name} to favorites"
                aria-pressed="${isSaved}"
            >
               <i class="${isSaved ? 'fa-solid' : 'fa-regular'} fa-heart text-2xl transition-transform duration-200"
                style="color: ${isSaved ? '#FF0000' : '#FFFFFF'};">
                </i>

            </button>

            <div class="h-40 bg-purple-100 rounded-lg mb-4 border-2 border-purple-700 flex items-center justify-center overflow-hidden">
            ${gameImageHtml(game, "h-full w-full object-contain")}
            </div>

            <p class="text-sm text-purple-600">${game.type}</p>

            <h2 class="text-xl font-bold mt-2 text-black uppercase">${game.name}</h2>

            <p class="text-gray-500 mt-3">
                👥 ${game.players} players
            </p>

            <p class="text-gray-500">
                🕒 ${game.durationDisplay}
            </p>

            <button class="view-game-btn group relative inline-flex text-purple-800
               h-12 items-center underline justify-center overflow-hidden font-medium 
               text-neutral-200">
                
               <span> About game</span>
               
               <div class="w-0 translate-x-[100%] pl-0 opacity-0 transition-all 
               duration-200 group-hover:w-5 group-hover:translate-x-0 group-hover:pl-1 
               group-hover:opacity-100">

                    <i class="fa-solid fa-arrow-right"></i>
                </div>
               
            </button>
        `;
            // Navigate to GameDetails.html
            const viewButton = card.querySelector(".view-game-btn");
            viewButton.addEventListener("click", () => {
                window.location.href = `GameDetails.html?id=${game.id}`;
            });

            // Toggle favorite & sync with localStorage
            const heartButton = card.querySelector(".favorite-btn");
            heartButton.addEventListener("click", () => {
                const gameId = String(game.id);

                if (favorites.includes(gameId)) {
                    favorites = favorites.filter(id => id !== gameId);
                } else {
                    favorites.push(gameId);
                }

                saveFavorites();
                filterGames();
            });

            gameList.appendChild(card);
        });
    }

    
    if (filterBtn) {
        filterBtn.addEventListener("click", filterGames);
    }


    allRadios.forEach(radio => {
        radio.addEventListener("change", filterGames);
    });

    // Allow clicking an active radio button again to uncheck/reset it
    allRadios.forEach(radio => {
        radio.addEventListener("click", function () {
            if (this.dataset.wasChecked === "true") {
                this.checked = false;
                this.dataset.wasChecked = "false";
                filterGames();
            } else {
                document.querySelectorAll(`input[name="${this.name}"]`).forEach(r => r.dataset.wasChecked = "false");
                this.dataset.wasChecked = "true";
            }
        });
    });

    
    loadGames();
});