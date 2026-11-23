<link rel="stylesheet" href="<?php echo base_url();?>bootstrap/css/accueil.css">
 
<div class="container mt-5 pt-5">
  <h1 class="section-titre"><?php echo $titre;?></h1>
<?php
if (isset($news)){
?>
  <div class="row justify-content-center">
    <div class="col-lg-9">
      <div class="card shadow border-0 mb-4" style="border-top: 6px solid #c8a165 !important;">
        <div class="card-body p-4 p-md-5">
          <p class="text-uppercase small mb-2" style="color: #8a7b66; letter-spacing: .1em;">Actualité n° <?php echo $news->act_id; ?></p>
          <h2 class="card-title mb-3" style="color: #5a3520; font-size: 2.2rem;"><?php echo $news->act_intitule; ?></h2>
          <p class="small mb-4 pb-3 border-bottom" style="color: #8a7b66;">Publiée le <?php echo $news->act_date_publication; ?></p>
          <p class="card-text fs-5" style="line-height: 1.8; color: #3b2a1a;"><?php echo $news->act_description; ?></p>
        </div>
      </div>
      <p class="text-center"><a class="btn btn-lg" style="background: #c8a165; color: #3b2a1a; font-weight: 700;" href="<?php echo site_url('/'); ?>">&larr; Retour aux actualités</a></p>
    </div>
  </div>
<?php
}
else {
    echo '<div class="alert alert-warning">Pas d\'actualité !</div>';
}
?>
</div>