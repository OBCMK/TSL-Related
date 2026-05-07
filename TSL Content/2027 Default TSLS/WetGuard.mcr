#Version 8
#BeginDescription
#Versions
Version 1.2 10.04.2024 HSB-21860 panel is now supporting DataLink reference

Version 1.1 25.01.2024 HSB-21123 shopdrawing requests added
Version 1.0 15.01.2024 HSB-21120 initial version


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//region <History>
// #Versions
// 1.2 10.04.2024 HSB-21860 panel is now supporting DataLink reference , Author Thorsten Huck
// 1.1 25.01.2024 HSB-21123 shopdrawing requests added , Author Thorsten Huck
// 1.0 15.01.2024 HSB-21120 initial version , Author Thorsten Huck

/// <insert Lang=en>
/// Select entities
/// </insert>

// <summary Lang=en>
// This tsl creates 
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "WetGuard")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Revert Distribution|") (_TM "|Select Tool|"))) TSLCONTENT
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

	String sDialogLibrary = _kPathHsbInstall + "\\Utilities\\DialogService\\TslUtilities.dll";
	String sClass = "TslUtilities.TslDialogService";	
	String listSelectorMethod = "SelectFromList";
	String optionsMethod = "SelectOption";
	String simpleTextMethod = "GetText";
	String askYesNoMethod = "AskYesNo";
	String showNoticeMethod = "ShowNotice";
	String showMultilineNotice = "ShowMultilineNotice";

//region Color and view	
	int bIsDark;{int n = getBackgroundTrueColor();bIsDark = ((rgbR(n) + rgbB(n) + rgbG(n)) / 3 < 127);}
	int grey = bIsDark?rgb(199,200,202):rgb(99,100,102);
	int white = bIsDark?rgb(255,255,255):rgb(0,0,0);	
	
	int lightblue = rgb(204,204,255);
	int blue = rgb(69,84,185);	
	int darkblue = rgb(26,50,137);	
	int yellow = rgb(241,235,31);
	int darkyellow = rgb(254, 204, 102);
	int orange = rgb(242,103,34);
	int red = rgb(205,32,39);
	int purple = rgb(147,39,143);
	int petrol = rgb(16,86,137);
	int green = rgb(19,155,72);	

	Vector3d vecXView = getViewDirection(0);
	Vector3d vecYView = getViewDirection(1);
	Vector3d vecZView = getViewDirection(2);
	double dViewHeight = getViewHeight();	
//endregion 	
	
	String kDataLink = "DataLink";
//end Constants//endregion

//region Functions
	

	//region Function: createPainter
	// Creates a painter definition in a given collection if at least one object can be found in the database
	// sPainters: existing painters + new painter on success
	// type: the entity type
	// filter: the painter filter
	// format: the painter format
	// collectionName: the collectionName of the painter
	// name: the name of the painter definition	
		void createPainter(String& sPainters[], String type, String filter, String format, String collectionName, String name)
		{ 
			if (sPainters.findNoCase(name,-1)<0)
			{ 
				Entity ents[0];
				if (type.find("Beam",0,false)==0)
					ents= Group().collectEntities(true, Beam(), _kModelSpace);
				else if (type.find("Panel",0,false)==0)
					ents= Group().collectEntities(true, Sip(), _kModelSpace);
				else if (type.find("Sheet",0,false)==0)
					ents= Group().collectEntities(true, Sheet(), _kModelSpace);
				else 
					return;
					
				String painter = collectionName + name;
				PainterDefinition pd(painter);	
				if (!pd.bIsValid() && ents.length()>0)
				{ 
					pd.dbCreate();
					if (pd.bIsValid())
					{ 
						pd.setType(type);
						if (filter.length()>0)pd.setFilter(filter);
						if (format.length()>0)pd.setFormat(format);
					}
				}				
				if (sPainters.findNoCase(name,-1)<0 && pd.bIsValid())
					sPainters.append(name);		
			}			
		}//endregion
	
	//region Function orderPlaneProfiles
	// returns an ordered list of profiles
	// vecDir: the direction to order
	void orderPlaneProfiles(PlaneProfile& pps[], Vector3d vecDir)
	{ 
		for (int i=0;i<pps.length();i++) 
			for (int j=0;j<pps.length()-1;j++) 
			{
				double da = vecDir.isParallelTo(pps[j].coordSys().vecX()) ? pps[j].dX() : pps[j].dY();
				double db = vecDir.isParallelTo(pps[j+1].coordSys().vecX()) ? pps[j+1].dX() : pps[j+1].dY();
				
				Point3d pta = pps[j].ptMid() - vecDir * .5 * da;
				Point3d ptb = pps[j+1].ptMid() - vecDir * .5 * db;
				
				if (vecDir.dotProduct(_Pt0-pta)>vecDir.dotProduct(_Pt0-ptb))
					pps.swap(j, j + 1);
			}	
		return;
	}//End orderPlaneProfiles //endregion

//endregion 


//region PreRequisites Painters and Dimstyles

	//region Painters

	String tDisabledEntry = T("<|Disabled|>");
	String tBySelection = T("<|bySelection|>");
	String tPDFloor= T("|Floor|"), tPDRoof = T("|Roof|"), tPDFloorRoof = T("|Floor & Roof |");
	
// Get or create default painter definition
	String sPainterCollection = "TSL\\WetGuard\\";
	String sPainters[0],sAllPainters[] = PainterDefinition().getAllEntryNames().sorted();
	for (int i=0;i<sAllPainters.length();i++) 
	{ 
		if (sPainterCollection.length()<1 || sAllPainters[i].find(sPainterCollection,0,false)==0)
		{
			PainterDefinition pd(sAllPainters[i]);
			if (!pd.bIsValid()){continue;}
			
		// add painter name	
			String name = sAllPainters[i];
			name = name.right(name.length() - sPainterCollection.length());
			if (sPainters.findNoCase(name,-1)<0)// && name!=tSelectionPainter)
				sPainters.append(name);
		}		 
	}//next i
	
// Create Default Painters	
	if (_bOnInsert || _bOnRecalc)
	{ 
		String types[] ={"Panel","Panel","Panel"};
		String names[] ={tPDFloor,tPDRoof,tPDFloorRoof};
		String formats[] ={"@(PosNum:PL5;0)","@(PosNum:PL5;0)","@(PosNum:PL5;0)"};
		String filters[] ={"isParallelWorldZ = 'true'", "isPerpendicularWorldZ = 'false' or isParallelWorldZ = 'true'", "isParallelWorldZ = 'false'"};
		
		for (int i=0;i<types.length();i++) 
			createPainter(sPainters, types[i], filters[i], formats[i], sPainterCollection, names[i]);	
	}

	sPainters.sorted();	
	sPainters.insertAt(0, tBySelection);
	sPainters.insertAt(0, tDisabledEntry);
	//END Painters //endregion

	//region DimStyles
	// Find DimStyle Overrides, order and add Linear only
	String sDimStyles[0], sSourceDimStyles[0];
	{ 
	// append potential linear overrides	
		String sOverrides[0];
		for (int i=0;i<_DimStyles.length();i++) 
		{ 
			String dimStyle = _DimStyles[i]; 
			int n = dimStyle.find("$0", 0, false);	// indicating it is a linear override of the dimstyle
			if (n>-1 && sSourceDimStyles.find(dimStyle,-1)<0)
			{
				sDimStyles.append(dimStyle.left(n));
				sSourceDimStyles.append(dimStyle);
			}
		}//next i
		
	// append all non overrides	
		for (int i = 0; i < _DimStyles.length(); i++)
		{
			String dimStyle = _DimStyles[i]; 
			int nx = dimStyle.find("$", 0, false);	// <0 it is not any override of the dimstyle
			if (nx<0 && sDimStyles.findNoCase(dimStyle)<0)
			{ 
				sDimStyles.append(dimStyle);
				sSourceDimStyles.append(dimStyle);				
			}
		}

	// order alphabetically
		for (int i=0;i<sDimStyles.length();i++) 
			for (int j=0;j<sDimStyles.length()-1;j++) 
				if (sDimStyles[j]>sDimStyles[j+1])
				{
					sDimStyles.swap(j, j + 1);
					sSourceDimStyles.swap(j, j + 1);
				}
	}//endregion
		
//PreRequisites //endregion 

//region Properties


category = T("|Filter|");
	String sPainterName=T("|Filter|");	
	PropString sPainter(nStringIndex++, sPainters, sPainterName,2);	
	sPainter.setDescription(T("|Defines the painter definition which will be used to filter items|"));
	sPainter.setCategory(category);
	sPainter.setReadOnly(_bOnInsert || bDebug ? false : _kHidden);



category = T("|Display|");
	String sDimStyleName=T("|Dimstyle|");	
	PropString sDimStyle(nStringIndex++, sDimStyles, sDimStyleName);	
	sDimStyle.setDescription(T("|Defines the Dimstyle|"));
	sDimStyle.setCategory(category);
	String dimStyle = sSourceDimStyles[sDimStyles.find(sDimStyle,0)];
	if (_DimStyles.findNoCase(dimStyle ,- 1) < 0)dimStyle = _DimStyles.first();

	String sTextHeightName=T("|Text Height|");	
	PropDouble dTextHeight(nDoubleIndex++, U(100), sTextHeightName,_kLength);	
	dTextHeight.setDescription(T("|Defines the text height|") + T(", |0 = byDimstyle|"));
	dTextHeight.setCategory(category);	
	
	
//End Properties//endregion 



//region OnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
	// silent/dialog
		if (_kExecuteKey.length()>0 && TslInst().getListOfCatalogNames(scriptName()).findNoCase(_kExecuteKey,-1)>-1)
			setPropValuesFromCatalog(_kExecuteKey);						
	// standard dialog	
		else	
			showDialog();
		
	
	
	// prompt for sips
		Entity ents[0];
		PrEntity ssE(T("|Select panels|"), Sip());
		if (ssE.go())
			ents.append(ssE.set());
		
		
		PainterDefinition pd(sPainterCollection+sPainter);
		if (pd.bIsValid())
			ents= pd.filterAcceptedEntities(ents);
		
	
	
	// create TSL
		TslInst tslNew;
		Entity entsTsl[] = {};					
		int nProps[]={};			double dProps[]={dTextHeight};				String sProps[]={sPainter,sDimStyle};
		Map mapTsl;	
					
						
		for (int i=0;i<ents.length();i++) 
		{ 
			Sip sip = (Sip)ents[i];
			GenBeam gbsTsl[] = {sip};			
			Point3d ptsTsl[] = {sip.ptCen()};
			tslNew.dbCreate(scriptName() , sip.vecX() ,sip.vecY(),gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);			 
		}//next i
		
		eraseInstance();
		return;
	}			
//endregion 

//region Products
	String model = "Wetguard ® 200 SA";
	String manufacturer = "Siga";
	double dWidths[] = { U(390), U(780), U(1560)};
	String sArticles[] = { "8220-039050", "8220-078050", "8220-156050"};
	int nRolls[] = { 64, 32, 16}; // rolls per palette
	int colors[] ={40,140,210};
	double dLength = U(50000);
	double dOverlap = U(150);
//endregion 

//region Panel standards
	if (_Sip.length()<1)
	{
		reportMessage("\n" + scriptName() + ": " +T("|Invalid reference.|") + " " + T("|Tool will be deleted|"));
		eraseInstance();
		return;
	}

	Sip sip = _Sip[0];
	Vector3d vecX = sip.vecX();
	Vector3d vecY = sip.vecY();
	Vector3d vecZ = sip.vecZ();
	Point3d ptCen = sip.ptCenSolid();
	double dH = sip.dH();
	vecX.vis(ptCen,1);vecY.vis(ptCen,3);vecZ.vis(ptCen,150);
	
	assignToGroups(sip, 'T');
	
	PLine plOpenings[] = sip.plOpenings();
	PLine plEnvelope = sip.plEnvelope();
	Body bd = sip.envelopeBody(true, false);
	SipEdge edges[] = sip.sipEdges();
	SipStyle style(sip.style());
	
	int bFlip = _Map.getInt("flip");
	Vector3d vecDir = (bFlip ?- 1 : 1) * vecY;
	Line lnX(_Pt0, vecX);
	Line lnY(_Pt0, vecDir);
	if (bDebug)
	{ 
		Display dp(1); dp.draw(scriptName(), _Pt0, _XW, _YW, 0, 0);
	}
	double y1 = dWidths[0], y2 = dWidths[1], y3 = dWidths[2];

	
//End Panel standards//endregion 





//region Get Face
	Vector3d vecFace = vecZ;
	if (!vecFace.isPerpendicularTo(_ZW) && vecFace.dotProduct(_ZW)<0)
		vecFace *= -1;
	
	Point3d ptFace = ptCen + .5 * vecFace * dH;
	Plane pnFace(ptFace, vecFace);
	CoordSys csFace(ptFace, vecX, vecX.crossProduct(-vecFace), vecFace);
	PlaneProfile ppFace(csFace);
	ppFace.unionWith(bd.extractContactFaceInPlane(pnFace, dEps));
	
	
	PlaneProfile ppNet = ppFace;
	ppNet.shrink(-dH);
	ppNet.removeAllOpeningRings();	
//	ppNet.shrink(-y2);
//	ppNet.shrink(y2);	
	//ppNet.vis(3);
	
	PlaneProfile ppBox; ppBox.createRectangle(ppNet.extentInDir(vecX), vecX, vecY);

	double textHeight = dTextHeight;
	Display dp(4);
	dp.dimStyle(dimStyle);
	if (dTextHeight<0)
		textHeight = dp.textHeightForStyle("O", dimStyle);
	dp.textHeight(textHeight);
//	dp.draw(ppFace, _kDrawFilled, 90);
//	dp.draw(ppNet);

	int nt = 85;
	Map mapRequests,mapRequest;
	mapRequest.setString("Stereotype", scriptName());
	mapRequest.setString("ParentUID", sip.handle());
	mapRequest.setString("dimStyle", dimStyle);
	mapRequest.setDouble("textHeight", textHeight);	
	mapRequest.setVector3d("AllowedView", vecZ);
	mapRequest.setInt("AlsoReverseDirection", true);
	
	mapRequest.setVector3d("vecX", vecX);
	mapRequest.setVector3d("vecY", vecY);
	mapRequest.setDouble("dXFlag", 1);
	mapRequest.setDouble("dYFlag", 0);
	mapRequest.setInt("deviceMode", _kDevice);
	
	
	
//endregion 

//region Grip Management #GM
	addRecalcTrigger(_kGripPointDrag, "_Grip");
	Point3d ptLoc = _Pt0;
	int indexOfMovedGrip = Grip().indexOfMovedGrip(_Grip);	
	int bDragLoc, bDrag = _bOnGripPointDrag && indexOfMovedGrip >- 1 && _kExecuteKey=="_Grip";
	int bOnDragEnd = !_bOnGripPointDrag && indexOfMovedGrip >- 1;
	Grip grip;
	Vector3d vecApplied;
	int nGripLoc = -1;	
	
	if (_Grip.length()>0)
		ptLoc = _Grip[0].ptLoc();		
//endregion 


//region Distribute
	PlaneProfile pps[0];
	PlaneProfile pp1(csFace), pp2(csFace), pp3(csFace);
	double dL1, dL2, dL3;
	double dL = ppNet.dX();
	
	
	Point3d ptStart = ppNet.ptMid() - vecDir * .5 * ppNet.dY(), pt1 = ptStart;
	Point3d ptEnd = ppNet.ptMid() + vecDir * .5 * ppNet.dY();
	
	int cntMax = ppNet.dY()/dWidths[0], cnt;
	double area;
	
	int n = 2;
	while ((vecDir.dotProduct(ptEnd-pt1))>0  && cntMax>cnt)
	{ 
	
		double range = vecDir.dotProduct(ptEnd - pt1) + dH;		
		double d = range / dWidths[n];
		while (d<.5 && n>0)
		{ 
			n--;
			d = range / dWidths[n];			
		}

		Point3d pt2 = pt1 + vecDir * dWidths[n];

	// get row profile	
		PlaneProfile ppr;
		ppr.createRectangle(LineSeg(pt1 - vecX * .5 * dL, pt1 + vecX * .5 * dL + vecDir * dWidths[n]), vecX, vecY);
		ppr.intersectWith(ppNet);
		
	// Collect individual rings
		PlaneProfile pprs[0];
		PLine rings[] = ppr.allRings(true, false);
		for (int r=0;r<rings.length();r++) 
		{ 
			PlaneProfile pp(csFace);
			pp.joinRing(rings[r], _kAdd);
			PlaneProfile ppx = pp;
			ppx.intersectWith(ppFace);
			
			double dX = pp.dX();
	
	
			int n2 = 2;
			
			double d = pp.dY();
			if (d<=y1)
			{
				n2 = 0;
				dL1 += dX;
				pp1.unionWith(pp);
			}
			else if (d<=y2)
			{
				n2 = 1;
				dL2 += dX;
				pp2.unionWith(pp);
			}
			else 	
			{
				dL3 += dX;
				pp3.unionWith(pp);			
			}


			Point3d pt = pp.ptMid()-vecDir*.5*(dWidths[n2]-pp.dY());
			Vector3d vec = .5 * (vecX *dX + vecDir * dWidths[n2]);
			pp.createRectangle(LineSeg(pt-vec, pt+vec), vecX, vecY);
			pprs.append(pp);			

			dp.color(colors[n2]);
			//dp.transparency(80);
			
			if (bDrag)
			{
				dp.draw(pp, _kDrawFilled,nt-5);
				dp.draw(pp);
			}
			else if(n2!=2)
			{
				dp.draw(ppx, _kDrawFilled,nt);

				mapRequest.setInt("Transparency", nt);
				mapRequest.setInt("Color", colors[n2]);
				mapRequest.setInt("DrawFilled", _kDrawFilled);
				mapRequest.setPlaneProfile("PlaneProfile", ppx);

				mapRequests.appendMap("DimRequest", mapRequest);

			}
			
			if (bDebug)dp.draw(pp);
			area += pp.area();
		}//next r
					
//		for (int i=0;i<pprs.length();i++) 
//			pprs[i].vis(i);
		pps.append(pprs);

	
		if (ppBox.pointInProfile(pt2)!=_kPointInProfile)
		{ 
			break;
		}
		//pt1.vis(n);
		pt1 += vecDir * (dWidths[n]-dOverlap);
		
		cnt++;
	}

//endregion 

//region Count rows
	Point3d pts3[0];
	for (int i=0;i<pps.length();i++) 
	{ 
		PlaneProfile pp=pps[i];
		Point3d pt = pp.ptMid() + vecX * .5 * pp.dX() + vecDir * .5 * pp.dY(); 
		if (pp.dY()>y2)
		{ 
			//pt.vis(2);
			pts3.append(pt);
		}
		
	}//next i
	pts3 = lnY.orderPoints(lnY.projectPoints(pts3), dEps);
	
//endregion 





//region Symbol
	
	double dSize = textHeight;
	PlaneProfile ppt(csFace);
	PLine plt(vecZ);
	plt.addVertex(ptCen);
	plt.addVertex(ptCen+vecX*2*dSize);
	plt.addVertex(ptCen+vecX*2*dSize+vecDir*dSize);
	plt.close();
	ppt.joinRing(plt, _kAdd);
	//ppt.vis(6);
//endregion 

//region Distribute symbol locations
	PlaneProfile ppShapes[] = { pp1, pp2, pp3};
	for (int i=0;i<ppShapes.length();i++) 
	{ 
		PlaneProfile ppShape = ppShapes[i]; 
		PLine rings[] = ppShape.allRings(true, false);
		for (int r=0;r<rings.length();r++) 
		{ 
			int c = colors[i];
			PlaneProfile pp(csFace);
			pp.joinRing(rings[r], _kAdd);
			Point3d pt = pp.ptMid() + vecX * .5 * pp.dX() - vecDir * .5 * pp.dY();

			pp.shrink(-textHeight);
			Point3d pts[] = pp.intersectPoints(Plane(pt, vecDir), true, false);
			pts = lnX.orderPoints(pts);
			if (pts.length()>0)
				pt = pts.last();
				
			Point3d ptNearest = ppFace.closestPointTo(pt);
			pt += vecDir * vecDir.dotProduct(ptNearest - pt);
			//pt.vis(4);	
			
			PlaneProfile ppSym = ppt;
			ppSym.transformBy(pt - ptCen);
			
			dp.color(c);
			dp.draw(ppSym, _kDrawFilled,70);
			dp.draw(ppSym);

			mapRequest.removeAt("Text", true);
			mapRequest.setInt("Transparency", 70);
			mapRequest.setInt("Color", c);
			mapRequest.setInt("DrawFilled", _kDrawFilled);
			mapRequest.setPlaneProfile("PlaneProfile", ppSym);
			mapRequests.appendMap("DimRequest", mapRequest);
			
			mapRequest.setInt("DrawFilled", _kDrawAsCurves);
			mapRequests.appendMap("DimRequest", mapRequest);

			if (i==2 && r==0)
			{ 
				int n = pts3.length();
				if (n>1)
				{
					String text = n + "x";
					dp.draw(text, pt+(vecX*3*dSize+.5*vecDir*dSize), vecX, vecY, 1, 0,_kDevice);
					
					mapRequest.removeAt("PlaneProfile", true);

					mapRequest.setPoint3d("ptLocation", pt+(vecX*3*dSize+.5*vecDir*dSize));
					mapRequest.setString("Text", text);
					mapRequests.appendMap("DimRequest", mapRequest);
				}
			}
			
			if (_Grip.length()<1)
				ptLoc = pt; // last to be default location
		}
	}//next i
	

	
	
//	
//	pp1.vis(1);
//	pp2.vis(2);
//	pp3.vis(3);
//
//endregion 


//region Grip Management #GM

	
	if (_Grip.length()<1)
	{ 
		Grip gp;
		gp.setPtLoc(ptLoc);
		gp.setName("Location");
		gp.setColor(40);
		gp.setShapeType(_kGSTCircle);	
		
		gp.setVecX(vecX);
		gp.setVecY(vecY);
		
		gp.addHideDirection(vecX);
		gp.addHideDirection(-vecX);
		gp.addHideDirection(vecY);
		gp.addHideDirection(-vecY);	
		
		gp.setToolTip(T("|Drag location of text and show temporarly distribution of the strips|"));
		
		_Grip.append(gp);			
	}
	_ThisInst.setAllowGripAtPt0(_Grip.length()<1);

	_Map.setDouble("Area", area,_kArea);
	String text = _ThisInst.formatObject("@(Area:CU;m:RL0)m²", _Map);
	dp.draw(text, ptLoc, vecX, vecY, 1, 2, _kDevice);
	

	Map m = sip.subMapX(kDataLink);
	m.setEntity("WetGuard", _ThisInst);
	sip.setSubMapX(kDataLink, m);	
//endregion 




//region Hardware
// collect existing hardware
	HardWrComp hwcs[] = _ThisInst.hardWrComps();
	
// remove any tsl repType: the assumption is that any hardware component of type _kRTTsl has been attached by this instance
	for (int i=hwcs.length()-1; i>=0 ; i--) 
		if (hwcs[i].repType() == _kRTTsl)
			hwcs.removeAt(i); 

// declare the groupname of the hardware components
	String sHWGroupName;
	// set group name
	{ 
	// element
		// try to catch the element from the parent entity
		Element elHW =sip.element(); 
		if (elHW.bIsValid()) 	
			sHWGroupName=elHW.elementGroup().name();
	// loose
		else
		{
			Group groups[] = _ThisInst.groups();
			if (groups.length()>0)	sHWGroupName=groups[0].name();
		}		
	}


// Add components to hardware
	
	{ 
		
		for (int i=0;i<pps.length();i++) 
		{ 
			double dScaleX= pps[i].dX();
			double dScaleY= pps[i].dY();
			
			if (dScaleX<dEps){ continue;}
			
			String articleNumber = sArticles[2];
			if (dScaleY<=dWidths[0])
			{
				dScaleY = dWidths[0];
				articleNumber = sArticles[0];
			}
			else if (dScaleY<=dWidths[1])
			{ 
				dScaleY = dWidths[1];
				articleNumber = sArticles[1];
			}	
			
			
			HardWrComp hwc(articleNumber,1); // the articleNumber and the quantity is mandatory
			hwc.setModel(model);
			hwc.setManufacturer(manufacturer);
			//hwc.setDescription(sHWDescription);
			//hwc.setMaterial(sHWMaterial);
			//hwc.setNotes(sHWNotes);
			
			hwc.setGroup(sHWGroupName);
			hwc.setLinkedEntity(sip);	
			hwc.setCategory("Tape");
			hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
			
			hwc.setDScaleX(dScaleX);
			hwc.setDScaleY(dScaleY);
			hwc.setDScaleZ(0);
			
		// cumulate length wih existing entry	
			int n=-1;
			for (int i=0;i<hwcs.length();i++) 
			{ 
				HardWrComp h= hwcs[i]; 
				if (h.articleNumber() != articleNumber)continue;
				n = i;
				break;
			}//next i
			if (n>-1)
				hwcs[n].setDScaleX(hwcs[n].dScaleX()+dScaleX);
			else
				hwcs.append(hwc);			
			 
		}//next i

	}

// make sure the hardware is updated
	if (_bOnDbCreated)	setExecutionLoops(2);				
	_ThisInst.setHardWrComps(hwcs);	
	
	
	if (mapRequests.length()>0)
		_Map.setMap("DimRequest[]", mapRequests);
	else
		_Map.removeAt("DimRequest[]", true);	
	
	//endregion


// Trigger RevertDistribution//region
	String sTriggerRevertDistribution = T("|Revert Distribution|");
	addRecalcTrigger(_kContextRoot, sTriggerRevertDistribution );
	if (_bOnRecalc && (_kExecuteKey==sTriggerRevertDistribution || _kExecuteKey==sDoubleClick))
	{
		_Map.setInt("flip", !bFlip);
		setExecutionLoops(2);
		return;
	}//endregion	







#End
#BeginThumbnail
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
A`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`?_9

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
        <int nm="BreakPoint" vl="751" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-21860 panel is now supporting DataLink reference" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="4/10/2024 3:46:49 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-21123 shopdrawing requests added" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="1/25/2024 9:45:02 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-21123 initial version" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="1/15/2024 5:06:26 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End