#Version 7
#BeginDescription
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 03.03.2009
* version 1.3: Release Version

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
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 04.09.2008
* version 1.0: Release Version

* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 03.03.2008
* version 1.3: Release Version
*/

Unit (1,"mm");
double dEps = U(0.1);

//-------------------------------------------------------------------------------------------------------------------------------------------
//                                                                             Userdefined lists
int arNBmTypeToDelete[] = {
	_kStud,
	_kBlocking
};

int arNHsbIdToDelete[] = {
	114 //stud
};

//-------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                  Properties
PropInt nNrOfBms(0,1,"Number of beams");

PropString sDimStyle(0, _DimStyles, "Text style");

if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	
	return;
}

if( _Element.length()==0 ){reportNotice("\nNO ELEMENT\n");eraseInstance();return;}

Element el = _Element[0];

if( _Map.hasMap("MapElement") ){
	Map mapElement = _Map.getMap("MapElement");
	int nBm = 0;
	while( mapElement.hasEntity("bmNew" + nBm) ){
		Entity ent= mapElement.getEntity("bmNew" + nBm);
		ent.dbErase();
		nBm++;
	}
}

Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

double dBmH = el.dBeamWidth();
double dBmW = el.dBeamHeight();

//Project _Pt0 on front of zone 0
_Pt0 = _Pt0.projectPoint(Plane(el.ptOrg(), vz),0);
Point3d ptInsert = _Pt0 + vy * vy.dotProduct(el.ptOrg() - _Pt0);

Map mapThisPointLoad = _Map;

//-------------------------------------------------------------------------------------------------------------------------------------------
//                                                                      Find top and bottom beam

Beam arBm[] = el.beam();

int arNBmTypeTop[] = {
	_kSFTopPlate,
	_kTopPlate
};
int arNBmTypeBottom[] = {
	_kSFBottomPlate
};

Beam arBmTop[0];
Beam arBmBottom[0];
for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	if( arNBmTypeTop.find(bm.type()) != -1 ){
		arBmTop.append(bm);
	}
	else if( arNBmTypeBottom.find(bm.type()) != -1 ){
		arBmBottom.append(bm);
	}
}
//Check if there are beams to stretch to.
if(arBmTop.length() == 0 || arBmBottom.length() == 0)return;

//Beam to stretch to on top.
Beam bmTop;
double dMin;
int bMinSet = FALSE;
for(int i=0;i<arBmTop.length();i++){
	Beam bm = arBmTop[i];

	Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
	Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	double dBmMin = vx.dotProduct(ptBmMin - ptInsert);
	double dBmMax = vx.dotProduct(ptBmMax - ptInsert);
	if( (dBmMin * dBmMax) > 0 ) continue;
		
	Line ln(bm.ptCen(), bm.vecX());
	Point3d ptIntersect = ln.intersect(Plane(ptInsert, vx),0);
	double dDist = vy.dotProduct(ptIntersect - ptInsert);
	
	if( !bMinSet ){
		dMin = dDist;
		bmTop = bm;
		bMinSet = TRUE;
	}
	else{
		if( (dMin - dDist) > dEps ){
			dMin = dDist;
			bmTop = bm;
		}
	}
}

//Beam to stretch to on bottom
Beam bmBottom;
double dMax;
int bMaxSet = FALSE;
for(int i=0;i<arBmBottom.length();i++){
	Beam bm = arBmBottom[i];

	Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
	Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	double dBmMin = vx.dotProduct(ptBmMin - ptInsert);
	double dBmMax = vx.dotProduct(ptBmMax - ptInsert);
	if( (dBmMin * dBmMax) > 0 ) continue;

	Line ln(bm.ptCen(), bm.vecX());
	Point3d ptIntersect = ln.intersect(Plane(ptInsert, vx),0);
	double dDist = vy.dotProduct(ptIntersect - ptInsert);

	if( !bMaxSet ){
		dMax = dDist;
		bmBottom = bm;
		bMaxSet = TRUE;
	}
	else{
		if( (dDist - dMax) > dEps ){
			dMax = dDist;
			bmBottom = bm;
		}
	}
}

String sGrade;
String sMat;

for (int i=0; i<arBm.length(); i++)
{
	if (arBm[i].hsbId()=="114")
	{
		sGrade=arBm[i].grade();
		sMat=arBm[i].material();
		break;
	}
}



//Check if there is a valid top and bottom beam
if( !bmTop.bIsValid() || !bmBottom.bIsValid() ) return;

Map mapElement;
Body bdPL;
for(int j=0;j<nNrOfBms;j++){
	if( mapThisPointLoad.hasPoint3d("ptBm" + j) ){
		Point3d ptBm = mapThisPointLoad.getPoint3d("ptBm" + j);
		if( j==0 ){
			_Pt0 = ptBm;
		}
		Beam bmNew;
		bmNew.dbCreate(ptBm, vy, vx, vz, U(100), dBmW, dBmH, 0, 1, 0);
		bmNew.stretchDynamicTo(bmTop);
		bmNew.stretchDynamicTo(bmBottom);
		bdPL.addPart(bmNew.realBody());
		mapElement.setEntity("bmNew" + j, bmNew);
		bmNew.setModule("test");
		bmNew.setHsbId(138);
		
		bmNew.setGrade(sGrade);
		bmNew.setMaterial(sMat);
		bmNew.setSubLabel2("Manufactured Element");
		bmNew.setColor(53);
		
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
	}
	else{
		return;
	}
}

_Map.setMap("MapElement",mapElement);

Beam arBmThisEl[] = el.beam();
for(int j=0;j<arBmThisEl.length();j++){
	Beam bm = arBmThisEl[j];
	if( arNBmTypeToDelete.find(bm.type()) == -1 )continue;
	if( arNHsbIdToDelete.find(bm.hsbId().atoi()) == -1 )continue;
	
	if( bdPL.hasIntersection(bm.realBody()) ){
		bm.dbErase();
	}
}



Display dp(3);
dp.dimStyle(sDimStyle);
PLine plDisplay(vy);
Point3d ptDraw=_Pt0;
ptDraw = ptDraw.projectPoint(Plane(el.ptOrg(), vy),0);
Point3d ptDisplay=ptDraw-vz*(dBmH*0.5)+vx*((dBmW)*nNrOfBms)*0.5;
plDisplay.addVertex(ptDraw-vz*(dBmH*0.5));
plDisplay.addVertex(ptDraw-vz*(dBmH*0.5)+vx*(dBmW)*nNrOfBms);
plDisplay.addVertex(ptDraw+vz*(dBmH*0.5)+vx*(dBmW)*nNrOfBms);
plDisplay.addVertex(ptDraw+vz*(dBmH*0.5));
plDisplay.close();

PLine plDisplay2(vy);
plDisplay2.addVertex(ptDraw-vz*(dBmH*0.5));
plDisplay2.addVertex(ptDraw+vz*(dBmH*0.5)+vx*(dBmW)*nNrOfBms);

PLine plDisplay3(vy);
plDisplay3.addVertex(ptDraw+vz*(dBmH*0.5));
plDisplay3.addVertex(ptDraw-vz*(dBmH*0.5)+vx*(dBmW)*nNrOfBms);
//plDisplay.addVertex(_Pt0+vx*(dBmW)*nNrOfBms);


Point3d ptText=ptDisplay;
double dHText=dp.textHeightForStyle("PointLoad", sDimStyle);
ptText=ptText+vz*dHText*1.5;
dp.draw("PL "+nNrOfBms, ptText, vx, vz, 0, 1.2, _kDevice);

dp.draw(plDisplay);
dp.draw(plDisplay2);
dp.draw(plDisplay3);

Map mpPL;
mpPL.setPLine("plPointLoad", plDisplay);
_Map.setMap("mpPL", mpPL);



#End
#BeginThumbnail









#End
