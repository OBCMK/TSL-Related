#Version 8
#BeginDescription
#Versions
Version 2.2 17.03.2025 HSB-23716 supporting simple wireframe and thread display
Version 2.1 24.01.2025  HSB-23184 flat head further improved
Version 2.0 24.01.2025 HSB-23184 displaying metric bolts / screws, derived from HSB_FA_SCREW

This Tsl generates the solid model for the specified type of fastener assembly component and is not intended for insertion into the drawing.





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
//region <History>
// #Versions
// 2.2 17.03.2025 HSB-23716 supporting simple wireframe and thread display , Author Thorsten Huck
// 2.1 24.01.2025  HSB-23184 flat head further improved , Author Thorsten Huck
// 2.0 24.01.2025 HSB-23184 displaying metric bolts / screws, derived from HSB_FA_SCREW , Author Thorsten Huck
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

//region Functions
	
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

	
	double dHeadAngle;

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
	double dFacet= .1*radius;
	
	
	
//region Head Composition

	//Legacy: accept hexagon screws as hexHead
	if (sHeadType.find("Heaxagon screws",0,false)==0)
		sHeadType = kHexHead;
	
	
	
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
		//plShape.vis(1);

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

		bdHead = Body(pt0, Point3d(0,0,-dCylindHeight), radius);	
		bdHead.addPart(Body(Point3d(0,0,-dCylindHeight),Point3d(0,0,-dCylindHeight-dConicalHeight), .5*dHeadDiameter, .5*dMainDiameter));	
		bdMain.addPart(bdHead);

		plHead.createCircle(Point3d(0,0,-dCylindHeight-dConicalHeight), _ZW,.5*dPilotDiameter);
		plSimples.append(plHead);
		plHead.createCircle(_PtW, _ZW,.5*dHeadDiameter);
	}//endregion 

	//region Hex Head
	else if (sHeadType==kHexHead || sHeadType==kExteriorFlange)
	{ 
	// define a hexagon
		PLine plHex;
		for (int i = 0; i < 6; i++)
		{
			double angle= i*60;
			Point3d pt (radius*cos(angle), radius*sin(angle),0);
			plHex.addVertex(pt);
		}
		plHex.close();
		plHead = plHex;
		bdHead = Body(plHex, _ZW*headHeight,1);

	// inner radius of the hex
		double dInnerRadius = radius/2*sqrt(3);
		
	// apply cuts to the nut	
		for (int i = 0; i < 6; i++)
		{
			double angle= i*60;
			Point3d pt (dInnerRadius *cos(angle), dInnerRadius *sin(angle),0);
			Vector3d vecC(cos(angle), sin(angle),1);
			Cut ct(pt+_ZW*headHeight,vecC);
			bdHead.addTool(ct);	
		}	

	// Exterior Flange
		if (sHeadType==kExteriorFlange)
		{ 
			double flangeHeight = headHeight * .1<U(1)?headHeight * .2:headHeight * .1;
			Body bd (_PtW, _PtW + _ZW * flangeHeight, radius*1.1);
			bdHead.addPart(bd);
			plHead.createCircle(_PtW, _ZW, radius * 1.1 );
		}

		//plHex.transformBy(_ZW * headHeight);
		plSimples.append(plHex);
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
		//bdMain.vis(6);
		plHead.createCircle(_PtW, _ZW, radius);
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
		//bdMain.vis(6);
		
		plHead.createCircle(_PtW, _ZW, radius);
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
		bdHead = Body(Point3d(0,0,(-.1 * radius)), Point3d(0,0,-headHeight), .5*dPilotDiameter);	
		bdMain.addPart(bdHead);
		
		Body facet(Point3d(0, 0 ,(- .1 * radius)),Point3d(0,0,0) ,.5 * dPilotDiameter, .5 * dPilotDiameter - .1 * radius);
		bdMain.addPart(facet);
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
		bdMain.vis(2);
		plHead.createCircle(_PtW, _ZW, radius);
	}//endregion 

	plSimples.append(plHead);	
//Head Composition //endregion 		

//region Main body of screw

	if (dFastenerLength>dEps)
	{
		if (dThreadLength > dFastenerLength)dThreadLength = dFastenerLength;
		int bHasThread = dThreadLength > 0;
		if (!bHasThread)
		{ 
			dThreadLength = dFastenerLength;
			bHasThread = true;
		}
		int bFullThread = abs(dThreadLength - dFastenerLength) < dEps;

		Point3d pt3 = pt0 - _ZW * dFastenerLength;
		Point3d pt2 = pt3 +_ZW*(dFacet>0?dFacet:0);
		Point3d pt1 = pt2 + _ZW *(dThreadLength>dFacet?dThreadLength-dFacet:dFacet);
		Point3d pt1F = pt1 + _ZW * dFacet;
		if (!bHasThread)pt1 = pt2;
		
	// main shaft
		Body bdCyl;
		if (sHeadType == kThreadedEnd)
		{			
			bdCyl=Body(pt0-_ZW*headHeight,pt1F , 0.5*dMainDiameter);	//bdCyl.vis(2);
		}
		else
		{
			bdCyl=Body(pt0,pt1F , 0.5*dMainDiameter);					//bdCyl.vis(2);
		}
		bdMain.addPart(bdCyl);

	// add thread	
		if (bHasThread)
		{			
			bdCyl=Body(pt1,pt2, .5*dPilotDiameter);
			bdMain.addPart(bdCyl);
		
		// add facet between thread and shaft
			if(!bFullThread)
				bdMain.addPart(Body(pt1F,pt1 , 0.5*dMainDiameter, .5*dPilotDiameter));
		}
		bdMain.vis(3);
		
	// add facet
		if (dFacet>dEps)
		{ 
			bdMain.addPart(Body(pt2,pt3, .5*dPilotDiameter,.5*dPilotDiameter-dFacet) );		
		}
		
		
		PLine pl(pt0, Point3d(0, 0 ,- dFastenerLength));
		pl.createCircle(pt0, _ZW, .5 * dSinkDiameter);
		plSimples.append(pl);
		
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
		
	// end of bolt	
		pl.createCircle(pt3, _ZW, .5 * dPilotDiameter);
		plSimples.append(pl);		
		
//		pl.createCircle(pt0, _ZW, .5 * dSinkDiameter);
//		plSimples.append(pl);
		pt0.transformBy(cs);pt0.vis(6);
		pt1.transformBy(cs);pt1.vis(1);
		pt2.transformBy(cs);pt2.vis(2);
		pt3.transformBy(cs);pt3.vis(3);
		
	}
	
// Main body of screw //endregion 

//region Draw
	bdMain.transformBy(cs);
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
			if (bIsResident)
			{
				dpS.draw(PlaneProfile(plSimples[i]), _kDrawFilled,60);
			} 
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
			if (bIsResident)
			{
				dpS.draw(PlaneProfile(plThreads[i]), _kDrawFilled,60);
			} 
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
        <int nm="BreakPoint" vl="16" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-23716 supporting simple wireframe and thread display" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="3/17/2025 1:59:26 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl=" HSB-23184 flat head further improved" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="1/24/2025 4:04:12 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-23184 displaying metric bolts / screws, derived from HSB_FA_SCREW" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="1/24/2025 8:39:36 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End