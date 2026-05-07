#Version 8
#BeginDescription
Labels opening dimensions with display set to show in hsbMake Clients

v1.0_26February2020__Initial release, and happy birthday to me ;-]
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 10
#KeyWords 
#BeginContents
/*
<>--<>--<>--<>--<>--<>--<>--<>____ Craig Colomb _____<>--<>--<>--<>--<>--<>--<>--<>

								craig.colomb@hsbcad.com
                                                       
<>--<>--<>--<>--<>--<>--<>--<>_____  craigcad.us  _____<>--<>--<>--<>--<>--<>--<>--<>

*/

//###################################################################################
//########################## Constants and Properties #########################################

int bIsMetricDwg = U(1, "mm") == 1;

int bInDebug;
if(_bOnDebug) bInDebug = true;
bInDebug = projectSpecial() == "db";

//set properties from map
if(_Map.hasMap("mpProps"))
{
	setPropValuesFromMap(_Map.getMap("mpProps"));
	_Map.removeAt("mpProps", 1);
}

Display dp(-1);
if(bInDebug)
{ 
	PLine plHandle ;
	plHandle.createCircle( _Pt0, _ZW, U(30, "mm") ) ;
	dp.draw( plHandle ) ;
	dp.color( 3 ) ;
	plHandle.createCircle( _Pt0, _ZW, U(40, "mm") ) ;
	dp.draw( plHandle ) ;
}


String stYN[] = { "|Yes|", "|No|"};
String stDisplayUnits[] = { "Decimal Inch", "Fractional Inch", "Ft-inch", "mm"};
String stHorizontalJustifications[] = { T("|Left|"), T("|Center|"), T("|Right|"), T("|None|")};
String stVerticalJustifications[] = { T("|Top|"), T("|Center|"), T("|Bottom|"), T("|None|")};
String stViewDirections[] =	{ T("|Outside|"), T("|Inside|")};
String stTextLocations[] = {T("|None|"), T("|Top Left|"), T("|Top Center|"), T("|Top Right|"),
T("|Middle Left|"), T("|Middle Center|"), T("|Middle Right|"),
T("|Lower Left|"), T("|Lower Center|"), T("|Lower Right|")};

PropString psViewDirection(6, stViewDirections, T("|View Direction|"));
PropString psDimstyle(0, _DimStyles, T("|DimStyle|"));
PropDouble pdTextHeight(0, - 1, T("|Text Height|"));
pdTextHeight.setDescription("0 or less uses DimStyle settings");
PropInt piTextColor(0, 3, T("|Text Color|"));


PropDouble pdHorizontalDimOffset(1, 0, T("|Horizontal Dimension Offset|"));
PropString psHoriontalDimLocation(1, stVerticalJustifications, T("|Horizontal Dimension Location|"));
PropDouble pdVerticalDimOffset(2, 0, T("|Vertical Dimension Offset|"));
PropString psVerticalDimLocation(2, stHorizontalJustifications, T("|Vertical Dimmension Location|"));

PropString psHeaderTextLocation(3, stTextLocations, T("|Header Text Location|"));
PropString psHeaderPrefix(7, "HH: ", T("|Header Prefix|"));
PropString psSillTextLocation(4, stTextLocations, T("|Sill Text Location|"));
PropString psSillPrefix(8, "Sill: ", T("|Sill Prefix|"));
PropDouble pdTextPadding(3, U(5), T("|Text Padding|"));

PropString psDisplayUnits (5, stDisplayUnits, T("|Display Units|"));

PropDouble pdLengthArrow(4, U(10), T("|Arrow Length|"));
PropDouble pdWidthArrow(5, U(6), T("|Arrow Width|"));
PropInt piLineColor(1, 0, T("|Line Color|"));

Display dpText(piTextColor);
dpText.dimStyle(psDimstyle);
if (pdTextHeight > 0) dpText.textHeight(pdTextHeight);
Display dpGraphics(piLineColor);
dpText.showInDxa(true);
dpGraphics.showInDxa(true);

double dConversion = 1;
if(bIsMetricDwg)
{ 
	if (psDisplayUnits != "mm") dConversion = 1/25.4;
}
else
{ 
	if (psDisplayUnits == "mm") dConversion = 25.4;
}

//######################## End Constants and Properties #########################################
//###################################################################################

//region  Insertion & Cloning}
//################################################################
//################################################################

if(_bOnInsert)
{ 
	showDialogOnce();
	
	PrEntity pre("Select Elements", Element());
	Element elSelected[0];
	
	if (pre.go() == _kOk) elSelected = pre.elementSet();
	
	// prepare tsl cloning
	TslInst tslNew;
	Vector3d vecXTsl= _XE;
	Vector3d vecYTsl= _YE;
	GenBeam gbsTsl[] = {};
	Entity entsTsl[2];
	Point3d ptsTsl[] = {};
	int nProps[]={};
	double dProps[]={};
	String sProps[]={};
	Map mpProps = mapWithPropValues();
	Map mapTsl;	
	mapTsl.setMap("mpProps", mpProps);
	String sScriptname = scriptName();
	
	for (int i=0;i<elSelected.length();i++) 
	{ 
		Element el = elSelected[i]; 
		Opening ops[] = el.opening();
		entsTsl[0] = el;
		for (int k=0;k<ops.length();k++) 
		{ 
			Opening op = ops[k]; 
			entsTsl[1] = op;
			tslNew.dbCreate(sScriptname , vecXTsl ,vecYTsl,gbsTsl, entsTsl, ptsTsl, 
			nProps, dProps, sProps,_kModelSpace, mapTsl);	
		}
		
	}				
	eraseInstance();
	return;
}

//################################################################
//################################################################
//   End Insertion & Cloning}
//endregion    

//region  Basic safety check and geometry
//################################################################
//################################################################

Element el = (Element)_Entity[0];
Opening op = (Opening)_Entity[1];
OpeningSF opSF = (OpeningSF)op;

if ( ! el.bIsValid() || ! op.bIsValid())
{ 
	eraseInstance();
	return;
}

assignToElementGroup(el, true, 0, 'I');
CoordSys csOp = op.coordSys();
_Pt0 = csOp.ptOrg();

// Define coordinate system.
Vector3d vZ = el.vecZ() ;
Vector3d vX = el.vecX() ;
Vector3d vY = el.vecY() ;
//__get width
PlaneProfile ppElBase (el.plOutlineWall() );	
LineSeg lsElBase = ppElBase.extentInDir( vZ );
//__useful points
Point3d ptElOrg = el.ptOrg() ;

Point3d ptElMid = lsElBase.ptMid();
//__useful planes

Plane pnElMid(ptElMid, vZ);

Vector3d vRight = vX;
Vector3d vToViewer = vZ;
Vector3d vUp = vY;

if(psViewDirection == stViewDirections[1])
{ 
	vRight = - vX;
	vToViewer = - vZ;
}
double dTopGap = opSF.dGapTop();
double dSideGap = opSF.dGapSide();
double dBottomGap = opSF.dGapBottom();

double dOpDwgHeight = op.height();
double dOpDwgWidth = op.width();
double dOpHeight = (dOpDwgHeight + dTopGap + dBottomGap) * dConversion;
double dOpWidth = (dOpDwgWidth + dSideGap * 2) * dConversion;

PLine plOpEnvelope = op.plShape();
plOpEnvelope.projectPointsToPlane(pnElMid, vZ);
Point3d ptsOp[] = plOpEnvelope.vertexPoints(true);
Line lnToRight (ptsOp[0], vRight);
ptsOp = lnToRight.orderPoints(ptsOp);
Point3d ptLeft = ptsOp.first();
Point3d ptRight = ptsOp.last();
Plane pnLeft (ptLeft, vX);
Plane pnRight(ptRight, vX);

Point3d ptOpCen;
ptOpCen.setToAverage(ptsOp);

Point3d ptsLeft[] = pnLeft.filterClosePoints(ptsOp);
Point3d ptsRight[] = pnRight.filterClosePoints(ptsOp);

Line lnUp(ptsOp[0], vUp);
ptsLeft = lnUp.orderPoints(ptsLeft);
ptsRight = lnUp.orderPoints(ptsRight);
Point3d ptLowerLeft = ptsLeft.first();
Point3d ptUpperLeft = ptsLeft.last();
Point3d ptUpperRight = ptsRight.last();
Point3d ptLowerRight = ptsRight.first();

double dHeaderElev = (abs((ptUpperLeft - ptElOrg).dotProduct(vUp)) + dTopGap) * dConversion;
double dSillElev = (abs((ptLowerLeft - ptElOrg).dotProduct(vUp)) - dBottomGap)* dConversion;

//__default units is mm, handle other cases
String stOpWidth = round(dOpWidth);
String stOpHeight = round(dOpHeight);
String stSillElev = round(dSillElev);
String stHeaderElev =	round(dHeaderElev);
if(psDisplayUnits == stDisplayUnits[0]) 
{ 
	stOpWidth = round(dOpWidth*1000)/1000;
	stOpHeight = round(dOpHeight*1000)/1000;
	stSillElev = round((dSillElev)*1000)/1000;
	stHeaderElev =	round((dHeaderElev)*1000)/1000;
}

if(psDisplayUnits == stDisplayUnits[1]) 
{ 
	stOpWidth = stOpWidth.formatUnit(dOpWidth, 5, 3);
	stOpHeight = stOpHeight.formatUnit(dOpHeight, 5, 3);
	stSillElev = stSillElev.formatUnit(dSillElev, 5, 3);
	stHeaderElev =	stHeaderElev.formatUnit(dHeaderElev, 5, 3);
} 


if(psDisplayUnits == stDisplayUnits[2]) 
{ 
	stOpWidth = stOpWidth.formatUnit(dOpWidth, 4, 3);
	stOpHeight = stOpHeight.formatUnit(dOpHeight, 4, 3);
	stSillElev = stSillElev.formatUnit(dSillElev, 4, 3);
	stHeaderElev =	stHeaderElev.formatUnit(dHeaderElev, 4, 3);
}

String stHeaderText = psHeaderPrefix + stHeaderElev;
String stSillText = psSillPrefix + stSillElev;
//################################################################
//################################################################
//   End Basic safety check and geometry
//endregion  


//region  Draw Text
//################################################################
//################################################################

int bTextHeightOverride = pdTextHeight > 0;
double dHeaderTextHeight = bTextHeightOverride ? pdTextHeight : dpText.textHeightForStyle(stHeaderText, psDimstyle);
double dHeaderTextLength = bTextHeightOverride ? pdTextHeight * .8 * stHeaderText.length() : dpText.textLengthForStyle(stHeaderText, psDimstyle);
double dSillTextHeight = bTextHeightOverride ? pdTextHeight : dpText.textHeightForStyle(stSillText, psDimstyle);
double dSillTextLength = bTextHeightOverride ? pdTextHeight * .8 * stSillText.length() : dpText.textLengthForStyle(stSillText, psDimstyle);
double dDimTextH = dHeaderTextHeight > dSillTextHeight ? dHeaderTextHeight : dSillTextHeight;


int bTextInSameplace = psHeaderTextLocation == psSillTextLocation;
int bTextIsTop, bTextIsLower, bTextIsLeft, bTextIsRight;
Vector3d vVerticalTextAdjust =  vUp * (dDimTextH  + pdTextPadding) ;

//__default case of center uses 0 vectors
Vector3d vHeaderVerticalTextLocate, vHeaderHorizontalTextLocate;
Vector3d vSillVerticalTextLocate, vSillHorizontalTextLocate;

if(psHeaderTextLocation.find("Top", 0) >= 0)
{ 
	vHeaderVerticalTextLocate = vUp * (dOpDwgHeight / 2 - dHeaderTextHeight / 2 - pdTextPadding);
	bTextIsTop = true;
}

if(psHeaderTextLocation.find("Lower", 0) >=0)
{ 
	vHeaderVerticalTextLocate = -vUp * (dOpDwgHeight / 2 - dHeaderTextHeight / 2 - pdTextPadding);	
	bTextIsLower = true;
}

if(psHeaderTextLocation.find("Left", 0) >= 0)
{ 
	vHeaderHorizontalTextLocate = - vRight * (dOpDwgWidth / 2 - dHeaderTextLength / 2 - pdTextPadding);
}

if(psHeaderTextLocation.find("Right", 0) >= 0)
{ 
	vHeaderHorizontalTextLocate = vRight * (dOpDwgWidth / 2 - dHeaderTextLength / 2 - pdTextPadding);
}

if(psSillTextLocation.find("Top", 0) >= 0)
{ 
	vSillVerticalTextLocate = vUp * (dOpDwgHeight / 2 - dSillTextHeight / 2 - pdTextPadding);
}

if(psSillTextLocation.find("Lower", 0) >=0)
{ 
	vSillVerticalTextLocate = -vUp * (dOpDwgHeight / 2 - dSillTextHeight / 2 - pdTextPadding);	
}

if(psSillTextLocation.find("Left", 0) >= 0)
{ 
	vSillHorizontalTextLocate = - vRight * (dOpDwgWidth / 2 - dSillTextLength / 2 - pdTextPadding);
}

if(psSillTextLocation.find("Right", 0) >= 0)
{ 
	vSillHorizontalTextLocate = vRight * (dOpDwgWidth / 2 - dSillTextLength / 2 - pdTextPadding);
}

//__Adjust positions when text is set to same location
if(bTextInSameplace)
{ 
	if(bTextIsTop)
	{ 
		vSillVerticalTextLocate -= vVerticalTextAdjust;
	}
	else if(bTextIsLower)
	{ 
		vHeaderVerticalTextLocate += vVerticalTextAdjust;
	}
	else//__Text is centered
	{ 
		vHeaderVerticalTextLocate += vVerticalTextAdjust / 2;
		vSillVerticalTextLocate -= vVerticalTextAdjust / 2;
	}
}

Point3d ptHeaderText = ptOpCen + vHeaderVerticalTextLocate + vHeaderHorizontalTextLocate;
dpText.draw(stHeaderText, ptHeaderText, vRight, vUp, 0, 0);
Point3d ptSillText = ptOpCen + vSillVerticalTextLocate + vSillHorizontalTextLocate;
dpText.draw(stSillText, ptSillText, vRight, vUp, 0, 0);

//################################################################
//################################################################
//   End Draw Text
//endregion    


//region  Draw Dimensions
//######################################################################################		
//######################################################################################	

Point3d ptHorizontalDimStart = ptLowerLeft;
Point3d ptHorizontalDimEnd = ptLowerRight;
Point3d ptVerticalDimStart = ptLowerLeft;
Point3d ptVerticalDimEnd = ptUpperLeft;

Vector3d vMoveHorizontalDimUp = vUp * pdHorizontalDimOffset;//__case of lower location
Vector3d vMoveVerticalDimOver = vRight * (pdVerticalDimOffset + dDimTextH + pdTextPadding);//__case of left location

if(psHoriontalDimLocation == stVerticalJustifications[0])//__Case of Top location
{ 
	vMoveHorizontalDimUp = vUp * (dOpDwgHeight - pdHorizontalDimOffset - dDimTextH - pdTextPadding);
}

if(psHoriontalDimLocation == stVerticalJustifications[1])//__case of center location
{ 
	vMoveHorizontalDimUp = vUp * dOpDwgHeight / 2;
}

if(psVerticalDimLocation == stHorizontalJustifications[1])//__center location
{ 
	vMoveVerticalDimOver = vRight * dOpDwgWidth / 2;
}

if(psVerticalDimLocation == stHorizontalJustifications[2])//__right location
{ 
	vMoveVerticalDimOver = vRight * (dOpDwgWidth - pdVerticalDimOffset);
}

ptHorizontalDimStart += vMoveHorizontalDimUp;
ptHorizontalDimEnd += vMoveHorizontalDimUp;
ptVerticalDimStart += vMoveVerticalDimOver;
ptVerticalDimEnd += vMoveVerticalDimOver;

//__also account for gaps
ptHorizontalDimEnd += vRight * dSideGap;
ptHorizontalDimStart -= vRight * dSideGap;
ptVerticalDimEnd += vUp * dTopGap;
ptVerticalDimStart -= vUp * dBottomGap;

Point3d ptHorizontalDimText = ptHorizontalDimStart + (ptHorizontalDimEnd - ptHorizontalDimStart) / 2 + vUp * (dDimTextH / 2 + pdTextPadding);
Point3d ptVerticalDimText = ptVerticalDimStart + (ptVerticalDimEnd - ptVerticalDimStart) / 2 - vRight * (dDimTextH / 2 + pdTextPadding);

//__ construct arrays to create and draw arrows, order Left, Right, Up, Down
Point3d ptsArrowPoints[0];
Vector3d vLengthArrows[0];
Vector3d vWidthArrows[0];
int bDoHorizontalDim = psHoriontalDimLocation != stVerticalJustifications.last();
int bDoVerticalDim = psVerticalDimLocation != stHorizontalJustifications.last();

if(bDoHorizontalDim)
{ 
	ptsArrowPoints.append(ptHorizontalDimStart);
	vLengthArrows.append(vRight * pdLengthArrow);
	vWidthArrows.append(vUp * pdWidthArrow);
	
	ptsArrowPoints.append(ptHorizontalDimEnd);
	vLengthArrows.append(-vRight * pdLengthArrow);
	vWidthArrows.append(vUp * pdWidthArrow);
}

if(bDoVerticalDim)
{ 
	ptsArrowPoints.append(ptVerticalDimEnd);
	vLengthArrows.append(-vUp * pdLengthArrow);
	vWidthArrows.append(vRight * pdWidthArrow);
	
	ptsArrowPoints.append(ptVerticalDimStart);
	vLengthArrows.append(vUp * pdLengthArrow);
	vWidthArrows.append(vRight * pdWidthArrow);
}

for(int i=0;i<ptsArrowPoints.length();i++)
{
	Point3d ptTip = ptsArrowPoints[i];
	Vector3d vLength = vLengthArrows[i];
	Vector3d vWidth = vWidthArrows[i];
	
	PLine plArrow(ptTip, ptTip + vLength + vWidth, ptTip + vLength - vWidth, ptTip );
	PlaneProfile ppArrow(plArrow);
	dpGraphics.draw(ppArrow, _kDrawFilled);
	dpGraphics.draw(plArrow);
}

if(bDoHorizontalDim)
{ 
	PLine plDimline(ptHorizontalDimEnd , ptHorizontalDimStart);
	dpGraphics.draw(plDimline);
	dpText.draw(stOpWidth, ptHorizontalDimText, vRight, vUp, 0, 0);
}

if(bDoVerticalDim)
{ 
	PLine plDimline(ptVerticalDimEnd, ptVerticalDimStart);
	dpGraphics.draw(plDimline);
	dpText.draw(stOpHeight, ptVerticalDimText, vUp, -vRight, 0, 0);
}

//######################################################################################
//######################################################################################	
//endregion End Draw Dimensions 			



  
#End
#BeginThumbnail


#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End