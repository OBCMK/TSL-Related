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
double dEps = Unit(0.01,"mm");

String sBmCode = "ST";

PropInt nNumberOfStuds(0, 2, T("|Number of studs|"));
PropInt nColorStuds(1, 2, T("|Color of studs|"));

if( _bOnInsert ){
	_Element.append(getElement(T("|Select an element|")));
	_Pt0 = getPoint(T("|Select an insertion point|"));
	showDialogOnce("|_Default|");
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

setMarbleDiameter(U(5));

Element el = _Element[0];
CoordSys csEl = el.coordSys();

//Project _Pt0 on front of element
_Pt0 += csEl.vecZ() * csEl.vecZ().dotProduct(el.ptOrg() - _Pt0) + csEl.vecY() * csEl.vecY().dotProduct(el.ptOrg() - _Pt0);

//Remove previously created beams
int nIndex=0;
while( _Map.hasEntity("bmStud"+nIndex) ){
	Entity ent = _Map.getEntity("bmStud"+nIndex);
	ent.dbErase();
	nIndex++;
}
_Map = Map();

if( _bOnElementConstructed ){
	eraseInstance();
}

//Create beams
Beam arBmNew[0];
int arBMinSet[0];
int arBMaxSet[0];
double arDDistMin[0];
double arDDistMax[0];
Beam arBmMin[0];
Beam arBmMax[0];

String sModuleName;
for( int i=0;i<nNumberOfStuds;i++){
	Point3d ptBm = _Pt0 + csEl.vecY() * U(200) + csEl.vecX() * (-nNumberOfStuds/2 + i) * el.dBeamHeight();
	Beam bmStud;
	bmStud.dbCreate(ptBm, csEl.vecY(), csEl.vecX(), -csEl.vecZ(), U(100), el.dBeamHeight(), el.dBeamWidth(), 1, 1, 1);
	bmStud.setColor(nColorStuds);
	if( i>0 ){
		bmStud.setBeamCode(sBmCode);
	}
	_Map.setEntity("bmStud"+i, bmStud);
	bmStud.assignToElementGroup(el, TRUE, 0, 'Z' );
	if( i==0 ){
		sModuleName = bmStud.handle();
	}
	bmStud.setModule(sModuleName);
	
	//fill arrays
	arBmNew.append(bmStud);
	arBMinSet.append(FALSE);
	arBMaxSet.append(FALSE);
	arDDistMin.append(double());
	arDDistMax.append(double());
	arBmMin.append(Beam());
	arBmMax.append(Beam());
}
//Stretch beams
Beam arBm[] = el.beam();
for( int i=0;i<arBmNew.length();i++ ){
	Beam bmNew = arBmNew[i];
	Line lnBmNewX(bmNew.ptCen(), bmNew.vecX());
	
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		Body bdBm = bm.realBody();
		
		if( bm.vecX().isParallelTo(csEl.vecY()) )continue;
		Point3d ptBmMin = bdBm.ptCen() - bm.vecX() * .5 * bdBm.lengthInDirection(bm.vecX());
		Point3d ptBmMax = bdBm.ptCen() + bm.vecX() * .5 * bdBm.lengthInDirection(bm.vecX());
		
		Point3d ptIntersect = lnBmNewX.intersect(Plane(bm.ptCen(), csEl.vecZ().crossProduct(bm.vecX())),0);
		if( (csEl.vecX().dotProduct(ptIntersect - ptBmMin) * csEl.vecX().dotProduct(ptIntersect - ptBmMax)) > 0 )continue;
		
		double dDist = csEl.vecY().dotProduct(ptIntersect - bmNew.ptCen());
		if( dDist <= 0 ){
			if( !arBMinSet[i] ){
				arBMinSet[i] = TRUE;
				arDDistMin[i] = dDist;
				arBmMin[i] = bm;
			}
			else{
				if( (dDist-arDDistMin[i]) > dEps ){
					arDDistMin[i] = dDist;
					arBmMin[i] = bm;
				}
			}
		}
		else{
			if( !arBMaxSet[i] ){
				arBMaxSet[i] = TRUE;
				arDDistMax[i] = dDist;
				arBmMax[i] = bm;
			}
			else{
				if( (arDDistMax[i] - dDist) > dEps ){
					arDDistMax[i] = dDist;
					arBmMax[i] = bm;
				}
			}
		}			
	}
	
	bmNew.stretchDynamicTo(arBmMin[i]);
	bmNew.stretchDynamicTo(arBmMax[i]);	
}






#End
#BeginThumbnail





#End
