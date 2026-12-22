// Countdown timer, answered counter, auto-submit and leave warning for exams
(function () {
  var timer = document.getElementById('timer'), form = document.getElementById('examForm');
  if (!timer || !form) return;
  var left = parseInt(timer.dataset.remaining, 10), done = false;

  function fmt(n) {
    var h = Math.floor(n / 3600), m = Math.floor((n % 3600) / 60), s = n % 60;
    var p = function (x) { return String(x).padStart(2, '0'); };
    return (h ? h + ':' : '') + p(m) + ':' + p(s);
  }
  function finish() { done = true; window.onbeforeunload = null; form.submit(); }

  function tick() {
    if (done) return;
    timer.textContent = fmt(Math.max(left, 0));
    if (left <= 60) timer.classList.add('danger');
    if (left <= 0) { finish(); return; }
    left--;
  }
  tick();
  setInterval(tick, 1000);

  var counter = document.getElementById('answered');
  form.addEventListener('change', function () {
    var names = {};
    form.querySelectorAll('input[type=radio]:checked').forEach(function (r) { names[r.name] = 1; });
    counter.textContent = Object.keys(names).length;
  });
  form.addEventListener('submit', function (e) {
    if (!done && !window.confirm('Submit your exam now?')) { e.preventDefault(); return; }
    done = true; window.onbeforeunload = null;
  });
  window.onbeforeunload = function () { return done ? undefined : 'Your exam is still in progress.'; };
})();
