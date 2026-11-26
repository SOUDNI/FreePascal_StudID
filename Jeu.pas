unit Jeu;
// DIJOSKA - V22 : Finale
// Objectif : Ajouter deux bonus hebdomadaires et leur expiration.
// Test manuel : Payer le loyer, acheter les bonus, verifier leurs effets puis leur expiration.
{$mode objfpc}{$H+}

interface

procedure MenuPrincipal;

implementation

uses SysUtils, Crt;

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
  Loyer = 300;
  PrixPrime = 60;
  PrixAssurance = 45;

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
    difficulte: integer;
    prime, assurance: boolean;
  end;

// Affichage retro avec les couleurs standard de Free Pascal.
procedure Bandeau(texte: string; couleur: byte);
begin
  TextBackground(couleur);
  TextColor(White);
  writeln('  ', texte, StringOfChar(' ', 76 - Length(texte)));
  TextBackground(Black);
  TextColor(LightGray);
end;

procedure Titre;
begin
  TextBackground(Black);
  TextColor(LightGray);
  ClrScr;
  Bandeau('D I J O S K A   /   PERMIS D''ETUDIER', DarkGray);
  Bandeau('CONSEIL SUPREME  -  POSTE DE CONTROLE 01', Brown);
  writeln;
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

function HeureTexte(minutes: integer): string;
var texte: string;
begin
  texte := IntToStr(minutes div 60) + 'h';
  if minutes mod 60 < 10 then texte := texte + '0';
  HeureTexte := texte + IntToStr(minutes mod 60);
end;

procedure AfficherEtat(p: TPartie);
begin
  Titre;
  writeln(DateTexte(p.date), ' | Agent : ', p.agent);
  writeln('Solde : ', p.solde, ' credits');
  case p.difficulte of
    1: writeln('Difficulte : Facile (25%)');
    2: writeln('Difficulte : Normal (45%)');
    3: writeln('Difficulte : Difficile (65%)');
  end;
  if p.prime then writeln('Bonus actif : prime de rendement');
  if p.assurance then writeln('Bonus actif : assurance anti-erreur');
end;

procedure GenererRegles(var r: TRegles; date: TDateTime);
var jour: integer;
begin
  jour := Trunc(date - EncodeDate(2056, 9, 4));
  r.interdit1 := (jour mod 8) + 1;
  r.interdit2 := ((jour + 3) mod 8) + 1;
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
  TextColor(Yellow);
  writeln('REGLEMENT OFFICIEL');
  TextColor(LightGray);
  writeln('Carte universitaire obligatoire.');
  writeln('Autorisation obligatoire pour le departement Informatique.');
  writeln('Pass obligatoire a midi.');
  if heure >= 720 then writeln('Le pass est actuellement exige.');
  writeln('Aucun document falsifie ne doit etre accepte.');
  writeln('Objets interdits : ', Objets[r.interdit1], ', ', Objets[r.interdit2]);
end;

procedure GenererEtudiant(var e: TEtudiant; heure: integer; r: TRegles; difficulte: integer);
var i, faute: integer;
  d: integer;
  risque: integer;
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
  case difficulte of
    1: risque := 25;
    2: risque := 45;
  else
    risque := 65;
  end;
  // Une irregularite est ajoutee avec une probabilite determinee.
  if random(100) < risque then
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
  Bandeau(NomsDocs[d], Blue);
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

// Le bureau est redessine apres chaque consultation.
procedure Controler(p: TPartie; heure: integer; r: TRegles; difficulte: integer; var retour, accepte, correct: boolean);
var choix, vue: integer;
  e: TEtudiant;
  motif: string;
begin
  GenererEtudiant(e, heure, r, difficulte);
  vue := 1;
  repeat
    AfficherEtat(p);
    writeln('POSTE OUVERT  |  ', HeureTexte(heure));
    writeln;
    Bandeau('FILE D''ATTENTE                  |  GUICHET 01', DarkGray);
    TextColor(DarkGray);
    writeln('   O     O     O                |      _____');
    writeln('  /|\   /|\   /|\               |     | o o |');
    writeln('  / \   / \   / \               |     |_____|');
    TextColor(LightGray);
    writeln('--------------------------------+---------------------------------------------');
    Bandeau('IDENTITE DECLAREE', Brown);
    AfficherIdentite(e.identite);
    writeln;
    Bandeau('BUREAU / DOCUMENT EN CONSULTATION', DarkGray);
    case vue of
      1: AfficherRegles(heure, r);
      2, 3, 4: AfficherDocument(e, vue - 1);
      5: AfficherSac(e);
      6: AfficherRegles(heure, r);
    end;
    writeln;
    Bandeau('1. Identite / regles   2. Carte   3. Autorisation   4. Pass', DarkGray);
    writeln('  5. Fouiller le sac     6. Reglement     0. Menu principal');
    TextColor(LightGreen);
    write('  [7] ACCEPTER');
    TextColor(LightRed);
    writeln('           [8] REFUSER');
    TextColor(LightGray);
    choix := Choisir(0, 8);
    if (choix >= 1) and (choix <= 6) then vue := choix;
  until (choix = 0) or (choix = 7) or (choix = 8);
  retour := choix = 0;
  accepte := choix = 7;
  correct := false;
  if not retour then
  begin
    motif := MotifRefus(e, heure, r);
    correct := accepte = (motif = '');
    if correct then Bandeau('CONTROLE CORRECT', Green)
    else Bandeau('ERREUR DE CONTROLE', Red);
    if motif = '' then writeln('Etudiant en regle.')
    else writeln('Motif : ', motif);
    writeln('1. Continuer     0. Menu principal');
    retour := Choisir(0, 1) = 0;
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
    writeln('Etudiant ', controles + 1, '/14');
    Controler(p, heure, r, p.difficulte, retour, accepte, correct);
    if not retour then
    begin
      controles := controles + 1;
      if not correct then erreurs := erreurs + 1;
      if accepte then acceptes := acceptes + 1;
      heure := heure + 15;
      if heure = 480 then
      begin
        writeln('8h00 : fermeture du poste jusqu''a 12h00.');
        writeln('1. Reprendre a midi     0. Menu principal');
        retour := Choisir(0, 1) = 0;
        heure := 720;
      end;
    end;
  until retour or (controles = 14);
  if not retour then
  begin
    Bandeau('BILAN JOURNALIER', Brown);
    writeln('Controles : ', controles);
    writeln('Acceptes : ', acceptes, ' | Refuses : ', controles - acceptes);
    writeln('Erreurs : ', erreurs);
    gainActuel := Gain;
    penaliteActuelle := Penalite;
    if p.prime then gainActuel := Gain + 3;
    if p.assurance then penaliteActuelle := 3;
    salaire := (controles - erreurs) * gainActuel - erreurs * penaliteActuelle;
    p.solde := p.solde + salaire;
    writeln('Salaire net : ', salaire, ' credits');
    writeln('Solde : ', p.solde, ' credits');
    writeln('13h30 - Fin du service.');
    writeln('1. Jour suivant     0. Menu principal');
    retour := Choisir(0, 1) = 0;
  end;
end;

procedure Facture(var p: TPartie; var retour: boolean);
var choix: integer;
begin
  // Les bonus de la semaine terminee expirent avant les achats.
  p.prime := false;
  p.assurance := false;
  p.solde := p.solde - Loyer;
  AfficherEtat(p);
  writeln('FACTURE DE FIN DE SEMAINE : ', Loyer, ' credits');
  if p.solde < 0 then
  begin
    writeln('PARTIE PERDUE : loyer non couvert.');
    writeln('0. Menu principal');
    Choisir(0, 0);
    retour := true;
  end
  else
  begin
    repeat
      writeln('Solde disponible : ', p.solde);
      writeln('1. Prime (+3 par bon controle) : ', PrixPrime, ' credits');
      writeln('2. Assurance (penalite de 3) : ', PrixAssurance, ' credits');
      if p.prime then writeln('Prime deja achetee.');
      if p.assurance then writeln('Assurance deja achetee.');
      writeln('3. Semaine suivante     0. Menu principal');
      choix := Choisir(0, 3);
      case choix of
        1: if p.prime then writeln('Bonus deja achete.')
      else if p.solde < PrixPrime then writeln('Solde insuffisant.')
      else begin
          p.solde := p.solde - PrixPrime;
          p.prime := true;
        end;
        2: if p.assurance then writeln('Bonus deja achete.')
      else if p.solde < PrixAssurance then writeln('Solde insuffisant.')
      else begin
          p.solde := p.solde - PrixAssurance;
          p.assurance := true;
        end;
      end;
    until (choix = 0) or (choix = 3);
    retour := choix = 0;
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
  writeln('1. Facile (25% d''etudiants irreguliers)');
  writeln('2. Normal (45%)');
  writeln('3. Difficile (65%)');
  writeln('0. Menu principal');
  p.difficulte := Choisir(0, 3);
  if p.difficulte = 0 then exit;
  p.date := EncodeDate(2056, 9, 4);
  retour := false;
  p.solde := 100;
  p.prime := false;
  p.assurance := false;
  repeat
    // DayOfWeek : dimanche = 1 et samedi = 7.
    if (DayOfWeek(p.date) = 1) or (DayOfWeek(p.date) = 7) then
    begin
      AfficherEtat(p);
      writeln('REPOS - Poste ferme.');
      writeln('1. Continuer     0. Menu principal');
      retour := Choisir(0, 1) = 0;
      if (DayOfWeek(p.date) = 1) and not retour then Facture(p, retour);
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
