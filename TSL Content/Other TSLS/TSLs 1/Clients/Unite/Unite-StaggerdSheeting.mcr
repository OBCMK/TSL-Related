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

PropDouble dTZn1(0, U(19), T("Thickness zone 1"));
PropDouble dWZn1(1,U(600), T("Width zone 1"));
PropDouble dLZn1(2, U(2400), T("Length zone 1"));
PropString sMaterialZn1(0, "KNAUF PLANK", T("Material zone 2"));

PropDouble dTZn2(3, U(22), T("Thickness zone 2"));
PropDouble dWZn2(4,U(600), T("Width zone 2"));
PropDouble dLZn2(5, U(2400), T("Length zone 2"));
PropString sMaterialZn2(1, "SONAE T & G CHIPBOARD", T("Material zone 2"));

PropDouble dTZn6(6, U(22), T("Thickness zone 6"));
PropDouble dWZn6(7,U(600), T("Width zone 6"));
PropDouble dLZn6(8, U(2400), T("Length zone 6"));
PropString sMaterialZn6(2, "SONAE T & G CHIPBOARD", T("Material zone 6"));

if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	while( ((ERoofPlane)_Element[0]).bIsValid() ){
		_Element.setLength(0);
		_Element.append(getElement(T("Select an element not a roofplane")));
	}
	
	_Pt0 = getPoint(T("Select start point of distribution"));
	
	showDialogOnce();
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
Element el = _Element[0];
Beam arBm[] = el.beam();
Beam arBmVertSort[] = el.vecX().filterBeamsPerpendicularSort(arBm);

Plane pnEl( el.ptOrg() + el.vecZ() * dTZn1, el.vecZ() );
_Pt0 = _Pt0.projectPoint(pnEl, 0);
double dMinVert;
int bMinVertSet = FALSE;
for(int i=0;i<arBmVertSort.length();i++){
	Beam bm = arBmVertSort[i];
	
	double dDist = el.vecX().dotProduct(bm.ptCen() - _Pt0);
	if( !bMinVertSet ){
		bMinVertSet = TRUE;
		dMinVert = dDist;
	}
	else{
		if( abs(dDist) < abs(dMinVert) ){
			dMinVert = dDist;
		}
	}
}
_Pt0 = _Pt0 + el.vecX() * dMinVert;

//----------------------------------------------------------------------------ZONE 2------------------------------------------------------------------------------------
Beam arBmZn2And6[0];

PlaneProfile ppZn2 = el.profNetto(2);
PLine arPlZn2[] = ppZn2.allRings();
int arBRingZn2IsOpening[] = ppZn2.ringIsOpening();

Sheet arSh[] = el.sheet();
for( int i=0; i<arSh.length(); i++ ){
	Sheet sh = arSh[i];
	if( sh.myZoneIndex() == 2 ){
		sh.dbErase();
	}
}

PLine plZn2(el.vecZ());
int bPlZn2Set = FALSE;
for(int i=0;i<arPlZn2.length();i++){
	if( !arBRingZn2IsOpening[i] ){
		bPlZn2Set = TRUE;
		plZn2 = arPlZn2[i];
	}
}

if( bPlZn2Set ){
	
Point3d arPtPlZn2[] = plZn2.vertexPoints(FALSE);
PLine plLZn2(el.vecZ());
PLine plRZn2(el.vecZ());
PLine plTZn2(el.vecZ());
PLine plBZn2(el.vecZ());
for(int i=0;i<(arPtPlZn2.length() - 1);i++){
	Point3d ptThis = arPtPlZn2[i];
	Point3d ptNext = arPtPlZn2[i+1];
	
	Vector3d vxPl(ptThis - ptNext);
	vxPl.normalize();
	Vector3d vyPl = el.vecZ().crossProduct(vxPl);
	
	if( abs(el.vecX().dotProduct(vyPl)) < dEps ){
		if( el.vecY().dotProduct(vyPl) > 0 ){
			//Top
			plTZn2.addVertex(ptThis);
			plTZn2.addVertex(ptNext);
		}
		else{
			//Bottom
			plBZn2.addVertex(ptThis);
			plBZn2.addVertex(ptNext);
		}
	}
	else{
		if( el.vecX().dotProduct(vyPl) > 0 ){
			//Right
			plRZn2.addVertex(ptThis);
			plRZn2.addVertex(ptNext);
		}
		else{
			//Left
			plLZn2.addVertex(ptThis);
			plLZn2.addVertex(ptNext);
		}
	}
}
plLZn2.vis(5);
plRZn2.vis(6);
plTZn2.vis(7);
plBZn2.vis(8);

double dPlR = el.vecX().dotProduct(_Pt0 - plRZn2.closestPointTo(_Pt0));
double dPlL = el.vecX().dotProduct(_Pt0 - plLZn2.closestPointTo(_Pt0));
if( dPlR > 0 ){
	_Pt0 = _Pt0 - el.vecX() * dPlR;
}
else if( dPlL < 0 ){
	_Pt0 = _Pt0 - el.vecX() * dPlL;
}
double dPlT = el.vecY().dotProduct(_Pt0 - plTZn2.closestPointTo(_Pt0));
double dPlB = el.vecY().dotProduct(_Pt0 - plBZn2.closestPointTo(_Pt0));
if( dPlT > 0 ){
	_Pt0 = _Pt0 - el.vecY() * dPlT;
}
else if( dPlB < 0 ){
	_Pt0 = _Pt0 - el.vecY() * dPlB;
}
_Pt0.vis(100);
Point3d ptElCenter;
for( int i=0; i<(arPtPlZn2.length()-1);i++ ){
	ptElCenter = ptElCenter + arPtPlZn2[i];
}
ptElCenter = ptElCenter/(arPtPlZn2.length()-1);
ptElCenter.vis(30);
Point3d ptStartOfDistribution=_Pt0;
if( el.vecY().dotProduct(ptElCenter - _Pt0) > 0 ){
	ptStartOfDistribution = ptStartOfDistribution - el.vecY() * dWZn2;
}

for( int i=0;i<arBmVertSort.length();i++ ){
	Beam bm = arBmVertSort[i];
	double dDist=el.vecX().dotProduct( bm.ptCen() - ptStartOfDistribution );

	if( abs(dDist) < dEps || dDist > 0 ){
		ptStartOfDistribution = ptStartOfDistribution + el.vecX() * dDist;
		break;
	}
}

ptStartOfDistribution.vis(130);

Point3d ptStZn2 = ptStartOfDistribution;
int bFirstSheetZn2 = TRUE;
int bLeftFoundZn2 = FALSE;
int bBottomFoundZn2 = FALSE;
double dDeltaLeftZn2;
double dDeltaBottomZn2;
while( !bLeftFoundZn2 ){
	if( !bFirstSheetZn2){
		ptStZn2 = ptStZn2 - el.vecX() * dLZn2;
	}
	ptStZn2.vis(1);
	
	double dDistPLineX=el.vecX().dotProduct( plLZn2.closestPointTo(ptStZn2) - ptStZn2 );
	if( dDistPLineX > dEps ){
		ptStZn2 = ptStZn2 + el.vecX() * dDistPLineX;
		dDeltaLeftZn2 = dDistPLineX;
		bLeftFoundZn2 = TRUE;
		break;
	}
	double dDistPLineYBottom=el.vecY().dotProduct( plBZn2.closestPointTo(ptStZn2) - ptStZn2 );
	if( dDistPLineYBottom > dEps ){
		ptStZn2 = ptStZn2 + el.vecY() * dDistPLineYBottom;
		dDeltaBottomZn2 = dDistPLineYBottom;
		bBottomFoundZn2 = TRUE;
	}
	for( int i=0;i<arBmVertSort.length();i++ ){
		Beam bm = arBmVertSort[i];
		double dDist=el.vecX().dotProduct( bm.ptCen() - ptStZn2 );

		if( abs(dDist) < dEps || dDist > 0 ){
			ptStZn2 = ptStZn2 + el.vecX() * dDist;
			break;
		}
	}
	bFirstSheetZn2 = FALSE;
}
ptStZn2.vis(2);

bFirstSheetZn2 = TRUE;
int nStartHalfShZn2 = 1;
while( !bBottomFoundZn2 ){
	if( !bFirstSheetZn2 ){
		ptStZn2 = ptStZn2 - el.vecY() * dWZn2;
		nStartHalfShZn2 = -nStartHalfShZn2;
	}
	ptStZn2.vis(4);
	
	double dDistPLineY=el.vecY().dotProduct( plBZn2.closestPointTo(ptStZn2) - ptStZn2 );	
	if( dDistPLineY > dEps ){
		ptStZn2 = ptStZn2 + el.vecY() * dDistPLineY;
		dDeltaBottomZn2 = dDistPLineY;
		bBottomFoundZn2 = TRUE;
	}
	bFirstSheetZn2 = FALSE;
}
ptStZn2.vis(3);
Point3d ptShZn2 = ptStZn2;

int nNrOfRowsZn2;
int bTopFoundZn2 = FALSE;
double dDeltaTopZn2;
while( !bTopFoundZn2 ){
	if( nNrOfRowsZn2 == 0 ){
		//Do nothing; leave ptShZn2 unchanged.
	}
	else if( nNrOfRowsZn2 == 1 ){
		ptShZn2 = ptShZn2 + el.vecY() * (dWZn2 - dDeltaBottomZn2);
	}
	else{
		ptShZn2 = ptShZn2 + el.vecY() * dWZn2;
	}
	ptShZn2.vis(5);
		
	double dDistPLineY=el.vecY().dotProduct( ptShZn2 - plTZn2.closestPointTo(ptShZn2) );	
	if( dDistPLineY > dEps ){
		ptShZn2 = ptShZn2 - el.vecY() * dDistPLineY;
		dDeltaTopZn2 = dDistPLineY;
		bTopFoundZn2 = TRUE;
	}
	nNrOfRowsZn2++;
}
ptShZn2.vis(3);
ptShZn2 = ptStZn2;

for( int i=0;i<(nNrOfRowsZn2 - 1);i++ ){
	double dRowH = dWZn2;
	if( i == 0 ){
		dRowH = dRowH - dDeltaBottomZn2;
	}
	if( i == (nNrOfRowsZn2 - 2) ){
		dRowH = dRowH - dDeltaTopZn2;
	}
	if( dRowH < dEps ){
		ptShZn2 = ptShZn2 + el.vecY() * dRowH + el.vecX() * el.vecX().dotProduct(ptStZn2 - ptShZn2);
		nStartHalfShZn2 = -nStartHalfShZn2;
		continue;
	}
	
	int bFirstColumn = TRUE;
	int bRightFound = FALSE;
	double dDeltaRight;
	while( !bRightFound ){
		Point3d ptShStart = ptShZn2;
		Point3d ptShEnd = ptShStart + el.vecX() * dLZn2;
		if( bFirstColumn ){
			ptShEnd = ptShEnd - el.vecX() * dDeltaLeftZn2;
			if( nStartHalfShZn2 == -1){
				ptShEnd = ptShEnd - el.vecX() * 0.5 * dLZn2;
			}
			if( el.vecX().dotProduct(ptShEnd - ptShStart) < 0 ){
				ptShEnd = ptShStart + el.vecX() * dLZn2;
			}
		}
		
		double dDistPLineX=el.vecX().dotProduct( ptShEnd - plRZn2.closestPointTo(ptShEnd) );
		if( dDistPLineX > dEps ){
			ptShEnd = ptShEnd - el.vecX() * dDistPLineX;
			dDeltaRight = dDistPLineX;
			bRightFound = TRUE;
			Body bdSh(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn2, 1, 1, 1);
			bdSh.vis(6);
			Sheet sh;
			sh.dbCreate(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn2, 1, 1, 1);
			sh.setColor(6);
			sh.setMaterial(sMaterialZn2);
			sh.assignToElementGroup(el, TRUE, 2, 'Z');
			break;
		}
		for( int i=(arBmVertSort.length()-1);i>-1;i-- ){
			Beam bm = arBmVertSort[i];
			double dDist=el.vecX().dotProduct( bm.ptCen() - ptShEnd );

			if( abs(dDist) < dEps || dDist < 0 ){
				ptShEnd = ptShEnd + el.vecX() * dDist;
				arBmZn2And6.append(bm);
				break;
			}
		}
		Body bdSh(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn2, 1, 1, 1);
		bdSh.vis(6);
		Sheet sh;
		sh.dbCreate(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn2, 1, 1, 1);
		sh.setColor(6);
		sh.setMaterial(sMaterialZn2);
		sh.assignToElementGroup(el, TRUE, 2, 'Z');
		ptShZn2 = ptShEnd;
		
		bFirstColumn = FALSE;
	}
	ptShZn2 = ptShZn2 + el.vecY() * dRowH + el.vecX() * el.vecX().dotProduct(ptStZn2 - ptShZn2);
	nStartHalfShZn2 = -nStartHalfShZn2;
}
}

//----------------------------------------------------------------------------ZONE 6------------------------------------------------------------------------------------

pnEl = Plane( el.ptOrg() - el.vecZ() * (dTZn6 + el.zone(0).dH()), el.vecZ() );
_Pt0 = _Pt0.projectPoint(pnEl, 0);

PlaneProfile ppZn6 = el.profNetto(-1);
PLine arPlZn6[] = ppZn6.allRings();
int arBRingZn6IsOpening[] = ppZn6.ringIsOpening();

for( int i=0; i<arSh.length(); i++ ){
	Sheet sh = arSh[i];
	if( sh.myZoneIndex() == -1 ){
		sh.dbErase();
	}
}

PLine plZn6(el.vecZ());
int bPlZn6Set = FALSE;
for(int i=0;i<arPlZn6.length();i++){
	if( !arBRingZn6IsOpening[i] ){
		bPlZn6Set = TRUE;
		plZn6 = arPlZn6[i];
	}
}

if( bPlZn6Set ){
	
Point3d arPtPlZn6[] = plZn6.vertexPoints(FALSE);
PLine plLZn6(el.vecZ());
PLine plRZn6(el.vecZ());
PLine plTZn6(el.vecZ());
PLine plBZn6(el.vecZ());
for(int i=0;i<(arPtPlZn6.length() - 1);i++){
	Point3d ptThis = arPtPlZn6[i];
	Point3d ptNext = arPtPlZn6[i+1];
	
	Vector3d vxPl(ptThis - ptNext);
	vxPl.normalize();
	Vector3d vyPl = el.vecZ().crossProduct(vxPl);
	
	if( abs(el.vecX().dotProduct(vyPl)) < dEps ){
		if( el.vecY().dotProduct(vyPl) > 0 ){
			//Top
			plTZn6.addVertex(ptThis);
			plTZn6.addVertex(ptNext);
		}
		else{
			//Bottom
			plBZn6.addVertex(ptThis);
			plBZn6.addVertex(ptNext);
		}
	}
	else{
		if( el.vecX().dotProduct(vyPl) > 0 ){
			//Right
			plRZn6.addVertex(ptThis);
			plRZn6.addVertex(ptNext);
		}
		else{
			//Left
			plLZn6.addVertex(ptThis);
			plLZn6.addVertex(ptNext);
		}
	}
}
plLZn6.vis(5);
plRZn6.vis(6);
plTZn6.vis(7);
plBZn6.vis(8);

double dPlR = el.vecX().dotProduct(_Pt0 - plRZn6.closestPointTo(_Pt0));
double dPlL = el.vecX().dotProduct(_Pt0 - plLZn6.closestPointTo(_Pt0));
if( dPlR > 0 ){
	_Pt0 = _Pt0 - el.vecX() * dPlR;
}
else if( dPlL < 0 ){
	_Pt0 = _Pt0 - el.vecX() * dPlL;
}
double dPlT = el.vecY().dotProduct(_Pt0 - plTZn6.closestPointTo(_Pt0));
double dPlB = el.vecY().dotProduct(_Pt0 - plBZn6.closestPointTo(_Pt0));
if( dPlT > 0 ){
	_Pt0 = _Pt0 - el.vecY() * dPlT;
}
else if( dPlB < 0 ){
	_Pt0 = _Pt0 - el.vecY() * dPlB;
}
_Pt0.vis(100);
Point3d ptElCenter;
for( int i=0; i<(arPtPlZn6.length()-1);i++ ){
	ptElCenter = ptElCenter + arPtPlZn6[i];
}
ptElCenter = ptElCenter/(arPtPlZn6.length()-1);
ptElCenter.vis(30);
Point3d ptStartOfDistribution=_Pt0;
if( el.vecY().dotProduct(ptElCenter - _Pt0) > 0 ){
	ptStartOfDistribution = ptStartOfDistribution - el.vecY() * dWZn6;
}

for( int i=0;i<arBmVertSort.length();i++ ){
	Beam bm = arBmVertSort[i];
	double dDist=el.vecX().dotProduct( bm.ptCen() - ptStartOfDistribution );

	if( abs(dDist) < dEps || dDist > 0 ){
		ptStartOfDistribution = ptStartOfDistribution + el.vecX() * dDist;
		break;
	}
}

ptStartOfDistribution.vis(130);

Point3d ptStZn6 = ptStartOfDistribution;
int bFirstSheetZn6 = TRUE;
int bLeftFoundZn6 = FALSE;
int bBottomFoundZn6 = FALSE;
double dDeltaLeftZn6;
double dDeltaBottomZn6;
while( !bLeftFoundZn6 ){
	if( !bFirstSheetZn6){
		ptStZn6 = ptStZn6 - el.vecX() * dLZn6;
	}
	ptStZn6.vis(1);
	
	double dDistPLineX=el.vecX().dotProduct( plLZn6.closestPointTo(ptStZn6) - ptStZn6 );
	if( dDistPLineX > dEps ){
		ptStZn6 = ptStZn6 + el.vecX() * dDistPLineX;
		dDeltaLeftZn6 = dDistPLineX;
		bLeftFoundZn6 = TRUE;
		break;
	}
	double dDistPLineYBottom=el.vecY().dotProduct( plBZn6.closestPointTo(ptStZn6) - ptStZn6 );
	if( dDistPLineYBottom > dEps ){
		ptStZn6 = ptStZn6 + el.vecY() * dDistPLineYBottom;
		dDeltaBottomZn6 = dDistPLineYBottom;
		bBottomFoundZn6 = TRUE;
	}
	for( int i=0;i<arBmVertSort.length();i++ ){
		Beam bm = arBmVertSort[i];
		double dDist=el.vecX().dotProduct( bm.ptCen() - ptStZn6 );

		if( abs(dDist) < dEps || dDist > 0 ){
			ptStZn6 = ptStZn6 + el.vecX() * dDist;
			break;
		}
	}
	bFirstSheetZn6 = FALSE;
}
ptStZn6.vis(2);

bFirstSheetZn6 = TRUE;
int nStartHalfShZn6 = 1;
while( !bBottomFoundZn6 ){
	if( !bFirstSheetZn6 ){
		ptStZn6 = ptStZn6 - el.vecY() * dWZn6;
		nStartHalfShZn6 = -nStartHalfShZn6;
	}
	ptStZn6.vis(4);
	
	double dDistPLineY=el.vecY().dotProduct( plBZn6.closestPointTo(ptStZn6) - ptStZn6 );	
	if( dDistPLineY > dEps ){
		ptStZn6 = ptStZn6 + el.vecY() * dDistPLineY;
		dDeltaBottomZn6 = dDistPLineY;
		bBottomFoundZn6 = TRUE;
	}
	bFirstSheetZn6 = FALSE;
}
ptStZn6.vis(3);
Point3d ptShZn6 = ptStZn6;

int nNrOfRowsZn6;
int bTopFoundZn6 = FALSE;
double dDeltaTopZn6;
while( !bTopFoundZn6 ){
	if( nNrOfRowsZn6 == 0 ){
		//Do nothing; leave ptShZn6 unchanged.
	}
	else if( nNrOfRowsZn6 == 1 ){
		ptShZn6 = ptShZn6 + el.vecY() * (dWZn6 - dDeltaBottomZn6);
	}
	else{
		ptShZn6 = ptShZn6 + el.vecY() * dWZn6;
	}
	ptShZn6.vis(5);
		
	double dDistPLineY=el.vecY().dotProduct( ptShZn6 - plTZn6.closestPointTo(ptShZn6) );	
	if( dDistPLineY > dEps ){
		ptShZn6 = ptShZn6 - el.vecY() * dDistPLineY;
		dDeltaTopZn6 = dDistPLineY;
		bTopFoundZn6 = TRUE;
	}
	nNrOfRowsZn6++;
}
ptShZn6.vis(3);
ptShZn6 = ptStZn6;

for( int i=0;i<(nNrOfRowsZn6 - 1);i++ ){
	double dRowH = dWZn6;
	if( i == 0 ){
		dRowH = dRowH - dDeltaBottomZn6;
	}
	if( i == (nNrOfRowsZn6 - 2) ){
		dRowH = dRowH - dDeltaTopZn6;
	}
	if( dRowH < dEps ){
		ptShZn6 = ptShZn6 + el.vecY() * dRowH + el.vecX() * el.vecX().dotProduct(ptStZn6 - ptShZn6);
		nStartHalfShZn6 = -nStartHalfShZn6;
		continue;
	}
	
	int bFirstColumn = TRUE;
	int bRightFound = FALSE;
	double dDeltaRight;
	while( !bRightFound ){
		Point3d ptShStart = ptShZn6;
		Point3d ptShEnd = ptShStart + el.vecX() * dLZn6;
		if( bFirstColumn ){
			ptShEnd = ptShEnd - el.vecX() * dDeltaLeftZn6;
			if( nStartHalfShZn6 == -1){
				ptShEnd = ptShEnd - el.vecX() * 0.5 * dLZn6;
			}
			if( el.vecX().dotProduct(ptShEnd - ptShStart) < 0 ){
				ptShEnd = ptShStart + el.vecX() * dLZn6;
			}
		}
		
		double dDistPLineX=el.vecX().dotProduct( ptShEnd - plRZn6.closestPointTo(ptShEnd) );
		if( dDistPLineX > dEps ){
			ptShEnd = ptShEnd - el.vecX() * dDistPLineX;
			dDeltaRight = dDistPLineX;
			bRightFound = TRUE;
			Body bdSh(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn6, 1, 1, 1);
			bdSh.vis(6);
			Sheet sh;
			sh.dbCreate(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn6, 1, 1, 1);
			sh.setColor(6);
			sh.setMaterial(sMaterialZn6);
			sh.assignToElementGroup(el, TRUE, -1, 'Z');
			break;
		}
		for( int i=(arBmVertSort.length()-1);i>-1;i-- ){
			Beam bm = arBmVertSort[i];
			double dDist=el.vecX().dotProduct( bm.ptCen() - ptShEnd );

			if( abs(dDist) < dEps || dDist < 0 ){
				ptShEnd = ptShEnd + el.vecX() * dDist;
				arBmZn2And6.append(bm);
				break;
			}
		}
		Body bdSh(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn6, 1, 1, 1);
		bdSh.vis(6);
		Sheet sh;
		sh.dbCreate(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn6, 1, 1, 1);
		sh.setColor(6);
		sh.setMaterial(sMaterialZn6);
		sh.assignToElementGroup(el, TRUE, -1, 'Z');
		ptShZn6 = ptShEnd;
		
		bFirstColumn = FALSE;
	}
	ptShZn6 = ptShZn6 + el.vecY() * dRowH + el.vecX() * el.vecX().dotProduct(ptStZn6 - ptShZn6);
	nStartHalfShZn6 = -nStartHalfShZn6;
}
}

//----------------------------------------------------------------------------ZONE 1------------------------------------------------------------------------------------

pnEl = Plane( el.ptOrg() + el.vecZ() * dTZn1, el.vecZ() );
_Pt0 = _Pt0.projectPoint(pnEl, 0);

PlaneProfile ppZn1 = el.profNetto(1);
PLine arPlZn1[] = ppZn1.allRings();
int arBRingIsOpeningZn1[] = ppZn1.ringIsOpening();

for( int i=0; i<arSh.length(); i++ ){
	Sheet sh = arSh[i];
	if( sh.myZoneIndex() == 1 ){
		sh.dbErase();
	}
}

PLine plZn1(el.vecZ());
int bPlZn1Set = FALSE;
for(int i=0;i<arPlZn1.length();i++){
	if( !arBRingIsOpeningZn1[i] ){
		bPlZn1Set = TRUE;
		plZn1 = arPlZn1[i];
	}
}

if( !bPlZn1Set ){
	return;
}

Point3d arPtPlZn1[] = plZn1.vertexPoints(FALSE);
PLine plLZn1(el.vecZ());
PLine plRZn1(el.vecZ());
PLine plTZn1(el.vecZ());
PLine plBZn1(el.vecZ());
for(int i=0;i<(arPtPlZn1.length() - 1);i++){
	Point3d ptThis = arPtPlZn1[i];
	Point3d ptNext = arPtPlZn1[i+1];
	
	Vector3d vxPl(ptThis - ptNext);
	vxPl.normalize();
	Vector3d vyPl = el.vecZ().crossProduct(vxPl);
	
	if( abs(el.vecX().dotProduct(vyPl)) < dEps ){
		if( el.vecY().dotProduct(vyPl) > 0 ){
			//Top
			plTZn1.addVertex(ptThis);
			plTZn1.addVertex(ptNext);
		}
		else{
			//Bottom
			plBZn1.addVertex(ptThis);
			plBZn1.addVertex(ptNext);
		}
	}
	else{
		if( el.vecX().dotProduct(vyPl) > 0 ){
			//Right
			plRZn1.addVertex(ptThis);
			plRZn1.addVertex(ptNext);
		}
		else{
			//Left
			plLZn1.addVertex(ptThis);
			plLZn1.addVertex(ptNext);
		}
	}
}
plLZn1.vis(1);
plRZn1.vis(2);
plTZn1.vis(3);
plBZn1.vis(4);
Point3d ptStZn1 = _Pt0 - el.vecY() * 0.5 * dWZn1 - el.vecX() * 0.5 * dLZn1;
int bFirstSheetZn1 = TRUE;
int bLeftFoundZn1 = FALSE;
int bBottomFoundZn1 = FALSE;
double dDeltaLeftZn1;
double dDeltaBottomZn1;
while( !bLeftFoundZn1 ){
	if( !bFirstSheetZn1){
		ptStZn1 = ptStZn1 - el.vecX() * dLZn1;
	}
	ptStZn1.vis(1);
	
	double dDistPLineX=el.vecX().dotProduct( plLZn1.closestPointTo(ptStZn1) - ptStZn1 );
	if( dDistPLineX > dEps ){
		ptStZn1 = ptStZn1 + el.vecX() * dDistPLineX;
		dDeltaLeftZn1 = dDistPLineX;
		bLeftFoundZn1 = TRUE;
		break;
	}
	double dDistPLineYBottom=el.vecY().dotProduct( plBZn1.closestPointTo(ptStZn1) - ptStZn1 );
	if( dDistPLineYBottom > dEps ){
		ptStZn1 = ptStZn1 + el.vecY() * dDistPLineYBottom;
		dDeltaBottomZn1 = dDistPLineYBottom;
		bBottomFoundZn1 = TRUE;
	}
	for( int i=0;i<arBmVertSort.length();i++ ){
		Beam bm = arBmVertSort[i];
		double dDist=el.vecX().dotProduct( bm.ptCen() - ptStZn1 );

		if( abs(dDist) < dEps || dDist > 0 ){
			ptStZn1 = ptStZn1 + el.vecX() * dDist;
			break;
		}
	}
	bFirstSheetZn1 = FALSE;
}
ptStZn1.vis(2);

bFirstSheetZn1 = TRUE;
int nStartHalfShZn1 = 1;
while( !bBottomFoundZn1 ){
	if( !bFirstSheetZn1 ){
		ptStZn1 = ptStZn1 - el.vecY() * dWZn1;
		nStartHalfShZn1 = -nStartHalfShZn1;
	}
	ptStZn1.vis(4);
	
	double dDistPLineY=el.vecY().dotProduct( plBZn1.closestPointTo(ptStZn1) - ptStZn1 );	
	if( dDistPLineY > dEps ){
		ptStZn1 = ptStZn1 + el.vecY() * dDistPLineY;
		dDeltaBottomZn1 = dDistPLineY;
		bBottomFoundZn1 = TRUE;
	}
	bFirstSheetZn1 = FALSE;
}
ptStZn1.vis(3);
Point3d ptShZn1 = ptStZn1;

int nNrOfRowsZn1;
int bTopFoundZn1 = FALSE;
double dDeltaTopZn1;
while( !bTopFoundZn1 ){
	if( nNrOfRowsZn1 == 0 ){
		//Do nothing; leave ptShZn1 unchanged.
	}
	else if( nNrOfRowsZn1 == 1 ){
		ptShZn1 = ptShZn1 + el.vecY() * (dWZn1 - dDeltaBottomZn1);
	}
	else{
		ptShZn1 = ptShZn1 + el.vecY() * dWZn1;
	}
	ptShZn1.vis(5);
		
	double dDistPLineY=el.vecY().dotProduct( ptShZn1 - plTZn1.closestPointTo(ptShZn1) );	
	if( dDistPLineY > dEps ){
		ptShZn1 = ptShZn1 - el.vecY() * dDistPLineY;
		dDeltaTopZn1 = dDistPLineY;
		bTopFoundZn1 = TRUE;
	}
	nNrOfRowsZn1++;
}
ptShZn1.vis(3);
ptShZn1 = ptStZn1;

for( int i=0;i<(nNrOfRowsZn1 - 1);i++ ){
	double dRowH = dWZn1;
	if( i == 0 ){
		dRowH = dRowH - dDeltaBottomZn1;
	}
	if( i == (nNrOfRowsZn1 - 2) ){
		dRowH = dRowH - dDeltaTopZn1;
	}
	if( dRowH < dEps ){
		ptShZn1 = ptShZn1 + el.vecY() * dRowH + el.vecX() * el.vecX().dotProduct(ptStZn1 - ptShZn1);
		nStartHalfShZn1 = -nStartHalfShZn1;
		continue;
	}
	
	int bFirstColumn = TRUE;
	int bRightFound = FALSE;
	double dDeltaRight;
	while( !bRightFound ){
		Point3d ptShStart = ptShZn1;
		Point3d ptShEnd = ptShStart + el.vecX() * dLZn1;
		if( bFirstColumn ){
			ptShEnd = ptShEnd - el.vecX() * dDeltaLeftZn1;
			if( nStartHalfShZn1 == -1){
				ptShEnd = ptShEnd - el.vecX() * 0.5 * dLZn1;
			}
			if( el.vecX().dotProduct(ptShEnd - ptShStart) < 0 ){
				ptShEnd = ptShStart + el.vecX() * dLZn1;
			}
		}
						
		double dDistPLineX=el.vecX().dotProduct( ptShEnd - plRZn1.closestPointTo(ptShEnd) );
		if( dDistPLineX > dEps ){
			ptShEnd = ptShEnd - el.vecX() * dDistPLineX;
			dDeltaRight = dDistPLineX;
			bRightFound = TRUE;
			Body bdSh(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn1, 1, 1, -1);
			bdSh.vis(3);
			Sheet sh;
			sh.dbCreate(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn1, 1, 1, -1);
			sh.setColor(3);
			sh.setMaterial(sMaterialZn1);
			sh.assignToElementGroup(el, TRUE, 1, 'Z');
			break;
		}
		for( int i=(arBmVertSort.length()-1);i>-1;i-- ){
			Beam bm = arBmVertSort[i];
			if( arBmZn2And6.find(bm) != -1 )continue;
			double dDist=el.vecX().dotProduct( bm.ptCen() - ptShEnd );

			if( abs(dDist) < dEps || dDist < 0 ){
				ptShEnd = ptShEnd + el.vecX() * dDist;
				break;
			}
		}
		Body bdSh(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn1, 1, 1, -1);
		bdSh.vis(3);
		Sheet sh;
		sh.dbCreate(ptShStart, el.vecX(), el.vecY(), el.vecZ(), abs(el.vecX().dotProduct(ptShStart - ptShEnd)), dRowH, dTZn1, 1, 1, -1);
		sh.setColor(3);
		sh.setMaterial(sMaterialZn1);
		sh.assignToElementGroup(el, TRUE, 1, 'Z');
		ptShZn1 = ptShEnd;
		
		bFirstColumn = FALSE;
	}
	ptShZn1 = ptShZn1 + el.vecY() * dRowH + el.vecX() * el.vecX().dotProduct(ptStZn1 - ptShZn1);
	nStartHalfShZn1 = -nStartHalfShZn1;
}

eraseInstance();

/*
if( _bOnDebug ){
	Display dpDebug(-1);
	for(int i=0;i<arBm.length();i++){
		Beam bm = arBm[i];
		dpDebug.color(bm.color());
		dpDebug.draw(bm.realBody());
	}
}





#End
#BeginThumbnail





#End
