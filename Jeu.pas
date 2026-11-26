unit Jeu;
// DIJOSKA - V01 : Menu
// Objectif : Creer le menu principal et quitter.
// Test manuel : Choisir 1, revenir avec 0, puis quitter.
{$mode objfpc}{$H+}

interface

procedure MenuPrincipal;

implementation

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

procedure NouvellePartie;
begin
  Titre;
  writeln('Prototype du poste de controle.');
  writeln('0. Menu principal');
  Choisir(0, 0);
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
