<!-- ==========================================
         Menu latéral (sidebar)
         ========================================== -->
  <div class="sidebar-wrapper" id="sidebar">
    <a href="<?php echo site_url('compte/accueil'); ?>" class="sidebar-brand">
      <i class="bi bi-asterisk"></i>
      <span>QRiosity</span>
    </a>

    <div class="flex-grow-1 overflow-y-auto">
      <div class="sidebar-menu-section">
        <div class="sidebar-menu-title">Menu</div>
        <ul class="sidebar-menu-list">
          
          <li class="sidebar-menu-item">
              <a href="<?php echo site_url('compte/accueil'); ?>" class="sidebar-menu-link <?= (uri_string() == 'compte/accueil') ? 'active' : '' ?>" title="Accueil">
                <i class="bi bi-house-door"></i>
                <span>Accueil</span>
              </a>
          </li>
          <li class="sidebar-menu-item">
            <a href="<?php echo site_url('compte/afficher_profil'); ?>" class="sidebar-menu-link <?= (uri_string() == 'compte/afficher_profil') ? 'active' : '' ?>" title="Mon profil">
              <i class="bi bi-person-circle"></i>
              <span>Mon profil</span>
            </a>
          </li>
          <!-- Futurs liens de l'administrateur : copier ce bloc et changer l'URL, l'icône et le texte-->

          <li class="sidebar-menu-item">
            <a href="<?php echo site_url('compte/lister'); ?>" class="sidebar-menu-link <?= (uri_string() == 'compte/lister') ? 'active' : '' ?>" title="Comptes/Profils">
              <i class="bi bi-table"></i>
              <span>Comptes/Profils</span>
            </a>
          </li>

          <li class="sidebar-menu-item">
            <a href="<?php echo site_url('compte/deconnecter'); ?>" class="sidebar-menu-link" title="Déconnexion">
              <i class="bi bi-box-arrow-right"></i>
              <span>Déconnexion</span>
            </a>
          </li>
        </ul>
      </div>
    </div>

    <!-- Carte du profil en bas du menu -->
    <div class="sidebar-profile">
      <img src="<?php echo base_url();?>bootstrap2/assets/images/avatar.png" alt="Administrateur" class="sidebar-profile-img">
      <div class="sidebar-profile-info">
        <div class="sidebar-profile-name">Administrateur</div>
        <div class="sidebar-profile-email"><?= esc(session()->get('a_user')) ?></div>
      </div>
    </div>
  </div>


  <!-- ==========================================
         Zone principale (fermée dans bas_admin.php)
         ========================================== -->
  <div class="main-wrapper">

    <!-- Barre du haut -->
    <header class="navbar-custom">
      <div class="navbar-left">
        <!-- Réduire le menu (grands écrans) -->
        <button class="btn-desktop-toggle d-none d-xl-flex align-items-center justify-content-center me-3"
          id="desktop-sidebar-toggle" aria-label="Minimize Sidebar">
          <i class="bi bi-chevron-bar-left"></i>
        </button>
        <!-- Ouvrir le menu (mobile) -->
        <button class="sidebar-toggle-btn me-2" id="sidebar-toggle" aria-label="Toggle Navigation">
          <i class="bi bi-list"></i>
        </button>
      </div>

      <div class="navbar-actions">
        <!-- Plein écran -->
        <button class="navbar-action-btn me-1" aria-label="Toggle Fullscreen" id="btn-fullscreen">
          <i class="bi bi-arrows-fullscreen"></i>
        </button>

        <!-- Menu du profil -->
        <div class="dropdown ms-2">
          <button class="navbar-profile-btn dropdown-toggle" type="button" data-bs-toggle="dropdown"
            aria-expanded="false" id="profile-dropdown">
            <img src="<?php echo base_url();?>bootstrap2/assets/images/avatar.png" alt="Profil" class="navbar-profile-img">
            <span class="navbar-profile-name d-none d-md-inline"><?= esc(session()->get('a_user')) ?></span>
            <i class="bi bi-chevron-down navbar-profile-caret"></i>
          </button>
          <ul class="dropdown-menu dropdown-menu-end dropdown-menu-profile" aria-labelledby="profile-dropdown">
            <li class="dropdown-header">Bienvenue !</li>
            <li><a class="dropdown-item" href="<?php echo site_url('compte/afficher_profil'); ?>"><i class="bi bi-person"></i> Mon profil</a></li>
            <li>
              <hr class="dropdown-divider">
            </li>
            <li><a class="dropdown-item text-danger" href="<?php echo site_url('compte/deconnecter'); ?>"><i class="bi bi-box-arrow-right"></i> Déconnexion</a></li>
          </ul>
        </div>
      </div>
    </header>