#Version 7
#BeginDescription
cb 26Oct05 v3.0
as 10Nov05 v3.1
as 11Nov05 v3.2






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
String arSHsbId[]={
	"4",
	"12",
	"18",
	"24",
	"30",
	"32",
	"59",
	"60",
	"61",
	"62",
	"73",
	"74",
	"75",
	"76",
	"79",
	"80",
	"81",
	"82",
	"87",
	"88",
	"89",
	"90",
	"95",
	"96",
	"99",
	"114",
	"130",
	"131",
	"133",
	"138",
	"139",
	"140",
	"214",
	"200601",
	"200604"
};

//Set units
Unit(1,"mm");
double dEps = U(0.01);

//define properties
PropString sDimStyle(0,_DimStyles, "DimStyle");
PropDouble dOffset(0,U(250),T("Offset to dimline"));

String arSDim[]= {T("Delta"),T("Cumulative"),T("Both")};
int arNDim[]={_kDimDelta, _kDimCumm, _kDimBoth };
PropString strDim(1,arSDim,T("Dimension"));
int nDim = arNDim[arSDim.find(strDim,0)];

String arSAlignment[] = {T("Vertical left"), T("Vertical right"), T("Horizontal bottom"), T("Horizontal top")};
int arNAlignment[] = {0, 1, 2, 3};
PropString sAlignment(2, arSAlignment, T("Alignment"),2);
int nAlignment = arNAlignment[ arSAlignment.find(sAlignment,2) ];

//handle insertion
if (_bOnInsert){	
	_Viewport.append(getViewport("select a viewport"));
	showDialog();
	return;
}

if (_Viewport.length()==0){
	return;
}
Viewport vp=_Viewport[0];

Element el = vp.element();
CoordSys csEl = el.coordSys();

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps;
ps2ms.invert();

Display disp(-1);
disp.dimStyle(sDimStyle);

//set insertiion pt to el.origin
_Pt0 = vp.ptCenPS();

//Determine in which direction the element is shown in the viewport. Act accordingly.
Vector3d vx;
Vector3d vy;
Vector3d vz;
Vector3d vxTemp = csEl.vecX();
vxTemp.transformBy(ms2ps);
vxTemp.normalize();
Vector3d vyTemp = csEl.vecY();
vyTemp.transformBy(ms2ps);
vyTemp.normalize();
Vector3d vzTemp = csEl.vecZ();
vzTemp.transformBy(ms2ps);
vzTemp.normalize();
if( _XW.isParallelTo(vxTemp) ){
  vx = csEl.vecX();
  if( !_XW.isCodirectionalTo(vxTemp) ){
    vx = -csEl.vecX();
  }
  if( _YW.isParallelTo(vyTemp) ){
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecY();
  }
}
else if( _XW.isParallelTo(vyTemp) ){
  vx = csEl.vecY();
  if( !_XW.isCodirectionalTo(vyTemp) ){
    vx = -csEl.vecY();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecX();
  }
}
else if( _XW.isParallelTo(vzTemp) ){
  vx = csEl.vecZ();
  if( !_XW.isCodirectionalTo(vzTemp) ){
    vx = -csEl.vecZ();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecY();
  }
  else{
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecX();
  }
}
else{
  reportNotice("Error!\nVectors not aligned.");
  return;
}
//Vectors are set.
Vector3d vxps = vx; vxps.transformBy(ms2ps);
Vector3d vyps = vy; vxps.transformBy(ms2ps);
Vector3d vzps = vz; vxps.transformBy(ms2ps);


//Do your own thing here

//Get all the beams
Beam arBmTmp[] = el.beam();
if( arBmTmp.length() == 0 )return;

Beam arBm[0];
for( int i=0;i<arBmTmp.length();i++ ){
	Beam bm = arBmTmp[i];
		
	String sHsbId = bm.name("hsbId");
	sHsbId.trimLeft(); sHsbId.trimRight();
	if( arSHsbId.find( sHsbId ) != -1 ){
		arBm.append( bm );
	}
}

Beam bmPar[] = vy.filterBeamsPerpendicularSort(arBm);
Beam bmPer[] = vx.filterBeamsPerpendicularSort(arBm);

Point3d arPtDim[0];
Vector3d vXDimLine = vx;
if( nAlignment < 2 ){ //Vertical dimline
	vXDimLine = vy;
}


double dLeft;
double dRight;
double dBottom;
double dTop;
int bLRSet = FALSE;
int bBTSet = FALSE;
for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	
	Body bd = bm.realBody();
	bd.vis(bm.color());

	//Find extreme points of element
	Point3d arPtBd[] = bd.allVertices();
	for( int j=0;j<arPtBd.length();j++ ){
		Point3d pt = arPtBd[j];
		
		double dDistX = vx.dotProduct(pt - el.ptOrg());
		if( !bLRSet ){
			bLRSet = TRUE;
			dLeft = dDistX;
			dRight = dDistX;
		}
		else{
			if( (dLeft - dDistX) > dEps ){
				dLeft = dDistX;
			}
			if( (dDistX - dRight) > dEps ){
				dRight = dDistX;
			}
		}
				
		double dDistY = vy.dotProduct(pt - el.ptOrg());
		if( !bBTSet ){
			bBTSet = TRUE;
			dBottom = dDistY;
			dTop = dDistY;
		}
		else{
			if( (dBottom - dDistY) > dEps ){
				dBottom = dDistY;
			}
			if( (dDistY - dTop) > dEps ){
				dTop = dDistY;
			}
		}
		
	}
		
	Line ln;
	Vector3d vXBm = bm.vecX();
	if( nAlignment < 2 ){ //Vertical dimline
		if( !vXBm.isPerpendicularTo(vy) )continue;
		ln = Line(bm.ptCen(), vy);
	}
	else if( nAlignment < 4 ){ //Horizontal dimline
		if( !vXBm.isPerpendicularTo(vx) )continue;
		ln = Line(bm.ptCen(), vx);
	}
//	----------------------------
//	@TODO
//	Uncomment next lines when using version 12	
//
//	Point3d arPtBm[] = bd.intersectPoints(ln);
//	
//	if( arPtBm.length() < 2 )continue;
//	
//	Point3d ptFirst = arPtBm[0];
//	Point3d ptLast = arPtBm[arPtBm.length() - 1];
//	double dFirst = vXDimLine.dotProduct(ptFirst - bm.ptCen());
//	double dLast = vXDimLine.dotProduct(ptLast - bm.ptCen());
//
//	if( dFirst*dLast < 0 )continue;
//	
//	Point3d ptDim = bm.ptCen() + vXDimLine * dFirst;
//	if( abs(dLast) > abs(dFirst) ){
//		ptDim = bm.ptCen() + vXDimLine * dLast;
//	}
//
//	----------------------------
//	@TODO
//	Remove/command out next part when using version 12
//
	Point3d ptDim;
	Point3d ptBmLeft = bm.ptCen() - vXDimLine * 0.5 * bm.dD(vXDimLine);
	Plane pnLeft(ptBmLeft, vXDimLine);
	Point3d ptLeft = ln.intersect(pnLeft,0);
	PlaneProfile ppLeft = bd.extractContactFaceInPlane(pnLeft, U(100));
	if( ppLeft.pointInProfile(ptLeft) == 0){
		ptDim = ptLeft;
	}
	Point3d ptBmRight = bm.ptCen() + vXDimLine * 0.5 * bm.dD(vXDimLine);
	Plane pnRight(ptBmRight, vXDimLine);
	Point3d ptRight = ln.intersect(pnRight,0);
	PlaneProfile ppRight = bd.extractContactFaceInPlane(pnRight, U(100));
	if( ppRight.pointInProfile(ptRight) == 0){
		ptDim = ptRight;
	}
//	----------------------------	
	ptDim.vis(1);
	
	arPtDim.append(ptDim);
}

Point3d ptTL = el.ptOrg() + vx * dLeft + vy * dTop;ptTL.vis(1);
Point3d ptBL = el.ptOrg() + vx * dLeft + vy * dBottom;ptBL.vis(1);
Point3d ptBR = el.ptOrg() + vx * dRight + vy * dBottom;ptBR.vis(1);
Point3d ptTR = el.ptOrg() + vx * dRight + vy * dTop;ptTR.vis(1);

Point3d ptDimLine;
Vector3d vYDimLine;
if( nAlignment == 0 ){//Vertical left
	ptDimLine = ptBL - vx * dOffset;
	vYDimLine = -vx;
}
else if( nAlignment == 1 ){//Vertical right
	ptDimLine = ptBR + vx * dOffset;
	vYDimLine = -vx;
}
else if( nAlignment == 2 ){//Horizontal bottom
	ptDimLine = ptBL - vy * dOffset;
	vYDimLine = vy;
}
else if( nAlignment == 3 ){//Horizontal top
	ptDimLine = ptTL + vy * dOffset;
	vYDimLine = vy;
}

Line lnSort(ptDimLine, vXDimLine);
arPtDim = lnSort.projectPoints(arPtDim);
arPtDim = lnSort.orderPoints(arPtDim);

DimLine dimLine(ptDimLine, vXDimLine, vYDimLine);
Dim dim( dimLine, arPtDim, "<>", "<>", nDim );

dim.transformBy(ms2ps);
disp.draw(dim);


/*
DimLine dlPar(el.ptOrg() - vx*dOffset , vy,-vx);
DimLine dlPer(el.ptOrg() - vy*dOffset , vx,vy);

Dim dPar(dlPar,arPtsPar,"<>","<>", nDim);
Dim dPer(dlPer,arPtsPer,"<>","<>",nDim);

dPar.setReadDirection(vz);
dPer.setReadDirection(vy);

dPar.setDeltaOnTop(FALSE);
dPer.setDeltaOnTop(FALSE);

dPar.transformBy(ms2ps);
dPer.transformBy(ms2ps);

disp.draw(dPar);
disp.draw(dPer);
*/
//debug section
if (_bOnDebug){
	GenBeam arGBm[] = el.genBeam();
	Display dbgDisp(-1);
	for (int i=0;i<arGBm.length();i++){
		GenBeam gBm = arGBm[i];
		dbgDisp.color(gBm.color());
		Body bdGBm(gBm.realBody());
		bdGBm.transformBy(ms2ps);
		dbgDisp.draw(bdGBm);
	}
}









#End
#BeginThumbnail




#End
