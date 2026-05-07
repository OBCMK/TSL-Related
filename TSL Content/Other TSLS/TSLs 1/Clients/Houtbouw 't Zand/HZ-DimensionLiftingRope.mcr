#Version 8
#BeginDescription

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
/// This tsl creates a dimension line for lifting ropes. The dimension lines are aligned with the orientation of the beam where the lifting rope is attached to.
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <property name="Dimension style" Lang=en>
/// Defines the dimension style which is used for the dimension line
/// </ property >

/// <property name="Offset dimensionline" Lang=en>
/// Offset used for the position of the dimension line
/// </ property >

/// <property name="Offset text" Lang=en>
/// Offset used for the position of the describing text of the dimension line
/// </ property >

/// History
/// Version 1.0   as@hsb-cad.com <mailto:as@hsb-cad.com>   09.01.2009


//Dimension style
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

PropDouble dOffsetDimLine(0, U(300), T("|Offset dimensionline|"));
PropDouble dOffsetText(1, U(100), T("|Offset text|"));

String sScriptNameLifting = "HSB-Hijsvoorziening";

if( _bOnInsert ){
	_Viewport.append(getViewport(T("|Select a viewport|")));
	showDialog();
	return;
}

if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

//Viewport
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

Vector3d vxPs = _XW;
Vector3d vyPs = _YW;
Vector3d vxMs = vxPs; vxMs.transformBy(ps2ms);
Vector3d vyMs = vyPs; vyMs.transformBy(ps2ms);

//Display
Display dpDim(-1);
dpDim.dimStyle(sDimStyle, ps2ms.scale());

//TslInst
TslInst arTsl[] = el.tslInst();

//Find lifting
Beam arBmLifting[0];
Point3d arPtLifting[0];
TslInst arTslLifting[0];
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == sScriptNameLifting ){
		//Check if tsl has a beam
		Beam arBmTsl[] = tsl.beam();
		if( arBmTsl.length() == 0 )continue;
		
		//Add beam
		arBmLifting.append(arBmTsl[0]);
		
		//Add point
		arPtLifting.append(tsl.ptOrg());
		
		//Add tsl
		arTslLifting.append(tsl);
	}
}

//beams
Beam arBm[] = el.beam();
//All vertices of the beams
Point3d arPtBm[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	arPtBm.append(bm.realBody().allVertices());
}

//Lines used for sorting
Line lnX(el.ptOrg(), vxMs);
Line lnY(el.ptOrg(), vyMs);
//X
Point3d arPtBmX[] = lnX.orderPoints(arPtBm);
//Y
Point3d arPtBmY[] = lnY.orderPoints(arPtBm);

//Extremes
Point3d ptL = arPtBmX[0];
Point3d ptR = arPtBmX[arPtBmX.length() - 1];
Point3d ptB = arPtBmY[0];
Point3d ptT = arPtBmY[arPtBmY.length() - 1];
Point3d ptTL = ptL + vyEl * vyEl.dotProduct(ptL - ptT); ptTL.vis();
Point3d ptBL = ptL + vyEl * vyEl.dotProduct(ptB - ptL); 
Point3d p=ptBL;p.transformBy(ms2ps);p.vis();
Point3d ptBR = ptR + vyEl * vyEl.dotProduct(ptB - ptR); ptBR.vis();
Point3d ptTR = ptR + vyEl * vyEl.dotProduct(ptR - ptT); ptTR.vis();

//Create dimlines
for( int i=0;i<arPtLifting.length();i++ ){
	Point3d pt = arPtLifting[i];
	Beam bm = arBmLifting[i];
	Body bdBm = bm.realBody();
	
	//Check position
	double dToLeft = abs(vxEl.dotProduct(pt - ptL));
	double dToRight = abs(vxEl.dotProduct(pt - ptR));
	
	//Dimline
	
	
	Vector3d vxDim;
	Vector3d vyDim;
	Vector3d vxDimPS = _YW;
	Vector3d vyDimPS = -_XW;
	//X
	vxDim = vxDimPS;vxDim.transformBy(ps2ms);
	if( bm.vecX().dotProduct(vxDim) > 0 ){
		vxDim = bm.vecX();
	}
	else{
		vxDim = -bm.vecX();
	}
	//Y
	vyDim = vyDimPS;vyDim.transformBy(ps2ms);
	vyDim = bm.vecD(vyDim);	
		
	
	int nSide = 1;
	if( dToRight < dToLeft ){//Right
		nSide = -1;
	}
	
	//Find point on beam to dimension
	PlaneProfile ppBm = bdBm.extractContactFaceInPlane(Plane(pt + nSide * vyDim * .5 * bm.dD(vyDim), nSide * vyDim), U(100));	
	PLine arPlBm[] = ppBm.allRings();
	if( arPlBm.length() == 0 )continue;
	Point3d arPtThisBm[0];
	for( int j=0;j<arPlBm.length();j++ ){
		arPtThisBm.append(arPlBm[j].vertexPoints(TRUE));
	}
	Point3d arPtBmX[] = Line(pt, vxDim).orderPoints(arPtThisBm);
	if( arPtBmX.length() == 0 )continue;
	
	//Points to dimension
	Point3d arPtDim[] = {
		arPtBmX[0],
		pt
	};
	
	//Dimension line
	Point3d ptDimLine = pt + nSide * vyDim * dOffsetDimLine;
	DimLine dimLine(ptDimLine, vxDim, vyDim);
	//Dim
	Dim dim(dimLine, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
	dim.transformBy(ms2ps);
	dpDim.draw(dim);
	
	Point3d ptText = arPtDim[0] - vxDim * dOffsetText + nSide * vyDim * dOffsetDimLine; 	ptText.transformBy(ms2ps);
	Vector3d vxText = vxDim; vxText.transformBy(ms2ps);
	Vector3d vyText = vyDim; vyText.transformBy(ms2ps);
	dpDim.draw("hijsogen", ptText, vxText, vyText, -1, 0);
}





#End
#BeginThumbnail

#End
