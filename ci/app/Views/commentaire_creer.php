<link rel="stylesheet" href="<?php echo base_url();?>bootstrap/css/comptes_creer.css">

<div class="form-page">
<div class="form-carte" style="max-width: 820px;">
<h2 class="form-titre"><?php echo $titre; ?></h2>

<?php if (! empty($erreur)) : ?>
<div class="alert alert-danger text-center"><?= esc($erreur) ?></div>
<?php endif; ?>

<?php
// Création d’un formulaire qui pointe vers l’URL de base + /livreor/ajouter
echo form_open('/livreor/ajouter'); ?>
<?= csrf_field() ?>

<div class="row">
<div class="col-md-6 mb-3">
<label for="matricule" class="form-label">Matricule du ticket : </label>
<input type="text" name="matricule" id="matricule" class="form-control" maxlength="6" value="<?= set_value('matricule') ?>">
<?= validation_show_error('matricule') ?>
</div>
<div class="col-md-6 mb-3">
<label for="mdp" class="form-label">Mot de passe du ticket : </label>
<input type="password" name="mdp" id="mdp" class="form-control" maxlength="15">
<?= validation_show_error('mdp') ?>
</div>
</div>

<div class="mb-3">
<label for="email" class="form-label">Adresse e-mail : </label>
<input type="email" name="email" id="email" class="form-control" value="<?= set_value('email') ?>">
<?= validation_show_error('email') ?>
</div>

<div class="mb-3">
<label for="commentaire" class="form-label">Votre commentaire : </label>
<textarea name="commentaire" id="commentaire" class="form-control" rows="5"><?= set_value('commentaire') ?></textarea>
<?= validation_show_error('commentaire') ?>
</div>

<p class="text-muted small mb-2">Facultatif :</p>
<div class="row">
<div class="col-md-5 mb-3">
<label for="nom" class="form-label">Nom : </label>
<input type="text" name="nom" id="nom" class="form-control" value="<?= set_value('nom') ?>">
<?= validation_show_error('nom') ?>
</div>
<div class="col-md-5 mb-3">
<label for="prenom" class="form-label">Prénom : </label>
<input type="text" name="prenom" id="prenom" class="form-control" value="<?= set_value('prenom') ?>">
<?= validation_show_error('prenom') ?>
</div>
<div class="col-md-2 mb-3">
<label for="departement" class="form-label">Dép. : </label>
<input type="text" name="departement" id="departement" class="form-control" maxlength="3" value="<?= set_value('departement') ?>">
<?= validation_show_error('departement') ?>
</div>
</div>

<input type="submit" name="submit" value="Ajouter mon commentaire" class="btn-valider mt-2">
</form>

<p class="text-center mt-3 mb-0"><a href="<?php echo site_url('livreor/afficher'); ?>">Retour au livre d'or</a></p>
</div>
</div>