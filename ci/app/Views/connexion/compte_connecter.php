<link rel="stylesheet" href="<?php echo base_url();?>bootstrap/css/comptes_creer.css">

<div class="form-page">
<div class="form-carte">
<h2 class="form-titre"><?php echo $titre; ?></h2>

<?php if (isset($erreur)) : ?>
<div class="alert alert-danger text-center"><?= esc($erreur) ?></div>
<?php endif; ?>

<?php echo form_open('/compte/connecter'); ?>
<?= csrf_field() ?>

<div class="mb-3">
<label for="pseudo" class="form-label">Pseudo : </label>
<input type="text" name="pseudo" id="pseudo" class="form-control" value="<?= set_value('pseudo') ?>">
<?= validation_show_error('pseudo') ?>
</div>

<div class="mb-3">
<label for="mdp" class="form-label">Mot de passe : </label>
<input type="password" name="mdp" id="mdp" class="form-control">
<?= validation_show_error('mdp') ?>
</div>

<input type="submit" name="submit" value="Se connecter" class="btn-valider mt-2">
</form>
</div>
</div>