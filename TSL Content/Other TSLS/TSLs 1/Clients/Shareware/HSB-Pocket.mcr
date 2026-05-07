#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
int nNrOfBeams = 2;

if( _bOnInsert ){
	_Element.append(getElement(T("|Select an element|")));
	_Beam.append(getBeam(T("|Select a beam|")));
	
	return;
}

if( _Element.length() == 0 || _Beam.length() == 0 ){
	eraseInstance();
	return;
}

Element el  = _Element[0];
Point3d ptEl = el.ptOrg();
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

Beam bm = _Beam[0];
Beam arBm[] = el.beam();

Line lnBmX(bm.ptCen(), bm.vecX());

_Pt0 = lnBmX.intersect(Plane(ptEl, vz),0);

double dBmW = el.dBeamWidth();
double dBmH = el.dBeamHeight();

Point3d arPtBm[0];
Vector3d arVxBm[0];
double arDBmL[0];
int arNFlagZ[0];

// bottom
Point3d ptBottom = _Pt0 - vy * .5 * bm.dD(vy);
arPtBm.append(ptBottom);
arVxBm.append(vx);
arDBmL.append(bm.dD(vx) + 2 * dBmH);
arNFlagZ.append(1);

//left and right
Point3d ptLeft = _Pt0 - vx * .5 * bm.dD(vx);
arPtBm.append(ptLeft);
arVxBm.append(vy);
arDBmL.append(U(1));
arNFlagZ.append(-1);

Point3d ptRight = _Pt0 + vx * .5 * bm.dD(vx);
arPtBm.append(ptRight);
arVxBm.append(vy);
arDBmL.append(U(1));
arNFlagZ.append(1);

// supporting beams
arPtBm.append(_Pt0 - vy * (bm.dD(vy) + dBmH));
arVxBm.append(vy);
arDBmL.append(U(1));
arNFlagZ.append(1);
arPtBm.append(_Pt0 - vy * (bm.dD(vy) + dBmH));
arVxBm.append(vy);
arDBmL.append(U(1));
arNFlagZ.append(-1);

// create beams
for( int i=0;i<arPtBm.length();i++ ){
	Point3d ptBm = arPtBm[i];
	Vector3d vxBm = arVxBm[i];
	Vector3d vyBm = vz;
	Vector3d vzBm = vxBm.crossProduct(vyBm);
	double dBmL = arDBmL[i];
	int nFlagZ = arNFlagZ[i];
	
	Beam bmNew;
	bmNew.dbCreate(ptBm, vxBm, vyBm, vzBm, dBmL, dBmW, dBmH, 0, -1, nFlagZ);
	bmNew.setColor(2);
	bmNew.assignToElementGroup(el, true, 0, 'Z');
	arBm.append(bmNew);
	
	if( dBmL == U(1) ){
		Beam arBmPerp[] = vxBm.filterBeamsPerpendicular(arBm);
		Beam arBmRight[] = Beam().filterBeamsHalfLineIntersectSort(arBmPerp, ptBm, vxBm);
		Beam arBmLeft[] = Beam().filterBeamsHalfLineIntersectSort(arBmPerp, ptBm, -vxBm);

		Beam bmRight = arBmRight[0];
		Beam bmLeft = arBmLeft[0];
		bmNew.stretchStaticTo(bmRight, _kStretchOnInsert);
		bmNew.stretchStaticTo(bmLeft, _kStretchOnInsert);
	}
}
	
// cut sheeting
Point3d ptBL = ptBottom - vx * .5 * bm.dD(vx);
Point3d ptBR = ptBottom + vx * .5 * bm.dD(vx);
Point3d ptTR = ptBR + vy * U(1000);
Point3d ptTL = ptBL + vy * U(1000);
PLine plCut(ptBL, ptBR, ptTR, ptTL);
plCut.close();

//BeamCut bmCut(ptBottom, vz, vy, -vx, U(1000), U(1000), bm.dD(vx), 0, 1, 0);
Sheet arSh[] = el.sheet();
for( int i=0;i<arSh.length();i++ )
	Sheet arShNew[] = arSh[i].joinRing(plCut, _kSubtract);
	//arSh[i].addToolStatic(bmCut);

// job done
eraseInstance();



#End
#BeginThumbnail

#End
