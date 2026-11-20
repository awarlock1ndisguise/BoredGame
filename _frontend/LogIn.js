const loginBtn = document.getElementById('loginDropdownLink');
const loginDropdown = document.getElementById('loginDropdown')
const loginChevron = document.getElementById('loginChevron')
const addGameBtn = document.getElementById('addGameBtn')
const addNewGame = document.getElementById('addNewGame')

loginBtn.addEventListener('click', (e) =>{
    e.stopPropagation();

    const isHidden = loginDropdown.classList.toggle('hidden');
    

    if(loginChevron){
        loginChevron.classList.toggle('rotate-180', !isHidden);
    }

    loginBtn.setAttribute('aria-expanded', (!isHidden).toString());
});
document.addEventListener('click', (e) => {
    if (!loginDropdown.contains(e.target) && !loginBtn.contains(e.target)) {
      loginDropdown.classList.add('hidden');
      if (loginChevron) loginChevron.classList.remove('rotate-180');
      loginBtn.setAttribute('aria-expanded', 'false');
    }
  });

  addGameBtn.addEventListener('click', (e)=>{
    e.stopPropagation();

      const isHidden = addNewGame.classList.toggle('hidden');

  });

  document.addEventListener('click'), (e)=> {
    if (!addGameBtn.contains(e.target) && !addNewGame.contains(e.target)) {
      addNewGame.classList.add('hidden');
    }
  };