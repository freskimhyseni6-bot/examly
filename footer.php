</main>
<?php if (!empty($charts)): ?>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
<script src="<?= url('assets/js/charts.js') ?>"></script>
<?php endif; ?>
<?php if (!empty($examJs)): ?><script src="<?= url('assets/js/exam.js') ?>"></script><?php endif; ?>
<script src="<?= url('assets/js/app.js') ?>"></script>
</body>
</html>
