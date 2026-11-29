<?php
namespace App\Controllers;
use App\Models\Db_model;
use CodeIgniter\Exceptions\PageNotFoundException;

class Compte extends BaseController
{
    public function __construct()
    {
        helper('form');
        $this->model = model(Db_model::class);
    }

    public function creer()
    {    
        // L’utilisateur a validé le formulaire en cliquant sur le bouton
        //if ($this->request->getMethod()=="post") //POUR VERSION < V4.5.0
        if ($this->request->getMethod()=="POST") //POUR VERSION >= V4.5.0
        {
            if (! $this->validate([
            'pseudo' => 'required|max_length[100]|min_length[2]|valid_email|is_unique[t_compte_cpt.cpt_pseudo]',
            'mdp' => 'required|max_length[255]|min_length[8]',
            ],
            [ // Configuration des messages d’erreurs
                'pseudo' => [
                'required' => 'Veuillez entrer un pseudo pour le compte !',
                'valid_email' => 'Le pseudo doit être une adresse e-mail valide !',
                'is_unique' => 'Ce pseudo est déjà utilisé !',
                ],
                'mdp' => [
                'required' => 'Veuillez entrer un mot de passe !',
                'min_length' => 'Le mot de passe saisi est trop court !',
                ],   
            ]
            ))
            {
                // La validation du formulaire a échoué, retour au formulaire !
                return view('templates/haut_admin', ['titre' => 'Créer un compte'])
                . view('templates/menu_admin')
                . view('compte/compte_creer')
                . view('templates/bas_admin');
            }
            // La validation du formulaire a réussi, traitement du formulaire
            $pseudo=$this->request->getVar('pseudo');
            $mdp=$this->request->getVar('mdp');

            $this->model->set_compte($pseudo, $mdp);

            $data['le_compte']=$pseudo;
            $data['le_message']="Nouveau nombre de comptes : ";
            $data['le_total']=$this->model->get_nbcomptes();

            return view('templates/haut_admin', $data)
            . view('templates/menu_admin')
            . view('connexion/compte_accueil')
            . view('templates/bas_admin');          
        }
        // L’utilisateur veut afficher le formulaire pour créer un compte
            return view('templates/haut_admin', ['titre' => 'Créer un compte'])
            . view('templates/menu_admin')
            . view('compte/compte_creer')
            . view('templates/bas_admin');
    }


    public function lister()
    {
        $session=session();
        if (! $session->has('a_user') || $session->get('role')!='A')
        {
            return redirect()->to('compte/deconnecter');
        }
        $data['nbcomptes']=$this->model->get_nbcomptes();
        $data['titre']="Listes de tous les comptes";
        $data['config'] = $this->model->get_config_expo();
        $data['logins'] = $this->model->get_all_compte($session->get('a_user'));


        return view('templates/haut_admin', $data)
        . view('templates/menu_admin')
        . view('affichage_comptes')
        . view('templates/bas_admin');
    }

    public function connecter()
    {
        //$model = model(Db_model::class); // A compléter ou commenter...
        // L’utilisateur a validé le formulaire en cliquant sur le bouton
        if ($this->request->getMethod()=="POST")
        {
            if (! $this->validate([
            'pseudo' => 'required',
            'mdp' => 'required'
            ],
            [ // Configuration des messages d’erreurs
                'pseudo' => [
                'required' => 'Veuillez entrer un pseudo pour le compte !',
                ],
                'mdp' => [
                'required' => 'Veuillez entrer un mot de passe !',
                ],   
            ]  
            ))
            { // La validation du formulaire a échoué, retour au formulaire !
                return view('templates/haut', ['titre' => 'Se connecter'])
                . view('templates/menu_visiteur')
                . view('connexion/compte_connecter', ['erreur' => 'Veuillez remplir tous les champs'])
                . view('templates/bas');
            }
            // La validation du formulaire a réussi, traitement du formulaire
            $username=$this->request->getVar('pseudo');
            $password=$this->request->getVar('mdp');
            
            if ($this->model->connect_compte($username,$password)==true)
            {
                $session=session();
                $session->set('a_user',$username);
                $role=$this->model->get_role($username);
                $session->set('role',$role);
                if ($role=='A')
                {
                    $menu='templates/menu_admin';
                }
                else
                {
                    $menu='templates/menu_organisateur';
                }
                return view('templates/haut_admin')
                . view($menu)
                . view('connexion/compte_accueil')
                . view('templates/bas_admin');
            }
            else
            {   return view('templates/haut', ['titre' => 'Se connecter'])
                . view('templates/menu_visiteur')
                . view('connexion/compte_connecter', ['erreur' => 'Pseudo ou mot de passe incorrect'])
                . view('templates/bas');
            }
        }
        // L’utilisateur veut afficher le formulaire pour se connecter
        return view('templates/haut', ['titre' => 'Se connecter'])
        . view('templates/menu_visiteur')
        . view('connexion/compte_connecter') 
        . view('templates/bas');
    }

    public function accueil()
    {
        $session=session();
        if (! $session->has('a_user'))
        {

            return redirect()->to('compte/deconnecter');
        }
        if ($session->get('role')=='A')
        {
            $menu='templates/menu_admin';
        }
        else
        {
            $menu='templates/menu_organisateur';
        }
        return view('templates/haut_admin')
        . view($menu)
        . view('connexion/compte_accueil')
        . view('templates/bas_admin');
    }

    public function afficher_profil()
    {
        $session=session();
        if ($session->has('a_user'))
        {
            if ($session->get('role')=='A')
                {
                    $menu='templates/menu_admin';
                }
                else
                {
                    $menu='templates/menu_organisateur';
                }
                
                $data['le_message']="Affichage des données du profil ici !!!";
                $data['profil']=$this->model->get_profil($session->get('a_user'));
                return view('templates/haut_admin',$data)
                . view($menu)
                . view('connexion/compte_profil')
                . view('templates/bas_admin');
        }
        else
        {
            return redirect()->to('compte/deconnecter');
        }
    }

    public function modifier_profil()
    {
        $session=session();
        if (! $session->has('a_user'))
        {
            return redirect()->to('compte/deconnecter');
        }
        if ($session->get('role')=='A')
        {
            $menu='templates/menu_admin';
        }
        else
        {
            $menu='templates/menu_organisateur';
        }
        $pseudo=$session->get('a_user');

        if ($this->request->getMethod()=="POST")
        {
            if ($this->validate([
            'prenom' => 'required',
            'nom' => 'required',
            'mdp' => 'required',
            'mdp2' => 'required|matches[mdp]'
            ],
            [
                'prenom' => ['required' => 'Champs de saisie vides !'],
                'nom' => ['required' => 'Champs de saisie vides !'],
                'mdp' => ['required' => 'Champs de saisie vides !'],
                'mdp2' => [
                    'required' => 'Champs de saisie vides !',
                    'matches' => 'Confirmation du mot de passe erronée, veuillez réessayer !',
                ],
            ]
            ))
            {
                // Validation réussie : on enregistre puis retour au profil
                $this->model->set_profil($pseudo,
                    $this->request->getVar('prenom'),
                    $this->request->getVar('nom'),
                    $this->request->getVar('mdp'));
                return redirect()->to('compte/afficher_profil');
            }
        }
        // Premier affichage, ou validation échouée : on réaffiche le formulaire
        $data['profil']=$this->model->get_profil($pseudo);
        return view('templates/haut_admin',$data)
        . view($menu)
        . view('connexion/compte_modifier')
        . view('templates/bas_admin');
    }

    public function moderer()
    {
        $session=session();
        if (! $session->has('a_user') || $session->get('role')!='A')
        {
            return redirect()->to('compte/deconnecter');
        }
        if ($this->request->getMethod()=="POST")
        {
            $cpt_id=(int) $this->request->getVar('cpt_id');
            if ($cpt_id == 1) {
                return redirect()->to('compte/lister')->with('message', 'Le compte de l\'administrateur principal est protégé !');
            }
            if ($cpt_id > 0)
            {
                $etat=$this->model->moderate_profil($cpt_id);
                if ($etat == 'A')
                {
                    return redirect()->to('compte/lister')->with('message', 'Profil activé !');
                }
                if ($etat == 'D')
                {
                    return redirect()->to('compte/lister')->with('message', 'Profil désactivé !');
                }
                return redirect()->to('compte/lister')->with('message', 'Ce compte n\'a pas de profil !');
            }
        }
        return redirect()->to('compte/lister');
    }


    public function deconnecter()
        {
            $session=session();
            $session->destroy();
            return view('templates/haut', ['titre' => 'Se connecter'])
            . view('templates/menu_visiteur')
            . view('connexion/compte_connecter')
            . view('templates/bas');
        }
}

        
    