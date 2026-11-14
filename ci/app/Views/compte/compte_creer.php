<link rel="stylesheet" href="<?php echo base_url();?>bootstrap/css/comptes_creer.css">

<div class="form-carte">
<div class="form-entete">
<h2><?php echo $titre; ?></h2>
</div>

<div class="form-corps">
<div class="form-erreur"><?= session()->getFlashdata('error') ?></div>

<?php
// Création d’un formulaire qui pointe vers l’URL de base + /compte/creer
echo form_open_multipart('/compte/creer'); ?>
<?= csrf_field() ?>

<div class="mb-3">
<label for="pseudo" class="form-label">Pseudo : </label>
<input type="input" name="pseudo" id="pseudo" class="form-control">
<?= validation_show_error('pseudo') ?>
</div>

<div class="mb-3">
<label for="mdp" class="form-label">Mot de passe : </label>
<input type="password" name="mdp" id="mdp" class="form-control">
<?= validation_show_error('mdp') ?>
</div>

<div class="mb-4">
<label for="fichier" class="form-label">Image pour le profil : </label>
<input type="file" name="fichier" id="fichier" class="form-control">
<?= validation_show_error('fichier') ?>
</div>

<input type="submit" name="submit" value="Créer un nouveau compte" class="btn-valider">
</form>
</div>
</div>