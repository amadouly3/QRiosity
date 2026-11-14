<link rel="stylesheet" href="<?php echo base_url();?>bootstrap/css/accueil.css">

<?php foreach ($config as $expo) : ?>
<header class="hero">
  <div class="hero-contenu">
    <h1 class="hero-titre"><?php echo ($expo["pre_intitule"]); ?></h1>
    <p class="hero-vernissage">Le vernissage aura lieu dans <?= $expo['vernissage']; ?> jour(s).</p>
    <p class="hero-sous-titre"><?php echo $titre; ?></p>
  </div>
</header>
<?php endforeach; ?>

<div class="accueil-liens">
  <a class="btn-statique" href="<?php echo site_url('statique');?>">Voir la page statique</a>
  <p class="url-base">URL de base : <?php echo base_url(); ?></p>
</div>

<div class="actualites">
  <h2 class="section-titre">Dernières actualités</h2>

<?php if (! empty($actualites) && is_array($actualites)) : ?>
  <div class="table-responsive">
    <table class="table table-striped table-hover">
      <thead class="table-dark">
        <tr><th>Date</th><th>Titre</th><th>Description</th></tr>
      </thead>
      <tbody>
<?php foreach ($actualites as $actu) : ?>
        <tr>
          <td><?php echo ($actu["act_date_publication"]); ?></td>
          <td><a href="<?php echo site_url('actualite/afficher/' . $actu["act_id"]); ?>">
              <?php echo ($actu["act_intitule"]); ?></a>
          </td>
          <td><?php echo ($actu["act_description"]); ?></td>
        </tr>
<?php endforeach; ?>
      </tbody>
    </table>
  </div>
<?php else : ?>
  <p class="vide">Aucune actualité pour l'instant !</p>
<?php endif; ?>
</div>