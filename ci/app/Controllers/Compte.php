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
            'fichier' => [
                'label' => 'Fichier image',
                'rules' => [
                'uploaded[fichier]',
                'is_image[fichier]',
                'mime_in[fichier,image/jpg,image/jpeg,image/gif,image/png,image/webp]',
                'max_size[fichier,100]',
                'max_dims[fichier,1024,768]',
                ]]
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
                                'fichier' => [
                    'uploaded' => 'Veuillez choisir une image pour le profil !',
                    'is_image' => 'Le fichier choisi n\'est pas une image !',
                    'mime_in' => 'Formats acceptés : jpg, jpeg, gif, png, webp !',
                    'max_size' => 'L\'image est trop lourde (100 Ko maximum) !',
                    'max_dims' => 'L\'image doit faire 1024 x 768 pixels au maximum !',
                ],

                
            ]
            ))
            {
                // La validation du formulaire a échoué, retour au formulaire !
                return view('templates/haut', ['titre' => 'Créer un compte'])
                . view('templates/menu_visiteur')
                . view('compte/compte_creer')
                . view('templates/bas');
            }
            // La validation du formulaire a réussi, traitement du formulaire
            $pseudo=$this->request->getVar('pseudo');
            $mdp=$this->request->getVar('mdp');
            $fichier=$this->request->getFile('fichier');

            if(!empty($fichier)){
                // Récupération du nom du fichier téléversé
                $nom_fichier=$fichier->getName();

                // Dépôt du fichier dans le répertoire ci/public/images
                if($fichier->move("images",$nom_fichier)){
                    // + Mettre ici l’appel de la fonction membre du Db_model
                    $this->model->set_compte($pseudo, $mdp, $nom_fichier);

                    // + L’affichage de la page indiquant l’ajout du compte !
                        $data['le_compte']=$pseudo;
                        $data['le_message']="Nouveau nombre de comptes : ";

                        //Appel de la fonction créée dans le précédent tutoriel :
                        $data['le_total']=$this->model->get_nbcomptes();
    
                        return view('templates/haut', $data)
                        . view('templates/menu_visiteur')
                        . view('compte/compte_succes')
                        . view('templates/bas');


                }
            }          
        }
        // L’utilisateur veut afficher le formulaire pour créer un compte
            return view('templates/haut', ['titre' => 'Créer un compte'])
            . view('templates/menu_visiteur')
            . view('compte/compte_creer')
            . view('templates/bas');
    }


    public function lister()
    {
        $model = model(Db_model::class);
        $data['nbcomptes']=$model->get_nbcomptes();
        $data['titre']="Liste de tous les comptes";
        $data['config'] = $model->get_config_expo();
        $data['logins'] = $model->get_all_compte();


        return view('templates/haut', $data)
        . view('templates/menu_visiteur')
        . view('affichage_comptes')
        . view('templates/bas');
    }
    
}