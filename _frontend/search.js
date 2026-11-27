let games = [];

// Load games from the database

async function loadGames() {
    try {
        const response = await fetch("http://127.0.0.1:5000/api/games");

        if (!response.ok) {
            throw new Error("Could not load games");
        }

        const data = await response.json();

        games = data.games.map(game => ({
            id: game.id,
            name: game.name,
            image: game.image,
            description: game.description,
            category: game.category || "Board Game",
            players: formatPlayers(game),
            time: `${game.playTime} min`
        }));

                await fetchFavorites();
        showGames();

    } catch (error) {
        console.error("Error loading games:", error);
    }
}


const search = document.getElementById("gameSearch");
const gameList = document.getElementById("gameList");

// Display game cards

function showGames() {
    gameList.innerHTML = "";

const results = games.filter(game => {
    const matchesSearch = game.name.toLowerCase()
        .includes(search.value.toLowerCase());

return matchesSearch;
});

    const oldMessage = document.getElementById("searchMessage");
    if (oldMessage) oldMessage.remove();

// Show message if no games are found

    if (results.length === 0 && search.value.trim() !== "") {
        const message = document.createElement("div");
        message.id = "searchMessage";
        message.textContent = "No games found matching your search.";

        message.className = "fixed top-64 left-1/2 -translate-x-1/2 bg-[#FFFF00] text-black px-6 py-3 rounded-lg shadow-lg z-50 text-sm font-bold";

        document.body.appendChild(message);

        setTimeout(() => message.remove(), 10000);
        return;
    }

    results.forEach(game => {
    const isSaved = isFavorite(game.id);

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

            <p class="text-sm text-purple-600">${game.category}</p>

            <h2 class="text-xl font-bold mt-2 text-black uppercase">${game.name}</h2>

            <p class="text-gray-500 mt-3">
                👥 ${game.players} players
            </p>

            <p class="text-gray-500">
                🕒 ${game.time}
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


        const viewButton = card.querySelector(".view-game-btn");

        viewButton.addEventListener("click", () => {
            window.location.href = `GameDetails.html?id=${game.id}`;
        });


        const heartButton = card.querySelector(".favorite-btn");


// Add or remove favorites

heartButton.addEventListener("click", () => {
    toggleFavorite(game.id);
});


        gameList.appendChild(card);
    });
}

const searchToggle = document.getElementById("searchToggle");
const gameSearch = document.getElementById("gameSearch");


// Toggle search bar

searchToggle.addEventListener("click", (e) => {
    e.stopPropagation();

    const isHidden = gameSearch.classList.toggle("hidden");

    if (!isHidden) {
        gameSearch.focus();
    }
});

document.addEventListener("click", (e) => {
    if (
        window.innerWidth < 640 &&
        !gameSearch.contains(e.target) &&
        !searchToggle.contains(e.target)
    ) {
        gameSearch.classList.add("hidden");
    }
});

// Search games by name

let searchTimer;

search.addEventListener("input", () => {
    clearTimeout(searchTimer);

    searchTimer = setTimeout(async () => {
        const name = search.value.trim();

        if (!name) {
            loadGames();
            return;
        }

        try {
            const response = await fetch(
                "http://127.0.0.1:5000/api/games/search?name=" +
                encodeURIComponent(name)
            );

            if (!response.ok) {
                throw new Error("Search failed");
            }

            const data = await response.json();

            if (search.value.trim() !== name) return;

            games = data.games.map(game => ({
                id: game.id,
                name: game.name,
                category: game.category || "Board Game",
                players: formatPlayers(game),
                time: `${game.playTime} min`,
                image: game.image
            }));

            showGames();

        } catch (error) {
            console.error("Search error:", error);
        }
    }, 300);
});

loadGames();