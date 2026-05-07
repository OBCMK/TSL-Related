#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
14.01.2010  -  version 1.06


























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Create dimension lines for the dimensioning of tile laths
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.06" date="14.01.2010"></version>

/// <history>

/// AS - 1.00 - 27.01.2009 - Pilot version
/// AS - 1.01 - 23.10.2009 - Only show extra dim if there are at least 2 points to dimension 
/// AS - 1.02 - 08.12.2009 - Add filters
/// AS - 1.03 - 08.12.2009 - Add option to change display mode
/// AS - 1.04 - 08.12.2009 - Order points
/// AS - 1.05 - 08.12.2009 - Filter works also on sheets now
/// AS - 1.06 - 14.01.2010 - Add offset for extra line, single line for each extra beam
/// </history>


Unit (1,"mm");//script uses mm

//Select dimstyle
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

PropDouble dOffsetDimLine(0, U(100), T("|Offset dimension line|"));
PropDouble dOffsetDimLineExtra(2, U(200), T("|Offset extra dimension line|"));

PropDouble dOffsetText(1, U(100), T("|Offset text|"));

PropString sDescription(1, "PANLAT", T("|Description|"));

// filter beams with beamcode
PropString sFilterBC(2,"",T("Filter beams with beamcode"));

// filter GenBeams with label
PropString sFilterLabel(3,"",T("Filter beams/sheets with label/material"));

//Used to set the DisplayMode
String sArDisplayMode[] ={
	T("Delta perpendicular"),
	T("Delta parallel"),
	T("Cummulative perpendicular"),
	T("Cummalative parallel"),
	T("Both perpendicular"),
	T("Both parallel"),
	T("Delta parallel, Cummalative perpendicular"),
	T("Delta perpendicular, Cummalative parallel")
};
PropString sDisplayMode(4,sArDisplayMode,T("Dimension style"));
int nArDisplayModeDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDisplayModeCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};

//Used to set the side of the text.
String sArDeltaOnTop[]={T("Above"),T("Below")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(5,sArDeltaOnTop,T("Side of delta dimensioning"),0);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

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

String sFBC = sFilterBC + ";";
sFBC.makeUpper();
String arSFBC[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sFBC.length()-1){
  String sTokenBC = sFBC.token(nIndexBC);
  nIndexBC++;
  if(sTokenBC.length()==0){
    sIndexBC++;
    continue;
  }
  sIndexBC = sFBC.find(sTokenBC,0);
  sTokenBC.trimLeft();
  sTokenBC.trimRight();
  arSFBC.append(sTokenBC);
}

String sFLabel = sFilterLabel + ";";
sFLabel.makeUpper();
String arSFLabel[0];
int nIndexLabel = 0; 
int sIndexLabel = 0;
while(sIndexLabel < sFLabel.length()-1){
  String sTokenLabel = sFLabel.token(nIndexLabel);
  nIndexLabel++;
  if(sTokenLabel.length()==0){
    sIndexLabel++;
    continue;
  }
  sIndexLabel = sFilterLabel.find(sTokenLabel,0);

  arSFLabel.append(sTokenLabel);
}

int nDisplayModeDelta = nArDisplayModeDelta[sArDisplayMode.find(sDisplayMode,0)];
int nDisplayModeCum = nArDisplayModeCum[sArDisplayMode.find(sDisplayMode,0)];
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];

// get the viewport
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
//Lines
Line lnElY(csEl.ptOrg(), vyEl);
Line lnElZ(csEl.ptOrg(), vzEl);
//Planes
Plane pnElZ(csEl.ptOrg(), vzEl);

int arNBmTypeRafter[] = {
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};

//All beams
Beam arBm[] = el.beam();

//Tile lath
Sheet arShTmp[] = el.sheet();
Sheet arShZn05[0];
for( int i=0;i<arShTmp.length();i++ ){
	Sheet sh = arShTmp[i];
	if( 	sh.myZoneIndex() == 5 && 
		arSFLabel.find(sh.label().makeUpper()) == -1 && 
		arSFLabel.find(sh.hsbId().makeUpper()) == -1 && 
		arSFLabel.find(sh.material().makeUpper()) == -1 
	){
		arShZn05.append(sh);
	}
} 

Point3d arPtBmRafter[0];
Beam arBmExtra[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	if( 	(arSFBC.find(bm.name("beamcode").token(0).makeUpper()) == -1) && 
		(arSFLabel.find(bm.label().makeUpper()) == -1) && 
		(arSFLabel.find(bm.hsbId().makeUpper()) == -1) && 
		(arSFLabel.find(bm.material().makeUpper()) == -1) )
	{
		String sBmCode = bm.name("beamCode").token(0);
		String sLabel = bm.label();
		if( sBmCode == "&" && sLabel == "STKR" ){
			arBmExtra.append(bm);
		}
		
		if( arNBmTypeRafter.find(bm.type()) == -1 )continue;
		
		Body bdBm = bm.realBody();
		arPtBmRafter.append(bm.realBody().allVertices());
	}
}

//Points ordered in elY direction
Point3d arPtBmRafterY[] = lnElY.orderPoints(arPtBmRafter);
if( arPtBmRafterY.length() == 0 )return;

//Points ordered in elZ direction
Point3d arPtBmRafterZ[] = lnElZ.orderPoints(arPtBmRafter);
if( arPtBmRafterZ.length() == 0 )return;

//Dimension line
Vector3d vxDimLine = _XW;
vxDimLine.transformBy(ps2ms);
vxDimLine.normalize();
Vector3d vyDimLine = _YW;
vyDimLine.transformBy(ps2ms);
vyDimLine.normalize();
DimLine dimLine( arPtBmRafterZ[arPtBmRafterZ.length() - 1] + vzEl * dOffsetDimLine, vxDimLine, vyDimLine);

Point3d arPtDimTile[] = dimLine.collectDimPoints(arShZn05, _kLeft);
Point3d arPtTileY[] = lnElY.orderPoints(arPtDimTile);

arPtDimTile.append(arPtBmRafterY[arPtBmRafterY.length() - 1]);
Line lnDimX(dimLine.ptOrg(), dimLine.vecX());
arPtDimTile = lnDimX.orderPoints(arPtDimTile);

Dim dim(dimLine, arPtDimTile, "<>", "<>", nDisplayModeDelta, nDisplayModeCum);
dim.transformBy(ms2ps);
dim.setReadDirection(-_XW + _YW);
dim.setDeltaOnTop(nDeltaOnTop);
dp.draw(dim);

//Description
Point3d arPtDimTileX[] = Line(csEl.ptOrg(), vxDimLine).orderPoints(arPtDimTile);
Point3d ptTxt = arPtDimTileX[0] - vxDimLine * dOffsetText;
ptTxt += vzEl * vzEl.dotProduct(arPtBmRafterZ[arPtBmRafterZ.length() - 1] + vzEl * dOffsetDimLine - ptTxt);
ptTxt.transformBy(ms2ps);
dp.draw(sDescription, ptTxt, _XW, _YW, -1, 0);

//Extra dimline
DimLine dimLineExtra( arPtBmRafterZ[arPtBmRafterZ.length() - 1] + vzEl * dOffsetDimLineExtra, vxDimLine, vyDimLine);
Point3d arPtBmExtra[] = dimLineExtra.collectDimPoints(arBmExtra, _kRight);

for( int i=0;i<arPtBmExtra.length();i++ ){
	Point3d pt = arPtBmExtra[i];
	
	Point3d arPtDimExtra[0];

	for( int j=0;j<arPtTileY.length();j++ ){
		if( vyEl.dotProduct(arPtTileY[j] - pt) > 0 ){
			arPtDimExtra.append(pt);
			arPtDimExtra.append(arPtTileY[j]);
			break;
		}
	}
	
	if( arPtDimExtra.length() > 1 ){
		Dim dimExtra(dimLineExtra, arPtDimExtra, "<>", "<>", _kDimPar, _kDimNone);
		dimExtra.transformBy(ms2ps);
		dp.draw(dimExtra);
	}
}





#End
#BeginThumbnail




#End
