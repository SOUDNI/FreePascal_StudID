unit Jeu;
// DIJOSKA - V07 : Identite
// Objectif : Generer nom, prenom, numero et departement.
// Test manuel : Consulter plusieurs identites et verifier leurs variations.
{$mode objfpc}{$H+}

interface

procedure MenuPrincipal;

implementation

uses SysUtils;

const
  Jours: array[1..7] of string =
    ('Dimanche', 'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi');
  Mois: array[1..12] of string =
    ('janvier', 'fevrier', 'mars', 'avril', 'mai', 'juin', 'juillet',
  'aout', 'septembre', 'octobre', 'novembre', 'decembre');
  Noms: array[1..8] of string =
    ('Martin', 'Volkov', 'Bernard', 'Ivanov', 'Petit', 'Durand', 'Sokolov', 'Robert');
  Prenoms: array[1..8] of string =
    ('Alex', 'Nina', 'Lina', 'Lucas', 'Mila', 'Hugo', 'Anna', 'Mika');
  Departements: array[1..4] of string =
    ('Informatique', 'GEII', 'Gestion', 'Commerce');

type
  TIdentite = record
    nom, prenom: string;
    numero, departement: integer;
  end;
  TEtudiant = record
    identite: TIdentite;
    carte: boolean;
  end;

procedure Titre;
begin
  writeln;
  writeln('================================================');
  writeln('          D I J O S K A - PERMIS D''ETUDIER');
  writeln('================================================');
end;

function Choisir(minimum, maximum: integer): integer;
var saisie: string;
  choix, erreur: integer;
begin
  repeat
    write('Votre choix : ');
    if eof(input) then halt;
    readln(saisie);
    val(saisie, choix, erreur);
    if (erreur <> 0) or (choix < minimum) or (choix > maximum) then
      writeln('Choix incorrect. Reessayez.');
  until (erreur = 0) and (choix >= minimum) and (choix <= maximum);
  Choisir := choix;
end;

function DateTexte(date: TDateTime): string;
var annee, moisDate, jour: word;
begin
  DecodeDate(date, annee, moisDate, jour);
  DateTexte := Jours[DayOfWeek(date)] + ' ' + IntToStr(jour) + ' ' +
    Mois[moisDate] + ' ' + IntToStr(annee);
end;

procedure AfficherRegles(heure: integer);
begin
  writeln('REGLEMENT');
  writeln('Carte universitaire obligatoire.');
end;

procedure GenererEtudiant(var e: TEtudiant; heure: integer);
begin
  e.identite.nom := Noms[random(8) + 1];
  e.identite.prenom := Prenoms[random(8) + 1];
  e.identite.numero := 100000 + random(900000);
  e.identite.departement := random(4) + 1;
  e.carte := random(100) >= 40;
end;

procedure AfficherIdentite(i: TIdentite);
begin
  writeln('Nom         : ', i.nom);
  writeln('Prenom      : ', i.prenom);
  writeln('Numero      : ', i.numero);
  writeln('Departement : ', Departements[i.departement]);
end;

procedure Controler(heure: integer; var retour, accepte, correct: boolean);
var choix: integer;
  e: TEtudiant;
begin
  GenererEtudiant(e, heure);
  writeln('Un etudiant se presente au poste.');
  AfficherRegles(heure);
  writeln('IDENTITE DECLAREE');
  AfficherIdentite(e.identite);
  repeat
    writeln('1. Identite declaree');
    writeln('2. Carte universitaire');
    writeln('6. Relire les regles');
    writeln('7. Accepter     8. Refuser     0. Menu principal');
    choix := Choisir(0, 8);
    case choix of
      1: AfficherIdentite(e.identite);
      2: if e.carte then writeln('Carte presente.') else writeln('Carte absente.');
      6: AfficherRegles(heure);
      0, 7, 8: begin end;
    else
      writeln('Option non disponible dans cette version.');
    end;
  until (choix = 0) or (choix = 7) or (choix = 8);
  retour := choix = 0;
  accepte := choix = 7;
  correct := false;
  if not retour then
  begin
    correct := accepte = e.carte;
    if correct then writeln('Controle correct !')
    else writeln('Erreur de controle !');
  end;
end;

procedure Journee(agent: string; date: TDateTime; var retour: boolean);
var controles, heure: integer;
  accepte, correct: boolean;
  erreurs, acceptes: integer;
begin
  controles := 0;
  heure := 360;
  erreurs := 0;
  acceptes := 0;
  repeat
    Titre;
    writeln(DateTexte(date), ' | Agent : ', agent);
    writeln('Etudiant ', controles + 1, '/5');
    Controler(heure, retour, accepte, correct);
    if not retour then
    begin
      controles := controles + 1;
      if not correct then erreurs := erreurs + 1;
      if accepte then acceptes := acceptes + 1;
    end;
  until retour or (controles = 5);
  if not retour then
  begin
    writeln('BILAN JOURNALIER');
    writeln('Controles : ', controles);
    writeln('Acceptes : ', acceptes, ' | Refuses : ', controles - acceptes);
    writeln('Erreurs : ', erreurs);
    writeln('1. Jour suivant     0. Menu principal');
    retour := Choisir(0, 1) = 0;
  end;
end;

procedure NouvellePartie;
var agent: string;
  date: TDateTime;
  retour: boolean;
begin
  Titre;
  write('Nom de votre agent (0 pour revenir) : ');
  if eof(input) then halt;
  readln(agent);
  if agent = '0' then exit;
  if agent = '' then agent := 'Anonyme';
  date := EncodeDate(2056, 9, 4);
  retour := false;
  repeat
    Journee(agent, date, retour);
    if not retour then date := date + 1;
  until retour;
end;

procedure MenuPrincipal;
var choix: integer;
begin
  repeat
    Titre;
    writeln('1. Nouvelle partie');
    writeln('0. Quitter');
    choix := Choisir(0, 1);
    if choix = 1 then NouvellePartie;
  until choix = 0;
  writeln('Fin de service. Appuyez sur Entree pour fermer.');
  if not eof(input) then readln;
end;

end.
