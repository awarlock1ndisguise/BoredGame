document.addEventListener("DOMContentLoaded", () => {
    const submitBtn = document.getElementById("add_game_btn");

    if (!submitBtn) return;

    submitBtn.addEventListener("click", async () => {


        // Collect form information

        const name = document.getElementById("game_name")?.value.trim();
        const country = document.getElementById("country_search")?.value.trim() || "Unknown";
        const description = document.getElementById("game_decription")?.value.trim();
        const rules = document.getElementById("game_rules")?.value.trim();


        // Selected radio buttons

        const minPlayers = document.querySelector('input[name="minPlayers"]:checked')?.value;
        const maxPlayers = document.querySelector('input[name="maxPlayers"]:checked')?.value;
        const duration = document.querySelector('input[name="Duration"]:checked')?.value;
        const type = document.querySelector('input[name="GameType"]:checked')?.value;


        // Check required fields

        if (!name || !minPlayers || !maxPlayers || !duration || !type || !description || !rules) {
            alert("Please fill out all fields and select all options before adding a game!");
            return;
        }


        // Validate player range

        if (Number(minPlayers) > Number(maxPlayers)) {
            alert("Min Players cannot be greater than Max Players!");
            return;
        }


        // Combine min and max into a single range string

        const playersRange = minPlayers === maxPlayers
            ? `${minPlayers}`
            : `${minPlayers}-${maxPlayers}`;


        // Prepare game data

        const payload = {
            name: name,
            players: playersRange,
            duration: duration,
            type: type,
            country: country,
            description: description,
            rules: rules
        };



        // Send new game to the backend

        try {
            const response = await fetch("http://127.0.0.1:5000/api/games", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify(payload)
            });

            const result = await response.json();

            if (!response.ok) {
                throw new Error(result.error || "Failed to add game");
            }

            alert(`"${name}" (${playersRange} players) has been added to the database!`);



            // Reset form fields after successful insert

            document.getElementById("game_name").value = "";
            document.getElementById("country_search").value = "";
            document.getElementById("game_decription").value = "";
            document.getElementById("game_rules").value = "";
            document.querySelectorAll('#addNewGame input[type="radio"]').forEach(r => r.checked = false);



            // Refresh the game list on the page if loadGames() exists

            if (typeof loadGames === "function") {
                loadGames();
            }

        } catch (error) {
            console.error("Error adding game:", error);
            alert("Error saving game: " + error.message);
        }
    });
});