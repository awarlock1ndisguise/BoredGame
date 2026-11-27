document.addEventListener("DOMContentLoaded", () => {
    const params = new URLSearchParams(window.location.search);
    const gameId = params.get("id");

    const commentForm = document.getElementById("commentForm");
    const textInput = document.getElementById("commentText");
    const commentsList = document.getElementById("commentsList");
    const commentCount = document.getElementById("commentCount");

    if (!gameId) return;

    // Prevent unsafe HTML in comments

    function escapeHTML(str) {
        const div = document.createElement("div");
        div.textContent = str;
        return div.innerHTML;
    }


    // Load comments from the database

    async function loadComments() {
        try {
            const response = await fetch(`http://127.0.0.1:5000/api/games/${gameId}/comments`);
            if (!response.ok) throw new Error("Failed to load comments");

            const comments = await response.json();
            commentCount.textContent = comments.length;
            commentsList.innerHTML = "";

            if (comments.length === 0) {
                commentsList.innerHTML = `
                    <p class="text-purple-800/70 text-xs text-center py-3">
                        No comments yet.
                    </p>
                `;
                return;
            }


            // Display game comments

            comments.forEach(comment => {
                const item = document.createElement("div");
                item.className = "bg-white/90 rounded-lg px-3 py-2 border border-purple-200 flex items-start justify-between gap-3";

                item.innerHTML = `
                    <p class="text-gray-800 text-xs sm:text-sm leading-snug break-words">${escapeHTML(comment.text)}</p>
                    <span class="text-[11px] text-gray-400 shrink-0">${escapeHTML(comment.date)}</span>
                `;

                commentsList.appendChild(item);
            });
        } catch (error) {
            console.error("Error loading comments:", error);
            commentsList.innerHTML = `
                <p class="text-red-700 text-xs text-center py-2">
                    Could not load comments.
                </p>
            `;
        }
    }


    // Post a new comment

    commentForm.addEventListener("submit", async (e) => {
        e.preventDefault();

        const text = textInput.value.trim();
        if (!text) return;

        try {
            const response = await fetch(`http://127.0.0.1:5000/api/games/${gameId}/comments`, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ text })
            });

            if (!response.ok) throw new Error("Failed to post comment");

            textInput.value = "";
            loadComments();
        } catch (error) {
            console.error("Error posting comment:", error);
        }
    });

    loadComments();
});