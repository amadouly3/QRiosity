<link rel="stylesheet" href="<?php echo base_url();?>bootstrap2/assets/css/comptes_admin.css">

<?php
$pseudo=session()->get('a_user');
?>

<div class="accueil-admin">
<div class="profil-carte">

  <div class="profil-entete">
    <div class="profil-avatar"><?= esc(strtoupper(substr($pseudo, 0, 1))) ?></div>
    <p class="profil-sous-titre">Modifier mon profil</p>
    <h2 class="profil-pseudo"><?= esc($pseudo) ?></h2>
  </div>

  <div class="profil-formulaire">
<?php echo form_open('/compte/modifier_profil'); ?>
<?= csrf_field() ?>

    <div class="mb-3">
      <label class="form-label">Pseudo : </label>
      <input type="text" class="form-control" value="<?= esc($pseudo) ?>" readonly>
    </div>

    <div class="form-ligne mb-3">
      <div>
        <label for="prenom" class="form-label">Prénom : </label>
        <input type="text" name="prenom" id="prenom" class="form-control" value="<?= set_value('prenom', $profil->pro_prenom) ?>">
        <?= validation_show_error('prenom') ?>
      </div>
      <div>
        <label for="nom" class="form-label">Nom : </label>
        <input type="text" name="nom" id="nom" class="form-control" value="<?= set_value('nom', $profil->pro_nom) ?>">
        <?= validation_show_error('nom') ?>
      </div>
    </div>

    <div class="form-ligne">
      <div>
        <label for="mdp" class="form-label">Nouveau mot de passe : </label>
        <input type="password" name="mdp" id="mdp" class="form-control">
        <?= validation_show_error('mdp') ?>
      </div>
      <div>
        <label for="mdp2" class="form-label">Confirmation du mot de passe : </label>
        <input type="password" name="mdp2" id="mdp2" class="form-control">
        <?= validation_show_error('mdp2') ?>
      </div>
    </div>

    <div class="profil-actions">
      <a href="<?php echo site_url('compte/afficher_profil'); ?>" class="btn-compte-sec">Annuler</a>
      <button type="submit" class="btn-compte border-0">Valider</button>
    </div>

</form>
  </div>

</div>
</div>