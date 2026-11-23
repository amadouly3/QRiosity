
<?php
$session=session();
echo $le_message;
echo $session->get('a_user');
?>

<?php if ($profil != null) : ?>
<p><strong>Prénom :</strong> <?= esc($profil->pro_prenom) ?></p>
<p><strong>Nom :</strong> <?= esc($profil->pro_nom) ?></p>
<p><strong>Rôle :</strong> <?= ($profil->pro_role == 'A') ? 'Administrateur' : 'Organisateur' ?></p>
<p><strong>Compte créé le :</strong> <?= esc($profil->pro_date) ?></p>
<p><a href="<?php echo site_url('compte/modifier_profil'); ?>" class="btn-valider d-block text-center text-decoration-none mt-3">Modifier</a></p>
<?php endif; ?>

<a href="<?php echo site_url('compte/deconnecter'); ?>" class="btn-valider d-block text-center text-decoration-none mt-3">Se déconnecter</a>