#Version 8
#BeginDescription
/// Version 1.6   th@hsbCAD.de   27.07.2010
/// Abh‰ngigkeit zum Kabelkanal erg‰nzt
/// Symbole im Kabelschacht zusammengefaﬂt, Darstellung optional von Darstellungskonfiguration abh‰ngig





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// Version 1.6   th@hsbCAD.de   27.07.2010
/// Abh‰ngigkeit zum Kabelkanal erg‰nzt
/// Version 1.5   th@hsbCAD.de   27.07.2010
/// Symbole im Kabelschacht zusammengefaﬂt, Darstellung optional von Darstellungskonfiguration abh‰ngig

// basics and props
	U(1,"mm");
	double dEps = U(0.001);
	
	String sCatRef = "BF-ELEKTROINSTALLATION";// reference to the stored category
	String sFileName = "hsbSymbolRecords.xml";
	String sPath = _kPathHsbCompany+ "\\TSL\\" + sFileName;
	// read symbol def from map and append to property
	Map mapSymbol;	

	String strAssemblyPath = _kPathHsbInstall + "\\Custom\\BfElectra.dll";
	String strType = "hsbSoft.Tsl.Baufritz.TslCall";
	String strFunction = "NewSymbol";


// read the symbols from map	
	if (_Map.hasMap(sCatRef))
		mapSymbol= _Map.getMap(sCatRef);
	else
	{
		Map mapXml;
		mapXml.readFromXmlFile(sPath);
		mapSymbol = mapXml.getMap(sCatRef);
		_Map.setMap(sCatRef, mapSymbol);
	}
	
// collect all symbols which match the category sCatRef	
	String sArInstall[0];// = {T("|None|")};
	for (int i = 0; i < mapSymbol.length();i++)
		if (mapSymbol.hasMap(i))
		{
			Map map = 	mapSymbol.getMap(i);
			sArInstall.append(mapSymbol.keyAt(i));
		}

		
// order entries by name
	for (int i = 0; i < sArInstall.length();i++)
		for (int j= 0; j< sArInstall.length()-1;j++)	
			if (sArInstall[i]<sArInstall[j])
				sArInstall.swap(i,j);
	
	String sPropName0 = T("|Installation|");
	PropString sInstall(0, sArInstall, sPropName0 );
	PropDouble dDiameter(2, U(70), "   " + T("|Diameter|"));
	PropDouble dDepth(3, U(70), "   " + T("|Depth|"));
	PropDouble dElevation(4, U(980), "   " + T("|Elevation|"));
	int nArZone[] = {1,2,3,4,5};//-5,-4,-3,-2,-1,
	PropInt nZone(1, nArZone, "   " + T("|Zone|"),0);		
	nZone.setDescription(T("|The Zone Index is set relative to the side of the installation and represents also the zones -1 to -5.|"));	
	PropInt nToolIndex(2, 0, "   " + T("|Toolindex|"));	
	String sArOffOn[] = {T("|Off|"),T("|On|")};		
	PropString sVacuum(1, sArOffOn, "   " + T("|Vacuum|"),1);

	//String sArViewMode[] = {T("|Plan|"), T("|Element|"),T("|Plan|") + " " +T("|and|") + " " + T("|Element|")};	
	//PropString sViewMode(2,sArViewMode,T("|Display Mode|"));		
	PropString sNumber1(3, "", "   " + T("|Installation index|") + " 1");
	PropString sNumber2(4, "", "   " + T("|Installation index|") + " 2");
	String sAllNumbers[] ={sNumber1,sNumber2};
	PropDouble dScale(0,1,"   " + T("|Scale factor|"));	
	PropDouble dTxtH(1,U(40),"   " + T("|Text Height|"));

	PropString sDimStyle(2,_DimStyles,"   " + T("|Dimstyle|"));
	PropInt nColor (0,3,"   " + T("|Color|"));
	
	
// on insert
	if (_bOnInsert)
	{
		//if (insertCycleCount()>1) { eraseInstance(); return; }
	// set properties from catalog
		setPropValuesFromCatalog(_kExecuteKey);	
		showDialog(T("|_Default|"));
		
		_Pt0 = getPoint();
		
		PrEntity ssE(T("|Select any element to assign the tsl to the corresponding group (optional)|"), Element());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();
		if (ents.length() > 0) 
			_Element.append((Element)ents[0]);

		mapSymbol.readFromXmlFile(sPath );	
		_Map.setInt("onIconSide",true);
		return;
	}
// END on insert________________________________________________________________________________


// on creation
	if (_bOnDbCreated)
	{
		_Map.setMap(sCatRef,mapSymbol);
		_ThisInst.transformBy(Vector3d(0,0,0));	
//		_ThisInst.setPropValuesFromCatalog(sInstall);
	}

// ints
	int nLock1=_Map.getInt("Lock1"), nLock2=_Map.getInt("Lock2");
	int nShowDepends = _Map.getInt("showDepends");
	//int nViewMode = sArViewMode.find(sViewMode);
	
// setReadOnly if link is added by other installation
	if (nLock1)
	{
		sNumber1.setReadOnly(TRUE);
		sNumber1.setDescription(T("|This property is locked as the number is controled by another device|"));
	}
	else
		sNumber1.setDescription(T("|This number indicates the name of the device and may be transferred to other devices by the context menu|"));
	if (nLock2)
	{
		sNumber2.setReadOnly(TRUE);
		sNumber2.setDescription(T("|This property is locked as the number is controled by another device|"));
	}
	else
		sNumber2.setDescription(T("|This number indicates the name of the device and may be transferred to other devices by the context menu|"));

// declare vectors
	Vector3d vx, vy;
	vx = _XW;
	vy = _YW;
	
// detect element side
	int nSide=_Map.getInt("Side");
	if (nSide==0) nSide=1;

// detect possible parent tsl
	TslInst tslParent;
	Entity entParent;
	if (_Map.hasEntity("parent")) 
	{
		entParent= _Map.getEntity("parent");
		_Entity.append(entParent);
		if (!entParent.bIsValid())
		{
			eraseInstance();
			return;	
		}
		else if (entParent.bIsKindOf(TslInst()))
		{
			tslParent = (TslInst)entParent;
		}
	}
	
	// when the user changes the selected installation change this propewrty also in the wirechase
	if (_kNameLastChangedProp == sPropName0 && tslParent.bIsValid() && _Map.hasInt("InstallationIndex"))
	{
		int n = 	 _Map.getInt("InstallationIndex")+4;// is the base increment of the property index
		tslParent.setPropString(n,sInstall);
	}	
	
	
// assignment and element standards
	Element el;
	ElementRoof elRoof;
	Point3d ptElementView = _Pt0;
	if (_Element.length() > 0)
	{
		el = _Element[0];
		Vector3d vxEl, vyEl, vzEl;
		vxEl = el.vecX();
		vyEl = el.vecY();
		vzEl = el.vecZ();
		
		
		// relocation based on element type
		if (el.bIsKindOf(ElementRoof()))
		{
			elRoof = (ElementRoof)el;
			double dRefHeight = elRoof.dReferenceHeight();
			Point3d ptMid=_Pt0-vzEl *(vzEl.dotProduct(_Pt0-el.ptOrg())-.5*elRoof.dReferenceHeight());
			ptMid.vis(6);
			
			//determine side
			double dDist = vzEl.dotProduct(_Pt0-ptMid);
			_Pt0 = _Pt0-vzEl *vzEl.dotProduct(_Pt0-el.ptOrg());
			if (dDist<0)
			{
				_Pt0.transformBy(vzEl* elRoof.dReferenceHeight());
				nSide=-1;
			}
			else
				nSide=1;	
					
			// transform to outer zone
			ElemZone elzo = elRoof.zone(nSide*nZone);
			_Pt0.transformBy(elzo.vecZ()*(elzo.vecZ().dotProduct(elzo.ptOrg()-_Pt0)+elzo.dH()));		
			_Map.setInt("Side",nSide);	

			vx = vxEl;
			vy = vyEl;	
		}	
		else		
		{
			vx = nSide*vxEl;
			vy = -nSide*vzEl;			
			_Pt0 = _Pt0-vyEl *vyEl .dotProduct(_Pt0-el.ptOrg());
		}
		assignToElementGroup(el, TRUE, 0, 'C'); 

					
		//dpElement.addViewDirection(nSide*el.vecZ());
		

		
	// calculate element view ref point	
		if (tslParent.bIsValid() || elRoof.bIsValid())
		{
			if (tslParent.bIsValid())
			{
				ptElementView= tslParent.ptOrg()+vyEl*dElevation;
				
			}
			else
				ptElementView=_Pt0;	
			Vector3d vxHorizontalOffset = _Map.getVector3d("horizontalOffset");
			ptElementView.transformBy(vxHorizontalOffset);
			_Pt0 = ptElementView;	
			// two tooling scenarios arte possible
				// 0: tool is controlled by single installation
				// 1: tool is controlled by wirechase, receives contour by all involved single installations
			String sArInstallationTool[]= {T("|Installation|"),T("|Milling|")};
			String sToolInstallation = tslParent.propString(9);
			int nToolInstallation=sArInstallationTool.find(sToolInstallation,0);
			if (nToolInstallation==1)
			{
				PLine plCirc;
				plCirc.createCircle(ptElementView,el.zone(nSide).vecZ(),dDiameter/2)	;
				plCirc.vis(3);	
				_Map.setPLine("plToolContour",plCirc);			
			}
			else		
			{
				ElemDrill elDr(nZone*nSide,ptElementView,-el.zone(nZone*nSide).vecZ(),dDepth,dDiameter,nToolIndex);
				el.addTool(elDr);
				
			// drill
				Drill dr(ptElementView,ptElementView -el.zone(nZone*nSide).vecZ()*dDepth, dDiameter/2);
				GenBeam gb[] = _Element[0].genBeam();
				dr.excludeMachineForCNC(_kAnyMachine);
				dr.addMeToGenBeamsIntersect(gb);	
				
			}
			// add nonail areas for all zones on this side
			for (int i=0; i<5; i++)
			{
				int nThisZone = (i+1)*nSide;
				if (el.zone(nThisZone).dH()<=0)continue;
				PLine pl;
				pl.createRectangle(LineSeg(ptElementView + (vxEl+vyEl)*.5*(dDiameter),ptElementView - (vxEl+vyEl)*.5*(dDiameter)),vxEl,vyEl);
				ElemNoNail elNN(nThisZone,pl);
				el.addTool(elNN);
			}
			
			
		}
		ptElementView.vis(5);		
		vx.vis(ptElementView,1);
		vy.vis(ptElementView,3);
	}

// Display 
	Display dp(nColor), dpPlan(nColor), dpElement(nColor), dpPlanBemust(nColor);
	dpPlan.dimStyle(sDimStyle);	
	dpPlan.textHeight(dTxtH);
	if (!el.vecZ().isParallelTo(_ZW))	
	{
		dpPlan.addHideDirection(el.vecZ());
		dpPlan.addHideDirection(-el.vecZ());
	}
	dpElement.dimStyle(sDimStyle);	
	dpElement.textHeight(dTxtH);
	int nThisZone = nZone*nSide;
	dpElement.elemZone(el,nThisZone ,'I');
			
	double dXTxt = dpPlan.textLengthForStyle("W", sDimStyle);
	
	double dScaleBemust = 2;
	dpPlanBemust.dimStyle(sDimStyle);
	dpPlanBemust.textHeight(dTxtH*2);
	//dpPlanBemust.addHideDirection(el.vecY());
	//dpPlanBemust.addHideDirection(-el.vecY());	

// display set
	String sArDispRep[] = _ThisInst.dispRepNames();	
	if (sArDispRep.find("BF Werkplanung"))
	{
		dpPlan.showInDispRep("BF Werkplanung");
		dpElement.showInDispRep("BF Werkplanung");
		dpPlanBemust.showInDispRep("BF Bemusterung");
	}


// the reading vectors
	Vector3d vxRead=vx, vyRead=vy;	
	if (vxRead.isParallelTo(_YW) && _YW.dotProduct(vxRead)<0)
		vxRead*=-1;	
	else if (_XW.dotProduct(vxRead)<0)
		vxRead*=-1;
	vyRead = vxRead.crossProduct(-_ZW);
	//if (_YW.dotProduct(vyRead)<0)vyRead*=-1;
	vxRead.vis(_Pt0,1);
	vyRead.vis(_Pt0,3);	
	
	
	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);			
	//dpPlan.addHideDirection(vx.crossProduct(vy));	
	//dpPlan.elemZone(el, 0, 'J');
	//dpPlan.draw(scriptName(),_Pt0, vx, vy, 0,0);	


// add triggers
	// define a swapable trigger to enable/disable grips respectivly allow grip edit
	String sGripTriggers[] = {T("|Enable Grips|"),T("|Disable Grips|")};

	String sTrigger[] = {T("|Link installation|") + " 1",T("|Link installation|") + " 2", T("|Release link|") + " 1",
		T("|Release link|") + " 2", T("|Show/Hide dependency|"), "___________________", T("|Define Symbol|"), T("|Reload Symbols|"), sGripTriggers[_Map.getInt("gripMode")]};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);


// trigger0: Link installation 1 || 2
	if (_bOnRecalc && (_kExecuteKey==sTrigger[0] || _kExecuteKey==sTrigger[1])) 
	{
		int n = sTrigger.find(_kExecuteKey);
		if (_Map.getInt("Lock"+(n+1)))
		{
			reportNotice("\n*****************************************************************************\n" + 
			scriptName() + "\n" + T("|This function is locked as the number is controled by another device|") + "\n" + 
			"*****************************************************************************");	
		}
		else
		{
			Map mapNumber = _Map.getMap("LinkNumber"+(n+1));

			PrEntity ssE(T("|Select the installation to be linked|"), TslInst());
			Entity ents[0];
			if (ssE.go())
				ents = ssE.set();
				
			for (int i = 0; i < ents.length(); i++)
			{
				// find next free index
				int nFree = 0;
				String sBaseKey = "tslLink_";
				for(int m = 0; m < mapNumber.length(); m++)
				{
					int nNotFree = mapNumber.keyAt(m).token(1,"_").atoi();
					if (m == nNotFree)
						nFree++;
					else
						break;
				}
				
				TslInst tslTmp = (TslInst)ents[i];
				if (tslTmp.scriptName() == scriptName())
				{
					// check the linked tsl
					Map mapLinkedTsl = tslTmp.map();
					if (mapLinkedTsl.getInt("Lock" + (n+1)) &&
						tslTmp.propString(n+3) != sAllNumbers[n])
					{
						reportNotice("\n*****************************************************************************\n" + 
						scriptName() + "\n" + T("|Different link already attached. Remove other link first|") + "\n" + 
						"*****************************************************************************");	
					}						
					else
					{
						// control the linked tsl
						tslTmp.setPropString(n+3, sAllNumbers[n]);
						mapLinkedTsl.setInt("Lock" + (n+1), TRUE);
						tslTmp.setMap(mapLinkedTsl);
				
						// store ref to linked tsl in global map
						mapNumber.setEntity(sBaseKey + nFree, tslTmp);
						if (_bOnDebug)reportNotice("\n    " + sBaseKey + nFree + " stored");
					}
				}
			}
			if (_bOnDebug)reportNotice("\nstored in LinkNumber"+(n+1));
			_Map.setMap("LinkNumber"+(n+1),mapNumber);
		}//endif
	}	// end trigger: Link installation 1	|| 2

// trigger2 || 3: release link 1 || 2
	if (_bOnRecalc && (_kExecuteKey==sTrigger[2] || _kExecuteKey==sTrigger[3])) 
	{
		int n = sTrigger.find(_kExecuteKey);

		Map mapNumber = _Map.getMap("LinkNumber"+(n-1));
		if (_bOnDebug)reportNotice("\nTrigger " + n + ": mapname = LinkNumber"+(n-1));

		PrEntity ssE(T("|Select the installation to be released|"), TslInst());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();
		for (int i = 0; i < mapNumber.length(); i++)	
		{
			Entity entMap = mapNumber.getEntity(i);
			if (mapNumber.hasEntity(i))
			{
				if (_bOnDebug)reportNotice("\ni: " + i + " ent / map has entity " + entMap.handle() + "/" + mapNumber.getEntity(i));
				if (ents.find(mapNumber.getEntity(i))>-1)
				{
					TslInst tslTmp = (TslInst)entMap;
					// control the linked tsl
					tslTmp.setPropString(n+1, "");
					Map mapLinkedTsl = tslTmp.map();
					mapLinkedTsl.setInt("Lock" + (n-1), TRUE);
					tslTmp.setMap(mapLinkedTsl);
					mapNumber.removeAt(i,FALSE);
				}
			}					
		}	
		_Map.setMap("LinkNumber"+(n-1),mapNumber);	
	}

// trigger4: show dependencies
	if (_bOnRecalc && _kExecuteKey==sTrigger[4]) 
	{
		
		if (nShowDepends==0)
			_Map.setInt("showDepends",1);	
		else
			_Map.setInt("showDepends",0);	
		nShowDepends = 	_Map.getInt("showDepends");
		reportNotice("\ndepends set to " + nShowDepends );
	}

// trigger6: Define Symbol
	if (_bOnRecalc && _kExecuteKey==sTrigger[6]) 
	{
		PLine pl[0];
		Entity ents[0];
		String sSymbolName = getString(T("|Please enter a unique name|"));
		/*double dMyDepth = getDouble(T("|Depth of Installation|"));
		double dMyDiameter = getDouble(T("|Diameter of Installation|"));
		if (dMyDepth<=0)dMyDepth = dDepth;
		if (dMyDiameter <=0)dMyDiameter = dDiameter;*/

		if (sSymbolName != "")
		{
			PrEntity ssE(T("|Select a set of polylines|"), EntPLine());
  			if (ssE.go())
  	  		ents = ssE.set();
			Point3d ptMid = getPoint(T("|Select midpoint of symbol|"));		
			
			Map mapXml;
			mapXml.readFromXmlFile(sPath );			
			
			// Maps
			Map mapCategory, mapSymbol, mapPline, mapTxt;
			
			mapCategory = mapXml.getMap(sCatRef);	
			
			// the pline map
			mapSymbol.setString("Name", sSymbolName);	
			mapSymbol.setDouble("Diameter", dDiameter);			
			mapSymbol.setDouble("Depth", dDepth);	
						
			// copy other properties from the calling instance
			mapSymbol.setInt("Color",nColor );
			mapSymbol.setInt("Zone",nZone);
			mapSymbol.setInt("ToolIndex",nToolIndex);			
			
			mapSymbol.setDouble("Scale",dScale);
			mapSymbol.setDouble("TextHeight",dTxtH);
			mapSymbol.setDouble("Elevation",dElevation);			

			mapSymbol.setString("DimStyle",sDimStyle);			
			mapSymbol.setString("Description1",sNumber1);	
			mapSymbol.setString("Description2",sNumber1);	
			mapSymbol.setString("Vacuum",sVacuum);							


			//mapSymbol.setDouble("hatchScale", dHatchScale);
			//mapSymbol.setDouble("hatchAngle", dHatchAngle);			
		
			CoordSys cs2World;
			cs2World.setToAlignCoordSys(ptMid,vx,vy,vx.crossProduct(vy), _PtW,_XW,_YW,_ZW);
			int nCnt;
			for (int i = 0; i < ents.length(); i++)
			{
				EntPLine epl;
				epl = (EntPLine)ents[i];
				PLine pl = epl.getPLine();
				pl.projectPointsToPlane(Plane(ptMid,vx.crossProduct(vy)),vx.crossProduct(vy));
				pl.transformBy(cs2World);
				mapPline.setInt("Color", epl.color());	 
				//mapPline.setString("HatchPattern",sArHatch[0]);// hatch pattern set to none	
				mapPline.setPLine("PLine", pl);
				mapSymbol.setMap("PLine"+nCnt,mapPline);	
				nCnt++;
			}	
			
			
			Map mapIn = mapSymbol;
			//mapIn.readFromXmlFile(sPath);
			//mapIn.setMap("Properties", mapProperties);
			Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);	
			//reportNotice("\n" +mapOut);
			// only on OK
			if (mapOut.getInt("DialogResult"))
			{
				mapOut.removeAt("DialogResult",true);
				mapSymbol = mapOut;
				
				// write symbol to category
				mapCategory.setMap(sSymbolName, mapSymbol);
	
				mapXml.setMap(sCatRef , mapCategory);
				mapXml.writeToXmlFile(sPath);
			}
			//return;			
		}	
		else
			reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("|Incorrect user input.|") + "\n" + 
			T("|You must enter a valid name of the symbol.|") + "\n" + 
			"*****************************************************************");				
	}
// end trigger 6
	
// trigger7: reload symbols (also reload if a new symbol has been appended)
	if (_bOnRecalc && (_kExecuteKey==sTrigger[6] || _kExecuteKey==sTrigger[7])) 
	{	
		// collect all maps of linked numbers
		Map mapLinked;
		for(int i=0;i<_Map.length();i++)
			if (_Map.hasMap("LinkNumber"+i))
				mapLinked.setMap("LinkNumber"+i,_Map.getMap("LinkNumber"+i));
		
		_Map.readFromXmlFile(sPath);
		// reset flagged options
		_Map.setInt("showDepends",nShowDepends);
		_Map.setInt("Lock1",nLock1);
		_Map.setInt("Lock2",nLock2);
		_Map.setInt("Side",nSide);

		if(entParent.bIsValid())
			_Map.setEntity("parent",entParent);


		for(int i=0;i<mapLinked.length();i++)
			_Map.setMap("LinkNumber"+i,mapLinked.getMap("LinkNumber"+i));
			
		//overwrite depth and diameter
		mapSymbol = _Map.getMap(sCatRef);
		Map mapInstall = mapSymbol.getMap(sInstall);
		//reportNotice("\n"+mapInstall );
		if (mapInstall .hasDouble("Diameter")) dDiameter.set(mapInstall .getDouble("Diameter"))	;
		if (mapInstall .hasDouble("Depth")) dDepth.set(mapInstall .getDouble("Depth"));			
		setExecutionLoops(2);

	}	

// trigger7: reset grips
	if (_bOnRecalc && _kExecuteKey==sTrigger[8])
	{
		// reset grips and set to fixed mode
		if (_kExecuteKey==sGripTriggers[1])
		{
			_Map.setInt("gripMode",0);
			_PtG.setLength(0);
		}
		// enable grips and set to edit mode
		else
		{
			_Map.setInt("gripMode",1);
			_PtG.setLength(0);
		}
	}


// get the bounds
	Point3d ptRef;
	if (mapSymbol.hasMap(sInstall))
	{
		PlaneProfile pp;
		Map map = mapSymbol.getMap(sInstall);
		// collect plines	
		for (int l = 0; l < map.length(); l++)
			if (map.hasMap("PLine"+l))
			{
				Map mapPLine = map.getMap("PLine"+l);
				PLine pl = mapPLine .getPLine("PLine");
				if (pp.area()<pow(dEps,2))
					pp =PlaneProfile(pl);
				else
					pp.unionWith(	PlaneProfile(pl));
			}
		ptRef = pp.extentInDir(_XW).ptMid();
		//ptRef.vis(33);	
				
	}

	
// read symbol	
	int nErr, nColorSym = nColor;
	PlaneProfile ppSym(Plane(_PtW,_ZW));
	PLine pl[0];
	
	if (mapSymbol.hasMap(sInstall))
	{
		Map map = mapSymbol.getMap(sInstall);
		//String sCatName = map.getString("Cat");
		//sCatName.makeUpper();
		//if (sCatName == sCatRef)
		{
			// coordsys of symbol at time of definition
			Vector3d vxSym, vySym, vzSym;
			vxSym = _XW;//map.getVector3d("vx");
			vySym = _YW;//map.getVector3d("vy");
			vzSym = _ZW;//map.getVector3d("vz");
			Point3d ptOrgSym = map.getPoint3d("ptOrg");//	_PtW;//	
			//if (map.hasInt("Color"))
			//	nColorSym = map.getInt("Color");
			
			
			// display the symbol in element view if toggled
			if (el.bIsValid())// && nViewMode>0)
			{
				PLine plSymElement(el.vecZ());
				plSymElement.createCircle(ptElementView,el.vecZ(), dDiameter/2 );
				dpElement.draw(plSymElement);		
				dpPlanBemust.draw(plSymElement);						
			}
			
/*			
			// collect plines	
			for (int l = 0; l < map.length(); l++)
				if (map.hasMap("PLine"+l))
				{
					Map mapPline = map.getMap("PLine"+l);	
					//for (int k = 0; k < mapPline .length(); k++)
					//	if (mapPline.hasPLine("PLine"+k))
						{
							int nSymColor = nColor;
							if (mapPline.hasInt("Color"))
								nSymColor = mapPline.getInt("Color");
							dpPlan.color(nSymColor);
							
							PLine plSym = mapPline.getPLine("PLine");
							//plSym.vis(l);
							//Point3d ptRef = PlaneProfile(plSym).extentInDir(_XW).ptMid();

							// align to world
							CoordSys cs;
							//cs.setToAlignPlaneToWorld(Plane(ptOrgSym,vzSym));
							//plSym.transformBy(cs);					
							cs.setToAlignCoordSys(ptRef , _XW,_YW,_ZW, _Pt0 , vx * dScale,vy * dScale,_ZW * dScale);
							plSym.transformBy(cs);
					
							pl.append(plSym);
							
						// display the symbol in plan view if toggled					
						//	if (nViewMode!=1)					
// 26.07.2010			dpPlan.draw(plSym);
									
							PlaneProfile pp(plSym);
							Point3d pt[] = plSym.vertexPoints(TRUE);
							// the pline describes a line
							if(pp.area() < pow(dEps,2) && pt.length() > 0)
							{
								pt = Line(_PtW,vx).orderPoints(pt);
								double dX = 0.5 * abs(vx.dotProduct(pt[0]-pt[pt.length()-1]));
								if (dX <= U(1)) dX = U(1);
								pt = Line(_PtW,vy).orderPoints(pt);
								double dY = 0.5 * abs(vy.dotProduct(pt[0]-pt[pt.length()-1]));
								if (dY <= U(1)) dY = U(1);
								Point3d ptMidLs = (pt[0]+pt[pt.length()-1])/2;
								LineSeg lsStraight(ptMidLs - vx * dX - vy * dY,ptMidLs + vx * dX + vy * dY);							
								PLine pl(_ZW);
								pl.createRectangle(lsStraight,vx,vy);
								pp=PlaneProfile(pl);
							}
							
							
							// close little gaps
							pp.shrink(-dEps);
							if (ppSym.area() < pow(dEps,2))
							{
								ppSym = pp;
							}
							else
							{
								ppSym.unionWith(pp);
							}

						}	
			}// next l
		*/	
		}// end if cat
		//else
		//	nErr = 2;
	}// end if mapSym
	else
		nErr = 1;

// close little gaps
	ppSym.shrink(-dEps);


// errors
	if (nErr == 1) // installation not found in map
		{
			dpPlan.color(1);
			dpPlan.textHeight(U(10));
			dpPlan.draw(T("|Error:|") + " " + sInstall + " " + T("|not found|"),_Pt0,vx,vy,0,0);	
			return;
		}		
	else if (nErr == 2) // no category found
		{
			dpPlan.color(1);
			dpPlan.textHeight(U(10));
			dpPlan.draw(T("|Error:|") + " " + T("|Category|") + " " + sCatRef + " " + T("|not found|"),_Pt0,vx,vy,0,0);	
			return;
		}		
	
// bounding box
	LineSeg lsBounds = ppSym.extentInDir(vx);
	double dXBounds = abs(vx.dotProduct(lsBounds.ptStart()-lsBounds.ptEnd()));
	double dYBounds = abs(vy.dotProduct(lsBounds.ptStart()-lsBounds.ptEnd()));	
	PLine plBounds;
	plBounds.createRectangle(lsBounds, vx,vy);
	PlaneProfile ppBounds(plBounds);
   ppBounds.vis(6);
	
// locate install text, optional by grips
	int nSwap = 1;
	Point3d ptInstallTxt[2];
	if (_PtG.length()<2 && _Map.getInt("gripMode")==1)
	{
		_PtG.setLength(0);
		_PtG.append(lsBounds.ptMid() + vxRead*.55 *dXBounds+vyRead*.1*dTxtH);
		_PtG.append(lsBounds.ptMid() + vxRead*.55 *dXBounds-vyRead*.1*dTxtH);	
	
	}
	else if (_Map.getInt("gripMode")==0)
	{
		ptInstallTxt[0]= lsBounds.ptMid() + vxRead*.55 *dXBounds+vyRead*.1*dTxtH;
		ptInstallTxt[1]= lsBounds.ptMid() + vxRead*.55 *dXBounds-vyRead*.1*dTxtH;		
	}
	
	if (_PtG.length()>1)
	{
		ptInstallTxt[0] = _PtG[0];		
		ptInstallTxt[1] = _PtG[1];		
	}
	
// draw install texts in planview and append to bounds
	int nTxtAlignX = 1;
	int nSwapX = 1;
	if (vx.dotProduct(_XW)<0)nSwapX *=-1;
	//if (!nSide) nTxtAlignX *=-1;
	int nTxtAlignY = 1;
	double dMergeGap = U(10);
	ppBounds.shrink(-dMergeGap );
	dpPlan.color(nColor);
	for(int i=0; i<sAllNumbers.length();i++)
	{
		if (sAllNumbers[i].length()>0 && ptInstallTxt.length()>i)
		{
			dpPlan.draw(sAllNumbers[i],ptInstallTxt[i],vxRead,vyRead,1 ,nTxtAlignY);
			//dpPlan.draw(sAllNumbers[i],_PtG[i],nSwapX *vx,nSwapX *vy,-nSwapX *nTxtAlignX ,nSwapX *nTxtAlignY);
			double dX = dTxtH/dpPlan.textHeightForStyle(sAllNumbers[i], sDimStyle)*dpPlan.textLengthForStyle(sAllNumbers[i], sDimStyle);
			LineSeg ls(ptInstallTxt[i],ptInstallTxt[i] + vxRead*dX +nTxtAlignY *vyRead*dTxtH);
			PLine pl; pl.createRectangle(ls,vxRead,vyRead);
			PlaneProfile pp(pl);
			pp.vis(1);
			pp.shrink(-(dMergeGap+U(5)));
			ppBounds.unionWith(pp);
			
			if (_Map.hasMap("LinkNumber" + (i+1)))
			{
				
				Map mapNumber = _Map.getMap("LinkNumber" + (i+1));
				Entity ent = mapNumber.getEntity(0);
				TslInst tslTmp = (TslInst)ent;
				if (!tslTmp.bIsValid()) continue;
				if (tslTmp.scriptName() == scriptName())
				{
					// set dependency
					_Entity.append(tslTmp);
					
	
					// on opm change
					if (_kNameLastChangedProp == T("|Installation index|") + " " + (i+1))
						tslTmp.setPropString(i+3, sAllNumbers[i]);

					if (nShowDepends== TRUE)
					{
						
						Point3d ptStart = ptInstallTxt[i];							
						Point3d ptEnd = tslTmp.ptOrg();
						
						PLine pl(ptStart,ptEnd);
						pl.vis(5);
						
						Point3d ptMidDepends = (ptInstallTxt[i] + tslTmp.ptOrg() )/2;
						
						// snap to closest point of bounding text box
						if (tslTmp.map().hasPLine("Box"+(i+1)))
						{
							ptEnd.transformBy(vx * vx.dotProduct(ptMidDepends - ptEnd ));
							ptEnd=tslTmp.map().getPLine("Box"+(i+1)).closestPointTo(ptEnd);
						}
						if (_Map.hasPLine("Box"+(i+1)))
						{
							ptStart.transformBy(vx * vx.dotProduct(ptMidDepends - ptStart ));
							ptStart = _Map.getPLine("Box"+(i+1)).closestPointTo(ptStart);
						}
						
						// draw dependency pline
						PLine plDepends();
						plDepends.addVertex(ptStart );
						Point3d pt = ptStart  + vx * vx.dotProduct(ptMidDepends - ptStart );
						plDepends.addVertex(pt);
						dp.draw(plDepends);
						plDepends = PLine();
						plDepends.addVertex(pt);
						pt.setZ(ptEnd.Z());
						plDepends.addVertex(pt);
						dp.draw(plDepends);
						plDepends = PLine();	
						plDepends.addVertex(pt);
						plDepends.addVertex(ptEnd + vx * vx.dotProduct(ptMidDepends - ptEnd ));
						plDepends.addVertex(ptEnd );
						dp.draw(plDepends);
					}
				}
			}// end if hasLinkNumber
			
		}		
		nTxtAlignY *=-1;
	}
	ppBounds.shrink(dMergeGap );
	ppBounds.vis(2);	
	
// publish bounds to others
	PLine plBoundaries[] = ppBounds.allRings();
	Map mapBoundaries;
	for(int i=0; i<plBoundaries.length();i++)	
	{
		plBoundaries[i].vis(i);
		mapBoundaries.setPLine(i, plBoundaries[i]);	
	}
	_Map.setMap("boundaries",	mapBoundaries);

// get location from parent
	if (tslParent.bIsValid())
	{
		Point3d ptRef = tslParent.ptOrg();
		ptRef.vis(2);
	}	
	

// set dependencies
	for (int i=0;i<_Entity.length();i++)
	{
		String s;
		if (!_Entity[i].bIsKindOf(ElementWall()))
			setDependencyOnEntity(_Entity[i]);
	}
	
	
	
	
	
	
			





#End
#BeginThumbnail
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
4UJ-RV^[NY/O2M_11V%3L7\5C_]EE
`





#End
