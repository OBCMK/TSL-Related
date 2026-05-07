#Version 8
#BeginDescription
Labels opening dimensions with display set to show in hsbMake Clients
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 4
#KeyWords 
#BeginContents
/*
<>--<>--<>--<>--<>--<>--<>--<>____ Craig Colomb _____<>--<>--<>--<>--<>--<>--<>--<>

								craig.colomb@hsbcad.com
                                                       
<>--<>--<>--<>--<>--<>--<>--<>_____  craigcad.us  _____<>--<>--<>--<>--<>--<>--<>--<>
2.3 19/10/2021 Add option for gaps Author: Robert Pol
2.4 19/10/2021 Change for auto update of existing tsls to automatic ignore gaps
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


String stYN[] = { T("|Yes|"), T("|No|")};
String stNY[] = { T("|No|"), T("|Yes|")};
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
PropString psAddGaps (9, stNY, T("|Add Gaps|"));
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

if (_bOnInsert || _bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if(_bOnInsert)
{ 
	if (_kExecuteKey=="")
	showDialog();
	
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
double dTopGap = psAddGaps == T("|Yes|") ? opSF.dGapTop() : 0;
double dSideGap = psAddGaps == T("|Yes|") ? opSF.dGapSide() : 0;
double dBottomGap = psAddGaps == T("|Yes|") ? opSF.dGapBottom() : 0;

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
dpText.draw(stHeaderText, ptHeaderText, vRight, vUp, 0, 6);
Point3d ptSillText = ptOpCen + vSillVerticalTextLocate + vSillHorizontalTextLocate;
dpText.draw(stSillText, ptSillText, vRight, vUp, 0, 6);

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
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
7?[]F7_;W_IV)WU%%%>"?-!1110!__]D`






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
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add option for gaps" />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="3" />
      <str nm="DATE" vl="10/19/2021 4:56:28 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End