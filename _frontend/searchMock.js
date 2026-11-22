document.addEventListener("DOMContentLoaded", () => {
    // 1. Sync favorites with localStorage (matches your Library page)
    let favorites = JSON.parse(localStorage.getItem("favoriteGames") || "[]").map(String);

    function saveFavorites() {
        localStorage.setItem("favoriteGames", JSON.stringify(favorites));
    }

    // 2. Mock database with IDs so favorites & GameDetails.html links work
    const games = [
        { id: "1", name: "Monopoly", category: "Family", minPlayers: 2, maxPlayers: 8, players: "2 - 8", minTime: 60, maxTime: 180, time: "60-180 min" },
        { id: "2", name: "UNO", category: "Card", minPlayers: 2, maxPlayers: 10, players: "2 - 10", minTime: 15, maxTime: 30, time: "15-30 min" },
        { id: "3", name: "Chess", category: "Strategy", minPlayers: 2, maxPlayers: 2, players: "2 - 2", minTime: 30, maxTime: 60, time: "30-60 min" },
        { id: "4", name: "Clue", category: "Mystery", minPlayers: 2, maxPlayers: 6, players: "2 - 6", minTime: 45, maxTime: 60, time: "45-60 min" },
        { id: "5", name: "Codenames", category: "Party", minPlayers: 4, maxPlayers: 8, players: "4 - 8", minTime: 15, maxTime: 25, time: "15-25 min" },
        { id: "6", name: "Pandemic", category: "Cooperative", minPlayers: 2, maxPlayers: 4, players: "2 - 4", minTime: 45, maxTime: 60, time: "45-60 min" },
        { id: "7", name: "Trivial Pursuit", category: "Trivia", minPlayers: 2, maxPlayers: 6, players: "2 - 6", minTime: 60, maxTime: 90, time: "60-90 min" },
        { id: "8", name: "Jenga", category: "Dexterity", minPlayers: 1, maxPlayers: 8, players: "1 - 8", minTime: 10, maxTime: 20, time: "10-20 min" }
    ];

    const gameList = document.getElementById("gameList");
    const filterBtn = document.getElementById("submit_game");
    const allRadios = document.querySelectorAll('input[type="radio"]');

    if (!gameList) {
        console.error('Error: Could not find an element with id="gameList" in your HTML.');
        return;
    }

    // Helper: Match player count range
    function matchesPlayers(game, selectedPlayers) {
        if (!selectedPlayers) return true;
        if (selectedPlayers === "1-3") return game.minPlayers <= 3 && game.maxPlayers >= 1;
        if (selectedPlayers === "4-6") return game.minPlayers <= 6 && game.maxPlayers >= 4;
        if (selectedPlayers === "7+") return game.maxPlayers >= 7;
        return true;
    }

    // Helper: Match play duration range
    function matchesDuration(game, selectedDuration) {
        if (!selectedDuration) return true;
        if (selectedDuration === "0-30") return game.minTime <= 30;
        if (selectedDuration === "31-60") return game.minTime <= 60 && game.maxTime >= 31;
        if (selectedDuration === "61+") return game.maxTime >= 61;
        return true;
    }

    function filterGames() {
        gameList.innerHTML = "";

        const selectedPlayers = document.querySelector('input[name="players"]:checked')?.value;
        const selectedType = document.querySelector('input[name="GameType"]:checked')?.value;
        const selectedDuration = document.querySelector('input[name="Duration"]:checked')?.value;

        const results = games.filter(game => {
            const playerMatch = matchesPlayers(game, selectedPlayers);
            const typeMatch = !selectedType || game.category.toLowerCase() === selectedType.toLowerCase();
            const durationMatch = matchesDuration(game, selectedDuration);

            return playerMatch && typeMatch && durationMatch;
        });

        // Empty state message
        if (results.length === 0) {
            gameList.innerHTML = `
                <div class="col-span-full bg-black/80 border-2 border-[#FFFF00] p-4 text-[#FFF9A6] font-mono">
                    &gt; ERROR 404: No boardgames match those exact filters. Try resetting or picking fewer options!
                </div>
            `;
            return;
        }

        // Render cards using your exact Library card design
        results.forEach(game => {
            const isSaved = favorites.includes(String(game.id));
            const card = document.createElement("div");

            card.className = "bg-[#dcd0ff] rounded shadow-[6px_6px_1px_#9D00FF] p-5 relative border border-4 border-black";

            card.innerHTML = `
                <button
                    type="button"
                    class="favorite-btn absolute top-0 right-5 w-12 h-16 bg-[#FFFF00] hover:bg-[#7C3AED] text-white flex items-start justify-center pt-4 shadow-md transition-colors duration-200 cursor-pointer"
                    style="clip-path: polygon(0 0, 100% 0, 100% 100%, 50% 78%, 0 100%);"
                    aria-label="Add ${game.name} to favorites"
                    aria-pressed="${isSaved}"
                >
                    <i class="${isSaved ? 'fa-solid text-black' : 'fa-regular text-white'} fa-heart text-2xl transition-transform duration-200"
                    style="${isSaved ? '-webkit-text-stroke: 1px black;' : ''}">
                    </i>
                </button>

                <div class="h-40 bg-purple-100 rounded-lg mb-4 border-2 border-purple-700"></div>

                <p class="text-sm text-purple-600">${game.category}</p>

                <h2 class="text-xl font-bold mt-2 text-black uppercase">${game.name}</h2>

                <p class="text-gray-500 mt-3">
                    👥 ${game.players} players
                </p>

                <p class="text-gray-500">
                    🕒 ${game.time}
                </p>

                <button class="view-game-btn group relative inline-flex text-purple-800
                   h-12 items-center underline justify-center overflow-hidden font-medium cursor-pointer">
                    <span>About game</span>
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

    // Trigger filter on button click
    if (filterBtn) {
        filterBtn.addEventListener("click", filterGames);
    }

    // Trigger filter when radio buttons change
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

    // Initial load
    filterGames();
});