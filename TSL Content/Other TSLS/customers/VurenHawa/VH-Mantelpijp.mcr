#Version 7
#BeginDescription
TSL voor het plaatsen van een mantelpijp
---------------------------------------------------------------------------------

Omschrijving:
---------------------
De tsl plaatst een mantelpijp. In het property scherm van de tsl zijn een aantal instellingen van de pijp te wijzigen.
De tsl past de betrokken elementen aan. Er wordt een gat in de onderhuid gemaakt.

Hoe te plaatsen:
--------------------------
Stap 1. Selecteer het element. Dit is het element waar het referentiepunt op geprojecteerd kan worden.
Stap 2. Selecteer het referentiepunt van de sparing. Dit is het hart van de buis.
Stap 3. Controleer of de standaard ingestelde waarden in het 'Property Dialog...' voldoen; wijzig ze eventueel.




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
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
* Revised: Anno Sportel 060227
* Change:  First revision
*
*/

Unit(1,"mm"); // script uses mm
double dEps = U(0.01);

//Properties
PropDouble dDiam(0,U(200),T("Diameter mantelpijp"));

PropDouble dDiamHoleInSheet(1,U(200),T("Diameter gat in onderhuid"));

PropDouble dAngle(2, 90, T("Hoek t.o.v. grondvlak"));
dAngle.setFormat(_kAngle);

PropDouble dOffsetTop(3, U(25), T("Hoogte mantelpijp boven sporen"));

//PropString sDimStyle(0, _DimStyles, "Dimension style");

//Insert
if( _bOnInsert ){
	_Element.append(getElement(T("Selecteer een element")));
	_Pt0 = getPoint(T("Selecteer het invoegpunt.\nNOTE: Dit punt wordt automatisch op de bovenkant van de sporen geprojecteerd!"));
	
	showDialogOnce("_Default");
	return;
}

//Check if element is selected.
if( _Element.length() == 0 ){eraseInstance(); return;}

//Assign selected element to el.
Element el = _Element[0];

//Array of beams & sheeting.
Sheet arSh[] = el.sheet();

//set display
Display dp(-1);

//Useful set of vectors.
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

//Project insertion point to top zone 0
Point3d ptTop = el.ptOrg();
Plane pnPt0( ptTop, vz );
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
ptTop = _Pt0;

Plane pnTop( ptTop + vz * dOffsetTop, vz );

Point3d ptTubeTop = lnTube.intersect(pnTop, 0);
ptTubeTop.vis(1);

//Find bottom of tube
Point3d ptBottom = el.ptOrg() - vz * el.zone(0).dH();
if( dDiam == dDiamHoleInSheet ){
	for( int i=-1;i>-5;i-- ){
		double dZone = el.zone(i).dH();
		ptBottom = ptBottom - vz * dZone;
	}
}

double dOffsetBottom = U(0);
Plane pnBottom( ptBottom + vz * dOffsetBottom, vz );

Point3d ptTubeBottom = lnTube.intersect(pnBottom, 0);
ptTubeBottom.vis(3);

//Draw tube and cut sheeting
//Cut sheeting
Body bdHoleInSheet(ptTubeBottom - vTube * U(1000), ptTubeTop + vTube * U(1000), 0.5 * dDiamHoleInSheet);
SolidSubtract ss(bdHoleInSheet);
Sheet arShCut[0];
for( int i=0;i<arSh.length();i++ ){
	if( arSh[i].myZoneIndex() < 4 ){
		arShCut.append(arSh[i]);
	}
}
int nNrOfShCut = ss.addMeToGenBeamsIntersect(arShCut);

//Draw tube
Body bdTube(ptTubeBottom - vTube * U(1000), ptTubeTop + vTube * U(1000), 0.5 * dDiam);
bdTube.subPart(Body(ptTubeBottom - vTube * U(1000), ptTubeTop + vTube * U(1000), 0.5 * dDiam - U(2)));
bdTube.subPart(Body(ptTubeBottom, vx, vy, vz, U(5000), U(5000), U(5000), 0, 0, -1));
bdTube.subPart(Body(ptTubeTop, vx, vy, vz, U(5000), U(5000), U(5000), 0, 0, 1));
bdTube.vis();
dp.draw(bdTube);

assignToElementGroup(el,TRUE,0,'E');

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
