<?php

use CodeIgniter\Router\RouteCollection;
use App\Controllers\Accueil;
use App\Controllers\Statique;
use App\Controllers\Compte;
use App\Controllers\Actualite;
use App\Controllers\Livreor;
use App\Controllers\Oeuvre;
use App\Controllers\Ticket;


/** @var RouteCollection $routes */
//$routes->get('/', 'Home::index');

$routes->get('/', [Accueil::class, 'afficher']);
$routes->get('statique', [Statique::class, 'afficher']);

$routes->get('compte/lister', [Compte::class, 'lister']);
$routes->get('compte/creer', [Compte::class, 'creer']);
$routes->post('compte/creer', [Compte::class, 'creer']);

$routes->get('actualite/afficher', [Actualite::class, 'afficher']);
$routes->get('actualite/afficher/(:num)', [Actualite::class, 'afficher']);

$routes->get('livreor/afficher', [LivreOr::class, 'afficher']);
$routes->get('livreor/ajouter', [Livreor::class, 'ajouter']);
$routes->post('livreor/ajouter', [Livreor::class, 'ajouter']);

$routes->get('oeuvre/afficher', [Oeuvre::class, 'afficher']);
$routes->get('oeuvre/(:segment)', [Oeuvre::class, 'fiche']);
$routes->get('oeuvre', [Oeuvre::class,'fiche']); // si le code de l oeuvre est absent 

$routes->get('compte/connecter', [Compte::class, 'connecter']);
$routes->post('compte/connecter', [Compte::class, 'connecter']);

$routes->get('compte/accueil', [Compte::class,'accueil']);

$routes->get('compte/deconnecter', [Compte::class, 'deconnecter']);
$routes->get('compte/afficher_profil', [Compte::class, 'afficher_profil']);

$routes->get('compte/modifier_profil', [Compte::class, 'modifier_profil']);
$routes->post('compte/modifier_profil', [Compte::class, 'modifier_profil']);


$routes->get('ticket/lister', [Ticket::class,'lister']);
$routes->get('ticket/generer', [Ticket::class,'generer']);
$routes->post('ticket/generer', [Ticket::class,'generer']);
$routes->post('ticket/supprimer', [Ticket::class,'supprimer']);

$routes->post('ticket/moderer', [Ticket::class,'moderer']);

$routes->post('compte/moderer', [Compte::class,'moderer']);