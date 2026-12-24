<?php
//LY Amadou
//L3 IFA
//Projet Qriosity 
//Annee 2026 

namespace App\Models;
use CodeIgniter\Model;
class Db_model extends Model
{
    protected $db;
    public function __construct()
    {
        $this->db = db_connect(); //charger la base de données
        // ou
        // $this->db = \Config\Database::connect();
    }
//le nombre de compte
    public function get_all_compte($pseudo)
    {
        $requete="SELECT cpt_id, cpt_pseudo, pro_prenom, pro_nom, pro_role, pro_etat,pro_date
          FROM t_compte_cpt
          LEFT JOIN t_profil_pro USING (cpt_id)
          WHERE cpt_pseudo<>".$this->db->escape($pseudo)."
          ORDER BY pro_etat='A' DESC, cpt_pseudo;";
            $resultat = $this->db->query($requete);
            return $resultat->getResultArray();
        return $resultat->getResultArray();
    }
//afficher une actualite
    public function get_actualite($numero)
    {
        $numero = (int) $numero;
        $requete="SELECT * FROM t_actualite_act WHERE act_id=".$numero." ;";
        $resultat = $this->db->query($requete);
        return $resultat->getRow();
    }
//les actualite publiee
    public function get_all_actualite()
    {
        $requete="SELECT act_id, act_intitule, act_description, act_date_publication, cpt_pseudo
        FROM t_actualite_act
        JOIN t_compte_cpt USING (cpt_id)
        WHERE act_etat = 'P'
        ORDER BY act_date_publication DESC
        LIMIT 8;";
        $resultat = $this->db->query($requete);
        return $resultat->getResultArray();
    }
//le nombre de compte
    public function get_nbcomptes()
    {
        $requete="SELECT COUNT(*) as nb FROM t_compte_cpt;";
        $resultat = $this->db->query($requete);
        return $resultat->getRow();
    }
    // Insertion d un compte
    public function set_compte($login, $mot_de_passe)
    {
        $sql="INSERT INTO t_compte_cpt VALUES(NULL,".$this->db->escape($login).",SHA2(CONCAT('Qriosity#',".$this->db->escape($mot_de_passe)."),256));";
        return $this->db->query($sql);
    }

//la configuration de l expo
    public function get_config_expo()
    {
        $requete="SELECT pre_intitule, pre_description, pre_rue, pre_code_postale, pre_ville,pre_tel,
            pre_date_debut, pre_date_fin,
            DATEDIFF(pre_date_debut, CURDATE()) AS vernissage 
            FROM t_presentation_pre;";
        $resultat = $this->db->query($requete);
        return $resultat->getResultArray();
    }
//les commentaires
    public function get_all_commentaire()
    {
        $requete="SELECT tik_id, com_description,com_etat,com_date_ajout,vit_email FROM t_commentaire_com
            JOIN t_ticket_tik USING (tik_id)
            JOIN t_visiteur_vit USING (vit_id)
            WHERE com_etat='A'
            ORDER BY com_date_ajout DESC;";
        $resultat = $this->db->query($requete);
        return $resultat->getResultArray();
    }

    //Ajout d'un commentaire
    public function set_commentaire($matricule, $mdp, $commentaire, $email, $nom, $prenom, $departement)
    {
        // escape() met les valeurs entre guillemets et protège les apostrophes
        $sql="CALL tik_commentaire(".$this->db->escape($matricule).",".$this->db->escape($mdp).",
        ".$this->db->escape($commentaire).",".$this->db->escape($email).",".$this->db->escape($nom).",
        ".$this->db->escape($prenom).",".$this->db->escape($departement).",@resultat);";
        $this->db->query($sql);

        // Récupération du paramètre de sortie de la procédure
        $sql="SELECT @resultat AS resultat;";
        $resultat = $this->db->query($sql);
        return $resultat->getRow();
    }

    //Donne toutrs les oeuvres
        public function get_all_oeuvre()
    {
        $requete = $this->db->query("SELECT ovr_id, ovr_nom, ovr_photo, ovr_type, ovr_presentation,ovr_code,
        GROUP_CONCAT(DISTINCT CONCAT(exp_prenom, ' ', exp_nom) SEPARATOR ', ') AS createurs,
        GROUP_CONCAT(DISTINCT lan_nom ORDER BY lan_nom SEPARATOR ', ') AS langues
        FROM t_oeuvre_ovr
        LEFT JOIN t_expo_oeuvre_exo USING (ovr_id)
        LEFT JOIN t_exposant_exp USING (exp_id)
        LEFT JOIN t_traduction_tra USING (ovr_id)
        LEFT JOIN t_langue_lan USING (lan_id)
        GROUP BY ovr_id, ovr_nom, ovr_photo, ovr_type, ovr_presentation,ovr_code
        ORDER BY ovr_nom;");
        return $requete->getResultArray();
    }
    //Donne les donnees d une oeuvre
        public function get_oeuvre($code)
    {
        $requete = $this->db->query("SELECT ovr_id, ovr_nom, ovr_photo, ovr_type, ovr_presentation, ovr_code,
            exp_id, exp_nom, exp_prenom, exp_code_exposant
        FROM t_oeuvre_ovr
        LEFT JOIN t_expo_oeuvre_exo USING (ovr_id)
        LEFT JOIN t_exposant_exp USING (exp_id)
        WHERE ovr_code = ".$this->db->escape($code).";");
        return $requete->getResultArray();
    }
    //Verification d'un compte
    public function connect_compte($u,$p)
    {
        $sql="SELECT connexion(".$this->db->escape($u).",".$this->db->escape($p).")
        AS resultat;";

        $resultat=$this->db->query($sql);
        $ligne=$resultat->getRow();
        if($ligne->resultat==1)
        {
            return true;
        }
        else
        {
            return false;
        }
    }
    //Donne le role de l'utilisateur 
    public function get_role($pseudo)
    {
        $requete="SELECT pro_role
                  FROM t_compte_cpt
                  JOIN t_profil_pro USING (cpt_id)
                  WHERE cpt_pseudo=".$this->db->escape($pseudo).";";
        $resultat=$this->db->query($requete);
        $ligne=$resultat->getRow();
        return $ligne->pro_role;
    }

    //donnee du Compte/profil
    public function get_profil($pseudo)
    {
        $requete="SELECT cpt_pseudo, pro_prenom, pro_nom, pro_role, pro_etat, pro_date
                  FROM t_compte_cpt
                  LEFT JOIN t_profil_pro USING (cpt_id)
                  WHERE cpt_pseudo=".$this->db->escape($pseudo).";";
        $resultat=$this->db->query($requete);
        return $resultat->getRow();
    }

        public function set_profil($pseudo,$prenom,$nom,$mdp)
    {
        $requete="UPDATE t_profil_pro
                  JOIN t_compte_cpt USING (cpt_id)
                  SET pro_prenom=".$this->db->escape($prenom).",
                      pro_nom=".$this->db->escape($nom).",
                      cpt_mdp=SHA2(CONCAT('Qriosity#',".$this->db->escape($mdp)."),256)
                  WHERE cpt_pseudo=".$this->db->escape($pseudo).";";
        $this->db->query($requete);
    }

    // Tous les tickets avec leur commentaire
    public function get_all_ticket()
    {
        $requete="SELECT *
            FROM v_tickets_visiteurs_commentaires
            ORDER BY tik_date_ajout DESC, tik_id DESC;";
        $resultat = $this->db->query($requete);
        return $resultat->getResultArray();
    }

    // Genere un ticket pour l'organisateur connecte
    public function set_ticket($pseudo)
    {
        $requete="INSERT INTO t_ticket_tik (tik_id, vit_id, cpt_id, tik_mdp, tik_matricule, tik_date_ajout)
                  VALUES (NULL, NULL,
                  (SELECT cpt_id FROM t_compte_cpt WHERE cpt_pseudo=".$this->db->escape($pseudo)."),
                  SUBSTRING(REPLACE(UUID(), '-', ''), 1, 15), '000000', NOW());";
        $this->db->query($requete);
        //Le trigger attribuer_matricule permettra de donner le matricule automatiquement avant l'insertion
        
    }

    // Supprime un ticket (avec son commentaire, et son visiteur si c'était son seul ticket)
    public function delete_ticket($tik_id)
    {
        $requete="CALL supprimer_un_ticket(".(int) $tik_id.");";
        $this->db->query($requete);
    }

        // Active ou désactive le commentaire d'un ticket
    public function modererate_commentaire($tik_id)
    {
        $tik_id = (int) $tik_id;

        $requete="SELECT com_etat FROM t_commentaire_com WHERE tik_id=".$tik_id.";";
        $ligne=$this->db->query($requete)->getRow();

        if ($ligne != null)
        {
            if ($ligne->com_etat == 'A')
            {
                $etat='C';
            }
            else
            {
                $etat='A';
            }
            $requete="UPDATE t_commentaire_com SET com_etat='".$etat."' WHERE tik_id=".$tik_id.";";
            $this->db->query($requete);
        }
    }

    // Active ou désactive le profil d'un compte, renvoie le nouvel état ('A' ou 'D')
    public function moderate_profil($cpt_id)
    {
        $cpt_id = (int) $cpt_id;

        $requete="SELECT pro_etat FROM t_profil_pro WHERE cpt_id=".$cpt_id.";";
        $ligne=$this->db->query($requete)->getRow();

        if ($ligne == null)
        {
            return null; // ce compte n'a pas de profil
        }
        if ($ligne->pro_etat == 'A')
        {
            $etat='D';
        }
        else
        {
            $etat='A';
        }
        $requete="UPDATE t_profil_pro SET pro_etat='".$etat."' WHERE cpt_id=".$cpt_id.";";
        $this->db->query($requete);
        return $etat;
    }


}