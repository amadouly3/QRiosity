<?php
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
    public function get_all_compte()
    {
        $resultat = $this->db->query("SELECT cpt_pseudo FROM t_compte_cpt;");
        return $resultat->getResultArray();
    }
//afficher une actualite
    public function get_actualite($numero)
    {
        $requete="SELECT * FROM t_actualite_act WHERE act_id=".$numero.";";
        $resultat = $this->db->query($requete);
        return $resultat->getRow();
    }
//les actualite publiee
    public function get_all_actualite()
    {
        $requete="SELECT * FROM t_actualite_act WHERE act_etat='P';";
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
    public function set_compte($login, $mot_de_passe, $nom_fichier)
    {
        $sql="INSERT INTO t_compte_cpt VALUES(NULL,'".$login."','".$mot_de_passe."','".$nom_fichier."');";
        return $this->db->query($sql);
    }

//la configuration de l expo
    public function get_config_expo()
    {
        $requete="SELECT pre_intitule, pre_description, pre_rue, pre_code_postale, pre_ville,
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


}