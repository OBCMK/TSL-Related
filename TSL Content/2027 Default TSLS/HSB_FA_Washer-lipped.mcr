#Version 8
#BeginDescription




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
Unit(1,"mm");

int bInDebug = TRUE;

if (bInDebug) {
	reportMessage("\nTsl execution: " + scriptName() + ": " + _kExecuteKey); // + " " + _bOnDrawFastenerComponent);

	// export map
	_Map.writeToDxxFile(_kPathDwg + "\\"+ scriptName() + ".dxx", FALSE);
}


// get values from the FastenerAssembly through the _Map
String strMapPath = "FastenerAssembly\\ComponentSimple\\";
String strType = _Map.getString(strMapPath +"ComponentData\\type");
double dStackThickness = _Map.getDouble(strMapPath +"ComponentData\\dStackThickness");
double dSinkDiameter= _Map.getDouble(strMapPath +"ComponentData\\dSinkDiameter");
double dMainDiameter= _Map.getDouble(strMapPath +"ComponentData\\dMainDiameter");
double dFastenerLength= _Map.getDouble(strMapPath +"ArticleData\\dFastenerLength");


// in case the tsl is not fired from the bOnDrawFastenerComponent it is probably added to the db.
if (_ThisInst.handle()!="") { // is db resident
	PropDouble pStackThickness(0, U(20), "StackThickness");
	dStackThickness  = pStackThickness;
	PropDouble pSinkDiameter(1, U(32), "SinkDiameter");
	dSinkDiameter= pSinkDiameter;
	PropDouble pMainDiameter(2, U(16), "MainDiameter");	
	dMainDiameter= pMainDiameter;
	PropDouble pFastenerLength(3, U(100), "FastenerLength");	
	dFastenerLength= pFastenerLength;
	strType = "Washer";
}

// entity coordinate system
CoordSys cs(_Pt0,_XE, _YE,_ZE);
strType = strType.trimLeft().trimRight().makeUpper();

// define a hexagon in 0 XY plane, with dimension dSinkDiameter
PLine plHex;
for (int i = 0; i < 6; i++){
	double dRadius, dAngle;
	dRadius = 0.5*dSinkDiameter;
	dAngle = i*60;
	Point3d pt (dRadius*cos(dAngle), dRadius*sin(dAngle),0);
	plHex.addVertex(pt);
}
plHex.close();

Display dp(-1);



 if  (strType=="WASHER") {
		
	if (bInDebug) {
		reportMessage("\nDrawing a strType : " + strType);
		reportMessage("\ndStackThickness: " + dStackThickness);
	}
	
	Body bdMain(Point3d(0,0,0), Point3d(0,0,dStackThickness), 0.33*dSinkDiameter);
	double dDiamHole = 1.1*dMainDiameter;
	Body bdCyl(Point3d(0,0,2*dStackThickness), Point3d(0,0,-dStackThickness), 0.5*dDiamHole);
	bdMain.subPart(bdCyl);


	for (int i = 0; i < 24; i++){
		double dRadius, dAngle;
		dRadius = dSinkDiameter*.4;
		dAngle = i*15;
		
		
		Point3d ptA(dRadius*cos(dAngle), dRadius*sin(dAngle),dStackThickness/2);
		Vector3d vecX(cos(dAngle), sin(dAngle),0);
		Vector3d vecY(-sin(dAngle), cos(dAngle),0);
		Vector3d vecZ(0, 0,1);
	
		vecY=vecY.rotateBy(10,vecX);
		vecZ=vecZ.rotateBy(10,vecX);
		
		CoordSys csLip (ptA,vecX,vecY,vecZ);
		
		Body bdLip(csLip.ptOrg(),csLip.vecX(),csLip.vecY(),csLip.vecZ(),dSinkDiameter*.2,dSinkDiameter*.1,dStackThickness);
		bdLip.transformBy(cs);
				
		dp.draw(bdLip);
	}




	
	bdMain.transformBy(cs);
	dp.draw(bdMain);
	
	
}









#End
#BeginThumbnail

#End
