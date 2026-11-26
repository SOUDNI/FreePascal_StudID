unit Jeu;
// DIJOSKA - V17 : Weekend
// Objectif : Fermer le poste le samedi et le dimanche.
// Test manuel : Jouer jusqu au samedi et verifier les deux jours de repos.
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
  Objets: array[1..8] of string =
    ('Cahier', 'Stylo', 'Telephone', 'Calculatrice', 'Sandwich', 'Cle USB', 'Journal', 'Radio');
  Gain = 10;
  Penalite = 8;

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
    sac: array[1..8] of boolean;
  end;
  TRegles = record
    interdit1, interdit2: integer;
  end;
  TPartie = record
    agent: string;
    date: TDateTime;
    solde: integer;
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

procedure AfficherEtat(p: TPartie);
begin
  Titre;
  writeln(DateTexte(p.date), ' | Agent : ', p.agent);
  writeln('Solde : ', p.solde, ' credits');
end;

procedure GenererRegles(var r: TRegles; date: TDateTime);
begin
  r.interdit1 := 6;
  r.interdit2 := 8;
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

procedure AfficherRegles(heure: integer; r: TRegles);
begin
  writeln('REGLEMENT');
  writeln('Carte universitaire obligatoire.');
  writeln('Autorisation obligatoire pour le departement Informatique.');
  writeln('Pass obligatoire a midi.');
  if heure >= 720 then writeln('Le pass est actuellement exige.');
  writeln('Aucun document falsifie ne doit etre accepte.');
  writeln('Objets interdits : ', Objets[r.interdit1], ', ', Objets[r.interdit2]);
end;

procedure GenererEtudiant(var e: TEtudiant; heure: integer; r: TRegles);
var i, faute: integer;
  d: integer;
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
  for i := 1 to 8 do e.sac[i] := random(2) = 0;
  e.sac[r.interdit1] := false;
  e.sac[r.interdit2] := false;
  // Une irregularite est ajoutee avec une probabilite determinee.
  if random(100) < 40 then
  begin
    faute := random(6) + 1;
    case faute of
      1: e.documents[1].present := false;
      2: if DocumentObligatoire(2, e.identite, heure) then
        e.documents[2].present := false
    else e.documents[1].present := false;
      3: if DocumentObligatoire(3, e.identite, heure) then
        e.documents[3].present := false
    else e.documents[1].present := false;
      4: begin
        d := random(NbDocs) + 1;
        e.documents[d].present := true;
        e.documents[d].identite.numero := e.identite.numero + 1;
      end;
      5: begin
        d := random(NbDocs) + 1;
        e.documents[d].present := true;
        e.documents[d].identite.nom := e.identite.nom + 'ov';
      end;
      6: e.sac[r.interdit1] := true;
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

procedure AfficherSac(e: TEtudiant);
var i: integer;
  vide: boolean;
begin
  writeln('CONTENU DU SAC :');
  vide := true;
  for i := 1 to 8 do
    if e.sac[i] then
  begin
    writeln('- ', Objets[i]);
    vide := false;
  end;
  if vide then writeln('Sac vide.');
end;

function IdentitesEgales(a, b: TIdentite): boolean;
begin
  IdentitesEgales := (a.nom = b.nom) and (a.prenom = b.prenom) and
    (a.numero = b.numero) and (a.departement = b.departement);
end;

function MotifRefus(e: TEtudiant; heure: integer; r: TRegles): string;
var i: integer;
begin
  MotifRefus := '';
  for i := 1 to NbDocs do
  begin
    if DocumentObligatoire(i, e.identite, heure) and (not e.documents[i].present) then
      MotifRefus := NomsDocs[i] + ' manquant(e)';
    if e.documents[i].present then
      if not IdentitesEgales(e.identite, e.documents[i].identite) then
        MotifRefus := NomsDocs[i] + ' falsifie(e)';
  end;
  if e.sac[r.interdit1] then MotifRefus := 'Objet interdit : ' + Objets[r.interdit1];
  if e.sac[r.interdit2] then MotifRefus := 'Objet interdit : ' + Objets[r.interdit2];
end;

procedure Controler(heure: integer; r: TRegles; var retour, accepte, correct: boolean);
var choix: integer;
  e: TEtudiant;
  motif: string;
begin
  GenererEtudiant(e, heure, r);
  writeln('Un etudiant se presente au poste.');
  if heure >= 720 then writeln('Session de midi')
  else writeln('Session du matin');
  AfficherRegles(heure, r);
  writeln('IDENTITE DECLAREE');
  AfficherIdentite(e.identite);
  repeat
    writeln('1. Identite declaree');
    writeln('2. Carte universitaire');
    writeln('3. Autorisation informatique');
    writeln('4. Pass de midi');
    writeln('5. Fouiller le sac');
    writeln('6. Relire les regles');
    writeln('7. Accepter     8. Refuser     0. Menu principal');
    choix := Choisir(0, 8);
    case choix of
      1: AfficherIdentite(e.identite);
      2: AfficherDocument(e, 1);
      3: AfficherDocument(e, 2);
      4: AfficherDocument(e, 3);
      5: AfficherSac(e);
      6: AfficherRegles(heure, r);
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
    motif := MotifRefus(e, heure, r);
    correct := accepte = (motif = '');
    if correct then writeln('Controle correct !')
    else writeln('Erreur de controle !');
    if motif = '' then writeln('Etudiant en regle.')
    else writeln('Motif : ', motif);
  end;
end;

procedure Journee(var p: TPartie; var retour: boolean);
var controles, heure: integer;
  accepte, correct: boolean;
  erreurs, acceptes: integer;
  r: TRegles;
  salaire, gainActuel, penaliteActuelle: integer;
begin
  controles := 0;
  heure := 360;
  erreurs := 0;
  acceptes := 0;
  GenererRegles(r, p.date);
  repeat
    AfficherEtat(p);
    writeln('Etudiant ', controles + 1, '/5');
    Controler(heure, r, retour, accepte, correct);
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
    gainActuel := Gain;
    penaliteActuelle := Penalite;
    salaire := (controles - erreurs) * gainActuel - erreurs * penaliteActuelle;
    p.solde := p.solde + salaire;
    writeln('Salaire net : ', salaire, ' credits');
    writeln('Solde : ', p.solde, ' credits');
    writeln('1. Jour suivant     0. Menu principal');
    retour := Choisir(0, 1) = 0;
  end;
end;

procedure NouvellePartie;
var p: TPartie;
  retour: boolean;
begin
  Titre;
  write('Nom de votre agent (0 pour revenir) : ');
  if eof(input) then halt;
  readln(p.agent);
  if p.agent = '0' then exit;
  if p.agent = '' then p.agent := 'Anonyme';
  p.date := EncodeDate(2056, 9, 4);
  retour := false;
  p.solde := 100;
  repeat
    // DayOfWeek : dimanche = 1 et samedi = 7.
    if (DayOfWeek(p.date) = 1) or (DayOfWeek(p.date) = 7) then
    begin
      AfficherEtat(p);
      writeln('REPOS - Poste ferme.');
      writeln('1. Continuer     0. Menu principal');
      retour := Choisir(0, 1) = 0;
    end
    else Journee(p, retour);
    if not retour then p.date := p.date + 1;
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
