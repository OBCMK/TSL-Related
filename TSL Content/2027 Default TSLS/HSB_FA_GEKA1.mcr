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
#MinorVersion 0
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
/// Version 1.0   th@hsbCAD.de   25.08.2011
/// geometry revised

// basics and props
	Unit(1,"mm");
	double dEps = U(.1);
	int bInDebug = true;
	if (bInDebug)reportMessage("\nTsl execution: " + scriptName() + ": " + _kExecuteKey);
// get values from the FastenerAssembly through the _Map
	String strMapPath = "FastenerAssembly\\SimpleComponent\\";
	double dStackThickness = _Map.getDouble(strMapPath +"ComponentData\\dStackThickness");
	double dSinkDiameter= _Map.getDouble(strMapPath +"ComponentData\\dSinkDiameter");
	double dMainDiameter= _Map.getDouble(strMapPath +"ComponentData\\dMainDiameter");
	double dFastenerLength= _Map.getDouble(strMapPath +"ArticleData\\dFastenerLength");

// debug
	if (bInDebug) {
		reportMessage("\n StackThickness: " + dStackThickness ); // + " " + _bOnDrawFastenerComponent);
		reportMessage("\n SinkDiameter: " + dSinkDiameter); 
		// export map
		//_Map.writeToDxxFile(_kPathDwg + "\\"+ scriptName() + ".dxx", FALSE);
	}


	Display dp(252);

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
		bInDebug = true;
	}

// entity coordinate system
	CoordSys cs(_Pt0,_XE, _YE,_ZE);

		
// the body	
	Body bdMain(Point3d(0,0,0), Point3d(0,0,dStackThickness), 0.5*dSinkDiameter);
	double dDiamHole = 1.1*dMainDiameter;
	Body bdCyl(Point3d(0,0,2*dStackThickness), Point3d(0,0,-dStackThickness), 0.5*dDiamHole);
	bdMain.subPart(bdCyl);


// apply cuts to the nut	
	double dRadius = (dMainDiameter+dSinkDiameter)/4;
	for (int i = 0; i < 5; i++){
		double dAngle = i*72;
		
		Point3d pt (dRadius*cos(dAngle),dRadius*sin(dAngle),0);
		Point3d pt2 = pt-cs.vecZ()*2*dStackThickness;
			Body bdCone(pt, pt2, U(2),U(.1));	
		//bdCone.transformBy(cs);		
		bdCone.vis(3);
		bdMain.addPart(bdCone);´
	}
	
	bdMain.transformBy(cs);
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
