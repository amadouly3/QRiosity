<link rel="stylesheet" href="<?php echo base_url();?>bootstrap2/assets/css/comptes_admin.css">

<div class="comptes">
  <div class="comptes-entete">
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
          <i class="bi bi-eye me-2"></i>
          <i class="bi bi-pencil me-2"></i>
          <i class="bi bi-slash-circle me-2"></i>
          <i class="bi bi-trash"></i>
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