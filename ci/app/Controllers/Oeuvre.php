<?php
namespace App\Controllers;
use App\Models\Db_model;
use CodeIgniter\Exceptions\PageNotFoundException;

class Oeuvre extends BaseController
{
    public function afficher()
    {
        $model = model(Db_model::class);
        $data['titre'] = "Galerie des œuvres";
        $data['config'] = $model->get_config_expo();
        $data['oeuvres'] = $model->get_all_oeuvre();

        return view('templates/haut', $data)
            . view('templates/menu_visiteur')
            . view('affichage_galerie')
            . view('templates/bas');
    }

    public function fiche($code='')
    {
        if (trim($code) == '')
        {
            return redirect()->to('oeuvre/afficher');
        }
        $model = model(Db_model::class);
        $data['titre'] = "Fiche de l'œuvre";
        $data['config'] = $model->get_config_expo();
        $data['oeuvre'] = $model->get_oeuvre($code);

        return view('templates/haut', $data)
            . view('templates/menu_visiteur')
            . view('affichage_oeuvre')
            . view('templates/bas');
    }
}
?>