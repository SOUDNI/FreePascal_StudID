program Dijoska;
{$mode objfpc}{$H+}
// Importe l unite contenant les mecanismes du jeu.
uses Jeu;
begin
  // Initialise le hasard pour varier les etudiants a chaque lancement.
  randomize;
  // Lance le menu principal du jeu.
  MenuPrincipal;
end.
