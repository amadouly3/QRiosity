<link rel="stylesheet" href="<?php echo base_url();?>bootstrap2/assets/css/comptes_admin.css">

<div class="p-4">
<div class="row justify-content-center">
<div class="col-md-8 col-lg-5">
<div class="card shadow-sm">

<div class="card-header">
<h4 class="mb-0"><?php echo $titre; ?></h4>
</div>

<div class="card-body p-4">
<?php echo form_open('/ticket/generer'); ?>
<?= csrf_field() ?>

<div class="mb-4">
<label for="nombre" class="form-label">Nombre de tickets (10 maximum) : </label>
<select name="nombre" id="nombre" class="form-select">
<?php for ($i = 1; $i <= 10; $i++) : ?>
<option value="<?= $i ?>" <?= set_select('nombre', (string) $i) ?>><?= $i ?></option>
<?php endfor; ?>
</select>
<div class="text-danger small"><?= validation_show_error('nombre') ?></div>
</div>

<div class="d-flex justify-content-between">
<a href="<?php echo site_url('ticket/lister'); ?>" class="btn btn-outline-secondary">Annuler</a>
<button type="submit" class="btn-compte border-0">Générer</button>
</div>
</form>
</div>

</div>
</div>
</div>
</div>