#Version 7
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");
PropDouble dAfstand1(0,U(150),"Eerste anker op x van begin balk");	// positie van het eerste anker tov beginpunt gejoinde balk
PropDouble dAfstand2(1,U(150),"Laatste anker op x van einde balk");	// positie van het laatste anker tov eindpunt gejoinde balk

if (_bOnInsert) {
  //_Pt0 = getPoint("Selecteer een punt midden in de woning");
  PrEntity ssE("\nSelecteer de elementen ",Element());
  while (ssE.go() && (ssE.set().length()>0)) {
    Entity ents[0];
    ents = ssE.set();
    for (int i=0; i<ents.length(); i++) {
      Element el = (Element)ents[i];
      _Element.append(el);
    } // end of for (int i=0; i<ents.length(); i++) {
  } // end of while (ssE.go() && (ssE.set().length()>0)) {
  showDialog();
} // end of if (_bOnInsert) {

// De array die de balken van alle geselecteerde elementen bevat
Beam arBms[0];		// Basis lijst van Beams
Beam arBmsX[0];		// arBms, gefilterd op Hoek 0 en 180, gesorteerd op Hoogte, Hoek en X en dan Y coordinaat
Beam arBmsY[0];		// arBms, gefilterd op Hoek 90 en 270, gesorteerd op Hoogte, Hoek en Y en dan X coordinaat
Beam arBma[0];		// de beam0 uit arBmsX en arBmsY die gejoind is

// De array's die de gewenste invoer waarde's bevatten
double ptxBms[0];		// de X coordinaat van het centerpunt van de balk
double ptyBms[0];		// de Y coordinaat van het centerpunt van de balk
double ptzBms[0];		// de Z coordinaat van het centerpunt van de balk
double angBms[0];	// de Hoek van de balk tov het WCS

// De array's die de gewenste unieke invoer waarde's bevatten
double UptxBms[0];	// de X coordinaat van het centerpunt van de balk
double UptyBms[0];	// de Y coordinaat van het centerpunt van de balk
double UptzBms[0];	// de Z coordinaat van het centerpunt van de balk
double UangBms[0];	// de Hoek van de balk tov het WCS

// De array's die de Vectoren van het element gekoppeld aan de balk bevatten
Vector3d ElVecBm[0];	// de vector van het element waarin de balk zit om de ankerrichting in te stellen

// een teller om elke balk in de lijst een uniek nummer in het Label te geven
double bmTeller = 0;

// Data inlezen
reportMessage("\nInlezen balken");
for (int e=0; e<_Element.length(); e++) {
  Element el = _Element[e];
  Beam arBm[] = el.beam();
  for (int b=0; b<arBm.length(); b++) {
    if (arBm[b].beamCode() == "Z"){	// Balken met de code Z uitfilteren
      arBm[b].setColor(6);				// Balk afwijkende kleur geven voor herkenning
      // de uitgefilterde balken, de X, Y en Z coordinaten, en de Hoek tov WCS in een array zetten
      arBms.append(arBm[b]);
      ptxBms.append(arBm[b].ptCen().X());
      ptyBms.append(arBm[b].ptCen().Y());
      ptzBms.append(arBm[b].ptCen().Z());
      angBms.append(_YW.angleTo(arBm[b].vecX()));
      ElVecBm.append(el.vecX());
      reportMessage(".");
      arBm[b].setLabel(String(bmTeller));
      arBms[bmTeller].setLabel(String(bmTeller));
      bmTeller = bmTeller + 1;
    }
  }
}

reportMessage("\nUnieke waarde's bepalen");
// De unieke waarde's bepalen voor de X coordinaten 
for (int a=0; a<ptxBms.length(); a++) { 
  int bNew = TRUE; 
  for (int b=0; b<UptxBms.length(); b++) { 
    if ( String(ptxBms[a]) == String(UptxBms[b]) ) { bNew = FALSE; } 
  }
  if (bNew) { UptxBms.append(ptxBms[a]); } 
} 
reportMessage(".");

// De unieke waarde's bepalen voor de Y coordinaten
for (int a=0; a<ptyBms.length(); a++) { 
  int bNew = TRUE; 
  for (int b=0; b<UptyBms.length(); b++) { 
    if ( String(ptyBms[a]) == String(UptyBms[b]) ) { bNew = FALSE; } 
  } 
  if (bNew) { UptyBms.append(ptyBms[a]); } 
} 
reportMessage(".");

// De unieke waarde's bepalen voor de Z coordinaten 
for (int a=0; a<ptzBms.length(); a++) { 
  int bNew = TRUE; 
  for (int b=0; b<UptzBms.length(); b++) { 
    if ( String(ptzBms[a]) == String(UptzBms[b]) ) { bNew = FALSE; } 
  } 
  if (bNew) { UptzBms.append(ptzBms[a]); } 
} 
reportMessage(".");

// De unieke waarde's bepalen voor de Hoek
for (int a=0; a<angBms.length(); a++) {  
  int bNew = TRUE; 
  for (int b=0; b<UangBms.length(); b++) { 
    if ( String(angBms[a]) == String(UangBms[b]) ) { bNew = FALSE; }
  } 
  if (bNew) { UangBms.append(angBms[a]); } 
} 
reportMessage(".");

double nD;
// De Unieke waarde's sorteren voor de X coordinaten
for (int b1=1; b1<UptxBms.length(); b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (UptxBms[lb1]<UptxBms[b2]) {
      nD = UptxBms[b2]; UptxBms[b2] = UptxBms[lb1];  UptxBms[lb1] = nD;
      lb1=b2;
    }
  }
}
reportMessage(".");
// De Unieke waarde's sorteren voor de Y coordinaten
for (int b1=1; b1<UptyBms.length(); b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (UptyBms[lb1]<UptyBms[b2]) {
      nD = UptyBms[b2]; UptyBms[b2] = UptyBms[lb1];  UptyBms[lb1] = nD;
      lb1=b2;
    }
  }
}
reportMessage(".");
// De Unieke waarde's sorteren voor de Z coordinaten
for (int b1=1; b1<UptzBms.length(); b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (UptzBms[lb1]<UptzBms[b2]) {
      nD = UptzBms[b2]; UptzBms[b2] = UptzBms[lb1];  UptzBms[lb1] = nD;
      lb1=b2;
    }
  }
}
// De Unieke waarde's sorteren voor de Hoek
for (int b1=1; b1<UangBms.length(); b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (UangBms[lb1]<UangBms[b2]) {
      nD = UangBms[b2]; UangBms[b2] = UangBms[lb1];  UangBms[lb1] = nD;
      lb1=b2;
    }
  }
}
reportMessage(".");

reportMessage("\nBalken filteren en sorteren");
// Balken in arBms filteren op Hoek en sorteren op Hoogte, Hoek en X en Y, resp Y en X coordinaat
for (int a=0; a<UptzBms.length(); a++) {											// sorteren op Hoogte
  for (int b=0; b<UangBms.length(); b++) {											// sorteren op Hoek
    if ( UangBms[b] == 0 || UangBms[b] == 180 ) {									// filteren op Hoek
      for (int c=0; c<UptxBms.length();  c++) {										// sorteren op X coordinaat
        for (int d=0; d<UptyBms.length();  d++) {										// sorteren op Y coordinaat
          for (int e=0; e<arBms.length();      e++) {									// de array doorlopen
             if (String(UptzBms[a]) == String(arBms[e].ptCen().Z()) ) {					// controleren op Hoogte
              if (String(UangBms[b]) == String(_YW.angleTo(arBms[e].vecX())) ) {	// controleren op Hoek
                if (String(UptxBms[c]) == String(arBms[e].ptCen().X()) ) {				// controleren op X coordinaat
                  if (String(UptyBms[d]) == String(arBms[e].ptCen().Y()) ) {				// controleren op Y coordinaat
                    arBmsX.append(arBms[e]);											// balk toevoegen aan de X balken array
                    reportMessage(".");
                  }
                }
              }
            }
          }
        } 	
      }
    }
    else if ( UangBms[b] == 90 || UangBms[b] == 270 ) {							// filteren op Hoek
      for (int c=0; c<UptyBms.length();  c++) {										// sorteren op Y coordinaat
        for (int d=0; d<UptxBms.length();  d++) {										// sorteren op X coordinaat
          for (int e=0; e<arBms.length();      e++) {									// de array doorlopen
             if (String(UptzBms[a]) == String(arBms[e].ptCen().Z()) ) {					// controleren op Hoogte
              if (String(UangBms[b]) == String(_YW.angleTo(arBms[e].vecX())) ) {	// controleren op Hoek
                if (String(UptyBms[c]) == String(arBms[e].ptCen().Y()) ) {				// controleren op Y coordinaat
                  if (String(UptxBms[d]) == String(arBms[e].ptCen().X()) ) {				// controleren op X coordinaat
                    arBmsY.append(arBms[e]);											// balk toevoegen aan de Y balken array
                    reportMessage(".");
                  }
                }
              }
            }
          }
        } 	
      }
    }
  }
}

//Gegevens rapporteren
/*
reportNotice("\nAantal elementen :" + _Element.length());

reportNotice("\nDe_unieke_waarden______________________________________________");
reportNotice("\nUptxBm:");  for (int b=0; b<UptxBms.length(); b++)  { reportNotice(" " + UptxBms[b] );  }
reportNotice("\nUptyBm:");  for (int b=0; b<UptyBms.length(); b++)  { reportNotice(" " + UptyBms[b] );  }
reportNotice("\nUptzBm:");  for (int b=0; b<UptzBms.length(); b++)  { reportNotice(" " + UptzBms[b] );  }
reportNotice("\nUangBm:"); for (int b=0; b<UangBms.length(); b++) { reportNotice(" " + UangBms[b] ); }

reportNotice("\nDe_Inlees_array_________________________________________________");
reportNotice("\nNr ptxBm ptyBm ptzBm angBm lenBm Label");
for (int b=0; b<arBms.length(); b++) {
  reportNotice("\n" + b + 
    " " + arBms[b].ptCen().X() +
    " " + arBms[b].ptCen().Y() +
    " " + arBms[b].ptCen().Z() +
    " " + _YW.angleTo(arBms[b].vecX()) +
    " " + arBms[b].dL() +
    " " + arBms[b].label() +
    ""
    );
}

reportNotice("\nDe_X_balken_array_______________________________________________");
reportNotice("\nNr ptxBm ptyBm ptzBm angBm lenBm Label");
for (int b=0; b<arBmsX.length(); b++) {
  reportNotice("\n" + b + 
    " " + arBmsX[b].ptCen().X() +
    " " + arBmsX[b].ptCen().Y() +
    " " + arBmsX[b].ptCen().Z() +
    " " + _YW.angleTo(arBmsX[b].vecX()) +
    " " + arBmsX[b].dL() +
    " " + arBmsX[b].label() +
    ""
    );
}

reportNotice("\nDe_Y_balken_array_______________________________________________");
reportNotice("\nNr ptxBm ptyBm ptzBm angBm lenBm Label");
for (int b=0; b<arBmsY.length(); b++) {
  reportNotice("\n" + b + 
    " " + arBmsY[b].ptCen().X() +
    " " + arBmsY[b].ptCen().Y() +
    " " + arBmsY[b].ptCen().Z() +
    " " + _YW.angleTo(arBmsY[b].vecX()) +
    " " + arBmsY[b].dL() +
    " " + arBmsY[b].label() +
    ""
    );
}
*/

// De balken in arBms joinen
reportMessage("\nBalken Joinen");
double Ptx;		// de X coordinaat van het centerpunt van de geselcteeerde balk
double Pty;		// de Y coordinaat van het centerpunt van de geselcteeerde balk
double Ptz;		// de Z coordinaat van het centerpunt van de geselcteeerde balk
double Ang;		// de Hoek van de geselcteeerde balk tov het WCS
double OldPtx;		// de X coordinaat van het centerpunt van de beam0
double OldPty;		// de X coordinaat van het centerpunt van de beam0
double OldPtz;		// de X coordinaat van het centerpunt van de beam0
double OldAng;	// de Hoek van de beam0 tov het WCS

int ChkX = FALSE;	// Controle of de Joining X loop resultaat heeft
int ChkY = FALSE;	// Controle of de Joining Y loop resultaat heeft
Beam beam0;		// een tijdelijke beam die de waarde van de eerste balk van een groep overneemt

// De balken in arBmsX joinen
for (int a=0; a<arBmsX.length(); a++) {
  Ptx  = arBmsX[a].ptCen().X() ;
  Pty  = arBmsX[a].ptCen().Y() ;
  Ptz  = arBmsX[a].ptCen().Z() ;
  Ang =  _YW.angleTo(arBmsX[a].vecX());
  if (a == 0){ 														// indien de eerste balk in de array dan
    OldPtx  = Ptx; OldPty  = Pty; OldPtz  = Ptz; OldAng = Ang;	 	// old waarde's invullen en
    beam0 = arBmsX[a];											// beam0 = de eerste beam in de array
    ChkX = TRUE;
  }
  else {																// indien niet de eerste balk in de array dan
    if (Ptx == OldPtx && Ptz == OldPtz && Ang == OldAng){		// controleren of X, Z of Hoek waarde is veranderd
      if (beam0.bIsValid() && arBmsX[a].bIsValid() ){ 				// controleren of beide balken geldig zijn
        beam0.dbJoin(arBmsX[a]);									// Join de geselecteerde balk met beam0
      }
    }
    else {															// de X, Z of Hoek waarde is veranderd dus
      arBma.append(beam0);										// de array arBma vullen met de nieuw ontstane balken
      OldPtx  = Ptx; OldPty  = Pty; OldPtz  = Ptz; OldAng = Ang;	// old waarde's invullen en
      beam0 = arBmsX[a];											// beam0 = de geselecteerde beam in de array
    }
  }
  reportMessage(".");
}
if (beam0.bIsValid() && ChkX == TRUE) { arBma.append(beam0); }	// De laatste beam0 toevoegen aan de array arBma

// De balken in arBmsY joinen
for (int a=0; a<arBmsY.length(); a++) {
  Ptx  = arBmsY[a].ptCen().X() ;
  Pty  = arBmsY[a].ptCen().Y() ;
  Ptz  = arBmsY[a].ptCen().Z() ;
  Ang =  _YW.angleTo(arBmsY[a].vecX());
  if (a == 0){ 														// indien de eerste balk in de array dan
    OldPtx  = Ptx; OldPty  = Pty; OldPtz  = Ptz; OldAng = Ang;	 	// old waarde's invullen en
    beam0 = arBmsY[a];											// beam0 = de eerste beam in de array
    ChkY = TRUE;
  }
  else {																// indien niet de eerste balk in de array dan
    if (Pty == OldPty && Ptz == OldPtz && Ang == OldAng){		// controleren of X, Z of Hoek waarde is veranderd
      if (beam0.bIsValid() && arBmsY[a].bIsValid() ){ 				// controleren of beide balken geldig zijn
        beam0.dbJoin(arBmsY[a]);									// Join de geselecteerde balk met beam0
      }
    }
    else {															// de X, Z of Hoek waarde is veranderd dus
      arBma.append(beam0);										// de array arBma vullen met de nieuw ontstane balken
      OldPtx  = Ptx; OldPty  = Pty; OldPtz  = Ptz; OldAng = Ang;	// old waarde's invullen en
      beam0 = arBmsY[a];											// beam0 = de geselecteerde beam in de array
    }
  }
}
if (beam0.bIsValid() && ChkY == TRUE ) { arBma.append(beam0); }	// De laatste beam0 toevoegen aan de array arBma

// De Muuranker TSL aanroepen om de ankers op de balken in arBma aan te brengen
reportMessage("\nAnkers aanbrengen");
for (int a=0; a<arBma.length(); a++) { 
  double dTussen = 1000;																// default afstand tussen de ankers
  Beam bm = arBma[a];																// De beam uit de array "hernoemen" voor gemak in programeren
  bm.setColor(50);																		// de aangepaste beams een andere kleur geven ter controle
  Point3d ptIns = bm.ptCen() - ( ( ( 0.5 * bm.dL() ) - dAfstand1 ) * bm.vecX());			// Het beginpunt van de balk bepalen
  if (bm.vecY().isParallelTo(_YW) ) { _HF0 = bm.dW(); } else { _HF0 = bm.dH(); }	// Indien de balk gekanteld is dan de breedte ipv de hoogte nemen
         int nAantal =  (bm.dL() - ( dAfstand1 + dAfstand2 ) ) / dTussen;					// de afgeronde waarde van hoeveel ankers er op de balk kunnen bepalen
  double dAantal =  (bm.dL() - ( dAfstand1 + dAfstand2 ) ) / dTussen;					// de niet afgeronde waarde van hoeveel ankers er op de balk kunnen bepalen
  if (dAantal - nAantal >= (1/2)) nAantal++;												// bepalen van de afronding
  double dTussenMaat = (bm.dL() - ( dAfstand1 + dAfstand2 ) ) / nAantal;			// uitzetten van de tussenmaat van het anker
  double dTotaal = (bm.dL() - ( dAfstand1 + dAfstand2 ) );								// totale afstand tussen de buitenste twee ankers
  String strScriptName;																// instellen ankertype, afhankelijk van de balkdikte 
  if (_HF0 < 120) { strScriptName = "VZ_Anker_Vork"; } else { strScriptName = "VZ_Anker_Haak"; }

  // Het Orientatiepunt van het anker bepalen
  Point3d ptNulBm = bm.ptCen();														// het initiele orientatiepunt van het anker gelijk zetten met de ptCen van de balk
  for (int b=0; b<arBms.length(); b++) { 												// loop door alle ingelezen balken 
    if (String(arBms[b].label()) == String(bm.label())) {									// als het label van de huidige balk gelijk is aan de ingelezen dan
      ptNulBm =  bm.ptCen() + ( 50 *  ElVecBm[b] );									// het orientatie punt van het anker verleggen van het centerpunt naar een punt in de Y richting van het element
    }
  }

  // De aanroep waarde's van TslInst definiëren
  Beam lstBeams[0];			// wordt gevuld met de geselecteerde balk
  Element lstElements[0];		// blijft leeg
  Point3d lstPoints[0];			// het eerste punt is het invoegpunt van de balk, het tweede punt is het invoegpunt van de anker TSL
  int lstPropInt[0];				// blijft leeg
  double lstPropDouble[0];	// blijft leeg
  String lstPropString[0];		// blijft leeg

  lstBeams.setLength(0);		// de array leeg maken
  lstBeams.append(bm);		// de geselecteerde balk in de lege array plaatsen
  
  for(double i = 0; i<=dTotaal; i = i+dTussenMaat){
    lstPoints.setLength(0);
    lstPoints.append(ptNulBm);
    lstPoints.append(ptIns + (i * bm.vecX()));
    
    TslInst tsl;
    tsl.dbCreate(strScriptName, bm.vecX(), bm.vecY(), lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
  }
  reportMessage(".");
}

eraseInstance();	// De TSL verwijderen uit de tekening omdat het een eenmalige opdracht is

#End
#BeginThumbnail



#End
