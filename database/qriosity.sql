-- QRiosity — structure complète + données de démonstration
-- Comptes de démo : voir README (mots de passe hachés SHA2('Qriosity#' + mdp, 256))
-- Données anonymisées : noms fictifs, e-mails en @example.com

-- phpMyAdmin SQL Dump
-- version 5.2.2deb1+deb13u1
-- https://www.phpmyadmin.net/
--
-- Généré le : lun. 30 nov. 2026 à 20:58
-- Version du serveur : 11.8.6-MariaDB-0+deb13u1 from Debian-log
-- Version de PHP : 8.4.27

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de données : QRiosity (données de démonstration anonymisées)
--

DELIMITER $$
--
-- Procédures
--
CREATE PROCEDURE `supprimer_un_ticket` (IN `p_tik_id` INT)   BEGIN
    DELETE FROM t_commentaire_com WHERE tik_id = p_tik_id;
    DELETE FROM t_ticket_tik WHERE tik_id = p_tik_id;
END$$

CREATE PROCEDURE `tik_commentaire` (IN `p_matricule` CHAR(6), IN `p_mdp` CHAR(15), IN `p_commentaire` VARCHAR(500), IN `p_email` VARCHAR(300), IN `p_nom` VARCHAR(60), IN `p_prenom` VARCHAR(60), IN `p_departement` VARCHAR(3), OUT `p_resultat` INT)   BEGIN
    DECLARE v_tik INT DEFAULT NULL;
    DECLARE v_date DATETIME DEFAULT NULL;
    DECLARE v_vit INT DEFAULT NULL;

    -- Résultat : 0 = commentaire ajouté, 1 = matricule/mot de passe erroné(s) ou inexistants,
    --            2 = délai des 3 heures dépassé, 3 = un commentaire existe déjà pour ce ticket
    SET p_resultat = 1;

    -- Le couple matricule / mot de passe existe-t-il ?
    SELECT tik_id, tik_date_ajout INTO v_tik, v_date
    FROM t_ticket_tik
    WHERE tik_matricule = p_matricule
      AND tik_mdp = p_mdp
    LIMIT 1;

    IF v_tik IS NULL THEN
        SET p_resultat = 1;
    ELSEIF v_date < NOW() - INTERVAL 3 HOUR THEN
        SET p_resultat = 2;
    ELSEIF EXISTS (SELECT 1 FROM t_commentaire_com WHERE tik_id = v_tik) THEN
        SET p_resultat = 3;
    ELSE
        -- Visiteur : on reprend la ligne qui a cette adresse e-mail, sinon on la crée
        SELECT vit_id INTO v_vit FROM t_visiteur_vit WHERE vit_email = p_email LIMIT 1;

        IF v_vit IS NULL THEN
            INSERT INTO t_visiteur_vit (vit_id, vit_nom, vit_prenom, vit_departement, vit_email)
            VALUES (NULL, NULLIF(p_nom, ''), NULLIF(p_prenom, ''), NULLIF(p_departement, ''), p_email);
            SET v_vit = LAST_INSERT_ID();
        END IF;

        -- Ajoute le commentaire associé au ticket (affiché tout de suite : pas de modération)
        INSERT INTO t_commentaire_com (tik_id, com_description, com_etat, com_date_ajout)
        VALUES (v_tik, p_commentaire, 'A', NOW());

        -- Raccroche le ticket à la bonne ligne de la table des visiteurs
        UPDATE t_ticket_tik SET vit_id = v_vit WHERE tik_id = v_tik;

        SET p_resultat = 0;
    END IF;
END$$

--
-- Fonctions
--
CREATE FUNCTION `connexion` (`p_pseudo` VARCHAR(100), `p_mdp` VARCHAR(100)) RETURNS INT(11) READS SQL DATA BEGIN
    DECLARE v_id INT DEFAULT NULL;

    SELECT cpt_id INTO v_id
    FROM t_compte_cpt
    JOIN t_profil_pro USING (cpt_id)
    WHERE cpt_pseudo = p_pseudo
      AND cpt_mdp = SHA2(CONCAT('Qriosity#', p_mdp), 256)
      AND pro_etat = 'A'
    LIMIT 1;

    IF v_id IS NULL THEN
        RETURN -1;
    END IF;

    RETURN 1;
END$$

CREATE FUNCTION `donner_nb_tickets` (`ID_TICKET` INT) RETURNS INT(11)  BEGIN
DECLARE NB INT DEFAULT 0;
DECLARE ID_VISITEUR INT;
DECLARE EXISTENCE_TICKET INT;
SELECT tik_id INTO EXISTENCE_TICKET FROM t_ticket_tik
WHERE tik_id=ID_TICKET;
IF (EXISTENCE_TICKET IS NOT NULL) THEN
SELECT vit_id INTO ID_VISITEUR FROM t_ticket_tik WHERE tik_id=ID_TICKET;
SELECT COUNT(*) INTO NB FROM t_ticket_tik WHERE vit_id=ID_VISITEUR;
ELSE
SET NB := -1;
END IF;
RETURN NB;
END$$

CREATE FUNCTION `donner_recap_exposants` (`ID_OEUVRE` INT) RETURNS LONGTEXT CHARSET utf8mb4 COLLATE utf8mb4_uca1400_ai_ci  BEGIN
DECLARE LE_TEXTE LONGTEXT DEFAULT NULL;
SET LE_TEXTE := (SELECT GROUP_CONCAT(CONCAT_WS(' ',exp_nom,exp_prenom)) FROM
t_exposant_exp
JOIN t_expo_oeuvre_exo USING(exp_id)
WHERE ovr_id=ID_OEUVRE);
RETURN LE_TEXTE;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Structure de la table `t_actualite_act`
--

CREATE TABLE `t_actualite_act` (
  `act_id` int(11) NOT NULL,
  `cpt_id` int(11) NOT NULL,
  `act_intitule` varchar(200) NOT NULL,
  `act_description` varchar(500) NOT NULL,
  `act_date_publication` datetime NOT NULL,
  `act_etat` char(1) NOT NULL DEFAULT 'C'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_actualite_act`
--

INSERT INTO `t_actualite_act` (`act_id`, `cpt_id`, `act_intitule`, `act_description`, `act_date_publication`, `act_etat`) VALUES
(1, 3, 'Bienvenue à l\'exposition Pullo Diaraama !', 'L\'exposition consacrée à la culture, l\'histoire et les traditions du peuple peul ouvre ses portes le 3 novembre.', '2026-10-02 14:38:20', 'P'),
(2, 4, 'Vernissage le 3 novembre à 18h', 'Venez nombreux au vernissage en présence des exposants invités et d\'une démonstration de musique traditionnelle.', '2026-10-02 14:38:20', 'P'),
(3, 5, 'Nouvelle œuvre : la Tenue de mariage peule', 'Une pièce collective réalisée par plusieurs de nos exposants vient d\'être ajoutée au parcours de visite.', '2026-10-02 14:38:20', 'P'),
(4, 6, 'Rencontre avec un griot musicien', 'Une session d\'écoute et d\'échange autour de la kora et de la tradition orale peule aura lieu samedi prochain.', '2026-10-02 14:38:20', 'P'),
(5, 7, 'Derniers jours pour découvrir l\'exposition', 'L\'exposition Pullo Diaraama fermera ses portes le 28 novembre, ne manquez pas cette dernière ligne droite.', '2026-10-02 14:38:20', 'P'),
(6, 3, 'Atelier de gravure sur calebasse', 'Amadou Tidiane Bah animera un atelier pour découvrir les gestes de la gravure sur calebasse, ouvert à tous les visiteurs.', '2026-11-09 18:34:04', 'P'),
(7, 4, 'Démonstration de tissage du Fouta', 'Ibrahima Sow présentera en direct la fabrication d\'un pagne selon les motifs traditionnels peuls.', '2026-11-10 18:34:04', 'P'),
(8, 5, 'Conte peul pour les enfants', 'Une séance de contes traditionnels est proposée aux enfants et à leurs familles, mercredi après-midi.', '2026-11-12 18:34:04', 'P'),
(9, 6, 'Le livre d\'or est ouvert', 'Après votre visite, laissez un commentaire grâce à votre ticket : vous avez 3 heures pour le faire.', '2026-11-13 18:34:04', 'P'),
(10, 7, 'Nouveaux horaires du week-end', 'L\'exposition ouvre désormais ses portes à 10h le samedi et le dimanche, jusqu\'à 19h.', '2026-11-14 18:34:04', 'P');

-- --------------------------------------------------------

--
-- Structure de la table `t_commentaire_com`
--

CREATE TABLE `t_commentaire_com` (
  `tik_id` int(11) NOT NULL,
  `com_description` varchar(500) NOT NULL,
  `com_etat` char(1) NOT NULL,
  `com_date_ajout` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_commentaire_com`
--

INSERT INTO `t_commentaire_com` (`tik_id`, `com_description`, `com_etat`, `com_date_ajout`) VALUES
(3, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'C', '2026-10-09 13:57:08'),
(5, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(9, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(11, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(13, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(15, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(17, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(19, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(21, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(23, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(25, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(27, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(29, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(31, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(33, 'Très bonne organisation, le parcours est clair et agréable.', 'C', '2026-10-09 13:57:08'),
(35, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(37, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(39, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(41, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(43, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(45, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(47, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(49, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'C', '2026-10-09 13:57:08'),
(51, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(53, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(55, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(57, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(59, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(61, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(63, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(65, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(67, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(69, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(71, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(73, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(75, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(77, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(79, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(81, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(83, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(85, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(87, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(89, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(91, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(93, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(95, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(97, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(99, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(101, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(103, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(105, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(107, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(109, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(111, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(113, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(115, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(117, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(119, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(121, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(123, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(125, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(127, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(129, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(131, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(133, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(135, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(137, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(139, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(141, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(143, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(145, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(147, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(149, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(151, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(153, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(155, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(157, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(159, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(161, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(163, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(165, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(167, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(169, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(171, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(173, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(175, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(177, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(179, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(181, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(183, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(185, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(187, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(189, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(191, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(193, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(195, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(197, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(199, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(201, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(203, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(205, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(207, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(209, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(211, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(213, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(215, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(217, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(219, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(221, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(223, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(225, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(227, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(229, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(231, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(233, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(235, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(237, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(239, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(241, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(243, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(245, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(247, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(249, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(251, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(253, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(255, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(257, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(259, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(261, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(263, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(265, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(267, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(269, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(271, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(273, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(275, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(277, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(279, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(281, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(283, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(285, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(287, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(289, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(291, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(293, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(295, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(297, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(299, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(301, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(303, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(305, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(307, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(309, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(311, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(313, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(315, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(317, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(319, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(321, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(323, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(325, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(327, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(329, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(331, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(333, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(335, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(337, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(339, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(341, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(343, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(345, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(347, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(349, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(351, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(353, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(355, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(357, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(359, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(361, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(363, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(365, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(367, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(369, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(371, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(373, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(375, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(377, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(379, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(381, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(383, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(385, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(387, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(389, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(391, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(393, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(395, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(397, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(399, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(401, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(403, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(405, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(407, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(409, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(411, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(413, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(415, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(417, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(419, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(421, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(423, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(425, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(427, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(429, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(431, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(433, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(435, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(437, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(439, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(441, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(443, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(445, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(447, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(449, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(451, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(453, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(455, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(457, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(459, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(461, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(463, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(465, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(467, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(469, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(471, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(473, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(475, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(477, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(479, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(481, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(483, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(485, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(487, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(489, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(491, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(493, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(495, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(497, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(499, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(501, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(503, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(505, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(507, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(509, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(511, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(513, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(515, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(517, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(519, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(521, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(523, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(525, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(527, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(529, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(531, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(533, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(535, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(537, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(539, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(541, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(543, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(545, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(547, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(549, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(551, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(553, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(555, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(557, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(559, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(561, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(563, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(565, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(567, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(569, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(571, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(573, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(575, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(577, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(579, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(581, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(583, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(585, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(587, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(589, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(591, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(593, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(595, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(597, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(599, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(601, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(603, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(605, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(607, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(609, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(611, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(613, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(615, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(617, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(619, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(621, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(623, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(625, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(627, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(629, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(631, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(633, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(635, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(637, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(639, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(641, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(643, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(645, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(647, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(649, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(651, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(653, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(655, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(657, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(659, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(661, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(663, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(665, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(667, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(669, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(671, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(673, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(675, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(677, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(679, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(681, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(683, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(685, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(687, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(689, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(691, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(693, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(695, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(697, 'Une belle immersion dans une culture que je connaissais peu.', 'A', '2026-10-09 13:57:08'),
(699, 'J\'ai adoré les bijoux traditionnels, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(701, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(703, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(705, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(707, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(709, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(711, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(713, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(715, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(717, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(719, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(721, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(723, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(725, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(727, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(729, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(731, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(733, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(735, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(737, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(739, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(741, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(743, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(745, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(747, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(749, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(751, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(753, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(755, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(757, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(759, 'Une très belle découverte de la culture peule, merci pour ce moment !', 'A', '2026-10-09 13:57:08'),
(761, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(763, 'Le tissage traditionnel présenté est impressionnant de finesse.', 'A', '2026-10-09 13:57:08'),
(765, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(767, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(769, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(771, 'Les explications sur la transhumance étaient passionnantes.', 'A', '2026-10-09 13:57:08'),
(773, 'Superbe mise en valeur de l\'artisanat peul, à voir absolument.', 'A', '2026-10-09 13:57:08'),
(775, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(777, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(779, 'Les QR codes rendent la visite très fluide et accessible.', 'A', '2026-10-09 13:57:08'),
(781, 'La kora jouée pendant la visite était magnifique.', 'A', '2026-10-09 13:57:08'),
(783, 'Merci pour cette rencontre avec le griot, un moment fort.', 'A', '2026-10-09 13:57:08'),
(785, 'Belle découverte des instruments traditionnels peuls.', 'A', '2026-10-09 13:57:08'),
(787, 'La calebasse gravée m\'a particulièrement marqué, un vrai travail d\'orfèvre.', 'A', '2026-10-09 13:57:08'),
(789, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(791, 'Très bonne organisation, le parcours est clair et agréable.', 'A', '2026-10-09 13:57:08'),
(793, 'Exposition riche et bien organisée, bravo à toute l\'équipe.', 'A', '2026-10-09 13:57:08'),
(795, 'Un grand merci aux exposants pour leur accueil et leurs explications.', 'A', '2026-10-09 13:57:08'),
(797, 'L\'exposition sur la transhumance donne envie d\'en apprendre plus.', 'A', '2026-10-09 13:57:08'),
(800, 'J\'ai beaucoup aimé l\'exposition, je compte revenir très prochainement .', 'A', '2026-11-15 18:02:30'),
(801, 'Mon premier commentaire', 'A', '2026-11-14 01:17:20'),
(977, 'Fantastique tisssssu', 'A', '2026-11-14 02:24:02'),
(1019, 'Commentaire de test', 'A', '2026-11-29 17:46:17'),
(1025, 'J\'ai bien aimé', 'A', '2026-11-30 15:12:45');

-- --------------------------------------------------------

--
-- Structure de la table `t_compte_cpt`
--

CREATE TABLE `t_compte_cpt` (
  `cpt_id` int(11) NOT NULL,
  `cpt_pseudo` varchar(100) NOT NULL,
  `cpt_mdp` char(64) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_compte_cpt`
--

INSERT INTO `t_compte_cpt` (`cpt_id`, `cpt_pseudo`, `cpt_mdp`) VALUES
(1, 'gestionnaire@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Admin#Demo2026'), 256)),
(2, 'amadou.ly@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Admin#Demo2026'), 256)),
(3, 'organisateur1@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Orga#Demo2026'), 256)),
(4, 'organisateur2@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Orga#Demo2026'), 256)),
(5, 'organisateur3@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Orga#Demo2026'), 256)),
(6, 'organisateur4@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Orga#Demo2026'), 256)),
(7, 'organisateur5@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Orga#Demo2026'), 256)),
(30, 'admin2@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Admin#Demo2026'), 256)),
(31, 'organisateur6@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Orga#Demo2026'), 256)),
(32, 'organisateur7@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Orga#Demo2026'), 256)),
(36, 'sans.profil1@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Orga#Demo2026'), 256)),
(37, 'sans.profil2@qriosity.fr', SHA2(CONCAT('Qriosity#', 'Orga#Demo2026'), 256));

-- --------------------------------------------------------

--
-- Structure de la table `t_exposant_exp`
--

CREATE TABLE `t_exposant_exp` (
  `exp_id` int(11) NOT NULL,
  `cpt_id` int(11) NOT NULL,
  `exp_nom` varchar(60) NOT NULL,
  `exp_prenom` varchar(60) NOT NULL,
  `exp_biographie` varchar(500) NOT NULL,
  `exp_code_exposant` char(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `exp_URL` varchar(300) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_exposant_exp`
--

INSERT INTO `t_exposant_exp` (`exp_id`, `cpt_id`, `exp_nom`, `exp_prenom`, `exp_biographie`, `exp_code_exposant`, `exp_URL`) VALUES
(1, 3, 'Bah', 'Amadou Tidiane', 'Sculpteur sur bois originaire du Fouta-Djalon, Amadou Tidiane Bah perpétue l\'art de la calebasse gravée et du bâton de berger, transmis de génération en génération dans les familles peules.', '2A453149E3', NULL),
(2, 4, 'Baldé', 'Aïssatou', 'Bijoutière, Aïssatou Baldé travaille le laiton et les perles selon les techniques traditionnelles peules, notamment pour les parures portées lors des cérémonies de mariage.', '2A456D53E3', NULL),
(3, 5, 'Sow', 'Ibrahima', 'Tisserand, Ibrahima Sow réalise boubous, pagnes et foulards selon les motifs traditionnels du Fouta, dans la continuité du savoir-faire textile peul.', '2A456E3CE3', NULL),
(4, 6, 'Ka', 'Ramata', 'Potière, Ramata Ka façonne jarres et récipients destinés à la conservation du lait, activité étroitement liée au mode de vie pastoral peul.', '2A456E80E3', NULL),
(5, 7, 'Diallo', 'Moussa', 'Griot et musicien, Moussa Diallo s\'inscrit dans la tradition musicale peule rendue mondialement célèbre par des artistes comme Baba Maal, et perpétue le jeu de la kora et des instruments traditionnels peuls.', '2A456EB1E3', NULL);

-- --------------------------------------------------------

--
-- Structure de la table `t_expo_oeuvre_exo`
--

CREATE TABLE `t_expo_oeuvre_exo` (
  `exp_id` int(11) NOT NULL,
  `ovr_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_expo_oeuvre_exo`
--

INSERT INTO `t_expo_oeuvre_exo` (`exp_id`, `ovr_id`) VALUES
(1, 1),
(1, 2),
(1, 3),
(2, 4),
(2, 5),
(2, 6),
(3, 7),
(3, 8),
(3, 9),
(4, 10),
(4, 11),
(4, 12),
(5, 13),
(5, 14),
(5, 15),
(1, 16),
(2, 16),
(3, 16),
(4, 17),
(5, 17);

-- --------------------------------------------------------

--
-- Structure de la table `t_langue_lan`
--

CREATE TABLE `t_langue_lan` (
  `lan_id` int(11) NOT NULL,
  `lan_nom` varchar(60) NOT NULL,
  `lan_code` char(2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_langue_lan`
--

INSERT INTO `t_langue_lan` (`lan_id`, `lan_nom`, `lan_code`) VALUES
(1, 'Français', 'fr'),
(2, 'English', 'en'),
(3, 'Deutsch', 'de');

-- --------------------------------------------------------

--
-- Structure de la table `t_oeuvre_ovr`
--

CREATE TABLE `t_oeuvre_ovr` (
  `ovr_id` int(11) NOT NULL,
  `ovr_nom` varchar(150) NOT NULL,
  `ovr_photo` varchar(150) NOT NULL,
  `ovr_type` char(1) NOT NULL,
  `ovr_presentation` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `ovr_code` char(12) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_oeuvre_ovr`
--

INSERT INTO `t_oeuvre_ovr` (`ovr_id`, `ovr_nom`, `ovr_photo`, `ovr_type`, `ovr_presentation`, `ovr_code`) VALUES
(1, 'Calebasse gravée du Fouta', 'calebasse_fouta.jpg', 'I', 'Calebasse traditionnelle gravée à la main, ornée de motifs géométriques symbolisant la vie pastorale peule.', 'ABDC16E1E339'),
(2, 'Statuette du berger peul', 'statuette_berger.jpeg', 'I', 'Statuette en bois représentant un berger peul avec son bâton, symbole de l\'élevage transhumant.', 'ABDC1918E339'),
(3, 'Bâton de berger sculpté', 'baton_berger.webp', 'I', 'Bâton en bois dur sculpté, outil traditionnel du berger peul utilisé lors des déplacements du troupeau.', 'ABDC19C0E339'),
(4, 'Boucles d\'oreilles Kwottenai', 'boucles_kwottenai.jpeg', 'I', 'Boucles d\'oreilles traditionnelles en or, portées par les femmes peules comme signe de statut social.', 'ABDC1A52E339'),
(5, 'Collier de perles peul', 'colier.jpg', 'I', 'Collier composé de perles colorées et de pièces en laiton, porté lors des grandes occasions.', 'ABDC1AA6E339'),
(6, 'Bracelet en laiton doré', 'bracelet.jpg', 'I', 'Bracelet massif en laiton, technique de fonte transmise au sein des familles de bijoutiers peuls.', 'ABDC1AEFE339'),
(7, 'Boubou brodé peul', 'boubou.jpg', 'I', 'Boubou ample en coton brodé à la main, porté lors des cérémonies religieuses et familiales.', 'ABDC1B35E339'),
(8, 'Pagne tissé du Fouta-Djalon', 'pagne.jpg', 'I', 'Pagne tissé selon des motifs traditionnels, utilisant des techniques de tissage ancestrales.', 'ABDC1B79E339'),
(9, 'Foulard traditionnel peul', 'foulard_peul.jpg', 'I', 'Foulard porté par les femmes peules, dont le motif et la couleur varient selon la région d\'origine.', 'ABDC1BB6E339'),
(10, 'Jarre à lait caillé', 'jarre_lait.jpg', 'I', 'Jarre en terre cuite destinée à la conservation du lait caillé, élément central de l\'alimentation peule.', 'ABDC1BF4E339'),
(11, 'Pot à eau décoré', 'pot_eau.jpg', 'I', 'Pot en terre cuite orné de motifs incisés, utilisé pour le transport et la conservation de l\'eau.', 'ABDC9207E339'),
(12, 'Vase rituel peul', 'vase_rituel.jpg', 'I', 'Vase utilisé lors de certaines cérémonies traditionnelles, façonné selon des techniques héritées des anciens.', 'ABDC9292E339'),
(13, 'Kora ornementée', 'kora.jpg', 'I', 'Instrument à cordes traditionnel, ici richement décoré, joué par les griots lors des veillées et récits historiques.', 'ABDC92D8E339'),
(14, 'Flûte peule (Sérédou)', 'flute_seredou.jpg', 'I', 'Flûte traditionnelle utilisée par les bergers peuls pour communiquer avec le troupeau et se divertir durant la transhumance.', 'ABDC931BE339'),
(15, 'Tambour d\'appel (Tama)', 'tama.jpg', 'I', 'Tambour d\'aisselle dont la tension des cordes permet de moduler le son, utilisé pour rythmer les cérémonies.', 'ABDC935EE339'),
(16, 'Tenue de mariage peule', 'tenue_mariage.jpg', 'C', 'Œuvre collective réunissant sculpture, bijouterie et tissage : une tenue complète de mariage peule, illustrant la collaboration des savoir-faire traditionnels.', 'ABDC93A0E339'),
(17, 'Cérémonie de la transhumance', 'ceremonie_transhumance.jpg', 'C', 'Installation collective évoquant le départ en transhumance, associant poterie et musique traditionnelle peule.', 'ABDC93E5E339');

-- --------------------------------------------------------

--
-- Structure de la table `t_oeuvre_vente_vet`
--

CREATE TABLE `t_oeuvre_vente_vet` (
  `vet_id` int(11) NOT NULL,
  `vet_prix` double NOT NULL,
  `vet_nom` varchar(60) NOT NULL,
  `vet_photo` varchar(500) NOT NULL,
  `vet_description` varchar(45) NOT NULL,
  `exp_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_oeuvre_vente_vet`
--

INSERT INTO `t_oeuvre_vente_vet` (`vet_id`, `vet_prix`, `vet_nom`, `vet_photo`, `vet_description`, `exp_id`) VALUES
(1, 45, 'Reproduction de calebasse peule', 'ventes/calebasse_vente.jpg', 'Mini calebasse décorative, édition vente.', 1),
(2, 65, 'Bijou artisanal inspiré peul', 'ventes/bijou_vente.jpg', 'Bijou en laiton inspiré des parures peules.', 2);

-- --------------------------------------------------------

--
-- Structure de la table `t_presentation_pre`
--

CREATE TABLE `t_presentation_pre` (
  `cpt_id` int(11) NOT NULL,
  `pre_intitule` varchar(500) NOT NULL,
  `pre_date_fin` datetime NOT NULL,
  `pre_rue` varchar(100) NOT NULL,
  `pre_description` varchar(100) NOT NULL,
  `pre_cle_wifi` varchar(100) NOT NULL,
  `pre_ville` varchar(100) NOT NULL,
  `pre_date_debut` datetime NOT NULL,
  `pre_code_postale` varchar(100) NOT NULL,
  `pre_numero` char(12) NOT NULL,
  `pre_tel` char(12) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_presentation_pre`
--

INSERT INTO `t_presentation_pre` (`cpt_id`, `pre_intitule`, `pre_date_fin`, `pre_rue`, `pre_description`, `pre_cle_wifi`, `pre_ville`, `pre_date_debut`, `pre_code_postale`, `pre_numero`, `pre_tel`) VALUES
(1, 'Les Peuls, voyageurs et gardiens de traditions', '2026-11-28 17:00:00', '2 Rue des Ateliers des Capucins', 'Artisanat, parure, tissage, poterie et musique du peuple peul.', 'QRiosityPeul2026', 'Brest', '2027-01-01 09:00:00', '29200', 'EXPO00000001', '+33602098767');

-- --------------------------------------------------------

--
-- Structure de la table `t_profil_pro`
--

CREATE TABLE `t_profil_pro` (
  `cpt_id` int(11) NOT NULL,
  `pro_prenom` varchar(60) NOT NULL,
  `pro_nom` varchar(60) NOT NULL,
  `pro_role` char(1) NOT NULL,
  `pro_etat` char(1) NOT NULL,
  `pro_date` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_profil_pro`
--

INSERT INTO `t_profil_pro` (`cpt_id`, `pro_prenom`, `pro_nom`, `pro_role`, `pro_etat`, `pro_date`) VALUES
(1, 'Gestionnaire', 'Principal', 'A', 'A', '2026-11-24'),
(2, 'Amadou', 'Ly', 'A', 'A', '2026-10-02'),
(3, 'Mariama', 'Démo', 'O', 'A', '2026-10-02'),
(4, 'Aïssata', 'Démo', 'O', 'A', '2026-10-02'),
(5, 'Fatou', 'Démo', 'O', 'D', '2026-10-02'),
(6, 'Ousmane', 'Démo', 'O', 'A', '2026-10-02'),
(7, 'Samba', 'Démo', 'O', 'A', '2026-10-02'),
(30, 'Coumba', 'Démo', 'A', 'A', '2026-11-23'),
(31, 'Hawa', 'Démo', 'O', 'A', '2026-11-23'),
(32, 'Demba', 'Démo', 'O', 'A', '2026-11-23');

-- --------------------------------------------------------

--
-- Structure de la table `t_ticket_tik`
--

CREATE TABLE `t_ticket_tik` (
  `tik_id` int(11) NOT NULL,
  `vit_id` int(11) DEFAULT NULL,
  `cpt_id` int(11) NOT NULL,
  `tik_mdp` char(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `tik_matricule` char(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `tik_date_ajout` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_ticket_tik`
--

INSERT INTO `t_ticket_tik` (`tik_id`, `vit_id`, `cpt_id`, `tik_mdp`, `tik_matricule`, `tik_date_ajout`) VALUES
(3, 2, 6, 'cMz9CPVNPkNa1He', 'C2778E', '2026-12-01 08:00:27'),
(4, 2, 7, 'dcm4pMbXDuCL1mH', 'DDBC96', '2026-10-09 13:43:27'),
(5, 3, 3, 'oOsFaQfDPrAJ71f', '09F526', '2026-10-09 13:43:27'),
(6, 3, 4, 'TquWoGsbeKXgzg2', '94FC3F', '2026-10-09 13:43:27'),
(8, 4, 6, 'TzAeKOmXRrvftva', '8AB05C', '2026-10-09 13:43:27'),
(9, 5, 7, '9AW7hipTgadDZFl', '96B307', '2026-10-09 13:43:27'),
(10, 5, 3, 'RJmCGmUXiAPyhzA', '3E2566', '2026-10-09 13:43:27'),
(11, 6, 4, 'nar3ZLt4bnlz2MP', 'CF2931', '2026-10-09 13:43:27'),
(12, 6, 5, 'KgcjnCqaXNv1sye', '1F3F89', '2026-10-09 13:43:27'),
(13, 7, 6, 'efnLOpaMxxNDi9L', 'F55FC8', '2026-10-09 13:43:27'),
(14, 7, 7, 'E1Ki3ylOjt6o0Np', 'A319FE', '2026-10-09 13:43:27'),
(15, 8, 3, 'UmkVO8JmR8y4EMf', '5D0C78', '2026-10-09 13:43:27'),
(16, 8, 4, 'AdggcG9qpVTzqA0', 'F231F3', '2026-10-09 13:43:27'),
(17, 9, 5, '5MFsHl7UeioEJP2', 'D56E33', '2026-10-09 13:43:27'),
(18, 9, 6, 'NNern66nVberACp', '07C6F9', '2026-10-09 13:43:27'),
(19, 10, 7, 'dclsxHKifxi5CvQ', 'BC0E9B', '2026-10-09 13:43:27'),
(20, 10, 3, 'USHL8iLc7bE6wSt', '66825F', '2026-10-09 13:43:27'),
(21, 11, 4, '9cbMOeEeUtuieeC', 'F58CDC', '2026-10-09 13:43:27'),
(22, 11, 5, 'IxVc57VVTiY96vw', '749FDD', '2026-10-09 13:43:27'),
(23, 12, 6, 'fRE5e32A8Yb3FKa', '6E5417', '2026-10-09 13:43:27'),
(24, 12, 7, 'NQyyLaMeffOhq4A', '5BCC4A', '2026-10-09 13:43:27'),
(25, 13, 3, 'Uvy7VSLDCD1IfHW', '80E1AD', '2026-10-09 13:43:27'),
(26, 13, 4, 'GbtMfEbo9ShFXNQ', 'ACCB9A', '2026-10-09 13:43:27'),
(27, 14, 5, '6Fq5axtjRNmHkW5', '3314FA', '2026-10-09 13:43:27'),
(28, 14, 6, 'vQ7CF5puzQqmOBZ', '8B3394', '2026-10-09 13:43:27'),
(29, 15, 7, 'ZW6m4nyoL6uniiF', '15DE9E', '2026-10-09 13:43:27'),
(30, 15, 3, 'w152cTe8r0khCEr', '6FEDCD', '2026-10-09 13:43:27'),
(31, 16, 4, '7n1AyOHFRuT11NC', 'CE0349', '2026-10-09 13:43:27'),
(32, 16, 5, 'ue1cr3McRTrKwtP', 'B280AC', '2026-10-09 13:43:27'),
(33, 17, 6, 'YKbPizDmbX1rpXj', '4BF926', '2026-10-09 13:43:27'),
(34, 17, 7, 'YdOhCgOIPOZx9eR', '73F359', '2026-10-09 13:43:27'),
(35, 18, 3, 'mm0EqlTaWEITclo', '5B91FC', '2026-10-09 13:43:27'),
(36, 18, 4, 'rXwIS8HGNWkz2YS', '460D59', '2026-10-09 13:43:27'),
(37, 19, 5, '5ofA75UyiCDmO46', '4F58AF', '2026-10-09 13:43:27'),
(38, 19, 6, 'ayJKP4GY08vDuPn', '656968', '2026-10-09 13:43:27'),
(39, 20, 7, 'gU30ZP7Thnp5yft', '21DE83', '2026-10-09 13:43:27'),
(40, 20, 3, 'IY7uq6T2bwGfcCv', '925749', '2026-10-09 13:43:27'),
(41, 21, 4, 'JAXrF6bnZ3eBZcl', 'D59657', '2026-10-09 13:43:27'),
(42, 21, 5, 'IvRY6iEjH5UH1RS', '6AAC76', '2026-10-09 13:43:27'),
(43, 22, 6, 'C84FL8SfWoCHJs1', '75E6ED', '2026-10-09 13:43:27'),
(44, 22, 7, 'UJOkHG16JqtQy92', 'F5FE06', '2026-10-09 13:43:27'),
(45, 23, 3, '35Nnt2j9IHrKFmA', '1C02CB', '2026-10-09 13:43:27'),
(46, 23, 4, 'IhGaMybIcH6zIZK', '803971', '2026-10-09 13:43:27'),
(47, 24, 5, 'hFfSke7IDA69Z7z', 'C0158D', '2026-10-09 13:43:27'),
(48, 24, 6, 'rpEFivB50756EHu', 'D53517', '2026-10-09 13:43:27'),
(49, 25, 7, 'gmANb7qiSXbcmjo', '9F4692', '2026-10-09 13:43:27'),
(50, 25, 3, 'aRsuUwpNFgFULh2', '13598F', '2026-10-09 13:43:27'),
(51, 26, 4, 'GNqTmSH4BbyOA0H', '50049D', '2026-10-09 13:43:27'),
(52, 26, 5, 'NkIn3OIOnHn2INL', '6CE31F', '2026-10-09 13:43:27'),
(53, 27, 6, '2io6VOZw5luMu57', '8DF4F7', '2026-10-09 13:43:27'),
(54, 27, 7, 'mnXm4gi4piUfqyg', '2A72FB', '2026-10-09 13:43:27'),
(55, 28, 3, 'B18AIYTimzORZbg', '2D9486', '2026-10-09 13:43:27'),
(56, 28, 4, 'mKRw609xhTGOWvG', '98B52E', '2026-10-09 13:43:27'),
(57, 29, 5, 'R1mZeEgbcWJNG5K', '3A60D6', '2026-10-09 13:43:27'),
(58, 29, 6, 'Ejmlhnl1ks7RgLd', '6F952B', '2026-10-09 13:43:27'),
(59, 30, 7, 'i8RDeWguzDBGwBn', 'A38950', '2026-10-09 13:43:27'),
(60, 30, 3, 'MxaOSc2mlADxVxz', 'E1E10F', '2026-10-09 13:43:27'),
(61, 31, 4, '6mMkgGYau5fZ1T4', 'A46EBF', '2026-10-09 13:43:27'),
(62, 31, 5, '36O8zKMmGLvZWqr', '4AA18F', '2026-10-09 13:43:27'),
(63, 32, 6, '6hVVXk07zi5v4IS', '9E0BB3', '2026-10-09 13:43:27'),
(64, 32, 7, 'xXBWlznUleZvtEg', '0A1378', '2026-10-09 13:43:27'),
(65, 33, 3, 'a4wO5Ndor89Qtvn', '84BF2E', '2026-10-09 13:43:27'),
(66, 33, 4, 'QzKlIeyGFPnShWz', 'A65829', '2026-10-09 13:43:27'),
(67, 34, 5, 'KbhNgVpqCzGdWmP', 'C22F28', '2026-10-09 13:43:27'),
(68, 34, 6, 'yagqqr5vJIGA9HK', 'AB0563', '2026-10-09 13:43:27'),
(69, 35, 7, '2gOCZPeJMQW9cy7', 'DDC77C', '2026-10-09 13:43:27'),
(70, 35, 3, '8kyEk2FINMdB8FA', '822A1D', '2026-10-09 13:43:27'),
(71, 36, 4, 'sHzMtxHsEPrJ7sQ', 'F59822', '2026-10-09 13:43:27'),
(72, 36, 5, 'TVsbaXpLcOkAWRy', '7A07AE', '2026-10-09 13:43:27'),
(73, 37, 6, 'd5uVzdLU8ueZ5oB', '52F3CA', '2026-10-09 13:43:27'),
(74, 37, 7, 'UEqWpcHg7ZU6Dj9', 'F50C93', '2026-10-09 13:43:27'),
(75, 38, 3, '0pMThdNADhn3dwH', 'B3BCA4', '2026-10-09 13:43:27'),
(76, 38, 4, 'jhxCiQADMqOLRAx', 'D5898F', '2026-10-09 13:43:27'),
(77, 39, 5, 'XVH0i8sUipEhG5t', '92CD85', '2026-10-09 13:43:27'),
(78, 39, 6, 'YGN2wrrNRUKSLmO', 'EE864E', '2026-10-09 13:43:27'),
(79, 40, 7, 'rWpm8pGP6m4RcOd', 'C51667', '2026-10-09 13:43:27'),
(80, 40, 3, 'arqBbNcgoIreWf6', '79A52D', '2026-10-09 13:43:27'),
(81, 41, 4, 'RkJpOxEEwnvvFVi', '8A9E6C', '2026-10-09 13:43:27'),
(82, 41, 5, '13eZhCZ0N1XXnCB', '9F02B8', '2026-10-09 13:43:27'),
(83, 42, 6, 'VqyZjxjP1MusJWV', '1CD4AC', '2026-10-09 13:43:27'),
(84, 42, 7, '06lBPxLgD4ufIfB', '4DA3A4', '2026-10-09 13:43:27'),
(85, 43, 3, 'KKF0RDt0Xaetn6Q', '75CB43', '2026-10-09 13:43:27'),
(86, 43, 4, 'MfStFUWSus4jowQ', '0836AE', '2026-10-09 13:43:27'),
(87, 44, 5, 'Uux6huTCKM658R6', '5672D0', '2026-10-09 13:43:27'),
(88, 44, 6, 'rCHZtDuoz97U5Hp', 'CD6BB5', '2026-10-09 13:43:27'),
(89, 45, 7, 'fx1xbxRzLyYmVKx', '0163AB', '2026-10-09 13:43:27'),
(90, 45, 3, 'ZyIj1LKllfWD42s', '53554B', '2026-10-09 13:43:27'),
(91, 46, 4, 'ZboHdIkKs9bP1ZB', 'CFCD65', '2026-10-09 13:43:27'),
(92, 46, 5, 'eLItYIfvfrVg5uf', '608692', '2026-10-09 13:43:27'),
(93, 47, 6, 'bOPjgV0PBpToFW6', '8B27FB', '2026-10-09 13:43:27'),
(94, 47, 7, 'HvWDzwvZ9vRiFFI', '060AAD', '2026-10-09 13:43:27'),
(95, 48, 3, 'ZUeTN6cAW0Qw2aZ', 'B174C8', '2026-10-09 13:43:27'),
(96, 48, 4, 'y1f4D9IObHxTaZh', '67974D', '2026-10-09 13:43:27'),
(97, 49, 5, 'A7A6jpVkOyRkuny', '70BBC2', '2026-10-09 13:43:27'),
(98, 49, 6, 'BHsr4dEtUhtPjX6', '07969C', '2026-10-09 13:43:27'),
(99, 50, 7, 'l6dWDbLE6Zcugml', '4E30E0', '2026-10-09 13:43:27'),
(100, 50, 3, 'wnLpMTEMGoCl5rz', '898BAF', '2026-10-09 13:43:27'),
(101, 51, 4, 'l6W7tOJ80JE2qF4', '5FE29C', '2026-10-09 13:43:27'),
(102, 51, 5, 'z69vQJX9fE3ozdn', '70B511', '2026-10-09 13:43:27'),
(103, 52, 6, '8iZZyHYHXrYdQ7p', '15AE46', '2026-10-09 13:43:27'),
(104, 52, 7, '5a3E5xCYpTAM3kA', 'EFDA9B', '2026-10-09 13:43:27'),
(105, 53, 3, 'kXujq63ZHiOVNrH', '72A1D1', '2026-10-09 13:43:27'),
(106, 53, 4, 'IdjKXlan062j0if', 'D48D94', '2026-10-09 13:43:27'),
(107, 54, 5, 'wrNTHg4ESDf9VLI', '1F482D', '2026-10-09 13:43:27'),
(108, 54, 6, '2GtbYmAm6RfY0Cn', 'E7C025', '2026-10-09 13:43:27'),
(109, 55, 7, 'cIAHFk819tutzeJ', 'B25337', '2026-10-09 13:43:27'),
(110, 55, 3, 'tDQTexeRigQzRDV', '2B7B12', '2026-10-09 13:43:27'),
(111, 56, 4, '9Y1hPCa3yTTEpsK', 'D9EA30', '2026-10-09 13:43:27'),
(112, 56, 5, 'hDXa22ZUn5NjsOy', 'CB38B9', '2026-10-09 13:43:27'),
(113, 57, 6, '7IVt9vWzJQfqmmy', 'EF5E6C', '2026-10-09 13:43:27'),
(114, 57, 7, 'Uhvt8rKEUOvC0yf', 'CE56FD', '2026-10-09 13:43:27'),
(115, 58, 3, 'gjNgiROTllmzc1D', 'ADE469', '2026-10-09 13:43:27'),
(116, 58, 4, 'LTfgockhBAXev60', '7C2459', '2026-10-09 13:43:27'),
(117, 59, 5, 'B7GiPnXj0SyEv6A', 'A9F967', '2026-10-09 13:43:27'),
(118, 59, 6, 'NaUzNSuYYpQMHbq', 'A11BB4', '2026-10-09 13:43:27'),
(119, 60, 7, 'vmvtPCgJynGvYs0', '6E7C2A', '2026-10-09 13:43:27'),
(120, 60, 3, 'gNTkqXI5tJowNGG', '53D19F', '2026-10-09 13:43:27'),
(121, 61, 4, 'jKTm7HTT17mK8bO', '958037', '2026-10-09 13:43:27'),
(122, 61, 5, 'QmXfipEKASvvf73', '0AFC56', '2026-10-09 13:43:27'),
(123, 62, 6, 'xrD4hCUip5KIIJe', '91BD07', '2026-10-09 13:43:27'),
(124, 62, 7, 'J6qk6V50vMjh70a', '4C5157', '2026-10-09 13:43:27'),
(125, 63, 3, 'sR5xpWKx1klMJZe', '0ECD4E', '2026-10-09 13:43:27'),
(126, 63, 4, 'DczlY78QitWQ2V6', '1909F1', '2026-10-09 13:43:27'),
(127, 64, 5, 'yNLOZWbkmADcjHy', 'EBAE82', '2026-10-09 13:43:27'),
(128, 64, 6, 'hKzlvHiqpK7vdPY', '20C333', '2026-10-09 13:43:27'),
(129, 65, 7, 'cUQYjz9FMgEwA5N', '62FE1E', '2026-10-09 13:43:27'),
(130, 65, 3, '6SKWAWsF4D152SA', '844739', '2026-10-09 13:43:27'),
(131, 66, 4, '0BhKh58HvHHBA5b', '056541', '2026-10-09 13:43:27'),
(132, 66, 5, 'u6dsUN5BUyMuWYt', 'D62B14', '2026-10-09 13:43:27'),
(133, 67, 6, '4L4eph2CpG3zdES', '46A9E0', '2026-10-09 13:43:27'),
(134, 67, 7, 'gH6pItQz8p4e6U9', '31F66F', '2026-10-09 13:43:27'),
(135, 68, 3, '3Qx3IAKZkoPVAKh', '92DA1E', '2026-10-09 13:43:27'),
(136, 68, 4, '5egHYih4IK8Dasp', 'E3BAB9', '2026-10-09 13:43:27'),
(137, 69, 5, 'UtbuleC5C0HzjwS', 'D40CE3', '2026-10-09 13:43:27'),
(138, 69, 6, 'LoctbD5utuFj7XX', 'C7A19B', '2026-10-09 13:43:27'),
(139, 70, 7, 'E4nms27S5dmu12w', '8E5CD7', '2026-10-09 13:43:27'),
(140, 70, 3, '5EblO4SJmIOpm84', 'E7163D', '2026-10-09 13:43:27'),
(141, 71, 4, 'dPgtU0u95r3AT4i', 'C16607', '2026-10-09 13:43:27'),
(142, 71, 5, 'vS98XCAfko3thTS', 'AE3239', '2026-10-09 13:43:27'),
(143, 72, 6, 'mrlUpGQsYrxZQH4', 'BBA546', '2026-10-09 13:43:27'),
(144, 72, 7, 'hLHot57lQoriOQf', '9A9A99', '2026-10-09 13:43:27'),
(145, 73, 3, 'DeC6HeH6caMLsIq', '04C059', '2026-10-09 13:43:27'),
(146, 73, 4, 'BZKfksWmplrUJbl', '5255AB', '2026-10-09 13:43:27'),
(147, 74, 5, 'Y5j5cND6WLya75F', 'ED03B0', '2026-10-09 13:43:27'),
(148, 74, 6, 'dleJXP6xuQEYcHs', '0870ED', '2026-10-09 13:43:27'),
(149, 75, 7, 'G02ORHV8IlMXXkh', '443308', '2026-10-09 13:43:27'),
(150, 75, 3, 'MBpQCJXqYTYUpqF', 'CAB40D', '2026-10-09 13:43:27'),
(151, 76, 4, 'Io2LMFqcmMTdKC3', 'CC5D9B', '2026-10-09 13:43:27'),
(152, 76, 5, '4lujMbMFZBGCUq2', '58E639', '2026-10-09 13:43:27'),
(153, 77, 6, 'Zbeh6lKOILYUpNj', 'D1D8BB', '2026-10-09 13:43:27'),
(154, 77, 7, 'dtBcSu0NVHXqWLF', '862AF1', '2026-10-09 13:43:27'),
(155, 78, 3, 'fP0GkyqpkFSQ1MY', '662598', '2026-10-09 13:43:27'),
(156, 78, 4, 'DduADxSnT9ciFWW', '1FD626', '2026-10-09 13:43:27'),
(157, 79, 5, 'MijVDHVcapA4Hjf', '79DD74', '2026-10-09 13:43:27'),
(158, 79, 6, 'zJtEB7ecRTWUNos', 'AF2EF6', '2026-10-09 13:43:27'),
(159, 80, 7, 'qhJ2pADf7oxtv87', '1F263F', '2026-10-09 13:43:27'),
(160, 80, 3, 'NnckzLPdVvKS634', '7E534B', '2026-10-09 13:43:27'),
(161, 81, 4, 'L74lD3z71nyyYdn', '17FC90', '2026-10-09 13:43:27'),
(162, 81, 5, 'AwplYJZkEnznMDW', '26B623', '2026-10-09 13:43:27'),
(163, 82, 6, 'tECFORl3FnIyAed', '469351', '2026-10-09 13:43:27'),
(164, 82, 7, 'Srx8rNbHlVqGzK7', 'FABA8E', '2026-10-09 13:43:27'),
(165, 83, 3, 'PTnrgxdjU7XxiXp', 'F311BF', '2026-10-09 13:43:27'),
(166, 83, 4, 'U16hbu1yCf24yuq', '4DCF80', '2026-10-09 13:43:27'),
(167, 84, 5, 'X4HQdtzMpFcmjGM', 'A372E0', '2026-10-09 13:43:27'),
(168, 84, 6, 'icntABEISiHTJqu', 'DB90CE', '2026-10-09 13:43:27'),
(169, 85, 7, 'UCQyj4n1rITCziy', '606183', '2026-10-09 13:43:27'),
(170, 85, 3, 'H3wogsxwNnic2bV', '3C9447', '2026-10-09 13:43:27'),
(171, 86, 4, 'OEKaZWVtQQe62nJ', '12AC66', '2026-10-09 13:43:27'),
(172, 86, 5, 'SwQh9X3xpYOqfZB', 'E3C680', '2026-10-09 13:43:27'),
(173, 87, 6, 'hzFdFy7vsFTrok7', 'E905F0', '2026-10-09 13:43:27'),
(174, 87, 7, 'zmEXkwQTpHfVv6B', '335DBD', '2026-10-09 13:43:27'),
(175, 88, 3, 'ZjELqS2JtS6b5zh', '65474C', '2026-10-09 13:43:27'),
(176, 88, 4, 'x6e6zrdyF2LtEUu', '1B995C', '2026-10-09 13:43:27'),
(177, 89, 5, '4qebcwu5xKtq0Q4', '5F49A9', '2026-10-09 13:43:27'),
(178, 89, 6, 'lPEyNv95xbKT8nX', 'B80F87', '2026-10-09 13:43:27'),
(179, 90, 7, 'eOdNIANAere1D4C', 'B06A3F', '2026-10-09 13:43:27'),
(180, 90, 3, 'y96ycZiRGrtFxEb', '071EB1', '2026-10-09 13:43:27'),
(181, 91, 4, 'jMmroqRopHa7Iza', '979FD6', '2026-10-09 13:43:27'),
(182, 91, 5, 'pJF2PWJfN0J41SY', 'D245C1', '2026-10-09 13:43:27'),
(183, 92, 6, 'vqwg4buZTnSzRk9', '08014A', '2026-10-09 13:43:27'),
(184, 92, 7, 'm0kkvNSFZKsxAsx', '4BE135', '2026-10-09 13:43:27'),
(185, 93, 3, 'VQIFpPpxuTl6GVi', 'CEF444', '2026-10-09 13:43:27'),
(186, 93, 4, '4ee0g4Tth2CGXRE', '4FA063', '2026-10-09 13:43:27'),
(187, 94, 5, 'ckN3A3EdwqzGVYS', '732CE1', '2026-10-09 13:43:27'),
(188, 94, 6, 'zqTOqxTRulv2Wn1', '1BC7C9', '2026-10-09 13:43:27'),
(189, 95, 7, 'K1iKAPTiNV1rZki', 'D3D1BC', '2026-10-09 13:43:27'),
(190, 95, 3, 'myNQsoPlaELS8Y7', '84F511', '2026-10-09 13:43:27'),
(191, 96, 4, 'irSrAqOQzy7Ridk', '64B54E', '2026-10-09 13:43:27'),
(192, 96, 5, 'Th3cmswUIZhzv5b', 'FD8949', '2026-10-09 13:43:27'),
(193, 97, 6, '1I2EkxetCZ31Pso', 'EB0EA2', '2026-10-09 13:43:27'),
(194, 97, 7, 'zUNAWjKyRSnIsZ3', '5B7191', '2026-10-09 13:43:27'),
(195, 98, 3, 'jCl1gJ75q4FBhju', '4EF730', '2026-10-09 13:43:27'),
(196, 98, 4, '4brKKjrOzruofEm', 'CA7B0C', '2026-10-09 13:43:27'),
(197, 99, 5, 'xJqJdjea5WtQfal', 'D583DE', '2026-10-09 13:43:27'),
(198, 99, 6, 'vEiYm3AEcAwZJzJ', '821EF8', '2026-10-09 13:43:27'),
(199, 100, 7, 'dnJNQ0Nqrm8s3pZ', '38F987', '2026-10-09 13:43:27'),
(200, 100, 3, 'CK18Udl2b8kIhRe', 'BB5964', '2026-10-09 13:43:27'),
(201, 101, 4, 'rwbWJteGDa4ne9x', 'C7F96D', '2026-10-09 13:43:27'),
(202, 101, 5, 'aXHqZpY7VFztZI0', '408B7D', '2026-10-09 13:43:27'),
(203, 102, 6, 'QXZXg78Ez1TAq56', 'E0B503', '2026-10-09 13:43:27'),
(204, 102, 7, 'NbaKjouyUxGQrZx', '4EFF83', '2026-10-09 13:43:27'),
(205, 103, 3, 'OOCwtre5PuMgqvn', '5C80B8', '2026-10-09 13:43:27'),
(206, 103, 4, 'VlndViItRnlwgjj', '527DF5', '2026-10-09 13:43:27'),
(207, 104, 5, 'xwlBbazGdzgu8I1', 'C213E1', '2026-10-09 13:43:27'),
(208, 104, 6, '8Wnb4lueWLgLuBE', '44AB03', '2026-10-09 13:43:27'),
(209, 105, 7, '98oFAXT4l0reRy8', '737A46', '2026-10-09 13:43:27'),
(210, 105, 3, '6u4lXwHajUOQy6P', '364E93', '2026-10-09 13:43:27'),
(211, 106, 4, 'dnNNw4C2TOBGK7h', '4A20E5', '2026-10-09 13:43:27'),
(212, 106, 5, 'h1VSVDBQDA1yGoy', '9B2E60', '2026-10-09 13:43:27'),
(213, 107, 6, 'MIKcG6cHOCCsLcM', '7AA454', '2026-10-09 13:43:27'),
(214, 107, 7, 'd7ujIDvqVNumVEJ', '660AEA', '2026-10-09 13:43:27'),
(215, 108, 3, 'zd39iW5Fhol17PY', '4CF156', '2026-10-09 13:43:27'),
(216, 108, 4, '8j1hZgGqqel3cTv', '42153F', '2026-10-09 13:43:27'),
(217, 109, 5, 'qHZwDnIa3BmFr9P', 'FB2905', '2026-10-09 13:43:27'),
(218, 109, 6, 'pegJCYWF4peZF2d', '3EE55B', '2026-10-09 13:43:27'),
(219, 110, 7, 'X3J5eY8jZxlgvc7', 'E207EF', '2026-10-09 13:43:27'),
(220, 110, 3, 'w93o1shAlNyb2RN', 'AC85AD', '2026-10-09 13:43:27'),
(221, 111, 4, 'D5FefPnIOu49UmJ', 'BF8732', '2026-10-09 13:43:27'),
(222, 111, 5, 'QBya0vSu2O8rQMn', 'B17B67', '2026-10-09 13:43:27'),
(223, 112, 6, 'SnlXikSLDcirhq8', 'A3A44C', '2026-10-09 13:43:27'),
(224, 112, 7, 'wNNwtmaeSnVTx3t', '12EFB3', '2026-10-09 13:43:27'),
(225, 113, 3, 'XAmjeOrBx0NArDi', '908BB4', '2026-10-09 13:43:27'),
(226, 113, 4, 'Gh8gwGTApFLhsh3', 'CA7751', '2026-10-09 13:43:27'),
(227, 114, 5, '4s82fRPDo7EymVA', 'BABC9E', '2026-10-09 13:43:27'),
(228, 114, 6, 'MoCOexAvsLCQ9rs', '6D5F3A', '2026-10-09 13:43:27'),
(229, 115, 7, 'QSaRNpaAxiL53qy', 'E7C84A', '2026-10-09 13:43:27'),
(230, 115, 3, 'Arvg042XLgIQgD5', 'E586FD', '2026-10-09 13:43:27'),
(231, 116, 4, 'nfYxbxbULQSw508', 'BE23EE', '2026-10-09 13:43:27'),
(232, 116, 5, '3bQOjEexkDGuEQP', '65D998', '2026-10-09 13:43:27'),
(233, 117, 6, 'MdobYzB1oPIShde', 'E27F30', '2026-10-09 13:43:27'),
(234, 117, 7, 'DPzYP7nHLnFx1jG', '7862C8', '2026-10-09 13:43:27'),
(235, 118, 3, 'zgVYfak9PSNYV5q', '2B7383', '2026-10-09 13:43:27'),
(236, 118, 4, 'QZUEX4hBDjbx3x8', '0B0EDB', '2026-10-09 13:43:27'),
(237, 119, 5, '154bgwAIJIhXYgt', '08D41F', '2026-10-09 13:43:27'),
(238, 119, 6, 'GKheKpiQfGGtswX', '035373', '2026-10-09 13:43:27'),
(239, 120, 7, 'ppLADdnLCkJgDi2', '03D965', '2026-10-09 13:43:27'),
(240, 120, 3, '5gZ2GjjKHlANN93', '1CCD64', '2026-10-09 13:43:27'),
(241, 121, 4, 'T9hA0aojZ0hVVTy', 'BDD9AF', '2026-10-09 13:43:27'),
(242, 121, 5, 'ksHNbzhFt69IPW2', 'DF6156', '2026-10-09 13:43:27'),
(243, 122, 6, 'XcyAtfnqIhQ6Av5', '6A7337', '2026-10-09 13:43:27'),
(244, 122, 7, 'FnP4J8iKG75gzOt', 'DDEDE0', '2026-10-09 13:43:27'),
(245, 123, 3, 'rVMqoxfBYEywPBv', '6B1E56', '2026-10-09 13:43:27'),
(246, 123, 4, 'Chdt1HdkHyJuz0o', '122D03', '2026-10-09 13:43:27'),
(247, 124, 5, 'RgTxcuxE8oHVHFU', 'E2EC3D', '2026-10-09 13:43:27'),
(248, 124, 6, 'axAL9gaSLw9px9M', '9C5BE5', '2026-10-09 13:43:27'),
(249, 125, 7, 'Sx1tnMWLdulFhHW', '83B643', '2026-10-09 13:43:27'),
(250, 125, 3, 'Wwd2fnqLrZY8BP3', '85BF7A', '2026-10-09 13:43:27'),
(251, 126, 4, 'xzfsKRgfzo1qvcu', '683F10', '2026-10-09 13:43:27'),
(252, 126, 5, 'j0jYsPsdWFdzNfJ', '096B82', '2026-10-09 13:43:27'),
(253, 127, 6, 'i7vOTbN7RWnLIa0', '0B8156', '2026-10-09 13:43:27'),
(254, 127, 7, 'VEAvRO660elYfCR', '5B74B4', '2026-10-09 13:43:27'),
(255, 128, 3, 'WiyWCRBZhCu5VUe', '7B373F', '2026-10-09 13:43:27'),
(256, 128, 4, '1h91wQ1JThShztS', 'F20558', '2026-10-09 13:43:27'),
(257, 129, 5, '9PJh73ngAuIi18h', 'B768A2', '2026-10-09 13:43:27'),
(258, 129, 6, 'j3rEAc5B7ymRS7F', 'F3F328', '2026-10-09 13:43:27'),
(259, 130, 7, 'FBSZyGXEgJV2kXL', '3005A6', '2026-10-09 13:43:27'),
(260, 130, 3, 'umaw0kPwyLZHRyC', 'DFF01A', '2026-10-09 13:43:27'),
(261, 131, 4, 'KL1DwXLjETzufSF', 'E03600', '2026-10-09 13:43:27'),
(262, 131, 5, 'oOqwUAKcq6eZ0qy', '9806B2', '2026-10-09 13:43:27'),
(263, 132, 6, 'pTnB6NeJlA6HDyF', 'C33FBC', '2026-10-09 13:43:27'),
(264, 132, 7, 'holWNgRtG2jcSwK', '6026D5', '2026-10-09 13:43:27'),
(265, 133, 3, 'kJFvFjC8WwZtgpY', '020326', '2026-10-09 13:43:27'),
(266, 133, 4, 'jnm3IVNwhkWmLk5', 'E65841', '2026-10-09 13:43:27'),
(267, 134, 5, '7xSuxg8YTZsM21U', '838BE1', '2026-10-09 13:43:27'),
(268, 134, 6, 'qhpwblI4qQssqJi', '6908BA', '2026-10-09 13:43:27'),
(269, 135, 7, 'qFerbsYr8Gj3yk0', '6155F2', '2026-10-09 13:43:27'),
(270, 135, 3, '3I2iNfIZUkIWQS6', '359531', '2026-10-09 13:43:27'),
(271, 136, 4, 'LXOqtdB7XxPYIoE', '8AB5EF', '2026-10-09 13:43:27'),
(272, 136, 5, 'CRxwUn8OGrKUw4o', '8CBD33', '2026-10-09 13:43:27'),
(273, 137, 6, 'e8JhK87QVet5ag7', '844031', '2026-10-09 13:43:27'),
(274, 137, 7, 'K9hmxtw3jd8QQej', '8513E2', '2026-10-09 13:43:27'),
(275, 138, 3, 'bAKj5R2Y6HIeBHR', '0792F5', '2026-10-09 13:43:27'),
(276, 138, 4, 'lfHSwNF7m4TgAiF', '0BB205', '2026-10-09 13:43:27'),
(277, 139, 5, 'mfSFbJ85Jfi5tqv', 'AD7DD5', '2026-10-09 13:43:27'),
(278, 139, 6, 'oSr8jI837j2B7Yb', '733036', '2026-10-09 13:43:27'),
(279, 140, 7, 'MFYLRKN5Nu7kfXH', '8ED207', '2026-10-09 13:43:27'),
(280, 140, 3, 'k96cght3t9bAcj1', 'C498B2', '2026-10-09 13:43:27'),
(281, 141, 4, 'lSMH2LXWQZfaxe9', '43F210', '2026-10-09 13:43:27'),
(282, 141, 5, 'Ynz1oAwvowza5Xp', 'D4D4EF', '2026-10-09 13:43:27'),
(283, 142, 6, 'qdLxHUvHRwDPp74', '81206C', '2026-10-09 13:43:27'),
(284, 142, 7, 'AlmjnqCEoY6vlpR', 'AB3DE2', '2026-10-09 13:43:27'),
(285, 143, 3, 'PNqMHKqK4bltoet', '82C535', '2026-10-09 13:43:27'),
(286, 143, 4, 'GvVUnRcYpIffRWG', '503BF8', '2026-10-09 13:43:27'),
(287, 144, 5, 'pCncAJixQwe6e1y', '7CB38E', '2026-10-09 13:43:27'),
(288, 144, 6, 'iAYQYovYny6sJL8', 'E9EBC6', '2026-10-09 13:43:27'),
(289, 145, 7, 'VeE06adFcy9eB6k', 'F9F7D7', '2026-10-09 13:43:27'),
(290, 145, 3, 'jenk4F9o7uvi7ij', 'EE6BA0', '2026-10-09 13:43:27'),
(291, 146, 4, 'ZTu8cmpiSRp42U4', 'E2AD21', '2026-10-09 13:43:27'),
(292, 146, 5, '8QDxxUh7rj83elU', '643CE4', '2026-10-09 13:43:27'),
(293, 147, 6, 'wRdhtulLhrHHI0K', 'FF0B5B', '2026-10-09 13:43:27'),
(294, 147, 7, 'CWZHq8ffPobe6tW', '3EB4C8', '2026-10-09 13:43:27'),
(295, 148, 3, '77RGlk9vOKgsEY5', 'AB63CE', '2026-10-09 13:43:27'),
(296, 148, 4, 'MDwM2FDcmj8ERbC', 'B44A99', '2026-10-09 13:43:27'),
(297, 149, 5, 'WLzIdskclzV0n9b', '2284ED', '2026-10-09 13:43:27'),
(298, 149, 6, 'boBZ9FNPeDblvak', 'B2A183', '2026-10-09 13:43:27'),
(299, 150, 7, 'tcvq2NJxSEqNVuk', '7EFEC2', '2026-10-09 13:43:27'),
(300, 150, 3, 'wj4LLNABILDqv86', '562D3D', '2026-10-09 13:43:27'),
(301, 151, 4, 'FoR7N254QkDGJ6s', '197AA8', '2026-10-09 13:43:27'),
(302, 151, 5, 'Wk7UupJLzkS8vsO', 'C5D40A', '2026-10-09 13:43:27'),
(303, 152, 6, 'gORawEJhFV7ZGPy', '70FE4A', '2026-10-09 13:43:27'),
(304, 152, 7, 'RaQFzrFK2OKDdfu', '5105D2', '2026-10-09 13:43:27'),
(305, 153, 3, 'FOEdPjbrICdfrZd', 'D4A012', '2026-10-09 13:43:27'),
(306, 153, 4, 'pL1zZcqm5OGgBwJ', '24E5DA', '2026-10-09 13:43:27'),
(307, 154, 5, 'd8eF2Ejsu1QGGv7', 'D97944', '2026-10-09 13:43:27'),
(308, 154, 6, 'mPnS1CZtQ6iRpZU', '37C801', '2026-10-09 13:43:27'),
(309, 155, 7, 'TrZtZ4lh0EtTpc6', 'B00C6C', '2026-10-09 13:43:27'),
(310, 155, 3, 'Zb9GQvEYPNR6z78', 'A71E67', '2026-10-09 13:43:27'),
(311, 156, 4, 'P3eQkhqs3ytqlNS', '764020', '2026-10-09 13:43:27'),
(312, 156, 5, 'XWqTNPiVUQdB3AX', 'CCA6E7', '2026-10-09 13:43:27'),
(313, 157, 6, 'zYW3aKq8FO7FoyT', 'E5904F', '2026-10-09 13:43:27'),
(314, 157, 7, 'wcb4kFYooPNXhSj', '56B0AB', '2026-10-09 13:43:27'),
(315, 158, 3, 'HBuDrSlbPrRX8gv', 'DCF6F5', '2026-10-09 13:43:27'),
(316, 158, 4, 'v7d6bsI8LNt9DXd', 'DC036A', '2026-10-09 13:43:27'),
(317, 159, 5, 'vgrnHFecg3TIdEW', '3EADAA', '2026-10-09 13:43:27'),
(318, 159, 6, 'VHpsm7LxpBuzevd', '7AF685', '2026-10-09 13:43:27'),
(319, 160, 7, '9wsH382OIAnA6pY', '520357', '2026-10-09 13:43:27'),
(320, 160, 3, 'E69fhBBERAWOJZP', 'B3162B', '2026-10-09 13:43:27'),
(321, 161, 4, '78G58qLIAaHfmlX', '9D25E0', '2026-10-09 13:43:27'),
(322, 161, 5, 'dNjlJrYULU7urXZ', 'C6FAF2', '2026-10-09 13:43:27'),
(323, 162, 6, 'PcTdDdBg8Em9q45', '1E23A2', '2026-10-09 13:43:27'),
(324, 162, 7, 'dJearDSNC3iBFKY', '2E3FBB', '2026-10-09 13:43:27'),
(325, 163, 3, 'Vpz0PpR3NAcfTKi', 'ED696F', '2026-10-09 13:43:27'),
(326, 163, 4, 'pdKEzbyeVzUDNgn', '4DECA0', '2026-10-09 13:43:27'),
(327, 164, 5, '9p2VFL3u7Ohvtbo', '84E9A8', '2026-10-09 13:43:27'),
(328, 164, 6, '13UGKAVz34mqcYf', '72838E', '2026-10-09 13:43:27'),
(329, 165, 7, 'TrCnxQBnCBunNbA', '62601E', '2026-10-09 13:43:27'),
(330, 165, 3, '3tNXfDVEO4JDQyR', '4894A1', '2026-10-09 13:43:27'),
(331, 166, 4, '5GZY7z4QeVosoUM', '69340C', '2026-10-09 13:43:27'),
(332, 166, 5, '8MPQDBnPtoMXfIL', 'D20D89', '2026-10-09 13:43:27'),
(333, 167, 6, 'UvKTzb1AwXBqfNy', '26DF7F', '2026-10-09 13:43:27'),
(334, 167, 7, 'o3zt9mV6BdFLd0n', '2B6AEF', '2026-10-09 13:43:27'),
(335, 168, 3, '1PzeLTTWvVxLEqq', '7DA5DC', '2026-10-09 13:43:27'),
(336, 168, 4, 'TRJAIkbiWXLuZUG', '484E2A', '2026-10-09 13:43:27'),
(337, 169, 5, '8brWKvH9Fuk7OY5', 'D7FD2B', '2026-10-09 13:43:27'),
(338, 169, 6, 'FQFs5Z9ARjgMdDD', '6C9FE7', '2026-10-09 13:43:27'),
(339, 170, 7, 'HJCKb9swBWdeatI', 'AB4369', '2026-10-09 13:43:27'),
(340, 170, 3, 'SkSx1nyTrjwLIGb', '293060', '2026-10-09 13:43:27'),
(341, 171, 4, 'IxzQzjYtO317Npn', 'FE7A41', '2026-10-09 13:43:27'),
(342, 171, 5, 'lbh6fOYbVmqbFdS', 'E935F0', '2026-10-09 13:43:27'),
(343, 172, 6, 'LbQ0s3vnNTxSuvZ', '664F7E', '2026-10-09 13:43:27'),
(344, 172, 7, '45n2ESubC6ZYKsM', 'A4781B', '2026-10-09 13:43:27'),
(345, 173, 3, 'GwoJoMNujP96vYC', '39EF5F', '2026-10-09 13:43:27'),
(346, 173, 4, '4Bl0l6LRWkEwMTw', '219645', '2026-10-09 13:43:27'),
(347, 174, 5, 'nX4u32oExdoFTQd', 'FACFF9', '2026-10-09 13:43:27'),
(348, 174, 6, '2SVeX1RI8LbgucL', 'D66CCB', '2026-10-09 13:43:27'),
(349, 175, 7, 'wWFMI3yeYgAb6SN', '1FB2BD', '2026-10-09 13:43:27'),
(350, 175, 3, 'lJrcQjSRudDXsoJ', '92F2AB', '2026-10-09 13:43:27'),
(351, 176, 4, 'bwpxap7stqabxtA', '140AE9', '2026-10-09 13:43:27'),
(352, 176, 5, 'Llrlhk2gERGmtI4', 'FD78EC', '2026-10-09 13:43:27'),
(353, 177, 6, '4W3NZQCSTGpA0yx', 'E91F1E', '2026-10-09 13:43:27'),
(354, 177, 7, 'GqDCHKIYZ52osbs', '019102', '2026-10-09 13:43:27'),
(355, 178, 3, 'tzcPYcNDsHmx371', 'A6B962', '2026-10-09 13:43:27'),
(356, 178, 4, 'JRDSxV8DfzGJo4L', '7AAC24', '2026-10-09 13:43:27'),
(357, 179, 5, 'P631mehpIvIBGJt', '485C2A', '2026-10-09 13:43:27'),
(358, 179, 6, 'c3sHw9eIha3jZyT', '3B2EFC', '2026-10-09 13:43:27'),
(359, 180, 7, 'OWhCJ85BLWILdLT', '510237', '2026-10-09 13:43:27'),
(360, 180, 3, 'leDV5pRFn7CPIZv', 'CCBEA4', '2026-10-09 13:43:27'),
(361, 181, 4, 'K6ONbaoUQ7nMepW', 'B19D94', '2026-10-09 13:43:27'),
(362, 181, 5, 'tvl95JHgOlqm0YU', '348280', '2026-10-09 13:43:27'),
(363, 182, 6, 'oWkdwcUZTiYmObV', '7C6E97', '2026-10-09 13:43:27'),
(364, 182, 7, 'k4EP9uZq50VluOh', 'D9C8D6', '2026-10-09 13:43:27'),
(365, 183, 3, 'Na7Rc3Kty40QqyT', 'CA01F5', '2026-10-09 13:43:27'),
(366, 183, 4, 'PlAFP9cpLrr6mRf', '95D22A', '2026-10-09 13:43:27'),
(367, 184, 5, 'eqlSpys72QShOQP', '5EF2DE', '2026-10-09 13:43:27'),
(368, 184, 6, 'OSy7TuFadAFLyhH', '5C2680', '2026-10-09 13:43:27'),
(369, 185, 7, 'qdhbxMxJvyj8LP6', 'E2C732', '2026-10-09 13:43:27'),
(370, 185, 3, 'MlnGaFQXPKOpCmF', '40709E', '2026-10-09 13:43:27'),
(371, 186, 4, 'UceI39cimyDo2BN', 'DC9F24', '2026-10-09 13:43:27'),
(372, 186, 5, 'yVkWxU4dw0ejrkN', '8DE798', '2026-10-09 13:43:27'),
(373, 187, 6, 'c5bp4PyjfTci2vM', 'A2A4CB', '2026-10-09 13:43:27'),
(374, 187, 7, '6ZcLhoslmChBmeO', 'AA658A', '2026-10-09 13:43:27'),
(375, 188, 3, 'Hkek0IYyAjyKVGg', '38801F', '2026-10-09 13:43:27'),
(376, 188, 4, 'yaEtcNbmZv7aB4Y', '16E968', '2026-10-09 13:43:27'),
(377, 189, 5, 'L2zsIs8QikyZT4x', '046796', '2026-10-09 13:43:27'),
(378, 189, 6, '7Tg6PcqstspWYgS', 'CC3A7C', '2026-10-09 13:43:27'),
(379, 190, 7, 'U7PlOz32vWqhJhV', '7BE616', '2026-10-09 13:43:27'),
(380, 190, 3, 'A3RxLMR9K54K44r', 'B28DEC', '2026-10-09 13:43:27'),
(381, 191, 4, 'o1EPr9KjqzFKfiX', 'AE40E1', '2026-10-09 13:43:27'),
(382, 191, 5, 'XPdBOLrnu9MymrC', '1074DF', '2026-10-09 13:43:27'),
(383, 192, 6, 'Q23bqlxGSMmI2qm', '57AD74', '2026-10-09 13:43:27'),
(384, 192, 7, 'yJMvUahaSaOvPrE', '2B8B13', '2026-10-09 13:43:27'),
(385, 193, 3, 'GObeBT6oZElUD2E', '16D2F8', '2026-10-09 13:43:27'),
(386, 193, 4, '7RAruJzpuUVYDIR', '81D8FB', '2026-10-09 13:43:27'),
(387, 194, 5, 'Nj6YP99miNMkRcA', '811732', '2026-10-09 13:43:27'),
(388, 194, 6, 'A2lIUmKRRw9Pdxg', '57D385', '2026-10-09 13:43:27'),
(389, 195, 7, '7ciDR0qRqJD21x8', '463335', '2026-10-09 13:43:27'),
(390, 195, 3, 'hdPPbEogbLk2ekI', '820A64', '2026-10-09 13:43:27'),
(391, 196, 4, 'wifMS03w6hxQPUx', 'C8F798', '2026-10-09 13:43:27'),
(392, 196, 5, '4BJOLp3dRIusCXs', 'C1C1A4', '2026-10-09 13:43:27'),
(393, 197, 6, 'OBDnaCE2qEM6GkG', '1F5023', '2026-10-09 13:43:27'),
(394, 197, 7, 'rdIixMxRg9YUseD', 'D643A4', '2026-10-09 13:43:27'),
(395, 198, 3, 'MGAZrz96RE7zRE2', 'A1AE2C', '2026-10-09 13:43:27'),
(396, 198, 4, 'wfhcSzIf9R9jCjK', 'DEA251', '2026-10-09 13:43:27'),
(397, 199, 5, 'BgMoWjCPstxy46n', '4A881F', '2026-10-09 13:43:27'),
(398, 199, 6, 'Uaa4kEjikih44VU', '41CDE2', '2026-10-09 13:43:27'),
(399, 200, 7, 'eKRjnvClMds7dvT', '885AE8', '2026-10-09 13:43:27'),
(400, 200, 3, 'jBXegJcPvEz56YW', '62CAD5', '2026-10-09 13:43:27'),
(401, 201, 4, 'n1c6MlEFtt6AnXP', '91FEFD', '2026-10-09 13:43:27'),
(402, 201, 5, '9eA7k8DNludUA57', 'CC6321', '2026-10-09 13:43:27'),
(403, 202, 6, 'Yc0Gpi2IG8I3spk', '2ADB84', '2026-10-09 13:43:27'),
(404, 202, 7, 'JHu3kMVqWpvRA3S', '240382', '2026-10-09 13:43:27'),
(405, 203, 3, '7UoDehGgokp0AF2', '24D705', '2026-10-09 13:43:27'),
(406, 203, 4, 'PFxmxeloMMpifSG', 'F1793B', '2026-10-09 13:43:27'),
(407, 204, 5, 'MHNX1MY4YBApPx6', '7FDC73', '2026-10-09 13:43:27'),
(408, 204, 6, 'AYxhPqwDwJ2rZSR', '25186C', '2026-10-09 13:43:27'),
(409, 205, 7, 'j1syRPcqyuKgZl6', '247604', '2026-10-09 13:43:27'),
(410, 205, 3, '6tLyOhSjOH5OfIq', '19AECD', '2026-10-09 13:43:27'),
(411, 206, 4, 'XWFog4ewSE8mZs7', 'C380E7', '2026-10-09 13:43:27'),
(412, 206, 5, 'BZrtUEbnOKZXuFm', 'DA1E54', '2026-10-09 13:43:27'),
(413, 207, 6, 'ahAefYVMJapDDMF', '4FA433', '2026-10-09 13:43:27'),
(414, 207, 7, 'uucHACwqixN7W3R', '8E37E1', '2026-10-09 13:43:27'),
(415, 208, 3, 'KhivZOflJPgGflA', 'D0E91C', '2026-10-09 13:43:27'),
(416, 208, 4, 'NktuKs5s9fWDPcE', '4D3EB8', '2026-10-09 13:43:27'),
(417, 209, 5, 'iXuQhkHH3AZGVT5', '3C43CC', '2026-10-09 13:43:27'),
(418, 209, 6, 'SMK0YW0Cf0jVd3k', 'D51A96', '2026-10-09 13:43:27'),
(419, 210, 7, '99XthCiDkKKrOXN', '97A9C8', '2026-10-09 13:43:27'),
(420, 210, 3, 'vg2vZAaFJyf54ne', '38440A', '2026-10-09 13:43:27'),
(421, 211, 4, 'wrPXQLWQlAvHPnB', 'B18FE1', '2026-10-09 13:43:27'),
(422, 211, 5, 'DcqdRDgJiMmKIIL', '00E78E', '2026-10-09 13:43:27'),
(423, 212, 6, 'Fa9n1PyOkE0QClS', 'CF7F96', '2026-10-09 13:43:27'),
(424, 212, 7, 'W30F7LnPhxkBo65', 'E654A5', '2026-10-09 13:43:27'),
(425, 213, 3, 'f6aE1i6wfpsP2UI', '12309F', '2026-10-09 13:43:27'),
(426, 213, 4, 'XwB9DbDXxYDGR8T', '77292E', '2026-10-09 13:43:27'),
(427, 214, 5, '4uKSjjcHyKw7cJf', '4C5707', '2026-10-09 13:43:27'),
(428, 214, 6, '5BQ8o1wbfuoxhtY', '8A177B', '2026-10-09 13:43:27'),
(429, 215, 7, 'idLR1NyvllgvaCW', 'A5F239', '2026-10-09 13:43:27'),
(430, 215, 3, 'XolU0Y8fmmyuEXf', '4294B3', '2026-10-09 13:43:27'),
(431, 216, 4, 'V1tcCFwfEgY9q7Z', 'E1ED7E', '2026-10-09 13:43:27'),
(432, 216, 5, 'e6tMv9H8gk2vm7Z', '3D6D76', '2026-10-09 13:43:27'),
(433, 217, 6, 'ohDt5Ce1LRunf5A', '169B3B', '2026-10-09 13:43:27'),
(434, 217, 7, '3ZGcdss6sZAz8eM', '127BA2', '2026-10-09 13:43:27'),
(435, 218, 3, '20AeApzUMvCoFeX', 'F83CA8', '2026-10-09 13:43:27'),
(436, 218, 4, 'dtArIsz7KIsxbDR', '93F8BE', '2026-10-09 13:43:27'),
(437, 219, 5, 'cvLFYyfrNdasWtk', '6BFCB6', '2026-10-09 13:43:27'),
(438, 219, 6, 'hpbZEMbU4bxaCIH', 'B0E07E', '2026-10-09 13:43:27'),
(439, 220, 7, 'kbAgzY1JPFgwyWr', '385EF2', '2026-10-09 13:43:27'),
(440, 220, 3, 'GyY91S5YUjRtD9I', '047720', '2026-10-09 13:43:27'),
(441, 221, 4, '5L1HH026d1W0NIM', 'BAF891', '2026-10-09 13:43:27'),
(442, 221, 5, 'J64dMEiya8Lk5Kr', '040224', '2026-10-09 13:43:27'),
(443, 222, 6, 'j5WWFhVOt04Bavo', '0B3818', '2026-10-09 13:43:27'),
(444, 222, 7, '5Uy4SXXr9fATDU7', '27BB81', '2026-10-09 13:43:27'),
(445, 223, 3, 'dL7SHecCEpvkgL4', '7BD52C', '2026-10-09 13:43:27'),
(446, 223, 4, 'y7DhZCirJRGhlvy', 'A9D7F0', '2026-10-09 13:43:27'),
(447, 224, 5, 'AGEHBiMt8b7V621', 'C1AB23', '2026-10-09 13:43:27'),
(448, 224, 6, 'HoTpmD6PEMTwQst', '07C9E7', '2026-10-09 13:43:27'),
(449, 225, 7, 'Pbif7nU818cQpgp', '1AC85F', '2026-10-09 13:43:27'),
(450, 225, 3, 'hYf53qJgC9r6TLE', '6E9CEA', '2026-10-09 13:43:27'),
(451, 226, 4, 'iVwX6GWr9HMQSuV', 'BA4C42', '2026-10-09 13:43:27'),
(452, 226, 5, 'Oijq8nloV9h8c7S', '8A207D', '2026-10-09 13:43:27'),
(453, 227, 6, '1A2P0vKRe4U71V1', 'C19BCD', '2026-10-09 13:43:27'),
(454, 227, 7, 'dczdGUWFd5LRC2R', 'F6CA26', '2026-10-09 13:43:27'),
(455, 228, 3, 'mQuSBxdOeW5yUTZ', '15E1B3', '2026-10-09 13:43:27'),
(456, 228, 4, 'zD8njCCR0JTgkaz', 'F27D6D', '2026-10-09 13:43:27'),
(457, 229, 5, '6p1oio9A0SL6iRZ', 'FBF87B', '2026-10-09 13:43:27'),
(458, 229, 6, 'bQ3TMlUtNlwfvOe', '17418A', '2026-10-09 13:43:27'),
(459, 230, 7, 'wQd2RJ6dQDMFZe9', '0CAB3B', '2026-10-09 13:43:27'),
(460, 230, 3, '600DDXaMNMOk31N', 'E8913A', '2026-10-09 13:43:27'),
(461, 231, 4, 'xxdaP1uNFFLm2cX', '882A50', '2026-10-09 13:43:27'),
(462, 231, 5, 'MnD55OzTaJu6wdK', '6AD3F3', '2026-10-09 13:43:27'),
(463, 232, 6, 'zureS4gKtVzVhfM', '977168', '2026-10-09 13:43:27'),
(464, 232, 7, 'GBwZcvNRmKHtoua', 'CA8E24', '2026-10-09 13:43:27'),
(465, 233, 3, 'HtA5SsvF2HNrSIw', '15F9D9', '2026-10-09 13:43:27'),
(466, 233, 4, 'eAw5s80XXZSMi3t', 'E67A87', '2026-10-09 13:43:27'),
(467, 234, 5, 'VydwipVg11IXNk0', 'DA9FFD', '2026-10-09 13:43:27'),
(468, 234, 6, 'KgNCMDiy9uG9rdC', 'A5D5BE', '2026-10-09 13:43:27'),
(469, 235, 7, 'y0eVQbqgnktDMBu', 'BE9CFF', '2026-10-09 13:43:27'),
(470, 235, 3, '2Q5Jn4V6Tq50wfM', 'B05BB4', '2026-10-09 13:43:27'),
(471, 236, 4, 'LZeEgG8SioTUHLa', '60003A', '2026-10-09 13:43:27'),
(472, 236, 5, '0Yid24X0UF2CFbC', '0AC4B5', '2026-10-09 13:43:27'),
(473, 237, 6, 'SrcPHa7DRhvUlSA', '115316', '2026-10-09 13:43:27'),
(474, 237, 7, 'vUX1LiAGH1r3sS4', '8F4DFE', '2026-10-09 13:43:27'),
(475, 238, 3, 'swfXzxnm6ag9fWX', 'A6CA3A', '2026-10-09 13:43:27'),
(476, 238, 4, 'LFdEk6dTNvNy9sr', 'AB80D3', '2026-10-09 13:43:27'),
(477, 239, 5, 'ofobj2bkFLAAxJ8', '3836D2', '2026-10-09 13:43:27'),
(478, 239, 6, '4ut0mIBgDbwMN3G', 'F8FFAE', '2026-10-09 13:43:27'),
(479, 240, 7, 'dpSiouR21ZUmpsj', '1C5B27', '2026-10-09 13:43:27'),
(480, 240, 3, 'G9F6g7nIFd0x26n', 'F5B30C', '2026-10-09 13:43:27'),
(481, 241, 4, 'eksRca46w3f3wcn', 'B04972', '2026-10-09 13:43:27'),
(482, 241, 5, '8BpN2QogwItdiCg', 'E3BD8B', '2026-10-09 13:43:27'),
(483, 242, 6, 'ZVqC0hpKz0YqaIJ', 'C3703B', '2026-10-09 13:43:27'),
(484, 242, 7, 'yIpTC8jSFomhE2s', '5A1C12', '2026-10-09 13:43:27'),
(485, 243, 3, 'oJfGSwA3dHhd7O2', 'E22274', '2026-10-09 13:43:27'),
(486, 243, 4, 'D4UypkeUC8Jnapi', '72DC0B', '2026-10-09 13:43:27'),
(487, 244, 5, 'EfwZ2M1EAh9Pais', 'E96B27', '2026-10-09 13:43:27'),
(488, 244, 6, 'ibMqP5Z0MiLtCjz', 'CA4665', '2026-10-09 13:43:27'),
(489, 245, 7, 'FHbO3kR4ZQF46l1', 'B8227B', '2026-10-09 13:43:27'),
(490, 245, 3, 'F1UZ1nuwmdCWDEC', 'E3E7AF', '2026-10-09 13:43:27'),
(491, 246, 4, 'isrBX39sWm4X74r', 'C2553E', '2026-10-09 13:43:27'),
(492, 246, 5, 'tNJeR48KGNjJKIe', '3C2165', '2026-10-09 13:43:27'),
(493, 247, 6, 'xDfWAE0nVf2yDGC', '52C52F', '2026-10-09 13:43:27'),
(494, 247, 7, 'Yd8YhKNA0jRDUei', '9AE302', '2026-10-09 13:43:27'),
(495, 248, 3, 'hGfPBgig0eNe3CJ', '0E9C1C', '2026-10-09 13:43:27'),
(496, 248, 4, 'Rk0r61NL8PKOIdb', 'CE9482', '2026-10-09 13:43:27'),
(497, 249, 5, 'mwBg2V8iLeqkcnJ', '33DCD3', '2026-10-09 13:43:27'),
(498, 249, 6, 'wA27GnEnnbAbfZ0', '3F768A', '2026-10-09 13:43:27'),
(499, 250, 7, '3zjPawKvplNm6VH', '700354', '2026-10-09 13:43:27'),
(500, 250, 3, 'rUMJsqWmqV3ZRn5', '9A18D2', '2026-10-09 13:43:27'),
(501, 251, 4, 'Jwk9JLbqYPctUhX', 'EF3EF6', '2026-10-09 13:43:27'),
(502, 251, 5, 'cLNppegmXRj5WDr', '5A459C', '2026-10-09 13:43:27'),
(503, 252, 6, 'mx47a1O1UlML7pN', 'BD70DF', '2026-10-09 13:43:27'),
(504, 252, 7, 'oLNugyMKspPz3kU', '307E99', '2026-10-09 13:43:27'),
(505, 253, 3, '3oQbpxhBi2ZJsH4', '2BE459', '2026-10-09 13:43:27'),
(506, 253, 4, 'M0JcRkJYJMpshKC', 'EEB9E6', '2026-10-09 13:43:27'),
(507, 254, 5, 't4g87sbKzH7DEl9', '8A61CE', '2026-10-09 13:43:27'),
(508, 254, 6, 'YNfSoRr0mamQflH', 'E02E2F', '2026-10-09 13:43:27'),
(509, 255, 7, 'TlLPRMYNYEENjsG', 'F1E131', '2026-10-09 13:43:27'),
(510, 255, 3, 'DHSHnrUgL7tNrJW', '6D3425', '2026-10-09 13:43:27'),
(511, 256, 4, 'XnstxWBFV5UJlw9', 'D53143', '2026-10-09 13:43:27'),
(512, 256, 5, 'jGFHvNkyCfhbuLW', 'C1A034', '2026-10-09 13:43:27'),
(513, 257, 6, 'T2NoYXBVFM1ORJx', 'B58879', '2026-10-09 13:43:27'),
(514, 257, 7, 'Q2Jrf3RJTdBEUEV', 'DF8DF0', '2026-10-09 13:43:27'),
(515, 258, 3, 'kzGNwtkb4jlZTlk', '8FBC4B', '2026-10-09 13:43:27'),
(516, 258, 4, 'KHosfP2CaJm66Ce', '3884BF', '2026-10-09 13:43:27'),
(517, 259, 5, 'OYDk2wxCs3YhNIE', '09ACBE', '2026-10-09 13:43:27'),
(518, 259, 6, '0JaYKMBum9MRrvJ', 'B1DFD3', '2026-10-09 13:43:27'),
(519, 260, 7, 'G3Lc6PpFwsFkCon', 'D3A0F7', '2026-10-09 13:43:27'),
(520, 260, 3, 'CoBwM4rDNOEOY7Z', '013B32', '2026-10-09 13:43:27'),
(521, 261, 4, 'lpNRITvxqBTBFRq', 'EBFEC4', '2026-10-09 13:43:27'),
(522, 261, 5, 'M3Nqy3CzzBKjH6J', '9BE974', '2026-10-09 13:43:27'),
(523, 262, 6, 'BJo8jVmfwhaHd30', 'B6E338', '2026-10-09 13:43:27'),
(524, 262, 7, '6rbYl7Fg1Db9kua', '916D62', '2026-10-09 13:43:27'),
(525, 263, 3, 'RdzuEF09NPU2pLg', 'A17D32', '2026-10-09 13:43:27'),
(526, 263, 4, '6cRMpExxEUhA7BE', 'F2202C', '2026-10-09 13:43:27'),
(527, 264, 5, 'omkFWZFroLdfNpd', '151661', '2026-10-09 13:43:27'),
(528, 264, 6, 'lvGzSgoaS7LqW4c', '2AF34D', '2026-10-09 13:43:27'),
(529, 265, 7, 'vpEDmGOlqfVPg2c', '4ABD75', '2026-10-09 13:43:27'),
(530, 265, 3, 'hfcIbm5qYXLCujD', 'C5F656', '2026-10-09 13:43:27'),
(531, 266, 4, 'R3JNoCTImSW1BYH', 'B93DA9', '2026-10-09 13:43:27'),
(532, 266, 5, 'pbX0g2ifGolNJqs', '1CE433', '2026-10-09 13:43:27'),
(533, 267, 6, 'a8xB60U8RCqXaFz', 'D4DC23', '2026-10-09 13:43:27'),
(534, 267, 7, 'qhzQX6uSAueH1w2', 'ED3D97', '2026-10-09 13:43:27'),
(535, 268, 3, 'zoXwaYEtG1jDULq', 'A1CD19', '2026-10-09 13:43:27'),
(536, 268, 4, '4zbpuMHBTRIBHYx', 'FA0BA0', '2026-10-09 13:43:27'),
(537, 269, 5, 'JTgFFMqWtB8MEfV', 'ED8113', '2026-10-09 13:43:27'),
(538, 269, 6, 'wjKO5hzo2iVbi6J', '79F986', '2026-10-09 13:43:27'),
(539, 270, 7, '9txUaWUFQkcJXDe', '930325', '2026-10-09 13:43:27'),
(540, 270, 3, 'CobXGXZoDGbZKMl', '33EB23', '2026-10-09 13:43:27'),
(541, 271, 4, 'HHloeXmsHYMFDAO', '9ED9DA', '2026-10-09 13:43:27'),
(542, 271, 5, 'OKLPEAD11Ix4mf0', '61F5EC', '2026-10-09 13:43:27'),
(543, 272, 6, '3X5S5JHpLgeQspO', '2D35C5', '2026-10-09 13:43:27'),
(544, 272, 7, 'NjJBMwB5plt5Sa4', '2112AB', '2026-10-09 13:43:27'),
(545, 273, 3, 'iuDuGCeBKO5WbXJ', '2E1834', '2026-10-09 13:43:27'),
(546, 273, 4, 'Z4ULACRCHPsun1r', '4AB8F9', '2026-10-09 13:43:27'),
(547, 274, 5, 'AoJZHBxraZrPEI8', 'EBA668', '2026-10-09 13:43:27'),
(548, 274, 6, 'Yie5eYRrYbP4je8', 'D048A9', '2026-10-09 13:43:27'),
(549, 275, 7, 'tw8PRH0N18l5G5g', 'E2AEFB', '2026-10-09 13:43:27'),
(550, 275, 3, 'WyoFv0VsQQ7jCqX', 'AC2E96', '2026-10-09 13:43:27'),
(551, 276, 4, 'dLMLQTLAE7yUeKK', '1C3C2A', '2026-10-09 13:43:27'),
(552, 276, 5, '38lHsVJeM39xRFc', '8FB1B0', '2026-10-09 13:43:27'),
(553, 277, 6, '8vDon3WHOi2MJrq', '8D5EF2', '2026-10-09 13:43:27'),
(554, 277, 7, 'LEpDcwJLAjVqmhy', 'F42C0D', '2026-10-09 13:43:27'),
(555, 278, 3, 'bOHDVSz05iMxQus', '634558', '2026-10-09 13:43:27'),
(556, 278, 4, 'R5wV2Tpm8BRzlfU', '405E8F', '2026-10-09 13:43:27'),
(557, 279, 5, 'hjtyxypvtxpkkzQ', '391764', '2026-10-09 13:43:27'),
(558, 279, 6, 'fsYYwqTlB7n4gTF', 'BD81BC', '2026-10-09 13:43:27'),
(559, 280, 7, '1r6y7CAkLDebxKu', '67684B', '2026-10-09 13:43:27'),
(560, 280, 3, 'zNxaWFeYBaFU1dO', 'DF4619', '2026-10-09 13:43:27'),
(561, 281, 4, 'fj7QupRNjAK9VCp', 'B93B93', '2026-10-09 13:43:27'),
(562, 281, 5, 'rHt29vwupdIVQQ8', '170B5F', '2026-10-09 13:43:27'),
(563, 282, 6, '6f0vOUXF0STR2fN', 'C7BC83', '2026-10-09 13:43:27'),
(564, 282, 7, 'dOlytolAsShxbRH', '758755', '2026-10-09 13:43:27'),
(565, 283, 3, 'WW6kRg7UFfIiRFk', '217520', '2026-10-09 13:43:27'),
(566, 283, 4, 'tBYGGSHtxsbS0cy', '31FDA4', '2026-10-09 13:43:27'),
(567, 284, 5, 'm09gPBHI3jTeD72', '2034C3', '2026-10-09 13:43:27'),
(568, 284, 6, '8qBIiUrMjEgk8PD', '485461', '2026-10-09 13:43:27'),
(569, 285, 7, 'CRIcasKhYWyEusp', '3BDADD', '2026-10-09 13:43:27'),
(570, 285, 3, 'YuHWsvzDaxdScy9', '92AA98', '2026-10-09 13:43:27'),
(571, 286, 4, 'Y4tI8dIZR4gKBYN', '8E5723', '2026-10-09 13:43:27'),
(572, 286, 5, 'OAgP5vCPRn0FFBo', 'CB2B5C', '2026-10-09 13:43:27'),
(573, 287, 6, 'H1dTpVTNkEXNvUG', '844455', '2026-10-09 13:43:27'),
(574, 287, 7, 'XG9VyyzWWCbSDkr', '176C28', '2026-10-09 13:43:27'),
(575, 288, 3, '5JSUj3fGNSDf4Qc', '3676F7', '2026-10-09 13:43:27'),
(576, 288, 4, '7ZNYFsGdA5lum6Y', '95CCA4', '2026-10-09 13:43:27'),
(577, 289, 5, 'FH9c2NT1yP8lE8g', '748818', '2026-10-09 13:43:27'),
(578, 289, 6, 'l3GlDnkDrFl3kuc', '8E556E', '2026-10-09 13:43:27'),
(579, 290, 7, '5PdQnqU8QB7Dj7h', 'E0C0A7', '2026-10-09 13:43:27'),
(580, 290, 3, 'PID9VSVZt9esUfV', '4A51B1', '2026-10-09 13:43:27'),
(581, 291, 4, 'RMdhlVtlcZRNlOW', '2BBA8A', '2026-10-09 13:43:27'),
(582, 291, 5, 'exUUKhOcyAh2ROS', 'F1C90D', '2026-10-09 13:43:27'),
(583, 292, 6, 'oqfX131ySZnyWEa', 'EEC59F', '2026-10-09 13:43:27'),
(584, 292, 7, '1l7u91cVkyUoWCr', 'B332C1', '2026-10-09 13:43:27'),
(585, 293, 3, 'keD2fq6hK0fKVVP', 'EB378A', '2026-10-09 13:43:27'),
(586, 293, 4, 'K12WCGDaDAClOYv', 'AD99CB', '2026-10-09 13:43:27'),
(587, 294, 5, 'LC8irC5F43wXbtM', '1043CD', '2026-10-09 13:43:27'),
(588, 294, 6, 'DN79QJ8UHWokQTC', '0631E1', '2026-10-09 13:43:27'),
(589, 295, 7, '9n2rx6VsJfu8d7Y', 'B6A741', '2026-10-09 13:43:27'),
(590, 295, 3, 'QW71iY1ePr9DbtE', '165592', '2026-10-09 13:43:27'),
(591, 296, 4, '03nOawCBdnbPMNM', '44F690', '2026-10-09 13:43:27'),
(592, 296, 5, 'IIeFJCHftioJjKE', '91547F', '2026-10-09 13:43:27'),
(593, 297, 6, 'qxELRrmMBqxVn8M', '970FCF', '2026-10-09 13:43:27'),
(594, 297, 7, 'GVyZOHN6WtYuwar', '3E6D40', '2026-10-09 13:43:27'),
(595, 298, 3, 'wOiil6gRP8yW6HZ', 'FE90B0', '2026-10-09 13:43:27'),
(596, 298, 4, '2IFvxudphy3utKa', '120D88', '2026-10-09 13:43:27'),
(597, 299, 5, 'BtyJXnC295ftEdP', '0D73BD', '2026-10-09 13:43:27'),
(598, 299, 6, 'sb86vgRNfOfVfDY', '29DF56', '2026-10-09 13:43:27'),
(599, 300, 7, 'k8O6XHwfsXhGeYn', '96DFD3', '2026-10-09 13:43:27'),
(600, 300, 3, 'OEK3kMjLfzBzsU9', '366F47', '2026-10-09 13:43:27'),
(601, 301, 4, 'NdzWhhegE7AopMK', 'F14F05', '2026-10-09 13:43:27'),
(602, 301, 5, 'LnzjwYiJS8xaME0', '260126', '2026-10-09 13:43:27'),
(603, 302, 6, 'VefBOwd7LNCmyDj', 'F89037', '2026-10-09 13:43:27'),
(604, 302, 7, 'aUGweuizGSILnFL', 'A53AFD', '2026-10-09 13:43:27'),
(605, 303, 3, 'XtzS6dE1MCjlzs9', 'C5425A', '2026-10-09 13:43:27'),
(606, 303, 4, 'OcgP6BoSA8eODl9', 'BB34E6', '2026-10-09 13:43:27'),
(607, 304, 5, 'NlEl6IqOOjKoaMm', '550070', '2026-10-09 13:43:27'),
(608, 304, 6, 'pMbISi3tZS2nYtR', '347C01', '2026-10-09 13:43:27'),
(609, 305, 7, 'MJNGOrJ8ozpFfqd', '09E0C1', '2026-10-09 13:43:27'),
(610, 305, 3, 'sLDfP4j9rjC9GNL', 'ED94D8', '2026-10-09 13:43:27'),
(611, 306, 4, 'aByBxltXe1pEbaC', '48ECA4', '2026-10-09 13:43:27'),
(612, 306, 5, 'NEuoU7D4mFZDw6W', 'EA7890', '2026-10-09 13:43:27'),
(613, 307, 6, 'vXhwjViwZl0ABhs', '94A4C1', '2026-10-09 13:43:27'),
(614, 307, 7, 'TbqEFYZcMH6hUxS', 'B63849', '2026-10-09 13:43:27'),
(615, 308, 3, 'EVaSE63MZQ7JDIx', 'F7DF58', '2026-10-09 13:43:27'),
(616, 308, 4, '8HtpmdGKtoTxOFa', '740755', '2026-10-09 13:43:27'),
(617, 309, 5, 'unlNZzFRUEwh7Sy', '8B58CE', '2026-10-09 13:43:27'),
(618, 309, 6, 'vfINCN1NkGOGqS3', 'F54843', '2026-10-09 13:43:27'),
(619, 310, 7, '7Bq02QEZ86encoy', '28EC3F', '2026-10-09 13:43:27'),
(620, 310, 3, '0L7XoMF54kUoL45', '38BDC2', '2026-10-09 13:43:27'),
(621, 311, 4, 'Q7Ofe9dsiNbWFsG', 'E98FEF', '2026-10-09 13:43:27'),
(622, 311, 5, 'tt5jYlHg1OtVr9H', '87D283', '2026-10-09 13:43:27'),
(623, 312, 6, 'UWrtg8lsqRKNuxj', '6A69B2', '2026-10-09 13:43:27'),
(624, 312, 7, 'dfyRD0nh3GcrxfI', 'EB97CE', '2026-10-09 13:43:27'),
(625, 313, 3, 'QZfbV3IXMV4vjF6', '654D67', '2026-10-09 13:43:27'),
(626, 313, 4, '8GdGfYO882jImDc', '57F45F', '2026-10-09 13:43:27'),
(627, 314, 5, 'YpKsQIdMmfLuUSf', '9EF45E', '2026-10-09 13:43:27'),
(628, 314, 6, '4fdulA7vKkLeaPe', '9B5580', '2026-10-09 13:43:27'),
(629, 315, 7, '90OM6iGNSxm2WM2', '1794F5', '2026-10-09 13:43:27'),
(630, 315, 3, 'N16j9RioCnfJ9oa', '4CCA1F', '2026-10-09 13:43:27'),
(631, 316, 4, 'S2wPaA4KihroHEd', '9C0DB5', '2026-10-09 13:43:27'),
(632, 316, 5, 'hXSThNzieHHfds5', '9CF73C', '2026-10-09 13:43:27'),
(633, 317, 6, 'CHICP27zvWwGnpV', '15D21C', '2026-10-09 13:43:27'),
(634, 317, 7, 'YxcnbmwAE1PCN0o', '8AFB6B', '2026-10-09 13:43:27'),
(635, 318, 3, 'EnL2q1ACUqfUDnq', 'A1E752', '2026-10-09 13:43:27'),
(636, 318, 4, 'gsbvbmwKycnp2qR', '9A45DD', '2026-10-09 13:43:27'),
(637, 319, 5, 'lW1jR64aicmauKG', '7DA38E', '2026-10-09 13:43:27'),
(638, 319, 6, 'y1l143ebdb7vlBu', '1AE157', '2026-10-09 13:43:27'),
(639, 320, 7, 'auwNia3KnAudlM2', '4B7A5E', '2026-10-09 13:43:27'),
(640, 320, 3, 'vhtCuoWpgiTuVXw', '675811', '2026-10-09 13:43:27'),
(641, 321, 4, 'e99LOWoHdzIhFr3', 'A4DC6B', '2026-10-09 13:43:27'),
(642, 321, 5, 'lO0HpcaNfc5nQ9Y', 'DEBCF9', '2026-10-09 13:43:27'),
(643, 322, 6, 'RVtQQb7RtuXVIFF', '54E283', '2026-10-09 13:43:27'),
(644, 322, 7, 'fH66T1azN2pl6wU', '276575', '2026-10-09 13:43:27'),
(645, 323, 3, 'uUdYzOaU9B0ZEid', 'D7C246', '2026-10-09 13:43:27'),
(646, 323, 4, 'qWX3s5gAB9LNiGy', 'D5593C', '2026-10-09 13:43:27'),
(647, 324, 5, '0JvVZAC3qSWHfY6', '2DA580', '2026-10-09 13:43:27'),
(648, 324, 6, 'qIlw0L4miE4Q96w', '122870', '2026-10-09 13:43:27'),
(649, 325, 7, 'FYCU7KKySux0xYo', '440BEE', '2026-10-09 13:43:27'),
(650, 325, 3, '81eKiTtnjbf5tXq', 'C902DB', '2026-10-09 13:43:27'),
(651, 326, 4, 'TXvKC90YfhUBTyD', '4823A9', '2026-10-09 13:43:27'),
(652, 326, 5, 'W8uOf4FmiAdsPFS', 'BC81FA', '2026-10-09 13:43:27'),
(653, 327, 6, 'WLK6n29uUzV9fUA', '970689', '2026-10-09 13:43:27'),
(654, 327, 7, 'dFWg65jxgp4fcIn', '4C161C', '2026-10-09 13:43:27'),
(655, 328, 3, 'vw8eOiB6kCdfSvN', 'F3A683', '2026-10-09 13:43:27'),
(656, 328, 4, 'ZFlGpAq6LdToDYY', '21593F', '2026-10-09 13:43:27'),
(657, 329, 5, 'uZvfBTsGW3grJdT', '768B8C', '2026-10-09 13:43:27'),
(658, 329, 6, '6vRUpwUNHgoukJy', '18C4DF', '2026-10-09 13:43:27'),
(659, 330, 7, 'NVDPcyI36r1nJNo', '5F2378', '2026-10-09 13:43:27'),
(660, 330, 3, 'gge6NS4DXsLN3U2', 'C99A83', '2026-10-09 13:43:27'),
(661, 331, 4, 'SrNyfz8MPwO2v4f', '185ADC', '2026-10-09 13:43:27'),
(662, 331, 5, '9veoMO8PxOq6Paf', '478E37', '2026-10-09 13:43:27'),
(663, 332, 6, 'nHgkxk6XDPZRl6w', '3F305F', '2026-10-09 13:43:27'),
(664, 332, 7, 'jZ3spUxM9PbbSxc', 'FB920C', '2026-10-09 13:43:27'),
(665, 333, 3, 'Hy8rJTL0ShEINxy', '52E35B', '2026-10-09 13:43:27'),
(666, 333, 4, 'qr1s6o2SvfFh4GF', 'D20D49', '2026-10-09 13:43:27'),
(667, 334, 5, 'YMQmVznXGcbZHZc', 'E99A9B', '2026-10-09 13:43:27'),
(668, 334, 6, '1hDhcwUEenIebha', '6AEE85', '2026-10-09 13:43:27'),
(669, 335, 7, '8oP6WiJma4paVjC', '1C39DE', '2026-10-09 13:43:27'),
(670, 335, 3, 'Pz9X7H2ufUJ7v5c', '9AB970', '2026-10-09 13:43:27'),
(671, 336, 4, 'UWMYPScBWK7CKcb', 'D46CF0', '2026-10-09 13:43:27'),
(672, 336, 5, 'oCP3VTsEE7AW4oW', '7C5670', '2026-10-09 13:43:27'),
(673, 337, 6, 'S934aC7fBf2gahu', 'CFBA1F', '2026-10-09 13:43:27'),
(674, 337, 7, 'OtnnOQiY3Pc6ShY', '0545EC', '2026-10-09 13:43:27'),
(675, 338, 3, 's3zJYVVAe3IHEVZ', 'D8304F', '2026-10-09 13:43:27'),
(676, 338, 4, '00HTRe291vkb8TV', 'E45803', '2026-10-09 13:43:27'),
(677, 339, 5, '0pml20WwkUjQxN9', 'AA0543', '2026-10-09 13:43:27'),
(678, 339, 6, 'kE6nF1P8bhBSIJB', '0714D6', '2026-10-09 13:43:27'),
(679, 340, 7, '6fCPAZo72guN6Nc', '6CAB2E', '2026-10-09 13:43:27'),
(680, 340, 3, '14dbsUR8duzLPA5', 'B227DF', '2026-10-09 13:43:27'),
(681, 341, 4, 'eJ1EFZZvcDkeob0', '5CA208', '2026-10-09 13:43:27'),
(682, 341, 5, 'kbwbEyhyN2h2opS', '1AE1E2', '2026-10-09 13:43:27'),
(683, 342, 6, 'VKwAXBQPegENBQD', 'EE7170', '2026-10-09 13:43:27'),
(684, 342, 7, 'qJDSuzHE0dRymCi', '0BD98B', '2026-10-09 13:43:27'),
(685, 343, 3, 'arm83yM4E9DS5xk', '230600', '2026-10-09 13:43:27'),
(686, 343, 4, 'VyGV8KG5O1R2O1l', 'F41161', '2026-10-09 13:43:27'),
(687, 344, 5, '3KnBIRLX5nYxbqK', '599302', '2026-10-09 13:43:27'),
(688, 344, 6, '99FqCs94Yp2kGsi', 'F27B88', '2026-10-09 13:43:27'),
(689, 345, 7, 'DxDfFzbCXEzvIfk', 'CEA104', '2026-10-09 13:43:27'),
(690, 345, 3, 'vlTROH4A1F7AGRq', '0B1EC4', '2026-10-09 13:43:27'),
(691, 346, 4, 'LadnFIq1LiDVWI9', '071DAC', '2026-10-09 13:43:27'),
(692, 346, 5, 'PVQNwGihLUDmTyA', '8C0CD1', '2026-10-09 13:43:27'),
(693, 347, 6, 'Laqa3IIGKbsDFuJ', '3A7993', '2026-10-09 13:43:27'),
(694, 347, 7, 'KiP6LD8WCbxJVOJ', 'C8F9E2', '2026-10-09 13:43:27'),
(695, 348, 3, 'OrQ6oveAIT6b2N0', 'B05F15', '2026-10-09 13:43:27'),
(696, 348, 4, 'zN7GRs6keCu1uJm', '18E1C9', '2026-10-09 13:43:27'),
(697, 349, 5, 'Z6IuLKAw6X1WlX5', 'B910F3', '2026-10-09 13:43:27'),
(698, 349, 6, '3RFxJVqAASGIOz6', 'B6C31E', '2026-10-09 13:43:27'),
(699, 350, 7, 't4qECyeTXQggIGU', '05C80A', '2026-10-09 13:43:27'),
(700, 350, 3, 'rAPgkJtZqjrDKW3', '23B7DF', '2026-10-09 13:43:27'),
(701, 351, 4, 'xPcPIWlzzBYPfna', 'FCAF3A', '2026-10-09 13:43:27'),
(702, 351, 5, 'WN6c4VeP6HoSiRN', '3223C3', '2026-10-09 13:43:27'),
(703, 352, 6, 'CwslfMYIqI9GlNE', '9C5451', '2026-10-09 13:43:27'),
(704, 352, 7, 'X8UyTK0GEtOrhFf', '09B847', '2026-10-09 13:43:27'),
(705, 353, 3, 'eCdRfpZ9NsJFDGn', '5327F2', '2026-10-09 13:43:27'),
(706, 353, 4, 'jwqZOJxkvDi06RC', '01E66E', '2026-10-09 13:43:27'),
(707, 354, 5, 'rLcpP7tgTSKedIp', 'A987BD', '2026-10-09 13:43:27'),
(708, 354, 6, 'uo81CO1Wb2pFyxo', '53CE42', '2026-10-09 13:43:27'),
(709, 355, 7, 'cwqlxUH2yntaE4E', '97FE14', '2026-10-09 13:43:27'),
(710, 355, 3, 'dlwHhK7KjVhCgnP', '357C0A', '2026-10-09 13:43:27'),
(711, 356, 4, '88hyt0A6AlnQ3Lt', '92AC52', '2026-10-09 13:43:27'),
(712, 356, 5, 'JdMieBni9ILUE27', '67827E', '2026-10-09 13:43:27'),
(713, 357, 6, '81h8DbQrxL8CFt3', '8A74C4', '2026-10-09 13:43:27'),
(714, 357, 7, 'yeGy3Sm1cFW2rWj', 'BAECC6', '2026-10-09 13:43:27'),
(715, 358, 3, 'AiTSHUhx5C2a55p', 'A07987', '2026-10-09 13:43:27'),
(716, 358, 4, 'pXIcrF8t8G6yBJg', '97EB38', '2026-10-09 13:43:27'),
(717, 359, 5, 'BVWnQVrvmDpUu5B', '9C840F', '2026-10-09 13:43:27'),
(718, 359, 6, 'rGhWIVqusyHWa7O', '6AF7BD', '2026-10-09 13:43:27'),
(719, 360, 7, 'KcEMDLiyEitwbMg', '78D876', '2026-10-09 13:43:27'),
(720, 360, 3, 'dpxV9VewN4wkfo3', '387320', '2026-10-09 13:43:27'),
(721, 361, 4, 'KVItYPtJ5QOFSUK', 'B57B9B', '2026-10-09 13:43:27'),
(722, 361, 5, 'RnEKr82aOvrtWqX', 'C529B6', '2026-10-09 13:43:27'),
(723, 362, 6, 'QPliMTa41eibUM6', 'D267CF', '2026-10-09 13:43:27'),
(724, 362, 7, '4nJsGUAqKX6FMUV', 'FA2932', '2026-10-09 13:43:27'),
(725, 363, 3, 'VD24vX4GGtgtXPO', 'AACB0B', '2026-10-09 13:43:27'),
(726, 363, 4, 'RekH9BaMBsh5vE2', '84F6C1', '2026-10-09 13:43:27'),
(727, 364, 5, '1nqB44I3IvBJ8dK', '3FB23F', '2026-10-09 13:43:27'),
(728, 364, 6, 'SIYxFDbr4C5qWeq', '2D170A', '2026-10-09 13:43:27'),
(729, 365, 7, 'xRbZQygL5tu2rPJ', '45732E', '2026-10-09 13:43:27'),
(730, 365, 3, 'WssUctE6IcodZ4l', 'DD500E', '2026-10-09 13:43:27'),
(731, 366, 4, 'SpqYPXxGGhrHIuP', '56D385', '2026-10-09 13:43:27'),
(732, 366, 5, 'o2eqJKfKo3eEM37', '64523B', '2026-10-09 13:43:27'),
(733, 367, 6, '7HAgzPILZHNXZMB', '669A75', '2026-10-09 13:43:27'),
(734, 367, 7, 'HXQeqbyUaUl08VQ', 'C1C0E7', '2026-10-09 13:43:27'),
(735, 368, 3, 'XWTgWuj7Zgz48Y9', 'EDB086', '2026-10-09 13:43:27'),
(736, 368, 4, 'jKnUUWPBb4HnmZ2', '64D7F5', '2026-10-09 13:43:27'),
(737, 369, 5, 'uIFa9zaV5K4dTga', '6A1BF6', '2026-10-09 13:43:27'),
(738, 369, 6, 'M8IqmPhWiJ8hTpR', 'E63B76', '2026-10-09 13:43:27'),
(739, 370, 7, 'U0hZy27vA4jLPNw', '96CBE0', '2026-10-09 13:43:27'),
(740, 370, 3, 'GYmxu10ElCIcCNh', '1B8A04', '2026-10-09 13:43:27'),
(741, 371, 4, 'k6hvJNLdq8iYRXi', 'CBA1C1', '2026-10-09 13:43:27'),
(742, 371, 5, 'uQkEGEDnmji24My', 'CAE2A0', '2026-10-09 13:43:27'),
(743, 372, 6, 'VKVWzJJWtZPHB3Y', 'B6C108', '2026-10-09 13:43:27'),
(744, 372, 7, '0sByrf4cMnAb0By', 'E0FD4A', '2026-10-09 13:43:27'),
(745, 373, 3, 'd4PcZCgR1dwvpjN', '0CE107', '2026-10-09 13:43:27'),
(746, 373, 4, 'xwVbRi3RGURgqDX', '49B7C1', '2026-10-09 13:43:27'),
(747, 374, 5, 'yv0HYrAU62qmBq6', 'BAB8AC', '2026-10-09 13:43:27'),
(748, 374, 6, 'UCs05IGwAUoPZyk', '385F21', '2026-10-09 13:43:27'),
(749, 375, 7, 'Ff92NUTtEAV4cYQ', '9D743C', '2026-10-09 13:43:27'),
(750, 375, 3, 'i3BASVGSnGcXuEu', 'F0946A', '2026-10-09 13:43:27'),
(751, 376, 4, 'haHAWLk6Dg1Vau3', '7705B8', '2026-10-09 13:43:27'),
(752, 376, 5, 'Lw1xKSLKQsTj5AX', '77E9F4', '2026-10-09 13:43:27'),
(753, 377, 6, '4bT6ShRj6Ckljj1', '817970', '2026-10-09 13:43:27'),
(754, 377, 7, '8bZH7z66ONoGehE', 'F5D96A', '2026-10-09 13:43:27'),
(755, 378, 3, 'PJSDpLrdbxC11sy', 'D305CE', '2026-10-09 13:43:27'),
(756, 378, 4, 'mclx8y3ozYv1xb4', 'F4C6DD', '2026-10-09 13:43:27'),
(757, 379, 5, 'Y64812URph08yk3', '492691', '2026-10-09 13:43:27'),
(758, 379, 6, 'VWwNcZQPqh4qlFQ', '5DBAED', '2026-10-09 13:43:27'),
(759, 380, 7, 'WBdd5sVtbXZXr7d', '24178A', '2026-10-09 13:43:27'),
(760, 380, 3, 'kpnxNuVn4WHanIL', '9A5D89', '2026-10-09 13:43:27'),
(761, 381, 4, 'i3uSsXDh8QVkBM3', '097576', '2026-10-09 13:43:27'),
(762, 381, 5, 'qxmkOPXsUGGSUvH', '8522EF', '2026-10-09 13:43:27'),
(763, 382, 6, '8QVWZZIS6hEK8yC', '9703FA', '2026-10-09 13:43:27'),
(764, 382, 7, '18MuZHJGJw1325l', 'F97C86', '2026-10-09 13:43:27'),
(765, 383, 3, 'WTmHIz4h36X0UKf', '714294', '2026-10-09 13:43:27'),
(766, 383, 4, 'fvutvzfcyrxMAve', '861168', '2026-10-09 13:43:27'),
(767, 384, 5, 'jic8RJxoBCOxvFd', '02695F', '2026-10-09 13:43:27'),
(768, 384, 6, 'lZVo7pOJ9W0kIdH', '4A6684', '2026-10-09 13:43:27'),
(769, 385, 7, '2SaxJeYC60bRkcj', '52D0B0', '2026-10-09 13:43:27'),
(770, 385, 3, '0SdBHylytioNxTn', '2AA656', '2026-10-09 13:43:27'),
(771, 386, 4, '4qGodcefjigltsT', '90477A', '2026-10-09 13:43:27'),
(772, 386, 5, 'jm2DxqEeYjlNGLc', 'D884DB', '2026-10-09 13:43:27'),
(773, 387, 6, 'VF472KytGOqGWF3', 'BDB8E9', '2026-10-09 13:43:27'),
(774, 387, 7, 'OmTN4zO9PZJR9Zm', 'CD1E39', '2026-10-09 13:43:27'),
(775, 388, 3, 'mkmw1fBIb4Vtior', '71D394', '2026-10-09 13:43:27');
INSERT INTO `t_ticket_tik` (`tik_id`, `vit_id`, `cpt_id`, `tik_mdp`, `tik_matricule`, `tik_date_ajout`) VALUES
(776, 388, 4, 'O6Ome0ZrKYvyvJw', '60BC36', '2026-10-09 13:43:27'),
(777, 389, 5, 'RETHnmQxkjpSXEj', 'C0EEC7', '2026-10-09 13:43:27'),
(778, 389, 6, 'SA7hzLYl7xmQCFG', '20316A', '2026-10-09 13:43:27'),
(779, 390, 7, 'NcMqBgDNUjblcjt', '5D78C3', '2026-10-09 13:43:27'),
(780, 390, 3, 'V5PYsLu5ryJMKi5', '7BC738', '2026-10-09 13:43:27'),
(781, 391, 4, 'jVOzrqQ7l2gxez2', 'D49989', '2026-10-09 13:43:27'),
(782, 391, 5, 'AImbwwgOnb1la3H', '16FB64', '2026-10-09 13:43:27'),
(783, 392, 6, 'YKcmKI5igWeb4R7', 'F9208A', '2026-10-09 13:43:27'),
(784, 392, 7, '1BOXbdey1H2qrR7', '7DAB0F', '2026-10-09 13:43:27'),
(785, 393, 3, 'U0mgf47aNusn6nZ', 'A5D6CD', '2026-10-09 13:43:27'),
(786, 393, 4, 'Fmcz9cnuRGwU6gJ', 'FEA76E', '2026-10-09 13:43:27'),
(787, 394, 5, 'gF7WfJTCRlxZOVD', '49A89A', '2026-10-09 13:43:27'),
(788, 394, 6, 'iNDNVk5xZOXqDIa', '9E5E28', '2026-10-09 13:43:27'),
(789, 395, 7, 'P7U2rFX63WDQKcP', 'B2DF8A', '2026-10-09 13:43:27'),
(790, 395, 3, 'zpictl2HaOP26r1', 'DEDDD2', '2026-10-09 13:43:27'),
(791, 396, 4, 'kwAykqRFBRigBlb', '762AA1', '2026-10-09 13:43:27'),
(792, 396, 5, 'EnH3leQHKb9S92O', '86C7F7', '2026-10-09 13:43:27'),
(793, 397, 6, '1fXHr3r2e9SnQlr', '5A1169', '2026-10-09 13:43:27'),
(794, 397, 7, 'Tod9JSS9pr8qTdG', 'FC7A3A', '2026-10-09 13:43:27'),
(795, 398, 3, 'ihyBBbLn7Ynhrnf', '610F62', '2026-10-09 13:43:27'),
(796, 398, 4, 'v89JkApI6cGK7eB', 'FC28B8', '2026-10-09 13:43:27'),
(797, 399, 5, 'uouUgC9tqvjtAkC', 'BC12CD', '2026-10-09 13:43:27'),
(798, 399, 6, 'uCSEwBoXcoYItHr', 'D8958E', '2026-10-09 13:43:27'),
(800, 400, 3, 'H1uE9lpNnRlzSrC', 'C19E30', '2026-11-15 18:00:57'),
(801, 401, 4, 'TSbsbBnPQb95h0Q', '896224', '2026-11-14 01:17:20'),
(802, NULL, 5, 'QRsbZ5PuMxJYQIR', '0095AE', '2026-10-09 13:43:27'),
(803, NULL, 6, 'OPdNTju0XCPiPUa', '014883', '2026-10-09 13:43:27'),
(804, NULL, 7, '1kTWxTaDheUc3Mv', '19A428', '2026-10-09 13:43:27'),
(805, NULL, 3, 'nCpnbkexqwfr047', 'AE4562', '2026-10-09 13:43:27'),
(806, NULL, 4, 'mVSjkhDbGfucYuo', 'A5805D', '2026-10-09 13:43:27'),
(807, NULL, 5, 'DZRX3ODe5hbZG9X', '173A5E', '2026-10-09 13:43:27'),
(808, NULL, 6, 'pwQjWv3yiGnDe4S', 'E496E0', '2026-10-09 13:43:27'),
(809, NULL, 7, '5wwSnkFOBr5CUL2', '56E1F9', '2026-10-09 13:43:27'),
(810, NULL, 3, '8lmBY1dRlNSof21', '01ED64', '2026-10-09 13:43:27'),
(811, NULL, 4, 'E4roHTHPLVF5xo4', 'CAA7EE', '2026-10-09 13:43:27'),
(812, NULL, 5, 'Mrc6nxuAV1WolZQ', '0430AA', '2026-10-09 13:43:27'),
(813, NULL, 6, 'vazqJsPCU2yJyPl', 'A1CC5B', '2026-10-09 13:43:27'),
(814, NULL, 7, 'eOlvDYocbW0kx31', '7A8D3D', '2026-10-09 13:43:27'),
(815, NULL, 3, '0YwAgln4nzaZFb2', '9BB896', '2026-10-09 13:43:27'),
(816, NULL, 4, 'a7JMDFJ8131kiq9', '5E699E', '2026-10-09 13:43:27'),
(817, NULL, 5, 'iDZE5jUpJlErcIU', '4401AB', '2026-10-09 13:43:27'),
(818, NULL, 6, 'q2rHhkeV6fCjChi', 'D27B00', '2026-10-09 13:43:27'),
(819, NULL, 7, 'BTayYtcrszFvDhT', '9B2538', '2026-10-09 13:43:27'),
(820, NULL, 3, 'IKtS3eslrZEmA5g', '1B6536', '2026-10-09 13:43:27'),
(821, NULL, 4, 'Fi4dIdPPB9SLwmU', '8B2947', '2026-10-09 13:43:27'),
(822, NULL, 5, 'NFFssFZBqZtCcPp', '4FBB83', '2026-10-09 13:43:27'),
(823, NULL, 6, 'R7KEiUeFpqiwaG5', 'CFBB09', '2026-10-09 13:43:27'),
(824, NULL, 7, 'tHG3bWyehhExHh6', 'C6D40D', '2026-10-09 13:43:27'),
(825, NULL, 3, 'M365ZCts02Ghiyl', '97BFF6', '2026-10-09 13:43:27'),
(826, NULL, 4, 'dZ04Vg7flw1lSVI', '8B325B', '2026-10-09 13:43:27'),
(827, NULL, 5, 'fCgZ8Ei8W7MxkI2', '1473EF', '2026-10-09 13:43:27'),
(828, NULL, 6, 'Bk5S2RzfxEupQhQ', '7647D8', '2026-10-09 13:43:27'),
(829, NULL, 7, 'YNPHEQ5axEXSyUv', '8EAC7A', '2026-10-09 13:43:27'),
(830, NULL, 3, '0ZoG74GNd09mpmu', '12512C', '2026-10-09 13:43:27'),
(831, NULL, 4, 'nuIr55wt7t1Kcxb', '96A463', '2026-10-09 13:43:27'),
(832, NULL, 5, 'tTFWXs3AtJa4347', '83E7EB', '2026-10-09 13:43:27'),
(833, NULL, 6, '5zdQeaG8ONfeS4x', '260C5B', '2026-10-09 13:43:27'),
(834, NULL, 7, 'elAGu3MIiICoHjw', '5A3E44', '2026-10-09 13:43:27'),
(835, NULL, 3, 'pxtMEL8ArPoiVt8', '642AB3', '2026-10-09 13:43:27'),
(836, NULL, 4, 'JputmA1d5fiJcpa', '0BB02B', '2026-10-09 13:43:27'),
(837, NULL, 5, 'oHZnEcKiPZVX6rS', '76594A', '2026-10-09 13:43:27'),
(838, NULL, 6, 'hkV5bShXqJiujao', '92B0EE', '2026-10-09 13:43:27'),
(839, NULL, 7, 'wZvYeGkJAVgLIe1', '2D6BC8', '2026-10-09 13:43:27'),
(840, NULL, 3, 'DumwEATmruTL3QC', '1F5355', '2026-10-09 13:43:27'),
(841, NULL, 4, 'txzXFE7LdZ4QJl6', '87BB38', '2026-10-09 13:43:27'),
(842, NULL, 5, 'OytPbbEomPwviHy', '2F1285', '2026-10-09 13:43:27'),
(843, NULL, 6, 'yJeQuK9qnyybxBA', '75C6D6', '2026-10-09 13:43:27'),
(844, NULL, 7, 'tnBAef8EH8sJJcL', '8D6978', '2026-10-09 13:43:27'),
(845, NULL, 3, '8yBZD37bXCSMkVT', 'C207EE', '2026-10-09 13:43:27'),
(846, NULL, 4, 'Z801crsmaQQA4vR', '373B02', '2026-10-09 13:43:27'),
(847, NULL, 5, '2QzI3UpI0Z8jcER', '614A74', '2026-10-09 13:43:27'),
(848, NULL, 6, 'OqeCJI6Uf3UZU44', '0EF207', '2026-10-09 13:43:27'),
(849, NULL, 7, 'U9BO9MvEUCjMbvm', 'CAD784', '2026-10-09 13:43:27'),
(850, NULL, 3, 'ZDImBtGwTQ1b0GT', '100FBE', '2026-10-09 13:43:27'),
(851, NULL, 4, 'PpSadh2fkGre6EB', 'D76B36', '2026-10-09 13:43:27'),
(852, NULL, 5, 'WpCi3yxZFFqAiHK', '94D3E3', '2026-10-09 13:43:27'),
(853, NULL, 6, 'Th7jts9UhtnqpF2', 'CD6564', '2026-10-09 13:43:27'),
(854, NULL, 7, 'L4YazQwpUk5ag91', '077F63', '2026-10-09 13:43:27'),
(855, NULL, 3, 'PzodEytQX3zwfz4', 'C1A260', '2026-10-09 13:43:27'),
(856, NULL, 4, 'PvElgSQiPMOCdhG', 'AF013C', '2026-10-09 13:43:27'),
(857, NULL, 5, '9jSJdp5KPQ0nXXk', '1A1E63', '2026-10-09 13:43:27'),
(858, NULL, 6, 'vudlHZ38zKqQGFH', '9ECAF0', '2026-10-09 13:43:27'),
(859, NULL, 7, 'pCqrH3hhmv26bcm', '6BCC28', '2026-10-09 13:43:27'),
(860, NULL, 3, 'OHOp7yZbJQrersn', 'B36F8C', '2026-10-09 13:43:27'),
(861, NULL, 4, 'gZSanIJcqKDvp6n', '029770', '2026-10-09 13:43:27'),
(862, NULL, 5, 'mSse3rdeFsFPsjk', 'C0AEDF', '2026-10-09 13:43:27'),
(863, NULL, 6, 'oFlb5agsLyQqQTJ', 'D5A764', '2026-10-09 13:43:27'),
(864, NULL, 7, 'AJMVLrTU73JnSmJ', 'A8576D', '2026-10-09 13:43:27'),
(865, NULL, 3, '9eJ1YHZcdVcGG8E', '9D95CC', '2026-10-09 13:43:27'),
(866, NULL, 4, 'AOEM5071XXCBiV3', 'FEDBA5', '2026-10-09 13:43:27'),
(867, NULL, 5, '5DpScJYJhnzsCqb', 'A3B04C', '2026-10-09 13:43:27'),
(868, NULL, 6, 'RbSo1nr0QQxtsg9', '8231BC', '2026-10-09 13:43:27'),
(869, NULL, 7, 'RIVRP2TOMJbtYL3', 'D5CE18', '2026-10-09 13:43:27'),
(870, NULL, 3, 'wkSy0Jw0U1ekr4b', '1277BF', '2026-10-09 13:43:27'),
(871, NULL, 4, '0dmZ6k086e57f9k', '520445', '2026-10-09 13:43:27'),
(872, NULL, 5, '0Z0lUwEYe1zxAXS', 'E3D804', '2026-10-09 13:43:27'),
(873, NULL, 6, '04OewApBlpNiU8o', 'CABB88', '2026-10-09 13:43:27'),
(874, NULL, 7, 'KV8MK8HtAAaNI8Q', '7722A2', '2026-10-09 13:43:27'),
(875, NULL, 3, 'E439PIkr2NAN9J8', 'C412BB', '2026-10-09 13:43:27'),
(876, NULL, 4, 'OfedKdGRLF6NYur', '5F19FF', '2026-10-09 13:43:27'),
(877, NULL, 5, 'LqgRnUKoOhyPZt7', '61DAFC', '2026-10-09 13:43:27'),
(878, NULL, 6, 'D47TlaEjkLiIV18', '2D6E5A', '2026-10-09 13:43:27'),
(879, NULL, 7, 'bSO2eBW8fdFoXC8', '85459F', '2026-10-09 13:43:27'),
(880, NULL, 3, 'YSY3tWOGINF6MZC', '27C238', '2026-10-09 13:43:27'),
(881, NULL, 4, 'SyWgPdm7hZh4GUF', '477A3E', '2026-10-09 13:43:27'),
(882, NULL, 5, 'XYW6imFa63lDvZM', '492F1C', '2026-10-09 13:43:27'),
(883, NULL, 6, 'rylyVOvSX5GxOFS', 'B4B90E', '2026-10-09 13:43:27'),
(884, NULL, 7, 'CKBHF6h9wbWX7hy', '8B2909', '2026-10-09 13:43:27'),
(885, NULL, 3, 'F0OrfyLQS1wlIDz', 'E716C5', '2026-10-09 13:43:27'),
(886, NULL, 4, 'yj7qM87OEIZO1QW', '1F4792', '2026-10-09 13:43:27'),
(887, NULL, 5, 'IzJI2upeQ7VfNxR', '151B7E', '2026-10-09 13:43:27'),
(888, NULL, 6, '2EtG62bsjCdODYE', '70AF10', '2026-10-09 13:43:27'),
(889, NULL, 7, '5G08lBKcmD3wIbc', 'CB7AFE', '2026-10-09 13:43:27'),
(890, NULL, 3, 'nKJDwtVcyMjnwr2', '99C4A9', '2026-10-09 13:43:27'),
(891, NULL, 4, 'TjnpwBa5uYtDhrg', '21DADE', '2026-10-09 13:43:27'),
(892, NULL, 5, '8Aqf07pqmxUezZX', '18742F', '2026-10-09 13:43:27'),
(893, NULL, 6, 'mhe1x96t6hDXLze', 'F2A6FD', '2026-10-09 13:43:27'),
(894, NULL, 7, '05yWfpI1ekWE0s1', '72BA51', '2026-10-09 13:43:27'),
(895, NULL, 3, 'K3qiIOqEboheYAC', 'A5C954', '2026-10-09 13:43:27'),
(896, NULL, 4, 'gGoQXqFmoAvWNUr', 'B08E34', '2026-10-09 13:43:27'),
(897, NULL, 5, 'DdMq78uOmZdxILU', 'E7172A', '2026-10-09 13:43:27'),
(898, NULL, 6, 'TI1WsrNYKuWGljB', 'BB1292', '2026-10-09 13:43:27'),
(899, NULL, 7, 'z04mbdm8IEQtR4R', 'C8D214', '2026-10-09 13:43:27'),
(900, NULL, 3, '9UKMIjNIdr5aTGm', 'DF68FE', '2026-10-09 13:43:27'),
(901, NULL, 4, 'WDoWdNLckJLPPtR', 'A907B2', '2026-10-09 13:43:27'),
(902, NULL, 5, '5sQm7q23L7D8H3u', '06FC4E', '2026-10-09 13:43:27'),
(903, NULL, 6, '02pi3TvBCRMvtMM', 'CC592B', '2026-10-09 13:43:27'),
(904, NULL, 7, 'odn3sg53r2TYNWU', '93CA93', '2026-10-09 13:43:27'),
(905, NULL, 3, 'laKKdV1YbnKCFfX', '69EE94', '2026-10-09 13:43:27'),
(906, NULL, 4, 'QTSVd3N248lM65r', '950E41', '2026-10-09 13:43:27'),
(907, NULL, 5, '4bofyWbmU3AB7fI', '91A8BC', '2026-10-09 13:43:27'),
(908, NULL, 6, '0IuRiHavtTDFOLO', '0B0495', '2026-10-09 13:43:27'),
(909, NULL, 7, 'fOad4iBDUQ52MIV', '4651C9', '2026-10-09 13:43:27'),
(910, NULL, 3, 'roKnjGf0DoHOzs8', 'BDF157', '2026-10-09 13:43:27'),
(911, NULL, 4, 'wVsyy5DYfM2Dfc1', '8A56CE', '2026-10-09 13:43:27'),
(912, NULL, 5, 'Epep0cXwv9qx2vV', '36920E', '2026-10-09 13:43:27'),
(913, NULL, 6, 'VVogWI9X2ucDYY1', 'EC578E', '2026-10-09 13:43:27'),
(914, NULL, 7, 'YALVgORvL5FEXwl', '8618AD', '2026-10-09 13:43:27'),
(915, NULL, 3, 'my2Oj56h4jqpAAH', '100270', '2026-10-09 13:43:27'),
(916, NULL, 4, 'sDSfFxk7oyE4j5F', 'D09A7D', '2026-10-09 13:43:27'),
(917, NULL, 5, 'GQ6aha1LW9Xtrxv', '14F200', '2026-10-09 13:43:27'),
(918, NULL, 6, 'jZ4YKQLhMU5HiJk', '1B15FD', '2026-10-09 13:43:27'),
(919, NULL, 7, 'CbvIrPzFafbOIcH', '9CF901', '2026-10-09 13:43:27'),
(920, NULL, 3, 'EpnnzYoSoIBIhsq', 'E7FEEF', '2026-10-09 13:43:27'),
(921, NULL, 4, 'UUrgw2LANnxXWy1', '5F6C81', '2026-10-09 13:43:27'),
(922, NULL, 5, 'xOatlX7zFiBaLtf', '546941', '2026-10-09 13:43:27'),
(923, NULL, 6, 'bjT3NOHu63QsBCl', '1DF281', '2026-10-09 13:43:27'),
(924, NULL, 7, 'Yc2Lr5n8rmGfJeI', 'BE0E34', '2026-10-09 13:43:27'),
(925, NULL, 3, 'yDJXIqkBrR05iq1', '5EEADD', '2026-10-09 13:43:27'),
(926, NULL, 4, 'wxEjr6G285o61r4', '6C2B7C', '2026-10-09 13:43:27'),
(927, NULL, 5, 'EFvwVhAJs2cyYqa', 'FCA336', '2026-10-09 13:43:27'),
(928, NULL, 6, '1GkwKYXwG3s5Mbv', '10B53F', '2026-10-09 13:43:27'),
(929, NULL, 7, '3QIYzZmXqharhQ6', 'F1316A', '2026-10-09 13:43:27'),
(930, NULL, 3, 'Op54CIdHeidQIJu', '440658', '2026-10-09 13:43:27'),
(931, NULL, 4, 'vcE6aeOw5XkRiny', '5C7352', '2026-10-09 13:43:27'),
(932, NULL, 5, '9PCV07BpPV9kdtK', 'CCB790', '2026-10-09 13:43:27'),
(933, NULL, 6, 'HLJ9CMyqpiqJuki', '9ACABF', '2026-10-09 13:43:27'),
(934, NULL, 7, 'wy9flOnPQCGV62u', '4CE678', '2026-10-09 13:43:27'),
(935, NULL, 3, 'XWYAxn68mWxWEOE', '84A632', '2026-10-09 13:43:27'),
(936, NULL, 4, 'sLcS5jrP0CABreq', '77CD8D', '2026-10-09 13:43:27'),
(937, NULL, 5, 'kMVh7nOtvStVxIX', 'E0B9B5', '2026-10-09 13:43:27'),
(938, NULL, 6, 'j1widGXDp1Kpard', '35ADFB', '2026-10-09 13:43:27'),
(939, NULL, 7, 'j5y0RbJAuivr1X7', '63D0D3', '2026-10-09 13:43:27'),
(940, NULL, 3, 'lXI1mka10jcWQfG', '97D820', '2026-10-09 13:43:27'),
(941, NULL, 4, 'jA9L8bdWs1mcZs2', 'AA9EF9', '2026-10-09 13:43:27'),
(942, NULL, 5, '1LmvjbZiSnmii7a', '238178', '2026-10-09 13:43:27'),
(943, NULL, 6, '9hZvG9UWtl3zmJM', '891E3E', '2026-10-09 13:43:27'),
(944, NULL, 7, 'kWdjmrticwOwE3B', 'A569AE', '2026-10-09 13:43:27'),
(945, NULL, 3, 'J01BAf6W9HrNLL9', '467327', '2026-10-09 13:43:27'),
(946, NULL, 4, '9t25GWQCgVzqQTn', '2D9B0F', '2026-10-09 13:43:27'),
(947, NULL, 5, 'mzKKKXmuqS1UuXk', '2F7158', '2026-10-09 13:43:27'),
(948, NULL, 6, 'unvJLnC9ENKxWwj', 'A5A0B2', '2026-10-09 13:43:27'),
(949, NULL, 7, 'zn1imHunp70n4Cm', 'E4504A', '2026-10-09 13:43:27'),
(950, NULL, 3, 'XGsLfUoTcwt8Wjv', '33486F', '2026-10-09 13:43:27'),
(951, NULL, 4, 'tkF2vCskgvGxVjx', '5DF117', '2026-10-09 13:43:27'),
(952, NULL, 5, 'JaNjxxKrxg2EyIW', 'FDEC75', '2026-10-09 13:43:27'),
(953, NULL, 6, 'YwfbM6txRUQ4Gr4', '61CAE4', '2026-10-09 13:43:27'),
(954, NULL, 7, 'lX8tG0ahLbCEnjm', '078568', '2026-10-09 13:43:27'),
(955, NULL, 3, 'C7957tPujvewgy9', 'BAF7EC', '2026-10-09 13:43:27'),
(956, NULL, 4, 'ebrxTJRNvUU0BHj', '6EFB28', '2026-10-09 13:43:27'),
(957, NULL, 5, 'X6EndT07ekjWAXs', 'BD1B0D', '2026-10-09 13:43:27'),
(958, NULL, 6, 'w76DiTHxjHu45zT', '1ED859', '2026-10-09 13:43:27'),
(959, NULL, 7, 'PEFKTlVvTKWTnhP', '32411B', '2026-10-09 13:43:27'),
(960, NULL, 3, 'YiVnlGJiayPtpJM', '7B0AC9', '2026-10-09 13:43:27'),
(961, NULL, 4, '0uKJKYJ2iiQFIyH', 'BC1C39', '2026-10-09 13:43:27'),
(962, NULL, 5, 'XjrcG4K91FmVO4m', '43C7CA', '2026-10-09 13:43:27'),
(963, NULL, 6, 'XuNYI7ba0X1TCSt', 'CD1388', '2026-10-09 13:43:27'),
(964, NULL, 7, 'j1wYVvnSk4E3kNq', '105E01', '2026-10-09 13:43:27'),
(965, NULL, 3, 'lknn3gWAlvwiFld', '50D03F', '2026-10-09 13:43:27'),
(966, NULL, 4, 'zneWsOcBVWhFEii', 'BAE15D', '2026-10-09 13:43:27'),
(967, NULL, 5, '0RBHTDfXm7kb4Qf', '19764E', '2026-10-09 13:43:27'),
(968, NULL, 6, 'IWRX41nB6ASwYP7', 'E612FC', '2026-10-09 13:43:27'),
(969, NULL, 7, 'EVT2C81RM9rVA1o', '3E3B2D', '2026-10-09 13:43:27'),
(970, NULL, 3, 'G6Bdvz5BJM4gfQ0', 'A0D987', '2026-10-09 13:43:27'),
(971, NULL, 4, 'iRrRuWeoSd85VR8', '6ED633', '2026-10-09 13:43:27'),
(972, NULL, 5, '7yLLJqCAJovrlDL', '6A0A53', '2026-10-09 13:43:27'),
(973, NULL, 6, 'lYVc60MknXJ1k93', '5C4087', '2026-10-09 13:43:27'),
(974, NULL, 7, 'IWsyxu44hBkedQS', '7F6707', '2026-10-09 13:43:27'),
(975, NULL, 3, 'AFh92xnSmrH8pEv', '24AE51', '2026-10-09 13:43:27'),
(976, NULL, 4, '6CY7JLfBP1i7K60', '2C3603', '2026-10-09 13:43:27'),
(977, 402, 5, 'bdZ6XHTsUOQCnd7', '9852BF', '2026-11-14 02:22:04'),
(978, NULL, 6, 'QYp9IImfpNOgida', '5EE0A3', '2026-10-09 13:43:27'),
(979, NULL, 7, 'UNYNo6Hb9tWhh6E', '718F6C', '2026-10-09 13:43:27'),
(980, NULL, 3, 'ZXjiEASaNLENIrn', '05C37A', '2026-10-09 13:43:27'),
(981, NULL, 4, 'rdVkCGjX4as8aCP', '990298', '2026-10-09 13:43:27'),
(982, NULL, 5, 'yQXVOC06GR67Yxr', '16C107', '2026-10-09 13:43:27'),
(983, NULL, 6, 'EBgneOdyFDTxilS', '540125', '2026-10-09 13:43:27'),
(984, NULL, 7, 'LkUZwMiaNNMJi1c', 'DDCBD7', '2026-10-09 13:43:27'),
(985, NULL, 3, '8GWPM58fK9HunJu', 'BCC38F', '2026-10-09 13:43:27'),
(986, NULL, 4, 'Ax0rLrTlgRJvBJZ', 'F4BE53', '2026-10-09 13:43:27'),
(987, NULL, 5, 'qUL7m6UhWQK79fx', 'AD7C45', '2026-10-09 13:43:27'),
(988, NULL, 6, 'i3bklF8t4jjFang', '3DD439', '2026-10-09 13:43:27'),
(989, NULL, 7, 'Q3gujKzxKAKOl8e', '5F0AC9', '2026-10-09 13:43:27'),
(990, NULL, 3, 'yANTVYBOUrobto3', 'D2DB2C', '2026-10-09 13:43:27'),
(991, NULL, 4, 'JA5LIMIyNWWNEbP', '0CC9F9', '2026-10-09 13:43:27'),
(992, NULL, 5, 'GHZqU6defAZ7vKS', '1DC519', '2026-10-09 13:43:27'),
(993, NULL, 6, 'y2nkxgVsRNC8txi', '5FA00C', '2026-10-09 13:43:27'),
(994, NULL, 7, 'sWN77cTQ2c12bjO', 'BE8FE0', '2026-10-09 13:43:27'),
(995, NULL, 3, 'KpnRFYSZnmXxKkk', '02802D', '2026-10-09 13:43:27'),
(996, NULL, 4, '1NTYJ6JfVWDKl9Q', '5312A8', '2026-10-09 13:43:27'),
(997, NULL, 5, 'XUFTJwnwoNdcQy0', '60CD50', '2026-10-09 13:43:27'),
(998, NULL, 6, 'fqOmnBQspWQpsq2', '432044', '2026-10-09 13:43:27'),
(1000, NULL, 3, 'NkAsL21dU1ZPHui', 'E8A298', '2026-10-09 13:43:27'),
(1011, NULL, 31, '90e6c487eb4011f', '1CC6B2', '2026-11-28 16:29:56'),
(1012, NULL, 31, '90e6fb4eeb4011f', '61B4B5', '2026-11-28 16:29:56'),
(1013, NULL, 31, 'ef77800deb4411f', 'DBEEE9', '2026-11-28 17:01:13'),
(1014, NULL, 31, 'f63faa7deb4611f', 'B6ADA6', '2026-11-28 17:15:43'),
(1015, NULL, 31, 'f6400342eb4611f', '7C3F07', '2026-11-28 17:15:43'),
(1016, NULL, 31, 'f6404630eb4611f', '3CAFEA', '2026-11-28 17:15:43'),
(1017, NULL, 31, 'f640a30aeb4611f', 'EE308B', '2026-11-28 17:15:43'),
(1018, NULL, 31, 'f640e730eb4611f', '6DCC1D', '2026-11-28 17:15:43'),
(1019, 403, 32, 'd0f3b1f8ec0611f', '9DCC61', '2026-11-29 16:09:04'),
(1020, NULL, 32, 'd0f458e1ec0611f', '91D17B', '2026-11-29 16:09:04'),
(1021, NULL, 31, '51bccef9ec1111f', 'B74D5B', '2026-11-29 17:24:15'),
(1022, NULL, 31, '639a7079ec1111f', '3D69C8', '2026-11-29 17:24:45'),
(1023, NULL, 31, '639ac76cec1111f', 'E63B18', '2026-11-29 17:24:45'),
(1025, 404, 31, '786db193ec1411f', 'CF5462', '2026-12-01 08:00:00');

--
-- Déclencheurs `t_ticket_tik`
--
DELIMITER $$
CREATE TRIGGER `attribuer_matricule` BEFORE INSERT ON `t_ticket_tik` FOR EACH ROW BEGIN
    SET NEW.tik_matricule = HEX(RANDOM_BYTES(3));
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `supprimer_visiteur_sans_ticket` AFTER DELETE ON `t_ticket_tik` FOR EACH ROW BEGIN
    DELETE FROM t_visiteur_vit
    WHERE vit_id = OLD.vit_id
    AND vit_id NOT IN (SELECT vit_id FROM t_ticket_tik WHERE vit_id IS NOT NULL);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Structure de la table `t_traduction_tra`
--

CREATE TABLE `t_traduction_tra` (
  `ovr_id` int(11) NOT NULL,
  `lan_id` int(11) NOT NULL,
  `tra_traduction` varchar(500) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_traduction_tra`
--

INSERT INTO `t_traduction_tra` (`ovr_id`, `lan_id`, `tra_traduction`) VALUES
(1, 2, 'Hand-carved calabash decorated with geometric patterns symbolising Fulani pastoral life.'),
(1, 3, 'Von Hand geschnitzter Flaschenkürbis mit geometrischen Mustern, die das pastorale Leben der Fulani symbolisieren.'),
(2, 2, 'Wooden statuette of a Fulani herdsman with his staff, symbol of transhumant cattle herding.'),
(2, 3, 'Holzstatuette eines Fulani-Hirten mit seinem Stab, Symbol der wandernden Viehzucht.'),
(3, 2, 'Hardwood herding staff, a traditional Fulani tool used while moving the herd.'),
(3, 3, 'Geschnitzter Hirtenstab aus Hartholz, ein traditionelles Fulani-Werkzeug beim Viehtrieb.'),
(4, 2, 'Traditional gold earrings worn by Fulani women as a sign of social status.'),
(4, 3, 'Traditionelle Goldohrringe, die von Fulani-Frauen als Zeichen sozialen Status getragen werden.'),
(5, 2, 'Necklace of coloured beads and brass pieces, worn on important occasions.'),
(5, 3, 'Halskette aus bunten Perlen und Messingteilen, getragen bei wichtigen Anlässen.'),
(6, 2, 'Solid brass bracelet, cast using techniques passed down among Fulani jewellers.'),
(6, 3, 'Armband aus massivem Messing, gegossen nach überlieferten Techniken der Fulani-Schmiede.'),
(7, 2, 'Loose embroidered cotton boubou, worn at religious and family ceremonies.'),
(7, 3, 'Weiter bestickter Baumwoll-Boubou, getragen bei religiösen und familiären Zeremonien.'),
(8, 2, 'Woven wrap cloth following traditional patterns and ancestral weaving techniques.'),
(8, 3, 'Gewebter Wickelstoff nach traditionellen Mustern und überlieferten Webtechniken.'),
(9, 2, 'Traditional headscarf worn by Fulani women, pattern and colour vary by region.'),
(9, 3, 'Traditionelles Kopftuch der Fulani-Frauen, Muster und Farbe variieren je nach Region.'),
(10, 2, 'Clay jar used to store curdled milk, central to the Fulani diet.'),
(10, 3, 'Tonkrug zur Aufbewahrung von Dickmilch, zentral für die Ernährung der Fulani.'),
(11, 2, 'Clay water pot decorated with incised patterns, used for carrying and storing water.'),
(11, 3, 'Verzierter Tonkrug für Wasser, genutzt zum Tragen und Aufbewahren von Wasser.'),
(12, 2, 'Ritual vase used in certain traditional ceremonies, shaped using inherited techniques.'),
(12, 3, 'Rituelle Vase für bestimmte traditionelle Zeremonien, geformt nach überlieferten Techniken.'),
(13, 2, 'Traditional string instrument, richly decorated, played by griots during storytelling evenings.'),
(13, 3, 'Traditionelles Saiteninstrument, reich verziert, gespielt von Griots bei Erzählabenden.'),
(14, 2, 'Traditional flute used by Fulani herders to communicate with the herd during transhumance.'),
(14, 3, 'Traditionelle Flöte der Fulani-Hirten zur Verständigung mit der Herde während der Wanderweide.'),
(15, 2, 'Underarm talking drum whose pitch is adjusted by squeezing the cords, used to set the rhythm of ceremonies.'),
(15, 3, 'Sprechende Achseltrommel, deren Tonhöhe durch Drücken der Schnüre verändert wird, zur Rhythmisierung von Zeremonien.'),
(16, 2, 'Collective work combining carving, jewellery and weaving: a complete Fulani wedding outfit.'),
(16, 3, 'Gemeinschaftswerk aus Schnitzerei, Schmuck und Weberei: ein komplettes Fulani-Hochzeitsgewand.'),
(17, 2, 'Collective installation evoking the departure for transhumance, combining pottery and traditional music.'),
(17, 3, 'Gemeinschaftsinstallation zum Aufbruch in die Wanderweide, die Töpferei und traditionelle Musik vereint.');

-- --------------------------------------------------------

--
-- Structure de la table `t_visiteur_vit`
--

CREATE TABLE `t_visiteur_vit` (
  `vit_id` int(11) NOT NULL,
  `vit_nom` varchar(60) DEFAULT NULL,
  `vit_prenom` varchar(60) DEFAULT NULL,
  `vit_departement` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `vit_email` varchar(300) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Déchargement des données de la table `t_visiteur_vit`
--

INSERT INTO `t_visiteur_vit` (`vit_id`, `vit_nom`, `vit_prenom`, `vit_departement`, `vit_email`) VALUES
(2, 'Bernard', 'Oumar', '56', 'oumar.bernard2@example.com'),
(3, 'Thomas', 'Juliette', '33', 'juliette.thomas3@example.com'),
(4, 'Bernard', 'Quentin', '31', 'quentin.bernard4@example.com'),
(5, 'Michel', 'Charlotte', '29', 'charlotte.michel5@example.com'),
(6, 'Roux', 'David', '69', 'david.roux6@example.com'),
(7, 'Simon', 'Claire', '56', 'claire.simon7@example.com'),
(8, 'Roux', 'Romain', '29', 'romain.roux8@example.com'),
(9, 'Thomas', 'Pauline', '44', 'pauline.thomas9@example.com'),
(10, 'Fall', 'Fatou', '67', 'fatou.fall10@example.com'),
(11, 'Masson', 'Paul', '67', 'paul.masson11@example.com'),
(12, 'Bernard', 'Pierre', '44', 'pierre.bernard12@example.com'),
(13, 'Robin', 'Sophie', '76', 'sophie.robin13@example.com'),
(14, 'Lefebvre', 'Nadia', '69', 'nadia.lefebvre14@example.com'),
(15, 'Robin', 'Hugo', '56', 'hugo.robin15@example.com'),
(16, 'Lefebvre', 'Pauline', '59', 'pauline.lefebvre16@example.com'),
(17, 'Richard', 'Mamadou', '56', 'mamadou.richard17@example.com'),
(18, 'Masson', 'Quentin', '22', 'quentin.masson18@example.com'),
(19, 'David', 'Sarah', '56', 'sarah.david19@example.com'),
(20, 'Ndiaye', 'Romain', '56', 'romain.ndiaye20@example.com'),
(21, 'Bernard', 'Pauline', '67', 'pauline.bernard21@example.com'),
(22, 'Fontaine', 'Louis', '22', 'louis.fontaine22@example.com'),
(23, 'Roux', 'Juliette', '34', 'juliette.roux23@example.com'),
(24, 'Vincent', 'Camille', '67', 'camille.vincent24@example.com'),
(25, 'David', 'Victor', '75', 'victor.david25@example.com'),
(26, 'Diallo', 'Antoine', '35', 'antoine.diallo26@example.com'),
(27, 'Ba', 'Khadija', '44', 'khadija.ba27@example.com'),
(28, 'Masson', 'David', '75', 'david.masson28@example.com'),
(29, 'Fontaine', 'Maxime', '31', 'maxime.fontaine29@example.com'),
(30, 'Sarr', 'Thomas', '13', 'thomas.sarr30@example.com'),
(31, 'Sanchez', 'Manon', '56', 'manon.sanchez31@example.com'),
(32, 'Chevalier', 'Lucas', '69', 'lucas.chevalier32@example.com'),
(33, 'Ba', 'Chloé', '33', 'chloe.ba33@example.com'),
(34, 'Faye', 'Hugo', '13', 'hugo.faye34@example.com'),
(35, 'Bernard', 'Alice', '22', 'alice.bernard35@example.com'),
(36, 'Ba', 'Claire', '59', 'claire.ba36@example.com'),
(37, 'Diallo', 'Pauline', '31', 'pauline.diallo37@example.com'),
(38, 'Garcia', 'Camille', '49', 'camille.garcia38@example.com'),
(39, 'Sanchez', 'Julie', '13', 'julie.sanchez39@example.com'),
(40, 'Diallo', 'Quentin', '13', 'quentin.diallo40@example.com'),
(41, 'Sow', 'Claire', '56', 'claire.sow41@example.com'),
(42, 'Fontaine', 'Adam', '49', 'adam.fontaine42@example.com'),
(43, 'Dubois', 'Aissatou', '29', 'aissatou.dubois43@example.com'),
(44, 'Ndiaye', 'Awa', '75', 'awa.ndiaye44@example.com'),
(45, 'Masson', 'Oumar', '22', 'oumar.masson45@example.com'),
(46, 'Lefebvre', 'Elise', '49', 'elise.lefebvre46@example.com'),
(47, 'Gueye', 'Laura', '22', 'laura.gueye47@example.com'),
(48, 'Petit', 'Julie', '13', 'julie.petit48@example.com'),
(49, 'Richard', 'Julie', '67', 'julie.richard49@example.com'),
(50, 'Fontaine', 'Lucas', '29', 'lucas.fontaine50@example.com'),
(51, 'Ba', 'Louis', '75', 'louis.ba51@example.com'),
(52, 'Sarr', 'Nadia', '44', 'nadia.sarr52@example.com'),
(53, 'Bertrand', 'Pierre', '31', 'pierre.bertrand53@example.com'),
(54, 'Dubois', 'Benjamin', '35', 'benjamin.dubois54@example.com'),
(55, 'Bertrand', 'Elise', '59', 'elise.bertrand55@example.com'),
(56, 'Gueye', 'Adam', '35', 'adam.gueye56@example.com'),
(57, 'Cissé', 'Mathieu', '59', 'mathieu.cisse57@example.com'),
(58, 'Ndiaye', 'Adam', '69', 'adam.ndiaye58@example.com'),
(59, 'Diop', 'Julie', '31', 'julie.diop59@example.com'),
(60, 'Simon', 'Laura', '35', 'laura.simon60@example.com'),
(61, 'Richard', 'David', '35', 'david.richard61@example.com'),
(62, 'Diop', 'Inès', '44', 'ines.diop62@example.com'),
(63, 'Fontaine', 'Marie', '76', 'marie.fontaine63@example.com'),
(64, 'Richard', 'Quentin', '75', 'quentin.richard64@example.com'),
(65, 'Petit', 'Manon', '35', 'manon.petit65@example.com'),
(66, 'Robin', 'Alice', '33', 'alice.robin66@example.com'),
(67, 'Masson', 'Simon', '33', 'simon.masson67@example.com'),
(68, 'Ndiaye', 'Nadia', '76', 'nadia.ndiaye68@example.com'),
(69, 'Sanchez', 'Charlotte', '22', 'charlotte.sanchez69@example.com'),
(70, 'Sarr', 'Mamadou', '29', 'mamadou.sarr70@example.com'),
(71, 'Gueye', 'Victor', '76', 'victor.gueye71@example.com'),
(72, 'Cissé', 'Alioune', '22', 'alioune.cisse72@example.com'),
(73, 'Bertrand', 'Romain', '69', 'romain.bertrand73@example.com'),
(74, 'Bertrand', 'Pierre', '56', 'pierre.bertrand74@example.com'),
(75, 'Fall', 'Amandine', '69', 'amandine.fall75@example.com'),
(76, 'Michel', 'Paul', '56', 'paul.michel76@example.com'),
(77, 'Vincent', 'Louis', '35', 'louis.vincent77@example.com'),
(78, 'Garcia', 'Lucas', '67', 'lucas.garcia78@example.com'),
(79, 'Thomas', 'Paul', '29', 'paul.thomas79@example.com'),
(80, 'Robert', 'Pauline', '59', 'pauline.robert80@example.com'),
(81, 'David', 'Emma', '67', 'emma.david81@example.com'),
(82, 'Dubois', 'Jean', '76', 'jean.dubois82@example.com'),
(83, 'Sanchez', 'Louis', '69', 'louis.sanchez83@example.com'),
(84, 'Fall', 'Hugo', '75', 'hugo.fall84@example.com'),
(85, 'Sanchez', 'Julie', '33', 'julie.sanchez85@example.com'),
(86, 'Thomas', 'Amandine', '56', 'amandine.thomas86@example.com'),
(87, 'Vincent', 'Benjamin', '13', 'benjamin.vincent87@example.com'),
(88, 'Lefebvre', 'Amandine', '56', 'amandine.lefebvre88@example.com'),
(89, 'Thomas', 'Hugo', '49', 'hugo.thomas89@example.com'),
(90, 'Sarr', 'Thomas', '75', 'thomas.sarr90@example.com'),
(91, 'Sow', 'Amandine', '49', 'amandine.sow91@example.com'),
(92, 'Chevalier', 'Chloé', '29', 'chloe.chevalier92@example.com'),
(93, 'Chevalier', 'Louis', '33', 'louis.chevalier93@example.com'),
(94, 'Ndiaye', 'Hugo', '59', 'hugo.ndiaye94@example.com'),
(95, 'Ba', 'Jean', '59', 'jean.ba95@example.com'),
(96, 'Fall', 'Rayan', '76', 'rayan.fall96@example.com'),
(97, 'Ndiaye', 'David', '76', 'david.ndiaye97@example.com'),
(98, 'Chevalier', 'Léna', '33', 'lena.chevalier98@example.com'),
(99, 'David', 'Chloé', '34', 'chloe.david99@example.com'),
(100, 'Robin', 'Inès', '59', 'ines.robin100@example.com'),
(101, 'Chevalier', 'Alioune', '33', 'alioune.chevalier101@example.com'),
(102, 'Simon', 'Fatou', '67', 'fatou.simon102@example.com'),
(103, 'Cissé', 'Rokhaya', '44', 'rokhaya.cisse103@example.com'),
(104, 'Sow', 'Antoine', '69', 'antoine.sow104@example.com'),
(105, 'Diallo', 'Ibrahima', '44', 'ibrahima.diallo105@example.com'),
(106, 'Chevalier', 'Sarah', '13', 'sarah.chevalier106@example.com'),
(107, 'Sarr', 'Julie', '29', 'julie.sarr107@example.com'),
(108, 'Diallo', 'Jean', '75', 'jean.diallo108@example.com'),
(109, 'Laurent', 'Amandine', '44', 'amandine.laurent109@example.com'),
(110, 'Sanchez', 'Khadija', '33', 'khadija.sanchez110@example.com'),
(111, 'Diallo', 'Elise', '31', 'elise.diallo111@example.com'),
(112, 'David', 'Awa', '33', 'awa.david112@example.com'),
(113, 'Simon', 'David', '56', 'david.simon113@example.com'),
(114, 'Fontaine', 'Inès', '44', 'ines.fontaine114@example.com'),
(115, 'Michel', 'Thomas', '13', 'thomas.michel115@example.com'),
(116, 'Gueye', 'Simon', '67', 'simon.gueye116@example.com'),
(117, 'Fontaine', 'Marie', '31', 'marie.fontaine117@example.com'),
(118, 'David', 'Oumar', '34', 'oumar.david118@example.com'),
(119, 'Dubois', 'Oumar', '76', 'oumar.dubois119@example.com'),
(120, 'Thomas', 'Aissatou', '31', 'aissatou.thomas120@example.com'),
(121, 'Diallo', 'Laura', '49', 'laura.diallo121@example.com'),
(122, 'Michel', 'Rokhaya', '13', 'rokhaya.michel122@example.com'),
(123, 'Roux', 'Yanis', '34', 'yanis.roux123@example.com'),
(124, 'Garcia', 'Fatou', '56', 'fatou.garcia124@example.com'),
(125, 'Bertrand', 'Awa', '13', 'awa.bertrand125@example.com'),
(126, 'Sarr', 'Pierre', '56', 'pierre.sarr126@example.com'),
(127, 'Richard', 'Awa', '35', 'awa.richard127@example.com'),
(128, 'Petit', 'Nadia', '35', 'nadia.petit128@example.com'),
(129, 'Gueye', 'Quentin', '13', 'quentin.gueye129@example.com'),
(130, 'Robert', 'Oumar', '67', 'oumar.robert130@example.com'),
(131, 'Fontaine', 'Aurélie', '22', 'aurelie.fontaine131@example.com'),
(132, 'Robert', 'Julie', '59', 'julie.robert132@example.com'),
(133, 'Robert', 'Romain', '29', 'romain.robert133@example.com'),
(134, 'Diallo', 'Marie', '49', 'marie.diallo134@example.com'),
(135, 'Thomas', 'Oumar', '59', 'oumar.thomas135@example.com'),
(136, 'Faye', 'Ibrahima', '35', 'ibrahima.faye136@example.com'),
(137, 'Cissé', 'Mathieu', '44', 'mathieu.cisse137@example.com'),
(138, 'Petit', 'Louis', '75', 'louis.petit138@example.com'),
(139, 'Lefebvre', 'Louis', '59', 'louis.lefebvre139@example.com'),
(140, 'Ba', 'Antoine', '67', 'antoine.ba140@example.com'),
(141, 'Laurent', 'Camille', '59', 'camille.laurent141@example.com'),
(142, 'Sow', 'Alice', '35', 'alice.sow142@example.com'),
(143, 'Faye', 'Paul', '49', 'paul.faye143@example.com'),
(144, 'Gueye', 'Julie', '13', 'julie.gueye144@example.com'),
(145, 'Masson', 'Aissatou', '76', 'aissatou.masson145@example.com'),
(146, 'Roux', 'Maxime', '76', 'maxime.roux146@example.com'),
(147, 'Robert', 'Charlotte', '59', 'charlotte.robert147@example.com'),
(148, 'Chevalier', 'Hugo', '59', 'hugo.chevalier148@example.com'),
(149, 'Cissé', 'Jean', '13', 'jean.cisse149@example.com'),
(150, 'Richard', 'Alioune', '67', 'alioune.richard150@example.com'),
(151, 'Ba', 'Marie', '34', 'marie.ba151@example.com'),
(152, 'Richard', 'Hugo', '35', 'hugo.richard152@example.com'),
(153, 'Sanchez', 'Amandine', '49', 'amandine.sanchez153@example.com'),
(154, 'Robin', 'Lucas', '29', 'lucas.robin154@example.com'),
(155, 'Diop', 'Camille', '59', 'camille.diop155@example.com'),
(156, 'Robin', 'Maxime', '13', 'maxime.robin156@example.com'),
(157, 'Thomas', 'Alioune', '31', 'alioune.thomas157@example.com'),
(158, 'Bernard', 'Romain', '44', 'romain.bernard158@example.com'),
(159, 'Laurent', 'Sarah', '29', 'sarah.laurent159@example.com'),
(160, 'Thomas', 'Alioune', '59', 'alioune.thomas160@example.com'),
(161, 'Robin', 'Elise', '29', 'elise.robin161@example.com'),
(162, 'Gueye', 'Rokhaya', '31', 'rokhaya.gueye162@example.com'),
(163, 'Vincent', 'Claire', '33', 'claire.vincent163@example.com'),
(164, 'Chevalier', 'Simon', '67', 'simon.chevalier164@example.com'),
(165, 'Michel', 'Charlotte', '49', 'charlotte.michel165@example.com'),
(166, 'Vincent', 'Adam', '59', 'adam.vincent166@example.com'),
(167, 'Diallo', 'Juliette', '13', 'juliette.diallo167@example.com'),
(168, 'Simon', 'Charlotte', '49', 'charlotte.simon168@example.com'),
(169, 'Gueye', 'Maxime', '31', 'maxime.gueye169@example.com'),
(170, 'Faye', 'Léna', '59', 'lena.faye170@example.com'),
(171, 'Sow', 'Sarah', '13', 'sarah.sow171@example.com'),
(172, 'Roux', 'Nadia', '56', 'nadia.roux172@example.com'),
(173, 'Vincent', 'Pierre', '33', 'pierre.vincent173@example.com'),
(174, 'Diop', 'Claire', '44', 'claire.diop174@example.com'),
(175, 'Dubois', 'Mathieu', '44', 'mathieu.dubois175@example.com'),
(176, 'Lefebvre', 'Aissatou', '34', 'aissatou.lefebvre176@example.com'),
(177, 'Gueye', 'Lucas', '34', 'lucas.gueye177@example.com'),
(178, 'Ndiaye', 'Hugo', '22', 'hugo.ndiaye178@example.com'),
(179, 'David', 'Aissatou', '35', 'aissatou.david179@example.com'),
(180, 'Gueye', 'Léna', '35', 'lena.gueye180@example.com'),
(181, 'Simon', 'Victor', '49', 'victor.simon181@example.com'),
(182, 'Bertrand', 'Emma', '31', 'emma.bertrand182@example.com'),
(183, 'Richard', 'Benjamin', '22', 'benjamin.richard183@example.com'),
(184, 'Richard', 'Inès', '49', 'ines.richard184@example.com'),
(185, 'Chevalier', 'Mathieu', '69', 'mathieu.chevalier185@example.com'),
(186, 'Roux', 'Thomas', '44', 'thomas.roux186@example.com'),
(187, 'Garcia', 'Julie', '56', 'julie.garcia187@example.com'),
(188, 'David', 'Awa', '29', 'awa.david188@example.com'),
(189, 'Robin', 'Thomas', '13', 'thomas.robin189@example.com'),
(190, 'Ndiaye', 'Elise', '29', 'elise.ndiaye190@example.com'),
(191, 'Garcia', 'Laura', '59', 'laura.garcia191@example.com'),
(192, 'Lefebvre', 'Simon', '59', 'simon.lefebvre192@example.com'),
(193, 'Thomas', 'Claire', '31', 'claire.thomas193@example.com'),
(194, 'Gueye', 'Inès', '56', 'ines.gueye194@example.com'),
(195, 'Laurent', 'David', '75', 'david.laurent195@example.com'),
(196, 'Gueye', 'Sophie', '34', 'sophie.gueye196@example.com'),
(197, 'Laurent', 'Yanis', '34', 'yanis.laurent197@example.com'),
(198, 'Sow', 'Nadia', '69', 'nadia.sow198@example.com'),
(199, 'Sow', 'Mamadou', '75', 'mamadou.sow199@example.com'),
(200, 'Robert', 'Pierre', '59', 'pierre.robert200@example.com'),
(201, 'Masson', 'Charlotte', '13', 'charlotte.masson201@example.com'),
(202, 'Garcia', 'Khadija', '56', 'khadija.garcia202@example.com'),
(203, 'Bernard', 'Adam', '34', 'adam.bernard203@example.com'),
(204, 'Richard', 'Khadija', '69', 'khadija.richard204@example.com'),
(205, 'Laurent', 'Claire', '29', 'claire.laurent205@example.com'),
(206, 'Dubois', 'Fatou', '34', 'fatou.dubois206@example.com'),
(207, 'Dubois', 'Léna', '67', 'lena.dubois207@example.com'),
(208, 'Dubois', 'Inès', '75', 'ines.dubois208@example.com'),
(209, 'Vincent', 'Lucas', '29', 'lucas.vincent209@example.com'),
(210, 'Robin', 'Thomas', '69', 'thomas.robin210@example.com'),
(211, 'Sanchez', 'Adam', '35', 'adam.sanchez211@example.com'),
(212, 'Chevalier', 'Sophie', '49', 'sophie.chevalier212@example.com'),
(213, 'Thomas', 'Antoine', '35', 'antoine.thomas213@example.com'),
(214, 'Bernard', 'Léna', '35', 'lena.bernard214@example.com'),
(215, 'Faye', 'Sarah', '75', 'sarah.faye215@example.com'),
(216, 'Lefebvre', 'Fatou', '59', 'fatou.lefebvre216@example.com'),
(217, 'Michel', 'Rokhaya', '75', 'rokhaya.michel217@example.com'),
(218, 'Chevalier', 'Elise', '22', 'elise.chevalier218@example.com'),
(219, 'Laurent', 'Yanis', '33', 'yanis.laurent219@example.com'),
(220, 'Laurent', 'Jean', '29', 'jean.laurent220@example.com'),
(221, 'Petit', 'Marie', '49', 'marie.petit221@example.com'),
(222, 'Robin', 'Charlotte', '44', 'charlotte.robin222@example.com'),
(223, 'Fontaine', 'Charlotte', '44', 'charlotte.fontaine223@example.com'),
(224, 'Thomas', 'Elise', '22', 'elise.thomas224@example.com'),
(225, 'Roux', 'Oumar', '22', 'oumar.roux225@example.com'),
(226, 'Robin', 'Benjamin', '76', 'benjamin.robin226@example.com'),
(227, 'Chevalier', 'Pierre', '75', 'pierre.chevalier227@example.com'),
(228, 'Michel', 'Khadija', '44', 'khadija.michel228@example.com'),
(229, 'Michel', 'Thomas', '76', 'thomas.michel229@example.com'),
(230, 'Sarr', 'Souleymane', '22', 'souleymane.sarr230@example.com'),
(231, 'Bertrand', 'Nadia', '33', 'nadia.bertrand231@example.com'),
(232, 'Sow', 'Paul', '35', 'paul.sow232@example.com'),
(233, 'Dubois', 'Marie', '22', 'marie.dubois233@example.com'),
(234, 'Gueye', 'Ibrahima', '75', 'ibrahima.gueye234@example.com'),
(235, 'Richard', 'Mathieu', '29', 'mathieu.richard235@example.com'),
(236, 'Diop', 'David', '76', 'david.diop236@example.com'),
(237, 'Cissé', 'Laura', '59', 'laura.cisse237@example.com'),
(238, 'Lefebvre', 'Aissatou', '67', 'aissatou.lefebvre238@example.com'),
(239, 'Ndiaye', 'Antoine', '75', 'antoine.ndiaye239@example.com'),
(240, 'Vincent', 'Sophie', '35', 'sophie.vincent240@example.com'),
(241, 'Laurent', 'Chloé', '13', 'chloe.laurent241@example.com'),
(242, 'Laurent', 'Marie', '33', 'marie.laurent242@example.com'),
(243, 'Robin', 'Thomas', '33', 'thomas.robin243@example.com'),
(244, 'Bernard', 'Antoine', '31', 'antoine.bernard244@example.com'),
(245, 'Michel', 'Rayan', '33', 'rayan.michel245@example.com'),
(246, 'Petit', 'Yanis', '33', 'yanis.petit246@example.com'),
(247, 'Dubois', 'Laura', '13', 'laura.dubois247@example.com'),
(248, 'Chevalier', 'Adam', '22', 'adam.chevalier248@example.com'),
(249, 'Simon', 'Sarah', '59', 'sarah.simon249@example.com'),
(250, 'Petit', 'Alioune', '56', 'alioune.petit250@example.com'),
(251, 'Sow', 'Léna', '56', 'lena.sow251@example.com'),
(252, 'Bertrand', 'Hugo', '67', 'hugo.bertrand252@example.com'),
(253, 'Bertrand', 'Sophie', '29', 'sophie.bertrand253@example.com'),
(254, 'Lefebvre', 'Rayan', '22', 'rayan.lefebvre254@example.com'),
(255, 'Dubois', 'Inès', '67', 'ines.dubois255@example.com'),
(256, 'Cissé', 'Maxime', '34', 'maxime.cisse256@example.com'),
(257, 'Diop', 'Hugo', '31', 'hugo.diop257@example.com'),
(258, 'Diallo', 'Souleymane', '31', 'souleymane.diallo258@example.com'),
(259, 'Bertrand', 'Aurélie', '34', 'aurelie.bertrand259@example.com'),
(260, 'Sarr', 'Camille', '13', 'camille.sarr260@example.com'),
(261, 'Lefebvre', 'Hugo', '49', 'hugo.lefebvre261@example.com'),
(262, 'Fall', 'Simon', '35', 'simon.fall262@example.com'),
(263, 'Sow', 'Sophie', '76', 'sophie.sow263@example.com'),
(264, 'Gueye', 'Souleymane', '59', 'souleymane.gueye264@example.com'),
(265, 'Roux', 'Fatou', '49', 'fatou.roux265@example.com'),
(266, 'Diallo', 'Khadija', '59', 'khadija.diallo266@example.com'),
(267, 'Faye', 'Nadia', '59', 'nadia.faye267@example.com'),
(268, 'Chevalier', 'Rokhaya', '67', 'rokhaya.chevalier268@example.com'),
(269, 'Sow', 'Jean', '22', 'jean.sow269@example.com'),
(270, 'Diallo', 'Quentin', '31', 'quentin.diallo270@example.com'),
(271, 'Diop', 'Souleymane', '49', 'souleymane.diop271@example.com'),
(272, 'Simon', 'Oumar', '56', 'oumar.simon272@example.com'),
(273, 'Bernard', 'Jean', '35', 'jean.bernard273@example.com'),
(274, 'David', 'Fatou', '56', 'fatou.david274@example.com'),
(275, 'Sow', 'Laura', '13', 'laura.sow275@example.com'),
(276, 'Bernard', 'Romain', '22', 'romain.bernard276@example.com'),
(277, 'Fall', 'Jean', '59', 'jean.fall277@example.com'),
(278, 'Simon', 'Mamadou', '13', 'mamadou.simon278@example.com'),
(279, 'Petit', 'Léna', '13', 'lena.petit279@example.com'),
(280, 'Sarr', 'Claire', '31', 'claire.sarr280@example.com'),
(281, 'Gueye', 'Charlotte', '59', 'charlotte.gueye281@example.com'),
(282, 'Diop', 'David', '59', 'david.diop282@example.com'),
(283, 'Sarr', 'Claire', '49', 'claire.sarr283@example.com'),
(284, 'Laurent', 'Amandine', '34', 'amandine.laurent284@example.com'),
(285, 'Cissé', 'Claire', '75', 'claire.cisse285@example.com'),
(286, 'Sarr', 'Antoine', '34', 'antoine.sarr286@example.com'),
(287, 'Simon', 'Louis', '49', 'louis.simon287@example.com'),
(288, 'Vincent', 'Oumar', '13', 'oumar.vincent288@example.com'),
(289, 'Dubois', 'Laura', '13', 'laura.dubois289@example.com'),
(290, 'Lefebvre', 'Mamadou', '34', 'mamadou.lefebvre290@example.com'),
(291, 'Sanchez', 'Sophie', '22', 'sophie.sanchez291@example.com'),
(292, 'Michel', 'Oumar', '56', 'oumar.michel292@example.com'),
(293, 'Robert', 'Aurélie', '33', 'aurelie.robert293@example.com'),
(294, 'Fall', 'Léna', '49', 'lena.fall294@example.com'),
(295, 'Lefebvre', 'Khadija', '67', 'khadija.lefebvre295@example.com'),
(296, 'Robert', 'Pauline', '29', 'pauline.robert296@example.com'),
(297, 'Bernard', 'Amandine', '13', 'amandine.bernard297@example.com'),
(298, 'Diop', 'Adam', '56', 'adam.diop298@example.com'),
(299, 'Michel', 'Khadija', '22', 'khadija.michel299@example.com'),
(300, 'Lefebvre', 'Benjamin', '49', 'benjamin.lefebvre300@example.com'),
(301, 'Lefebvre', 'Maxime', '13', 'maxime.lefebvre301@example.com'),
(302, 'Vincent', 'Victor', '34', 'victor.vincent302@example.com'),
(303, 'Gueye', 'Lucas', '59', 'lucas.gueye303@example.com'),
(304, 'Lefebvre', 'Sarah', '56', 'sarah.lefebvre304@example.com'),
(305, 'Petit', 'Amandine', '75', 'amandine.petit305@example.com'),
(306, 'Dubois', 'Victor', '76', 'victor.dubois306@example.com'),
(307, 'Vincent', 'Charlotte', '75', 'charlotte.vincent307@example.com'),
(308, 'Michel', 'Laura', '31', 'laura.michel308@example.com'),
(309, 'Dubois', 'Louis', '67', 'louis.dubois309@example.com'),
(310, 'Robert', 'David', '49', 'david.robert310@example.com'),
(311, 'Laurent', 'Maxime', '33', 'maxime.laurent311@example.com'),
(312, 'Sanchez', 'Nadia', '76', 'nadia.sanchez312@example.com'),
(313, 'Chevalier', 'Fatou', '75', 'fatou.chevalier313@example.com'),
(314, 'Ndiaye', 'Lucas', '33', 'lucas.ndiaye314@example.com'),
(315, 'Fontaine', 'Inès', '31', 'ines.fontaine315@example.com'),
(316, 'Bertrand', 'Benjamin', '29', 'benjamin.bertrand316@example.com'),
(317, 'Petit', 'Chloé', '13', 'chloe.petit317@example.com'),
(318, 'Vincent', 'Mamadou', '69', 'mamadou.vincent318@example.com'),
(319, 'Sarr', 'Rayan', '35', 'rayan.sarr319@example.com'),
(320, 'David', 'Alice', '69', 'alice.david320@example.com'),
(321, 'Thomas', 'Camille', '76', 'camille.thomas321@example.com'),
(322, 'Petit', 'Thomas', '33', 'thomas.petit322@example.com'),
(323, 'Garcia', 'Rokhaya', '76', 'rokhaya.garcia323@example.com'),
(324, 'Thomas', 'Pierre', '31', 'pierre.thomas324@example.com'),
(325, 'Ndiaye', 'Sarah', '29', 'sarah.ndiaye325@example.com'),
(326, 'Lefebvre', 'Ibrahima', '75', 'ibrahima.lefebvre326@example.com'),
(327, 'Dubois', 'Nicolas', '69', 'nicolas.dubois327@example.com'),
(328, 'Cissé', 'Laura', '67', 'laura.cisse328@example.com'),
(329, 'David', 'Claire', '31', 'claire.david329@example.com'),
(330, 'Ba', 'Mathieu', '75', 'mathieu.ba330@example.com'),
(331, 'Laurent', 'Paul', '56', 'paul.laurent331@example.com'),
(332, 'Sow', 'Paul', '22', 'paul.sow332@example.com'),
(333, 'Fall', 'Manon', '31', 'manon.fall333@example.com'),
(334, 'Simon', 'Hugo', '75', 'hugo.simon334@example.com'),
(335, 'Chevalier', 'Mathieu', '33', 'mathieu.chevalier335@example.com'),
(336, 'Ba', 'Sarah', '33', 'sarah.ba336@example.com'),
(337, 'Gueye', 'Mathieu', '29', 'mathieu.gueye337@example.com'),
(338, 'Fall', 'Rokhaya', '69', 'rokhaya.fall338@example.com'),
(339, 'Robin', 'Romain', '44', 'romain.robin339@example.com'),
(340, 'Dubois', 'Awa', '29', 'awa.dubois340@example.com'),
(341, 'Roux', 'Awa', '13', 'awa.roux341@example.com'),
(342, 'Ba', 'Simon', '35', 'simon.ba342@example.com'),
(343, 'Cissé', 'Oumar', '75', 'oumar.cisse343@example.com'),
(344, 'Bernard', 'Benjamin', '31', 'benjamin.bernard344@example.com'),
(345, 'Robert', 'Romain', '35', 'romain.robert345@example.com'),
(346, 'Roux', 'Amandine', '33', 'amandine.roux346@example.com'),
(347, 'Lefebvre', 'Manon', '75', 'manon.lefebvre347@example.com'),
(348, 'Sarr', 'Ibrahima', '22', 'ibrahima.sarr348@example.com'),
(349, 'Bertrand', 'Léna', '22', 'lena.bertrand349@example.com'),
(350, 'Lefebvre', 'Antoine', '13', 'antoine.lefebvre350@example.com'),
(351, 'Diop', 'Romain', '69', 'romain.diop351@example.com'),
(352, 'Richard', 'Lucas', '22', 'lucas.richard352@example.com'),
(353, 'Dubois', 'Chloé', '44', 'chloe.dubois353@example.com'),
(354, 'Gueye', 'Charlotte', '34', 'charlotte.gueye354@example.com'),
(355, 'Robin', 'Benjamin', '44', 'benjamin.robin355@example.com'),
(356, 'Faye', 'Elise', '33', 'elise.faye356@example.com'),
(357, 'Vincent', 'Rokhaya', '69', 'rokhaya.vincent357@example.com'),
(358, 'Robin', 'Nadia', '44', 'nadia.robin358@example.com'),
(359, 'Dubois', 'Antoine', '35', 'antoine.dubois359@example.com'),
(360, 'Robin', 'Thomas', '56', 'thomas.robin360@example.com'),
(361, 'Simon', 'Camille', '33', 'camille.simon361@example.com'),
(362, 'Diallo', 'Léna', '67', 'lena.diallo362@example.com'),
(363, 'Gueye', 'Sarah', '29', 'sarah.gueye363@example.com'),
(364, 'Cissé', 'Ibrahima', '69', 'ibrahima.cisse364@example.com'),
(365, 'Roux', 'Laura', '49', 'laura.roux365@example.com'),
(366, 'Michel', 'Maxime', '69', 'maxime.michel366@example.com'),
(367, 'Garcia', 'Adam', '34', 'adam.garcia367@example.com'),
(368, 'Fontaine', 'Paul', '75', 'paul.fontaine368@example.com'),
(369, 'David', 'Pauline', '35', 'pauline.david369@example.com'),
(370, 'Chevalier', 'Mamadou', '59', 'mamadou.chevalier370@example.com'),
(371, 'Diallo', 'Fatou', '76', 'fatou.diallo371@example.com'),
(372, 'Dubois', 'Louis', '75', 'louis.dubois372@example.com'),
(373, 'Bertrand', 'Antoine', '69', 'antoine.bertrand373@example.com'),
(374, 'Vincent', 'Oumar', '69', 'oumar.vincent374@example.com'),
(375, 'Cissé', 'Rayan', '76', 'rayan.cisse375@example.com'),
(376, 'Robert', 'Jean', '29', 'jean.robert376@example.com'),
(377, 'Ndiaye', 'Mathieu', '34', 'mathieu.ndiaye377@example.com'),
(378, 'Masson', 'Amandine', '13', 'amandine.masson378@example.com'),
(379, 'Dubois', 'Marie', '69', 'marie.dubois379@example.com'),
(380, 'Cissé', 'Maxime', '13', 'maxime.cisse380@example.com'),
(381, 'Simon', 'Elise', '34', 'elise.simon381@example.com'),
(382, 'Simon', 'Emma', '35', 'emma.simon382@example.com'),
(383, 'Chevalier', 'Hugo', '22', 'hugo.chevalier383@example.com'),
(384, 'Sow', 'Emma', '49', 'emma.sow384@example.com'),
(385, 'Fall', 'Khadija', '76', 'khadija.fall385@example.com'),
(386, 'Gueye', 'Rokhaya', '13', 'rokhaya.gueye386@example.com'),
(387, 'Robin', 'David', '34', 'david.robin387@example.com'),
(388, 'Petit', 'Sophie', '34', 'sophie.petit388@example.com'),
(389, 'Simon', 'Nadia', '67', 'nadia.simon389@example.com'),
(390, 'Fall', 'Sophie', '49', 'sophie.fall390@example.com'),
(391, 'Robert', 'Rayan', '22', 'rayan.robert391@example.com'),
(392, 'Chevalier', 'Léna', '22', 'lena.chevalier392@example.com'),
(393, 'Ndiaye', 'Mathieu', '34', 'mathieu.ndiaye393@example.com'),
(394, 'Thomas', 'Lucas', '56', 'lucas.thomas394@example.com'),
(395, 'Chevalier', 'Rayan', '67', 'rayan.chevalier395@example.com'),
(396, 'Bertrand', 'Sarah', '75', 'sarah.bertrand396@example.com'),
(397, 'Diallo', 'Inès', '67', 'ines.diallo397@example.com'),
(398, 'Petit', 'Marie', '59', 'marie.petit398@example.com'),
(399, 'Vincent', 'Rayan', '75', 'rayan.vincent399@example.com'),
(400, 'Fall', 'Camille', '76', 'camille.fall400@example.com'),
(401, NULL, NULL, NULL, 'moi@example.com'),
(402, NULL, NULL, NULL, 'amadou@example.com'),
(403, NULL, NULL, NULL, 'visiteur.test@example.com'),
(404, NULL, NULL, NULL, 'aladji@example.com');

-- --------------------------------------------------------

--
-- Doublure de structure pour la vue `v_tickets_visiteurs_commentaires`
-- (Voir ci-dessous la vue réelle)
--
CREATE TABLE `v_tickets_visiteurs_commentaires` (
`tik_id` int(11)
,`vit_id` int(11)
,`cpt_id` int(11)
,`tik_mdp` char(15)
,`tik_matricule` char(6)
,`tik_date_ajout` datetime
,`vit_nom` varchar(60)
,`vit_prenom` varchar(60)
,`vit_departement` varchar(3)
,`vit_email` varchar(300)
,`com_description` varchar(500)
,`com_etat` char(1)
,`com_date_ajout` datetime
);

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `t_actualite_act`
--
ALTER TABLE `t_actualite_act`
  ADD PRIMARY KEY (`act_id`),
  ADD KEY `fk_t_actualite_act_t_compte_cpt1_idx` (`cpt_id`);

--
-- Index pour la table `t_commentaire_com`
--
ALTER TABLE `t_commentaire_com`
  ADD PRIMARY KEY (`tik_id`),
  ADD KEY `fk_t_commentaire_com_t_ticket_tik1_idx` (`tik_id`);

--
-- Index pour la table `t_compte_cpt`
--
ALTER TABLE `t_compte_cpt`
  ADD PRIMARY KEY (`cpt_id`),
  ADD UNIQUE KEY `cpt_pseudo` (`cpt_pseudo`);

--
-- Index pour la table `t_exposant_exp`
--
ALTER TABLE `t_exposant_exp`
  ADD PRIMARY KEY (`exp_id`),
  ADD UNIQUE KEY `exp_code_exposant_UNIQUE` (`exp_code_exposant`),
  ADD KEY `fk_t_exposant_exp_t_compte_cpt1_idx` (`cpt_id`);

--
-- Index pour la table `t_expo_oeuvre_exo`
--
ALTER TABLE `t_expo_oeuvre_exo`
  ADD PRIMARY KEY (`exp_id`,`ovr_id`),
  ADD KEY `fk_t_exposant_exp_has_t_oeuvre_ovr_t_oeuvre_ovr1_idx` (`ovr_id`);

--
-- Index pour la table `t_langue_lan`
--
ALTER TABLE `t_langue_lan`
  ADD PRIMARY KEY (`lan_id`);

--
-- Index pour la table `t_oeuvre_ovr`
--
ALTER TABLE `t_oeuvre_ovr`
  ADD PRIMARY KEY (`ovr_id`),
  ADD UNIQUE KEY `ovr_code_UNIQUE` (`ovr_code`);

--
-- Index pour la table `t_oeuvre_vente_vet`
--
ALTER TABLE `t_oeuvre_vente_vet`
  ADD PRIMARY KEY (`vet_id`),
  ADD KEY `fk_t_oeuvre_vente_vet_t_exposant_exp1_idx` (`exp_id`);

--
-- Index pour la table `t_presentation_pre`
--
ALTER TABLE `t_presentation_pre`
  ADD PRIMARY KEY (`cpt_id`),
  ADD KEY `fk_t_presentation_pre_t_compte_cpt1_idx` (`cpt_id`);

--
-- Index pour la table `t_profil_pro`
--
ALTER TABLE `t_profil_pro`
  ADD PRIMARY KEY (`cpt_id`),
  ADD KEY `fk_t_profil_pro_t_compte_cpt1_idx` (`cpt_id`);

--
-- Index pour la table `t_ticket_tik`
--
ALTER TABLE `t_ticket_tik`
  ADD PRIMARY KEY (`tik_id`),
  ADD KEY `fk_t_ticket_tik_t_visiteur_vit1_idx` (`vit_id`),
  ADD KEY `fk_t_ticket_tik_t_compte_cpt1_idx` (`cpt_id`);

--
-- Index pour la table `t_traduction_tra`
--
ALTER TABLE `t_traduction_tra`
  ADD PRIMARY KEY (`ovr_id`,`lan_id`),
  ADD KEY `fk_t_oeuvre_ovr_has_t_langue_lan_t_langue_lan1_idx` (`lan_id`);

--
-- Index pour la table `t_visiteur_vit`
--
ALTER TABLE `t_visiteur_vit`
  ADD PRIMARY KEY (`vit_id`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `t_actualite_act`
--
ALTER TABLE `t_actualite_act`
  MODIFY `act_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT pour la table `t_compte_cpt`
--
ALTER TABLE `t_compte_cpt`
  MODIFY `cpt_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=38;

--
-- AUTO_INCREMENT pour la table `t_exposant_exp`
--
ALTER TABLE `t_exposant_exp`
  MODIFY `exp_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT pour la table `t_langue_lan`
--
ALTER TABLE `t_langue_lan`
  MODIFY `lan_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT pour la table `t_oeuvre_ovr`
--
ALTER TABLE `t_oeuvre_ovr`
  MODIFY `ovr_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT pour la table `t_oeuvre_vente_vet`
--
ALTER TABLE `t_oeuvre_vente_vet`
  MODIFY `vet_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT pour la table `t_ticket_tik`
--
ALTER TABLE `t_ticket_tik`
  MODIFY `tik_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1026;

--
-- AUTO_INCREMENT pour la table `t_visiteur_vit`
--
ALTER TABLE `t_visiteur_vit`
  MODIFY `vit_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=405;

-- --------------------------------------------------------

--
-- Structure de la vue `v_tickets_visiteurs_commentaires`
--
DROP TABLE IF EXISTS `v_tickets_visiteurs_commentaires`;

CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_tickets_visiteurs_commentaires`  AS SELECT `t_ticket_tik`.`tik_id` AS `tik_id`, `t_ticket_tik`.`vit_id` AS `vit_id`, `t_ticket_tik`.`cpt_id` AS `cpt_id`, `t_ticket_tik`.`tik_mdp` AS `tik_mdp`, `t_ticket_tik`.`tik_matricule` AS `tik_matricule`, `t_ticket_tik`.`tik_date_ajout` AS `tik_date_ajout`, `t_visiteur_vit`.`vit_nom` AS `vit_nom`, `t_visiteur_vit`.`vit_prenom` AS `vit_prenom`, `t_visiteur_vit`.`vit_departement` AS `vit_departement`, `t_visiteur_vit`.`vit_email` AS `vit_email`, `t_commentaire_com`.`com_description` AS `com_description`, `t_commentaire_com`.`com_etat` AS `com_etat`, `t_commentaire_com`.`com_date_ajout` AS `com_date_ajout` FROM ((`t_ticket_tik` left join `t_visiteur_vit` on(`t_ticket_tik`.`vit_id` = `t_visiteur_vit`.`vit_id`)) left join `t_commentaire_com` on(`t_ticket_tik`.`tik_id` = `t_commentaire_com`.`tik_id`)) ;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `t_actualite_act`
--
ALTER TABLE `t_actualite_act`
  ADD CONSTRAINT `fk_t_actualite_act_t_compte_cpt1` FOREIGN KEY (`cpt_id`) REFERENCES `t_compte_cpt` (`cpt_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Contraintes pour la table `t_commentaire_com`
--
ALTER TABLE `t_commentaire_com`
  ADD CONSTRAINT `fk_t_commentaire_com_t_ticket_tik1` FOREIGN KEY (`tik_id`) REFERENCES `t_ticket_tik` (`tik_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Contraintes pour la table `t_exposant_exp`
--
ALTER TABLE `t_exposant_exp`
  ADD CONSTRAINT `fk_t_exposant_exp_t_compte_cpt1` FOREIGN KEY (`cpt_id`) REFERENCES `t_compte_cpt` (`cpt_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Contraintes pour la table `t_expo_oeuvre_exo`
--
ALTER TABLE `t_expo_oeuvre_exo`
  ADD CONSTRAINT `fk_t_exposant_exp_has_t_oeuvre_ovr_t_exposant_exp1` FOREIGN KEY (`exp_id`) REFERENCES `t_exposant_exp` (`exp_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  ADD CONSTRAINT `fk_t_exposant_exp_has_t_oeuvre_ovr_t_oeuvre_ovr1` FOREIGN KEY (`ovr_id`) REFERENCES `t_oeuvre_ovr` (`ovr_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Contraintes pour la table `t_oeuvre_vente_vet`
--
ALTER TABLE `t_oeuvre_vente_vet`
  ADD CONSTRAINT `fk_t_oeuvre_vente_vet_t_exposant_exp1` FOREIGN KEY (`exp_id`) REFERENCES `t_exposant_exp` (`exp_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Contraintes pour la table `t_presentation_pre`
--
ALTER TABLE `t_presentation_pre`
  ADD CONSTRAINT `fk_t_presentation_pre_t_compte_cpt1` FOREIGN KEY (`cpt_id`) REFERENCES `t_compte_cpt` (`cpt_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Contraintes pour la table `t_profil_pro`
--
ALTER TABLE `t_profil_pro`
  ADD CONSTRAINT `fk_t_profil_pro_t_compte_cpt1` FOREIGN KEY (`cpt_id`) REFERENCES `t_compte_cpt` (`cpt_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Contraintes pour la table `t_ticket_tik`
--
ALTER TABLE `t_ticket_tik`
  ADD CONSTRAINT `fk_t_ticket_tik_t_compte_cpt1` FOREIGN KEY (`cpt_id`) REFERENCES `t_compte_cpt` (`cpt_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  ADD CONSTRAINT `fk_t_ticket_tik_t_visiteur_vit1` FOREIGN KEY (`vit_id`) REFERENCES `t_visiteur_vit` (`vit_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;

--
-- Contraintes pour la table `t_traduction_tra`
--
ALTER TABLE `t_traduction_tra`
  ADD CONSTRAINT `fk_t_oeuvre_ovr_has_t_langue_lan_t_langue_lan1` FOREIGN KEY (`lan_id`) REFERENCES `t_langue_lan` (`lan_id`) ON DELETE NO ACTION ON UPDATE NO ACTION,
  ADD CONSTRAINT `fk_t_oeuvre_ovr_has_t_langue_lan_t_oeuvre_ovr1` FOREIGN KEY (`ovr_id`) REFERENCES `t_oeuvre_ovr` (`ovr_id`) ON DELETE NO ACTION ON UPDATE NO ACTION;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
