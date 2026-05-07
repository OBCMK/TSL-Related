#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
04.03.2008  -  version 0.1


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 04.03.2008
* version 0.1: Pilot version
*
*/

double dEps = U(0.001, "mm");

//Used to set the dimensioning layout.
PropString sDimStyle(0,_DimStyles,T("Dimension style"),0);

if (_bOnInsert) {
	Viewport vp = getViewport(T("Select a viewport.")); // select viewport
	_Viewport.append(vp);

	_Pt0 = getPoint(T("Select a point for the revision history table"));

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

// add special context menu action to add a revisionline
String sTriggerAddRevisionLine = T("Add revision line");
addRecalcTrigger(_kContext, sTriggerAddRevisionLine );

// add special context menu action to add a revisionline
String sTriggerRestorePreviousRevision = T("Restore previous revision");
addRecalcTrigger(_kContext, sTriggerRestorePreviousRevision );

//Map data used for currentr and previous revision
String sMapKeyCurrentRevision = el.code()+el.number()+" current revision";
String sMapKeyPreviousRevision = el.code()+el.number()+" previous revision";
Map mapCurrentRevision = Map();//Empty map file
Map mapPreviousRevision;//Previous map file (if available);

//Restore previous revision
if( _kExecuteKey==sTriggerRestorePreviousRevision ){
	if( _Map.hasMap(sMapKeyPreviousRevision) ){
		mapCurrentRevision = _Map.getMap(sMapKeyPreviousRevision);
		//Set it to the main map
		_Map.setMap(sMapKeyCurrentRevision,mapCurrentRevision);
		_PtG.setLength(0);
		_PtG.append(mapCurrentRevision.getPoint3dArray("arPtCloud"));
	}
	else{
		reportMessage(T("\nUnable to restore previous version."));
	}
}
//Add a revision line
if( _kExecuteKey==sTriggerAddRevisionLine ){
	if( _Map.hasMap(sMapKeyCurrentRevision) ){
		mapPreviousRevision = _Map.getMap(sMapKeyCurrentRevision);
		if( _Map.hasMap(sMapKeyPreviousRevision) ){
			_Map.removeAt(sMapKeyPreviousRevision,TRUE);
		}
		_Map.setMap(sMapKeyPreviousRevision, mapPreviousRevision);
	}
	
	//Update revision
	int nIndex = 0;
	while( mapPreviousRevision.hasString("sDate "+nIndex) ){
		String sKeyDate = "sDate " + nIndex;
		String sKeyRevisionText = "sRevisionText " + nIndex;
		String sDate = mapPreviousRevision .getString(sKeyDate);
		String sRevisionText = mapPreviousRevision .getString(sKeyRevisionText);
		
		mapCurrentRevision.setString(sKeyDate, sDate);
		mapCurrentRevision.setString(sKeyRevisionText, sRevisionText);
		nIndex++;
	}
	
	//Add new revision line
	String sDate = getString(T("Date of revision"));
	String sRevisionText = getString(T("Revision text"));
	mapCurrentRevision.setString("sDate " + nIndex, sDate);
	mapCurrentRevision.setString("sRevisionText " + nIndex, sRevisionText);
		
	//Select points for revision clouds
	_PtG.setLength(0);
	while (TRUE) {
		PrPoint ssPt(T("\nSelect points for revision clouds (multiple points allowed)")); 
		if (ssPt.go()==_kOk) { // do the actual query
			_PtG.append(ssPt.value()); // append the selected points to the list of grippoints _PtG
		}
		else { // no proper selection
			break; // out of infinite while
		}
	}
	
	mapCurrentRevision.setPoint3dArray("arPtCloud", _PtG);
	//Set it to the main map
	_Map.setMap(sMapKeyCurrentRevision,mapCurrentRevision);
}

if( _Map.hasMap(sMapKeyCurrentRevision) ){
	//Map with all the data of the current revision
	mapCurrentRevision = _Map.getMap(sMapKeyCurrentRevision);
	
	//Display
	Display dp(-1);
	dp.dimStyle(sDimStyle);
	
	//Output revision history
	String sRevisionIndex = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";

	double dCW = U(12.5);
	double dRH = U(5);
	//Draw header
	PLine plRow(_Pt0 - _YW * .5 * dRH, _Pt0 - _YW * .5 * dRH + _XW * 8 * dCW);
	dp.draw(plRow);
	dp.draw("REV", _Pt0 + _XW * .5 * dCW, _XW, _YW, 0, 0);
	dp.draw("CHANGE", _Pt0 + _XW * 3.5 * dCW, _XW, _YW, 0, 0);
	dp.draw("DATE", _Pt0 + _XW * 7 * dCW, _XW, _YW, 0, 0);
	plRow.transformBy(_YW * .95 * dRH);
	dp.draw(plRow);
	plRow.transformBy(_YW * .05 * dRH);
	dp.draw(plRow);

	int nIndex = 0;
	while( mapCurrentRevision.hasString("sDate "+nIndex) ){
		String sKeyDate = "sDate " + nIndex;
		String sKeyRevisionText = "sRevisionText " + nIndex;
		String sDate = mapCurrentRevision.getString(sKeyDate);
		String sRevisionText = mapCurrentRevision.getString(sKeyRevisionText);


		dp.draw(sRevisionIndex.getAt(nIndex), _Pt0 + _XW * .5 * dCW + _YW * (nIndex + 1) *dRH, _XW, _YW, 0, 0);
		dp.draw(sRevisionText, _Pt0 + _XW * 3.5 * dCW + _YW * (nIndex + 1) *dRH, _XW, _YW, 0, 0);
		dp.draw(sDate, _Pt0 + _XW * 7 * dCW + _YW * (nIndex + 1) *dRH, _XW, _YW, 0, 0);
		
		plRow.transformBy(_YW * dRH);
		dp.draw(plRow);
		
		nIndex++;
	}
	PLine plColumn(_Pt0 - _YW * .5 * dRH, _Pt0 + _YW * (nIndex + .5) * dRH);
	dp.draw(plColumn);
	plColumn.transformBy(_XW * dCW);
	dp.draw(plColumn);
	plColumn.transformBy(_XW * 5 * dCW);
	dp.draw(plColumn);
	plColumn.transformBy(_XW * 2 * dCW);
	dp.draw(plColumn);
	

	if( _bOnViewportsSetInLayout && mapCurrentRevision.hasPoint3dArray("arPtCloud") ){
		_PtG.setLength(0);
		_PtG.append(mapCurrentRevision.getPoint3dArray("arPtCloud"));
	}
	for( int i=0;i<_PtG.length();i++ ){
		Point3d pt = _PtG[i];
		
		//Draw triangle-arrow
		PLine plTriangle(_ZW);
		plTriangle.addVertex(pt - _XW * U(7.5));
		plTriangle.addVertex(pt + _XW * U(2.5) + _YW * U(2.5));
		plTriangle.addVertex(pt + _XW * U(2.5) - _YW * U(2.5));
		plTriangle.close();
		dp.draw(plTriangle);
		PLine plSmallTriangle(_ZW);
		plSmallTriangle.addVertex(pt - _XW * U(7.5));
		plSmallTriangle.addVertex(pt - _XW * U(2.5) + _YW * U(1.25));
		plSmallTriangle.addVertex(pt - _XW * U(2.5) - _YW * U(1.25));
		plSmallTriangle.close();
		dp.draw(PlaneProfile(plSmallTriangle), _kDrawFilled);
		dp.draw(sRevisionIndex.getAt(nIndex-1), pt, _XW, _YW, 1, 0);
		
		//Draw cloud
		PLine plCloud(_ZW);
		Point3d ptStartCloud = pt - _XW * U(10) - _YW * U(5);
		plCloud.addVertex(ptStartCloud);
		plCloud.addVertex(ptStartCloud + _YW * U(10), .5);
		plCloud.addVertex(ptStartCloud - _XW * U(35) + _YW * U(50), 1.25);
		plCloud.addVertex(ptStartCloud - _XW * U(50) + _YW * U(35), .75);
		plCloud.addVertex(ptStartCloud - _XW * U(60) + _YW * U(15), 1);
		plCloud.addVertex(ptStartCloud - _XW * U(35) - _YW * U(20), 1.25);
//		plCloud.addVertex(ptStartCloud + _YW * U(10), .5);
//		plCloud.addVertex(ptStartCloud + _YW * U(10), .5);


		plCloud.close(.75);
		dp.draw(plCloud);
	}
}

mapCurrentRevision.setPoint3dArray("arPtCloud", _PtG);
//Set it to the main map
_Map.setMap(sMapKeyCurrentRevision,mapCurrentRevision);
#End
#BeginThumbnail


#End
