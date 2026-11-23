<link rel="stylesheet" href="<?php echo base_url();?>bootstrap/css/formulaire.css">

<div class="form-page">
<div class="form-carte">
<h2 class="form-titre">Modifier mon profil</h2>

<?php echo form_open('/compte/modifier_profil'); ?>
<?= csrf_field() ?>

<div class="mb-3">
<label class="form-label">Pseudo : </label>
<input type="text" class="form-control" value="<?= esc(session()->get('a_user')) ?>" readonly>
</div>

<div class="mb-3">
<label for="prenom" class="form-label">Prénom : </label>
<input type="text" name="prenom" id="prenom" class="form-control" value="<?= set_value('prenom', $profil->pro_prenom) ?>">
<?= validation_show_error('prenom') ?>
</div>

<div class="mb-3">
<label for="nom" class="form-label">Nom : </label>
<input type="text" name="nom" id="nom" class="form-control" value="<?= set_value('nom', $profil->pro_nom) ?>">
<?= validation_show_error('nom') ?>
</div>

<div class="mb-3">
<label for="mdp" class="form-label">Nouveau mot de passe : </label>
<input type="password" name="mdp" id="mdp" class="form-control">
<?= validation_show_error('mdp') ?>
</div>

<div class="mb-3">
<label for="mdp2" class="form-label">Confirmation du mot de passe : </label>
<input type="password" name="mdp2" id="mdp2" class="form-control">
<?= validation_show_error('mdp2') ?>
</div>

<input type="submit" name="submit" value="Valider" class="btn-valider mt-2">
</form>

<p class="text-center mt-3 mb-0"><a href="<?php echo site_url('compte/afficher_profil'); ?>">Annuler</a></p>
</div>
</div>