#Version 7
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  Van Aarsen Automatisering Services
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from Van Aarsen Automatisering Services, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Harold van Aarsen 070710 (v.1.0);
* Change: First revision
*
*/

//script uses millimeters
Unit(1,"mm");
String sArJaNee[] = {T("Ja"), T("Nee")};

PropDouble dAfstand			(0, U(0.2)		, "Afstand factor (1/5 = 0.2) ");
PropDouble dZoekgebied		(1, U(2)			, "Zoekgebied naar te doorboren hout");
PropDouble dBoorHor			(2, U(100)		, "Afstand selectiepunt tot boorgat langs de regel");
PropDouble dBoorVer			(3, U(100)		, "Afstand selectiepunt tot boorgat langs de stijl");
PropDouble dBoorDia			(4, U(20)		, "Boor diameter");
PropString   sCenter			(5  , sArJaNee	, "Center op Bovenregel",0);
PropDouble dTouwLengte		(6, U(500)		, "Hijslus Lengte");

//Insert
if(_bOnInsert){
  //Select an element
  _Element.append(getElement(T("Selecteer een element")));
  //Set properties to the right values
  //showDialogOnce();
}

//Check if there is an element selected.
if(_Element.length() == 0){ eraseInstance(); return; }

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

// Bepaal het insertpunt van het element en ontleed deze
Element el = _Element[0];
Vector3d VecElX = el.vecX(); 
Vector3d VecElY = el.vecY(); 
Vector3d VecElZ = el.vecZ(); 
_Pt0 = el.ptOrg() - (el.dBeamWidth() * 0.5 * VecElZ);

_Pt0.vis();

//Defautl Beam maten
double dBmW = el.dBeamWidth();
double dBmH = el.dBeamHeight();

//Deel de balken op in drie groepen, Stijlen, Regels en Schuin
Beam arBm[] = el.beam();
Beam arStijl[] = VecElX.filterBeamsPerpendicularSort( arBm );
Beam arRegel[] = VecElY.filterBeamsPerpendicularSort( arBm );
Beam arSchuin[0];
for( int i=0;i< arBm .length();i++ ){
  int iV = VecElX.filterBeamsPerpendicular( arBm ).find( arBm[i]);
  int iH = VecElX.filterBeamsParallel( arBm ).find( arBm[i]);
  if ( iV < 0 && iH < 0 ){ arSchuin.append( arBm[i]); }
}

//reportNotice("\n Beam : " + arBm.length());
//reportNotice("\n Stijl : " + arStijl.length());
//reportNotice("\n Regel : " + arRegel.length());
//reportNotice("\n Schuin : " + arSchuin.length());

//De richtingen van twee lijnen opzetten voor het sorteren van de punten
Line lnX(el.ptOrg(), el.vecX());
Line lnY(el.ptOrg(), el.vecY());

double dx;
double dy;
double dz;

//Bepaal de lengte van het element gemeten over de stijlen
double dXmin = 100000;
double dXmax = 0;
for(int i=0;i<arStijl.length();i++){
	Point3d arPt[] = lnX.orderPoints( arStijl[i].realBody().allVertices() );
	for(int p=0;p<arPt.length();p++){
		dx = VecElX.dotProduct(arPt[p] - _Pt0);
		if ( dx < dXmin ) { dXmin = dx; }
		dx = VecElX.dotProduct(arPt[p] - _Pt0);
		if ( dx > dXmax ) { dXmax = dx; }
	}
}
double dElLength = dXmax - dXmin;

//Definieer de uitgangspunten voor de stroppen
Point3d Pt0 = _Pt0 + ( dAfstand * dElLength * VecElX ) ;
Point3d Pt1 = _Pt0 + (dElLength * VecElX ) - ( dAfstand * dElLength * VecElX ) ;

//Verplaats punten naar bovenste regel
Plane pl0(Pt0, VecElX);
Plane pl1(Pt1, VecElX);
Beam bmR0;
Beam bmR1;
for(int i=0;i<arBm.length();i++){	
	Point3d ptBm0 = arBm[i].ptCen() + ( 0.5 * arBm[i].dL() * arBm[i].vecX() ) ;
	Point3d ptBm1 = arBm[i].ptCen() -  ( 0.5 * arBm[i].dL() * arBm[i].vecX() ) ;
	PLine plBm(ptBm0,ptBm1);
	Point3d ptI0[] = plBm.intersectPoints(pl0);
	if ( ptI0.length() > 0 ) { if ( VecElY.dotProduct(ptI0[0] - Pt0) > 0 ) { Pt0 = ptI0[0]; bmR0 = arBm[i]; } }
	Point3d ptI1[] = plBm.intersectPoints(pl1);
	if ( ptI1.length() > 0 ) { if ( VecElY.dotProduct(ptI1[0] - Pt1) > 0 ) { Pt1 = ptI1[0]; bmR1 = arBm[i]; } }
}

//Verplaats punten naar de dichtsbijzijnde stijl
if ( arStijl.length() > 0 ) {
	Beam bm0 = arStijl[0];
	Beam bm1 = arStijl[0];
	for(int i=0;i<arStijl.length();i++){
		double dx00 = VecElX.dotProduct(arStijl[i].ptCen() - Pt0);		if ( dx00 < 0 ) { dx00 = dx00 * -1; }
		double dx01 = VecElX.dotProduct(bm0.ptCen() - Pt0);		if ( dx01 < 0 ) { dx01 = dx01 * -1; }
		if ( dx00 < dx01 ) { bm0 = arStijl[i] ; }
		double dx10 = VecElX.dotProduct(arStijl[i].ptCen() - Pt1);		if ( dx10 < 0 ) { dx10 = dx10 * -1; }
		double dx11 = VecElX.dotProduct(bm1.ptCen() - Pt1);		if ( dx11 < 0 ) { dx11 = dx11 * -1; }
		if ( dx10 < dx11 ) { bm1 = arStijl[i] ; }
	}
	Pt0 = Pt0 + ( (bmR0.vecX().dotProduct(bm0.ptCen() - Pt0 )) * bmR0.vecX() );
	Pt1 = Pt1 + ( (bmR1.vecX().dotProduct(bm1.ptCen() - Pt1 )) * bmR1.vecX() );
}
Pt0.vis(1);
Pt1.vis(2);

_PtG.setLength(2);
if( _bOnInsert || _bOnDebug ){
  _PtG[0] = Pt0;
  _PtG[1] = Pt1;
}

_PtG[0].vis(1);
_PtG[1].vis(2);

if ( sCenter == "Ja" ) {
	dz = VecElZ.dotProduct( _PtG[0] - _Pt0 );
	_PtG[0] = _PtG[0] - ( dz * VecElZ );

	dz = VecElZ.dotProduct( _PtG[1] - _Pt0 );
	_PtG[1] = _PtG[1] - ( dz * VecElZ );
}


//----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

//opnieuw de balken opzoeken die rondom het punt zitten, omdat de gebruiker dit verschoven kan hebben

//een body rondom het punt definieren waarbinnen de aangrenzende balken zich moeten bevinden
Body bR0( _PtG[0], VecElX, VecElY, VecElZ, dBmH * dZoekgebied, dBmH * dZoekgebied, dBmH * dZoekgebied );	bR0.vis(1);
Body bR1( _PtG[1], VecElX, VecElY, VecElZ, dBmH * dZoekgebied, dBmH * dZoekgebied, dBmH * dZoekgebied );	bR1.vis(2);

//de aangrenzende balken opzoeken
Beam bmB0[0];
Beam bmB1[0];
for(int i=0;i<arBm.length();i++){	
	Body bm = arBm[i].realBody();
	if ( bm.hasIntersection(bR0) ) { bmB0.append(arBm[i]); }
	if ( bm.hasIntersection(bR1) ) { bmB1.append(arBm[i]); }
}

if ( bmB0.length() > 0 && bmB1.length() > 0 ) {
	Beam arS0[] = VecElX.filterBeamsPerpendicularSort( bmB0 );
	Beam arR0[] = VecElY.filterBeamsPerpendicularSort( bmB0 );
	for( int i=0;i< bmB0.length();i++ ){
		int iV = VecElX.filterBeamsPerpendicular( bmB0 ).find( bmB0[i]);
		int iH = VecElX.filterBeamsParallel( bmB0 ).find( bmB0[i]);
		if ( iV < 0 && iH < 0 ){ arR0.append( bmB0[i]); }
	}
	Beam arS1[] = VecElX.filterBeamsPerpendicularSort( bmB1 );
	Beam arR1[] = VecElY.filterBeamsPerpendicularSort( bmB1 );
	for( int i=0;i< bmB1.length();i++ ){
		int iV = VecElX.filterBeamsPerpendicular( bmB1 ).find( bmB1[i]);
		int iH = VecElX.filterBeamsParallel( bmB1 ).find( bmB1[i]);
		if ( iV < 0 && iH < 0 ){ arR1.append( bmB1[i]); }
	}
	//Regel(s) doorboren
	for( int i=0;i< arR0.length();i++ ){
		if ( sCenter == "Ja" ) {
			dz = VecElZ.dotProduct( _PtG[0] - arR0[i].ptCen() );
			_PtG[0] = _PtG[0] - ( dz * VecElZ );
		}
		Point3d ptDr1 = _PtG[0] -  ( dBoorHor * arR0[i].vecX() )  + ( 0.5 * arR0[i].dW() * arR0[i].vecY() );
		Point3d ptDr2 = _PtG[0] + ( dBoorHor * arR0[i].vecX() )  + ( 0.5 * arR0[i].dW() * arR0[i].vecY() );
		Drill dr1(ptDr1, arR0[i].vecY() *-1, arR0[i].dW(), dBoorDia);
		Drill dr2(ptDr2, arR0[i].vecY() *-1, arR0[i].dW(), dBoorDia);
		//arR0[i].addTool(dr1); 			//disabeld because there is no speedcut
		//arR0[i].addTool(dr2); 			//disabeld because there is no speedcut
	}
	for( int i=0;i< arR1.length();i++ ){
		if ( sCenter == "Ja" ) {
			dz = VecElZ.dotProduct( _PtG[1] - arR1[i].ptCen() );
			_PtG[1] = _PtG[1] - ( dz * VecElZ );
		}
		Point3d ptDr1 = _PtG[1] -  ( dBoorHor * arR1[i].vecX() )  + ( 0.5 * arR1[i].dW() * arR1[i].vecY() );
		Point3d ptDr2 = _PtG[1] + ( dBoorHor * arR1[i].vecX() )  + ( 0.5 * arR1[i].dW() * arR1[i].vecY() );
		Drill dr1(ptDr1, arR1[i].vecY() *-1, arR1[i].dW(), dBoorDia);
		Drill dr2(ptDr2, arR1[i].vecY() *-1, arR1[i].dW(), dBoorDia);
		//arR1[i].addTool(dr1); 			//disabeld because there is no speedcut
		//arR1[i].addTool(dr2); 			//disabeld because there is no speedcut
	}
	//Stijl(len) doorboren
	for( int i=0;i< arS0.length();i++ ){
		Point3d ptDr = _PtG[0] - ( dBoorVer * VecElY );
		dx  = VecElX.dotProduct(ptDr - (arS0[i].ptCen() - (0.5 * arS0[i].dW() * VecElX)) );
		ptDr = ptDr - ( dx * VecElX );
		Drill dr(ptDr, VecElX, arS0[i].dW(), dBoorDia);
		//arS0[i].addTool(dr);  			//disabeld because there is no speedcut
	}
	for( int i=0;i< arS1.length();i++ ){
		Point3d ptDr = _PtG[1] - ( dBoorVer * VecElY );
		dx  = VecElX.dotProduct(ptDr - (arS1[i].ptCen() - (0.5 * arS1[i].dW() * VecElX)) );
		ptDr = ptDr - ( dx * VecElX );
		Drill dr(ptDr, VecElX, arS1[i].dW(), dBoorDia);
		//arS1[i].addTool(dr);  			//disabeld because there is no speedcut
	}
}

// Teken de lussen
for(int i=0;i<_PtG.length();i++){
	Display dpRope(-1);
	PLine plRope(VecElZ);
	Point3d ptRope = _PtG[i] ;
	plRope.addVertex(ptRope + VecElY * U(200));
	plRope.addVertex(ptRope -  VecElY * U(200), U(300), _kCWise);
	plRope.addVertex(ptRope + VecElY * U(200), U(300), _kCWise);
	dpRope.draw(plRope);
}

Map itemMap= Map();
itemMap.setString("OMSCHRIJVING", "Hijstouw");
itemMap.setString("LENGTE", dTouwLengte);
itemMap.setString("BREEDTE", "");
itemMap.setString("DIKTE","");
itemMap.setString("DIAMETER",dBoorDia);
itemMap.setString("AANTAL",_PtG.length()); 
itemMap.setString("MATERIAAL","Touw");
itemMap.setString("ARTIKELNUMMER","999999");

ElemItem item(0, "Hijstouw", _Pt0, el.vecZ(), itemMap);
item.setShow(_kNo);
el.addTool(item);

assignToElementGroup(el, TRUE, 0, 'E');

#End
#BeginThumbnail



#End
