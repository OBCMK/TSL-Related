#Version 8
#BeginDescription




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 1
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1,"mm");
double dEps = U(0.1);

String arSYesNo[] = {T("Ja"), T("Nee")};
int arNYesNo[] = {_kYes, _kNo};
PropString sOverruleLibrary(0, arSYesNo, T("Overrule bibliotheek waarde"),1);
int bOverruleLibrary = arNYesNo[arSYesNo.find(sOverruleLibrary,1)];

PropString sOverruledDetail(1, "", T("Overrule bibliotheek waarde met"));

PropInt nColorLine(0, 4, T("Lijn kleur"));
PropInt nColorText(1, 2, T("Tekst kleur"));
PropString sDimStyle(2, _DimStyles, T("DimStyle"));

PropDouble dAngle(0, 0, T("Hoek tekst t.o.v. element"));

if( _bOnInsert ){
	_Element.append(getElement(T("|Select an element|")));
	_Pt0 = getPoint(T("|Select first point|"));
	_PtG.append(getPoint(T("|Select second point|")));
	
	showDialogOnce();
	return;
}

if(_Element.length()==0||_PtG.length()==0)return;

if( _bOnElementDeleted ){ eraseInstance(); return; }

Element el = _Element[0];

assignToElementGroup(el, TRUE, 0, 'I');

Point3d pt01 = _Pt0;
Point3d pt02 = _PtG[0];

Vector3d vY = (pt02 - pt01);
vY.normalize();
Vector3d vZ = el.vecZ();
Vector3d vX = vY.crossProduct(vZ);

String sDetail;
if( _Map.hasString("DET")){
	sDetail = _Map.getString("DET");
}

if( bOverruleLibrary ){
	sDetail = sOverruledDetail;
}

Point3d arPtStart[0];
Point3d arPtEnd[0];
if( vX.isPerpendicularTo(el.vecX()) && vX.isCodirectionalTo(-el.vecY()) ){
	Opening arOp[] = el.opening();
	Opening arOpDoor[0];
	Point3d arPtDoorCenter[0];
	for( int i=0;i<arOp.length();i++ ){
		Opening op = arOp[i];
	
		if( op.openingType() == _kDoor ){
			arOpDoor.append(op);
			Body bd(op.plShape(), el.vecZ());
			arPtDoorCenter.append(bd.ptCen());
		}
	}

	//Sort doors
	Opening opSort;
	Point3d ptSort;
	for(int s1=1;s1<arOpDoor.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			if( el.vecX().dotProduct(arPtDoorCenter[s11] - el.ptOrg()) < el.vecX().dotProduct(arPtDoorCenter[s2] - el.ptOrg()) ){
				ptSort = arPtDoorCenter[s2];		arPtDoorCenter[s2] = arPtDoorCenter[s11];	arPtDoorCenter[s11] = ptSort;
				opSort = arOpDoor[s2];			arOpDoor[s2] = arOpDoor[s11];				arOpDoor[s11] = opSort;
				
				s11=s2;
			}
		}
	}
	
	arPtStart.append(pt01);pt01.vis(2);
	for( int i=0;i<arOpDoor.length();i++ ){
		Opening op = arOpDoor[i];
		Point3d pt = arPtDoorCenter[i];
		
		Point3d ptMin = pt - el.vecX() * 0.5 * op.width();
		ptMin = ptMin + el.vecY() * el.vecY().dotProduct(pt01 - ptMin);
		Point3d ptMax = pt + el.vecX() * 0.5 * op.width();
		ptMax = ptMax + el.vecY() * el.vecY().dotProduct(pt01 - ptMax);
		
		arPtEnd.append(ptMin);
		arPtStart.append(ptMax);
	}
	arPtEnd.append(pt02);
	
	if( _PtG.length() != (arOpDoor.length() + 2) ){
		for( int i=0;i<arPtStart.length();i++ ){
			Point3d ptA = arPtStart[i];
			Point3d ptB = arPtEnd[i];
			
			_PtG.append((ptA + ptB)/2);
		}		
	}
}
else{
	Point3d ptCenter = (pt01 + pt02)/2;
	if( _PtG.length() == 1 ){
		_PtG.append(ptCenter);
	}
}

Line ln(pt01, vY);
for( int i=0;i<_PtG.length();i++ ){
	_PtG[i] = ln.closestPointTo(_PtG[i]);
}

int nFlagX;
int nFlagY;
int nX = 0;
int nY = 0;
double dDirX = el.vecX().dotProduct(vX);
double dDirY = el.vecY().dotProduct(vX);

if( dDirX > dEps ){
	if( dDirY > dEps ){
		nFlagX = 1;
		nFlagY = 1;
	}
	else if( -dDirY > dEps ){
		nFlagX = 1;
		nFlagY = -1;
	}
	else{
		nFlagX = -1;
		nFlagY = 1;
		nY = 1;
	}
}
else if( -dDirX > dEps ){
	if( dDirY > dEps ){
		nFlagX = -1;
		nFlagY = 1;
	}
	else if( -dDirY > dEps ){
		nFlagX = -1;
		nFlagY = -1;
	}
	else{
		nFlagX = 1;
		nFlagY = 1;
		nY = 1;
	}
}
else{
	if( dDirY > dEps ){
		nFlagX = 1;
		nFlagY = -1;
		nX = 1;
	}
	else if( -dDirY > dEps ){
		nFlagX = 1;
		nFlagY = 1;
		nX = 1;
	}
	else{
		//
	}
}

for( int i=1;i<_PtG.length();i++ ){
	Display dp(nColorLine);
	dp.dimStyle(sDimStyle);
	
	double dTextHeight = dp.textHeightForStyle("ABC", sDimStyle);
	Point3d ptLine01 = _PtG[i] - vX * 2 *dTextHeight;ptLine01.vis(i);
	Point3d ptLine02 = ptLine01 + vX * 4*dTextHeight;ptLine02.vis(i);
	Point3d ptText = ptLine02 + el.vecX() * nX * 0.5 * dTextHeight + el.vecY() * nY * 0.5 * dTextHeight;

	PLine pLine(ptLine01, ptLine02);

	dp.draw(pLine);
	dp.color(nColorText);
	dp.draw(sDetail, ptText, el.vecX().rotateBy(dAngle, el.vecZ()), el.vecY().rotateBy(dAngle, el.vecZ()), nFlagX, nFlagY);
}


#End
#BeginThumbnail




#End
