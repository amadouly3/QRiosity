<?php
namespace App\Controllers;
use App\Models\Db_model;
use CodeIgniter\Exceptions\PageNotFoundException;
class Accueil extends BaseController
{
    public function afficher()
    {
        $model = model(Db_model::class);
        $data['titre']="Liste de tous les actualites";
        $data['config'] = $model->get_config_expo();
        $data['actualites'] = $model->get_all_actualite();
        

        return view('templates/haut_accueil',$data)
            . view('templates/menu_visiteur')
            . view('affichage_accueil')
            . view('templates/bas_accueil');
    }
}


?>