<link rel="stylesheet" href="<?php echo base_url();?>bootstrap/css/livre_or.css">

<div class="livre-or">
  <h1 class="livre-or-titre"><?php echo $titre; ?></h1>

  <?php if (session()->getFlashdata('error')) : ?>
  <div class="alert alert-danger text-center">
    <?= esc(session()->getFlashdata('error')) ?>
  </div>
  <?php endif; ?>

  <div class="text-center mb-4">
  <a class="btn btn-primary" href="<?php echo site_url('livreor/ajouter'); ?>">Ajouter un commentaire</a>
</div>

<div class="livre-or">
  <h1 class="livre-or-titre"><?php echo $titre; ?></h1>
  
  <div class="text-center mb-4">
  <a class="btn btn-primary" href="<?php echo site_url('livreor/ajouter'); ?>">Ajouter un commentaire</a>
</div>
 
<?php
if (!empty($livre)) {
    foreach ($livre as $commentaire) {
?>
  <div class="mot">
    <p class="mot-texte"><?php echo ($commentaire["com_description"]); ?></p>
    
    <p class="mot-auteur">&mdash; <?php echo ($commentaire["vit_email"]); ?></p>

    <p class="mot-texte"><?php echo ($commentaire["com_date_ajout"]); ?></p>
  </div>
<?php
    }
} else {
    echo '<p class="mot-texte">Pas de commentaire !</p>';
}
?>
</div>
