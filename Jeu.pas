unit Jeu;
// DIJOSKA - V03 : Date
// Objectif : Afficher la date et avancer d un jour.
// Test manuel : Verifier le 4 septembre 2056 puis passer au 5.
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
    Titre;
    writeln(DateTexte(date), ' | Agent : ', agent);
    writeln('1. Jour suivant     0. Menu principal');
    retour := Choisir(0, 1) = 0;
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
