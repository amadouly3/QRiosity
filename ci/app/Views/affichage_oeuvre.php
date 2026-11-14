<div class="container" style="padding-top: 7rem; padding-bottom: 3rem;">

<?php if (!empty($oeuvre)) : ?>
  <h1 class="text-center mb-4"><?= esc($oeuvre[0]['ovr_nom']) ?></h1>

  <div class="row justify-content-center">
    <div class="col-md-5 mb-3">
      <img src="<?php echo base_url('images/' . $oeuvre[0]['ovr_photo']); ?>" class="img-fluid rounded shadow-sm" alt="<?= esc($oeuvre[0]['ovr_nom']) ?>">
    </div>
    <div class="col-md-6">
      <h5>Description</h5>
      <p><?= esc($oeuvre[0]['ovr_presentation']) ?></p>

      <h5>Exposant(s)</h5>
      <ul>
<?php foreach ($oeuvre as $ligne) : ?>
<?php if (!empty($ligne['exp_id'])) : ?>
        <li><?= esc($ligne['exp_prenom'] . ' ' . $ligne['exp_nom']) ?></li>
<?php endif; ?>
<?php endforeach; ?>
      </ul>
    </div>
  </div>
<?php else : ?>
  <p class="text-center">Aucune œuvre connue !</p>
<?php endif; ?>

  <p class="text-center mt-4"><a href="<?php echo site_url('oeuvre/afficher'); ?>">Retour à la galerie</a></p>
</div>