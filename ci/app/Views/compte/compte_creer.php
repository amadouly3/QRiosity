<div class="p-4">
<div class="row justify-content-center">
<div class="col-md-8 col-lg-6">
<div class="card shadow-sm">

<div class="card-header">
<h4 class="mb-0"><?php echo $titre; ?></h4>
</div>

<div class="card-body p-4">
<?php if (session()->getFlashdata('error')) : ?>
<div class="alert alert-danger"><?= esc(session()->getFlashdata('error')) ?></div>
<?php endif; ?>

<?php
// Création d’un formulaire qui pointe vers l’URL de base + /compte/creer
echo form_open('/compte/creer'); ?>
<?= csrf_field() ?>

<div class="mb-3">
<label for="pseudo" class="form-label">Pseudo (adresse e-mail) : </label>
<input type="text" name="pseudo" id="pseudo" class="form-control" value="<?= set_value('pseudo') ?>">
<div class="text-danger small"><?= validation_show_error('pseudo') ?></div>
</div>

<div class="mb-4">
<label for="mdp" class="form-label">Mot de passe : </label>
<input type="password" name="mdp" id="mdp" class="form-control">
<div class="text-danger small"><?= validation_show_error('mdp') ?></div>
</div>

<div class="d-flex justify-content-between">
<a href="<?php echo site_url('compte/lister'); ?>" class="btn btn-outline-secondary">Annuler</a>
<input type="submit" name="submit" value="Créer un nouveau compte" class="btn btn-primary">
</div>
</form>
</div>

</div>
</div>
</div>
</div>