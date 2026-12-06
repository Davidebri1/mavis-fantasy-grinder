(function(){
  var reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var acts = document.querySelectorAll('.act');

  if (reduced || !('IntersectionObserver' in window)) {
    for (var i = 0; i < acts.length; i++) acts[i].classList.add('is-in');
    return;
  }

  var io = new IntersectionObserver(function(entries){
    for (var i = 0; i < entries.length; i++) {
      if (entries[i].isIntersecting) {
        entries[i].target.classList.add('is-in');
        io.unobserve(entries[i].target);
      }
    }
  }, { threshold: 0.34, rootMargin: '0px 0px -8% 0px' });

  for (var j = 0; j < acts.length; j++) io.observe(acts[j]);

  var ticking = false;
  function onScroll(){
    if (ticking) return;
    ticking = true;
    window.requestAnimationFrame(function(){
      ticking = false;
      // parallax travel is capped so the environment keeps framing the content
      document.documentElement.style.setProperty('--py', String(Math.min(window.scrollY, 1200)));
    });
  }
  window.addEventListener('scroll', onScroll, { passive:true });
  onScroll();
})();
