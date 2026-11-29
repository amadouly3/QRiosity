<link rel="stylesheet" href="<?php echo base_url();?>bootstrap2/assets/css/comptes_admin.css">

<?php
$session=session();
$pseudo=$session->get('a_user');
$role=$session->get('role');
?>

<div class="accueil-admin">
<div class="profil-carte">

  <div class="profil-entete">
    <div class="profil-avatar"><?= esc(strtoupper(substr($pseudo, 0, 1))) ?></div>
    <h2 class="profil-pseudo"><?= esc($pseudo) ?></h2>
<?php if ($role == 'A') : ?>
    <span class="profil-role profil-role-admin">Administrateur</span>
<?php else : ?>
    <span class="profil-role profil-role-orga">Organisateur</span>
<?php endif; ?>
  </div>

<?php if ($profil != null) : ?>
  <div class="profil-grille">
    <div class="profil-item">
      <small>Prénom</small>
      <span><?= esc($profil->pro_prenom) ?></span>
    </div>
    <div class="profil-item">
      <small>Nom</small>
      <span><?= esc($profil->pro_nom) ?></span>
    </div>
    <div class="profil-item">
      <small>Statut</small>
      <span><?= ($profil->pro_role == 'A') ? 'Administrateur' : 'Organisateur' ?></span>
    </div>
    <div class="profil-item">
      <small>Compte créé le</small>
      <span><?= esc(date('d/m/Y', strtotime($profil->pro_date))) ?></span>
    </div>
  </div>
<?php endif; ?>

  <div class="profil-actions">
    <a href="<?php echo site_url('compte/modifier_profil'); ?>" class="btn-compte">Modifier mon profil</a>
    <a href="<?php echo site_url('compte/deconnecter'); ?>" class="btn-compte-sec">Se déconnecter</a>
  </div>

</div>
</div>