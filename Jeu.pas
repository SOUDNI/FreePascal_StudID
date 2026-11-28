unit Jeu;
{$mode objfpc}{$H+}
interface
procedure MenuPrincipal;
implementation
uses Windows, SysUtils;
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

// Interface graphique Win32. Le jeu reste entierement en Free Pascal.
const
  LW=960; LH=600;
  Ink=$252322; Paper=$C8D0CE; RedInk=$4656A8; GreenInk=$557942;
  ScreenMenu=0; ScreenBrief=1; ScreenDesk=2; ScreenReport=3;
  ScreenWeekend=4; ScreenBills=5; ScreenLost=6; ScreenBreak=7;
  CardW=282; CardH=137;
  SND_ASYNC_LOCAL=1; SND_LOOP_LOCAL=8; SND_FILENAME_LOCAL=$20000;
function PlaySoundA(pszSound:PChar; hmod: HMODULE; fdwSound:DWORD):BOOL; stdcall; external 'winmm.dll' name 'PlaySoundA';
type
  TCardPos=record x,y:integer; end;
var
  Win: HWND; DC: HDC; FontNormal,FontSmall,FontLarge,FontTitle:HFONT;
  p:TPartie; e:TEtudiant; r:TRegles;
  Page,Heure,Controles,Erreurs,Acceptes,Salaire,Drag,DX,DY,Stamp:integer;
  Card:array[1..3] of TCardPos; Order:array[1..3] of integer;
  BagOpen,RulesOpen,MusicOn,Decided,CorrectDecision:boolean;
  Feedback,AgentInput,CurrentTrack:string;

function Col(r,g,b:byte):COLORREF;
begin Result:=RGB(r,g,b); end;
procedure Box(x,y,w,h:integer;c:COLORREF);
var b:HBRUSH; q:TRect;
begin
  q.Left:=x; q.Top:=y; q.Right:=x+w; q.Bottom:=y+h; b:=CreateSolidBrush(c); FillRect(DC,q,b); DeleteObject(b);
end;
procedure Frame(x,y,w,h:integer;c:COLORREF);
begin Box(x,y,w,2,c); Box(x,y+h-2,w,2,c); Box(x,y,2,h,c); Box(x+w-2,y,2,h,c); end;
procedure Txt(x,y:integer;const s:string;c:COLORREF;f:HFONT);
begin SelectObject(DC,f); SetTextColor(DC,c); SetBkMode(DC,TRANSPARENT); TextOutA(DC,x,y,PChar(s),Length(s)); end;
procedure Btn(x,y,w,h:integer;const s:string;c:COLORREF);
begin Box(x+3,y+4,w,h,Ink); Box(x,y,w,h,c); Frame(x,y,w,h,Ink); Box(x+2,y+2,w-4,2,Col(155,146,126)); Txt(x+9,y+(h-18) div 2,s,Col(243,230,202),FontNormal); end;
function Hit(x,y,a,b,w,h:integer):boolean;
begin Result:=(x>=a) and (y>=b) and (x<a+w) and (y<b+h); end;
function Clamp(n,a,b:integer):integer;
begin if n<a then n:=a; if n>b then n:=b; Result:=n; end;
procedure Refresh;
begin InvalidateRect(Win,nil,False); end;
procedure Track(const s:string);
var path:string;
begin
  if s=CurrentTrack then exit;
  CurrentTrack:=s; PlaySoundA(nil,0,0);
  if MusicOn then begin
    path:=ExtractFilePath(ParamStr(0))+'audio\'+s+'.wav';
    if FileExists(path) then PlaySoundA(PChar(path),0,SND_FILENAME_LOCAL or SND_ASYNC_LOCAL or SND_LOOP_LOCAL);
  end;
end;
procedure ToggleMusic;
var s:string;
begin MusicOn:=not MusicOn; s:=CurrentTrack; CurrentTrack:=''; Track(s); end;

// Portraits en pixel art originaux, reproduits de facon deterministe par numero.
procedure Person(x,y,k,id:integer);
var skin,hair,coat,shade:COLORREF;
  procedure PBox(a,b,w,h:integer;c:COLORREF);
  begin Box(x+a*k,y+b*k,w*k,h*k,c); end;
begin
  case id mod 4 of
    0:skin:=Col(180,141,108); 1:skin:=Col(222,181,137);
    2:skin:=Col(143,102,79); else skin:=Col(199,153,122); end;
  case (id div 7) mod 4 of
    0:hair:=Col(55,43,38); 1:hair:=Col(103,77,51);
    2:hair:=Col(108,105,95); else hair:=Col(42,40,41); end;
  case (id div 13) mod 4 of
    0:coat:=Col(76,88,82); 1:coat:=Col(92,65,58);
    2:coat:=Col(73,78,100); else coat:=Col(113,104,75); end;
  shade:=Col(90,66,55);
  PBox(2,2,20,19,Ink); PBox(5,1,14,2,hair); PBox(3,3,18,8,hair);
  PBox(5,5,14,14,skin); PBox(4,10,2,4,skin); PBox(19,10,2,4,skin);
  PBox(6,5,13,3,hair); PBox(5,7,3,4,hair); PBox(17,7,2,3,hair);
  if id mod 3=0 then begin PBox(3,4,4,12,hair); PBox(18,4,3,12,hair); end;
  PBox(8,10,3,1,shade); PBox(14,10,3,1,shade);
  PBox(9,11,2,1,Ink); PBox(14,11,2,1,Ink);
  PBox(12,12,2,3,shade); PBox(10,16,5,1,shade);
  if id mod 5=0 then begin PBox(8,15,3,1,hair); PBox(14,15,3,1,hair); end;
  PBox(9,19,6,3,skin); PBox(4,21,16,2,coat); PBox(1,23,22,6,coat);
  PBox(0,26,24,4,coat); PBox(10,22,4,8,Col(186,176,145));
  PBox(6,23,4,3,Ink); PBox(14,23,4,3,Ink);
end;
procedure QueueScene;
var i,j,x,y:integer;
begin
  Box(0,36,960,142,Col(122,126,112));
  Box(0,42,960,39,Col(98,104,94));
  for i:=0 to 11 do begin x:=i*92; Box(x,47,83,28,Col(110,115,103)); Box(x+8,55,17,13,Ink); Box(x+37,55,17,13,Ink); end;
  Box(0,86,960,8,Col(65,69,62)); Box(0,124,960,3,Col(70,74,65));
  for i:=0 to 19 do begin x:=i*49; Box(x,94,3,29,Col(71,75,64)); end;
  for j:=0 to 1 do for i:=0 to 11 do begin
    x:=15+i*39+(j*15); y:=98+j*25+((i*7) mod 6);
    if i<12-(Controles mod 8) then begin
      Box(x+3,y,9,10,Col(48,50,45)); Box(x,y+11,15,13,Col(57,61,55)); Box(x+2,y+24,4,8,Ink); Box(x+9,y+24,4,8,Ink);
    end;
  end;
  Box(515,78,14,100,Col(63,66,59)); Box(530,82,430,10,Col(70,73,64));
  Box(746,104,166,68,Col(79,83,72)); Frame(746,104,166,68,Ink);
  Txt(763,111,'POSTE 01',Paper,FontNormal); Txt(763,139,'ENTREE CAMPUS',Paper,FontSmall);
  Txt(12,39,'SECTEUR NORD  /  FILE DE CONTROLE',Paper,FontSmall);
end;
procedure Header;
var s:string;
begin
  Box(0,0,LW,36,Ink); Txt(12,8,'DIJOSKA // CONSEIL SUPREME',Paper,FontNormal);
  if Page<>ScreenMenu then Txt(425,8,FormatDateTime('dd/mm/yyyy',p.date)+'   '+HeureTexte(Heure)+'   '+IntToStr(p.solde)+' CR',Paper,FontNormal);
  if MusicOn then s:='SON ON' else s:='SON OFF';
  Txt(835,9,s,Paper,FontSmall);
end;
procedure DrawCard(d:integer);
var x,y:integer; a:TIdentite; c:COLORREF;
begin
  x:=Card[d].x; y:=Card[d].y;
  case d of 1:c:=Col(126,149,136); 2:c:=Col(160,137,111); else c:=Col(138,149,168); end;
  Box(x+4,y+4,CardW,CardH,Col(53,45,38)); Box(x,y,CardW,CardH,Col(222,210,177)); Frame(x,y,CardW,CardH,Ink);
  Box(x+2,y+2,CardW-4,25,c); Txt(x+8,y+5,NomsDocs[d],Ink,FontSmall);
  if not e.documents[d].present then begin
    Txt(x+18,y+43,'DOCUMENT NON PRESENTE',RedInk,FontNormal);
    if Decided and (d=1) then begin
      if Stamp=1 then c:=GreenInk else c:=RedInk;
      Frame(x+72,y+73,130,38,c);
      if Stamp=1 then Txt(x+85,y+83,'ACCEPTE',c,FontNormal) else Txt(x+85,y+83,'REFUSE',c,FontNormal);
    end;
    exit;
  end;
  a:=e.documents[d].identite;
  Txt(x+9,y+34,'Nom : '+a.nom,Ink,FontSmall); Txt(x+9,y+54,'Prenom : '+a.prenom,Ink,FontSmall);
  Txt(x+9,y+74,'ID : '+IntToStr(a.numero),Ink,FontSmall); Txt(x+9,y+94,Departements[a.departement],Ink,FontSmall);
  Box(x+210,y+33,60,78,Col(169,165,144)); Person(x+216,y+40,2,e.identite.numero);
  Txt(x+9,y+116,'DIJ / AUTORITE 2056',Ink,FontSmall);
  if Decided and (d=1) then begin
    if Stamp=1 then c:=GreenInk else c:=RedInk;
    Frame(x+72,y+73,130,38,c); Frame(x+76,y+77,122,30,c);
    if Stamp=1 then Txt(x+85,y+83,'ACCEPTE',c,FontNormal) else Txt(x+85,y+83,'REFUSE',c,FontNormal);
  end;
end;
procedure DrawRules;
begin
  Box(624,208,320,178,Ink); Box(628,212,312,170,Col(208,198,168));
  Txt(640,219,'REGLEMENT DU JOUR',Ink,FontNormal);
  Txt(640,246,'1. Carte universitaire obligatoire.',Ink,FontSmall);
  Txt(640,265,'2. Informatique : autorisation.',Ink,FontSmall);
  Txt(640,284,'3. A midi : pass obligatoire.',Ink,FontSmall);
  Txt(640,303,'4. Documents exacts uniquement.',Ink,FontSmall);
  Txt(640,325,'OBJETS INTERDITS',RedInk,FontSmall);
  Txt(640,345,Objets[r.interdit1]+' / '+Objets[r.interdit2],Ink,FontNormal);
end;
procedure DrawBag;
var i,y:integer;
begin
  Box(630,210,310,175,Ink); Box(634,214,302,167,Col(185,173,144));
  Txt(644,220,'INVENTAIRE DU SAC',Ink,FontNormal); y:=249;
  for i:=1 to 8 do if e.sac[i] then begin Txt(644+((y-249) div 112)*145,249+((y-249) mod 112),'- '+Objets[i],Ink,FontSmall); Inc(y,28); end;
  if y=249 then Txt(644,250,'Sac vide.',Ink,FontSmall);
end;
procedure DrawDesk;
var i:integer;
begin
  QueueScene;
  Box(0,178,304,350,Col(75,77,69)); Frame(0,178,304,350,Ink);
  Box(12,190,280,178,Col(43,48,44)); Frame(12,190,280,178,Ink);
  Person(103,207,5,e.identite.numero); Box(12,350,280,18,Col(91,83,66));
  Box(12,378,280,135,Col(191,185,158)); Frame(12,378,280,135,Ink);
  Txt(22,387,'IDENTITE DECLAREE',Ink,FontNormal);
  Txt(22,414,e.identite.prenom+' '+e.identite.nom,Ink,FontNormal);
  Txt(22,437,'ID : '+IntToStr(e.identite.numero),Ink,FontSmall);
  Txt(22,459,Departements[e.identite.departement],Ink,FontSmall);
  Txt(22,485,'ETUDIANT '+IntToStr(Controles+1)+' / 14',Ink,FontSmall);
  Box(304,178,656,350,Col(112,91,67));
  for i:=0 to 11 do Box(305,187+i*29,655,1,Col(126,103,77));
  Box(304,178,656,24,Col(75,68,56)); Txt(315,182,'BUREAU DE VERIFICATION  /  DEPLACEZ LES DOCUMENTS',Paper,FontSmall);
  for i:=1 to 3 do DrawCard(Order[i]);
  if RulesOpen then DrawRules;
  if BagOpen then DrawBag;
  Box(0,528,960,72,Ink);
  Btn(12,538,137,43,'[R] REGLES',Col(95,94,76)); Btn(160,538,126,43,'[S] SAC',Col(95,94,76));
  if not Decided then begin
    Btn(310,538,178,43,'[A] ACCEPTER',GreenInk); Btn(500,538,165,43,'[F] REFUSER',RedInk);
    Txt(681,546,'Comparez les papiers.',Paper,FontSmall); Txt(681,565,'ECHAP : MENU',Paper,FontSmall);
  end else begin
    Btn(310,538,178,43,'[ENTREE] SUITE',Col(94,103,85));
    if CorrectDecision then Txt(500,535,'CONTROLE CORRECT',Col(170,208,143),FontNormal)
    else Txt(500,535,'AVIS : ERREUR DE CONTROLE',Col(240,150,127),FontNormal);
    Txt(500,559,Feedback,Paper,FontSmall);
  end;
end;
procedure CenterPanel(const title,sub:string);
begin
  Box(0,36,LW,LH-36,Col(61,62,54)); Box(170,80,620,470,Col(29,31,29));
  Box(164,74,620,470,Col(185,179,150)); Frame(164,74,620,470,Ink);
  Box(166,76,616,84,Col(91,91,77)); Txt(188,91,title,Paper,FontLarge); Txt(189,132,sub,Paper,FontSmall);
end;
procedure DrawPage;
var i:integer; s:string;
begin
  Box(0,0,LW,LH,Ink);
  case Page of
    ScreenMenu:begin
      Box(0,36,LW,564,Col(49,52,47));
      for i:=0 to 11 do Box(i*87,76+(i mod 3)*17,76,340,Col(57,59,53));
      Box(0,411,LW,189,Col(40,43,39));
      Box(443,75,74,74,Col(135,135,109)); Frame(443,75,74,74,Ink);
      Box(455,91,50,9,Ink); Box(463,104,34,10,Ink); Box(473,117,14,20,Ink);
      Txt(303,170,'DIJOSKA',Col(213,204,170),FontTitle);
      Txt(280,237,'PERMIS D''ETUDIER // 2056',Paper,FontLarge);
      Txt(313,288,'NOM DE L''AGENT :',Paper,FontNormal);
      Box(310,312,340,35,Col(210,201,175)); Frame(310,312,340,35,Ink);
      Txt(320,320,AgentInput+'_',Ink,FontNormal);
      Txt(310,365,'CHOISISSEZ VOTRE AFFECTATION',Paper,FontSmall);
      Btn(310,390,108,43,'1 FACILE',Col(94,104,82)); Btn(426,390,108,43,'2 NORMAL',Col(94,104,82)); Btn(542,390,108,43,'3 DUR',Col(94,104,82));
      Btn(398,455,160,40,'QUITTER',Col(107,73,64)); Txt(300,552,'Le Conseil compte sur votre vigilance.',Paper,FontSmall);
    end;
    ScreenDesk:DrawDesk;
    ScreenBrief:begin
      CenterPanel('ORDRE DE SERVICE',DateTexte(p.date));
      Txt(190,185,'Agent : '+p.agent,Ink,FontNormal); Txt(190,220,'Le campus ouvre a 06h00.',Ink,FontNormal);
      Txt(190,255,'Examinez chaque identite, document et sac.',Ink,FontNormal);
      Txt(190,285,'Objets interdits : '+Objets[r.interdit1]+' / '+Objets[r.interdit2],RedInk,FontNormal);
      Txt(190,325,'14 controles. Pause de 08h00 a 12h00.',Ink,FontNormal);
      Txt(190,355,'Les erreurs sont deduites de votre salaire.',Ink,FontNormal);
      Btn(190,462,290,45,'[ENTREE] OUVRIR LE POSTE',GreenInk);
    end;
    ScreenBreak:begin CenterPanel('POSTE FERME','08h00 - 12h00'); Txt(190,210,'Le service reprend a midi.',Ink,FontNormal); Txt(190,245,'Le pass de midi devient obligatoire.',RedInk,FontNormal); Btn(190,462,290,45,'[ENTREE] REPRENDRE',GreenInk); end;
    ScreenReport:begin
      CenterPanel('RAPPORT JOURNALIER',DateTexte(p.date));
      Txt(190,190,'Controles : '+IntToStr(Controles)+' / 14',Ink,FontNormal);
      Txt(190,223,'Acceptes : '+IntToStr(Acceptes)+'   Refuses : '+IntToStr(Controles-Acceptes),Ink,FontNormal);
      Txt(190,256,'Erreurs : '+IntToStr(Erreurs),RedInk,FontNormal);
      Txt(190,310,'Salaire net : '+IntToStr(Salaire)+' CR',Ink,FontLarge);
      Txt(190,360,'Solde : '+IntToStr(p.solde)+' CR',Ink,FontLarge);
      Btn(190,462,290,45,'[ENTREE] JOUR SUIVANT',GreenInk);
    end;
    ScreenWeekend:begin CenterPanel('JOUR DE REPOS',DateTexte(p.date)); Txt(190,210,'Le poste de controle est ferme.',Ink,FontNormal); Btn(190,462,290,45,'[ENTREE] CONTINUER',GreenInk); end;
    ScreenBills:begin
      CenterPanel('FACTURE HEBDOMADAIRE','Loyer : 300 CR  /  Solde : '+IntToStr(p.solde)+' CR');
      s:='[1] PRIME 60 CR (+3 par bon controle)'; if p.prime then s:='PRIME DEJA ACHETEE'; Btn(190,206,530,48,s,Col(95,94,76));
      s:='[2] ASSURANCE 45 CR (penalite de 3)'; if p.assurance then s:='ASSURANCE DEJA ACHETEE'; Btn(190,274,530,48,s,Col(95,94,76));
      Txt(190,350,Feedback,RedInk,FontNormal); Btn(190,462,290,45,'[ENTREE] SEMAINE SUIVANTE',GreenInk);
    end;
    ScreenLost:begin CenterPanel('FIN D''AFFECTATION','Le loyer n''a pas ete couvert.'); Txt(190,210,'Solde : '+IntToStr(p.solde)+' CR',RedInk,FontLarge); Btn(190,462,290,45,'[ENTREE] MENU PRINCIPAL',RedInk); end;
  end;
  Header;
end;
procedure NewStudent;
var i:integer;
begin
  GenererEtudiant(e,Heure,r,p.difficulte); Decided:=false; Stamp:=0; Drag:=0; BagOpen:=false; RulesOpen:=false;
  for i:=1 to 3 do Order[i]:=i;
  Card[1].x:=316; Card[1].y:=211; Card[2].x:=628; Card[2].y:=211; Card[3].x:=470; Card[3].y:=371;
  Page:=ScreenDesk; Track('bureau');
end;
procedure PrepareDay;
begin
  Heure:=360; Controles:=0; Erreurs:=0; Acceptes:=0;
  if (DayOfWeek(p.date)=1) or (DayOfWeek(p.date)=7) then Page:=ScreenWeekend
  else begin GenererRegles(r,p.date); Page:=ScreenBrief; end;
  Track('bureau');
end;
procedure StartGame(level:integer);
begin
  p.agent:=AgentInput; if p.agent='' then p.agent:='Anonyme';
  p.difficulte:=level; p.date:=EncodeDate(2056,9,4); p.solde:=100; p.prime:=false; p.assurance:=false;
  PrepareDay;
end;
procedure ReturnMenu;
begin Page:=ScreenMenu; Track('menu'); end;
procedure Decide(approved:boolean);
var motif:string;
begin
  if Decided then exit;
  motif:=MotifRefus(e,Heure,r); CorrectDecision:=approved=(motif='');
  if approved then Stamp:=1 else Stamp:=2;
  if not CorrectDecision then Inc(Erreurs);
  if approved then Inc(Acceptes);
  if motif='' then Feedback:='Etudiant en regle.' else Feedback:=motif;
  Decided:=true; BagOpen:=false; RulesOpen:=false; Drag:=0;
  if GetCapture=Win then ReleaseCapture;
end;
procedure Advance;
var g,pen:integer;
begin
  case Page of
    ScreenBrief,ScreenBreak:NewStudent;
    ScreenDesk:if Decided then begin
      Inc(Controles); Inc(Heure,15);
      if Controles=14 then begin
        g:=Gain; pen:=Penalite; if p.prime then Inc(g,3); if p.assurance then pen:=3;
        Salaire:=(Controles-Erreurs)*g-Erreurs*pen; Inc(p.solde,Salaire); Page:=ScreenReport; Track('bilan');
      end else if Heure=480 then begin Heure:=720; Page:=ScreenBreak; end else NewStudent;
    end;
    ScreenReport,ScreenBills:begin p.date:=p.date+1; PrepareDay; end;
    ScreenWeekend:if DayOfWeek(p.date)=1 then begin
      p.prime:=false; p.assurance:=false; Dec(p.solde,Loyer); Feedback:='';
      if p.solde<0 then begin Page:=ScreenLost; Track('fin'); end else begin Page:=ScreenBills; Track('bilan'); end;
    end else begin p.date:=p.date+1; PrepareDay; end;
    ScreenLost:ReturnMenu;
  end;
end;
procedure Buy(n:integer);
begin
  Feedback:='';
  if n=1 then begin
    if p.prime then Feedback:='Prime deja active.' else if p.solde<PrixPrime then Feedback:='Solde insuffisant.'
    else begin Dec(p.solde,PrixPrime); p.prime:=true; end;
  end else begin
    if p.assurance then Feedback:='Assurance deja active.' else if p.solde<PrixAssurance then Feedback:='Solde insuffisant.'
    else begin Dec(p.solde,PrixAssurance); p.assurance:=true; end;
  end;
end;
procedure ToggleRules;
begin RulesOpen:=not RulesOpen; BagOpen:=false; end;
procedure ToggleBag;
begin BagOpen:=not BagOpen; RulesOpen:=false; end;
procedure MouseDown(x,y:integer);
var i,j,d:integer;
begin
  if Hit(x,y,820,0,140,36) then begin ToggleMusic; exit; end;
  case Page of
    ScreenMenu:begin
      if Hit(x,y,310,390,108,43) then StartGame(1)
      else if Hit(x,y,426,390,108,43) then StartGame(2)
      else if Hit(x,y,542,390,108,43) then StartGame(3)
      else if Hit(x,y,398,455,160,40) then DestroyWindow(Win);
    end;
    ScreenDesk:begin
      if Hit(x,y,12,538,137,43) then ToggleRules
      else if Hit(x,y,160,538,126,43) then ToggleBag
      else if Hit(x,y,310,538,178,43) then begin if Decided then Advance else Decide(true); end
      else if Hit(x,y,500,538,165,43) and (not Decided) then Decide(false)
      else if y<528 then begin
        if (RulesOpen or BagOpen) and Hit(x,y,624,208,320,178) then exit;
        for i:=3 downto 1 do begin
          d:=Order[i];
          if Hit(x,y,Card[d].x,Card[d].y,CardW,CardH) then begin
            Drag:=d; DX:=x-Card[d].x; DY:=y-Card[d].y;
            for j:=i to 2 do Order[j]:=Order[j+1]; Order[3]:=d; SetCapture(Win); break;
          end;
        end;
      end;
    end;
    ScreenBills:begin
      if Hit(x,y,190,206,530,48) then Buy(1)
      else if Hit(x,y,190,274,530,48) then Buy(2)
      else if Hit(x,y,190,462,290,45) then Advance;
    end;
    else if Hit(x,y,190,462,290,45) then Advance;
  end;
end;
procedure Keyboard(k:integer);
begin
  if k=VK_ESCAPE then begin if Page=ScreenMenu then DestroyWindow(Win) else ReturnMenu; exit; end;
  if Page=ScreenMenu then begin if k=VK_RETURN then StartGame(2); exit; end;
  if k=Ord('M') then ToggleMusic;
  if k=VK_RETURN then Advance;
  if Page=ScreenDesk then case k of
    Ord('R'):ToggleRules;
    Ord('S'):ToggleBag;
    Ord('A'):Decide(true);
    Ord('F'):Decide(false);
  end else if Page=ScreenBills then case k of Ord('1'):Buy(1); Ord('2'):Buy(2); end;
end;
procedure MouseCoords(lp:LPARAM;var x,y:integer);
var q:TRect;
begin
  GetClientRect(Win,q);
  if (q.Right=0) or (q.Bottom=0) then begin x:=0; y:=0; exit; end;
  x:=integer(SmallInt(lp and $FFFF))*LW div q.Right;
  y:=integer(SmallInt((lp shr 16) and $FFFF))*LH div q.Bottom;
end;
function WindowProc(w:HWND;msg:UINT;wp:WPARAM;lp:LPARAM):LRESULT;stdcall;
var ps:TPaintStruct; target:HDC; bmp,oldbmp:HGDIOBJ; q:TRect; x,y:integer;
begin
  Result:=0;
  case msg of
    WM_PAINT:begin
      target:=BeginPaint(w,ps); DC:=CreateCompatibleDC(target);
      bmp:=CreateCompatibleBitmap(target,LW,LH); oldbmp:=SelectObject(DC,bmp);
      DrawPage; GetClientRect(w,q); SetStretchBltMode(target,COLORONCOLOR);
      StretchBlt(target,0,0,q.Right,q.Bottom,DC,0,0,LW,LH,SRCCOPY);
      SelectObject(DC,oldbmp); DeleteObject(bmp); DeleteDC(DC); EndPaint(w,ps);
    end;
    WM_ERASEBKGND:Result:=1;
    WM_SIZE:InvalidateRect(w,nil,False);
    WM_LBUTTONDOWN:begin MouseCoords(lp,x,y); MouseDown(x,y); Refresh; end;
    WM_MOUSEMOVE:if Drag<>0 then begin
      MouseCoords(lp,x,y); Card[Drag].x:=Clamp(x-DX,308,LW-CardW-6); Card[Drag].y:=Clamp(y-DY,204,528-CardH-5); Refresh;
    end;
    WM_LBUTTONUP:begin Drag:=0; if GetCapture=w then ReleaseCapture; end;
    WM_CAPTURECHANGED:Drag:=0;
    WM_KEYDOWN:begin Keyboard(integer(wp)); Refresh; end;
    WM_CHAR:if Page=ScreenMenu then begin
      case wp of
        8:if Length(AgentInput)>0 then Delete(AgentInput,Length(AgentInput),1);
        32..126:if Length(AgentInput)<24 then AgentInput:=AgentInput+Chr(wp);
      end;
      Refresh;
    end;
    WM_DESTROY:begin PlaySoundA(nil,0,0); PostQuitMessage(0); end;
    else Result:=DefWindowProc(w,msg,wp,lp);
  end;
end;
function MakeFont(h:integer;bold:boolean):HFONT;
var weight:integer;
begin
  if bold then weight:=FW_BOLD else weight:=FW_NORMAL;
  Result:=CreateFontA(-h,0,0,0,weight,0,0,0,DEFAULT_CHARSET,OUT_DEFAULT_PRECIS,CLIP_DEFAULT_PRECIS,NONANTIALIASED_QUALITY,FIXED_PITCH or FF_MODERN,'Consolas');
end;
procedure MenuPrincipal;
var wc:TWndClass; msg:TMsg; q:TRect; style:DWORD;
begin
  MusicOn:=true; AgentInput:=''; Page:=ScreenMenu;
  FontNormal:=MakeFont(18,true); FontSmall:=MakeFont(14,false); FontLarge:=MakeFont(29,true); FontTitle:=MakeFont(76,true);
  FillChar(wc,SizeOf(wc),0); wc.style:=CS_HREDRAW or CS_VREDRAW; wc.lpfnWndProc:=@WindowProc;
  wc.hInstance:=HInstance; wc.hCursor:=LoadCursor(0,IDC_ARROW); wc.lpszClassName:='DijoskaWindow';
  if RegisterClass(wc)=0 then exit;
  style:=WS_OVERLAPPEDWINDOW; q.Left:=0; q.Top:=0; q.Right:=LW; q.Bottom:=LH; AdjustWindowRect(q,style,False);
  Win:=CreateWindowEx(0,wc.lpszClassName,'DIJOSKA - Permis d''etudier',style,CW_USEDEFAULT,CW_USEDEFAULT,q.Right-q.Left,q.Bottom-q.Top,0,0,HInstance,nil);
  if Win=0 then exit;
  ShowWindow(Win,SW_SHOW); UpdateWindow(Win); Track('menu');
  while LongInt(GetMessage(msg,0,0,0))>0 do begin TranslateMessage(msg); DispatchMessage(msg); end;
  DeleteObject(FontNormal); DeleteObject(FontSmall); DeleteObject(FontLarge); DeleteObject(FontTitle);
end;
end.
