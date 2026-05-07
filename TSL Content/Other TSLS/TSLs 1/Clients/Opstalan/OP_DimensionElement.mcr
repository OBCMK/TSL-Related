#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
01.07.2009  -  version 1.0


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
/// Dimensions elements in a shopdraw view. Also dimensions combined elements
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="01.07.2009"></version>

/// <history>
/// AS - 1.00 - 01.07.2009 - Pilot version
/// </history>


double dEps = Unit(.01,"mm"); // script uses mm
int bDebug = 0;//1 = show info

//Space
String sPaperSpace = T("|Paper space|");
String sShopdrawSpace = T("|Shopdraw multipage|");
String sArSpace[] = {sPaperSpace , sShopdrawSpace };
PropString sSpace(0,sArSpace,T("|Drawing space|"));


//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));

PropDouble dTextOff(1,U(100),T("Distance text"));

//Used to set the side of the text.
String sArDeltaOnTop[]={T("Above"),T("Below")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(1,sArDeltaOnTop,T("Side of delta dimensioning"),0);
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];
 
String sArTextSide[]={T("Left"),T("Right")};
int nArTextSide[]={1,-1};
PropString sTextSide(2,sArTextSide,T("Side of dimensioning text"),0);
int nTextSide = nArTextSide[sArTextSide.find(sTextSide,0)];

String sArStartDim[]={T("Left"),T("Right")};
int nArStartDim[]={1,-1};
PropString sStartDim(3,sArStartDim,T("Start dimensionsing"));
int nStartDim = nArStartDim[sArStartDim.find(sStartDim,0)];

//Used to set the dimension style
String sArDimStyle[] =	{	T("Delta perpendicular"),
							T("Delta parallel"),
							T("Cummulative perpendicular"),
							T("Cummalative parallel"),
							T("Both perpendicular"),
							T("Both parallel"),
							T("Delta parallel, Cummalative perpendicular"),
							T("Delta perpendicular, Cummalative parallel")
						};
PropString sDimStyle(4,sArDimStyle,T("Dimension style"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

//Used to set the dimensioning layout.
PropString sDimLayout(5,_DimStyles,"Dimension layout",0);

String sArTrueFalse[] = {T("Yes"), T("No")};
int nArTrueFalse[] = {TRUE, FALSE};
PropString sExtLines(6,sArTrueFalse,T("Place extension lines"),1);
int nExtLines = nArTrueFalse[sArTrueFalse.find(sExtLines,0)];

int nDimColorDim = 1;

if (_bOnInsert) {
	if (insertCycleCount()>1) { eraseInstance(); return; } // only insert once
	showDialog();
	_Pt0 = getPoint(T("|Select location|")); // select point

	
	if (sSpace==sPaperSpace){
		Viewport vp = getViewport(T("|Select the viewport|")); // select viewport
		_Viewport.append(vp);
	}
	else if (sSpace==sShopdrawSpace){
		Entity ent = getShopDrawView(T("|Select the view entity|")); // select ShopDrawView
		_Entity.append(ent);
	}
	return;
}

// determine the space type depending on the contents of _Entity[0] and _Viewport[0]
if (_Viewport.length()>0)
	sSpace.set(sPaperSpace);
else if (_Entity.length()>0 && _Entity[0].bIsKindOf(ShopDrawView()))
		sSpace.set(sShopdrawSpace);
else {
	eraseInstance(); // this Tsl not allowed to be appended to model space
	return;
}
sSpace.setReadOnly(TRUE);

//Find the transformations ms2ps and ps2ms
int bError = 0; // 0 means FALSE = no error
// set of variables that change depending on the type of space
CoordSys ms2ps; // default to identity transformation
Element elMain;
if (sSpace==sShopdrawSpace){
	ShopDrawView sv;
	if (_Entity.length()>0) sv = (ShopDrawView)_Entity[0];
	if (!bError && !sv.bIsValid()) bError = 1;
	// interprete the list of ViewData in my _Map
	ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
	int nIndFound = ViewData().findDataForViewport(arViewData, sv);// find the viewData for my view
	if (!bError && nIndFound<0) bError = 2; // no viewData found
	if (!bError) {
		ViewData vwData = arViewData[nIndFound];
		ms2ps = vwData.coordSys(); // transformation to view
		Entity arEnt[] = vwData.showSetDefineEntities();
		
		for( int i=0;i<arEnt.length();i++ ){
			Entity ent = arEnt[i];
			Element elInView = (Element)ent;
			if( elInView.bIsValid() ){
				elMain = elInView;
				break;
			}
		}
	}
}
// If it is a viewport
else if (sSpace==sPaperSpace){
	//Is there a viewport selected?
	if (!bError && _Viewport.length()==0) bError = 3;
	
	//get the selected viewport
	if (!bError) {
		Viewport vp = _Viewport[0];
		ms2ps = vp.coordSys();
	}
}
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

//Main element coordsys
CoordSys csMain = elMain.coordSys();
Point3d ptMain = csMain.ptOrg();
Vector3d vxMain = csMain.vecX();
Vector3d vyMain = csMain.vecY();
Vector3d vzMain = csMain.vecZ();

//Lines to order
Line lnMainX(ptMain, vxMain);
Line lnMainY(ptMain, vyMain);

//Find single elements (in case its a multi-element)
//Element number
String sElNumber = elMain.number();
//Single elements
Element arElSingle[] = {elMain};
CoordSys arCsSingle[] = {csMain};
if( sElNumber.token(0, "-") == "ME" || sElNumber.token(0, "-") == "CMB"){
	TslInst arTsl[] = elMain.tslInst();
	Element arSubElements[0];
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
//		reportNotice(TN("TSL: ")+tsl.scriptName());
		if( tsl.scriptName() == "OP_Cmb-MultiElement" || tsl.scriptName() == "OP_Cmb-Combination"){
			arElSingle.setLength(0);
			arCsSingle.setLength(0);
			
			Map mapTsl = tsl.map();
			for( int j=0;j<mapTsl.length();j++ ){
				if( !mapTsl.hasMap(j) )continue;
				
				//Map with subelement information
				Map mapSubElement = mapTsl.getMap(j);
				
				//Sub element
				Entity ent = mapSubElement.getEntity("SingleElement");
				if( !ent.bIsValid() )continue;
				arElSingle.append((Element)ent);
			
				//Coordinate system subElement2Main
				Point3d ptSub = mapSubElement.getPoint3d("PtOrg");
				Vector3d vxSub = mapSubElement.getVector3d("VecX");
				Vector3d vySub = mapSubElement.getVector3d("VecY");
				Vector3d vzSub = mapSubElement.getVector3d("VecZ");
				arCsSingle.append(CoordSys(ptSub, vxSub, vySub, vzSub));
			}
		}
	}
}

//Display
Display dpDim(nDimColorDim);
dpDim.lineType("continuous");
dpDim.dimStyle(sDimLayout);

Display dp(-1);
dp.textHeight(U(25));
if( bError == 2 )
	dp.draw(scriptName(), _Pt0, _XW, _YW, 0, 0);

Point3d arPtGBm[0];
for( int e=0;e<arElSingle.length();e++ ){
	Element el = arElSingle[e];
	CoordSys csInMulti = arCsSingle[e];
	Point3d ptInMulti = csInMulti.ptOrg();
	Vector3d vxInMulti = csInMulti.vecX();
	Vector3d vyInMulti = csInMulti.vecY();
	Vector3d vzInMulti = csInMulti.vecZ();
	
	if( bDebug == 1 )
		reportNotice(TN("element ")+(e+1)+ " of "+arElSingle.length() +" with number: "+el.number()) ;
	
	//Coordsys element
	CoordSys csEl = el.coordSys();
	Point3d ptEl = csEl.ptOrg();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	
	if( bDebug == 1 )
		reportNotice(TN("coordsys")+csInMulti);

	//Transformation single to main
	CoordSys csSingle2Main;
	csSingle2Main.setToAlignCoordSys(
		ptEl, vxEl, vyEl, vzEl, 
		ptInMulti, vxInMulti, vyInMulti, vzInMulti
	);
	//Main to single
	CoordSys csMain2Single = csSingle2Main;
	csMain2Single.invert();

	//Lines used to filter points
	Line lnElX(ptEl, vxEl);
	Line lnElY(ptEl, vyEl);
	Line lnElZ(ptEl, vzEl);

	//Get all the points of the genbeams
	GenBeam arGBm[] = el.genBeam();
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		Body bdGBm = gBm.realBody();
		//Transform the body to the main element
		bdGBm.transformBy(csSingle2Main);
		//Get the points
		arPtGBm.append(bdGBm.allVertices());
	}
}

//Projected & ordered lists of points
Point3d arPtGBmX[] = lnMainX.projectPoints(arPtGBm);
arPtGBmX = lnMainX.orderPoints(arPtGBmX);
if( arPtGBmX.length() < 2 ){
	reportMessage(TN("|Not enough points found!|"));
	return;
}

Point3d arPtGBmY[] = lnMainY.projectPoints(arPtGBm);
arPtGBmY = lnMainY.orderPoints(arPtGBmY);
if( arPtGBmY.length() < 2 ){
	reportMessage(TN("|Not enough points found!|"));
	return;
}

//Reference point for dim line
Point3d ptDimLine = arPtGBmX[0] + vyMain * vyMain.dotProduct(arPtGBmY[0] - arPtGBmX[0]);

//Horizontal
//Dimpoints for horizontal dimension line
Point3d arPtDimH[] = {arPtGBmX[0], arPtGBmX[arPtGBmX.length() - 1]};
DimLine dimLineH(ptDimLine - vyMain * dDimOff, vxMain, vyMain);
Dim dimH(dimLineH, arPtDimH, "<>", "<>", nDimStyleDelta, nDimStyleCum);
dimH.setReadDirection(-vxMain + vyMain);
dimH.setDeltaOnTop(nDeltaOnTop);
dimH.transformBy(ms2ps);
dpDim.draw(dimH);

//Vertical
//Dimpoints for horizontal dimension line
Point3d arPtDimV[] = {arPtGBmY[0], arPtGBmY[arPtGBmY.length() - 1]};
DimLine dimLineV(ptDimLine - vxMain * dDimOff, vyMain, -vxMain);
Dim dimV(dimLineV, arPtDimV, "<>", "<>", nDimStyleDelta, nDimStyleCum);
dimV.setReadDirection(-vxMain + vyMain);
dimV.setDeltaOnTop(nDeltaOnTop);
dimV.transformBy(ms2ps);
dpDim.draw(dimV);


#End
#BeginThumbnail

#End
