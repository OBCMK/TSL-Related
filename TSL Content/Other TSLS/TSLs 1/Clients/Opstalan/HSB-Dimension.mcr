#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//Script uses mm
double dEps = Unit(.01,"mm");

//Space
String sPaperSpace = T("|Paper space|");
String sShopdrawSpace = T("|Shopdraw multipage|");
String sArSpace[] = {sPaperSpace , sShopdrawSpace };
PropString sSpace(0,sArSpace,T("|Drawing space|"));

//Dimension style
String sArDimStyles[0]; sArDimStyles= _DimStyles;
PropString sDimStyle(1,sArDimStyles,T("|Dimension style|"));

PropDouble dOffset(0, U(100), T("|Offset dimension line|"));

//Side
String arSSide[] = {T("|Left|"), T("|Right|"), T("|Left & right|"), T("|Center|")};
int arNSide[] = {_kLeft, _kRight, _kLeftAndRight, _kCenter};
PropString sSide(2, arSSide, T("|Side|"), 3);
int nSide = arNSide[arSSide.find(sSide, 3)];

//Display modus
String arSDisplayModus[] = {
	T("Delta perpendicular"),
	T("Delta parallel"),
	T("Cummulative perpendicular"),
	T("Cummalative parallel"),
	T("Both perpendicular"),
	T("Both parallel"),
	T("Delta parallel, Cummalative perpendicular"),
	T("Delta perpendicular, Cummalative parallel")
};
int arNDisplayModusMiddle[] = {
	_kDimPerp,	_kDimPar,		_kDimNone,	_kDimNone,	_kDimPerp,	_kDimPar,	_kDimPar,		_kDimPerp
};
int arNDisplayModusEnd[] = {
	_kDimNone,	_kDimNone,	_kDimPerp,	_kDimPar,		_kDimPerp,	_kDimPar,	_kDimPerp,	_kDimPar
};
PropString sDisplayModus(3, arSDisplayModus, T("|Display modus|"));
int nDisplayModusMiddle = arNDisplayModusMiddle[arSDisplayModus.find(sDisplayModus,0)];
int nDisplayModusEnd = arNDisplayModusEnd[arSDisplayModus.find(sDisplayModus,0)];

// ---------------------------------------------------------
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
setMarbleDiameter(U(4));// set the diameter of the 3 circles, shown during dragging

//Main element
CoordSys csMain = elMain.coordSys();
Point3d ptMain = csMain.ptOrg();
Vector3d vxMain = csMain.vecX();
Vector3d vyMain = csMain.vecY();
Vector3d vzMain = csMain.vecZ();

//Coordys for dimension lines
CoordSys csDim(ptMain, vxMain, vyMain, vzMain);
Point3d ptDim = csDim.ptOrg();
Vector3d vxDim = csDim.vecX();
Vector3d vyDim = csDim.vecY();
Vector3d vzDim = csDim.vecZ();

//Dimline
DimLine dimLine( ptDim - vyDim * dOffset, vxDim, vyDim);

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
		reportNotice(TN("TSL: ")+tsl.scriptName());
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
Display dp(-1);

//Points to dimension
Point3d arPtDim[0];
for( int i=0;i<arElSingle.length();i++ ){
	//Element
	Element el = arElSingle[i];
	CoordSys csInMulti = arCsSingle[i];
	Point3d ptInMulti = csInMulti.ptOrg();
	Vector3d vxInMulti = csInMulti.vecX();
	Vector3d vyInMulti = csInMulti.vecY();
	Vector3d vzInMulti = csInMulti.vecZ();
	
	reportNotice(TN("element")+i +" with number: "+el.number()) ;
	
	//Coordsys element
	CoordSys csEl = el.coordSys();
	Point3d ptEl = csEl.ptOrg();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	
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
	
	//Selection set of all beams
	Beam arBmAll[] = el.beam();
	
	reportNotice(TN("beam")+arBmAll.length());
	
	Beam arBm[0];
	for(  int j=0;j<arBmAll.length();j++ ){
		Beam bm = arBmAll[j];
		//Filter beams
		//Add filters here
		
		arBm.append(bm);
	}
	
	DimLine dimLineTmp = dimLine;
	dimLineTmp.transformBy(csMain2Single);
	Point3d arPtDimTmp[] = dimLineTmp.collectDimPoints(arBm, nSide);
	
	//Transform points
	for( int j=0;j<arPtDimTmp.length();j++ ){
		Point3d pt = arPtDimTmp[j];
		
		pt.transformBy(csSingle2Main);
		arPtDim.append(pt);
	}	
}

//Check number of dimpoints
if( !bError && arPtDim.length() == 0 ) bError = 4;

//Draw dimline
if( !bError ){
	Dim dim(dimLine, arPtDim, "<>", "<>", nDisplayModusMiddle, nDisplayModusEnd);
	dim.transformBy(ms2ps);
	dim.setReadDirection(_XW+_YW);
	dp.draw(dim);
}

//Error code
if (bError) {
	Vector3d vX = _XW, vY = _YW;
	dp.draw(scriptName() + " has error code: "+ bError, _Pt0, vX, vY, 1,1);
}

#End
#BeginThumbnail

#End
