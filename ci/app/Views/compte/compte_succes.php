<link rel="stylesheet" href="<?php echo base_url();?>bootstrap/css/comptes_creer.css">

<div class="form-page">
<div class="form-carte text-center">

<i class="bi bi-check-circle-fill" style="font-size: 4rem; color: #198754;"></i>

<h2 class="form-titre mt-3">Bravo !</h2>

<p>Formulaire rempli, le compte suivant a été ajouté :</p>

<p class="fw-bold fs-5 mb-4"><?php echo $le_compte; ?></p>

<p class="text-muted mb-4">
<?php
echo $le_message;
?>
<span class="badge rounded-pill fs-6" style="background-color: #f4623a;"><?php echo $le_total->nb; ?></span>
</p>

<a href="<?php echo site_url('/'); ?>" class="btn btn-lg w-100 text-white fw-bold" style="background-color: #f4623a;">Retour à l'accueil</a>

</div>
</div>