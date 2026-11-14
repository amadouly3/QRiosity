<?php
namespace App\Controllers;
use App\Models\Db_model;
use CodeIgniter\Exceptions\PageNotFoundException;
class Livreor extends BaseController
{
    public function afficher()
    {
        $model = model(Db_model::class);
        $data['titre']="Liste de tous les commentaires";
        $data['config'] = $model->get_config_expo();
        $data['livre'] = $model->get_all_commentaire();


        return view('templates/haut',$data)
            . view('templates/menu_visiteur')
            . view('affichage_livreor')
            . view('templates/bas');
    }

    public function ajouter()
    {
        helper('form');
        $model = model(Db_model::class);
 
        // L’utilisateur a validé le formulaire en cliquant sur le bouton
        //if ($this->request->getMethod()=="post") //POUR VERSION < V4.5.0
        if ($this->request->getMethod()=="POST") //POUR VERSION >= V4.5.0
        {
            if (! $this->validate([
                'matricule'   => 'required|max_length[6]',
                'mdp'         => 'required|max_length[15]',
                'commentaire' => 'required|max_length[480]',
                'email'       => 'required|valid_email|max_length[300]',
                'nom'         => 'permit_empty|max_length[60]',
                'prenom'      => 'permit_empty|max_length[60]',
                'departement' => 'permit_empty|max_length[3]',
            ],
            [ // Configuration des messages d’erreurs
                'matricule' => [
                    'required'   => 'Champ obligatoire !',
                    'max_length' => 'Le matricule comporte 6 caractères au maximum !',
                ],
                'mdp' => [
                    'required'   => 'Champ obligatoire !',
                    'max_length' => 'Le mot de passe du ticket comporte 15 caractères au maximum !',
                ],
                'commentaire' => [
                    'required'   => 'Champ obligatoire !',
                    'max_length' => 'Votre commentaire est trop long (480 caractères maximum) !',
                ],
                'email' => [
                    'required'    => 'Champ obligatoire !',
                    'valid_email' => 'Cette adresse e-mail n\'est pas valide !',
                ],
            ]))
            {
                // Un champ obligatoire est-il vide ?
                $erreur = null;
                if (trim((string) $this->request->getVar('matricule')) === ''
                 || trim((string) $this->request->getVar('mdp')) === ''
                 || trim((string) $this->request->getVar('commentaire')) === ''
                 || trim((string) $this->request->getVar('email')) === '')
                {
                    $erreur = 'Veuillez remplir tous les champs';
                }
 
                // La validation du formulaire a échoué, retour au formulaire !
                return view('templates/haut', ['titre' => 'Ajouter un commentaire'])
                . view('templates/menu_visiteur')
                . view('commentaire_creer', ['erreur' => $erreur])
                . view('templates/bas');
            }
            // La validation du formulaire a réussi, traitement du formulaire
            $matricule=$this->request->getVar('matricule');
            $mdp=$this->request->getVar('mdp');
            $commentaire=$this->request->getVar('commentaire');
            $email=$this->request->getVar('email');
            $nom=(string) $this->request->getVar('nom');
            $prenom=(string) $this->request->getVar('prenom');
            $departement=(string) $this->request->getVar('departement');
 
            // Appel de la procédure : 0 = ajouté, 1 = matricule/mot de passe erroné(s),
            // 2 = délai des 3 heures dépassé, 3 = ce ticket a déjà un commentaire
            $resultat=$model->set_commentaire($matricule, $mdp, $commentaire, $email, $nom, $prenom, $departement);
 
            if ($resultat->resultat == 0)
            {
                return view('templates/haut', ['titre' => 'Merci !'])
                . view('templates/menu_visiteur')
                . view('commentaire_succes')
                . view('templates/bas');
            }
 
            if ($resultat->resultat == 2)
            {
                // Délai dépassé : message, puis retour sur la page du livre d'or
                return redirect()->to('livreor/afficher')->with('error', 'Délai des 3 heures de visite dépassé');
            }
 
            // Matricule/mot de passe erroné(s) (1) ou ticket déjà utilisé (3) : retour au formulaire
            if ($resultat->resultat == 3)
            {
                $erreur = 'Un commentaire a déjà été laissé avec ce ticket !';
            }
            else
            {
                $erreur = 'matricule/mot de passe erroné(s) ou inexistants !';
            }
 
            return view('templates/haut', ['titre' => 'Ajouter un commentaire'])
            . view('templates/menu_visiteur')
            . view('commentaire_creer', ['erreur' => $erreur])
            . view('templates/bas');
        }
        // L’utilisateur veut afficher le formulaire pour ajouter un commentaire
        return view('templates/haut', ['titre' => 'Ajouter un commentaire'])
        . view('templates/menu_visiteur')
        . view('commentaire_creer')
        . view('templates/bas');
    }

}


?>