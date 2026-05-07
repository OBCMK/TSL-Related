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
/// initial

// basics and props
	Unit(1,"mm");
	double dEps = U(.1);
	int bInDebug = false;

// debug
	if (bInDebug) {
		reportMessage("\nTsl execution: " + scriptName() + ": " + _kExecuteKey); // + " " + _bOnDrawFastenerComponent);
		// export map
		//_Map.writeToDxxFile(_kPathDwg + "\\"+ scriptName() + ".dxx", FALSE);
	}


// get values from the FastenerAssembly through the _Map
	String strMapPath = "FastenerAssembly\\SimpleComponent\\";
	double dStackThickness = _Map.getDouble(strMapPath +"ComponentData\\dStackThickness");
	double dSinkDiameter= _Map.getDouble(strMapPath +"ComponentData\\dSinkDiameter");
	double dMainDiameter= _Map.getDouble(strMapPath +"ComponentData\\dMainDiameter");
	double dFastenerLength= _Map.getDouble(strMapPath +"ArticleData\\dFastenerLength");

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
	}
	plHex.close();

// the main body
	Body bdMain(Point3d(0,0,0), Point3d(0,0,U(2)), 0.5*dSinkDiameter);
	bdMain.addPart(Body(Point3d(0,0,U(2)), Point3d(0,0,dStackThickness), 0.5*dSinkDiameter,0.1*dSinkDiameter));

// square nut height
	double dF = U(3.5);
	if (dMainDiameter==U(6)) {dF=U(4);}
	else if (dMainDiameter==U(8)) {dF=U(5);}
	else if (dMainDiameter==U(10)) {dF=U(6);}
	else if (dMainDiameter==U(12)) {dF=U(8);}
	else if (dMainDiameter==U(16)) {dF=U(12);}	
	else if (dMainDiameter>U(16)) {dF=U(12);}

// add square
	bdMain.addPart(Body(Point3d(0,0,0),cs.vecX(),cs.vecY(),cs.vecZ(),dMainDiameter,dMainDiameter,dF));
	bdMain.transformBy(cs);
			
// inner radius of the hex
	double dInnerRadius = (dSinkDiameter/2*sqrt(3))/2;
	
// apply cuts to the nut	
	for (int i = 0; i < 12; i++){
		double dAngle = i*30;

		Point3d pt (dInnerRadius *cos(dAngle), dInnerRadius *sin(dAngle),0);
		pt.transformBy(cs);	
		//pt.vis(5);

		Vector3d vecC(cos(dAngle), sin(dAngle),1);
		vecC.transformBy(cs);
		//vecC.vis(pt);
		Cut ct(pt+cs.vecZ()*dStackThickness,vecC);
		//bdMain.addTool(ct);	
	}

// body of bolt
	if (dFastenerLength>dEps) {
		Body bdCyl(Point3d(0,0,0), Point3d(0,0,-dFastenerLength), 0.5*dMainDiameter);
		bdCyl.transformBy(cs);
		//dp.draw(bdCyl);
		bdMain.addPart(bdCyl);
	}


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
