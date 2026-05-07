#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
06.04.2010  -  version 1.0









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl shows some hieght symbols
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.0" date="06.04.2010"></version>

/// <history>
/// 0.01	- 19.05.2008 -	Pilot version
/// 1.00	- 06.04.2010 - 	Remove blue line as height position
/// </hsitory>

Unit(1,"mm"); // script uses mm
double dEps = U(0.05);

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));

//Used to set the dimensioning layout.
PropString sDimLayout(0,_DimStyles,"Dimension layout");

// filter beams with beamcode
PropString sFilterBC(1,"",T("Filter beams with beamcode"));
String sFBC = sFilterBC + ";";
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
	
	arSFBC.append(sTokenBC);
}

// filter GenBeams with label
PropString sFilterLabel(2,"",T("Filter beams with label"));
String sFLabel = sFilterLabel + ";";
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

if (_bOnInsert) {
	Viewport vp = getViewport(T("Select a viewport.")); // select viewport
	_Viewport.append(vp);

	showDialogOnce();
	return;
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
CoordSys csEl = el.coordSys();

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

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
Vector3d vyps = vy; vyps.transformBy(ms2ps);
Vector3d vzps = vz; vzps.transformBy(ms2ps);

Beam arBmAll[] = el.beam();
Beam arBm[0];
Point3d arPtBm[0];
for(int i=0; i<arBmAll.length(); i++){
	Beam bm = arBmAll[i];
	String sBmCode = bm.name("beamcode").token(0);
	sBmCode.trimLeft();
	sBmCode.trimRight();
	if( arSFBC.find( sBmCode ) != -1 )continue;
	if( arSFLabel.find( bm.label() ) != -1 )continue;
	
	arBm.append(bm);	
	
	Body bd = bm.realBody();
	Point3d arPt[] = bd.allVertices();
	arPtBm.append(arPt);
}

//Lines to order points
Line lnMsX(el.ptOrg(), vx);
Line lnMsY(el.ptOrg(), vy);

Point3d arPtBmX[] = lnMsX.orderPoints(arPtBm);
Point3d arPtBmY[] = lnMsY.orderPoints(arPtBm);

if( arPtBmX.length() < 1 || arPtBmY.length() < 1 ){
	return;
}

Point3d ptBR = arPtBmX[arPtBmX.length() - 1];
Point3d ptTR = ptBR + vy * vy.dotProduct(arPtBmY[arPtBmY.length() - 1] - ptBR);
ptBR += vy * vy.dotProduct(arPtBmY[0] - ptBR);
//extreme points calculated

//Fill array with points for calculation of floorheight.
Point3d arPtHeights[0];
arPtHeights.append(ptBR);
arPtHeights.append(ptTR);

Beam arBmBottom[0];
int arBmOpeningBottom[0];
Beam arBmTop[0];
int arBmOpeningTop[0];

Point3d arPtPeilmaat[0];
for(int i=0; i<arBm.length(); i++){
  Beam bm = arBm[i];
  String sBmCode = bm.name("beamcode").token(0);
  sBmCode.trimLeft();
  sBmCode.trimRight();
  if( arSFBC.find( sBmCode ) != -1 )continue;
  if( arSFLabel.find( bm.label() ) != -1 )continue;

  if( (bm.type() == _kSill) || (sBmCode == "O") ){
    arBmBottom.append(bm);
  }
  else if ( (bm.type() == _kSFTransom)|| (sBmCode == "B") ){
    arBmTop.append(bm);
  }

  for(int j=0; j<arBmBottom.length(); j++){
    Beam bmBot = arBmBottom[j];
    
    arPtPeilmaat.append(bmBot.ptCen()+el.vecY()*(0.5*bmBot.dD(el.vecY())+ U(0)));
  }
  for(int j=0; j<arBmTop.length(); j++){
    Beam bmTop = arBmTop[j];
    
    arPtPeilmaat.append(bmTop.ptCen()-el.vecY()*(0.5*bmTop.dD(el.vecY())+ U(0)));
  }


}


arPtHeights.append(arPtPeilmaat);



//Sort points for floor heights.
Line lnHeights(ptBR, vy);
arPtHeights = lnHeights.projectPoints(arPtHeights);
arPtHeights = lnHeights.orderPoints(arPtHeights);






//Distance to element. 
double dDimLeft = dDimOff;
//Distance to element. 
double dDimBottom = dDimOff;

//Place element height dimensions
double dTextHeight = dp.textHeightForStyle("Textheight", sDimLayout);
double dTextLength = dp.textLengthForStyle(el.dFloorGroupHeight() + "+", sDimLayout);
for(int i=0;i<arPtHeights.length();i++){
  Point3d ptHeight = arPtHeights[i] + vx * dDimOff;
  double dFloorGroupH = el.ptOrg().Z() + vy.dotProduct(ptHeight - el.ptOrg());
  ptHeight.transformBy(ms2ps);
  Point3d ptPoly = ptHeight + _YW * 2 * dTextHeight;
  PLine plDimFloorH(_ZW);
  plDimFloorH.addVertex(ptPoly);
  plDimFloorH.addVertex(ptPoly - _YW * 2 * dTextHeight);
  plDimFloorH.addVertex(ptPoly - _YW * dTextHeight - _XW * dTextHeight);
  plDimFloorH.addVertex(ptPoly - _YW * dTextHeight + _XW * dTextLength);
  dp.draw(plDimFloorH);
  PLine plFloorH(ptHeight - _XW * dTextHeight, ptHeight + _XW * dTextLength);
  dp.draw(plFloorH);
  String sSign = "+";
  if(dFloorGroupH < 0) sSign = "-";
  String sFloorGroupH;
  sFloorGroupH.formatUnit(abs(dFloorGroupH),2,0);
  dp.draw(sFloorGroupH+sSign , ptPoly + _YW * 0.25 * dTextHeight + _XW * 0.25 * dTextHeight , _XW, _YW, 1,-1);
}

if(_bOnDebug){
  GenBeam arGBm[] = el.genBeam();
  Display dp(-1);
  for(int i=0;i<arBm.length();i++){
    Beam gBm = arBm[i];
    dp.color(gBm.color());
    Body bd(gBm.realBody());
    bd.transformBy(ms2ps);
    dp.draw(bd);
  }
}

;









#End
#BeginThumbnail










#End
