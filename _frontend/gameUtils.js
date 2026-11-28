// Shared helpers for turning API game data into display text

function formatPlayers(game) {
    return game.players || "N/A";
}

// Some photo file names contain spaces, so encode the path before using it

function gameImageUrl(game) {
    return game.image ? encodeURI("IMAGES/GAMES/" + game.image) : "";
}

// Display the game image

function gameImageHtml(game, extraClasses = "") {
    if (!game.image) return "";
    return `<img src="${gameImageUrl(game)}" alt="${game.name}" class="${extraClasses}">`;
}

