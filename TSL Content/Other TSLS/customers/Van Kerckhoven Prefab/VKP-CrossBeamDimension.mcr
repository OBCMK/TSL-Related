#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
08.12.2009  -  version 1.02

























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Draw a dimension line for the supporting cross beams
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.02" date="08.12.2009"></version>

/// <history>
/// AS - 1.00 - 27.01.2009	- Pilot version
/// AS - 1.01 - 09.03.2009	- Add KNSL as bottom beam
/// AS - 1.02 - 08.12.2009	- Add filters
/// </history>


Unit (1,"mm");//script uses mm

//Select dimstyle
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

PropDouble dOffsetDimLine(0, U(100), T("|Offset dimension line|"));
PropDouble dOffsetText(1, U(100), T("|Offset text|"));

PropString sDescription(1, "REGELS", T("|Description|"));

// filter beams with beamcode
PropString sFilterBC(2,"",T("Filter beams with beamcode"));

// filter GenBeams with label
PropString sFilterLabel(3,"",T("Filter beams/sheets with label/material"));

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

//resolve properties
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

//Rafter types
int arNBmTypeRafter[] = {
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};
//Rafterpoints
Point3d arPtBmRafter[0];

//All beams
Beam arBm[] = el.beam();

//Beams to dimension
Beam arBmTop[0];
Beam arBmBottom[0];

String arSLabelBottom[] = {
	"STKR", 
	"KNSL"
};

//Find relavant beams
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	if( 	(arSFBC.find(bm.name("beamcode").token(0).makeUpper()) == -1) && 
		(arSFLabel.find(bm.label().makeUpper()) == -1) && 
		(arSFLabel.find(bm.hsbId().makeUpper()) == -1) && 
		(arSFLabel.find(bm.material().makeUpper()) == -1) )
	{
		String sBmCode = bm.name("beamCode").token(0);
		String sLabel = bm.label();
		if( sBmCode == "&" && sLabel == "SCHR" ){
			arBmTop.append(bm);
		}
		if( sBmCode == "&" && arSLabelBottom.find(sLabel) != -1  ){
			arBmBottom.append(bm);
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
DimLine dimLine( arPtBmRafterZ[0] - vzEl * dOffsetDimLine, vxDimLine, vyDimLine);

Point3d arPtDimCrossBeam[] = dimLine.collectDimPoints(arBmTop, _kLeft);
arPtDimCrossBeam.append(dimLine.collectDimPoints(arBmBottom, _kRight));

Point3d arPtDimCrossBeamY[] = lnElY.orderPoints(arPtDimCrossBeam);

arPtDimCrossBeam.append(arPtBmRafterY[0]);
arPtDimCrossBeam.append(arPtBmRafterY[arPtBmRafterY.length() - 1]);

Dim dim(dimLine, arPtDimCrossBeam, "<>", "<>", _kDimPar, _kDimNone);
dim.transformBy(ms2ps);
dp.draw(dim);

//Description
Point3d arPtDimCrossBeamXDim[] = Line(csEl.ptOrg(), vxDimLine).orderPoints(arPtDimCrossBeam);
Point3d ptTxt = arPtDimCrossBeamXDim[0] - vxDimLine * dOffsetText;
ptTxt += vzEl * vzEl.dotProduct(arPtBmRafterZ[0] - vzEl * dOffsetDimLine - ptTxt);
ptTxt.transformBy(ms2ps);
dp.draw(sDescription, ptTxt, _XW, _YW, -1, 0);



#End
#BeginThumbnail



#End
