#Version 8
#BeginDescription
Modified by: Mick Kelly
Date: 29.11.2018  -  version 2.0
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents




/*
V0.14__30 Oct 2017__Increased the top offset
V0.13__25 Oct 2017__WIll take all beams into account. not just modulated studs
V0.12__24 Oct2017__Added a safety when no framing is founc at the top
V0.11__4Mai2017__General TSL to display opening info in element viewport shop drawings
*
* Modified by: Mick Kelly
* date: 29.11.2018
* version 2.0: Name Change to ensure we are not affected by NA changes
*

*/
Unit(1,"inch"); 
String stAlpha = "ABCDEFGHJKMNOPQRSTUVWXYZ";
int arINailerShimTypes[]={ _kSFBottomShim, _kSFTopShim, _kSFLeftShim, _kSFRightShim , _kOpeningWrap };

String arYN[]={T("Yes"),T("No")};
String arSharedRelativeEntity[]={ T("|Viewport|"), T("|Element|")};

int sProp = 0, iProp = 0, dProp = 0;
String stCategory = T("|General|");


PropString sDimStyle(sProp++,_DimStyles,T("|DimStyle|"));
sDimStyle.setCategory(stCategory);

PropDouble dScale(dProp++,1,T("|Output Scale|"));
dScale.setFormat(_kNone);
dScale.setCategory(stCategory);

PropString stRemoveNailer(sProp++,arYN,T("|Exclude Nailer and Shim Material|"),0);
stRemoveNailer.setCategory(stCategory);

//__Data Display
stCategory = T("|Data Display|");
PropDouble dTH(dProp++,U(0),T("|Text Height|"));
dTH.setCategory(stCategory);

String stKeyRO = T("|RO|"), stKeyWidth = T("|Width|"), stKeyHeight = T("|Height|"), stKeyHead = T("|Head|"), stKeySill = T("|Sill|"), stKeyStyle = T("|Style|"), stKeyStdSize = T("|Standard Size Description|"), stKeyModule = T("|Module Name|");

String arItemsToShow[]={ T("|Blank|"), stKeyRO, stKeyWidth, stKeyHeight, stKeyHead, stKeySill, stKeyStyle, stKeyStdSize, stKeyModule};

PropInt iColorData(iProp++, -1, T("|Color|"));
iColorData.setCategory(stCategory);

PropDouble dOpeSizeDisplayInPS(dProp++, U(0), T("|Opening Minimum Size In PS|"));
dOpeSizeDisplayInPS.setDescription(T("|Size required in paper space to have enough room to place text directly in the opening|"));
dOpeSizeDisplayInPS.setCategory(stCategory);

String arStPlacement[]={ T("|Best|"), T("|Horizontal|"), T("|Verical|")};
PropString sPreferedPlacement(sProp++, arStPlacement ,T("|Preffered Placement|"));
sPreferedPlacement.setCategory(stCategory);

PropString sPrefixLine1(sProp++, "RO: " ,T("|Prefix Line|") + " 1");
sPrefixLine1.setCategory(stCategory);

PropString sTextLine1(sProp++, arItemsToShow ,T("|Text Line|") + " 1",1);
sTextLine1.setCategory(stCategory);

PropString sPrefixLine2(sProp++, "Head: " ,T("|Prefix Line|") + " 2");
sPrefixLine2.setCategory(stCategory);

PropString sTextLine2(sProp++, arItemsToShow ,T("|Text Line|") + " 2",4);
sTextLine2.setCategory(stCategory);

PropString sPrefixLine3(sProp++, "Sill: " ,T("|Prefix Line|") + " 3");
sPrefixLine3.setCategory(stCategory);

PropString sTextLine3(sProp++, arItemsToShow ,T("|Text Line|") + " 3",5);
sTextLine3.setCategory(stCategory);

PropString sPrefixLine4(sProp++, "" ,T("|Prefix Line|") + " 4");
sPrefixLine4.setCategory(stCategory);

PropString sTextLine4(sProp++, arItemsToShow ,T("|Text Line|") + " 4",0);
sTextLine4.setCategory(stCategory);


//__Horizontal
stCategory = T("|Placement|") + " - " + T("Horizontal|");
String arStPlacementHorizontal[] = { T("|Top|"), T("|Bottom|")};
int arIPlacementHorizontal[] = { 1,-1};

PropString stPlacementHorizontal(sProp++, arStPlacementHorizontal  ,T("|Location|"));
stPlacementHorizontal.setCategory(stCategory);

String arStHorizontalGrowth[]={ T("|Left to Right|"), T("|Right to Left|")};
PropString stHorizontalGrowth(sProp++, arStHorizontalGrowth  ,T("|Growth|"));
stHorizontalGrowth.setCategory(stCategory);

PropString stHorizontalRelative(sProp++, arSharedRelativeEntity  ,T("|Relative to|"));
stHorizontalRelative.setCategory(stCategory);

PropDouble dOffsetHorizontal(dProp++,U(0),T("|Offset|"));
dOffsetHorizontal.setCategory(stCategory);

PropDouble dOffsetHorizontalInLine(dProp++,U(0),T("|Offset InLine|"));
dOffsetHorizontalInLine.setCategory(stCategory);

//__Vertical
stCategory = T("|Placement|") + " - " + T("Verical|");
String arStPlacementVertical[] = { T("|Left|"), T("|Right|")};
int arIPlacementVertical[] = { -1,1};

PropString stPlacementVertical(sProp++, arStPlacementVertical  ,T("|Location|") + " ");
stPlacementVertical.setCategory(stCategory);

String arStVerticalGrowth[]={ T("|Top to Bottom|"), T("|Bottom to Top|")};
PropString stVerticalGrowth(sProp++, arStVerticalGrowth  ,T("|Growth|") + " ");
stVerticalGrowth.setCategory(stCategory);

PropString stVerticalRelative(sProp++, arSharedRelativeEntity  ,T("|Relative to|") + " ");
stVerticalRelative.setCategory(stCategory);

PropDouble dOffsetVertical(dProp++,U(0),T("|Offset|")+ " ");
dOffsetVertical.setCategory(stCategory);

PropDouble dOffsetVerticalInLine(dProp++,U(0),T("|InLine Offset|")+ " ");
dOffsetVerticalInLine.setCategory(stCategory);

stCategory = T("|Other|");






if (_bOnInsert) 
{
	if(insertCycleCount() > 1)eraseInstance();
	
	Viewport vp = getViewport("|Select a viewport|"); // select viewport
	_Viewport.append(vp);
	
	showDialog();

	return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(-1); // use color red
dp.dimStyle(sDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight
if(dTH > U(0))dp.textHeight(dTH);

if (_bOnDebug) {
  // draw the scriptname at insert point
  dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

//Get viewdata
ViewData vd = vp.viewData();

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
CoordSys csVd = vd.coordSysPS();
Element el = vp.element();
Plane pnEl(el.ptOrg(), el.vecZ());


//Store grips only when edited
if(_kNameLastChangedProp.left(4) == "_PtG")
{
	Map mpPoints;
	for(int i=0;i<_PtG.length();i++)
	{
		mpPoints.appendDouble("mpPt" + i + "\\dx", _PtG[i].X());
		mpPoints.appendDouble("mpPt" + i + "\\dy", _PtG[i].Y());
	}
	_Map.setMap("mpGrips\\" + el.handle(), mpPoints);
}


//__context commands
String stResetGripsForWall = T("|Reset Default For Current Wall|");
String stResetGripsForAllWalls = T("|Reset Default For All Walls|");

addRecalcTrigger(_kContext, stResetGripsForWall);
addRecalcTrigger(_kContext, stResetGripsForAllWalls);

if(_kExecuteKey == stResetGripsForWall)
{
	_Map.removeAt("mpGrips\\" + el.handle(), true);
}

if(_kExecuteKey == stResetGripsForAllWalls)
{
	_Map.removeAt("mpGrips" , true);
}


double dRowOffset = dTH*1.75;
double dScaleTextLength = dTH/dp.textHeightForStyle("X", sDimStyle);
if(dTH == U(0))
{
	dScaleTextLength = 1;
	dRowOffset = dp.textHeightForStyle("X", sDimStyle)*1.75;
}

int iQtyRows = 0;
if(sTextLine1 != arItemsToShow[0])iQtyRows ++;
if(sTextLine2 != arItemsToShow[0])iQtyRows ++;
if(sTextLine3 != arItemsToShow[0])iQtyRows ++;
if(sTextLine4 != arItemsToShow[0])iQtyRows ++;

Beam arBm[]=el.beam();


if(arBm.length() == 0)return;


//Put all Ope in array
Opening arOp[] = el.opening(); // collect all openings // include the opening gaps
int arBDisplay[arOp.length()];
Point3d arPtText[arOp.length()];
PLine arPlOpeShapes[arOp.length()];
String arStTag[arOp.length()];
String arStRO[arOp.length()];
double arDHead[arOp.length()];
double arDSill[arOp.length()];
double arDWidth[arOp.length()];
double arDHeight[arOp.length()];
String arStStyle[arOp.length()];
String arStStandardSizeDescription[arOp.length()];
Map arMpModules[arOp.length()];

//Keyed data
Map arMpKeyedData[arOp.length()];
int bHasNothingAtTop = false;
//__Do a first pass to set some items
for (int i=0; i<arOp.length(); i++) 
{
	arBDisplay[i] = 1;
	arPtText[i] = vp.ptCenPS();
	arStTag[i] = stAlpha.getAt((i/stAlpha.length() *stAlpha.length())+i);
	arStStandardSizeDescription[i] = arOp[i].standardSizeNameInUse();
	
	double dw = arOp[i].widthRough();
	double dh = arOp[i].heightRough();
	arStRO[i] =String().formatUnit(dw*dScale, sDimStyle) +  "x" + String().formatUnit(dh*dScale, sDimStyle);
	arDWidth[i] = dw*dScale;
	arDHeight[i] = dh*dScale;
	arDSill[i] = arOp[i].sillHeight()*dScale;
	arDHead[i] = arOp[i].headHeight()*dScale;
	
	
	OpeningSF opSF = (OpeningSF)arOp[i];
	if(opSF.bIsValid())
	{
		arStStyle[i] = opSF.styleNameSF();
	}
	
	PLine plOp= arOp[i].plShape();

	//place on face of wall
	double dMovePl=el.vecZ().dotProduct(el.ptOrg()-plOp.ptStart());
	plOp.transformBy(el.vecZ()*dMovePl);
	
	arPlOpeShapes[i] = plOp;
	
	// create body to find beams
	Body bdOp(plOp,el.vecZ()*U(48),0);
	Vector3d arVTransform[]={ el.vecY(), -el.vecY(), el.vecX(), -el.vecX()};
	
	Map mpModules;
	//String arModules[0];
	for(int b=0;b<arVTransform.length();b++)
	{
		Body bd = bdOp;
		bd.transformBy(arVTransform[b] * U(4));

		for(int j=0;j<arBm.length();j++)
		{
			String stMod = arBm[j].module();
			int iFind = stMod.find("~",0);
			if(iFind > -1)stMod = stMod.left(iFind);
			
			//if(stMod == "")continue;
			if(arBm[j].envelopeBody().hasIntersection(bd))
			{
				if(!mpModules.hasMap(stMod))mpModules.appendInt(stMod + "\\bModule",1);
				
				
				Body bd = arBm[i].envelopeBody();
				bd.transformBy(ms2ps);
				bd.vis(3);
				//only take first
				break;
			}
		}
		if(b == 0 && mpModules.length() == 0)
		{ 
			bHasNothingAtTop = true;
		}
	}
	arMpModules[i] = mpModules;
}

//Collect opening data
//Work on individual Openning
for (int i=0; i<arOp.length(); i++) 
{
	//skip in necessary
	if(arBDisplay[i] == 0)continue;
	
	Opening op = arOp[i]; 
	PLine plOp= arPlOpeShapes[i];
	
	//create ope
	PlaneProfile ppOp(plOp);
	ppOp.shrink(U(-0.25));
	
	//see if it touched another ope
	for (int j=0; j<arOp.length(); j++) {
		if(j==i)continue;
		PLine plOp2= arPlOpeShapes[j];
		PlaneProfile ppOp2(plOp2);
		ppOp2.shrink(U(-0.25));
		
		PLine arPl1[]=ppOp.allRings();
		PLine arPl2[]=ppOp2.allRings();	
		
		if(arPl1.length()*arPl2.length()==0)continue;
		
		Body bdOp1(arPl1[0],el.vecZ()*U(20),0);
		Body bdOp2(arPl2[0],el.vecZ()*U(20),0);
		
		if(bdOp1.hasIntersection(bdOp2))
		{
			ppOp.unionWith(ppOp2);
			
			//reset new data
			PLine arPlNew[]=ppOp.allRings();
			plOp=arPlNew[0];
			arPlOpeShapes[i] = plOp;
			
			//trun this guy off
			arBDisplay[j] = 0;
		}
	}
	
	PlaneProfile ppBkUp=ppOp;
	
	PlaneProfile ppBms;
	int bHasFailed=FALSE;
	
	Beam arBmMod[0];
	for(int j=0;j<arBm.length();j++)
	{
		//items to ignor
		if(stRemoveNailer == arYN[0] && arINailerShimTypes.find(arBm[j].type()) > -1)continue;
		
		//ignor bottom plates
		if(arBm[j].type() == _kSFBottomPlate)continue;
		
		String stModj = arBm[j].module();
		int iFind = stModj.find("~",0);
		if(iFind > -1)stModj = stModj.left(iFind);
		
		//if(arMpModules[i].hasMap(stModj))
		{
			arBmMod.append(arBm[j]);
			
			PlaneProfile ppBm=arBm[j].envelopeBody().extractContactFaceInPlane(pnEl,U(6));
			ppBm.shrink(U(-6));
			
			ppBms.unionWith(ppBm);
			int nTest=ppOp.subtractProfile(ppBm);
			
			if(nTest==0 || ppOp.numRings()==0){
				bHasFailed=TRUE;
				ppOp=ppBkUp;
				break;
			}
			
		}
	}
	//back up again
	
	
	double dShrinkage=U(-6);
	
	if(bHasFailed || bHasNothingAtTop)
	{
		ppOp = ppBkUp;
		dShrinkage=U(.25);
	}
	
	ppBkUp=ppOp;	
	
	//remove bottom of wall
	PLine plRecBase;plRecBase.createRectangle(LineSeg(el.ptOrg()-el.vecX()*U(36),el.ptOrg()+el.vecX()*U(500)-el.vecY()*U(36)),el.vecX(),el.vecY()); ;
	PlaneProfile ppBase(plRecBase);
	ppBase.shrink(dShrinkage);
	int nTest=ppOp.subtractProfile(ppBase);

	if(nTest==0)ppOp=ppBkUp;

	ppOp.shrink(dShrinkage);
	
	if (_bOnDebug)
	{
		PlaneProfile ppShow = ppOp;
		ppShow.transformBy(ms2ps);
		ppShow.vis(2);
	}

	PLine arPlRings[]=ppOp.allRings();	
	
	//get the data
	if(arPlRings.length()>0)
	{	
		PLine pl=arPlRings[0];

		//Do we need to sib the top	
		Point3d arPtPLOp[]=arPlRings[0].vertexPoints(TRUE);
		arPtPLOp=Line(el.ptOrg(),el.vecY()).orderPoints(arPtPLOp);
		
		PLine plRing=pl;
		Point3d arPtV[]=Line(el.ptOrg(),el.vecY()).orderPoints(plRing.vertexPoints(TRUE));
		
		Point3d arPtH[]=Line(el.ptOrg(),el.vecX()).orderPoints(plRing.vertexPoints(TRUE));
		
		double dSill=el.vecY().dotProduct(arPtV[0]-el.ptOrg());
		double dHead=el.vecY().dotProduct(arPtV[arPtV.length()-1]-el.ptOrg());
		double dw = abs(el.vecX().dotProduct(arPtH[arPtH.length()-1]-arPtH[0]));
		double dh = abs(el.vecY().dotProduct(arPtV[arPtV.length()-1]-arPtV[0]));
		
		arStRO[i] =String().formatUnit(dw*dScale, sDimStyle) +  "x" + String().formatUnit(dh*dScale, sDimStyle);
		arDWidth[i] = dw*dScale;
		arDHeight[i] = dh*dScale;
		arDSill[i] = dSill*dScale;
		arDHead[i] = dHead*dScale;
	}
	

	//Center of ope in paper space
	Point3d ptMidOpe;ptMidOpe.setToAverage(plOp.vertexPoints(TRUE));
	ptMidOpe.transformBy(ms2ps);
	arPtText[i] = ptMidOpe;
}

//__Reset tags and populate final data
int iTag = 0;

for (int i=0; i<arOp.length(); i++) 
{
	if(arBDisplay[i])
	{
		arStTag[i] = stAlpha.getAt((iTag/stAlpha.length() *stAlpha.length())+iTag);
		iTag++;
		
	}
	else
	{
		arStTag[i] = "?";
	}
	
	//Set keyed data
	arMpKeyedData[i].setString(stKeyRO, String().formatUnit(arDWidth[i] * dScale, sDimStyle) + "x" + String().formatUnit(arDHeight[i] * dScale, sDimStyle));
	arMpKeyedData[i].setString(stKeyWidth, String().formatUnit(arDWidth[i] * dScale, sDimStyle));
	arMpKeyedData[i].setString(stKeyHeight, String().formatUnit(arDHeight[i] * dScale, sDimStyle));
	arMpKeyedData[i].setString(stKeyHead, String().formatUnit(arDHead[i] * dScale, sDimStyle));
	arMpKeyedData[i].setString(stKeySill, String().formatUnit(arDSill[i] * dScale, sDimStyle));
	arMpKeyedData[i].setString(stKeyStyle, arStStyle[i]);
	arMpKeyedData[i].setString(stKeyStdSize, arStStandardSizeDescription[i]);
	
	
	String stMod;
	for(int m=0;m< arMpModules[i].length();m++)
	{
		stMod+=arMpModules[i].keyAt(m);
		if(m<arMpModules[i].length()-1)stMod +=" // ";
	}
	arMpKeyedData[i].setString(stKeyModule, stMod);
}

//__Figure points
Point3d ptRef = vd.ptCenPS();	
Vector3d vRefTransform = -csVd.vecY();
Map mpGrips = _Map.getMap("mpGrips\\" + el.handle());

if(mpGrips.length() == iTag)
{
	_PtG.setLength(0);
	
	for(int i=0;i<mpGrips.length();i++)
	{
		Map mp = mpGrips.getMap(i);
		_PtG.append(Point3d(mp.getDouble("dx"), mp.getDouble("dy"), U(0)));
	}
}
else
{ 
	_PtG.setLength(0);
	
	int iXFlag = stHorizontalGrowth == arStHorizontalGrowth[0]? -1 : 1;
	int iYFlag = stVerticalGrowth == arStVerticalGrowth[0]? 1 : -1;


	//get extents of element and viewport
	double dwVp = vd.widthPS();
	double dhVp = vd.heightPS();
	
	CoordSys csViewInModel = csVd;
	csViewInModel.transformBy(ps2ms);
	Vector3d vxViewMs = csViewInModel.vecX();
	vxViewMs.normalize();
	Vector3d vyViewMs = csViewInModel.vecY();
	vyViewMs.normalize();
	
	Point3d ptsX[0], ptsY[0];
	GenBeam arGb[] = el.genBeam();
	for(int i=0;i<arGb.length();i++)
	{
		Body bd = arGb[i].envelopeBody();
		
		//bd.transformBy(ms2ps);
		//bd.vis(i);
		ptsX.append(bd.extremeVertices(vxViewMs));
		ptsY.append(bd.extremeVertices(vyViewMs));
	}
	ptsX = Line(ptRef, vxViewMs).orderPoints(ptsX);
	ptsY = Line(ptRef, vyViewMs).orderPoints(ptsY);
	
	double dwEl = vxViewMs.dotProduct(ptsX[ptsX.length()-1] - ptsX[0]) * vd.dScale();
	double dhEl = vyViewMs.dotProduct(ptsY[ptsY.length()-1] - ptsY[0])* vd.dScale();
	
	
	if(sPreferedPlacement == arStPlacement[1] || (sPreferedPlacement == arStPlacement[0] && dwVp-dwEl< dhVp-dhEl ) )
	{
		//horizontal
		double dxMove = dwVp, dyMove = dhVp;
		if(stHorizontalRelative == arSharedRelativeEntity[1])
		{
			ptRef = Line((ptsX[ptsX.length()-1] + ptsX[0])/2,vyViewMs).intersect(Plane((ptsY[ptsY.length()-1] + ptsY[0])/2, vyViewMs), U(0) );
			ptRef.transformBy(ms2ps);
			dxMove = dwEl;
			dyMove = dhEl;
		}
		
		
		ptRef.transformBy(csVd.vecX() * iXFlag * (dxMove /2 + dOffsetHorizontalInLine));
		ptRef.transformBy(csVd.vecY() * arIPlacementHorizontal[arStPlacementHorizontal.find(stPlacementHorizontal)] * (dyMove /2 + dOffsetHorizontal));
		vRefTransform = -csVd.vecX() * iXFlag;
		
	}
	else
	{
		//vertical
		double dxMove = dwVp, dyMove = dhVp;
		if(stVerticalRelative == arSharedRelativeEntity[1])
		{
			ptRef = Line((ptsX[ptsX.length()-1] + ptsX[0])/2,vyViewMs).intersect(Plane((ptsY[ptsY.length()-1] + ptsY[0])/2, vyViewMs), U(0) );
			ptRef.transformBy(ms2ps);
			dxMove = dwEl;
			dyMove = dhEl;
		}
		
		ptRef.transformBy(csVd.vecX() * arIPlacementVertical[arStPlacementVertical.find(stPlacementVertical)] * (dxMove /2 + dOffsetVertical));
		ptRef.transformBy(csVd.vecY() * iYFlag * (dyMove /2 + dOffsetVerticalInLine) );	
		vRefTransform = -csVd.vecY() * iYFlag;
	}
}



if(_bOnDebug)
{ 
	ptRef.vis();
	vRefTransform.vis(ptRef,5);
	
	PLine pl;
	pl.createCircle(ptRef, csVd.vecZ(), U(2));
	dp.draw(pl);
}

//Display for each opening
for(int i=0;i<arOp.length();i++)
{
	if(!arBDisplay[i])continue;
	
	Map mpKeyedData = arMpKeyedData[i];
	Point3d ptTags[0];
	
	String stLn1,stLn2,stLn3,stLn4;
	double dLengthTextMax;
	
	stLn1 = sPrefixLine1 + mpKeyedData.getString(sTextLine1);
	double dLT = dp.textLengthForStyle(stLn1, sDimStyle) * dScaleTextLength;
	if(dLT > dLengthTextMax)dLengthTextMax = dLT;
	
	stLn2 = sPrefixLine2 + mpKeyedData.getString(sTextLine2);
	dLT = dp.textLengthForStyle(stLn2, sDimStyle) * dScaleTextLength;
	if(dLT > dLengthTextMax)dLengthTextMax = dLT;
	
	stLn3 = sPrefixLine3 + mpKeyedData.getString(sTextLine3);
	dLT = dp.textLengthForStyle(stLn3, sDimStyle) * dScaleTextLength;
	if(dLT > dLengthTextMax)dLengthTextMax = dLT;

	stLn4 = sPrefixLine4 + mpKeyedData.getString(sTextLine4);
	dLT = dp.textLengthForStyle(stLn4, sDimStyle) * dScaleTextLength;
	if(dLT > dLengthTextMax)dLengthTextMax = dLT;
	
	Point3d ptText = arPtText[i];
	ptText.transformBy(- csVd.vecX() * dLengthTextMax/2);
	ptText.transformBy(csVd.vecY() * dRowOffset * iQtyRows);
	
	
	int bOpeningBigEnough = false;
	double dhPS = arDHeight[i]*vd.dScale();
	double dwPS = arDWidth[i]*vd.dScale();
	if(dhPS > dOpeSizeDisplayInPS && dwPS>dOpeSizeDisplayInPS && dOpeSizeDisplayInPS > U(0))
	{
		bOpeningBigEnough = true;
	}
	
	if(_PtG.length()-1 >= i)ptText = _PtG[i];
	else
	{
		if(bOpeningBigEnough)
		{ 
			_PtG.append(ptText);
		}
		else
		{
			//opening too small so we put off to the side
			_PtG.append(ptRef);
			ptText = ptRef;
			if(vRefTransform.isParallelTo(csVd.vecX()))
			{
				ptRef.transformBy(vRefTransform * 1.5 * dLengthTextMax);
			}
			else
			{ 
				ptRef.transformBy(vRefTransform * 2 * iQtyRows * dRowOffset);
			}
		}
	}
	ptText.vis(3);
	
	ptTags.append(ptText - csVd.vecX() * 1.5 * dRowOffset );
	if(!bOpeningBigEnough)ptTags.append(arPtText[i]);
	
	if(stLn1.length() > 0)
	{
		dp.draw(stLn1 , ptText, csVd.vecX(), csVd.vecY(), 1,1);
		ptText.transformBy(-csVd.vecY() * dRowOffset);
	}
	if(stLn2.length() > 0)
	{
		dp.draw(stLn2 , ptText, csVd.vecX(), csVd.vecY(), 1,1);
		ptText.transformBy(-csVd.vecY() * dRowOffset);
	}
	if(stLn3.length() > 0)
	{
		dp.draw(stLn3 , ptText, csVd.vecX(), csVd.vecY(), 1,1);
		ptText.transformBy(-csVd.vecY() * dRowOffset);
	}
	if(stLn4.length() > 0)
	{
		dp.draw(stLn4 , ptText, csVd.vecX(), csVd.vecY(), 1,1);
		ptText.transformBy(-csVd.vecY() * dRowOffset);
	}
	
	for(int t=0;t<ptTags.length();t++)
	{
		dp.draw(arStTag[i] , ptTags[t], csVd.vecX(), csVd.vecY(), 0,0);
		
		PLine plTag;
		int iNumSides = 6;
		double dAngleGo = 360/6;
		Vector3d vOff = csVd.vecX();
		CoordSys csRotate;
		csRotate.setToRotation(dAngleGo, csVd.vecZ(), ptTags[t]);
		
		for(int itag=0;itag<iNumSides;itag++)
		{
			plTag.addVertex(ptTags[t] + vOff * dRowOffset);
			vOff.transformBy(csRotate);
		}
		plTag.close();
		dp.draw(plTag);
	}
	
	
}

/*
//Work on individual Openning
for (int i=0; i<arOpenings.length(); i++) 
{
	String arItemValues[arItemsToShow.length()];
  //Unit correction
  Point3d pto(0,0,0);
  double dUnderWall = abs(_ZW.dotProduct(pto-el.ptOrg()));
  Opening op = arOpenings[i]; 
  PLine plOp= op.plShape();plOp.transformBy(ms2ps);plOp.vis(1);
  Point3d pt1 = plOp.ptStart();
  Point3d pt2 = plOp.ptMid();pt2.vis(2);
  Vector3d vPLine= pt2-pt1;
  PLine pOp(pt1,pt2);
  Point3d ptMidOpe = pOp.ptMid().projectPoint(pnFlat,U(0));ptMidOpe.vis(6);

  OpeningSF ope = (OpeningSF) op;

//Finding gaps of opening
  double dOffsetTop= U(0),dOffsetBottom=U(0),dOffsetSide=U(0);
  if(ope.bIsValid()){
	dOffsetTop=ope.dGapTop();
	dOffsetBottom = ope.dGapBottom();
	dOffsetSide= ope.dGapSide();
}
//Finding width, height, Sill Height , Head Heigth
  double dOpeWidth = ope.width(); 
  double dOpeHeigth = ope.height();
  double dOpeWidthR = ope.widthRough(); 
  double dOpeHeigthR = ope.heightRough();
  double dHead = ope.headHeight();

 double dSill=abs(dHead-dOpeHeigth);
  //double dSill = abs(ope.sillHeight());
 

if(stRemoveNailer == arYN[0]){
	Map mpX=ope.subMapX("mpFramingData");
	if(mpX.hasMap("mpWoodNailer")){
		Map mp=mpX.getMap("mpWoodNailer");
		double dSize=U(0);
		if(mp.getString("stWoodNailer") == "7/16")dSize=U(0.4375);
		else if(mp.getString("stWoodNailer") == "1/2")dSize=U(0.5);
		else if(mp.getString("stWoodNailer") == "5/8")dSize=U(0.625);
		else if(mp.getString("stWoodNailer") == "3/4")dSize=U(0.75);
		else if(mp.getString("stWoodNailer") == "1-1/2")dSize=U(1.5);
		
		dOpeWidth+=(2*dSize);
		dOpeHeigth+=(2*dSize);
		dHead+=dSize;
		dSill-=dSize;
	}
}



 
//Display Sill Heigth
  //double d11 = dSill-dOffsetBottom;
  double d11 = dSill-dUnderWall;
  String st1; st1.formatUnit(d11*dmm,sDimLayout);
  //dp.draw("Sill: "+st1,pt11,_XW,_YW,-1,0);
//Display Head Heigth
  double d22 = dHead+dOffsetTop-dUnderWall;
  String st2; st2.formatUnit(d22*dmm,sDimLayout);

//Display Ope Size
  String st3; st3.formatUnit(dOpeWidth*dmm,sDimLayout);
  String st4; st4.formatUnit(dOpeHeigth*dmm,sDimLayout);

//Display RO
  double d33 = dOpeWidthR+(2*dOffsetSide);
  //double d44 = dOpeHeigth+dOffsetTop+dOffsetBottom;
  double d44 = dOpeHeigthR+dOffsetTop;
  String st5; st5.formatUnit(d33*dmm,sDimLayout);
  String st6; st6.formatUnit(d44*dmm,sDimLayout);

Vector3d vReadY=_YW;
Vector3d vReadX=_XW;
if(dOpeWidth<U(35)){
	vReadX=_YW;
	vReadY=-_XW;
}

  Point3d pt11 = ptMidOpe -dOffsetText*vReadY; 
  Point3d pt22 = ptMidOpe +dOffsetText*vReadY; 
Point3d pt33 = ptMidOpe +2*dOffsetText*vReadY; 
//Place all text
  if (pSill=="Yes"){
    dp.draw("Sill: "+st1,pt11,vReadX,vReadY,0,0);
  }
  if (pHead=="Yes"){
    dp.draw("Head: "+st2,pt22,vReadX,vReadY,0,0);
  }
  if (pSize=="Yes"){
    dp.draw(st3+"x"+st4,ptMidOpe,vReadX,vReadY,0,0);
  }
  if (pRO=="Yes"){
    dp.draw("RO: "+st5+"x"+st6,pt33,vReadX,vReadY,0,0);
  }
}












#End
#BeginThumbnail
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
08U3BG=(?11106%%%%`'_V9FG
`









#End