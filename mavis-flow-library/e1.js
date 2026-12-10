(async () => {
  const t = (document.body.innerText||'').replace(/\s+/g,' ').slice(0,700);
  const signin = [...document.querySelectorAll('a')].filter(a=>/sign in|sign-in/i.test(a.innerText||'')).map(a=>a.href).slice(0,3);
  return JSON.stringify({href: location.href, title: document.title, t, signin});
})()