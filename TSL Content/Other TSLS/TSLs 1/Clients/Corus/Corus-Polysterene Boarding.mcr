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

if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	while( ((ERoofPlane)_Element[0]).bIsValid() ){
		_Element.setLength(0);
		_Element.append(getElement(T("Select an element not a roofplane")));
	}
	return;
}

if( _Element.length()==0 ){
	reportMessage(T("\nNo element selected!"));
	eraseInstance();
	return;
}

//Selected element.
Element el = _Element[0];
_Pt0 = el.ptOrg();
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

Beam arBm[] = el.beam();

Beam arBmCenterJoist[0];
Beam bmFrontEdge;
Beam bmBackEdge;
Beam bmLeftEdge;
Beam bmRightEdge;
int bFrontEdgeFound = FALSE;
int bBackEdgeFound = FALSE;
int bLeftEdgeFound = FALSE;
int bRightEdgeFound = FALSE;

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	int nType = bm.type();
	String sBmCode = bm.name("beamcode").token(0);
	
	if( nType == _kDakCenterJoist ){
		arBmCenterJoist.append(bm);
	}
	else if( nType == _kDakFrontEdge && sBmCode == "EB" ){
		bmFrontEdge = bm;
		bFrontEdgeFound = TRUE;
	}
	else if( nType == _kDakBackEdge && sBmCode == "EB" ){
		bmBackEdge = bm;
		bBackEdgeFound = TRUE;
	}
	else if( nType == _kDakLeftEdge && sBmCode == "BCS" ){
		bmLeftEdge = bm;
		bLeftEdgeFound = TRUE;
	}
	else if ( nType == _kDakRightEdge && sBmCode == "BCS" ){
		bmRightEdge = bm;
		bRightEdgeFound = TRUE;
	}
}

if( !bLeftEdgeFound || !bLeftEdgeFound || !bLeftEdgeFound || !bLeftEdgeFound ){
	reportError( "\nOne of the edges is not found!\n\tLeft: "+bLeftEdgeFound+"\n\tRight: "+bRightEdgeFound+"\n\tBack: "+bBackEdgeFound+"\n\tFront: "+bFrontEdgeFound );
}

Sheet arSh[] = el.sheet();
for( int i=0;i<arSh.length();i++){
	Sheet sh = arSh[i];
	if( sh.myZoneIndex() == -4 || sh.myZoneIndex() == -5) sh.dbErase();
}

Plane pnFrontEdge( bmFrontEdge.ptCen() - vy * 0.5 * bmFrontEdge.dD(vy), vy);
Plane pnBackEdge( bmBackEdge.ptCen() + vy * 0.5 * bmBackEdge.dD(vy), vy);

arBmCenterJoist = vx.filterBeamsPerpendicularSort(arBmCenterJoist);
for( int i=-1;i<arBmCenterJoist.length();i++ ){
	Beam bmThis;
	Beam bmNext;
	
	if( i==-1 ){
		bmThis = bmLeftEdge;
		bmNext = arBmCenterJoist[i+1];
	}
	else if( i == (arBmCenterJoist.length()-1) ){
		bmThis = arBmCenterJoist[i];
		bmNext = bmRightEdge;
	}
	else{
		bmThis = arBmCenterJoist[i];
		bmNext = arBmCenterJoist[i+1];
	}

	Plane pnZn09( el.ptOrg() - vz * (el.zone(0).dH() - U(2)), vz);
	Line lnLeft( bmThis.ptCen() + vx * 0.5 * bmThis.dD(vx), vy);
	Line lnRight( bmNext.ptCen() + vx * (0.5 * bmNext.dD(vx) - U(2)), vy);
	if( i == (arBmCenterJoist.length()-1) ){
		lnRight = Line(  bmNext.ptCen() - vx * 0.5 * bmNext.dD(vx), vy );
		Point3d p = bmNext.ptCen() - vx * 0.5 * bmNext.dD(vx);p.vis();
	}

	Point3d ptTL = lnLeft.intersect(pnBackEdge, U(0));
	Point3d ptTR = lnRight.intersect(pnBackEdge, U(0));
	Point3d ptBR = lnRight.intersect(pnFrontEdge, U(0));
	Point3d ptBL = lnLeft.intersect(pnFrontEdge, U(0));
	PLine pl( ptTL, ptTR, ptBR, ptBL );
	pl.close();
	pl.projectPointsToPlane(pnZn09,vz);
	pl.vis(2);
	PlaneProfile ppZn09(pl);
	Sheet sh09;
	sh09.dbCreate(ppZn09, el.dBeamWidth() - U(102), 1);
	sh09.setColor(3);
	sh09.setMaterial("JABFLOOR 70");
	sh09.assignToElementGroup( el, TRUE, -4, 'Z' );

	
	Plane pnZn10( el.ptOrg() - vz * (el.zone(0).dH() - (el.dBeamWidth() - U(100))), vz);
	pl.projectPointsToPlane(pnZn10,vz);
	pl.vis(3);
	PlaneProfile ppZn10(pl);
	Sheet sh10;
	sh10.dbCreate(ppZn10, U(100), 1);
	sh10.setColor(2);
	sh10.setMaterial("SUPERGLASS MAT INSULATION");
	sh10.assignToElementGroup( el, TRUE, -5, 'Z' );
}

//command next line to debug
eraseInstance();

if(_bOnDebug){
	Display dpDb(-1);
	for(int i=0;i<arBm.length();i++){
		dpDb.color(arBm[i].color());
		dpDb.draw(arBm[i].realBody());
	}
}
#End
#BeginThumbnail

#End
