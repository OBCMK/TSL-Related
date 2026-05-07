#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
13.08.2009  -  version 1.02

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Show the information of a Wall.
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.02" date="13.08.2009"></version>

/// <history>
/// AS - 1.00 - 22.01.2009 - Pilot version
/// AS - 1.01 - 04.03.2009 - Pilot version
/// AS - 1.02 - 13.08.2009 - Split the offset property into two properties for the horizontal and vertical offset
///							Set the readdirection
/// </history>


Unit (1,"mm");//script uses mm

//Select dimstyle
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

//PropString sDescription(1, "", T("|Description|"));

String arSVerticalReference[] = {T("|Gutter|"), T("|Ridge|")};
PropString sVerticalReference(1, arSVerticalReference, T("|Vertical reference|"));

PropString sVerticalBmCode(2, "R", T("|Beamcodes vertical trimmers|"));

PropString sHorizontalBmCode(3, "O;P", T("|Beamcodes horizontal trimmers|"));

PropDouble dOffsetDimLineHorizontal(0, U(100), T("|Horizontal offset dimension line|"));
PropDouble dOffsetDimLineVertical(1, U(100), T("|Vertical offset dimension line|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Vertical reference
int nVerticalReference = arSVerticalReference.find(sVerticalReference);

//Vertical
String sBCVert = sVerticalBmCode + ";";
String arSBmCodeVertical[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sBCVert.length()-1){
	String sTokenBC = sBCVert.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0){
		sIndexBC++;
		continue;
	}
	sIndexBC = sBCVert.find(sTokenBC,0);

	arSBmCodeVertical.append(sTokenBC);
}

//Horizontal
String sBCHor = sHorizontalBmCode + ";";
String arSBmCodeHorizontal[0];
nIndexBC = 0; 
sIndexBC = 0;
while(sIndexBC < sBCHor.length()-1){
	String sTokenBC = sBCHor.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0){
		sIndexBC++;
		continue;
	}
	sIndexBC = sBCHor.find(sTokenBC,0);

	arSBmCodeHorizontal.append(sTokenBC);
}

if( _bOnInsert )
{
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
		
	_Viewport.append(getViewport(T("|Select the viewport|")));
		
	if (_kExecuteKey=="")
		showDialog();
		
	return;
}

if(_Viewport.length()==0){eraseInstance();return;}

Viewport vp = _Viewport[0];
// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

//Display with auto-scale
Display dp(-1);
dp.dimStyle(sDimStyle, ps2ms.scale());

//Element
Element el = vp.element();
//Coordsys
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Readdirection
Vector3d vDirRead = -_XW + _YW;
vDirRead.normalize();

//Lines
Line lnElY(csEl.ptOrg(), vyEl);
Line lnElX(csEl.ptOrg(), vxEl);
//Planes
Plane pnElZ(csEl.ptOrg(), vzEl);

int arNBmTypeRafter[] = {
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};

//All beams
Beam arBm[] = el.beam();
//Horizontal beams
Beam arBmHorizontal[0];
Beam arBmVertical[0];
Beam arBmRafter[0];

PlaneProfile ppOpening(csEl);

Point3d arPtBm[0];
Point3d arPtRafter[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];

	String sBmCode = bm.name("beamCode").token(0);
	
	Body bdBm = bm.realBody();
	PlaneProfile ppBm = bdBm.shadowProfile(pnElZ);
	
	if( arSBmCodeHorizontal.find(sBmCode) != -1 ){
		arBmHorizontal.append(bm);
		ppOpening.unionWith(ppBm);
	}
	if( arSBmCodeVertical.find(sBmCode) != -1 ){
		arBmVertical.append(bm);
		ppOpening.unionWith(ppBm);
	}
	if( arNBmTypeRafter.find(bm.type()) != -1 ){
		arBmRafter.append(bm);
		arPtRafter.append(bdBm.allVertices());
	}
	
	arPtBm.append(bdBm.allVertices());
}

//Points ordered in elY direction
Point3d arPtBmY[] = lnElY.orderPoints(arPtBm);
if( arPtBmY.length() == 0 )return;

//Points ordered in elX direction
Point3d arPtRafterX[] = lnElX.orderPoints(arPtRafter);
if( arPtRafterX.length() == 0 )return;

//shrink - deshrink
ppOpening.shrink(-U(5));
ppOpening.shrink(U(5));
//debug info...
ppOpening.vis(1);

//PLines of opening profile
PLine arPlOpening[] = ppOpening.allRings();
//Opening?
int arBRingIsOpening[] = ppOpening.ringIsOpening();

//Check all plines
for( int i=0;i<arPlOpening.length();i++ ){
	PLine pl = arPlOpening[i];
	int bIsOpening = arBRingIsOpening[i];
	
	//Is it an opening?
	if( !bIsOpening )continue;
	
	//Opening centre
	Point3d ptOpCen = Body(pl,vzEl).ptCen();
	ptOpCen += vzEl * vzEl.dotProduct(el.ptOrg() - vzEl * .5 * el.zone(0).dH() - ptOpCen);
	//Line opening X & Y
	Line lnOpX(ptOpCen, vxEl);
	Line lnOpY(ptOpCen, vyEl);
	
	//Points from opening
	Point3d arPtOp[] = pl.vertexPoints(TRUE);
	Point3d arPtOpX[] = lnOpX.projectPoints(arPtOp);
	arPtOpX = lnOpX.orderPoints(arPtOpX, U(1));
	Point3d arPtOpY[] = lnOpY.projectPoints(arPtOp);
	arPtOpY = lnOpY.orderPoints(arPtOpY, U(1));
		
	//Create dimline
	//Vertical
	Point3d arPtDimVertical[0];
	if( nVerticalReference == 0 ){
		arPtDimVertical.append(arPtBmY[0]);
	}
	else{
		arPtDimVertical.append(arPtBmY[arPtBmY.length() - 1]);
	}
	arPtDimVertical.append(arPtOpY);
	DimLine dimLineVertical(ptOpCen - vxEl * dOffsetDimLineVertical, vyEl, -vxEl);
	Dim dimVertical(dimLineVertical, arPtDimVertical, "<>", "<>", _kDimPar, _kDimNone);
	dimVertical.transformBy(ms2ps);
	dimVertical.setReadDirection(vDirRead);
	dp.draw(dimVertical);
	//Horizontal
	Point3d arPtDimHorizontal[0];
	
//	Beam arBmLeft[] = Beam().filterBeamsHalfLineIntersectSort(arBmRafter, ptOpCen, -vxEl);
//	if( arBmLeft.length() > 0 ){
//		arPtDimHorizontal.append(arBmLeft[0].ptCen() + vxEl * .5 * arBmLeft[0].dD(vxEl));
//	}
//	Beam arBmRight[] = Beam().filterBeamsHalfLineIntersectSort(arBmRafter, ptOpCen, vxEl);
//	if( arBmRight.length() > 0 ){
//		arPtDimHorizontal.append(arBmRight[0].ptCen() - vxEl * .5 * arBmRight[0].dD(vxEl));
//	}

	if( arPtRafterX.length() > 1 ){
		arPtDimHorizontal.append(arPtRafterX[0]);
		arPtDimHorizontal.append(arPtRafterX[arPtRafterX.length() - 1]);
	}
	arPtDimHorizontal.append(arPtOpX);
	DimLine dimLineHorizontal(ptOpCen + vyEl * dOffsetDimLineHorizontal, vxEl, vyEl);
	Dim dimHorizontal(dimLineHorizontal, arPtDimHorizontal, "<>", "<>", _kDimPar, _kDimNone);
	dimHorizontal.transformBy(ms2ps);
	dimVertical.setReadDirection(vDirRead);
	dp.draw(dimHorizontal);
}











#End
#BeginThumbnail


#End
