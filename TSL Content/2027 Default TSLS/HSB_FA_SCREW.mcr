#Version 8
#BeginDescription
#Versions
Version 1.7 22.04.2025 HSB-23919 The simple wireframe no longer displays the circle at the tip of the screw
Version 1.6 14.04.2025 HB-23876  tip angle adjusted
Version 1.5 28.03.2025 HSB-23746 tip angle adjusted, hex head display unified
Version 1.4 17.03.2025 HSB-23716 supporting simple wireframe and thread display
Version 1.3 24.01.2025 HSB-23184 flat head further improved
Version 1.2 24.01.2025 HSB-23184 fastener length corrected, head types improved
Version 1.1 17.09.2024 HSB-22599 supporting all predefined head types
Version 1.0 30.08.2024 HSB-22599 initial version to display wood screws







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
//region <History>
// #Versions
// 1.7 22.04.2025 HSB-23919 The simple wireframe no longer displays the circle at the tip of the screw. , Author Thorsten Huck
// 1.6 14.04.2025 HB-23876  tip angle adjusted , Author Thorsten Huck
// 1.5 28.03.2025 HSB-23746 tip angle adjusted, hex head display unified , Author Thorsten Huck
// 1.4 17.03.2025 HSB-23716 supporting simple wireframe and thread display , Author Thorsten Huck
// 1.3 24.01.2025 HSB-23184 flat head further improved , Author Thorsten Huck
// 1.2 24.01.2025 HSB-23184 fastener length corrected, head types improved , Author Thorsten Huck
// 1.1 17.09.2024 HSB-22599 supporting all predefined head types , Author Thorsten Huck
// 1.0 30.08.2024 HSB-22599 initial version to display wood screws , Author Thorsten Huck

/// <insert Lang=en>
/// Select entities
/// </insert>

// <summary Lang=en>
// This tsl creates 
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "HSB_FA_Screw")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|RecalcKey|") (_TM "|UserPrompt|"))) TSLCONTENT
//endregion

//region Constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	String tDefault =T("|_Default|");
	String tLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};

	String kNotDefined="NotDefined", kFlatHead="FlatHead", 
		kOvalHead="OvalHead",kPanHead="PanHead",kTrussHead="TrussHead",kRoundHead="RoundHead",
		kHexHead="HexHead",kExteriorFlange="ExteriorFlange",kInteriorFlange = "InteriorFlange",
		kButtonHead = "ButtonHead",	kSocketHead = "SocketHead", kThreadedEnd = "ThreadedEnd";
	String kHeadTypes[] = {kNotDefined,kFlatHead,kOvalHead,kPanHead,kTrussHead,kRoundHead,
		kHexHead,kExteriorFlange,kInteriorFlange, kButtonHead,kSocketHead, kThreadedEnd};
//end Constants//endregion

//region Functions #FU
	
//region Function PrintMap
	// iterates thru map and appends content as text
	void PrintMap(String& text, Map map, int level)
	{ 
		for (int i=0;i<map.length();i++)
		{ 
			text += "\n";
			for (int j=0;j<level;j++) 
				text += "   ";			
			if (map.hasMap(i))
			{ 
				text += map.keyAt(i);
				PrintMap(text, map.getMap(i), level + 1);
			}
			else
			{
				text +=  map.keyAt(i)+": " + (map.hasDouble(i) ? map.getDouble(i) : map.getString(i));
			}
		}
	}//endregion	
	
//region Function Hexagon
	// returns a hexagonal pline defined by the innner circle of a given outer radius
	PLine Hexagon(CoordSys cs, double radius)
	{ 
	// Define inner circle hexagon
		PLine plHex;
		double radiusI = radius / (sqrt(3) * .5);
		for (int i = 0; i < 6; i++)
		{
			double angle= i*60+90;
			Point3d pt (radiusI*cos(angle), radiusI*sin(angle),0);
			plHex.addVertex(pt);
		}
		plHex.close();		
		plHex.transformBy(cs);

		return plHex;
	}//endregion

//region Function HexHead
	// returns the body of an hexagonal head
	// int facetMode: 0=do not trim facets, 1=bottom, 2=top, 3=both
	Body HexHead(PLine plHex, double diameter, double diameterOuter, double dH, int facetMode)
	{ 
		if (dH<dEps)
		{ 
			//unexpected
			return Body();
		}
	// Create the hexagonal body
		Body bd(plHex, Point3d(0,0,dH));
		double dRadiusI = .5*diameterOuter / (sqrt(3) * .5);
		
	// Modify to medium details	

	// subtract inner cylinder
		if (diameter>dEps)
			bd.subPart(Body (Point3d(0,0,-dEps), Point3d(0,0,dH+dEps), 0.5*diameter));			//bd.vis(4);		
		
	// subtract tips of hexagon
		{ 
			PLine pl1, pl2;
			pl1.createCircle(_PtW-_ZW*dEps, _ZW, .5*diameterOuter*1.11);	//pl1.vis(2);
			pl2.createCircle(_PtW-_ZW*dEps, _ZW, diameterOuter);
			Body bdCyl(pl2, _ZW * 2*dH, 1);
			bdCyl.subPart(Body(pl1, _ZW * 3*dH, 1));						//bdCyl.vis(1);	
			bd.subPart(bdCyl);				
		}
	
	// subtract facets
		if(facetMode>0)
		{ 
			double dZ = .08 * (diameter>dEps?diameter:.9*diameterOuter);
			
			PLine pl(_YW);
			pl.addVertex(_PtW - _XW * dRadiusI*1.5+_ZW*dZ);
			pl.addVertex(_PtW - _XW * dRadiusI+_ZW*dZ);
			pl.addVertex(_PtW - _XW * dRadiusI*.9);
			pl.addVertex(_PtW - _XW * dRadiusI*.9-_ZW*U(5));
			pl.close();													//pl.vis(3);
			
			PLine plPath; plPath.createCircle(_PtW-_ZW*dEps, _ZW, .45*diameterOuter);
			plPath.vis(162);
			Body cone(pl, plPath,16);									//cone.vis(6);
			if (!cone.isNull())
			{ 
				if (facetMode!=2)
					bd.subPart(cone);
					
				if (facetMode!=1)
				{ 
					CoordSys csMirr; csMirr.setToMirroring(Plane(_PtW + _ZW * .5 * dH, _ZW));
					cone.transformBy(csMirr);							//cone.vis(6);
					bd.subPart(cone);					
				}				
			}		
		}
	
		return bd;
	}//endregion

//endregion 

//region Collect values of the FastenerAssembly 
	Map mapSimpleComponent = _Map.getMap("FastenerAssembly\\SimpleComponent\\");

	// Component Data
	Map mapComponentData =  mapSimpleComponent.getMap("ComponentData");
	double dStackThickness = mapComponentData.getDouble("dStackThickness");
	double dSinkDiameter= mapComponentData.getDouble("dSinkDiameter");
	double dMainDiameter= mapComponentData.getDouble("dMainDiameter");	

	// Article Data
	Map mapArticleData =  mapSimpleComponent.getMap("ArticleData");
	double dFastenerLength= mapArticleData.getDouble("dFastenerLength");
	double dThreadLength= mapArticleData.getDouble("dThreadLength");
	double dMinProjectionLength= mapArticleData.getDouble("dMinProjectionLength");
	double dMaxProjectionLength= mapArticleData.getDouble("dMaxProjectionLength");	
	//mapArticleData.writeToXmlFile("C:\\temp\\articleDta.xml");
	
	Map mapArticleDB= mapArticleData.getMap("Map");
	
	double dPilotDiameter= mapArticleDB.getDouble("PilotDiameter");	
	if (dPilotDiameter <= 0)dPilotDiameter = .8 * dMainDiameter;
	double dHeadHeight= mapArticleDB.getDouble("HeadHeight");
	if (dHeadHeight <= 0)dHeadHeight = .5 * dMainDiameter;
	double dHeadDiameter= mapArticleDB.getDouble("HeadDiameter");
	if (dHeadDiameter <= 0)dHeadDiameter = 1.8 * dMainDiameter;
//endregion 

	
	double dHeadAngle, dTipLengthAngle = 17.8;//28;
	String sHeadType= mapComponentData.getString("SubType");
	//_Map.writeToXmlFile("C:\\temp\\SWCfast.xml");	
	
	
	Display dp(-1), dp2(2);

//region DB resident, in case the tsl is not fired from the bOnDrawFastenerComponent it is probably added to the db.
	int bIsResident;
	if (_ThisInst.handle()!="") 
	{
		bIsResident= true;
	category = T("|Geometry|");
		String sDiameterName=T("|Diameter|");	
		PropDouble pMainDiameter(nDoubleIndex++, U(8.5), sDiameterName, _kLength);	
		pMainDiameter.setDescription(T("|Defines the main diameter of the screw|"));
		pMainDiameter.setCategory(category);
		dMainDiameter = pMainDiameter;
		
		String sLengthName=T("|Length|");	
		PropDouble pFastenerLength(nDoubleIndex++, U(240), sLengthName, _kLength);	
		pFastenerLength.setDescription(T("|Defines the length of the fastener|"));
		pFastenerLength.setCategory(category);
		dFastenerLength = pFastenerLength;
		
		String sThreadlengthName=T("|Thread length|");	
		PropDouble pThreadlength(nDoubleIndex++, U(100), sThreadlengthName, _kLength);	
		pThreadlength.setDescription(T("|Defines the thread length of the fastener|"));
		pThreadlength.setCategory(category);
		dThreadLength = pThreadlength;
		
		String sPilotDiameterName=T("|Pilot Diameter|");	
		PropDouble pPilotDiameter(nDoubleIndex++, U(0), sPilotDiameterName, _kLength);	
		pPilotDiameter.setDescription(T("|Defines the Pilot Diameter|"));
		pPilotDiameter.setCategory(category);
		dPilotDiameter = pPilotDiameter;
		
		
		String sTipAngleName=T("|Tip Angle|");	
		PropDouble pTipAngle(nDoubleIndex++, 73, sTipAngleName,_kAngle);	
		pTipAngle.setDescription(T("|Defines the angle on the tip of the screw|"));
		pTipAngle.setCategory(category);
		dTipLengthAngle = pTipAngle;

	category = T("|Head Type|");	
		String sHeadTypeName=T("|Head Type|");	
		PropString pHeadType(nStringIndex++, kHeadTypes.sorted(), sHeadTypeName);	
		pHeadType.setDescription(T("|Defines the Head Type|"));
		pHeadType.setCategory(category);
		sHeadType = pHeadType;
	
		String sHeadHeightName=T("|Head Height|");	
		PropDouble pHeadHeight(nDoubleIndex++, U(5), sHeadHeightName, _kLength);	
		pHeadHeight.setDescription(T("|Defines the height of the head|"));
		pHeadHeight.setCategory(category);
		dHeadHeight = pHeadHeight;
		
		String sHeadDiameterName=T("|Head Diameter|");	
		PropDouble pHeadDiameter(nDoubleIndex++, U(0), sHeadDiameterName, _kLength);	
		pHeadDiameter.setDescription(T("|Defines the diameter of the head|"));
		pHeadDiameter.setCategory(category);
		dHeadDiameter = pHeadDiameter;
	
	}
	else
	{ 
//		String text;
//		PrintMap(text, mapSimpleComponent, 0);			
		//_Map.writeToXmlFile("c:\\temp\\debugFastenerMap.xml");
	}		
//endregion 


	if (bDebug)
		reportNotice("\n" + scriptName() + "\nMainDiameter: " + dMainDiameter + 
			"\nFastenerLength: " + dFastenerLength + "\nHeadType: " + sHeadType +
			"\nHeadHeight:"+ dHeadHeight + "\nsinkDiameter"+dSinkDiameter);


// entity coordinate system
	CoordSys cs(_Pt0,_XE, _YE,_ZE);

	PLine plSimples[0], plThreads[0];
	Body bdMain,bdHead;
	Point3d pt0(0, 0, 0);
	
	double radius = dHeadDiameter<=0? .9 * dMainDiameter:dHeadDiameter*.5;
	if (dPilotDiameter<=0)
		dPilotDiameter = .85 * dMainDiameter;
		
//region Head Composition
	
	//region General
	
	//Head Height
	// assuming rules of square nut height for all types if not specified
	double headHeight = dHeadHeight;
	if (headHeight<=0)
	{
		if (dMainDiameter<U(5))			headHeight=U(3.5);
		else if (dMainDiameter<=U(6))	headHeight=U(4);
		else if (dMainDiameter<=U(8))	headHeight=U(5);
		else if (dMainDiameter<=U(10))	headHeight=U(6);
		else if (dMainDiameter<=U(12))	headHeight=U(8);
		else if (dMainDiameter<=U(16))	headHeight=U(12);
		else 							headHeight=.6*dMainDiameter;
		
		if (sHeadType == kOvalHead)
			headHeight *= .5;
	}

	// Extrude along half circle
	PLine plPath(_ZW);
	plPath.addVertex(_PtW+_XW * radius);
	plPath.addVertex(_PtW-_XW * radius, _PtW+_YW * radius);	
	CoordSys rot;rot.setToRotation(180, _ZW, _PtW);
	//plPath.vis(3);
	//endregion 

	PLine plHead;
	plHead.createCircle(_PtW, _ZW, .5*dMainDiameter);

	//region Button Head or Round Head
	if (sHeadType == kButtonHead || sHeadType == kRoundHead)
	{ 
	// add tolerance cylinder: avoid extruding along a path where the end segment is an arc
		double tol = sHeadType == kRoundHead? dEps:dMainDiameter*.4;
		bdMain.addPart(Body(_PtW, _PtW + _ZW * (sHeadType == kRoundHead?1:.5)*headHeight, tol));		

		PLine plShape(_YW);
		plShape.addVertex(_PtW+_XW * tol);
		plShape.addVertex(_PtW+_XW * radius);
		plShape.addVertex(_PtW+_XW * tol+_ZW * headHeight, tan(-22.5));
		plShape.vis(1);

		bdHead = Body(plShape, plPath, 16);
		bdMain.addPart(bdHead);
		
	// copy rotated	
		bdHead.transformBy(rot);
		bdMain.addPart(bdHead);
		//bdMain.vis(2);
		
		plHead.createCircle(_PtW, _ZW,radius);
	}//endregion 

	//region Flat Head
	else if (sHeadType == kFlatHead)
	{ 
		if (dHeadDiameter<=0)
			dHeadDiameter = 1.9 * dMainDiameter;		
		
		double dCylindHeight = .2 * dMainDiameter < U(2) ? .2 * dMainDiameter : U(2);
		double dConicalHeight = radius;
		if (dHeadHeight<=0)
			dHeadHeight = dCylindHeight+dConicalHeight;
		else
		{ 
			dCylindHeight = .1*dHeadHeight< U(2) ? .1 * dCylindHeight : U(2);
			dConicalHeight = dHeadHeight - dCylindHeight;
		}

		bdHead = Body(pt0, Point3d(0,0,-dCylindHeight), .5*dHeadDiameter);	
		bdHead.addPart(Body(Point3d(0,0,-dCylindHeight),Point3d(0,0,-dCylindHeight-dConicalHeight), .5*dHeadDiameter, .5*dPilotDiameter));;	
		bdMain.addPart(bdHead);

		plHead.createCircle(Point3d(0,0,-dCylindHeight-dConicalHeight), _ZW,.5*dPilotDiameter);
		plSimples.append(plHead);
		plHead.createCircle(_PtW, _ZW,.5*dHeadDiameter);
	}//endregion 

	//region Hex Head
	else if (sHeadType==kHexHead || sHeadType==kExteriorFlange)
	{ 
	// define a hexagon
		plHead = Hexagon(CoordSys(), radius);
		bdHead = HexHead(plHead, 0,radius*2, headHeight, 2);// 2 = facets on top side
		plSimples.append(plHead);
		
	// Exterior Flange
		if (sHeadType==kExteriorFlange)
		{ 
			double flangeHeight = headHeight * .1<U(1)?headHeight * .2:headHeight * .1;
			Body bd (_PtW, _PtW + _ZW * flangeHeight, radius*1.2);
			bdHead.addPart(bd);
			plHead = PLine(_ZW);
			plHead.createCircle(_PtW, _ZW, radius * 1.2);
			plSimples.append(plHead);
		}
		bdMain.addPart(bdHead);
	}//endregion 
	
	//region Interior Flange Head  (Cylinder)
	else if (sHeadType == kInteriorFlange)
	{ 
		bdHead = Body(pt0, Point3d(0,0,headHeight), radius);
		
		double flangeHeight = headHeight * .1<U(1)?headHeight * .2:headHeight * .1;
		Body bd (pt0, pt0 + _ZW *flangeHeight, radius*1.1);//assumed washer thickness
		bdHead.addPart(bd);	
		bdMain.addPart(bdHead);
		
		plHead.createCircle(_PtW, _ZW, radius * 1.1 );
	}//endregion 	
		
	//region Oval Head
	else if (sHeadType == kOvalHead)
	{ 
	// add tolerance cylinder: avoid extruding along a path where the end segment is an arc
		double tol = dEps;
		bdMain.addPart(Body(_PtW, _PtW + _ZW * headHeight, tol));		

		double dCylindHeight = .2 * dMainDiameter < U(1) ? .2 * dMainDiameter : U(1);
		double dConicalHeight = radius;
		if (dHeadHeight<=0)
			dHeadHeight = dCylindHeight+dConicalHeight;
		else
		{ 
			dCylindHeight = .1*dHeadHeight< U(2) ? .1 * dCylindHeight : U(2);
			dConicalHeight = dHeadHeight - dCylindHeight;
		}

		bdHead = Body(pt0, Point3d(0,0,-dCylindHeight), radius);	
		bdHead.addPart(Body(Point3d(0,0,-dCylindHeight),Point3d(0,0,-dCylindHeight-dConicalHeight), radius, .5*dPilotDiameter));
		bdMain.addPart(bdHead);

		PLine plShape(_YW);
		plShape.addVertex(_PtW+_XW * tol);
		plShape.addVertex(_PtW+_XW * radius);
		plShape.addVertex(_PtW+_XW * tol+_ZW * headHeight, tan(-11.5));
		//plShape.addVertex(_PtW+_XW * tol+_ZW * headHeight);
		//plShape.vis(1);

		bdHead = Body(plShape, plPath, 16);
		bdMain.addPart(bdHead);

	// copy mirrored	
		CoordSys rot;rot.setToRotation(180, _ZW, _PtW);
		bdHead.transformBy(rot);
		bdMain.addPart(bdHead);
	
		plHead.createCircle(_PtW, _ZW, radius);
		//bdMain.vis(6);
	}//endregion	

	//region Pan Head
	else if (sHeadType == kPanHead)
	{ 
	// add tolerance cylinder: avoid extruding along a path where the end segment is an arc
		double tol = dEps;
		bdMain.addPart(Body(_PtW, _PtW + _ZW * headHeight, tol));			
		
		
		bdHead = Body(_PtW,_PtW+_ZW*.5*headHeight, 	radius);
		bdMain.addPart(bdHead);

		PLine plShape(_YW);
		plShape.addVertex(_PtW+_XW * tol);
		plShape.addVertex(_PtW+_XW * radius);
		plShape.addVertex(_PtW+_XW * tol+_ZW * .5*headHeight, tan(-11.5));
		//plShape.addVertex(_PtW+_XW * tol+_ZW * .5*headHeight);
		plShape.transformBy(_ZW * .5 * headHeight);
		//plShape.vis(1);

		bdHead = Body(plShape, plPath, 16);
		bdMain.addPart(bdHead);

	// copy mirrored	
		CoordSys rot;rot.setToRotation(180, _ZW, _PtW);
		bdHead.transformBy(rot);
		bdMain.addPart(bdHead);
		
		plHead.createCircle(_PtW, _ZW, radius);
		//bdMain.vis(6);
	}//endregion

	//region Socket Head  (Cylinder)
	else if (sHeadType == kSocketHead)
	{ 
		bdHead = Body(pt0, Point3d(0,0,-headHeight), radius);	
		bdMain.addPart(bdHead);
		
		plHead.createCircle(_PtW, _ZW, radius);
	}//endregion 	

	//region Threaded Head  (Cylinder)
	else if (sHeadType == kThreadedEnd)
	{ 
		bdHead = Body(pt0, Point3d(0,0,-headHeight), .5*dMainDiameter);	
		bdMain.addPart(bdHead);
		
		plHead.createCircle(_PtW, _ZW, .5*dMainDiameter);
	}//endregion 	

	//region Truss
	else if (sHeadType == kTrussHead)
	{ 
		PLine plShape(_YW);
		plShape.addVertex(_PtW+_XW * dEps);
		plShape.addVertex(_PtW+_XW * radius);
		plShape.addVertex(_PtW+_XW * dEps+_ZW * headHeight, tan(-22.5));
		plShape.addVertex(_PtW+_XW * dEps+_ZW * headHeight);
		//plShape.convertToLineApprox(dEps);
		//plShape.vis(1);

		bdHead = Body(plShape, plPath, 16);
		bdMain.addPart(bdHead);
		
	// copy mirrored	
		CoordSys rot;rot.setToRotation(180, _ZW, _PtW);
		bdHead.transformBy(rot);
		bdMain.addPart(bdHead);

	// add tolerance cylinder
		bdMain.addPart(Body(_PtW, _PtW + _ZW * headHeight, dEps));
		//bdMain.vis(2);
		
		plHead.createCircle(_PtW, _ZW, radius);
	}//endregion 

	plSimples.append(plHead);	

//Head Composition //endregion 		
		


//region Main body of screw
	
	if (dFastenerLength>dEps)
	{
		if (dThreadLength > dFastenerLength)dThreadLength = dFastenerLength;
		double dTipLength = .5*dMainDiameter /tan(dTipLengthAngle);
		int bHasThread = dThreadLength > 0;
		if (!bHasThread)
		{ 
			dThreadLength = dFastenerLength - dTipLength;
			bHasThread = true;
		}

		Point3d pt3 = pt0 - _ZW * dFastenerLength;
		Point3d pt2 = pt3 +_ZW*(dTipLength>0?dTipLength:0);
		Point3d pt1 = pt2 + _ZW *(dThreadLength>dTipLength?dThreadLength-dTipLength:dTipLength);
//		Point3d pt2 = pt0 - _ZW * dLengthNoThread;
//		Point3d pt3 = pt2 - _ZW * (dThreadLength-dTipLength);
		if (!bHasThread)pt1 = pt2;
		
	// main shaft
		Body bdCyl(pt0,pt1 , 0.5*dPilotDiameter);
		bdMain.addPart(bdCyl);

	// add thread	
		if (bHasThread)
		{			
			bdCyl=Body(pt1,pt2, .5*dMainDiameter);
			bdMain.addPart(bdCyl);	
		}
	
	// add tip
		if (dTipLength>dEps)
		{ 
			bdMain.addPart(Body(pt2,pt3, .5*dMainDiameter,dEps) );		
		}
		
		
		PLine pl(pt0, Point3d(0, 0 ,- dFastenerLength));

		
//		pl.createCircle(pt0, _ZW, .5 * dSinkDiameter);
//		plSimples.append(pl);
		
		if (dThreadLength>0)
		{ 
			double dL = dFastenerLength - dThreadLength;
			pt1 = pt0 - _ZW * dL;
			plSimples.append(PLine(pt0, pt1));

			pl.createCircle(pt1, _ZW, .5 * dMainDiameter);
			plThreads.append(pl);
			plThreads.append(PLine(pt1, pt3));
		}
		else
		{ 
			pt1 = pt0 - _ZW * dFastenerLength;
			plSimples.append(PLine(pt0, pt1));
		}

//HSB-23919
//		pl.createCircle(pt3, _ZW, .5 * dMainDiameter);
//		plSimples.append(pl);
//		pl.transformBy(cs);pl.vis(2);
		
		pt1.transformBy(cs);pt1.vis(1);
		pt2.transformBy(cs);pt2.vis(2);
		pt3.transformBy(cs);pt3.vis(3);
		
	}
	
// Main body of screw //endregion 

//region Draw
	bdMain.transformBy(cs);
	//if (bDebug)bdMain.vis(6);
	dp.draw(bdMain);
	
	//Debug
	if (_ThisInst.handle()!="")  // is db resident
	{
		dp.textHeight(U(20));
	// draw solid in side view		
		CoordSys csAlign;
		csAlign.setToAlignCoordSys(_Pt0,_XE, _YE,_ZE, _Pt0-_XE*U(80),-_ZE, _YE,_XE)	;
		bdMain.transformBy(csAlign);
		dp.draw(bdMain);
		
	// draw scriptName		
		dp.draw(sHeadType+"\n"+scriptName(),_Pt0 + _XE*U(30), _XE,_YE,1,0);
	}

// Draw simple linework
	if (plSimples.length()>0)
	{ 
		Display dpS(bIsResident?2:-1);
		dpS.showInDxa(true);
		dpS.showInDispComp(_kSimpleModel);		
		for (int i=0;i<plSimples.length();i++) 
		{ 
			plSimples[i].transformBy(cs);
			dpS.draw(plSimples[i]); 
//			if (bIsResident)
//			{
//				dpS.draw(PlaneProfile(plSimples[i]), _kDrawFilled,60);
//			} 
		}//next i	
	}
// Draw threads linework
	if (plThreads.length()>0)
	{ 
		Display dpS(bIsResident?6:-1);
		dpS.showInDxa(true);
		dpS.showInDispComp(_kThread);		
		for (int i=0;i<plThreads.length();i++) 
		{ 
			plThreads[i].transformBy(cs);
			dpS.draw(plThreads[i]); 
//			if (bIsResident)
//			{
//				dpS.draw(PlaneProfile(plThreads[i]), _kDrawFilled,60);
//			} 
		}//next i	
	}
//endregion 






	

	







#End
#BeginThumbnail



#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints">
        <int nm="BreakPoint" vl="497" />
        <int nm="BreakPoint" vl="598" />
        <int nm="BreakPoint" vl="550" />
        <int nm="BreakPoint" vl="547" />
        <int nm="BreakPoint" vl="509" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-23919 The simple wireframe no longer displays the circle at the tip of the screw." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="7" />
      <str nm="DATE" vl="4/22/2025 11:44:52 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HB-23876  tip angle adjusted" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="6" />
      <str nm="DATE" vl="4/14/2025 4:59:18 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-23746 tip angle adjusted, hex head display unified" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="5" />
      <str nm="DATE" vl="3/28/2025 11:33:24 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-23716 supporting simple wireframe and thread display" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="4" />
      <str nm="DATE" vl="3/17/2025 2:00:41 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-23184 flat head further improved" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="3" />
      <str nm="DATE" vl="1/24/2025 3:56:29 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-23184 fastener length corrected, head types improved" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="1/24/2025 1:40:10 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-22599 supporting all predefined head types" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="9/17/2024 11:50:57 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-22599 initial version to display wood screws" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="8/30/2024 4:21:48 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End