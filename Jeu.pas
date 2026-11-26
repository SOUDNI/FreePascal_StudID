unit Jeu;
// DIJOSKA - V04 : Decisions
// Objectif : Accepter ou refuser un etudiant.
// Test manuel : Accepter un etudiant puis en refuser un autre.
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

procedure Controler(heure: integer; var retour, accepte, correct: boolean);
var choix: integer;
begin
  writeln('Un etudiant se presente au poste.');
  repeat
    writeln('7. Accepter     8. Refuser     0. Menu principal');
    choix := Choisir(0, 8);
    case choix of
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
    if accepte then writeln('Etudiant accepte.')
    else writeln('Etudiant refuse.');
  end;
end;

procedure Journee(agent: string; date: TDateTime; var retour: boolean);
var controles, heure: integer;
  accepte, correct: boolean;
begin
  controles := 0;
  heure := 360;
  repeat
    Titre;
    writeln(DateTexte(date), ' | Agent : ', agent);
    writeln('Etudiant ', controles + 1, '/1');
    Controler(heure, retour, accepte, correct);
    if not retour then
    begin
      controles := controles + 1;
    end;
  until retour or (controles = 1);
  if not retour then
  begin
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
