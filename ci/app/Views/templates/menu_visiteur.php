<!-- Navigation (partie publique)-->
<nav class="navbar navbar-expand-lg navbar-light fixed-top py-3" id="mainNav">
    <div class="container px-4 px-lg-5">
        <a class="navbar-brand" href="<?php echo site_url('/');?>">QRiosity</a>
        <button class="navbar-toggler navbar-toggler-right" type="button" data-bs-toggle="collapse" data-bs-target="#navbarResponsive" aria-controls="navbarResponsive" aria-expanded="false" aria-label="Toggle navigation"><span class="navbar-toggler-icon"></span></button>
        <div class="collapse navbar-collapse" id="navbarResponsive">
            <ul class="navbar-nav ms-auto my-2 my-lg-0">
                <li class="nav-item"><a class="nav-link" href="<?php echo site_url('/');?>">Accueil</a></li>
                <li class="nav-item"><a class="nav-link" href="<?php echo site_url('statique');?>">Page statique</a></li>
                <li class="nav-item"><a class="nav-link" href="<?php echo site_url('livreor/afficher');?>">Livre d'Or</a></li>
                <li class="nav-item"><a class="nav-link" href="<?php echo site_url('compte/lister');?>">Comptes</a></li>
                <li class="nav-item"><a class="nav-link" href="<?php echo site_url('compte/creer');?>">Creer votre Compte</a></li>
                <li class="nav-item"><a class="nav-link" href="<?php echo site_url('oeuvre/afficher'); ?>">Galerie</a></li>

            </ul>
        </div>
    </div>
</nav>
