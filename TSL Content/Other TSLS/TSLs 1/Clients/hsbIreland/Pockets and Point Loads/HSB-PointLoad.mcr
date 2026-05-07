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
Unit (1,"mm");
double dEps = U(0.1);

//-------------------------------------------------------------------------------------------------------------------------------------------
//                                                                             Userdefined lists
int arNBmTypeToDelete[] = {
	_kStud,
	_kBlocking
};
int arNBmTypeToSplit[] = {
	_kSFBlocking
};
int arNHsbIdToDelete[] = {
	114 //stud
};

//-------------------------------------------------------------------------------------------------------------------------------------------
//                                                                                  Properties
PropInt nNrOfBms(0,1,"Number of beams");

if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	
	return;
}

if( _Element.length()==0 ){reportNotice("\n\nNO ELEMENT\n");eraseInstance();return;}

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
		bmNew.setColor(2);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
	}
	else{
		return;
	}
}

_Map.setMap("MapElement",mapElement);

Line lnX(el.ptOrg(), el.vecX());
Point3d arPtPLLeftToRight[] = lnX.orderPoints(bdPL.allVertices());
if( arPtPLLeftToRight.length() < 2 ){
	reportWarning(T("Not enougd points found to split beams"));
	return;
}
Point3d ptPLLeft = arPtPLLeftToRight[0];
Point3d ptPLRight = arPtPLLeftToRight[arPtPLLeftToRight.length() - 1];

Beam arBmThisEl[] = el.beam();
for(int j=0;j<arBmThisEl.length();j++){
	Beam bm = arBmThisEl[j];
	if( arNBmTypeToDelete.find(bm.type()) != -1 || arNHsbIdToDelete.find(bm.hsbId().atoi()) != -1){
		if( bdPL.hasIntersection(bm.realBody()) ){
			bm.dbErase();
		}
	}
	else if( arNBmTypeToSplit.find(bm.type()) != -1 ){
		if( bdPL.hasIntersection(bm.realBody()) ){
			if( bm.vecX().dotProduct(el.vecX()) < 0 ){
				bm.dbSplit(ptPLLeft, ptPLRight);
			}
			else{
				bm.dbSplit(ptPLRight, ptPLLeft);
			}
		}
	}
}







#End
#BeginThumbnail






#End
