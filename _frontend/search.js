let games = [];
let currentView = "all";

let favorites = JSON.parse(localStorage.getItem("favoriteGames") || "[]")
    .map(String);

function saveFavorites() {
    localStorage.setItem("favoriteGames", JSON.stringify(favorites));
}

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

const results = games.filter(game => {
    const matchesSearch = game.name.toLowerCase()
        .includes(search.value.toLowerCase());

    const matchesFavorites =
        currentView === "all" ||
        favorites.includes(String(game.id));

    return matchesSearch && matchesFavorites;
});



if (currentView === "favorites" && results.length === 0) {
    gameList.innerHTML = `
        <div class="col-span-full text-center py-20">
            <i class="fa-regular fa-heart text-6xl text-[#FF1493] mb-6"></i>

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


heartButton.addEventListener("click", () => {
    const gameId = String(game.id);

    if (favorites.includes(gameId)) {
        favorites = favorites.filter(id => id !== gameId);
    } else {
        favorites.push(gameId);
    }

    saveFavorites();
    showGames();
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


const favoritesLink = document.getElementById("favoritesLink");

favoritesLink.addEventListener("click", (event) => {
    event.preventDefault();

    currentView = "favorites";
    updateNavigation();
    search.value = "";

    loadGames();
});



function updateNavigation() {
    const allGamesLink = document.getElementById("allGamesLink");
    const favoritesLink = document.getElementById("favoritesLink");

    [allGamesLink, favoritesLink].forEach(link => {
        link.classList.remove(
            "text-[#FFFF00]",
            "underline",
            "underline-offset-4",
            "decoration-2"
        );
        link.classList.add("text-[#DFD9D8]");
    });

    const activeLink = currentView === "all"
        ? allGamesLink
        : favoritesLink;

    activeLink.classList.remove("text-[#DFD9D8]");
    activeLink.classList.add(
        "text-[#FFFF00]",
        "underline",
        "underline-offset-4",
        "decoration-2"
    );
}


const allGamesLink = document.getElementById("allGamesLink");

allGamesLink.addEventListener("click", (event) => {
    event.preventDefault();

    currentView = "all";
    updateNavigation();
    search.value = "";

    loadGames();
});


updateNavigation();
