// Renders every <canvas data-chart='{Chart.js config JSON}'> produced by PHP chart()
document.querySelectorAll('canvas[data-chart]').forEach(function (c) {
  try { new Chart(c, JSON.parse(c.dataset.chart)); } catch (err) { console.error('Chart error', err); }
});
