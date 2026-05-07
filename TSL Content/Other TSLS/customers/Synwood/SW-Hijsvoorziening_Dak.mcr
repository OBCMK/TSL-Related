#Version 7
#BeginDescription












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
//Versie 1.0.0

Unit(1,"mm");
String sArTrueFalse[] = {"Ja", "Nee"};

PropInt			iBeamL	(0  , U(1),			"Spoor nr ? links");
PropDouble	dHeightL	(1  , U(600),		"Hoogte Links");
PropString		sBeamL	(3  , sArTrueFalse,	"Plaats links",0);
PropInt			iBeamR	(4  , U(1),			"Spoor nr ? rechts");
PropDouble	dHeightR	(5  , U(600),		"Hoogte rechts");
PropString		sBeamR	(6  , sArTrueFalse,	"Plaats rechts",0);
PropDouble	dBoorDia	(9  , U(8),			"Boor diameter");
PropString		sSpeedCut	(10, sArTrueFalse,	"Gebruik SC",0);

//Insert
if(_bOnInsert){
	_Element.append(getElement(T("Selecteer een element")));
	showDialogOnce();
}

//Check if there is an element selected.
if(_Element.length() == 0){
	eraseInstance();
	return;
}

//Assign to locally declared Element; el.
Element el = _Element[0];
_Pt0 = el.ptOrg();
assignToElementGroup(el, TRUE, 0, 'T');

//Set common vectors
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

//Set common draw 
Display dp(8);

//Teken het symbool
if ( sBeamL == "Nee" && sBeamR == "Nee" ) {
	double Grootte = 30;
	Point3d PtSymbol0 = _Pt0 ;
	Point3d PtSymbol1 = PtSymbol0 + (Grootte * -2 * el.vecY()) ;
	Point3d PtSymbol2 = PtSymbol1 -  (Grootte * 1 * el.vecX())  + (Grootte * -1 * el.vecY()) ;
	Point3d PtSymbol3 = PtSymbol1 + (Grootte * 1 * el.vecX())  + (Grootte * -1 * el.vecY()) ;

	PLine lnSymbol1(PtSymbol0,PtSymbol1);
	PLine lnSymbol2(PtSymbol1,PtSymbol2);
	PLine lnSymbol3(PtSymbol1,PtSymbol3);
	dp.draw(lnSymbol1);
	dp.draw(lnSymbol2);
	dp.draw(lnSymbol3);
}

//Get entities from element
Beam arBm[] = el.beam();
if ( arBm.length() == 0 ) { return; }

//Fill arrays with beams sorted on their direction in the element
Beam arBmY[] = vx.filterBeamsPerpendicularSort( arBm );			//Vertical beams
Beam arBmX[] = vy.filterBeamsPerpendicularSort( arBm );			//Horizontal beams
Beam arBmD[0];														//Diagonal beams
Point3d arPtD[0];														//The outerpoint of the diagonal beam depending on it direction
int arLckD[0];															//a trigger to determin if the beam is used later on in the routine
for( int i=0;i< arBm.length();i++ ){
	int iV = arBmY.find( arBm[i] );
	int iH = arBmX.find( arBm[i] );
	if ( iV < 0 && iH < 0 ){
		Point3d pt = arBm[i].ptCen();
		if ( vx.angleTo(arBm[i].vecX()) < 90 ) { 
			//van deze balk wil ik het punt meest links hebben
			Point3d arPt[] = arBm[i].realBody().allVertices();
			for(int j=0; j<arPt.length(); j++){
				if( vx.dotProduct( arPt[j] - pt ) < 0 ){ pt = arPt[j]; }
			}
		}  else {
			//van deze balk wil ik het punt meest rechts hebben
			Point3d arPt[] = arBm[i].realBody().allVertices();
			for(int j=0; j<arPt.length(); j++){
				if( vx.dotProduct( arPt[j] - pt ) > 0 ){ pt = arPt[j]; }
			}
		}
		arBmD.append( arBm[i] );
		arPtD.append( pt );
		arLckD.append(0);
		pt.vis(6);
	}
}
//Now we have to combine and sort the Y-direction beams with the D-direction beams
Beam arBmC[0];
for( int i=0;i<arBmY.length();i++ ){
	for( int d=0;d<arBmD.length();d++ ){
		if ( arLckD[d] == 0 ) {
			double dx = vx.dotProduct(arPtD[d] - arBmY[i].ptCen());
			if ( dx < 0 ) {
				arBmC.append(arBmD[d]);
				arLckD[d] = 1;
			}
		} 
	}
	arBmC.append(arBmY[i]);
}
for( int d=0;d<arBmD.length();d++ ){
	if ( arLckD[d] == 0 ) {
		arBmC.append(arBmD[d]);
		arLckD[d] = 1;
	}
}

//We want the _Pt0 to be the Bottom Left point on Top of the element beams
if ( arBm.length() > 0 ) {
	Point3d ptTmp = _Pt0;
	double dCorX = 0;
	double dCorY = 0;
	for(int i=0;i<arBm.length();i++){
		Body bd = arBm[i].realBody();
		Point3d arPt[] = bd.allVertices();
		for(int j=0; j<arPt.length(); j++){
			double dx = vx.dotProduct( arPt[j] - ptTmp );
			double dy = vy.dotProduct( arPt[j] - ptTmp );
			if( dx < dCorX ){ dCorX = dx; }
			if( dy < dCorY ){ dCorY = dy; }
		}
	}
	_Pt0 = ptTmp + (dCorX * vx ) + (dCorY * vy );
	_Pt0.vis(1);
}
//We want to get the width and length of the element on the beam level
double dElWidth = 0;
double dElLength = 0;
if ( arBm.length() > 0 ) {
	for(int i=0;i<arBm.length();i++){
		Body bd = arBm[i].realBody();
		Point3d arPt[] = bd.allVertices();
		for(int j=0; j<arPt.length(); j++){
			double dx = vx.dotProduct( arPt[j] - _Pt0 );
			if( dx > dElWidth ){ dElWidth = dx; }
			double dy = vy.dotProduct( arPt[j] - _Pt0 );
			if( dy > dElLength ){ dElLength = dy; }
		}
	}
}

if ( dElLength < 1001 ) {
	reportWarning("\nElement is te kort voor hijsvoorziening Tsl !");
	return;
}

//Check the property value's
if ( iBeamL < 1 ) 					{ iBeamL.set(1);					reportMessage("\nSpoor nr Links aangepast"); }
if ( iBeamL > arBmC.length() )		{ iBeamL.set(arBmC.length());		reportMessage("\nSpoor nr Links aangepast"); }
if ( iBeamR < 1 )					{ iBeamR.set(1); 					reportMessage("\nSpoor nr Rechts aangepast"); }
if ( iBeamR > arBmC.length() )	{ iBeamR.set(arBmC.length());	reportMessage("\nSpoor nr Rechts aangepast"); }

if ( dHeightL< 500) 				{ dHeightL.set(500);				reportMessage("\nPlaats Links aangepast"); }
if ( dHeightL> dElLength - 500)	{ dHeightL.set(dElLength - 500);	reportMessage("\nPlaats Links aangepast"); }
if ( dHeightR< 500)				{ dHeightR.set(500);				reportMessage("\nPlaats Rechts aangepast"); }
if ( dHeightR> dElLength - 500)	{ dHeightR.set(dElLength - 500);	reportMessage("\nPlaats Rechts aangepast"); }

int iRope = 0;
_PtG.setLength(0);
if ( sBeamL == "Ja" ) {
	Point3d ptHeight = _Pt0 + (0.5 * dElWidth * vx) + (dHeightL * vy) - (0.5 * el.dBeamWidth() * vz);	//ptHeight.vis(1);
	Body bdHeight(ptHeight,vx,vy,vz,dElWidth,1,el.dBeamWidth() ); 
	if ( _bOnDebug ) { dp.draw(bdHeight); }

	Beam arBmHeight[0];
	for( int i=0;i<arBmC.length();i++ ){
		Body bd = arBmC[i].realBody();
		if ( bdHeight.hasIntersection(bd) ) {
			arBmHeight.append(arBmC[i]);
		}
	}
	Beam bm = arBmHeight[iBeamL-1];
	
	Plane pl( (_Pt0 + (dHeightL * vy)),vy);		//pl.vis(1);
	Line ln(bm.ptCen(),bm.vecX());			//ln.vis(2);
	Point3d pt = ln.intersect(pl,0);				pt.vis(3);
	_PtG.append(pt);

	Point3d ptA	= pt + ( 0.5 * bm.dW() * bm.vecY() ) +  (100 * bm.vecX()) + (0.5 * bm.dH() * bm.vecZ()) - (0.333 * bm.dH() * bm.vecZ());		//ptA.vis(3);
	Point3d ptB	= pt + ( 0.5 * bm.dW() * bm.vecY() )  -  (100 * bm.vecX()) + (0.5 * bm.dH() * bm.vecZ()) - (0.666 * bm.dH() * bm.vecZ());		//ptB.vis(3);
	Point3d ptA1	= ptA - (bm.dW() * bm.vecY());																	//ptA1.vis(4);
	Point3d ptB1	= ptB - (bm.dW() * bm.vecY());																	//ptB1.vis(4);
	
	if ( sSpeedCut == "Ja" ) {
			Drill drA(ptA, bm.vecY()*-1 , bm.dW(), dBoorDia);		bm.addTool(drA);
			Drill drB(ptB, bm.vecY()*-1 , bm.dW(), dBoorDia);	bm.addTool(drB);
	}

	PLine plRope(el.vecZ());
	plRope.addVertex(ptA);
	plRope.addVertex(ptA1);
	plRope.addVertex(ptB1, U(200), _kCWise);
	plRope.addVertex(ptB);
	plRope.addVertex(ptA, U(200), _kCWise);
	dp.draw(plRope);
	
	iRope = iRope + 1;
}

if ( sBeamR == "Ja" ) {
	Point3d ptHeight = _Pt0 + (0.5 * dElWidth * vx) + (dHeightR * vy) - (0.5 * el.dBeamWidth() * vz);	//ptHeight.vis(1);
	Body bdHeight(ptHeight,vx,vy,vz,dElWidth,1,el.dBeamWidth() ); 
	if ( _bOnDebug ) { dp.draw(bdHeight); }

	Beam arBmHeight[0];
	for( int i=arBmC.length()-1;i>-1;i-- ){
		Body bd = arBmC[i].realBody();
		if ( bdHeight.hasIntersection(bd) ) {
			arBmHeight.append(arBmC[i]);
		}
	}
	Beam bm = arBmHeight[iBeamR-1];
	
	Plane pl( (_Pt0 + (dHeightR * vy)),vy);	//pl.vis(1);
	Line ln(bm.ptCen(),bm.vecX());			//ln.vis(2);
	Point3d pt = ln.intersect(pl,0);				pt.vis(3);
	_PtG.append(pt);
	
	Point3d ptA	= pt + ( 0.5 * bm.dW() * bm.vecY() ) +  (100 * bm.vecX()) + (0.5 * bm.dH() * bm.vecZ()) - (0.333 * bm.dH() * bm.vecZ());		//ptA.vis(3);
	Point3d ptB	= pt + ( 0.5 * bm.dW() * bm.vecY() )  -  (100 * bm.vecX()) + (0.5 * bm.dH() * bm.vecZ()) - (0.666 * bm.dH() * bm.vecZ());		//ptB.vis(3);
	Point3d ptA1	= ptA - (bm.dW() * bm.vecY());																	//ptA1.vis(4);
	Point3d ptB1	= ptB - (bm.dW() * bm.vecY());																	//ptB1.vis(4);
	
	if ( sSpeedCut == "Ja" ) {
			Drill drA(ptA, bm.vecY()*-1 , bm.dW(), dBoorDia);		bm.addTool(drA);
			Drill drB(ptB, bm.vecY()*-1 , bm.dW(), dBoorDia);	bm.addTool(drB);
	}

	PLine plRope(el.vecZ());
	plRope.addVertex(ptA);
	plRope.addVertex(ptA1);
	plRope.addVertex(ptB1, U(200), _kCWise);
	plRope.addVertex(ptB);
	plRope.addVertex(ptA, U(200), _kCWise);
	dp.draw(plRope);
	
	iRope = iRope + 1;
}

Map itemMapRope= Map();
itemMapRope.setString("OMSCHRIJVING", "Hijsband");
itemMapRope.setString("LENGTE", "");
itemMapRope.setString("BREEDTE", "");
itemMapRope.setString("DIKTE","");
itemMapRope.setString("DIAMETER","");
itemMapRope.setString("AANTAL", iRope); 
itemMapRope.setString("MATERIAAL","Band");
itemMapRope.setString("ARTIKELNUMMER","999999");
ElemItem itemRope(1, T("HIJSTOUW"), _Pt0, el.vecZ(), itemMapRope);
itemRope.setShow(_kNo);
el.addTool(itemRope);


//For debugging purpose only. Draw entities.
if(_bOnDebug){
  Beam arBm[] = el.beam();
  Display dpDebug(32);
  for(int i=0; i<arBm.length(); i++){
    dpDebug.draw(arBm[i].realBody());
  }
/*  Sheet arSh[] = el.sheet();
  for(int i=0; i<arSh.length(); i++){
    if(arSh[i].myZoneIndex() == 1){
      dpDebug.color(5);
      dpDebug.draw(arSh[i].realBody());
    }
    else if(arSh[i].myZoneIndex() == -1){
      dpDebug.color(2);
      dpDebug.draw(arSh[i].realBody());
    }
  }
*/
}

#End
#BeginThumbnail









#End
