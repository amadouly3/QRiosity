<?php
namespace App\Controllers;
use App\Models\Db_model;

class Ticket extends BaseController
{
    public function __construct()
    {
        helper('form');
        $this->model = model(Db_model::class);
    }

    public function lister()
    {
        $session=session();
        if (! $session->has('a_user') || $session->get('role')!='O')
        {
            return redirect()->to('compte/deconnecter');
        }
        $data['titre']="Tickets des visiteurs";
        $data['tickets']=$this->model->get_all_ticket();
        return view('templates/haut_admin',$data)
        . view('templates/menu_organisateur')
        . view('ticket/ticket_lister')
        . view('templates/bas_admin');
    }

    public function generer()
    {
        $session=session();
        if (! $session->has('a_user') || $session->get('role')!='O')
        {
            return redirect()->to('compte/deconnecter');
        }
        if ($this->request->getMethod()=="POST")
        {
            if ($this->validate([
            'nombre' => 'required|integer|greater_than[0]|less_than[11]'
            ],
            [
                'nombre' => [
                    'required' => 'Veuillez choisir un nombre de tickets !',
                    'integer' => 'Veuillez choisir un nombre de tickets !',
                    'greater_than' => 'Il faut générer au moins 1 ticket !',
                    'less_than' => 'Maximum 10 tickets à la fois !',
                ],
            ]
            ))
            {
                $nombre=(int) $this->request->getVar('nombre');
                for ($i=0; $i<$nombre; $i++)
                {
                    $this->model->set_ticket($session->get('a_user'));
                }
                return redirect()->to('ticket/lister')->with('message', $nombre.' ticket(s) généré(s) !');
            }
        }
        $data['titre']="Générer des tickets";
        return view('templates/haut_admin',$data)
        . view('templates/menu_organisateur')
        . view('ticket/ticket_generer')
        . view('templates/bas_admin');
    }

    public function supprimer()
    {
        $session=session();
        if (! $session->has('a_user') || $session->get('role')!='O')
        {
            return redirect()->to('compte/deconnecter');
        }
        if ($this->request->getMethod()=="POST")
        {
            $tik_id=(int) $this->request->getVar('tik_id');
            if ($tik_id > 0)
            {
                $this->model->delete_ticket($tik_id);
                return redirect()->to('ticket/lister')->with('message', 'Ticket supprimé !');
            }
        }
        return redirect()->to('ticket/lister');
    }

    public function moderer()
    {
        $session=session();
        if (! $session->has('a_user') || $session->get('role')!='O')
        {
            return redirect()->to('compte/deconnecter');
        }
        if ($this->request->getMethod()=="POST")
        {
            $tik_id=(int) $this->request->getVar('tik_id');
            if ($tik_id > 0)
            {
                $this->model->modererate_commentaire($tik_id);
                return redirect()->to('ticket/lister')->with('message', 'État du commentaire modifié !');
            }
        }
        return redirect()->to('ticket/lister');
    }
}