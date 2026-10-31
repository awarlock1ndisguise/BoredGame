const games = [
    { name: "Monopoly", category: "Family", players: "2-8", time: "60-180 min" },
    { name: "UNO", category: "Card Game", players: "2-10", time: "15-30 min" },
    { name: "Chess", category: "Strategy", players: "2", time: "30-60 min" },
    { name: "Scrabble", category: "Word Game", players: "2-4", time: "60-90 min" },
    { name: "Clue", category: "Mystery", players: "2-6", time: "45-60 min" }
];
const search = document.getElementById("gameSearch");
const gameList = document.getElementById("gameList");

function showGames() {
    gameList.innerHTML = "";

    const results = games.filter(game =>
        game.name.toLowerCase().includes(search.value.toLowerCase())
    );

    results.forEach(game => {
        const card = document.createElement("div");

        card.className = "bg-white rounded-xl shadow-md p-5";

        card.innerHTML = `
            <div class="h-40 bg-purple-100 rounded-lg mb-4"></div>

            <p class="text-sm text-purple-600">${game.category}</p>

            <h2 class="text-xl font-bold mt-2">${game.name}</h2>

            <p class="text-gray-500 mt-3">
                👥 ${game.players} players
            </p>

            <p class="text-gray-500">
                🕒 ${game.time}
            </p>

            <button class="text-purple-700 font-semibold mt-4">
                View Game →
            </button>
        `;

        gameList.appendChild(card);
    });
}

search.addEventListener("input", showGames);

showGames();