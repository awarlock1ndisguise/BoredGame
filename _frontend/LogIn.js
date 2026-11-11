const loginBtn = document.getElementById('loginDropdownLink');
const loginDropdown = document.getElementById('loginDropdown')
const loginChevron = document.getElementById('loginChevron')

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