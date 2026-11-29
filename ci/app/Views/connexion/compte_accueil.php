<link rel="stylesheet" href="<?php echo base_url();?>bootstrap2/assets/css/comptes_admin.css">

<?php
$session=session();
$pseudo=$session->get('a_user');
$role=$session->get('role');
if (date('H') < 18)
{
    $salut='Bonjour';
}
else
{
    $salut='Bonsoir';
}
?>

<div class="accueil-admin">
  <div class="accueil-carte">

    <div class="accueil-avatar"><?= esc(strtoupper(substr($pseudo, 0, 1))) ?></div>

    <h1 class="accueil-salut"><?= $salut ?> et bienvenue !</h1>
    <p class="accueil-pseudo"><?= esc($pseudo) ?></p>

<?php if ($role == 'A') : ?>
    <span class="etiquette etiquette-admin accueil-role">Administrateur</span>
    <p class="accueil-texte">Gérez les comptes et les profils depuis le menu à gauche.</p>
<?php else : ?>
    <span class="etiquette etiquette-orga accueil-role">Organisateur</span>
    <p class="accueil-texte">Générez et suivez les tickets des visiteurs depuis le menu à gauche.</p>
<?php endif; ?>

    <p class="accueil-date">Connecté le <?= date('d/m/Y') ?> à <?= date('H:i') ?></p>

  </div>
</div>