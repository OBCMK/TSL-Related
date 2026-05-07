#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
27.03.2009  -  version 1.0


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a dimension line for the where the hip meets the ridge
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// History
/// Version 1.0   as@hsb-cad.com <mailto:as@hsb-cad.com>   27.03.2009
/// Reference is on top of rafters.

//Script uses mm
double dEps = U(.001,"mm");

//Dimension style
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

PropDouble dOffset(0, U(300), T("|Offset|"));

//Beamcode topplate
PropString sBmCodeToStretch(1, "A;B", T("|Beamcode(s) to stretch|"));
//Beamcode very topplate
PropString sBmCodeToStretchTo(2, "RAND", T("|Beamcode to stretch to|"));

//Insert
if( _bOnInsert ){
	_Viewport.append(getViewport(T("|Select a viewport|"))); 
	
	showDialog();
	return;
}

//Check if there is a valid element present
if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

//Beamcode(s) to stretch
String sBCToStretch = sBmCodeToStretch + ";";
String arSBCToStretch[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sBCToStretch.length()-1){
	String sTokenBC = sBCToStretch.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0){
		sIndexBC++;
		continue;
	}
	sIndexBC = sBCToStretch.find(sTokenBC,0);
	
	arSBCToStretch.append(sTokenBC);
}

//Get the selected viewport
Viewport vp = _Viewport[0];
//Element in viewport
Element el = vp.element();
if( !el.bIsValid() )return;

//CoordSys
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Display
Display dpDim(-1);
dpDim.dimStyle(sDimStyle, ps2ms.scale());

//Beams from element
Beam arBm[] = el.beam();

//Rafters
Beam arBmRafter[0];
int arNBmTypeRafter[] = {
	_kDakCenterJoist
};
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( arNBmTypeRafter.find(bm.type()) != -1 ){
		arBmRafter.append(bm);
	}
}

Point3d arPtPossibleDim[0];
Point3d arPtPossibleReference[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	//Beamcode
	String sBmCode = bm.name("beamCode").token(0);
	//Check if this is a beam to stretch
	if( arSBCToStretch.find(sBmCode) == -1 )continue;
	
	//CoordSys beam
	Vector3d vxBm = bm.vecX();
	if( vxBm.dotProduct(vyEl) > 0 ){
		vxBm = -vxBm;
	}
	Vector3d vzBm = bm.vecD(vzEl);
	Vector3d vyBm = vzBm.crossProduct(vxBm);
	
	//Find closest beam to stretch to
	Beam arBmToStretchTo[0];
	for( int j=0;j<arBm.length();j++ ){
		//Skip beam to stretch
		if( i==j )continue;
		Beam bmToStretchTo = arBm[j];
		
		//Skip beams with other beamcodes
		if( bmToStretchTo.name("beamCode").token(0) != sBmCodeToStretchTo )continue;
		
		//Add it to the list of valid beams
		arBmToStretchTo.append(bmToStretchTo);
	}
	
	//Ordered list of beams
	Beam arValidBmToStretchTo[] = bm.filterBeamsHalfLineIntersectSort(arBmToStretchTo, bm.ptCen(), vxBm);
	if( arValidBmToStretchTo.length() == 0 )continue;
	Beam bmToStretchTo = arValidBmToStretchTo[0];
	
	//Find the intersection
	int nSide = 1;
	if( vxEl.dotProduct(bmToStretchTo.ptCen() - bm.ptCen()) < 0 )
		nSide *= -1;
	Line lnBm(bm.ptCen() - bm.vecD(vyEl) * .5 * bm.dD(vyEl), vxBm);
	Plane pnBmToStretchTo(bmToStretchTo.ptCen() - vxEl * nSide * .5 * bmToStretchTo.dD(vxEl), vxEl);
	Point3d ptIntersection = lnBm.intersect(pnBmToStretchTo, 0);
	
	arPtPossibleDim.append(ptIntersection);
	
	PlaneProfile ppBmToStretchTo = bmToStretchTo.realBody().extractContactFaceInPlane(Plane(el.ptOrg() - vzEl * U(500), vzEl), U(1000));
	arPtPossibleReference.append(ppBmToStretchTo.getGripVertexPoints());
	
	//bm.stretchStaticTo(arValidBmToStretchTo[0], TRUE);//Remove other endtools
}

//Draw dimline
Line lnElY(el.ptOrg(), vyEl);
Point3d arPtPossibleDimY[] = lnElY.orderPoints(arPtPossibleDim);
if( arPtPossibleDimY.length() == 0 )
	return;
	
Point3d arPtPossibleReferenceY[] = lnElY.orderPoints(arPtPossibleReference);
if( arPtPossibleReferenceY.length() == 0 )
	return;

//Point to dimension	
Point3d arPtDim[] = {arPtPossibleReferenceY[0], arPtPossibleDimY[0]};

DimLine dimLine( arPtDim[0] + vxEl * dOffset, vyEl, -vxEl);
Dim dim(dimLine, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
dim.transformBy(ms2ps);
dpDim.draw(dim);


#End
#BeginThumbnail


#End
