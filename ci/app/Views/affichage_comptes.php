<link rel="stylesheet" href="<?php echo base_url();?>bootstrap2/assets/css/comptes_admin.css">

<div class="comptes">
  <div class="comptes-entete">
    <?php if (session()->getFlashdata('message')) : ?>
    <div class="alert alert-success m-3"><?= esc(session()->getFlashdata('message')) ?></div>
    <?php endif; ?>
    <h3 class="comptes-titre"><?php echo $titre; ?></h3>
    <span class="comptes-nombre"><?php echo $nbcomptes->nb; ?> compte(s)</span>
  </div>

  <p><a href="<?php echo site_url('compte/creer'); ?>" class="btn btn-primary"> Ajouter un compte </a></p>

<?php
if (! empty($logins) && is_array($logins))
{
?>
  <table class="table table-hover align-middle">
    <thead>
      <tr>
        <th>Pseudo (e-mail)</th>
        <th>Nom</th>
        <th>Prénom</th>
        <th>Statut</th>
        <th>État</th>
        <th>date de Creation</th>
        <th>Actions</th>
      </tr>
    </thead>
    <tbody>
<?php
    foreach ($logins as $compte)
    {
?>
      <tr>
        <td><?= esc($compte["cpt_pseudo"]) ?></td>
        <td><?= esc($compte["pro_nom"]) ?></td>
        <td><?= esc($compte["pro_prenom"]) ?></td>
        <td><?php
            if ($compte["pro_role"] == 'A') { echo 'Administrateur'; }
            elseif ($compte["pro_role"] == 'O') { echo 'Organisateur'; }
             ?></td>
        <td><?php
            if ($compte["pro_etat"] == 'A') { echo 'Activé'; }
            elseif ($compte["pro_etat"] == 'D') { echo 'Désactivé'; }
             ?>
        </td>
        <td >
            <?= esc($compte["pro_date"]) ?>
        </td>

        <td class="text-muted" style="opacity:.4;">
          
          <td class="compte-actions">
            <i class="bi bi-eye"></i>
            <i class="bi bi-pencil"></i>
            <?php if ($compte["pro_etat"] != null) : ?>
                      <?php echo form_open('/compte/moderer', ['class' => 'd-inline']); ?>
                        <?= csrf_field() ?>
                        <input type="hidden" name="cpt_id" value="<?= esc($compte["cpt_id"]) ?>">
                        <button type="submit" style="background:none;border:0;padding:0;color:inherit;cursor:pointer;"
                                title="<?= ($compte["pro_etat"] == 'A') ? 'Profil activé : cliquer pour le désactiver' : 'Profil désactivé : cliquer pour le réactiver' ?>">
                          <i class="bi <?= ($compte["pro_etat"] == 'A') ? 'bi-toggle-on icone-actif' : 'bi-toggle-off icone-desactive' ?>"></i>
                        </button>
                      </form>
            <?php else : ?>
                      <i class="bi bi-slash-circle"></i>
            <?php endif; ?>
                      <i class="bi bi-trash"></i>
          </td>
        </td>
      </tr>
<?php
    }
?>
    </tbody>
  </table>
<?php
}
else {
    echo '<p class="comptes-vide">Aucun compte/profil pour le moment !</p>';
}
?>
</div>