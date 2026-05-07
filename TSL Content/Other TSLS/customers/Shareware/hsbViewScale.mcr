#Version 8
#BeginDescription
Show the scale of the viewport. Works also in shopdraw space.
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
//
// v1.0: KR 4mrt08: Initial version.
//

Unit(1,"mm");

String sPaperSpace = T("|paper space|");
String sShopdrawSpace = T("|shopdraw multipage|");
String sArSpace[] = {sPaperSpace , sShopdrawSpace };
PropString sSpace(0,sArSpace,T("|Drawing space|"));

String sArDimStyles[0]; sArDimStyles= _DimStyles;
PropString sDimStyle(6,sArDimStyles,T("|Dimension style|"));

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
{
	if (_Viewport.length()>0)
		sSpace.set(sPaperSpace);
	else if (_Entity.length()>0 && _Entity[0].bIsKindOf(ShopDrawView()))
		sSpace.set(sShopdrawSpace);
	else {
		eraseInstance(); // this Tsl not allowed to be appended to model space
		return;
	}
	sSpace.setReadOnly(TRUE);
}

int bError = 0; // 0 means FALSE = no error

// set of variables that change depending on the type of space
CoordSys ms2ps; // default to identity transformation

if (sSpace==sShopdrawSpace) 
{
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
	}
}

// if it is a viewport
else if (sSpace==sPaperSpace)
{
	if (!bError && _Viewport.length()==0) bError = 3;
	if (!bError) {
		Viewport vp = _Viewport[0];
		ms2ps = vp.coordSys();
	}
}

CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

setMarbleDiameter(U(4));// set the diameter of the 3 circles, shown during dragging

// Display
if (!bError) 
{
	Display dp(-1);
	dp.dimStyle(sDimStyle);
	
	// dimstyle scale need to be set correct according to the space
	double dScale = ps2ms.scale();
	String strScale;
	strScale.formatUnit(dScale,sDimStyle); // the dimstyle specifies the precision
	
	Vector3d vX = _XW, vY = _YW;
	dp.draw(T("|Scale factor|: ")+strScale, _Pt0, vX, vY, 1,1);
}

if (bError) {
	Display dp(-1);
	Vector3d vX = _XW, vY = _YW;
	dp.draw(scriptName() + " has error code: "+ bError, _Pt0, vX, vY, 1,1);
}


#End
#BeginThumbnail

#End
