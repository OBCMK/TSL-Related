#Version 7
#BeginDescription




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 3
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2004 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 041122
* Change:  First revision
*
* Revised: Anno Sportel 050121
* Change:  Insert tube from top.
*
* Revised: Anno Sportel 060107 (v2.0)
* Change: Completely revise the tsl.
*
* Revised: Anno Sportel 060207 (v2.1)
* Change: Exclude hardboard from dimensioning (sublabel = X)
*
* Revised: Anno Sportel 060419 (v2.2)
* Change: Correct position of dimpoints
*
* Revised: Anno Sportel 060425 (v2.3)
* Change: Correct position of dimpoints, inner points of trimming
*
* Revised: Harold van Aarsen 070717 (v2.4)
* Change:	Possibility to switch off under or upper beam
*			Added _PtG for text
*
*/

Unit(1,"mm"); // script uses mm
double dEps = U(0.01);

//Properties
double arDDiam[] = {U(110),U(125),U(160),U(200),U(250),U(315),U(400),U(500)};
String arSArt[] = {"999990", "999991", "999992", "999993", "999980", "999981", "999982", "999983"};
String arYesNo[] = {"Ja","Nee"};

PropDouble dDiamOriginal	(0,arDDiam,T("Diameter"));
PropDouble dDiamOverrule	(1,0,T("Overrule diameter"));
PropDouble dAngle			(2, 90, T("Hoek t.o.v. grondvlak"));
PropString sDimStyle			(3, _DimStyles, "Dimension style");
PropString sUpperBeam		(4, arYesNo, "Maak boven regel");
PropString sLowerBeam		(5, arYesNo, "Maak onder regel");

String sArt = arSArt[arDDiam.find(dDiamOriginal,0)];
double dDiam = dDiamOriginal;
dAngle.setFormat(_kAngle);
if(dDiamOverrule > 0){
  dDiam = dDiamOverrule;
  sArt = "999900";
}

//Insert
if( _bOnInsert ){
	_Element.append(getElement(T("Selecteer een element")));
	_Pt0 = getPoint(T("Selecteer het invoegpunt.\nNOTE: Dit punt wordt automatisch op de bovenkant van de onderplaat geprojecteerd!"));
	
	showDialogOnce();
	return;
}

//Check if element is selected.
if( _Element.length() == 0 ){eraseInstance(); return;}

//Assign selected element to el.
Element el = _Element[0];

//Array of beams & sheeting.
Beam arBm[] = el.beam();
Sheet arSh[] = el.sheet();

// If element gets deleted then also delete all contents of the _Map
if ( _bOnElementDeleted ) {
	int MapLength = _Map.length();
	for( int i=0;i<MapLength;i++ ){ 
		Entity ent = _Map.getEntity(i);
		ent.dbErase();		
	}
}


//Delete created beams
int nIndex=0;
while( _Map.hasEntity("bmHor"+nIndex) ){
	Entity ent = _Map.getEntity("bmHor"+nIndex);
	ent.dbErase();
	nIndex++;
}
nIndex=0;
while( _Map.hasEntity("bmVer"+nIndex) ){
	Entity ent = _Map.getEntity("bmVer"+nIndex);
	ent.dbErase();
	nIndex++;
}
if( _Map.hasEntity("shHardBoard") ){
	Entity ent = _Map.getEntity("shHardBoard");
	ent.dbErase();
}
_Map = Map();

//set display
Display dp(-1);

//Useful set of vectors.
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

//Project insertion point to bottom zone 0
Point3d ptBottom = el.ptOrg() - vz * el.zone(0).dH();
Plane pnPt0( ptBottom, vz );
Line lnPt0( _Pt0, _ZW );
_Pt0 = lnPt0.intersect(pnPt0,0);

//Vector for direction of tube
Vector3d vTube(_ZW.rotateBy((90 - dAngle), vx));
if( vTube.isParallelTo(vy) ){
	reportWarning(T("\nDakdoorvoer loopt parallel met balken!\nPas de hoek aan!"));
	return;
}
Line lnTube( _Pt0, vTube );

//Find top of tube.
double dHardBoard = U(3);
int bHardBoard = TRUE;
Point3d ptTop = el.ptOrg();
for( int i=1;i<4;i++ ){
	double dZone = el.zone(i).dH();
	if( dZone > 0 ){
		bHardBoard = FALSE;
		dHardBoard = 0;
	}
	ptTop = ptTop + vz * dZone;
}

double dOffsetTop = U(10);
Plane pnTop( ptTop + vz * (dOffsetTop + dHardBoard), vz );

Point3d ptTubeTop = lnTube.intersect(pnTop, 0);
//ptTubeTop.vis(1);

//Find bottom of tube
for( int i=-1;i>-5;i-- ){
	double dZone = el.zone(i).dH();
	ptBottom = ptBottom - vz * dZone;
}

double dOffsetBottom = U(4);
Plane pnBottom( ptBottom + vz * dOffsetBottom, vz );

Point3d ptTubeBottom = lnTube.intersect(pnBottom, 0);
//ptTubeBottom.vis(3);

//Draw tube and cut sheeting
Body bdTube(ptTubeBottom - vTube * U(1000), ptTubeTop + vTube * U(1000), 0.5 * dDiam);
SolidSubtract ss(bdTube);
Sheet arShCut[0];
for( int i=0;i<arSh.length();i++ ){
	if( arSh[i].myZoneIndex() < 4 ){
		arShCut.append(arSh[i]);
	}
}
int nNrOfShCut = ss.addMeToGenBeamsIntersect(arShCut);

bdTube.subPart(Body(ptTubeBottom - vTube * U(1000), ptTubeTop + vTube * U(1000), 0.5 * dDiam - U(2)));
bdTube.subPart(Body(ptTubeBottom, vx, vy, vz, U(5000), U(5000), U(5000), 0, 0, -1));
bdTube.subPart(Body(ptTubeTop, vx, vy, vz, U(5000), U(5000), U(5000), 0, 0, 1));
bdTube.vis();
dp.draw(bdTube);

//Find position of trimming
Point3d ptTubeTopZn0 = lnTube.intersect(Plane(el.ptOrg(),vz), 0);
//ptTubeTopZn0.vis(220);
Point3d ptTubeBottomZn0 = lnTube.intersect(pnPt0,0);
//ptTubeBottomZn0.vis(120);

double dPlay = U(2);
double dBmW = el.dBeamHeight();
double dBmH = el.dBeamWidth();

double dAngleTo = vz.angleTo(vTube,vx);
if( cos(dAngleTo) == 0 )return;


//@@@@@ AS: Punt voor harold
Point3d ptHarold = ptTubeBottom - vy * 0.5 * (dDiam/abs(cos(dAngleTo)));
ptHarold.vis();
//@@@@@ AS: Punt voor harold


double dDist = 0.5 * (dDiam/abs(cos(dAngleTo)) + dBmW) + dPlay;
Point3d ptTrimmingTop = ptTubeTopZn0 + vy * dDist;
Point3d ptTrimmingBottom = ptTubeBottomZn0 - vy * dDist + vz * el.zone(0).dH();

if( vy.dotProduct(ptTubeTopZn0 - ptTubeBottomZn0) < 0 ){
	ptTrimmingTop = ptTubeBottomZn0 + vy * dDist + vz * el.zone(0).dH();
	ptTrimmingBottom = ptTubeTopZn0 - vy * dDist;
}
dDist = 0.5 * (dDiam + dBmW) + dPlay;
Point3d ptTrimmingLeft = ptTubeTopZn0 - vx *  dDist;
Point3d ptTrimmingRight = ptTubeTopZn0 + vx *  dDist;
//ptTrimmingTop.vis(40);
//ptTrimmingBottom.vis(70);
//ptTrimmingLeft.vis(130);
//ptTrimmingRight.vis(170);

//Find beams to stretch to, left & right.
Point3d arPtHor[] = { ptTrimmingTop, ptTrimmingBottom };
Beam arBmLeft[] = { Beam(), Beam() };
double arDLeft[] = { double(), double() };
int bLeftSet = FALSE;
Beam arBmRight[] = { Beam(), Beam() };
double arDRight[] = { double(), double() };
int bRightSet = FALSE;

for( int i=0;i<arPtHor.length();i++ ){
	Point3d pt = arPtHor[i];
	Line ln(pt, vx);
	
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		if( !bm.bIsValid() || bm.bIsDummy() || bm.vecX().isParallelTo(vx) )continue;
		Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		if( ((vy.dotProduct(pt-ptBmMin)) * (vy.dotProduct(pt-ptBmMax))) > 0 )continue;		
	
		Point3d ptIntersect = ln.intersect(Plane(bm.ptCen(), vz.crossProduct(bm.vecX())), 0);
		double dDist = vx.dotProduct(ptIntersect - pt);
		
		if( dDist < 0 ){
			if( !bLeftSet ){
				bLeftSet = TRUE;
				arDLeft[i] = dDist;
				arBmLeft[i] = bm;
			}
			else{
				if( (dDist - arDLeft[i]) > dEps ){
					arDLeft[i] = dDist;
					arBmLeft[i] = bm;
				}
			}
		}
		else if( dDist > 0 ){
			if( !bRightSet ){
				bRightSet = TRUE;
				arDRight[i] = dDist;
				arBmRight[i] = bm;
			}
			else{
				if( (arDRight[i] - dDist) > dEps ){
					arDRight[i] = dDist;
					arBmRight[i] = bm;
				}
			}
		}
		else{
			
		}
		//ptIntersect.vis(i);
	}
	
	bLeftSet = FALSE;
	bRightSet = FALSE;
}

//Create horizontal trimming
int iBm = 0;
for( int i=0;i<arPtHor.length();i++ ){
	Point3d pt = arPtHor[i];
	int iGoOn = TRUE;
	if ( sUpperBeam == "Nee" ) {
		if ( vx.dotProduct( pt - _Pt0 ) > 0 ) { iGoOn = FALSE; }
	}
	if ( sLowerBeam== "Nee" ) {
		if ( vx.dotProduct( _Pt0 - pt ) > 0 ) { iGoOn = FALSE; }
	}
	if ( arBm.length() == 0 ) {
		iGoOn = FALSE;
	}

	if ( iGoOn == TRUE ) {
		Beam bm;
		bm.dbCreate(pt, vx, vy, vz, U(100), dBmW, dBmH, 0, 0, -1);
		bm.setColor(32);
		bm.assignToElementGroup(el, 1, 0, 'Z');
		bm.setBeamCode("DVS");
		bm.stretchDynamicTo(arBmLeft[i]);
		bm.stretchDynamicTo(arBmRight[i]);
		arBm.append(bm);
		iBm++;
		_Map.setEntity("bmHor" + iBm, bm);
	}
}

//Find beams to stretch to, left & right.
Point3d arPtVer[] = { ptTrimmingLeft, ptTrimmingRight };
Beam arBmBottom[] = { Beam(), Beam() };
double arDBottom[] = { double(), double() };
int bBottomSet = FALSE;
Beam arBmTop[] = { Beam(), Beam() };
double arDTop[] = { double(), double() };
int bTopSet = FALSE;

for( int i=0;i<arPtVer.length();i++ ){
	Point3d pt = arPtVer[i];
	Line ln(pt, vy);
	
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		if( !bm.bIsValid() || bm.bIsDummy() || bm.vecX().isParallelTo(vy) )continue;
		Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		if( ((vx.dotProduct(pt-ptBmMin)) * (vx.dotProduct(pt-ptBmMax))) > 0 )continue;		
	
		Point3d ptIntersect = ln.intersect(Plane(bm.ptCen(), vz.crossProduct(bm.vecX())), 0);
		double dDist = vy.dotProduct(ptIntersect - pt);
		
		if( dDist < 0 ){
			if( !bBottomSet ){
				bBottomSet = TRUE;
				arDBottom[i] = dDist;
				arBmBottom[i] = bm;
			}
			else{
				if( (dDist - arDBottom[i]) > dEps ){
					arDBottom[i] = dDist;
					arBmBottom[i] = bm;
				}
			}
		}
		else if( dDist > 0 ){
			if( !bTopSet ){
				bTopSet = TRUE;
				arDTop[i] = dDist;
				arBmTop[i] = bm;
			}
			else{
				if( (arDTop[i] - dDist) > dEps ){
					arDTop[i] = dDist;
					arBmTop[i] = bm;
				}
			}
		}
		else{
			
		}
		//ptIntersect.vis(i);
	}
	
	bBottomSet = FALSE;
	bTopSet = FALSE;
}

//Create vertical trimming
for( int i=0;i<arPtVer.length();i++ ){
	if ( arBm.length() != 0 ) {
		Point3d pt = arPtVer[i];
		Beam bm;
		bm.dbCreate(pt, vy, vx, vz, U(100), dBmW, dBmH, 0, 0, -1);
		bm.setColor(32);
		bm.assignToElementGroup(el, 1, 0, 'Z');
		bm.setBeamCode("DVS");
		bm.stretchDynamicTo(arBmBottom[i]);
		bm.stretchDynamicTo(arBmTop[i]);
		arBm.append(bm);
		_Map.setEntity("bmVer"+i, bm);
	}
}

//Create sheet on top of tube
double dWidth = dDiam + 2 * (dPlay + dBmW);
double dHeight = (Vector3d(ptTrimmingTop - ptTrimmingBottom).length()) + dBmW;
if( bHardBoard ){
	if ( arBm.length() != 0 ) {
		Sheet shHardBoard;
		shHardBoard.dbCreate( ptTrimmingTop + vy * 0.5 * dBmW, vx, vy, vz, dWidth, dHeight, dHardBoard, 0, -1, 1);
		shHardBoard.setColor(2);
		shHardBoard.assignToElementGroup(el, 1, 1, 'Z');
		shHardBoard.setMaterial("Hardboard");
		shHardBoard.setSubLabel("X");
		_Map.setEntity("shHardBoard",shHardBoard);
		arSh.append(shHardBoard);
		shHardBoard.addTool(ss);
	}
}

//Place text
Display dpText(-1);
double dLength = (Vector3d(ptTubeTop - ptTubeBottom)).length() + dDiam * abs(tan(dAngleTo));
String sLength;
sLength.formatUnit(dLength, 2, 0);
dpText.dimStyle(sDimStyle);

if( _PtG.length() == 0 ){
	_PtG.append(ptTubeTop + ( vx * (0.5 * dWidth + 2 * dBmW) ) + ( vy * dBmW ) ) ;
}

dpText.draw("PVC Ø"+dDiam, _PtG[0] , vx, vy, 1, 1.5);
dpText.draw("L = "+ sLength, _PtG[0] , vx, vy, 1, -1.5);

//Export to DXA
Map itemMapTube= Map();
itemMapTube.setString("OMSCHRIJVING", "PVC buis");
itemMapTube.setString("LENGTE", sLength);
itemMapTube.setString("BREEDTE", "");
itemMapTube.setString("DIKTE","");
itemMapTube.setString("DIAMETER",dDiam);
itemMapTube.setString("AANTAL",1); 
itemMapTube.setString("MATERIAAL","PVC");
itemMapTube.setString("ARTIKELNUMMER",sArt);
ElemItem itemTube(1, T("PVC-BUIS"), _Pt0 , vz, itemMapTube);
itemTube.setShow(_kNo);
el.addTool(itemTube);

//place elemtext for dimensioning
ElemText arElTxts[] = el.elemTexts();
ElemText arElTxtsNew[0];
for(int i=0;i<arElTxts.length();i++){
  if( arElTxts[i].idRef() == _ThisInst )continue;
  arElTxtsNew.append(arElTxts[i]);
}


//------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
//place dim line
Beam arSpr[] = vx.filterBeamsPerpendicularSort( arBm);
if ( arSpr.length() > 0 ) {
	Beam bmSprL = arSpr[arSpr.length()-1];
	Beam bmSprR = arSpr[0];
	Beam bmRavL = arSpr[arSpr.length()-1];
	Beam bmRavR = arSpr[0];
	
	for(int i=0;i<arSpr.length();i++){
		if ( arSpr[i].beamCode() == "DVS" ) {
			double dx = vx.dotProduct( _Pt0 - arSpr[i].ptCen() );
			if ( dx < 0  )	{ if ( dx > vx.dotProduct( _Pt0 - bmRavL.ptCen() ) ) { bmRavL= arSpr[i]; } }
			else 			{ if ( dx < vx.dotProduct( _Pt0 - bmRavR.ptCen() ) ) { bmRavR= arSpr[i]; } }
		}
	}
	for(int i=0;i<arSpr.length();i++){
		if ( arSpr[i].name("hsbId") == "4101" ) {
			double dx = vx.dotProduct( _Pt0 - arSpr[i].ptCen() );
			if ( dx < 0  )	{ if ( dx > vx.dotProduct( _Pt0 - bmSprL.ptCen() ) ) { bmSprL = arSpr[i]; } }
			else 			{ if ( dx < vx.dotProduct( _Pt0 - bmSprR.ptCen() ) ) { bmSprR = arSpr[i]; } }
		}
	}

	Point3d arPtDimLine[0];
	arPtDimLine.append(bmSprL.ptCen() + ( vy.dotProduct( _Pt0 - bmSprL.ptCen()) * vy) - ( 0.5 * bmSprL.dW() * vx ));
	arPtDimLine.append(bmRavL.ptCen() + ( vy.dotProduct( _Pt0 - bmRavL.ptCen()) * vy) - ( 0.5 * bmRavL.dW() * vx ));
	//arPtDimLine.append(_Pt0);
	arPtDimLine.append(bmRavR.ptCen() + ( vy.dotProduct( _Pt0 - bmRavR.ptCen()) * vy) + ( 0.5 * bmRavR.dW() * vx ));
	arPtDimLine.append(bmSprR.ptCen() + ( vy.dotProduct( _Pt0 - bmSprR.ptCen()) * vy) + ( 0.5 * bmSprR.dW() * vx ));

	DimLine dimLine(_Pt0, vx, vy);
	Dim dim(dimLine, arPtDimLine, "<>", "<>", _kDimDelta);
	dim.setDeltaOnTop(FALSE);
	//dim.setReadDirection(vx);
	dp.dimStyle(sDimStyle);
	dp.draw(dim);
}

assignToElementGroup(el);

//Debug
if( _bOnDebug ){
	GenBeam arGBm[] = el.genBeam();
	Display dpDebug(-1);
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		if( gBm.myZoneIndex() > 3 )continue;
		dpDebug.color( gBm.color() );
		dpDebug.draw( gBm.realBody() );
	}
}

	




#End
#BeginThumbnail




#End
