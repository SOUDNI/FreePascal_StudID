unit Jeu;
// DIJOSKA - V12 : PassObligatoire
// Objectif : Exiger le pass pendant la session de midi.
// Test manuel : Verifier la regle des deux derniers controles de la journee.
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
  NbDocs = 3;
  NomsDocs: array[1..NbDocs] of string = ('Carte universitaire', 'Autorisation informatique', 'Pass de midi');

type
  TIdentite = record
    nom, prenom: string;
    numero, departement: integer;
  end;
  TDocument = record
    present: boolean;
    identite: TIdentite;
  end;
  TEtudiant = record
    identite: TIdentite;
    documents: array[1..NbDocs] of TDocument;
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

function DocumentObligatoire(d: integer; identite: TIdentite; heure: integer): boolean;
begin
  case d of
    1: DocumentObligatoire := true;
    2: DocumentObligatoire := identite.departement = 1;
    3: DocumentObligatoire := heure >= 720;
  else
    DocumentObligatoire := false;
  end;
end;

procedure AfficherRegles(heure: integer);
begin
  writeln('REGLEMENT');
  writeln('Carte universitaire obligatoire.');
  writeln('Autorisation obligatoire pour le departement Informatique.');
  writeln('Pass obligatoire a midi.');
  if heure >= 720 then writeln('Le pass est actuellement exige.');
end;

procedure GenererEtudiant(var e: TEtudiant; heure: integer);
var i, faute: integer;
begin
  e.identite.nom := Noms[random(8) + 1];
  e.identite.prenom := Prenoms[random(8) + 1];
  e.identite.numero := 100000 + random(900000);
  e.identite.departement := random(4) + 1;
  // On genere d abord un etudiant avec tous ses documents obligatoires.
  for i := 1 to NbDocs do
  begin
    e.documents[i].identite := e.identite;
    e.documents[i].present := DocumentObligatoire(i, e.identite, heure);
    if not e.documents[i].present then
      e.documents[i].present := random(2) = 0;
  end;
  // Une irregularite est ajoutee avec une probabilite determinee.
  if random(100) < 40 then
  begin
    faute := random(3) + 1;
    case faute of
      1: e.documents[1].present := false;
      2: if DocumentObligatoire(2, e.identite, heure) then
        e.documents[2].present := false
    else e.documents[1].present := false;
      3: if DocumentObligatoire(3, e.identite, heure) then
        e.documents[3].present := false
    else e.documents[1].present := false;
    end;
  end;
end;

procedure AfficherIdentite(i: TIdentite);
begin
  writeln('Nom         : ', i.nom);
  writeln('Prenom      : ', i.prenom);
  writeln('Numero      : ', i.numero);
  writeln('Departement : ', Departements[i.departement]);
end;

procedure AfficherDocument(e: TEtudiant; d: integer);
begin
  writeln('--- ', NomsDocs[d], ' ---');
  if e.documents[d].present then
    AfficherIdentite(e.documents[d].identite)
  else writeln('Document non presente.');
end;

function MotifRefus(e: TEtudiant; heure: integer): string;
var i: integer;
begin
  MotifRefus := '';
  for i := 1 to NbDocs do
  begin
    if DocumentObligatoire(i, e.identite, heure) and (not e.documents[i].present) then
      MotifRefus := NomsDocs[i] + ' manquant(e)';
  end;
end;

procedure Controler(heure: integer; var retour, accepte, correct: boolean);
var choix: integer;
  e: TEtudiant;
  motif: string;
begin
  GenererEtudiant(e, heure);
  writeln('Un etudiant se presente au poste.');
  if heure >= 720 then writeln('Session de midi')
  else writeln('Session du matin');
  AfficherRegles(heure);
  writeln('IDENTITE DECLAREE');
  AfficherIdentite(e.identite);
  repeat
    writeln('1. Identite declaree');
    writeln('2. Carte universitaire');
    writeln('3. Autorisation informatique');
    writeln('4. Pass de midi');
    writeln('6. Relire les regles');
    writeln('7. Accepter     8. Refuser     0. Menu principal');
    choix := Choisir(0, 8);
    case choix of
      1: AfficherIdentite(e.identite);
      2: AfficherDocument(e, 1);
      3: AfficherDocument(e, 2);
      4: AfficherDocument(e, 3);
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
    motif := MotifRefus(e, heure);
    correct := accepte = (motif = '');
    if correct then writeln('Controle correct !')
    else writeln('Erreur de controle !');
    if motif = '' then writeln('Etudiant en regle.')
    else writeln('Motif : ', motif);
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
      // Prototype : trois controles du matin, puis deux du midi.
      if controles = 3 then heure := 720;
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
