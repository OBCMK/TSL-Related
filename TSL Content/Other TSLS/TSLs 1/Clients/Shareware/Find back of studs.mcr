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
if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	return;
}

if( _Element.length()==0){eraseInstance();return;}

Element el = _Element[0];
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

_Pt0 = el.ptOrg();

Beam arBm[] = el.beam();
int arNBmType[] = {
	_kStud,
	_kKingStud,
	_kSFSupportingBeam,
	_kLath
};

Point3d arPtDim[0];

for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	if( arNBmType.find(bm.type()) == -1 ){
		continue;
	}
	
	Body bd = bm.realBody();
	bd.vis(bm.color());
	Line ln(bm.ptCen(), vx);
	Point3d arPtBm[] = bd.intersectPoints(ln);
	
	if( arPtBm.length() < 2 )continue;
	
	Point3d ptFirst = arPtBm[0];
	Point3d ptLast = arPtBm[arPtBm.length() - 1];
	double dFirst = vx.dotProduct(ptFirst - bm.ptCen());
	double dLast = vx.dotProduct(ptLast - bm.ptCen());
	
	if( dFirst*dLast < 0 )continue;
	
	Point3d ptDim = bm.ptCen() + vx * dFirst;
	if( abs(dLast) > abs(dFirst) ){
		ptDim = bm.ptCen() + vx * dLast;
	}
	ptDim.vis(1);
	
	arPtDim.append(ptDim);
}

#End
#BeginThumbnail


#End
