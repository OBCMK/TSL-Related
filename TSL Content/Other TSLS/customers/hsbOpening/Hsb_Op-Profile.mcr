#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
24.03.2008  -  version 0.9





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 9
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
* date: 11.02.2008
* version 0.1: Pilot version
* version 0.2: Wrap description text
* version 0.3: Add Isometric view
* date: 13.02.2008
* version 0.4: Add Code to the _Map
* version 0.5: Add the vertexpoints to the map
* version 0.6: Add bulge information to the map
* version 0.7: Add some comments
* date: 14.02.2008
* version 0.8: Add CoordSys to map and draw pline based on information in map
* date: 24.03.2008
* version 0.9: Generalize this tsl. Solve some issues on the edit mode
*
*/

//Eps used for rounding issues
double dEps = Unit(.1,"mm");

//Name of table tsl
String sCatalogTSLName="Hsb_Op-ProfileCatalogTable";

//Execution modes:
	//0 = Insert
	//1 = Recalc (default)
	//2 = Edit
	//3 = Delete
	//4 = Properties changed
	//5 = ...

//Code
PropString sCode(0, "<code>", T("Code"));
//Name
PropString sName(1, "<name>", T("Name"));
//Description
PropString sDescription(2, "<description>", T("Description"));
//DimensionStyle
PropString sDimStyle(3, _DimStyles, T("Dimension style"));
//Scale factor 3D-View
PropDouble dScaleFactor(0, 30, T("Scale factor for 3D-view"));
String arSView[0];						double arDAngleX[0];		double arDAngleY[0];		double arDAngleZ[0];
arSView.append("SW Isometric");		arDAngleX.append(45);	arDAngleY.append(45);	arDAngleZ.append(0);
arSView.append("SE Isometric");		arDAngleX.append(45);	arDAngleY.append(-45);	arDAngleZ.append(0);
arSView.append("NE Isometric");		arDAngleX.append(45);	arDAngleY.append(-135);	arDAngleZ.append(0);
arSView.append("NW Isometric");	arDAngleX.append(45);	arDAngleY.append(135);	arDAngleZ.append(0);
PropString sView(4, arSView, T("View"),0);

//reset properties when execution mode is set to edit.
if( _Map.getInt("ExecutionMode") == 2 ){//edit
	sCode.set(_Map.getString("Code"));
	sName.set(_Map.getString("Name"));
	sDescription.set(_Map.getString("Description"));
	sDimStyle.set(_Map.getString("DimensionStyle"));
	dScaleFactor.set(_Map.getDouble("3DViewScale"));
	sView.set(_Map.getString("View"));
	
	//Collect from empty group
	Entity ents[] = Group().collectEntities(TRUE,TslInst(),_kModelSpace);
	//Go over the instances
	for (int i = 0; i < ents.length();i++){
		TslInst tsl = (TslInst)ents[i];
		if (tsl.bIsValid()){
			String sName = tsl.scriptName();
			if(sName == sCatalogTSLName){
				_Map.setEntity("TableTSL", tsl);
			}
			//Erase any instance with the same name as this one, but is not this one
			if( sName == "Hsb_Op-Profile" && tsl.handle() != _ThisInst.handle() && tsl.map().getString("Code") == sCode ){
				reportWarning(T("\nThere is already a profile with this code, edit this one!"));
				eraseInstance();
				return;
			}
		}
		
	}
}

double dAngleX = arDAngleX[arSView.find(sView,0)];
double dAngleY = arDAngleY[arSView.find(sView,0)];
double dAngleZ = arDAngleZ[arSView.find(sView,0)];

//Sizes of beam
double dBmW = U(114);
double dBmH = U(67);
double dBmL = U(1000);

//Draw frame in this color
int nColorFrame = 5;
Display dpFrame(nColorFrame);
dpFrame.dimStyle(sDimStyle);

//Draw text in this color
int nColorText = -1;
Display dpText(nColorText);
dpText.dimStyle(sDimStyle);

//Draw profile in this color
int nColorProfile = 1;
Display dpProfile(nColorProfile);
dpProfile.dimStyle(sDimStyle);

//Draw body in this color
int nColorBody = 2;
Display dpBody(nColorBody);
dpBody.dimStyle(sDimStyle);

//Location of profile
double dXProfile = U(43);
double dYProfile = U(111);

//Location of code
double dXCode = U(5);
double dYCode = U(5);

//Location of name
double dXName = U(105);
double dYName = U(5);

//Location of description
double dXDescription = U(105);
double dYDescription = U(25);

//Location of view
double dXView = U(50);
double dYView = U(50);

//Size of frame
double dXFrame = U(200);
double dYFrame = U(200);

//Insert
if( _bOnInsert ){
	//Show dialog
	showDialog();
	
	//Check if the code is valid
	int nNrOfAttempts = 0;
	//Check code
	String sPropCode = sCode;
	//remove spaces
	sPropCode.trimLeft();
	sPropCode.trimRight();
	while( sPropCode.length() == 0 ){
		//Show warning
		reportWarning("\nPlease fill in a valid code!");
		
		//Show dialog again
		showDialog();
		
		//Re-check name
		sPropCode = sCode;
		//remove spaces
		sPropCode.trimLeft();
		sPropCode.trimRight();

		//Increase number of attempts
		nNrOfAttempts++;
		//3 is the max...
		if( nNrOfAttempts > 2 ){
			reportWarning("\nCode is still not valid!\nTsl is removed!");
			
			//I give it up.... and commit suicide....
			eraseInstance();
			return;
		}
	}		
}

//Set code readonly
sCode.setReadOnly(TRUE);

//Continue insert
if( _bOnInsert ){
	//Select profile
	EntPLine entPLine = getEntPLine(T("Select the polyline that describes the profile"));
	PLine plProfile = entPLine.getPLine();
	plProfile.setNormal(_ZW);
	Point3d arPtProfile[] = plProfile.vertexPoints(TRUE);

	//Define the _Pt0
	PLine plTmp = plProfile;
	plTmp.convertToLineApprox(U(.2));
	Point3d arPtPl[] = plTmp.vertexPoints(TRUE);
	//Lines to order vertexPoints of PLine
	Line lnXW(_PtW, _XW);
	Line lnYW(_PtW, _YW);
	//Ordered list of points
	Point3d arPtPlX[] = lnXW.orderPoints(arPtPl);
	Point3d arPtPlY[] = lnYW.orderPoints(arPtPl);
	
	//Check the ordered vertices of the pline
	if( arPtPlX.length() == 0 || arPtPlY.length() == 0 ){
		reportWarning("\nSomething wrong with the vertex points of the polyline!");
		eraseInstance();
		return;
	}
	
	//Origin point of profile frame
	_Pt0 = arPtPlX[0] + _YW * (_YW.dotProduct(arPtPlY[arPtPlY.length() - 1] - arPtPlX[0]) +  dYProfile) - _XW * dXProfile;
	//Reference point of profile
	Point3d ptStartProfile = _Pt0 + _XW * dXProfile - _YW * dYProfile;
	//Map with all vertices of the polyline that describes the profile
	Map mapVertexPoints;
	//Previous point of linesegments of profile.
	Point3d ptPrevious = arPtPlX[0] + _YW * _YW.dotProduct(arPtPlY[arPtPlY.length() - 1] - arPtPlX[0]);
	//Step through the vertices of the polyline
	for( int i=0;i<arPtProfile.length();i++ ){
		Point3d pt = arPtProfile[i];
		
		//Delta X
		double dDeltaX = _XW.dotProduct(pt - ptPrevious);

		//Depth
		double dDepthY = _YW.dotProduct(ptStartProfile - pt);

//		//Radius
//		double dRadius = 0;
		//Used to calculate the radius
		double dChord = (pt - ptPrevious).length();
		//Point between two vertices
		Point3d ptMiddle = (pt + ptPrevious)/2;
		Plane pnProfile(ptMiddle, _ZW);
		//Vector between two vertices
		Vector3d vLineSeg(pt - ptPrevious);
		vLineSeg.normalize();
		//Vector perpendicular to vLineSeg & _ZW
		Vector3d vArc = _ZW.crossProduct(vLineSeg);
		//Line in this (vArc) direction
		Line lnArc = pnProfile.intersect(Plane(ptMiddle, vLineSeg));
		//Intersection points with profile
		Point3d arPtArc[] = plProfile.intersectPoints(lnArc);
		//Point on possible arc
		Point3d ptArc;
		//Check nr of intersections found
		if( arPtArc.length() == 0 ){
			reportWarning("\nNot a valid line segment. Vertex-point skipped");
			ptPrevious = pt;
			continue;
		}
		else{
			//Find closest intersection point
			int dDist;
			for( int j=0;j<arPtArc.length();j++ ){
				double dDistToPt = abs(vArc.dotProduct(arPtArc[j] - ptMiddle));
				if( j==0 ){
					ptArc = arPtArc[j];
					dDist = dDistToPt;
				}
				else{
					if( dDist > dDistToPt ){
						ptArc = arPtArc[j];
						dDist = dDistToPt;
					}
				}
			}
		}
		//Distance to point on arc
		double dAltitude = vArc.dotProduct(ptArc - ptMiddle);//.length();
		//Bulge
		double dBulge = 0;
		if( dChord > 0 ){
			dBulge = -dAltitude/(.5*dChord);
		}
				
//		//Small circel or big one.
//		int bSmall = TRUE;
//		//Circel clockwise or counter clockwise
//		int bClockWise = TRUE;		
//		if( dAltitude > 0 ){
//			//Calculate radius
//			dRadius = (dAltitude * dAltitude + .5 * dChord * .5 * dChord)/abs(2 * dAltitude);
//			//Check if it is the small circel
//			if( (dAltitude/(.5 * dChord)) > 1 ){
//				bSmall = FALSE;
//			}
//			//Check if it is clockwise or not
//			if( _YW.dotProduct(vArc) > 1 ){
//				bClockWise = FALSE;
//			}
//		}
		//Set this point as previous point
		ptPrevious = pt;
		
		//Map with vertexpoint description
		Map mapVertexPoint;
		mapVertexPoint.setInt("Index",i);
		mapVertexPoint.setDouble("DeltaX", dDeltaX);
		mapVertexPoint.setDouble("DepthY", dDepthY);
		mapVertexPoint.setDouble("Bulge", dBulge);
//		mapVertexPoint.setDouble("Radius", dRadius);
//		mapVertexPoint.setInt("ClockWise", bClockWise);
//		mapVertexPoint.setInt("Small", bSmall);
		//Add map with vertexpoint to the map of all vertices of this profile
		mapVertexPoints.appendMap("VertexPoint", mapVertexPoint);
	}
	
	//Fill _Map
	_Map.setPoint3d("PtOrigin", _Pt0);
	_Map.setPoint3d("PtStartProfile", ptStartProfile);
	_Map.setVector3d("VecX", _XW);
	_Map.setVector3d("VecY", _YW);
	_Map.setVector3d("VecZ", _ZW);
	_Map.setInt("StorageStatus", FALSE);
	_Map.setString("Code", sCode);
	_Map.setString("Name", sName);
	_Map.setString("Description", sDescription);
	_Map.setPLine("PLine", plProfile);
	_Map.setMap("VertexPoint[]", mapVertexPoints);
	//ExecutionModes for profile tsl
	//See top of tsl for enum meaning
	_Map.setInt("ExecutionMode",0);
	_Map.setString("DimensionStyle", sDimStyle);
	_Map.setDouble("3DViewScale", dScaleFactor);
	_Map.setString("View", sView);
	
	//Remove EntPLine
	entPLine.dbErase();
	
	//Link it to the table if the table is present
	//Name of table tsl
	String sCatalogTSLName="Hsb_Op-ProfileCatalogTable";
	//Collect from empty group
	Entity ents[] = Group().collectEntities(TRUE,TslInst(),_kModelSpace);
	//Go over the instances
	for (int i = 0; i < ents.length();i++){
		TslInst tsl = (TslInst)ents[i];
		if (tsl.bIsValid()){
			if(tsl.scriptName() == sCatalogTSLName){
				_Map.setEntity("TableTSL", tsl);
			}
		}
	}

	//End of insert
	return;
}

//Set name and description based on properties
_Map.setString("Name", sName);
_Map.setString("Description", sDescription);

//Properties changed (execution mode = 4)
if( 	_kNameLastChangedProp == "Name" ||
	_kNameLastChangedProp == "Description" || 
	_kNameLastChangedProp == "Dimension style" ||
	_kNameLastChangedProp == "Scale factor for 3D-view" ||
	_kNameLastChangedProp == "View"
){
	_Map.setString("Name", sName);
	_Map.setString("Description", sDescription);
	_Map.setInt("ExecutionMode", 4);//properties changed
	_Map.setString("DimensionStyle", sDimStyle);
	_Map.setDouble("3DViewScale", dScaleFactor);
	_Map.setString("View", sView);
}

//ExecutionModes for profile tsl
//See top of tsl for enum meaning
int nExecutionMode = 1;
if( _Map.hasInt("ExecutionMode") ){
	nExecutionMode = _Map.getInt("ExecutionMode");
}

if( _Map.hasEntity("TableTSL") ){
	Entity entTableTsl = _Map.getEntity("TableTSL");
	TslInst tableTsl = (TslInst)entTableTsl;
	if( tableTsl.bIsValid() ){
		//Get the map of the table tsl
		Map mapTableTsl = tableTsl.map();
		//Add this instance to the map
		mapTableTsl.setEntity(_ThisInst.handle(),_ThisInst);
		//Store the map to the table tsl again
		tableTsl.setMap(mapTableTsl);
		//Trigger the table tsl.
		tableTsl.transformBy(0 * _XW);
		_Map.removeAt("TableTSL", TRUE);
	}
}

if( !(_Map.hasInt("StorageStatus") && _Map.hasString("Code") && _Map.hasString("Name") && _Map.hasString("Description") && _Map.hasPLine("PLine")) ){
	reportWarning("\nProfile is not valid!");
	eraseInstance();
	return;
}
if( _Map.hasPoint3d("PtOrigin") ){
	_Pt0 = _Map.getPoint3d("PtOrigin");
}

//Code
String sProfileCode = _Map.getString("Code");
//Name
String sProfileName = _Map.getString("Name");
//Description
String sProfileDescription = _Map.getString("Description");
//PLine that describes this shape
//PLine plProfile = _Map.getPLine("PLine");
//Draw profile
//Get map that describes the profile
PLine plProfile(_ZW);
if( _Map.hasMap("VertexPoint[]") ){
	Map mapVertexPoints = _Map.getMap("VertexPoint[]");
	//Set first point
	Point3d ptStartProfile = _Pt0 + _XW * dXProfile - _YW * dYProfile;
	Point3d ptPrevious = ptStartProfile;
	//Go over vertices
	for( int i=0;i<mapVertexPoints.length();i++ ){
		//Make sure that it is a map
		if( !mapVertexPoints.hasMap(i) )continue;
		
		//Map that describes a vertexpoint
		Map mapVertexPoint = mapVertexPoints.getMap(i);
		//Find this point
		double dDeltaX = mapVertexPoint.getDouble("DeltaX");
		double dDepthY = mapVertexPoint.getDouble("DepthY");
		double dDeltaY = _YW.dotProduct((ptStartProfile - _YW * dDepthY) - ptPrevious);
		Point3d ptThis = ptPrevious + _XW * dDeltaX + _YW * dDeltaY;
//		double dRadius = mapVertexPoint.getDouble("Radius");
//		int bSmall = mapVertexPoint.getInt("Small");
//		int bClockWise = mapVertexPoint.getInt("ClockWise");
		double dBulge = mapVertexPoint.getDouble("Bulge");
		plProfile.addVertex(ptThis, dBulge);//dRadius, bSmall, bClockWise);
		//Set provious point to this point
		ptPrevious = ptThis;		
	}
}
dpProfile.draw(plProfile);

//Calculate length and height of profile
PLine plTmp = plProfile;
plTmp.convertToLineApprox(U(.2));
Point3d arPtPl[] = plTmp.vertexPoints(TRUE);
//Lines to order vertexPoints of PLine
Line lnXW(_PtW, _XW);
Line lnYW(_PtW, _YW);
Point3d arPtPlX[] = lnXW.orderPoints(arPtPl);
Point3d arPtPlY[] = lnYW.orderPoints(arPtPl);

if( arPtPlX.length() == 0 || arPtPlY.length() == 0 ){
	reportWarning("\nSomething wrong with the vertexPoints of the polyline!");
	eraseInstance();
	return;
}
//Length
double dLengthProfile = abs(_XW.dotProduct(arPtPlX[arPtPlX.length() - 1] - arPtPlX[0]));
//Height
double dHeightProfile = abs(_YW.dotProduct(arPtPlY[arPtPlY.length() - 1] - arPtPlY[0]));

//Point used to create body
Point3d ptMidProfile = arPtPlX[0] + _XW * .5 * dLengthProfile;

//Draw profile code, name & description
Point3d ptCode = _Pt0 + _XW * dXCode - _YW * dYCode;
dpText.textHeight(2 * dpText.textHeightForStyle("A", sDimStyle));
dpText.draw(sProfileCode, ptCode, _XW, _YW, 1, -1);
dpText.textHeight(dpText.textHeightForStyle("A", sDimStyle));
Point3d ptName = _Pt0 + _XW * dXName - _YW * dYName;
dpText.draw(sProfileName, ptName, _XW, _YW, 1, -1);
Point3d ptDescription = _Pt0 + _XW * dXDescription - _YW * dYDescription;
int nLocationLastWhiteSpace = 0;
int nStartIndexOfSubString = 0;
String sTextTmp = "";
int nNrOfRows = 0;
for( int i=0;i<sProfileDescription.length(); i++){	'
	//@@TODO -> do the same with a space as token. This is probably faster.
	char chChar = sProfileDescription.getAt(i);
	String sChar = (String)chChar;
	if( sChar == " " )nLocationLastWhiteSpace = i;
	sTextTmp += sChar;
	if( dpText.textLengthForStyle(sTextTmp, sDimStyle) > (.5 * dXFrame - 2 * (dXDescription - .5 * dXFrame)) ){
		sTextTmp = sTextTmp.left(nLocationLastWhiteSpace - nStartIndexOfSubString);
		
		dpText.draw(sTextTmp, ptDescription, _XW, _YW, 1, -4 * nNrOfRows);
		i = nLocationLastWhiteSpace;
		nStartIndexOfSubString = nLocationLastWhiteSpace;
		sTextTmp = "";
		nNrOfRows++;
	}
	else if( i == (sProfileDescription.length() - 1) ){
		dpText.draw(sTextTmp, ptDescription, _XW, _YW, 1, -4 * nNrOfRows);
	}
	if( nNrOfRows > 20 )break;
}

//Draw isometric view of profile
Vector3d vzView = _ZW;
vzView = vzView.rotateBy(dAngleX, _XW);
Vector3d vyView = _YW;
vyView = vyView.rotateBy(dAngleX, _XW);
vzView = vzView.rotateBy(dAngleY, vyView);
Vector3d vxView = _XW;
vxView = vxView.rotateBy(dAngleY, vyView);

vxView.vis(_Pt0,1);
vyView.vis(_Pt0,3);
vzView.vis(_Pt0,150);

//Point original body
Point3d ptBodyOriginal = _Pt0 + _XW * _XW.dotProduct(ptMidProfile - _Pt0) - _YW * dYProfile;
//Body bdProfile(ptBodyOriginal, _ZW, _XW, _YW, dBmL, dBmW, dBmH, 0, 0, 0);
PLine plBody(plProfile);
Point3d ptBRBody = _Pt0 + _XW * (dXProfile + dBmW) - _YW * (dYProfile + dBmH);
Point3d ptBLBody = ptBRBody - _XW * dBmW;
plBody.addVertex(ptBRBody);
plBody.addVertex(ptBLBody);
plBody.close();
Body bdProfile(plBody, _ZW * dBmL, 0);
//Coordsys to transform body to
CoordSys csView;
csView.setToAlignCoordSys(ptBodyOriginal, _ZW, _XW, _YW, _Pt0 + _XW * dXView - _YW * dXView, vzView/dScaleFactor, vxView/dScaleFactor, vyView/dScaleFactor);
//Transformby
bdProfile.transformBy(csView);
//Draw body
dpBody.draw(bdProfile);

//Draw frame
PLine plFrame(_ZW);
plFrame.createRectangle(LineSeg(_Pt0, _Pt0 + _XW * dXFrame - _YW * dYFrame), _XW, _YW);
dpFrame.draw(plFrame);
dpFrame.draw(PLine(_Pt0 - _YW * .5 * dYFrame, _Pt0 + _XW  * dXFrame - _YW * .5 * dYFrame));
dpFrame.draw(PLine(_Pt0 + _XW * .5 * dXFrame, _Pt0 + _XW  * .5 * dXFrame - _YW * .5 * dYFrame));

//Delete mode
if( nExecutionMode == 3 ){
	eraseInstance();
}

if( nExecutionMode != 4 ){
	//Set it to the default mode: Recalc
	_Map.setInt("ExecutionMode",1);
}




#End
#BeginThumbnail



#End
