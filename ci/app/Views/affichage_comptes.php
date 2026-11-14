<link rel="stylesheet" href="<?php echo base_url();?>bootstrap/css/comptes.css">

<div class="comptes">
  <div class="comptes-entete">
    <h3 class="comptes-titre"><?php echo $titre; ?></h3>
    <span class="comptes-nombre"><?php echo $nbcomptes->nb; ?> compte(s)</span>
  </div>

<?php
if (! empty($logins) && is_array($logins))
{
?>
  <ul class="comptes-liste">
<?php
    foreach ($logins as $pseudos)
    {
?>
    <li class="compte">
      <span class="compte-avatar"><?php echo strtoupper(substr($pseudos["cpt_pseudo"], 0, 1)); ?></span>
      <span class="compte-pseudo"><?php echo $pseudos["cpt_pseudo"]; ?></span>
    </li>
<?php
    }
?>
  </ul>
<?php
}
else {
    echo '<p class="comptes-vide">Aucun compte pour le moment</p>';
}
?>
</div>