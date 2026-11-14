<div class="container" style="padding-top: 7rem; padding-bottom: 3rem;">
  <h1 class="text-center mb-4"><?php echo $titre; ?></h1>

<?php if (!empty($oeuvres)) : ?>
  <div class="row">
<?php foreach ($oeuvres as $oeuvre) : ?>
    <div class="col-md-6 col-lg-4 mb-4">
        <a href="<?php echo site_url('oeuvre/' . $oeuvre['ovr_code']); ?>" style="text-decoration: none; color: inherit;">
            <div class="card h-100 shadow-sm">
                <img src="<?php echo base_url('images/' . $oeuvre['ovr_photo']); ?>" class="card-img-top" alt="<?= esc($oeuvre['ovr_nom']) ?>" style="height: 200px; object-fit: cover;">
                <div class="card-body">
                <h5 class="card-title"><?= esc($oeuvre['ovr_nom']) ?></h5>
                <p class="card-text mb-1"><strong>Créateur(s) :</strong> <?= esc($oeuvre['createurs']) ?></p>
                <p class="card-text"><strong>Traductions :</strong> <?= esc($oeuvre['langues']) ?></p>
                </div>
            </div>
        </a>
    </div>
<?php endforeach; ?>
  </div>
<?php else : ?>
  <p class="text-center">Aucune œuvre pour l'instant !</p>
<?php endif; ?>
</div>