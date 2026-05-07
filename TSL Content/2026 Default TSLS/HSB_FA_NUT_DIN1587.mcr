#Version 8
#BeginDescription
This Tsl creates the solid for the designated type of an fastener assembly component and
it is not designed to be inserted into the drawing.






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This Tsl creates the solid for the designated type of an fastener assembly component and
/// it is not designed to be inserted into the drawing.
/// </summary>

/// <insert=en>
/// This TSL is not designed to be inserted in the drawing. It will be used automatically by the fastener assembly framework.
/// If it is inserted in the drawing it will only be used for debug purposes.
/// </insert>

/// History
///<version  value="1.9" date="11jan12" author="th@hsbCAD.de"> Display byBlock</version>
/// Version 1.8   th@hsbCAD.de   12.08.2011
/// geometry revised

// basics and props
	Unit(1,"mm");
	int bInDebug = false;

// get values from the FastenerAssembly through the _Map
	String strMapPath = "FastenerAssembly\\SimpleComponent\\";
	double dStackThickness = _Map.getDouble(strMapPath +"ComponentData\\dStackThickness");
	double dSinkDiameter= _Map.getDouble(strMapPath +"ComponentData\\dSinkDiameter");
	double dMainDiameter= _Map.getDouble(strMapPath +"ComponentData\\dMainDiameter");
	double dFastenerLength= _Map.getDouble(strMapPath +"ArticleData\\dFastenerLength");


// init the display
	Display dp(-1);

// in case the tsl is not fired from the bOnDrawFastenerComponent it is probably added to the db.
	if (_ThisInst.handle()!="") { // is db resident
		PropDouble pStackThickness(0, U(10), "StackThickness");
		dStackThickness  = pStackThickness;
		PropDouble pSinkDiameter(1, U(32), "SinkDiameter");
		dSinkDiameter= pSinkDiameter;
		PropDouble pMainDiameter(2, U(12), "MainDiameter");	
		dMainDiameter= pMainDiameter;
		PropDouble pFastenerLength(3, U(80), "FastenerLength");	
		dFastenerLength= pFastenerLength;
		bInDebug=true;
	}

// report a debug message
	if (bInDebug) {
		reportMessage("\nTsl execution: " + scriptName() + ": " + _kExecuteKey); // + " " + _bOnDrawFastenerComponent);
		reportMessage("\n   dStackThickness: " + dStackThickness);
		reportMessage("\n   dSinkDiameter: " + dSinkDiameter);
		reportMessage("\n   dMainDiameter: " + dMainDiameter);
		reportMessage("\n   dFastenerLength: " + dFastenerLength);
	}



// entity coordinate system
	CoordSys cs(_Pt0,_XE, _YE,_ZE);

// define a hexagon in 0 XY plane, with dimension dSinkDiameter
	PLine plHex;
	for (int i = 0; i < 6; i++){
		double dRadius, dAngle;
		dRadius = 0.5*dSinkDiameter;
		dAngle = i*60;
		Point3d pt (dRadius*cos(dAngle), dRadius*sin(dAngle),0);
		plHex.addVertex(pt);
		//pt.transformBy(cs);	
		//pt.vis(1);

	}
	plHex.close();

// the main body
	Body bdMain(plHex, Point3d(0,0,dStackThickness));
	bdMain.transformBy(cs);

	
// inner radius of the hex
	double dInnerRadius = (dSinkDiameter/2*sqrt(3))/2;
	
// apply cuts to the nut	
	for (int i = 0; i < 6; i++){
		double dAngle = i*60;

		Point3d pt (dInnerRadius *cos(dAngle), dInnerRadius *sin(dAngle),0);
		pt.transformBy(cs);	
		//pt.vis(5);

		Vector3d vecC(cos(dAngle), sin(dAngle),-1);
		vecC.transformBy(cs);
		//vecC.vis(pt);
		Cut ct(pt,vecC);
		bdMain.addTool(ct);			

		vecC = Vector3d (cos(dAngle), sin(dAngle),1);
		vecC.transformBy(cs);
		ct = Cut(pt+cs.vecZ()*dStackThickness,vecC);
		bdMain.addTool(ct);	
	}

// add the hole of the nut
	double dDiamHole = dMainDiameter;
	Body bdCyl(Point3d(0,0,2*dStackThickness), Point3d(0,0,-dStackThickness), 0.5*dDiamHole);
	bdCyl.transformBy(cs);	
	bdMain.subPart(bdCyl);
	
// add the head of the ´nut
	Body bdHeadCyl(Point3d(0,0,dStackThickness), Point3d(0,0,1.5*dStackThickness), 0.4*dSinkDiameter);
	bdHeadCyl.addPart(Body(Point3d(0,0,1.5*dStackThickness), Point3d(0,0,2*dStackThickness), 0.4*dSinkDiameter,0.2*dSinkDiameter));
	bdHeadCyl.transformBy(cs);		


	bdMain.addPart(bdHeadCyl);

// draw
	dp.draw(bdMain);
	if (_ThisInst.handle()!="")  // is db resident
	{
	// draw solid in side view	
		CoordSys csAlign;
		csAlign.setToAlignCoordSys(_Pt0,_XE, _YE,_ZE, _Pt0-_XE*1.5*dSinkDiameter,-_ZE, _YE,_XE)	;
		bdMain.transformBy(csAlign);
		dp.draw(bdMain);

	// draw scriptName
		dp.textHeight(U(20));
		dp.draw(scriptName(),_Pt0 + _XE*dSinkDiameter, _XE,_YE,1,0);
				
	}









#End
#BeginThumbnail


#End
