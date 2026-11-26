unit Jeu;
// DIJOSKA - V24 : Bureau de controle
// Objectif : Ajouter deux bonus hebdomadaires et leur expiration.
// Test manuel : Payer le loyer, acheter les bonus, verifier leurs effets puis leur expiration.
{$mode objfpc}{$H+}

interface

procedure MenuPrincipal;

implementation

uses SysUtils, Crt;

// Valeurs fixes utilisees dans tout le jeu.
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
  // Montants en credits : salaire, penalite, loyer et prix des bonus.
  Gain = 10;
  Penalite = 8;
  Loyer = 300;
  PrixPrime = 60;
  PrixAssurance = 45;

type
  // Un record regroupe plusieurs informations dans une seule variable.
  TIdentite = record
    nom, prenom: string;
    numero, departement: integer;
  end;
  // Chaque document contient une identite et un indicateur de presence.
  TDocument = record
    present: boolean;
    identite: TIdentite;
  end;
  // Le sac utilise un booleen par objet : true signifie present.
  TEtudiant = record
    identite: TIdentite;
    documents: array[1..NbDocs] of TDocument;
    sac: array[1..8] of boolean;
  end;
  // Indices des deux objets interdits dans le tableau Objets.
  TRegles = record
    interdit1, interdit2: integer;
  end;
  // Informations conservees pendant toute la partie.
  TPartie = record
    agent: string;
    date: TDateTime;
    solde: integer;
    difficulte: integer;
    prime, assurance: boolean;
  end;

// Affichage retro avec les couleurs standard de Free Pascal.
// Affiche un titre sur un fond colore, puis retablit les couleurs normales.
procedure Bandeau(texte: string; couleur: byte);
begin
  TextBackground(couleur);
  TextColor(White);
  writeln('  ', texte, StringOfChar(' ', 76 - Length(texte)));
  TextBackground(Black);
  TextColor(LightGray);
end;

// Efface la console et affiche le titre du jeu.
procedure Titre;
begin
  TextBackground(Black);
  TextColor(LightGray);
  ClrScr;
  Bandeau('D I J O S K A   /   PERMIS D''ETUDIER', DarkGray);
  Bandeau('CONSEIL SUPREME  -  POSTE DE CONTROLE 01', Brown);
  writeln;
end;

// Demande un nombre compris entre minimum et maximum. Val convertit la saisie et indique si elle est incorrecte.
function Choisir(minimum, maximum: integer): integer;
var saisie: string;
  choix, erreur: integer;
begin
  repeat
    write('Votre choix : ');
    if eof(input) then halt;
    readln(saisie);
    // erreur vaut 0 si la conversion en entier a reussi.
    val(saisie, choix, erreur);
    if (erreur <> 0) or (choix < minimum) or (choix > maximum) then
      writeln('Choix incorrect. Reessayez.');
  until (erreur = 0) and (choix >= minimum) and (choix <= maximum);
  Choisir := choix;
end;

// Transforme la date en texte lisible grace aux tableaux Jours et Mois.
function DateTexte(date: TDateTime): string;
var annee, moisDate, jour: word;
begin
  DecodeDate(date, annee, moisDate, jour);
  DateTexte := Jours[DayOfWeek(date)] + ' ' + IntToStr(jour) + ' ' +
    Mois[moisDate] + ' ' + IntToStr(annee);
end;

// Convertit les minutes depuis minuit en heures et minutes.
function HeureTexte(minutes: integer): string;
var texte: string;
begin
  texte := IntToStr(minutes div 60) + 'h';
  if minutes mod 60 < 10 then texte := texte + '0';
  HeureTexte := texte + IntToStr(minutes mod 60);
end;

// Affiche les informations de la partie et les bonus actifs.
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

// Choisit deux objets interdits selon le nombre de jours ecoules depuis le debut.
procedure GenererRegles(var r: TRegles; date: TDateTime);
var jour: integer;
begin
  jour := Trunc(date - EncodeDate(2056, 9, 4));
  r.interdit1 := (jour mod 8) + 1;
  r.interdit2 := ((jour + 3) mod 8) + 1;
end;

// Indique si le document est exige selon le departement et l heure.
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

// Affiche les conditions que le joueur doit respecter.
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

// Cree une identite, des documents et un sac, puis ajoute eventuellement une infraction. var permet de modifier directement e.
procedure GenererEtudiant(var e: TEtudiant; heure: integer; r: TRegles; difficulte: integer);
var i, faute: integer;
  d: integer;
  risque: integer;
begin
  // Random(8) donne un entier de 0 a 7 : +1 correspond aux indices du tableau.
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
  // Chaque objet a une chance sur deux d etre present avant les interdictions.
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
    // Six types de fautes possibles : document absent, faux document ou objet interdit.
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

// Affiche les quatre informations d une identite.
procedure AfficherIdentite(i: TIdentite);
begin
  writeln('Nom         : ', i.nom);
  writeln('Prenom      : ', i.prenom);
  writeln('Numero      : ', i.numero);
  writeln('Departement : ', Departements[i.departement]);
end;

// Affiche le document demande uniquement si l etudiant le possede.
procedure AfficherDocument(e: TEtudiant; d: integer);
begin
  Bandeau(NomsDocs[d], Blue);
  if e.documents[d].present then
    AfficherIdentite(e.documents[d].identite)
  else writeln('Document non presente.');
end;

// Parcourt les huit objets et affiche ceux presents dans le sac.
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

// Renvoie vrai uniquement si les quatre informations correspondent.
function IdentitesEgales(a, b: TIdentite): boolean;
begin
  IdentitesEgales := (a.nom = b.nom) and (a.prenom = b.prenom) and
    (a.numero = b.numero) and (a.departement = b.departement);
end;

// Recherche une infraction. Une chaine vide signifie que l etudiant est en regle.
function MotifRefus(e: TEtudiant; heure: integer; r: TRegles): string;
var i: integer;
begin
  // On commence sans motif, puis on examine tous les documents et le sac.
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

// Dessine une zone coloree a une position fixe de la console.
// Remplit un rectangle de la console avec des espaces colores.
procedure Zone(x, y, largeur, hauteur: integer; fond: byte);
var ligne: integer;
begin
  TextBackground(fond);
  for ligne := y to y + hauteur - 1 do
  begin
    GotoXY(x, ligne);
    write(StringOfChar(' ', largeur));
  end;
end;

// Place le curseur aux coordonnees x et y et affiche le texte avec les couleurs choisies.
procedure EcrireLigne(x, y: integer; texte: string; fond, encre: byte);
begin
  GotoXY(x, y);
  TextBackground(fond);
  TextColor(encre);
  write(texte);
end;

// Dessine un visage avec des rectangles colores. Le numero fait varier la veste et les cheveux.
procedure Portrait(x, y, numero: integer);
var peau, cheveux, veste: byte;
begin
  peau := Brown;
  cheveux := Black;
  veste := Green;
  if numero mod 2 = 0 then veste := Blue;
  if numero mod 3 = 0 then cheveux := DarkGray;
  Zone(x, y, 16, 9, Black);
  Zone(x+4, y+1, 8, 2, cheveux);
  Zone(x+4, y+3, 8, 4, peau);
  EcrireLigne(x+5, y+4, 'o    o', peau, Black);
  EcrireLigne(x+7, y+6, '--', peau, Black);
  Zone(x+2, y+7, 12, 2, veste);
end;

// Dessine l interface complete. vue indique le document ou le sac selectionne.
procedure Bureau(p: TPartie; e: TEtudiant; heure: integer; r: TRegles; vue: integer);
var d, i, ligne: integer;
    ident: TIdentite;
    niveau: string;
begin
  TextBackground(Black); TextColor(LightGray); ClrScr;
  // Partie haute : titre, date, agent, heure et solde.
  Zone(1,1,116,3,DarkGray);
  EcrireLigne(43,2,'D I J O S K A  /  2056',DarkGray,White);
  Zone(1,4,116,2,Brown);
  EcrireLigne(3,4,'CONSEIL SUPREME | POSTE 01 | '+DateTexte(p.date),Brown,White);
  EcrireLigne(3,5,'Agent : '+Copy(p.agent,1,22)+'   |   '+HeureTexte(heure),Brown,White);
  case p.difficulte of
    1: niveau := 'Facile';
    2: niveau := 'Normal';
    3: niveau := 'Difficile';
  end;
  EcrireLigne(78,5,'Solde : '+IntToStr(p.solde)+' | '+niveau,Brown,White);
  // Dessin de la file d attente a gauche.
  Zone(2,7,53,12,DarkGray);
  EcrireLigne(4,7,'FILE D''ATTENTE',DarkGray,White);
  for i := 0 to 3 do
  begin
    Zone(5+i*12,10,6,3,Black);
    Zone(4+i*12,13,8,4,Black);
    Zone(5+i*12,17,2,1,Black);
    Zone(9+i*12,17,2,1,Black);
  end;
  // Guichet et identite declaree a droite.
  Zone(57,7,59,12,LightGray);
  EcrireLigne(59,7,'GUICHET 01',LightGray,Black);
  Portrait(60,9,e.identite.numero);
  EcrireLigne(79,10,'IDENTITE DECLAREE',LightGray,Black);
  EcrireLigne(79,12,e.identite.nom+' '+e.identite.prenom,LightGray,Black);
  EcrireLigne(79,14,'ID : '+IntToStr(e.identite.numero),LightGray,Black);
  EcrireLigne(79,16,Departements[e.identite.departement],LightGray,Black);
  // Bureau : document selectionne a gauche et reglement a droite.
  Zone(2,20,114,14,Brown);
  Zone(3,21,54,12,LightGray);
  Zone(59,21,56,12,LightGray);
  EcrireLigne(5,22,'DOCUMENT / INVENTAIRE',LightGray,Black);
  EcrireLigne(61,22,'REGLEMENT OFFICIEL',LightGray,Black);
  EcrireLigne(61,24,'Carte universitaire obligatoire.',LightGray,Black);
  EcrireLigne(61,25,'Autorisation : departement Informatique.',LightGray,Black);
  EcrireLigne(61,26,'Pass obligatoire a midi.',LightGray,Black);
  EcrireLigne(61,27,'Tout faux document doit etre refuse.',LightGray,Black);
  EcrireLigne(61,29,'OBJETS INTERDITS :',LightGray,Red);
  EcrireLigne(61,30,Objets[r.interdit1]+' / '+Objets[r.interdit2],LightGray,Black);
  if (vue >= 2) and (vue <= 4) then
  begin
    // Les choix 2, 3 et 4 correspondent aux documents 1, 2 et 3.
    d := vue-1;
    EcrireLigne(5,24,NomsDocs[d],LightGray,Blue);
    if e.documents[d].present then
    begin
      ident := e.documents[d].identite;
      EcrireLigne(5,26,'Nom : '+ident.nom,LightGray,Black);
      EcrireLigne(5,27,'Prenom : '+ident.prenom,LightGray,Black);
      EcrireLigne(5,28,'Numero : '+IntToStr(ident.numero),LightGray,Black);
      EcrireLigne(5,29,'Departement : '+Departements[ident.departement],LightGray,Black);
      Portrait(38,24,ident.numero);
    end
    else EcrireLigne(5,27,'DOCUMENT NON PRESENTE',LightGray,Red);
  end
  else if vue = 5 then
  begin
    ligne := 24;
    for i := 1 to 8 do
      if e.sac[i] then
      begin
        EcrireLigne(5,ligne,'- '+Objets[i],LightGray,Black);
        ligne := ligne+1;
      end;
    if ligne = 24 then EcrireLigne(5,24,'Sac vide.',LightGray,Black);
  end
  else EcrireLigne(5,25,'Selectionnez un document ci-dessous.',LightGray,Black);
  // Commandes du joueur et zones verte et rouge pour les decisions.
  Zone(2,35,114,3,DarkGray);
  EcrireLigne(4,35,'[1] Identite   [2] Carte   [3] Autorisation   [4] Pass   [5] Sac   [6] Reglement',DarkGray,White);
  EcrireLigne(4,37,'[0] Menu principal',DarkGray,White);
  Zone(2,39,55,3,Green); Zone(59,39,57,3,Red);
  EcrireLigne(20,40,'[7] ACCEPTER',Green,White);
  EcrireLigne(78,40,'[8] REFUSER',Red,White);
  TextBackground(Black); TextColor(LightGray);
  GotoXY(2,43);
end;

// Le bureau est redessine apres chaque consultation.
// Gere un etudiant jusqu a la decision du joueur. Les booleens transmis par var renvoient le resultat.
procedure Controler(p: TPartie; heure: integer; r: TRegles; difficulte: integer; var retour, accepte, correct: boolean);
var choix, vue: integer;
  e: TEtudiant;
  motif: string;
begin
  GenererEtudiant(e, heure, r, difficulte);
  // Le meme etudiant reste affiche pendant toutes les consultations.
  vue := 1;
  repeat
    Bureau(p, e, heure, r, vue);
    choix := Choisir(0, 8);
    if (choix >= 1) and (choix <= 6) then vue := choix;
  until (choix = 0) or (choix = 7) or (choix = 8);
  retour := choix = 0;
  accepte := choix = 7;
  correct := false;
  if not retour then
  begin
    motif := MotifRefus(e, heure, r);
    // Bonne decision : accepter un etudiant en regle ou refuser un etudiant en faute.
    correct := accepte = (motif = '');
    TextBackground(Black); ClrScr;
    if correct then Bandeau('CONTROLE CORRECT', Green)
    else Bandeau('ERREUR DE CONTROLE', Red);
    if motif = '' then writeln('Etudiant en regle.')
    else writeln('Motif : ', motif);
    writeln('1. Continuer     0. Menu principal');
    retour := Choisir(0, 1) = 0;
  end;
end;

// Gere les 14 controles, les horaires et le calcul du salaire journalier.
procedure Journee(var p: TPartie; var retour: boolean);
var controles, heure: integer;
  accepte, correct: boolean;
  erreurs, acceptes: integer;
  r: TRegles;
  salaire, gainActuel, penaliteActuelle: integer;
begin
  controles := 0;
  // Les heures sont stockees en minutes : 360 = 6h00.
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
      // Chaque controle termine fait avancer l horloge de 15 minutes.
      heure := heure + 15;
      // A 8h00, le poste ferme jusqu a midi (720 minutes).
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
    // Les bons controles rapportent de l argent, les erreurs en retirent.
    salaire := (controles - erreurs) * gainActuel - erreurs * penaliteActuelle;
    p.solde := p.solde + salaire;
    writeln('Salaire net : ', salaire, ' credits');
    writeln('Solde : ', p.solde, ' credits');
    writeln('13h30 - Fin du service.');
    writeln('1. Jour suivant     0. Menu principal');
    retour := Choisir(0, 1) = 0;
  end;
end;

// Retire le loyer, verifie la defaite et propose les bonus de la semaine suivante.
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

// Initialise les informations du joueur puis fait avancer les jours jusqu au retour au menu.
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
  // Valeurs de depart : 4 septembre 2056, 100 credits et aucun bonus.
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
    // Ajouter 1 a une date Pascal permet de passer au lendemain.
    if not retour then p.date := p.date + 1;
  until retour;
end;

// Permet de commencer une partie ou de quitter le programme.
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
