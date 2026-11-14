<?php

use CodeIgniter\Router\RouteCollection;
use App\Controllers\Accueil;
use App\Controllers\Statique;
use App\Controllers\Compte;
use App\Controllers\Actualite;
use App\Controllers\Livreor;
use App\Controllers\Oeuvre;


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


