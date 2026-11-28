
const loginBtn = document.getElementById('loginDropdownLink');
const loginDropdown = document.getElementById('loginDropdown');
const loginChevron = document.getElementById('loginChevron');
const addGameBtn = document.getElementById('addGameBtn');
const addNewGame = document.getElementById('addNewGame');

const welcomeBanner = document.getElementById("welcomeBanner");
const displayUsername = document.getElementById("display-username");
const usernameLogin = document.getElementById("navUsername");
const loginForm = loginDropdown ? loginDropdown.querySelector("form") : null;

// Open and close login dropdown

if (loginBtn && loginDropdown) {
  loginBtn.addEventListener('click', (e) => {
    e.stopPropagation();

    const isHidden = loginDropdown.classList.toggle('hidden');

    if (loginChevron) {
      loginChevron.classList.toggle('rotate-180', !isHidden);
    }

    loginBtn.setAttribute('aria-expanded', (!isHidden).toString());
  });

  document.addEventListener('click', (e) => {
    if (!loginDropdown.contains(e.target) && !loginBtn.contains(e.target)) {
      loginDropdown.classList.add('hidden');

      if (loginChevron) {
        loginChevron.classList.remove('rotate-180');
      }

      loginBtn.setAttribute('aria-expanded', 'false');
    }
  });
}

// Open and close Add Game dropdown

if (addGameBtn && addNewGame) {
  addGameBtn.addEventListener('click', (e) => {
    e.stopPropagation();
    addNewGame.classList.toggle('hidden');
  });

  document.addEventListener('click', (e) => {
    if (!addGameBtn.contains(e.target) && !addNewGame.contains(e.target)) {
      addNewGame.classList.add('hidden');
    }
  });
}

// Log in check with app.py
function applyLoggedInState(username) {
  if (welcomeBanner && displayUsername) {
    displayUsername.textContent = username;
    welcomeBanner.classList.remove("hidden");
  }

  if (usernameLogin) {
    usernameLogin.textContent = username;
    usernameLogin.classList.remove("hidden");
    usernameLogin.classList.add("text-[#FFFF00]", "uppercase", "font-semibold");
  }

  if (loginDropdown) {
    loginDropdown.classList.add("hidden");

    if (loginChevron) {
      loginChevron.classList.remove("rotate-180");
    }

    loginDropdown.innerHTML = `
      <div class="space-y-3 text-center font-mono">
        <p class="text-xs text-[#FFF9A6]">
          Signed in as <span class="text-[#FFFF00] font-bold"></span>
        </p>
        <button id="logoutBtn" type="button"
          class="w-full py-2 text-xs font-bold uppercase text-black bg-[#FFFF00]
                 hover:bg-[#e6c200] rounded-lg transition-colors cursor-pointer">
          Log Out
        </button>
      </div>
    `;

    loginDropdown.querySelector("span").textContent = username;

    // Log out

    document.getElementById("logoutBtn").addEventListener("click", () => {
      localStorage.removeItem("boredgame_user");
      localStorage.removeItem("boredgame_user_id");
      window.location.reload();
    });
  }
}

// Restore saved login

const savedUser = localStorage.getItem("boredgame_user");

if (savedUser) {
  applyLoggedInState(savedUser);
}

// Handle Sign In form submit

if (loginForm) {
  loginForm.addEventListener("submit", async (e) => {
    e.preventDefault();

    const usernameInput = document.getElementById("username").value.trim();
    const passwordInput = document.getElementById("password").value;

    try {
      const response = await fetch("http://127.0.0.1:5000/api/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          username: usernameInput,
          password: passwordInput
        })
      });

      const data = await response.json();

      if (response.ok && data.success) {
        localStorage.setItem("boredgame_user", data.username);
        localStorage.setItem("boredgame_user_id", data.user_id);
        applyLoggedInState(data.username);
      } else {
        alert(data.message || "Incorrect username or password.");
      }
    } catch (error) {
      console.error("Login error:", error);
      alert("Could not connect to Flask server.");
    }
  });
}
