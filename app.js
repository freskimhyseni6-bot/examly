// Confirm dialogs for forms marked with data-confirm
document.addEventListener('submit', function (e) {
  var msg = e.target.dataset && e.target.dataset.confirm;
  if (msg && !window.confirm(msg)) e.preventDefault();
});
// Fade success alerts
document.querySelectorAll('.alert-success').forEach(function (a) {
  setTimeout(function () { a.style.transition = 'opacity .6s'; a.style.opacity = '0'; }, 4000);
});
