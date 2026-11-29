<link rel="stylesheet" href="<?php echo base_url();?>bootstrap2/assets/css/comptes_admin.css">
<div class="comptes">
<div class="comptes-carte">

  <div class="comptes-entete">
    <h3 class="comptes-titre"><?php echo $titre; ?></h3>
    <span class="comptes-nombre"><?php echo count($tickets); ?> ticket(s)</span>
  </div>

<?php if (session()->getFlashdata('message')) : ?>
  <div class="alert alert-success m-3"><?= esc(session()->getFlashdata('message')) ?></div>
<?php endif; ?>

  <div class="comptes-barre">
    <a href="<?php echo site_url('ticket/generer'); ?>" class="btn-compte">Générer des tickets</a>
  </div>

<?php
if (! empty($tickets) && is_array($tickets))
{
?>
  <div class="table-responsive">
  <table class="comptes-table table">
    <thead>
      <tr>
        <th>Début de visite</th>
        <th>Matricule</th>
        <th>Mot de passe</th>
        <th>Visiteur</th>
        <th>Commentaire</th>
        <th>Etat</th>
        <th>Actions</th>
      </tr>
    </thead>
    <tbody>
<?php
    foreach ($tickets as $ticket)
    {
?>
      <tr>
        <td><?= esc(date('d/m/Y H:i', strtotime($ticket["tik_date_ajout"]))) ?></td>
        <td><code><?= esc($ticket["tik_matricule"]) ?></code></td>
        <td><code><?= esc($ticket["tik_mdp"]) ?></code></td>
          <td><?php
            if ($ticket["vit_email"] == null) { echo '—'; }
            else {
                if ($ticket["vit_prenom"] != null) { echo '<div><small>Prénom : ' . esc($ticket["vit_prenom"]) . '</small></div>'; }
                if ($ticket["vit_nom"] != null) { echo '<div><small>Nom : ' . esc($ticket["vit_nom"]) . '</small></div>'; }
                if ($ticket["vit_departement"] != null) { echo '<div><small>Département : ' . esc($ticket["vit_departement"]) . '</small></div>'; }
                echo '<div><small>E-mail : ' . esc($ticket["vit_email"]) . '</small></div>';
            } ?></td>
        <td><?php
            if ($ticket["com_description"] != null) { echo esc($ticket["com_description"]); }
            else { echo '—'; } ?></td>
            <td><?php
            if ($ticket["com_etat"] == 'A') { echo '<span class="etiquette etiquette-actif">Activé</span>'; }
            elseif ($ticket["com_etat"] == 'C') { echo '<span class="etiquette etiquette-desactive">Désactivé</span>'; }
             ?></td>
        <td class="compte-actions">
          <?php if ($ticket["com_description"] != null) : ?>
          <?php echo form_open('/ticket/moderer', ['class' => 'd-inline']); ?>
            <?= csrf_field() ?>
            <input type="hidden" name="tik_id" value="<?= esc($ticket["tik_id"]) ?>">
            <button type="submit" style="background:none;border:0;padding:0;color:inherit;cursor:pointer;"
                    title="<?= ($ticket["com_etat"] == 'A') ? 'Commentaire actif : cliquer pour le désactiver' : 'Commentaire désactivé : cliquer pour le réactiver' ?>">
              <i class="bi <?= ($ticket["com_etat"] == 'A') ? 'bi-eye icone-actif' : 'bi-eye-slash icone-desactive' ?>"></i>
            </button>
          </form>
            <?php endif; ?>
          <?php echo form_open('/ticket/supprimer', ['class' => 'd-inline']); ?>
            <?= csrf_field() ?>
            <input type="hidden" name="tik_id" value="<?= esc($ticket["tik_id"]) ?>">
            <button type="submit" style="background:none;border:0;padding:0;color:inherit;cursor:pointer;"
                    title="Supprimer le ticket"
                    onclick="return confirm('Supprimer ce ticket ?');"><i class="bi bi-trash"></i></button>
          </form>
        </td>
      </tr>
<?php
    }
?>
    </tbody>
  </table>
  </div>
<?php
}
else {
    echo '<p class="comptes-vide">Aucun ticket visiteur</p>';
}
?>

</div>
</div>