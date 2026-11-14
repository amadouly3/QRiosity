<link rel="stylesheet" href="<?php echo base_url();?>bootstrap/css/accueil.css">
 
<div class="container mt-5 pt-5">
  <h1 class="section-titre"><?php echo $titre;?></h1>
 
<?php
if (isset($news)){
?>
  <div class="card shadow-sm border-0">
    <div class="card-body">
      <h2 class="card-title h4"><?php echo $news->act_intitule; ?></h2>
      <p class="card-subtitle text-muted">Actualité n° <?php echo $news->act_id; ?></p>
    </div>
  </div>
<?php
}
else {
    echo '<div class="alert alert-warning">Pas d\'actualité !</div>';
}
?>
</div>
