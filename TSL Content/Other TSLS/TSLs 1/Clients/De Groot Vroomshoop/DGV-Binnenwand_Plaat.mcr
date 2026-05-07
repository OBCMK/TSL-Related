#Version 7
#BeginDescription
Auteur : H.D. van Aarsen
Een houten frame voor zien van platen in het midden
en het stijl en regelwerk aanpassen
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
//Versie 1.3.0
//Added a coordsys to PlaneProfile that creates sheet.


Unit(1,"mm");
String sArTrueFalse[] = {T("Ja"), T("Nee")};

// Propertie instellingen van het component
PropDouble PlaatDikte		(0  , U(18)			, "Plaat dikte");
PropDouble PlaatHoogte		(1  , U(1800)		, "Max Plaathoogte");
PropDouble PlaatSpeling		(2  , U(2)			, "Plaat Speling");
PropDouble SponingBreedte	(3  , U(18)			, "Sponing breedte");
PropDouble SponingDiepte	(4  , U(10)			, "Sponing diepte");
PropDouble RegelAfst			(5  , U(30)			, "Bovenregel(s) Schuin verlagen met ? mm");
PropDouble LijstHoogte		(6  , U(120)			, "Hoogte aftimmerlijst");
PropDouble LijstDikte			(7  , U(12)			, "Dikte aftimmerlijst");
PropString LijstNaam			(8  , "Plaat"		, "Omschrijving lijst" );
PropString hBalk				(9  , sArTrueFalse	, "Gebruik horizontale balk" , 0);
PropInt		Interval			(10, U(2)			, "Korte stijl interval");
PropString KstijlJoin			(11, sArTrueFalse	, "Korte stijlen koppelen" , 0);
PropString DStijlE				(12, sArTrueFalse	, "Dubbele stijl vervangen door enkele" , 0);
PropDouble RegelAfstR		(13, U(140)			, "Bovenregel Recht verlagen met ? mm");

if (_bOnInsert) {
  _Element.append(getElement("Selecteer Element"));
  _Beam = _Element[0].beam();
  _Sheet = _Element[0].sheet();
  showDialog();
  return;
}

// Zeker stellen dat het geselecteerde element ook het _element0 is.
if (_Element.length()>1) {
  for (int i=1; i<_Element.length(); i++) {
    if (_Element[i].bIsValid()) {
      _Element[0] = _Element[i];
      _Element0 = _Element[0];
      _Element[i] = Element();
    }
  }
}

if (_Element.length() == 0) return;
// Bepaal het insertpunt van het element en ontleed deze
Element el = _Element0;
Vector3d VecElX = el.vecX();
Vector3d VecElY = el.vecY();
Vector3d VecElZ = el.vecZ();
_Pt0 = el.ptOrg() - (el.dBeamWidth() * 0.5 * VecElZ);

//Controleer of deze tsl aan al het element hangt. Zo ja, de nieuwe verwijderen. Oude dus laten staan
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
  TslInst tsl = arTsl[i];
  if( (tsl.scriptName() == _ThisInst.scriptName()) && (tsl.handle() != _ThisInst.handle()) ){
    eraseInstance();
    return;
  }
}

//Bepaal de hoogte van de wand
PLine plWall = el.plEnvelope(); //plOutlineWall();
Point3d pntsWall[] = plWall.vertexPoints(TRUE); 
double dWallHeight;
Point3d ptWallHeight;
for( int i=0;i< pntsWall.length();i++ ){
	double dh = pntsWall[i].Z();
	if (dh > dWallHeight ) {
		dWallHeight = dh;
		ptWallHeight = pntsWall[i];
	}
} 
//reportNotice("\n Hoogte : " + dWallHeight);

//De richtingen van twee lijnen opzetten voor het sorteren van de punten
Line lnX(el.ptOrg(), el.vecX());
Line lnY(el.ptOrg(), el.vecY());

//De balken array vullen en array's maken van de diverse balken
_Beam = el.beam();
//Stijlen
Beam arStijl[] = VecElX.filterBeamsPerpendicularSort( _Beam );
//Regels
Beam arRegel[] = VecElY.filterBeamsPerpendicularSort( _Beam );
//Schuine regels
Beam arSregel[0];
for( int i=0;i< _Beam .length();i++ ){
  int iV = VecElX.filterBeamsPerpendicular( _Beam ).find( _Beam[i]);
  int iH = VecElX.filterBeamsParallel( _Beam ).find( _Beam[i]);
  if ( iV < 0 && iH < 0 ){ arSregel.append( _Beam[i]); }
} 

//=========================================================================================================================================

if (_bOnElementConstructed ) { 

//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
//De basis wijzigingen in de constructie aanbrengen
  //De gegevens van de twee uiterste stijlen opvragen
  Beam Stijl1 = arStijl[0];
  Beam Stijl2 = arStijl[arStijl.length()-1];   
  
  //De uiterste onderste punten van de onderregel opvragen
  Point3d ptLO	= arRegel[0].ptCen() - (0.5 * arRegel[0].dW() * VecElY) -  (0.5 * arRegel[0].dL() * VecElX) ;
  Point3d ptRO	= arRegel[0].ptCen() - (0.5 * arRegel[0].dW() * VecElY) + (0.5 * arRegel[0].dL() * VecElX) ;

  //De twee stijlen verlengen tot de gewenste punten
  Cut cut1(ptLO, el.vecY() * -1 );
  Cut cut2(ptRO, el.vecY() * -1 );
  Stijl1.addToolStatic(cut1,2);
  Stijl2.addToolStatic(cut2,2);

  // De onderregel koppelen aan de twee uiterste stijlen 
  arRegel[0].stretchDynamicTo(Stijl1);
  arRegel[0].stretchDynamicTo(Stijl2);

  // Dubbele stijlen vervangen door enkele 
  // deze stijl moet op het einde nog voorzien worden van een dubbele afschuining
  // daarom voor t gemak de balk labelen
  if ( DStijlE == "Ja" ) {
    for( int i=1;i<arStijl.length()-1;i++ ){
      double dx = VecElX.dotProduct(arStijl[i].ptCen() - arStijl[i-1].ptCen());
      if ( dx < 0 ) { dx = dx * -1; }
      if ( dx == arStijl[i].dW() ) {
        arStijl[i].dbErase();
        arStijl[i-1].transformBy( ( 0.5 * arStijl[i-1].dW()) * VecElX);
        arStijl[i-1].setLabel("DS");
      }
    }    
  }
//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
//Als we schuine regels hebben dan gaan we verder met de onderstaande routine
  // Het midden punt van het element vastleggen voor afgeschuinde elementen
  Point3d ptElMid;
  if ( arSregel.length() == 1 || arSregel.length() == 2 ) {
    // De gegevens van de schuine regel(s) opvragen
    // als we maar 1 bovenregel hebben dan maken we hier fictief 2 van
    Beam Sregel1;
    Beam Sregel2;    
    if ( arSregel.length() == 1 ) {
      Sregel1 = arSregel[0];
      Sregel2 = arSregel[0];
    }
    if ( arSregel.length() == 2 ) {
      Sregel1 = arSregel[0];
      Sregel2 = arSregel[1];
    }
    Point3d arPtSregel1[] = lnY.orderPoints( Sregel1.realBody().allVertices() );
    Point3d arPtSregel2[] = lnY.orderPoints( Sregel2.realBody().allVertices() );
    Point3d arPtSregel1L[0];
    Point3d arPtSregel1R[0];
    Point3d arPtSregel2L[0];
    Point3d arPtSregel2R[0];

    for( int i=0;i<arPtSregel1.length();i++ ){
      double dx = VecElX.dotProduct( Sregel1.ptCen() - arPtSregel1[i] );
      if ( dx > 0 ) { arPtSregel1L.append(arPtSregel1[i]); }
      else           { arPtSregel1R.append(arPtSregel1[i]); }
    } 
    for( int i=0;i<arPtSregel2.length();i++ ){
      double dx = VecElX.dotProduct( Sregel2.ptCen() - arPtSregel2[i] );
      if ( dx > 0 ) { arPtSregel2L.append(arPtSregel2[i]); }
      else           { arPtSregel2R.append(arPtSregel2[i]); }
    } 
    if ( arSregel.length() == 1 ) {
      ptElMid = arSregel[0].ptCen() ;
    }
    if ( arSregel.length() == 2 ) {
      ptElMid = arPtSregel1[arPtSregel1.length()-1];
    }

//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    //Meer gegevens van de twee uiterste stijlen opvragen
    Point3d arPtStijl1[] = lnY.orderPoints( Stijl1.realBody().allVertices() );
    Point3d arPtStijl2[] = lnY.orderPoints( Stijl2.realBody().allVertices() );
    Point3d arPtStijl1B[0];
    Point3d arPtStijl2B[0];
    for( int i=0;i<arPtStijl1.length();i++ ){
      double dy= VecElY.dotProduct( Stijl1.ptCen() - arPtStijl1[i] );
      if ( dy < 0 ) { arPtStijl1B.append(arPtStijl1[i]); }
    } 
    for( int i=0;i<arPtStijl2.length();i++ ){
      double dy = VecElY.dotProduct( Stijl2.ptCen() - arPtStijl2[i] );
      if ( dy < 0 ) { arPtStijl2B.append(arPtStijl2[i]); }
    } 

    //Vaste punten vastleggen
    Point3d ptLB;
    Point3d ptRB;    
    if ( arSregel.length() == 1 ) {
      ptLB = arPtSregel1L[2];
      ptRB = arPtSregel1R[2] - ((VecElY.dotProduct( arPtStijl2B[arPtStijl2B.length()-1] - arPtStijl2B[0] )) * VecElY);
    }
    if ( arSregel.length() == 2 ) {
      ptLB = arPtSregel1L[2];
      ptRB = arPtSregel2R[2];
    }

    //De twee stijlen verlengen tot de gewenste hoogte
    Cut cut3(ptLB, el.vecY());
    Cut cut4(ptRB, el.vecY());
    Stijl1.addToolStatic(cut3,2);
    Stijl2.addToolStatic(cut4,2);

//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

    // De horizontale balk toevoegen en koppelen aan de twee uiterste stijlen
    Beam bmH;
    if ( hBalk == "Ja" ) {
      bmH = arRegel[0].dbCopy();
      bmH.transformBy( ((PlaatHoogte - ( 2 * PlaatSpeling)) + el.dBeamWidth()) * VecElY);
      bmH.stretchDynamicTo(Stijl1);
      bmH.stretchDynamicTo(Stijl2);
    }

    // De bovenregel(s) RegelAfst mm naar beneden verplaatsen en koppelen aan de stijlen
    if ( arSregel.length() == 1 ) {
      Sregel1.transformBy( -RegelAfst * VecElY);
      Sregel1.stretchDynamicTo(Stijl1);
      Sregel1.stretchDynamicTo(Stijl2);
    }
    if ( arSregel.length() == 2 ) {
      Sregel1.transformBy( -RegelAfst * VecElY);
      Sregel2.transformBy( -RegelAfst * VecElY);
      Sregel1.stretchDynamicTo(Stijl1);
      Sregel2.stretchDynamicTo(Stijl2);
    }

    // Stijlen koppelen aan bovenregel(s)
    for( int i=1;i<arStijl.length()-1;i++ ){
	// uitzoeken bij welke regel de stijl hoort
	//if ( VecElX.dotProduct(arRegel[0].ptCen() - arStijl[i].ptCen() ) > 0 ) {
      if ( VecElX.dotProduct( ptElMid - arStijl[i].ptCen() ) > 0 && arStijl[i].label() != "DS" ) {
        arStijl[i].stretchDynamicTo(Sregel1);
      }
      else if ( VecElX.dotProduct( ptElMid - arStijl[i].ptCen() ) < 0 && arStijl[i].label() != "DS" ) {
        arStijl[i].stretchDynamicTo(Sregel2);
      }
    }
   
    // Stijlen splitsen op horizontale regel
    if ( hBalk == "Ja" ) {
      Point3d ptFrom = bmH.ptCen() + ( 0.5 * bmH.dW() * VecElY);
      Point3d ptTo = bmH.ptCen() -  ( 0.5 * bmH.dW() * VecElY);
      for( int i=1;i<arStijl.length()-1;i++ ){
        arStijl[i].dbSplit(ptFrom, ptTo); 
      }
    }
  }  // end if ( arSregel.length() == 1 || arSregel.length() == 2 ) {

  //====================================================================
  else if ( arSregel.length() == 0 ) {
    // De gegevens van de boven regel opvragen
    Beam Regel = arRegel[ arRegel.length()-1 ];

    Point3d arPtRegel[] = lnY.orderPoints( Regel.realBody().allVertices() );
    Point3d arPtRegelL[0];
    Point3d arPtRegelR[0];

    for( int i=0;i<arPtRegel.length();i++ ){
      double dx = VecElX.dotProduct( Regel.ptCen() - arPtRegel[i] );
      if ( dx > 0 ) { arPtRegelL.append(arPtRegel[i]); }
      else           { arPtRegelR.append(arPtRegel[i]); }
    } 

    //Meer gegevens van de twee uiterste stijlen opvragen
    Point3d arPtStijl1[] = lnY.orderPoints( Stijl1.realBody().allVertices() );
    Point3d arPtStijl2[] = lnY.orderPoints( Stijl2.realBody().allVertices() );
    Point3d arPtStijl1B[0];
    Point3d arPtStijl2B[0];
    for( int i=0;i<arPtStijl1.length();i++ ){
      double dy= VecElY.dotProduct( Stijl1.ptCen() - arPtStijl1[i] );
      if ( dy < 0 ) { arPtStijl1B.append(arPtStijl1[i]); }
    } 
    for( int i=0;i<arPtStijl2.length();i++ ){
      double dy = VecElY.dotProduct( Stijl2.ptCen() - arPtStijl2[i] );
      if ( dy < 0 ) { arPtStijl2B.append(arPtStijl2[i]); }
    } 

    // De bovenregel verlagen
    double dyBR= VecElY.dotProduct( ptWallHeight - arRegel[ arRegel.length()-1 ].ptCen() ) - ( 0.5 * arRegel[ arRegel.length()-1 ].dW() ) ;
    arRegel[ arRegel.length()-1 ].transformBy( (RegelAfstR - dyBR ) * VecElY * -1 );

    // Stijlen koppelen aan bovenregel
    for( int i=1;i<arStijl.length()-1;i++ ){
      arStijl[i].stretchDynamicTo(arRegel[ arRegel.length()-1 ]);
    }

    //Vaste punten vastleggen
    double dyLR= VecElY.dotProduct( ptWallHeight - arPtRegelL[2] );
    Point3d ptLB = arPtRegelL[2] + ( ( dyLR - 5 ) * VecElY);
    Point3d ptRB = arPtRegelR[2] + ( ( dyLR - 5 ) * VecElY);

    //De twee stijlen verlengen tot de gewenste hoogte
    Cut cut3(ptLB, el.vecY());
    Cut cut4(ptRB, el.vecY());
    Stijl1.addToolStatic(cut3,2);
    Stijl2.addToolStatic(cut4,2);

    // De bovenregel koppelen aan de twee uiterste stijlen 
    arRegel[ arRegel.length()-1 ].stretchDynamicTo(Stijl1);
    arRegel[ arRegel.length()-1 ].stretchDynamicTo(Stijl2);

  }  // end elseif ( arSregel.length() == 0 ) {

//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// Ververs de array met daarin de stijlen
  _Beam = el.beam();  

  //Array's van de diverse balken verversen
  arStijl = VecElX.filterBeamsPerpendicularSort( _Beam );
  arRegel = VecElY.filterBeamsPerpendicularSort( _Beam );
  arSregel.setLength(0);
  for( int i=0;i< _Beam .length();i++ ){
    int iV = VecElX.filterBeamsPerpendicular( _Beam ).find( _Beam[i]);
    int iH = VecElX.filterBeamsParallel( _Beam ).find( _Beam[i]);
    if ( iV < 0 && iH < 0 ){ arSregel.append( _Beam[i]); }
  } 

//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// Het aanmaken van de platen
  //Tussen de horizontale regels zitten altijd haakse platen en we moeten dus altijd twee horizontale regels hebben om dit te doen
  // het centerpunt van de stijlen moet tussen de y waarde's van de regels vallen, de balken die hier niet aan voldoen doen we in de 
  // array "arKstijl" (deze platen zitten dus tussen een horizontale en schuine regel)
  Beam arKstijl[0];
  if ( hBalk == "Ja" ) {    
    if ( arRegel.length() > 1) {
      for( int r=1;r<arRegel.length();r++ ){     
        Plane plB( (arRegel[r-1].ptCen()	+ (0.5 * arRegel[r-1].dW()	* VecElY) -  ((SponingDiepte - PlaatSpeling) * VecElY) ) , VecElY);
        Plane plO( (arRegel[r].ptCen()		-  (0.5 * arRegel[r].dW()	* VecElY) + ((SponingDiepte - PlaatSpeling) * VecElY) ) , VecElY);               
        for( int s=1;s<arStijl.length();s++ ){
          double dyO = VecElY.dotProduct(arStijl[s].ptCen() - arRegel[r-1].ptCen() );
          double dyB = VecElY.dotProduct(arRegel[r].ptCen() - arStijl[s].ptCen() );
          if ( dyO > 0 && dyB > 0 ) {
            Line lnL( (arStijl[s-1].ptCen()	+ (0.5 * arStijl[s-1].dW()	* VecElX)  -  ((SponingDiepte - PlaatSpeling) * VecElX) ) , VecElY);
            Line lnR( (arStijl[s].ptCen()	-  (0.5 * arStijl[s].dW()		* VecElX)  + ((SponingDiepte - PlaatSpeling) * VecElX) ) , VecElY);
            Point3d shLO = lnL.intersect(plO , 0);
            Point3d shLB = lnL.intersect(plB , 0);
            Point3d shRB = lnR.intersect(plB , 0);
            Point3d shRO = lnR.intersect(plO , 0);

            double dx = VecElX.dotProduct( shLO - shRO );
            if ( dx < 0 ) { dx = dx * -1;}
            if ( dx >  (SponingDiepte * 2)) {
              PLine lnSheet(shLO, shLB, shRB, shRO);
              lnSheet.close();
          
              //Creeer de plaat
              CoordSys csEl = el.coordSys();
              PlaneProfile ppSh(csEl);
		  ppSh.joinRing(lnSheet, FALSE);
              Sheet sh; 
              sh.dbCreate(ppSh , PlaatDikte,0);
              sh.setMaterial("Spaanplaat");
              sh.setColor(2);          
              _Sheet.append(sh);
              sh.assignToElementGroup(el , 1 , 1 , 'Z');
            }  // end if ( dx >  (SponingDiepte * 2) {
          }  // end if ( dyO > 0 && dyB > 0 ) {
          else {
            arKstijl.append(arStijl[s]);
          }
        } // end for( int s=1;s<arStijl.length();s++ ){
      }  // end for( int r=1;r<arRegel.length();r++ ){ 
    }  // end if ( arRegel.length() > 1) {
  }  // end if ( hBalk == "Ja" ) {
  else {
    Plane plB;
    Plane plO( (arRegel[0].ptCen()	+ (0.5 * arRegel[0].dW() * VecElY) - ((SponingDiepte - PlaatSpeling) * VecElY ) ) , VecElY);
    for( int s=1;s<arStijl.length();s++ ){

      if ( arSregel.length() == 0 ) {
	  // er is geen schuine regels dus is er een horizontale regel
	  Plane plB1( (arRegel[1].ptCen() - (0.5 * arRegel[1].dW() * VecElY) + ((SponingDiepte - PlaatSpeling) * VecElY ) ) , VecElY);
        plB = plB1;
      }	
      if ( arSregel.length() == 1 ) {
	  // er is een schuine regel, echter de richting waarin hij is aangemaakt is bepalen voor welke plane gebruik moet worden
	  Point3d ptT =  arSregel[0].ptCen() - (0.5 * arSregel[0].dW() * arSregel[0].vecY());
	  Plane plB1( (arSregel[0].ptCen() - (0.5 * arSregel[0].dW() * arSregel[0].vecY()) + ((SponingDiepte - PlaatSpeling) * arSregel[0].vecY() ) ) , arSregel[0].vecY());
	  Plane plB2( (arSregel[0].ptCen() + (0.5 * arSregel[0].dW() * arSregel[0].vecY()) - ((SponingDiepte - PlaatSpeling) * arSregel[0].vecY() ) ) , arSregel[0].vecY());
        if ( (VecElY.dotProduct(ptT - arSregel[0].ptCen() )) < 0 ) {
          plB = plB1;
        }
        else {
          plB = plB2;
        }
      }	
      if ( arSregel.length() == 2 ) {
	  // er zijn twee schuine regels, de plek van de stijl bepaald welke plane gebruikt wordt
	  Plane plB1( (arSregel[0].ptCen()	- (0.5 * arSregel[0].dW() * arSregel[0].vecY()) + ((SponingDiepte - PlaatSpeling) * arSregel[0].vecY() ) ) , arSregel[0].vecY());
        Plane plB2( (arSregel[1].ptCen()	+ (0.5 * arSregel[1].dW() * arSregel[1].vecY()) - ((SponingDiepte - PlaatSpeling) * arSregel[1].vecY() ) ) , arSregel[1].vecY());
        if ( VecElX.dotProduct(ptElMid - arStijl[s].ptCen() ) > -0.5 ) { plB = plB1; } else { plB = plB2; }
      }

      Line lnL( (arStijl[s-1].ptCen()	+ (0.5 * arStijl[s-1].dW()	* VecElX)  -  ((SponingDiepte - PlaatSpeling) * VecElX) ) , VecElY);
      Line lnR( (arStijl[s].ptCen()		-  (0.5 * arStijl[s].dW()		* VecElX)  + ((SponingDiepte - PlaatSpeling) * VecElX) ) , VecElY);
      Point3d shLO = lnL.intersect(plO , 0);
      Point3d shLB = lnL.intersect(plB , 0);
      Point3d shRB = lnR.intersect(plB , 0);
      Point3d shRO = lnR.intersect(plO , 0);

      double dx = VecElX.dotProduct( shLO - shRO );
      if ( dx < 0 ) { dx = dx * -1;}
      if ( dx >  (SponingDiepte * 2)) {
        PLine lnSheet(shLO, shLB, shRB, shRO);
        lnSheet.close();
          
        //Creeer de plaat
        PlaneProfile ppSh(lnSheet);
        Sheet sh; 
        sh.dbCreate(ppSh , PlaatDikte, 0);
        sh.setMaterial("Spaanplaat");
        sh.setColor(2);          
        _Sheet.append(sh);
        sh.assignToElementGroup(el , 1 , 1 , 'Z');
      }  // end if ( dx >  (SponingDiepte * 2) {
    } // end for( int s=1;s<arStijl.length();s++ ){
  }  // end else (if ( hBalk == "Ja" ) {)

//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// Als we een Horizontale balk toevoegen dan gaan we hier de constructie nog aanpassen terwijl we de platen toevoegen boven de horizontale balk
  if ( hBalk == "Ja" && arSregel.length() > 0 ) {
    if ( arKstijl.length() > 0 ) {
      Beam arKiStijl[0];
      arKiStijl.append(arStijl[0]);
      int IntervalTeller = 0;
      for( int s=0;s<arKstijl.length();s++ ){
        if ( arSregel.length() == 1 ) {
          IntervalTeller = IntervalTeller + 1;
          if ( IntervalTeller == Interval ) {
            arKstijl[s].dbErase();
            IntervalTeller = 0;
          } else {
            arKiStijl.append(arKstijl[s]);
          }  // end if ( IntervalTeller == Interval ) {
        }  // end if ( arSregel.length() == 1 ) {

        if ( arSregel.length() == 2 ) {
          double dx = VecElX.dotProduct(ptElMid - arKstijl[s].ptCen() );
          if ( dx < 0 ) { dx = dx * -1; }
          if ( dx > arKstijl[s].dW() ) {
            IntervalTeller = IntervalTeller + 1;
            if ( IntervalTeller == Interval ) {
              arKstijl[s].dbErase();
              IntervalTeller = 0;
            } else {
              arKiStijl.append(arKstijl[s]);
            }  // end if ( IntervalTeller == Interval ) {
          } else {
            arKiStijl.append(arKstijl[s]);
          }  // if ( dx > arKstijl[s].dW() ) {
        }  // end if ( arSregel.length() == 2 ) {
      }  // end for( int s=1;s<arKstijl.length();s++ ){
      arKiStijl.append(arStijl[arStijl.length()-1]);

      Plane plB;
      Plane plO( (arRegel[1].ptCen()	+ (0.5 * arRegel[1].dW() * VecElY) - ((SponingDiepte - PlaatSpeling) * VecElY ) ) , VecElY);
      for( int s=1;s<arKiStijl.length();s++ ){
        if ( arSregel.length() == 1 ) {
          // er is een schuine regel, echter de richting waarin hij is aangemaakt is bepalen voor welke plane gebruik moet worden
          Point3d ptT =  arSregel[0].ptCen() - (0.5 * arSregel[0].dW() * arSregel[0].vecY());
          Plane plB1( (arSregel[0].ptCen() - (0.5 * arSregel[0].dW() * arSregel[0].vecY()) + ((SponingDiepte - PlaatSpeling) * arSregel[0].vecY() ) ) , arSregel[0].vecY());
	    Plane plB2( (arSregel[0].ptCen() + (0.5 * arSregel[0].dW() * arSregel[0].vecY()) - ((SponingDiepte - PlaatSpeling) * arSregel[0].vecY() ) ) , arSregel[0].vecY());
          if ( (VecElY.dotProduct(ptT - arSregel[0].ptCen() )) < 0 ) { plB = plB1; } else { plB = plB2; }
        }	
        if ( arSregel.length() == 2 ) {
          // er zijn twee schuine regels, de plek van de stijl bepaald welke plane gebruikt wordt
          Plane plB1( (arSregel[0].ptCen()	- (0.5 * arSregel[0].dW() * arSregel[0].vecY()) + ((SponingDiepte - PlaatSpeling) * arSregel[0].vecY() ) ) , arSregel[0].vecY());
          Plane plB2( (arSregel[1].ptCen()	+ (0.5 * arSregel[1].dW() * arSregel[1].vecY()) - ((SponingDiepte - PlaatSpeling) * arSregel[1].vecY() ) ) , arSregel[1].vecY());
          if ( VecElX.dotProduct(ptElMid - arKiStijl[s].ptCen() ) > -0.5 ) { plB = plB1; } else { plB = plB2; }
        }

        Line lnL( (arKiStijl[s-1].ptCen()	+ (0.5 * arKiStijl[s-1].dW()	* VecElX)  -  ((SponingDiepte - PlaatSpeling) * VecElX) ) , VecElY);
        Line lnR( (arKiStijl[s].ptCen()		-  (0.5 * arKiStijl[s].dW()	* VecElX)  + ((SponingDiepte - PlaatSpeling) * VecElX) ) , VecElY);
        Point3d shLO = lnL.intersect(plO , 0);
        Point3d shLB = lnL.intersect(plB , 0);
        Point3d shRB = lnR.intersect(plB , 0);
        Point3d shRO = lnR.intersect(plO , 0);

        double dx = VecElX.dotProduct( shLO - shRO );
        if ( dx < 0 ) { dx = dx * -1;}
        if ( dx >  (SponingDiepte * 2)) {
          PLine lnSheet(shLO, shLB, shRB, shRO);
          lnSheet.close();
          
          //Creeer de plaat
          PlaneProfile ppSh(lnSheet);
          Sheet sh; 
          sh.dbCreate(ppSh , PlaatDikte);
          sh.setMaterial("Spaanplaat");
          sh.setColor(2);          
          _Sheet.append(sh);
          sh.assignToElementGroup(el , 1 , 1 , 'Z');
        }  // end if ( dx >  (SponingDiepte * 2) {
      } // end for( int s=1;s<arKiStijl.length();s++ ){
      if ( KstijlJoin == "Ja" ) {
	  Point3d ptSplit[0];
        for( int s=1;s<arKiStijl.length() -1 ; s++ ){
          // zoek de onderstaande stijl op op basis van ptCen en join deze met de KiStijl
          // en splits de regel[1]
          for( int i=1;i<arStijl.length() - 1; i++ ){
            double dx = VecElX.dotProduct(arStijl[i].ptCen() - arKiStijl[s].ptCen() );
            double dy = VecElY.dotProduct(arStijl[i].ptCen() - arKiStijl[s].ptCen() );
            if ( dx == 0 && dy < 0 ) {
              ptSplit.append(arKiStijl[s].ptCen());
              arKiStijl[s].dbJoin(arStijl[i]);
            }  // end if ( dx == 0 && dy < 0 ) {
          }  // end for( int i=1;i<arStijl.length() - 1; i++ ){
        }  // end for( int s=1;s<arKiStijl.length() -1 ; s++ ){
        if ( ptSplit.length() > 0) {
          int RegelTeller = 0;
          for( int i=0;i<ptSplit.length(); i++ ){
            Point3d ptFrom	= ptSplit[i] + ( 0.5 * arKiStijl[0].dW() * VecElX);
            Point3d ptTo		= ptSplit[i] -  ( 0.5 * arKiStijl[0].dW() * VecElX);
            double dx = VecElX.dotProduct(ptElMid - ptTo );
            if ( ! (arSregel.length() == 2 && dx < 0.5 && dx > -0.5 ) ) {
              RegelTeller = RegelTeller  + 1;
              arRegel[RegelTeller].dbSplit(ptFrom, ptTo);
              arRegel = VecElY.filterBeamsPerpendicularSort(el.beam());
            } else {
              Cut cut(ptFrom, el.vecX() * -1 );
              arRegel[RegelTeller + 1].addToolStatic(cut,2);
            }
	    }  // end for( int i=0;i<ptSplit.length(); i++ ){
        }  // end if ( ptSplit.length() > 0) {
      }  // end if ( KstijlJoin == "Ja" ) {
    }  // end if ( arKstijl.length() > 0 ) {
  }  // end if ( hBalk == "Ja" ) {

//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// Ververs de array met daarin de stijlen
  _Beam = el.beam();  

  //Array's van de diverse balken verversen
  arStijl = VecElX.filterBeamsPerpendicularSort( _Beam );
  arRegel = VecElY.filterBeamsPerpendicularSort( _Beam );
  arSregel.setLength(0);
  for( int i=0;i< _Beam .length();i++ ){
    int iV = VecElX.filterBeamsPerpendicular( _Beam ).find( _Beam[i]);
    int iH = VecElX.filterBeamsParallel( _Beam ).find( _Beam[i]);
    if ( iV < 0 && iH < 0 ){ arSregel.append( _Beam[i]); }
  } 

//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// De "dubbele stijl" voorzien van een dubbele zaagsnede
// komt alleen voor bij zadeldak

  if ( DStijlE == "Ja" ) {
    if ( arSregel.length() == 2 ) {
      for( int i=0;i<arStijl.length();i++ ){
        if ( arStijl[i].label() == "DS" ) {
          Plane pl1( arSregel[0].ptCen() -  (0.5 * arSregel[0].dW() * arSregel[0].vecY()) , arSregel[0].vecY());
          Plane pl2( arSregel[1].ptCen() + (0.5 * arSregel[1].dW() * arSregel[1].vecY()) , arSregel[1].vecY());
          Line   ln1( arStijl[i].ptCen() -  (0.5 * arStijl[i].dW() * VecElX) , VecElY);
          Line   ln2( arStijl[i].ptCen() + (0.5 * arStijl[i].dW() * VecElX) , VecElY);
          Point3d Pt1 = ln1.intersect(pl1 , 0);
          Point3d Pt2 = ln2.intersect(pl2 , 0);

          Vector3d vec1 = arSregel[0].vecY() * 1 ;
          Vector3d vec2 = arSregel[1].vecY() * -1;
          //Point3d Pt1 =  ptTop -  (0.5 * arStijl[i].dW() * VecElX);
          //Point3d Pt2 =  ptTop + (0.5 * arStijl[i].dW() * VecElX);
          Cut cut1(Pt1 , vec1);
          Cut cut2(Pt2 , vec2);

          arStijl[i].addToolStatic( cut1 , 1);
          arStijl[i].addToolStatic( cut2 , 0);
        }
      }
    }
  }

//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// De aftimmer lijst langs de schuine balk aanbrengen

  if ( arSregel.length() == 1 || arSregel.length() == 2 ) {
    double OffSet = 72;
    if ( el.dBeamWidth() == 70 ) {
      OffSet = 72 - el.dBeamHeight();
    } else if ( el.dBeamWidth() == 89 ) {
      OffSet = 91 - el.dBeamHeight();
    }

    for( int i=0;i<arSregel.length();i++ ){
      Plane plB((arSregel[i].ptCen() + ( 0.5 * LijstHoogte * arSregel[i].vecY() ) ) , arSregel[i].vecY());
      Plane plO((arSregel[i].ptCen() -  ( 0.5 * LijstHoogte * arSregel[i].vecY() ) ) , arSregel[i].vecY());

      Point3d arPtSregel[] = lnY.orderPoints( arSregel[i].realBody().allVertices() );
      Point3d arPtSregelLv[0];
      Point3d arPtSregelLa[0];
      Point3d arPtSregelRv[0];
      Point3d arPtSregelRa[0];

      for( int p=0;p<arPtSregel.length();p++ ){
        double dx = VecElX.dotProduct( arSregel[i].ptCen() - arPtSregel[p] );
        double dz = VecElZ.dotProduct( arSregel[i].ptCen() - arPtSregel[p] );
        if ( dx > 0 ) { 
          if ( dz < 0 ) { arPtSregelLv.append(arPtSregel[p]); } else { arPtSregelLa.append(arPtSregel[p]); }
        } else {
          if ( dz < 0 ) { arPtSregelRv.append(arPtSregel[p]); } else { arPtSregelRa.append(arPtSregel[p]); }
        } 
      }

      Line lnLv( arPtSregelLv[0]	+ (0.5 * LijstDikte * VecElZ * -1 ) + ( OffSet * VecElX ) , VecElY);
      Line lnLa( arPtSregelLa[0]	-  (0.5 * LijstDikte * VecElZ * -1 ) + ( OffSet * VecElX ) , VecElY);
      Line lnRv( arPtSregelRv[0]	+ (0.5 * LijstDikte * VecElZ * -1 ) -  ( OffSet * VecElX ) , VecElY);
      Line lnRa( arPtSregelRa[0]	-  (0.5 * LijstDikte * VecElZ * -1 ) -  ( OffSet * VecElX ) , VecElY);

      Point3d shLOv = lnLv.intersect(plO , 0);
      Point3d shLBv = lnLv.intersect(plB , 0);
      Point3d shRBv = lnRv.intersect(plB , 0);
      Point3d shROv = lnRv.intersect(plO , 0);
      PLine lnSheetV(shLOv, shLBv, shRBv, shROv);
      lnSheetV.close();

      //Creeer de plaat
      PlaneProfile ppShV(lnSheetV);
      Sheet shV; 
      shV.dbCreate(ppShV , LijstDikte );
      shV.setMaterial(LijstNaam);
      shV.setColor(3);
      _Sheet.append(shV);
      shV.assignToElementGroup(el , 1 , 1 , 'Z');

      Point3d shLOa = lnLa.intersect(plO , 0);
      Point3d shLBa = lnLa.intersect(plB , 0);
      Point3d shRBa = lnRa.intersect(plB , 0);
      Point3d shROa = lnRa.intersect(plO , 0);
      PLine lnSheetA(shLOa, shLBa, shRBa, shROa);
      lnSheetA.close();

      //Creeer de plaat
      PlaneProfile ppShA(lnSheetA);
      Sheet shA; 
      shA.dbCreate(ppShA , LijstDikte );
      shA.setMaterial(LijstNaam);
      shA.setColor(3);
      _Sheet.append(shA);
      shA.assignToElementGroup(el , 1 , -1 , 'Z');

    }  // end for( int i=0;i<arSregel.length();i++ ){
  }  // end if ( arSregel.length() == 1 || arSregel.length() == 2 ) {

//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
//Maak de frezing in de stijlen
  for( int i=1;i<arStijl.length();i++ ){
    Beam bm1 = arStijl[i-1];
    Beam bm2 = arStijl[i];
    BeamCut bcBm1((bm1.ptCen() + (0.5 * bm1.dW() * VecElX)) , bm1.vecX() , bm1.vecY() , bm1.vecZ() , bm1.dL() , (SponingDiepte * 2) , SponingBreedte);
    bm1.addToolStatic(bcBm1);
    BeamCut bcBm2((bm2.ptCen() - (0.5 * bm2.dW() * VecElX)) , bm2.vecX() , bm2.vecY() , bm2.vecZ() , bm2.dL() , (SponingDiepte * 2) , SponingBreedte);
    bm2.addToolStatic(bcBm2);
  }

  //Maak de frezing in de horizontale regels
  Beam bm1;
  Beam bm2;
  if ( hBalk == "Ja"  || arSregel.length() == 0 ) {
    for( int i=1;i<arRegel.length();i++ ){
      bm1 = arRegel[i-1];
      bm2 = arRegel[i];
      BeamCut bcBm1((bm1.ptCen() + (0.5 * bm1.dW() * VecElY)) , bm1.vecX() , bm1.vecY() , bm1.vecZ() , bm1.dL() , (SponingDiepte * 2) , SponingBreedte);
      bm1.addToolStatic(bcBm1);
      BeamCut bcBm2((bm2.ptCen() - (0.5 * bm2.dW() * VecElY)) , bm2.vecX() , bm2.vecY() , bm2.vecZ() , bm2.dL() , (SponingDiepte * 2) , SponingBreedte);
      bm2.addToolStatic(bcBm2);	
    }
  }
  else {
    for( int i=0;i<arRegel.length();i++ ){
      bm1 = arRegel[i];
      BeamCut bcBm1((bm1.ptCen() + (0.5 * bm1.dW() * VecElY)) , bm1.vecX() , bm1.vecY() , bm1.vecZ() , bm1.dL() , (SponingDiepte * 2) , SponingBreedte);
      bm1.addToolStatic(bcBm1);
    }
  }
  //Maak, indien aanwezig, een frezing in de schuine regels + de laatste horizontale regel aan de bovenkant ook
  if ( arSregel.length() > 0 ) {
    if ( hBalk == "Ja" ) {
      // eerste de horizontale regel
      BeamCut bcBm((bm2.ptCen() + (0.5 * bm2.dW() * VecElY)) , bm2.vecX() , bm2.vecY() , bm2.vecZ() , bm2.dL() , (SponingDiepte * 2) , SponingBreedte);
      bm2.addToolStatic(bcBm);
    }
    // dan de schuine regels
    for( int i=0;i<arSregel.length();i++ ){
      bm1 = arSregel[i];
      BeamCut bcBmS((bm1.ptCen() - (0.5 * bm1.dW() * VecElY)) , bm1.vecX() , bm1.vecY() , bm1.vecZ() , bm1.dL() , (SponingDiepte * 2) , SponingBreedte);
      bm1.addToolStatic(bcBmS);
    }
  }

//-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

}  // end if (_bOnElementConstructed ) { 

//=========================================================================================================================================

if (_bOnElementDeleted) { 
  _Beam.setLength(0);
  _Sheet.setLength(0);
//  eraseInstance();
}

//Teken het symbool
  Display disp(6);

  double Grootte = 50;
  Point3d PtSymbol0 = _Pt0 ;
  Point3d PtSymbol1 = PtSymbol0 + (Grootte * 2 * VecElZ) ;
  Point3d PtSymbol2 = PtSymbol1 -  (Grootte * 1 * VecElX)  + (Grootte * 1 * VecElZ) ;
  Point3d PtSymbol3 = PtSymbol1 + (Grootte * 1 * VecElX)  + (Grootte * 1 * VecElZ) ;

  PLine lnSymbol1(PtSymbol0,PtSymbol1);
  PLine lnSymbol2(PtSymbol1,PtSymbol2);
  PLine lnSymbol3(PtSymbol1,PtSymbol3);
  disp.draw(lnSymbol1);
  disp.draw(lnSymbol2);
  disp.draw(lnSymbol3);

// Ken de TSL toe aan het element
  setMarbleDiameter(U(50));
  assignToElementGroup(el);


#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`H
M!)P!D^U`;%F*V`YDY/I5)&$JG86X9"",`L._I0P@F5*DW"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@!\<32'Y1QZGI32N3*2CN6TC2%<]\<FJM8P<G)D<DI;
M(7IZU+D7&!&XP@_&HO=E]2&J+"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`)X;<
MOAFX7T]::1G.=M$6&98E`'X"JV,4G)D#,7.6_*H<C>,+"5!8DGW!^-"W(^T0
MU984`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*H+$`#)-`F[%N*W"<MRW\JM(PE.^PLD
MV.$Y/K2;",+[D/4Y)R:S;N;I6"D4%`"2?<'XT+<S^T0U984`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0!)%$TAXX`[TTKDRDHEM52%>.!Z^M5L<[;DR%Y2_`X%2Y&L8#:SO
M<U"@84`%`"2?<'XT+<S^T0U984`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%F*VS\TG3TJDC*
M53HB9Y%08'7L*;=C-1;(&9F!8G\*S<NAT1@DAHZ5)0M`!0`4`%`"2?<'XT+<
MS^T0U984`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`Y$+MM4<T";25V6XH5B^8\MCKZ5:5C"4W+022
M;/"?G2<AQAW(JS;N;)6`_<-3U+6P@Z4Q"T`%`!0`4`))]P?C0MS/[1#5EA0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`2Q0&3D\+32N1*:B6ALA0#H/YU6QAK)D+R%_8>E0Y&T86&U!H
M%`P/W#2ZC6P@Z4Q"T`%`!0`4`))]P?C0MS/[1#5EA0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"@9.!0!9BM
ML<R<GTJDC&53HB224+P.33;(C!L@)+'+')K-R-U%(*DL*`"@`/W#2ZC6P@Z4
MQ"T`%`!0`4`))]P?C0MS/[1#5EA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/CC:0X7\Z:5R924=RW'&D*DYY[
MDU25C"4G(9),3PO`]:3D7&GW(JR;N;)6%H&%`!0`4`!^X:74:V$'2F(6@`H`
M*`"@!)/N#\:%N9_:(:LL*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`)HK<ORW"_SII&<IVV++,L2X';H*K8Q2<F0.
MY<\]/2H<C>,+#6_AJ#7H+0(*`"@`H`*``_<-+J-;"#I3$+0`4`%`!0`DGW!^
M-"W,_M$-66%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`J@L0`,DT";L6H;<)AFY;T]*I(QG.^B'238X7D^M-NPHPON0\D
MY)R:R;N;J-@I%"-_#0A]!:!!0`4`%`!0`'[AI=1K80=*8A:`"@`H`*`$D^X/
MQH6YG]HAJRPH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`DCB:0\=.YII7)E)1+:(D*\<>YJMC!MR9$\I?@<"I<C2,!E9MW-;
M6"@84`(W\-"'T%H$%`!0`4`%``?N&EU&MA!TIB%H`*`"@`H`23[@_&A;F?VB
M&K+"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`+
M$5L3S)P/2J2,I5.Q.\BQC`Z^@IW,E%LKLQ8Y8UFY'1&-@J2PH`*`"@!&_AH0
M^@M`@H`*`"@`H`#]PTNHUL(.E,0M`!0`4`%`"2?<'XT+<S^T0U984`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.56<X49-`FTMRW%`L
M8RW)]3VJTK&$IN6B$DFYPGYTF[#C"^Y"<[^:S;N;\MA:0PH`*`"@`H`1OX:$
M/H+0(*`"@`H`*``_<-+J-;"#I3$+0`4`%`!0`DGW!^-"W,_M$-66%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`2Q0M(03POK32N1*:B6@
M$A7CC^9JMC'63(7D9_8>E2Y&L86&UF:"'[]"V*8M`@H`*`"@`H`1OX:$/H+0
M(*`"@`H`*``_<-+J-;"#I3$+0`4`%`!0`DGW!^-"W,_M$-66%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"@9.!0!9BML?-)U]*I(QE4Z(D>4(
M,+@GT]*;=B%%O<@)+'+')K-R-U%(*DL*`$/WZ%L-BT""@`H`*`"@!&_AH0^@
MM`@H`*`"@`H`#]PTNHUL(.E,0M`!0`4`%`"2?<'XT+<S^T0U984`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`Y(VD.%%%KB<DMRY'$D0SW]35I6.>
M4G(8\Q/"<#UI.5BXP[D59MW-DK"TAA0`4`(?OT+8;%H$%`!0`4`%`"-_#0A]
M!:!!0`4`%`!0`'[AI=1K80=*8A:`"@`H`*`$D^X/QH6YG]HAJRPH`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`)HK=GY;A?YTTC.51+8LDI$N`,>PJMC
M&SDR!W,AYZ>E0Y&\86$J"PH&%`!0`4`(?OT+8;%H$%`!0`4`%`"-_#0A]!:!
M!0`4`%`!0`'[AI=1K80=*8A:`"@`H`*`$D^X/QH6YG]HAJRPH`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@!5!8@`9)H$W8M16X7YGY/IZ521C*I?1#I)@.%Y
M/K3;%&%]R(9+9/)K*4KG1&-AH^\?K2&Q:`"@`H`*`"@!#]^A;#8M`@H`*`"@
M`H`1OX:$/H+0(*`"@`H`*``_<-+J-;"#I3$+0`4`%`!0`DGW!^-"W,_M$-66
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!)'$TAXZ=S32N3*2B6D1(5[9[DU6
MQ@VY,CDE+<+P*ER-(P&5FW<U2L`ZTF4MQ!]X_6F)BT`%`!0`4`%`"'[]"V&Q
M:!!0`4`%`!0`C?PT(?06@04`%`!0`4`!^X:74:V$'2F(6@`H`*`"@!)/N#\:
M%N9_:(:LL*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`+$5N6^9^!Z>M4D92J6T1.
MSK$,8^@%/8R2<B!F+G+&H<C>,+"5!H%``.M)C6X@^\?K3$Q:`"@`H`*`"@!#
M]^A;#8M`@H`*`"@`H`1OX:$/H+0(*`"@`H`*``_<-+J-;"#I3$+0`4`%`!0`
MDGW!^-"W,_M$-66%`!0`4`%`!0`4`%`!0`4`%`!0`4`3VH!+$C.,4TT9U+VT
M)I)<?*O7UIMV,XPN0^YK-NYNE8*104`%``.M)C6X@^\?K3$Q:`"@`H`*`"@!
M#]^A;#8M`@H`*`"@`H`1OX:$/H+0(*`"@`H`*``_<-+J-;"#I3$+0`4`%`!0
M`DGW!^-"W,_M$-66%`!0`4`%`!0`4`%`!0`4`%`!0`4`6;/^/\/ZUE4Z#02_
MZPT1V`;5`%`!0`4``ZTF-;B#[Q^M,3%H`*`"@`H`*`$/WZ%L-BT""@`H`*`"
M@!&_AH0^@M`@H`*`"@`H`#]PTNHUL(.E,0M`!0`4`%`"2?<'XT+<S^T0U984
M`%`!0`4`%`!0`4`%`!0`4`%`!0!9L_X_P_K653H-"R_ZPT1V`95`%`!0`4``
MZTF-;B#[Q^M,3%H`*`"@`H`*`$/WZ%L-BT""@`H`*`"@!&_AH0^@M`@H`*`"
M@`H`#]PTNHUL(.E,0M`!0`4`%`"2?<'XT+<S^T0U984`%`!0`4`%`!0`4`%`
M!0`4`%`!0!9L_P"/\/ZUE4Z#0LO^L-$=@&50!0`4`%``.M)C6X@^\?K3$Q:`
M"@`H`*`"@!#]^A;#8M`@H`*`"@`H`1OX:$/H+0(*`"@`H`*``_<-+J-;"#I3
M$+0`4`%`!0`DGW!^-"W,_M$-66%`!0`4`%`!0`4`%`!0`4`%`!0`4`6;/^/\
M/ZUE4Z#0LO\`K#1'8!E4`4`%`!0`#K28UN(/O'ZTQ,6@`H`*`"@`H`0_?H6P
MV+0(*`"@`H`*`$;^&A#Z"T""@`H`*`"@`/W#2ZC6P@Z4Q"T`%`!0`4`))]P?
MC0MS/[1#5EA0`4`%`!0`4`%`!0`4`%`!0`4`%`%FS_C_``_K653H-"R_ZPT1
MV`95`%`!0`4``ZTF-;B#[Q^M,3%H`*`"@`H`*`$/WZ%L-BT""@`H`*`"@!&_
MAH0^@M`@H`*`"@`H`#]PTNHUL(.E,0M`!0`4`%`"2?<'XT+<S^T0U984`%`!
M0`4`%`!0`4`%`!0`4`%`!0!9L_X_P_K653H-"R_ZPT1V`95`%`!0`4``ZTF-
M;B#[Q^M,3%H`*`"@`H`*`$/WZ%L-BT""@`H`*`"@!&_AH0^@M`@H`*`"@`H`
M#]PTNHUL(.E,0M`!0`4`%`"2?<'XT+<S^T0U984`%`!0`4`%`!0`4`%`!0`4
M`%`!0!9L_P"/\/ZUE4Z#0LO^L-$=@&50!0`4`%``.M)C6X@^\?K3$Q:`"@`H
M`*`"@!#]^A;#8M`@H`*`"@`H`1OX:$/H+0(*`"@`H`*``_<-+J-;"#I3$+0`
M4`%`!0`DGW!^-"W,_M$-66%`!0`4`%`!0`4`%`!0`4`%`!0`4`6;/^/\/ZUE
M4Z#0LO\`K#1'8!E4`4`%`!0`#K28UN(/O'ZTQ,6@`H`*`"@`H`0_?H6PV+0(
M*`"@`H`*`$;^&A#Z"T""@`H`*`"@`/W#2ZC6P@Z4Q"T`%`!0`4`))]P?C0MS
M/[1#5EA0`4`%`!0`4`%`!0`4`%`!0`4`%`%FS_C_``_K653H-"R_ZPT1V`95
M`%`!0`4``ZTF-;B#[Q^M,3%H`*`"@`H`*`$/WZ%L-BT""@`H`*`"@!&_AH0^
M@M`@H`*`"@`H`#]PTNHUL(.E,0M`!0`4`%`"2?<'XT+<S^T0U984`%`!0`4`
M%`!0`4`%`!0`4`%`!0!9L_X_P_K653H-"R_ZPT1V`95`%`!0`4``ZTF-;B#[
MQ^M,3%H`*`"@`H`*`$/WZ%L-BT""@`H`*`"@!&_AH0^@M`@H`*`"@`H`#]PT
MNHUL(.E,0M`!0`4`*%[G@>M*XTA&PW`.%'4FJBB)))W(3@$X.1ZU0Q*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`LV?\?X?UK*IT&A9?\`6&B.P#*H`H`*`"@`'6DQ
MK<0?>/UIB8M`!0`4`%`!0`A^_0MAL6@04`%`!0`4`(W\-"'T%H$%`!0`4`%`
M`?N&EU&MA!TIB%H`4`GI2N"5PR!P!N:A)L>B&,XSR=Q].P_S_DU:21+;9&S%
MNIIB2L)0,*`"@`H`*`"@`H`*`"@`H`*`"@`H`LV?\?X?UK*IT&A9?]8:([`,
MJ@"@`H`*``=:3&MQ!]X_6F)BT`%`!0`4`%`"'[]"V&Q:!!0`4`%`!0`C?PT(
M?06@04`%`!0`4`!^X:74:V`<XIB%.%^]R?2EN.UMQ';'#<?[(Z_Y_P`XJE&Q
M+E?8B9R1@<#TJA6ZC:!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6;/^/\/Z
MUE4Z#0LO^L-$=@&50!0`4`%``.M)C6X@^\?K3$Q:`"@`H`*`"@!#]^A;#8M`
M@H`*`"@`H`1OX:$/H+0(*`"@`H`*`!AA.:2W*V0;B%'\(]?6J4>Y+E;1$9?'
MW./?O_G_`#FJ)M?<90,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`+-G_
M`!_A_6LJG0:%E_UAHCL`RJ`*`"@`H`!UI,:W$'WC]:8F+0`4`%`!0`4`(?OT
M+8;%H$%`!0`4`%`"-_#0A]!:!!0`4`*%)]A2N-*X9_N<^I/:FHM@VHD;.,\?
M,?4]/\_YQ5I)$-M_U_7]=1A))R3D^]`]A*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`LV?\`'^']:RJ=!H67_6&B.P#*H`H`*`"@`'6DQK<0?>/U
MIB8M`!0`4`%`!0`A^_0MAL6@04`%`!0`4`(W\-"'T%H$`!/2D"5Q>`<`;F]!
M19L>BW&L_P#>.X^@/'^?\YJU%(ER;V(V8MUZ>@IB2&T#"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@"S9_Q_A_6LJG0:%E_P!8:([`,J@"@`H`
M*``=:3&MQ!]X_6F)BT`%`!0`4`%`"'[]"V&Q:!!0`4`%`!0`C?PT(?0=@+RW
MY4M]@MW$9N.3@>@ZG_/O^M4H]Q.71$3/D8`P*HFW<;0,*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`LV?\?X?UK*IT&A9?]8:([`,J@"@
M`H`*``=:3&MQ!]X_6F)BT`%`!0`4`%`"'[]"V&Q:!!0`4`%`"[>[<"E<:7<:
M2#@CY0.YJDA.20POC[OYGK_G]:K8G5[C2<G)H&)0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6;/^/\/ZUE4Z#0LO^L-$=@&50!0`
M4`%``.M)C6X@^\?K3$Q:`"@`H`*`"@!#]^A;#8M`@H`4`GZ4K@E<,@'"C<?7
MTII-C;42-G`/7<?4]*I)(AML86+').:8)6$H&%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6;/^/\`#^M95.@T++_K#1'8!E4`
M4`%`!0`#K28UN(/O'ZTQ,6@`H`*`"@`H`0_?H6PV*`3TI"%X7_:/H*-6/1;B
M$Y.&/X#M_G\:JR1+DWL,;<PZ@J.P_P`.M.Y*M<:%8KN`R*+K8=U>PVF,*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`+-G_'^
M']:RJ=!H67_6&B.P#*H`H`*`"@`'6DQK<0?>/UIB8M`!0`4`%`!0`AP).>E'
M0I[BLW'/RK^IIJ/<ERZ(C+\84;1]>35$V[C.G2@9,KY7!*X[@C_/_P!;TJ&C
M-K7J-:7@!./P_P`_X^]-1[C4>_\`7]?<1U184`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`6;/^/\/ZUE4Z#0LO\`K#1'8!E4
M`4`%`!0`#K28UN(/O'ZTQ,6@`H`*`%"\9/`I7&D&[`^7@?WC34;[@Y);$9<?
MPYSZG_/^-7L1J]QA.3DT#$H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"S9_Q_A_6LJG0:%E_UAHCL`RJ`*`"
M@`H`!UI,:W$'WC]:8F+0`H!/2E<$K@"!]T;CZ]A19L=U$8SCO\Q_0?Y]OUJT
MDB6VR-F+')IB2L)0,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`+-G_'^']:RJ=!H67_6&B.P#*H`H`*`"
M@`'6DQK<0#+''K3!CCA>O)]*6X6MN-=O[Q_X"*M1L2Y-[$;.6XX`]!3%8;0,
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`LV?\?X?UK*IT&A9?]8:([`,J@"@`H`*`%QM&6.*6XTK
M:L;G&3G:#^?^?\YJN43E;889,?<X]^_^?I5$VON,H&%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0!9L_X_P`/ZUE4Z#0LO^L-$=@&50!0`H4]3P/>E<:0;@/NC@=6/:FHM@VD
M1EP.G)]3_G^?Z5=K$:O<822<DY/O0/82@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"S9
M_P`?X?UK*IT&A9?]8:([`,`)Z4P2N+D#@#<U%FQZ+<8SC/)W'T'3_/\`G-6D
MD2Y-_P!?U_70C9BW4TQ)6$H&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!8M6"EL]
M\5G-7&D+(R^:<\CVI16@^HUVQPW`_NCK_G_.*M1MN2Y7V_K_`#(F<D8'`]/6
MJ%;N-H&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$B,=C#/`Y_'(HW1+T:8]
MCB'>.&)QG\*%L$G>5GV(*"@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
G*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`/_9
`

#End
