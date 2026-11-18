
let games = [];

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
            description: game.description,
            category: game.category || "Board Game",
            players: `${game.minPlayers} - ${game.maxPlayers}`,
            time: `${game.playTime} min`
        }));

        showGames();

    } catch (error) {
        console.error("Error loading games:", error);
    }
}


const search = document.getElementById("gameSearch");
const gameList = document.getElementById("gameList");

function showGames() {
    gameList.innerHTML = "";

    const results = games.filter(game =>
        game.name.toLowerCase().includes(search.value.toLowerCase())
    );

    results.forEach(game => {
        const card = document.createElement("div");

        card.className = "bg-white rounded-xl shadow-md p-5 relative";

        card.innerHTML = `
            <button
                type="button"
                class="favorite-btn absolute top-0 right-5 w-12 h-16 bg-[#8B5CF6] hover:bg-[#7C3AED] text-white flex items-start justify-center pt-4 shadow-md transition-colors duration-200"
                style="clip-path: polygon(0 0, 100% 0, 100% 100%, 50% 78%, 0 100%);"
                aria-label="Add ${game.name} to favorites"
                aria-pressed="false"
            >
                <i class="fa-regular fa-heart text-2xl transition-transform duration-200"></i>
            </button>

            <div class="h-40 bg-purple-100 rounded-lg mb-4"></div>

            <p class="text-sm text-purple-600">${game.category}</p>

            <h2 class="text-xl font-bold mt-2">${game.name}</h2>

            <p class="text-gray-500 mt-3">
                👥 ${game.players} players
            </p>

            <p class="text-gray-500">
                🕒 ${game.time}
            </p>

            <button class="view-game-btn text-purple-700 font-semibold mt-4">
                View Game
            </button>
        `;


        const viewButton = card.querySelector(".view-game-btn");

        viewButton.addEventListener("click", () => {
            window.location.href = `GameDetails.html?id=${game.id}`;
        });


        const heartButton = card.querySelector(".favorite-btn");

        heartButton.addEventListener("click", () => {
            const heartIcon = heartButton.querySelector("i");
            const isFavorite = heartIcon.classList.contains("fa-solid");


        heartIcon.classList.toggle("fa-regular", isFavorite);
        heartIcon.classList.toggle("fa-solid", !isFavorite);

        heartIcon.classList.toggle("text-red-500", !isFavorite);
        heartIcon.classList.toggle("text-white", isFavorite);





            heartButton.setAttribute("aria-pressed", String(!isFavorite));
            heartButton.setAttribute(
                "aria-label",
                `${!isFavorite ? "Remove" : "Add"} ${game.name} ${!isFavorite ? "from" : "to"} favorites`
            );

            heartIcon.classList.add("scale-125");

            setTimeout(() => {
                heartIcon.classList.remove("scale-125");
            }, 200);
        });

        gameList.appendChild(card);
    });
}

const searchToggle = document.getElementById("searchToggle");
const gameSearch = document.getElementById("gameSearch");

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
                players: `${game.minPlayers} - ${game.maxPlayers}`,
                time: `${game.playTime} min`
            }));

            showGames();

        } catch (error) {
            console.error("Search error:", error);
        }
    }, 300);
});

loadGames();

