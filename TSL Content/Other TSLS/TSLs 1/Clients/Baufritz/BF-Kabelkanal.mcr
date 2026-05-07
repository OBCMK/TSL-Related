#Version 8
#BeginDescription
/// Version 1.9   th@hsbCAD.de   27.07.2010
/// Skalierung Bemusterung invertiert
/// skalierter Symbolzwischenabstand





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Diese TSL erzeugt einen Kabelkanal einschlieﬂlich der referenzierten Einzelinstallationen
/// </summary>

/// <remark Lang=en>
/// Bitte beachten Sie die Systemvorraussetzungen der Dokumentation.
/// </remark>

/// History
/// Version 1.9   th@hsbCAD.de   27.07.2010
/// Skalierung Bemusterung invertiert
/// skalierter Symbolzwischenabstand
/// Version 1.8   th@hsbCAD.de   27.07.2010
/// Symbole im Kabelschacht zusammengefaﬂt, Darstellung optional von Darstellungskonfiguration abh‰ngig




// basics and props
	U(1,"mm");
	double dEps(0.01);
	
	String sCatRef = "BF-ELEKTROINSTALLATION";// reference to the stored category
	String sFileName = "hsbSymbolRecords.xml";
	String sPath = _kPathHsbCompany+ "\\TSL\\" + sFileName;	
	// read symbol def from map and append to property
	Map mapSymbol;		
	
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
	
	//debug flags
	int nShowTicks=0, showPropertyAssignmentOnInsert=0;
	String sArNY[] = { T("|No|"), T("|Yes|")};
	String sArAlign[] = { T("|Horizontal|"), T("|Vertical|")};	
	String sArOffOn[] = {T("|Off|"),T("|On|")};	 // vacuum
	int nArZn[] = { 1,2,3,4,5};
	String sArZnMill[] = { "-5","-4","-3","-2","-1","-0","0","1","2","3","4","5"};
	//int nArRefIndex[] = { 1,2,3,4,5,6,7,8,9};


	String sPropDoubleName0 = T("|Elevation|");
	PropDouble dElevation(0, 0,sPropDoubleName0);
	String sPropDoubleName1="   " + T("|Offset between Installations|");
	PropDouble dOffsetInstallations(1,U(68), sPropDoubleName1);		
	String sPropStringName0 = "   " + T("|Alignment|");
	PropString sAlign(0, sArAlign, sPropStringName0,0);
	String sPropIntName0="   " + T("|Index Reference Installation|");
	PropInt nRefIndex(0, 1, sPropIntName0);
	String sPropIntName1 = "   " + T("|Zone|");
	PropInt nZn(1, nArZn, sPropIntName1);
	nZn.setDescription(T("|Describes the zone of the installation of the referrenced side|"));	
	String sArInstallationTool[]= {T("|Installation|"),T("|Milling|")};
	PropString sToolInstallation(9, sArInstallationTool, "   " + T("|Tool Installations|"));
	PropInt nToolIndexInstallation(4, 0, "   " + T("|Toolindex Installations|"));
		
	String sArMill[] = {T("|None|"),T("|Bottom|"),T("|Both|"),T("|Top|")};
	PropString sMill(1,sArMill,T("|Wirechase milling|"));	
	PropDouble dMillDepth(2,U(27),"   " + T("|Depth of milling|"));
	PropDouble dMillWidth(3,U(57),"   " + T("Width of milling"));

	PropString sZnMill(3, sArZnMill, "   " + T("|Zone|")+" ");
	sZnMill.setDescription(T("|Describes the zone of the wirechase milling.|"));
	PropInt nToolIndexWirechase(3, 0, "   " + T("|Toolingindex|"));	

	String sPropDoubleName4 = T("|Scale factor|");
	PropDouble dScale(4,1,sPropDoubleName4);	
	String sPropDoubleName5 = "   " + T("|Text Height|");
	PropDouble dTxtH(5,U(40),sPropDoubleName5);
	PropString sDimStyle(2,_DimStyles,"   " + T("|Dimstyle|"));
	PropInt nColor (2,3,"   " + T("|Color|"));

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
			
	//sArInstall.append("-");	

	PropString sInst1(4,sArInstall,T("|Installation|") +" 1");
	PropString sInst2(5,sArInstall,"   " + T("|Installation|") +" 2");
	PropString sInst3(6,sArInstall,"   " + T("|Installation|") +" 3");
	PropString sInst4(7,sArInstall,"   " + T("|Installation|") +" 4");
	PropString sInst5(8,sArInstall,"   " + T("|Installation|") +" 5");
		
// the UI of the single installations are driven and controlled by catalog entries
	String sArInst[] = {sInst1,sInst2,sInst3,sInst4,sInst5};			

	double dUnitFactor = .001;
	dUnitFactor =1/U(U(1,"m"),"mm");
		
	String strAssemblyPath = _kPathHsbInstall + "\\Custom\\BfElectra.dll";


	String strType = "hsbSoft.Tsl.Baufritz.TslCall";
	String strFunction = "TslDotNet2Method";

	// make sure a catalog is present before calling the dll
	if (_ThisInst.bIsValid() && _ThisInst.getListOfCatalogNames().length()<1)	
	{
		reportNotice("\nset default, entries are " + _ThisInst.getListOfCatalogNames().length());	
		setCatalogFromPropValues(T("|Default|"));
		setCatalogFromPropValues(T("|_LastInserted|"));
	}	
// on insert
	if (_bOnInsert){
		if (insertCycleCount()>1) { eraseInstance(); return; }	

	// store some values for the net dialog
		Map mapProperties,mapArProperties;
		
	// wirechase direction
		mapArProperties = Map();
		for (int i=0;i<sArMill.length();i++)
			mapArProperties.appendString("s"+i,sArMill[i]);
		mapProperties.setMap("sArMill",	mapArProperties);	

	// installationTools
		mapArProperties = Map();
		for (int i=0;i<sArInstallationTool.length();i++)
			mapArProperties.appendString("s"+i,sArInstallationTool[i]);
		mapProperties.setMap("sArInstallationTool",	mapArProperties);	
		
				
	// dimstyles
		mapArProperties = Map();
		for (int i=0;i<_DimStyles.length();i++)
			mapArProperties.appendString("s"+i,_DimStyles[i]);
		mapProperties.setMap("_Dimstyles",	mapArProperties);		

		Map mapIn;
		mapIn.readFromXmlFile(sPath);
		mapIn.setMap("Properties", mapProperties);
		
		Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);	
	if (nShowTicks>0) reportMessage("\n ticks dialog OK " + (nShowTicks=getTickCount()));
	// the .net app has modified the entry _LastInserted
		//setPropValuesFromCatalog ("_LastInserted");//"T("|_LastInserted|"));	
	
	// it is expected, that the output map has at least the first installation set	
		if (mapOut.hasMap("hsbDefault1"))
		{
			_Element.append(getElement());
			_Pt0 = getPoint();
		}
		else
		{
			eraseInstance();
			return;					
		}
		
	// this instance is the creator of the one to be resident in the dwg. 
	// this needs to be done due to dependencies between the wirechase and the installations	
	// declare the tslProps
		TslInst tslWirechase;
		Vector3d vxWirechase = _Element[0].vecX();
		Vector3d vyWirechase = _Element[0].vecY();
		Beam bmArWirechase[0];
		Entity entArWirechase[0];
		Point3d ptArWirechase[0];
		int nArPropsWirechase[0];
		double dArPropsWirechase[0];
		String sArPropsWirechase[0];		
		ptArWirechase.append(_Pt0);
		entArWirechase.append(_Element[0]);
		
		tslWirechase.dbCreate(scriptName() , vxWirechase ,vyWirechase ,bmArWirechase, entArWirechase, ptArWirechase, 
						nArPropsWirechase, dArPropsWirechase, sArPropsWirechase,_kModelSpace,mapOut);	
	
	//	set the properties
		// get the properties of the wirechase
		Map mapWirechaseProperties = mapOut.getMap("Wirechase");
		Map mapInt = mapWirechaseProperties.getMap("PropInt[]");
		Map mapDouble = mapWirechaseProperties.getMap("PropDouble[]");
		Map mapStr = mapWirechaseProperties.getMap("PropString[]");
		String sUnit = mapWirechaseProperties.getString("Unit").makeUpper();
		
		
		if (showPropertyAssignmentOnInsert>0)
		{
			reportNotice("\n wirechase properties will be set:");					
		}		
		for (int i=0;i<mapInt.length();i++)
		{
			Map map = mapInt.getMap(i);			
			int nIndex = map.getInt("nIndex");
			int nValue = 	map.getInt("lValue");
			tslWirechase.setPropInt(nIndex,nValue);

		}
		for (int i=0;i<mapDouble.length();i++)
		{
			Map map = mapDouble.getMap(i);
			int nIndex = map.getInt("nIndex");
			double dValue = 	map.getDouble("dValue");
			
			if (sUnit=="METER")
				dValue=dValue*1000;
			else if (sUnit=="CENTIMETER")
				dValue=dValue*100;

			tslWirechase.setPropDouble(nIndex,dValue);
			if (showPropertyAssignmentOnInsert>0)
			{
				reportNotice("\ndouble  index="+nIndex + ", value=" + dValue);					
			}
		}
		for (int i=0;i<mapStr .length();i++)
		{
			Map map = mapStr.getMap(i);
			int nIndex = map.getInt("nIndex");
			String sValue = 	map.getString("strValue");
			tslWirechase.setPropString(nIndex,sValue);
			if (showPropertyAssignmentOnInsert>0)
			{
				reportNotice("\nstring  index="+nIndex + ", value=" + sValue);					
			}			
		}		
		if (nShowTicks>0) reportMessage("\n ticks wirechase props set " + (getTickCount()-nShowTicks));

	// declare the tslProps
		TslInst tslNew;
		Vector3d vUcsX = _Element[0].vecX();
		Vector3d vUcsY = _Element[0].vecY();
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[3];
		double dArProps[5];
		String sArProps[5];
	
		entAr.append(_Element[0]);
		ptAr.append(_Pt0);
		
	// make sure all entries come from _Map once
		sArInst.setLength(0);		
		
	// add installtions
		for (int i=0;i<mapOut.length();i++)
		{
			if(mapOut.hasMap("hsbDefault"+(i+1)))
			{
				Map mapInstallation =mapOut.getMap("hsbDefault"+(i+1));
				String name = mapInstallation.getMap("PropString[]").getMap("PropString").getString("strValue");
				sArInst.append(name);

				if (name!="")
				{		
					Map mapTsl;
					mapTsl.setEntity("parent",tslWirechase);
					//sArProps[0]=sArInst[i];
					tslNew.dbCreate(sCatRef , vUcsX,vUcsY,bmAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace,mapTsl);	
					
					if (nShowTicks>0) reportMessage("\n ticks installation " + i + " created " + (getTickCount()-nShowTicks));
					
					Map mapInt = mapInstallation .getMap("PropInt[]");
					Map mapDouble = mapInstallation .getMap("PropDouble[]");
					Map mapStr = mapInstallation .getMap("PropString[]");
					for (int i=0;i<mapInt.length();i++)
					{
						Map map = mapInt.getMap(i);						
						int nIndex = map.getInt("nIndex");
						int nValue = 	map.getInt("lValue");
						tslNew.setPropInt(nIndex,nValue);
					}
					for (int i=0;i<mapDouble.length();i++)
					{
						Map map = mapDouble.getMap(i);
						int nIndex = map.getInt("nIndex");
						double dValue = 	map.getDouble("dValue");
						tslNew.setPropDouble(nIndex,dValue);
					}
					for (int i=0;i<mapStr .length();i++)
					{
						Map map = mapStr.getMap(i);
						int nIndex = map.getInt("nIndex");
						String sValue = 	map.getString("strValue");
						tslNew.setPropString(nIndex,sValue);
					}
					
					// overwrite the scalefactor
					tslNew.setPropDouble(0,tslWirechase.propDouble(4));
					
					
					
					if (nShowTicks>0) reportMessage("\n ticks installation " + i + " props set " + (getTickCount()-nShowTicks));
					//tslNew.setPropString(0,sArInst[i]);
					//reportNotice("\n the tsl: " + sCatRef + " was created with catalog " + sArInst[i] + ", appended to the parent " + _ThisInst.handle());				
					
					// store this installation in the map of the wirechase to append these entries to the _Entity of the wirechase by the instance
					Map mapWirechase = tslWirechase.map();
					Map mapEntities = mapWirechase.getMap("Entities");
					mapEntities.setEntity(tslNew.handle(),tslNew);
					mapWirechase.setMap("Entities",mapEntities);
					tslWirechase.setMap(mapWirechase);
					// append entity (before the caller was introduced)			
					//_Entity.append(tslNew);	
				}// endif valid name
			}// endif has default entry
		}// nex i of mapOut
		
		//tslWirechase.transformBy(Vector3d(0,0,0));
		eraseInstance();
		return;
	}
//end on insert________________________________________________________________________________

// for debug: test properties in map
	if(0)
	{
		Map maptest = _Map.getMap("Wirechase").getMap("PropInt[]").getMap(0);
		String name = maptest.getString("STRNAME");
		String value = maptest.getInt("LVALUE");
	}

	/*sInst1.setReadOnly(true);
	sInst2.setReadOnly(true);
	sInst3.setReadOnly(true);
	sInst4.setReadOnly(true);
	sInst5.setReadOnly(true);*/
	
	
// validate installation properties
	// invalid properties will be set to '-' and to readonly
	if (sArInstall.find(sInst1)<0) { sInst1.set("-");sInst1.setReadOnly(true);}
	if (sArInstall.find(sInst2)<0) { sInst2.set("-");sInst2.setReadOnly(true);}
	if (sArInstall.find(sInst3)<0) { sInst3.set("-");sInst3.setReadOnly(true);}
	if (sArInstall.find(sInst4)<0) { sInst4.set("-");sInst4.setReadOnly(true);}
	if (sArInstall.find(sInst5)<0) { sInst5.set("-");sInst5.setReadOnly(true);}	


// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element el = _Element[0];
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();					vx.vis(ptOrg, 1);
	vy=el.vecY();					vy.vis(ptOrg, 3);
	vz=el.vecZ();					vz.vis(ptOrg, 150);
	assignToElementGroup(el, TRUE,0, 'C');	
	//setExecutionLoops(3);

// append map entries to _Entity if not already present
	//15.1.17 does not support setEntity on tslInst 
	int bInstallationAdded;
	if (_Map.hasMap("Entities"))
	{
		Map mapEntities = _Map.getMap("Entities");
		for(int i=0;i<mapEntities.length();i++)
		{
			Entity ent = mapEntities.getEntity(i);
			if (ent.bIsValid() && _Entity.find(ent)<0)
			{
				_Entity.append(ent);
				bInstallationAdded=true;
			}
		}
	}

// project selected point to frame
	_Pt0 = el.plOutlineWall().closestPointTo(_Pt0);
	_Pt0.vis(2);	
	Point3d ptRef= _Pt0 - vz * el.dPosZOutlineFront();
	int nSide = 1;
	if (vz.dotProduct(_Pt0 - ptOrg) <=0)
	{
		ptRef = _Pt0 -  vz * (el.dPosZOutlineBack()+el.dBeamWidth());//
		nSide = -1; 
	}	
	Vector3d vxE = nSide * vx;				vxE.vis(ptRef,1);	
	Vector3d vzE = nSide * vz;				vzE.vis(ptRef,94);	


// the reading vectors
	Vector3d vxRead=vxE, vyRead=vzE;	
	if (vxRead.isParallelTo(_YW) && _YW.dotProduct(vxRead)<0)
		vxRead*=-1;	
	else if (_XW.dotProduct(vxRead)<0)
		vxRead*=-1;
	vyRead = vxRead.crossProduct(-_ZW);
	//if (_YW.dotProduct(vyRead)<0)vyRead*=-1;
	vxRead.vis(_Pt0,1);
	vyRead.vis(_Pt0,3);	

// add grip for guideline if required
	if (_PtG.length()<1)
	{
		_PtG.append(_Pt0 + vzE*dTxtH);
		//_Map.setVector3d("guideGripOffset", nSide*(_PtG[0]-_Pt0));				
	}
	else
		_PtG[0] = _PtG[0]-vy*vy.dotProduct(_PtG[0]-_Pt0);
	
// relocate grip if _Pt0 was moved
	if (_kNameLastChangedProp == "_Pt0")
		_PtG[0] = _Pt0 + nSide*_Map.getVector3d("guideGripOffset");	

// store guideGripOffset on event grip moved
	if (_kNameLastChangedProp == "_PtG0")
	{
		_Map.setVector3d("guideGripOffset", nSide*(_PtG[0]-_Pt0));	
		
	}
	
// protected display area
	PlaneProfile ppProtected(el.plOutlineWall());	
	
// ints
	int nAlign=sArAlign.find(sAlign);	
	int nMill=sArMill.find(sMill);	
	int nToolInstallation=sArInstallationTool.find(sToolInstallation,0);
				
// add triggers
	String sTrigger[] = {T("|Update Display|"),T("|Add Installation|"), T("|Reload Symbols|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
		
// trigger0: Update
	if (_bOnRecalc && _kExecuteKey==sTrigger[0])
	{
		;	
	} 
// trigger1: Add installation
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		PrEntity ssE(T("|Select installation(s)|"), TslInst());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();
		for(int i=0;i<ents.length();i++)
		{
			TslInst tsl = (TslInst)ents[i];
			String sTslName = tsl.scriptName().makeUpper();
			Map mapTsl = tsl.map();
			// check if the selected tsl is of type xx-E-install
			if (sTslName==sCatRef)// && !mapTsl.hasEntity("parent"))
			{
				mapTsl.setEntity("parent",_ThisInst);
				_Entity.append(tsl);
				tsl.setMap(mapTsl);
				reportMessage(tsl.propString(1) + " " + T("|added to installation|"))	;
			}
		}
		setExecutionLoops(2);	
	}


// trigger2: reload symbols
	if (_bOnRecalc && _kExecuteKey==sTrigger[2])
	{
		Map mapXml;
		mapXml.readFromXmlFile(sPath);
		mapSymbol = mapXml.getMap(sCatRef);
		_Map.setMap(sCatRef, mapSymbol);		
		setExecutionLoops(2);
	}	

/*

// find others on same side
	TslInst tslList[] = el.tslInst();
	TslInst tslOnThisSide[0];
	String sScriptName, sInstName;
	sScriptName = scriptName().makeUpper();
	for (int t = 0; t < tslList.length(); t++)
		{
			sInstName = tslList[t].scriptName().makeUpper();
			// collect all wirechases on this side within a reasonable range
			if (sInstName == sScriptName && 
				abs(vzE.dotProduct(tslList[t].ptOrg()-_Pt0))<dEps &&
				abs(vxE.dotProduct(tslList[t].ptOrg()-_Pt0))<U(70))
				{
					tslOnThisSide.append(tslList[t]);
				}
		}// next t

// order wirechases at same spot by height
	tslOnThisSide.append(_ThisInst);
	for (int t = 0; t < tslOnThisSide.length(); t++)
	{
		for (int u = 0; u < tslOnThisSide.length()-1; u++)
		{
			double dH1 = tslOnThisSide[u].propDouble(0), dH2=tslOnThisSide[u+1].propDouble(0);
			if (dH2<dH1)
				tslOnThisSide.swap(u,u+1);
		}		
	}
	
*/
	
// Display
	Display dp(nColor), dpPlan(nColor), dpPlanBemust(nColor);
	dp.dimStyle(sDimStyle);
	dp.textHeight(dTxtH);
	dpPlan.dimStyle(sDimStyle);
	dpPlan.textHeight(dTxtH);
	dpPlan.addHideDirection(vz);
	dpPlan.addHideDirection(-vz);	

	double dScaleBemust = .5;
	dpPlanBemust.dimStyle(sDimStyle);
	dpPlanBemust.textHeight(dTxtH*dScaleBemust);
	dpPlanBemust.addHideDirection(vz);
	dpPlanBemust.addHideDirection(-vz);		
	

// display set
	String sArDispRep[] = _ThisInst.dispRepNames();	
	if (sArDispRep.find("BF Werkplanung"))
	{
		dpPlan.showInDispRep("BF Werkplanung");
		dpPlanBemust.showInDispRep("BF Bemusterung");
	}
	
	
// declare the plan view distribution vectors
	Vector3d vxPlanDistribute = vzE;
	Vector3d vyPlanDistribute = vx;
	Vector3d vxElementDistribute = vy;
	Vector3d vyElementDistribute = -vx;
	if (nAlign<1) 
	{
		vxPlanDistribute = vx*nSide;
		vyPlanDistribute = vzE;
		vxElementDistribute = vx;
		vyElementDistribute = vy;
	}
		
	vxPlanDistribute.vis(_PtG[0],1);
	vyPlanDistribute.vis(_PtG[0],3);	
	
/*	
// collect boundaries of wirechases below this wirechase
	int bCollectNow, nThisIndex;
	ppProtected.shrink(-.5*dTxtH);
	// loop all wirechase tsl's at this spot
	for (int t = 0; t < tslOnThisSide.length(); t++)	
	{
		// set the index of this instance in the array of instances at this spot
		if (_ThisInst == tslOnThisSide[t])nThisIndex=t;
		
		
		if (dElevation>tslOnThisSide[t].propDouble(0))
		{
			// trigger execution of those being above the current to update location
 			tslOnThisSide[t].transformBy(Vector3d(0,0,0));	
			
			Map mapBoundaries= tslOnThisSide[t].map().getMap("wirechaseBounds");
 			for(int m=0;m<mapBoundaries.length();m++)
 				if (mapBoundaries.hasPLine(m))
 				{
 					PlaneProfile pp(mapBoundaries.getPLine(m));
 					//pp.shrink(-.5*dTxtH);
 					ppProtected.unionWith(pp);
 				}
		}
	}
	//ppProtected.vis(2);
*/

// the reference point for the single installation
	Point3d ptRefSingle = _PtG[0];


// build the pp of this wirechase and relocate the installations
	TslInst tslInstallation[0];
	Point3d ptInstallationOrg[0];
	LineSeg lsSym[0];
	double dXSym[0], dZSym[0];
	
	String sNameLastChangedProp=	_kNameLastChangedProp;
	sNameLastChangedProp.trimLeft().trimRight().makeUpper();
	for(int i=0;i<_Entity.length();i++)	
	{
		Entity ent = _Entity[i];		
		if (!ent.bIsKindOf(TslInst())) continue;
		setDependencyOnEntity(_Entity[i]);		
		TslInst tsl = (TslInst)ent;
		String sTslName = tsl.scriptName().makeUpper();
		Map mapTsl = tsl.map();
		
	// check if the selected tsl is of type xx-E-install
		if (sTslName!=sCatRef) continue;	
		tslInstallation.append(tsl);
		
	// if the user changes the type of the installation from wirechase change the corresponding property of the instance
		String sNameThisProp=T("|Installation|")+" " + tslInstallation.length();
		sNameThisProp.trimLeft().trimRight().makeUpper();
		if (sNameThisProp==sNameLastChangedProp)
		{
			tsl.setPropString(0,sArInst[tslInstallation.length()-1]);	
		}	
		
	// get the bounds of the single installation
		Map map = mapSymbol.getMap(tsl.propString(0));

	// collect boundaries
		Point3d ptBoundary[0];
		PlaneProfile ppBoundary, ppS[0];
		for (int l = 0; l < map.length(); l++)
			if (map.hasMap("PLine"+l))
			{
				Map mapPline = map.getMap("PLine"+l);	
				int nSymColor = nColor;
				if (mapPline.hasInt("Color"))
					nSymColor = mapPline.getInt("Color");
				dpPlan.color(nSymColor);
				PLine plSym = mapPline.getPLine("PLine");
				
			// collect boundary or boundary points
				plSym.convertToLineApprox(dEps);
				ptBoundary.append(plSym.vertexPoints(TRUE));
		}// next l
		
	// get the boundary from all vertex points
		if (ptBoundary.length()>1)
		{	
			double dXMin, dXMax,dYMin, dYMax;
			ptBoundary = Line(_Pt0 , vxE).orderPoints(ptBoundary);
			dXMin = ptBoundary[0].X();
			dXMax = ptBoundary[ptBoundary.length()-1].X();
			ptBoundary = Line(_Pt0 , vzE).orderPoints(ptBoundary);
			dYMin= ptBoundary[0].Y();
			dYMax= ptBoundary[ptBoundary.length()-1].Y();
			Point3d ptA(dXMin, dYMin,_Pt0.Z());
			Point3d ptB(dXMax, dYMax,_Pt0.Z());
			LineSeg lsBounds(ptA,ptB);
			PLine plBounds(_ZW);
			plBounds.createRectangle(lsBounds,vxE,vzE);	
			ppBoundary = PlaneProfile (plBounds);	
		}
		
	// size of installation
		LineSeg ls = ppBoundary.extentInDir(vxPlanDistribute);
		double dX = abs(vxE.dotProduct(ls.ptStart()-ls.ptEnd()));
		double dZ = abs(vzE.dotProduct(ls.ptStart()-ls.ptEnd()));		
		dXSym.append(dX);
		dZSym.append(dZ);
		lsSym.append(ls);
	}


// calculate the base offset of the reference
	double dSymbolOffset;
	double dDisplayGap;
	// the symbol offset is the incremented offset to a base point. depending from the selected reference index it 
	// will be incremented by the width/height of the half symbol and the displaying gap
	for(int i=0;i<nRefIndex;i++)
	{
		if (i>0) dDisplayGap= .05*dTxtH;
		int mod = (i)%2;
		int n = (i+1)/2;
		int x = n-mod;
		if (nAlign==0 && dXSym.length()>x)
			dSymbolOffset += .5*(dXSym[x]+dDisplayGap);
		else if(dZSym.length()>x)
			dSymbolOffset += .5*(dZSym[x]+dDisplayGap);			
	}


// transfom the reference for horizontal distributions
	if (nAlign==0)
	{
		ptRefSingle.transformBy(-vxE*dSymbolOffset);
		if (dZSym.length()>0)ptRefSingle.transformBy(vzE * dZSym[0]);//dOffsetInstallations);
		ptRefSingle.vis(5);
	}	
	
	
// draw the symbol of the linked installations, collect the bounds and all symbol plines to transform to second display
	PlaneProfile ppWirechaseBounds;
	PLine plArSym[0];
	int nArColor[0];
	Point3d ptRefText;
	for(int i=0;i<tslInstallation.length();i++)		
	{
		TslInst tsl = tslInstallation[i];
		Map mapTsl = tsl.map();
		LineSeg ls = lsSym[i];
		double dZ = dZSym[i];		
		
	// transform the ref by half width/height
		if (tslInstallation.length()==1)	
			ptRefSingle.transformBy(vzE*.5*dZ * dScale);
		else if (tslInstallation.length()>1)	
			ptRefSingle.transformBy(vxPlanDistribute*.5*dScale*abs(vxPlanDistribute.dotProduct(ls.ptStart()-ls.ptEnd())));		
		ptRefSingle.vis(5);
	
		if (i==0)ptRefText=ptRefSingle-vxE*.7*dXSym[0]*dScale;
		CoordSys cs;

		cs.setToAlignCoordSys(ls.ptMid(), _XW,_YW,_ZW,ptRefSingle , vxE * dScale,-vzE * dScale,_ZW * dScale);
		ls.transformBy(cs);		
		ls.vis(i);

	// the bounds
		PLine plBounds(vy);
		plBounds.createRectangle(ls,vxE,vzE);
		PlaneProfile pp(plBounds);
		pp.shrink(-.051*dTxtH);
		if (ppWirechaseBounds.area() < pow(dEps,2))	
			ppWirechaseBounds= pp;
		else
			ppWirechaseBounds.unionWith(pp);

	// draw the symbol of the single installation
		Map map = mapSymbol.getMap(tsl.propString(0));

	// collect plines, colors and boundaries
		Point3d ptBoundary[0];
		PlaneProfile ppBoundary, ppS[0];

		
		for (int l = 0; l < map.length(); l++)
			if (map.hasMap("PLine"+l))
			{
				Map mapPline = map.getMap("PLine"+l);	
				int nSymColor = nColor;
				if (mapPline.hasInt("Color"))
					nSymColor = mapPline.getInt("Color");
				dpPlan.color(nSymColor);
				PLine plSym = mapPline.getPLine("PLine");
				plSym .transformBy(cs);
				dpPlan.draw(plSym );
				
				plArSym.append(plSym);
				nArColor.append(nSymColor);
			}
		
		ptInstallationOrg.append(ptRefSingle);	
			
		// next location to be offseted
		double dMove = vxPlanDistribute.dotProduct(ls.ptMid()-ptRefSingle)+.5*abs(vxPlanDistribute.dotProduct(ls.ptStart()-ls.ptEnd()));
		dMove += .1*dTxtH;
		ptRefSingle.transformBy(vxPlanDistribute*dMove);
		
		mapTsl.setInt("Side",nSide);
		mapTsl.setInt("InstallationIndex",i);
		tslInstallation[i].setMap(mapTsl);
	}	
	
	
// second display 'Bemusterung'
	CoordSys csBemust;
	csBemust.setToAlignCoordSys(_PtG[0], vx, vy,vz,_PtG[0], vx*dScaleBemust, vy*dScaleBemust,vz*dScaleBemust);
	for (int i=0;i<plArSym.length();i++)
	{
		PLine pl = plArSym[i];
		int c = nArColor[i];
		pl.transformBy(csBemust);
		dpPlanBemust.color(c);
		dpPlanBemust.draw(pl);
	}
	
	


// eventlist to change elevation of single installations
	String eventList[]={sPropIntName0,sPropDoubleName0,sPropDoubleName1,sPropStringName0,"_PtG0", "_Pt0"};

	int qty = tslInstallation.length();
	for(int i=0;i<tslInstallation.length();i++)	
	{
	
		if (eventList.find(_kNameLastChangedProp)>-1 || _bOnRecalc || (_bOnRecalc && _kExecuteKey==sTrigger[0]) || _bOnDbCreated || bInstallationAdded)
		{
			setExecutionLoops(3);
			Map mapTsl = tslInstallation[i].map();
			double d = dElevation;
			if (nAlign==1)
			{
				d+=((nRefIndex-1)/2-i)*	dOffsetInstallations;
				mapTsl.setVector3d("horizontalOffset",Vector3d(0,0,0));
			}
			else
			{
				int n = (i*2)-nRefIndex+1;
				//n=i-tslInstallation.length()+1;
				mapTsl.setVector3d("horizontalOffset",n*.5*dOffsetInstallations*vxE);//-(nRefIndex-1)*dOffsetInstallations*vxE);
				//reportNotice("\noffset set of " + i + " set to " + (n*dOffsetInstallations) + vxE);
			}
			tslInstallation[i].setMap(mapTsl);	
			tslInstallation[i].setPropDouble(4,d);
			tslInstallation[i].transformBy(Vector3d(0,0,0));
			//reportNotice("changing elevation to" + d);
		}

		tslInstallation[i].setPropString(2,sDimStyle);
		if (_kNameLastChangedProp ==sPropIntName1) tslInstallation[i].setPropInt(1,nZn);
		if (_kNameLastChangedProp ==sPropDoubleName4) tslInstallation[i].setPropDouble(0,dScale);
		if (_kNameLastChangedProp ==sPropDoubleName5) tslInstallation[i].setPropDouble(1,dTxtH);
	}

// set color for displays
	dpPlan.color(nColor);
	dpPlanBemust.color(nColor);

// the reference point for the wirechase text
	Point3d ptTxt =ptRefText;// _PtG[0];
	if (tslInstallation.length()>nRefIndex-1)
	{
		LineSeg ls = 	ppWirechaseBounds.extentInDir(vxRead);
		//ptTxt = ls.ptMid()-vxRead * (.5*abs(vxRead.dotProduct(ls.ptStart()-ls.ptEnd()))+.1*dTxtH);
		//ptTxt = ptTxt-vxRead*dOffsetInstallations;
		ptTxt .vis(5);
		// vertical
		if (nAlign==1) 
		{
			// move the point to the referenced installation
			ptTxt.transformBy(vzE*dSymbolOffset);
			//ptTxt.transformBy(vzE*(-.5*abs(vzE.dotProduct(ls.ptStart()-ls.ptEnd()))+dSymbolOffset));
			PLine(ptTxt,ptTxt+vxE*.1*dTxtH).vis(5);
			dpPlan.draw(PLine(ptTxt,ptTxt+vxE*.1*dTxtH));
			
		}
	}
	Point3d ptTxtBemust = ptTxt;
	ptTxtBemust.transformBy(csBemust);
	ptTxtBemust.vis(22);
	dpPlanBemust.draw(PLine(ptTxtBemust,ptTxtBemust+vxRead*.1*dTxtH*dScaleBemust));
	
// draw install texts in planview and append to bounds
	String sTxt;
	sTxt.formatUnit(dElevation*dUnitFactor ,sDimStyle);
	sTxt = "H:"+sTxt;
	double dTxtL = dTxtH/dpPlan.textHeightForStyle(sTxt, sDimStyle)*dpPlan.textLengthForStyle(sTxt, sDimStyle);
	ptTxt .vis(1);
	dpPlan.draw(sTxt,ptTxt,vxE,-vzE,-1.1,0,_kDevice);	
	dpPlanBemust.draw(sTxt,ptTxtBemust,vxE,-vzE,-1.1,0,_kDevice);
	{
		PLine pl;
		pl.createRectangle(LineSeg(ptTxt-vyRead*.5*dTxtH,ptTxt+vyRead*.5*dTxtH-vxRead*dTxtL),vxRead,vyRead);
		PlaneProfile pp(pl);
		pp.shrink(-.2*dTxtH);
		ppWirechaseBounds.unionWith(pp);
	}
	ppWirechaseBounds.vis(nColor);	

/*
// add dependeny to the installation below
	int qtyThisSide = tslOnThisSide.length();
	if (nThisIndex>0 && qtyThisSide>1)
	{
		_Entity.append(tslOnThisSide[nThisIndex-1]);
		setDependencyOnEntity(_Entity[_Entity.length()-1]);	
	}


// move the wirechase in relation to the one below if it intersects
	PlaneProfile ppTest = ppProtected;
	ppTest.subtractProfile(ppWirechaseBounds);
	if (qtyThisSide >1 && nThisIndex>0 &&  nThisIndex<qtyThisSide && (ppProtected.area()-ppTest.area())>pow(dEps,2))
	{
		// get the max of this bounds
		LineSeg ls = ppWirechaseBounds.extentInDir(vxPlanDistribute);
		Point3d ptGripBefore = ls.ptMid(), ptGripAfter=ptGripBefore;
		ptGripBefore.vis(1);
		double dX = abs(vxPlanDistribute.dotProduct(ls.ptStart()-ls.ptEnd()));	
		double dY = abs(vyPlanDistribute.dotProduct(ls.ptStart()-ls.ptEnd()));	
		double dMax = dX; if (dMax<dY)dMax=dY;

		int nSteps = 20, nCount;
		double dStep = dMax/nSteps;
				
		// test 3 directions
		Vector3d vTest[] = {vxE,vzE,-vxE};
		double dMaxDist = dX*dY;
		for(int i=0;i<vTest.length();i++)
		{
			ppTest = ppProtected;
			PlaneProfile ppThisBounds = ppWirechaseBounds;
			CoordSys cs;
			cs.setToTranslation(vTest[i]*dStep);	

			double dAreaBefore = ppTest.area();
			ppTest.subtractProfile(ppThisBounds);
			double dAreaAfter = ppTest.area();
			while (dAreaBefore -dAreaAfter >dEps && nCount<100)
			{
				ppThisBounds.transformBy(vTest[i]*dStep);	
				//ppThisBounds.vis(i);
				ppTest = ppProtected;
				ppTest.subtractProfile(ppThisBounds);
				dAreaAfter = ppTest.area();
				nCount++;
			}
				
		// move until completly out of protected
			LineSeg lsAfterTest = ppThisBounds.extentInDir(vxRead);
			lsAfterTest.ptMid().vis(i+3);
			double dThisDist = Vector3d(ptGripBefore-lsAfterTest.ptMid()).length();
			if (dThisDist<dMaxDist)
			{
				dMaxDist=dThisDist;
				ptGripAfter = lsAfterTest.ptMid();
			}
			//ppTest.vis(i);
		}
		ptGripAfter.vis(6);
		_PtG[0].transformBy(ptGripAfter-ptGripBefore);
		
	}
*/

// build guideline
	PLine plGuideBase;
	if (_PtG.length()>0)
	{
		double dExt = U(10);
		if (abs(vzE.dotProduct(_PtG[0]-_Pt0))<dExt)	dExt=0;
		
		Point3d ptGuideBase[0];
		ptGuideBase.append(_Pt0);
		ptGuideBase.append(_PtG[0]-vzE*dExt);
		
		double dX, dZ;
		dX = vx.dotProduct(ptGuideBase[1]-ptGuideBase[0]);
		dZ = vzE.dotProduct(ptGuideBase[1]-ptGuideBase[0]);
		
		// if the z offset extents the x offset draw an angled guideline
		if (abs(dZ)>abs(dX))
		{
			ptGuideBase.append(_Pt0+vx*dX+vzE*abs(dX));
			ptGuideBase.swap(1,2);
		}		
	
		
		for(int p=0;p<ptGuideBase.length();p++)
			plGuideBase.addVertex(ptGuideBase[p]);	
		//plGuideBase.vis(61);	
	}


// flag to draw guideline
	int bDrawGuide=false;
	//if(tslOnThisSide.length()>0 && _ThisInst==tslOnThisSide[0])
		bDrawGuide=true;
	PlaneProfile ppGuide(plGuideBase);
	ppGuide.subtractProfile(ppProtected);
	PlaneProfile ppGuide2(plGuideBase);
	PlaneProfile ppEl(el.plOutlineWall());
	ppEl.shrink(-.5*dTxtH);
	ppGuide2.subtractProfile(ppEl);
	if (abs(ppGuide.area()-ppGuide2.area())<pow(dEps,2))
		bDrawGuide=true;
	if(_Map.getInt("drawGuideLine")) bDrawGuide=true;	
	
// draw guide line if lowest wirechase at this spot or if toggled by the user
	if (bDrawGuide)
	{
		dpPlan.draw(plGuideBase);	
		dpPlanBemust.draw(plGuideBase);	
	}	

	
// publish bounds to others
	PLine plBoundaries[] = ppWirechaseBounds.allRings();
	Map mapBoundaries;
	for(int i=0; i<plBoundaries.length();i++)	
		mapBoundaries.setPLine(i, plBoundaries[i]);	
	_Map.setMap("wirechaseBounds",	mapBoundaries);	
	
	

// WIRECHASE TOOLING-----------------------------------------------------------------------------------	
	int nZnMill = sZnMill.atoi();
	// ref on the side of the wirechase
	Point3d ptRefWireChase = el.zone(nZnMill).ptOrg();
	// transform sheet zones
	if (nZnMill!=0) ptRefWireChase .transformBy(el.zone(nZnMill).vecZ()*el.zone(nZnMill).dH());	
	if (sZnMill == sArZnMill[6]) ptRefWireChase .transformBy(vz*el.dBeamWidth());	
	ptRefWireChase.vis(5);
	
// collect genbeams
	GenBeam gbAll[]=el.genBeam();
	// filter all which lay more outside than selected zone
	GenBeam gb[0];
	for (int i=0;i<gbAll.length();i++)
		if (abs(gbAll[i].myZoneIndex())<=abs(nZnMill))
		{
			gb.append(gbAll[i]);
			//gbAll[i].realBody().vis(2);
		}
	
	
// collect points for wirechase milling	
	Point3d ptMinMax[0];
	ptMinMax=el.plEnvelope(ptRefWireChase).intersectPoints(Plane(ptRef,vx));
	ptMinMax = Line(ptRef,vy).orderPoints(ptMinMax);
	Point3d ptMill[0];
	// bottom or both
	if (ptMinMax.length()>1 &&(nMill==1 || nMill==2))
		ptMill.append(ptMinMax[0])	;
	// top or both
	if (ptMinMax.length()>1 &&(nMill==2 || nMill==3))
		ptMill.append(ptMinMax[1])	;
	// top or both
	if (ptMinMax.length()>1 &&(nMill==1 || nMill==3))
		ptMill.append(ptRef+vy*dElevation);	
	for (int i=0;i<ptMill.length();i++)
		ptMill[i] = ptMill[i].projectPoint(Plane(ptRefWireChase,vzE),0);
	
	
// the wirecahse milling
	double dX,dY,dZ;
	if (ptMill.length()>1)
		dY=abs(vy.dotProduct(ptMill[0]-ptMill[1]));		
	dX = dMillWidth;
	dZ = dMillDepth;
	if (dX>dEps && dY>dEps && dZ>dEps && el.zone(nZnMill).dH()>0)
	{
		Point3d pt = (ptMill[0]+ptMill[1])/2;
		BeamCut bc(pt,vxE,vy,vzE,dX,dY,dZ*2,0,0,0);
		bc.cuttingBody().vis(11);
		if (nZnMill!=0) bc.excludeMachineForCNC(_kAnyMachine);
		bc.addMeToGenBeamsIntersect(gb);	
		
		// the nonail and optional MFB tooling
		PLine pl;
		pl.createRectangle(LineSeg(pt-vxE*.5*dX-vy*.5*dY,pt+vxE*.5*dX+vy*.5*dY),vxE,vy);
		pl.vis(6);
		
		// add nonail areas for all zones on this side
		int nThisMillSide=1; 
		if (sZnMill=="-0")
			nThisMillSide =-1;
		else if (nZnMill!=0)
			nThisMillSide= nZnMill/abs(nZnMill);			
		//if (abs(vz.dotProduct(ptRefWireChase-ptOrg))>U(1)) nThisMillSide *=-1;

		for (int i=0; i<5; i++)
		{
			int nThisZone = (i+1)*nThisMillSide ;
			if (el.zone(nThisZone).dH()<=0)continue;
			ElemNoNail elNN(nThisZone,pl);
			el.addTool(elNN);
		}		
	}	
	
	
// INSTALLATION TOOLING-----------------------------------------------------------------------------------
	// this takes over the control on how to apply cnc tooling to the wirechase/installtion combination.
	// if selected drill operations in the single installation are disabled and all installtions will be
	// combined to one cnc process through the wirechase
	if (nToolInstallation>0)
	{
		// the tooling contour
		PlaneProfile ppInstallationTool;	
		PLine plTools[0],plTool(-el.zone(nZn).vecZ()),plContour;
		double dMaxDepth;
		double dMaxDiam; 
		Point3d ptCen[0];
		// collect contour and properties of all installations
		for(int i=0;i<tslInstallation.length();i++)			
		{
			TslInst tsl = tslInstallation[i];
			if (tsl.map().hasPLine("plToolContour"))
			{
				PLine pl = tsl.map().getPLine("plToolContour");
				PlaneProfile pp(pl);
				if (ppInstallationTool.area()<pow(dEps,2))
					ppInstallationTool = pp;
				else
					ppInstallationTool.unionWith(pp);
				
				ptCen.append(pp.extentInDir(vx).ptMid());
				plTools.append(pl);
				if (tsl.propDouble(2)>dMaxDiam)
					dMaxDiam=tsl.propDouble(2);
				if (tsl.propDouble(3)>dMaxDepth)
					dMaxDepth=tsl.propDouble(3);
			}
		}


		// order and append rectangle
		ptCen = Line(_Pt0,vxElementDistribute).orderPoints(ptCen);
		if (ptCen.length()>1)
		{
			plContour.createRectangle(LineSeg(ptCen[0]-.5*(vyElementDistribute )*dMaxDiam,ptCen[ptCen.length()-1]+.5*(vyElementDistribute )*dMaxDiam),vxElementDistribute ,vyElementDistribute );
			plContour.setNormal(-el.zone(nZn).vecZ());
			if (ppInstallationTool.area()<pow(dEps,2))
				ppInstallationTool=PlaneProfile(plContour);
			else
				ppInstallationTool.joinRing(plContour,_kAdd);			
		}
	
		// we assume only one ring to be present
		PLine plRings[] = ppInstallationTool.allRings();
		if (plRings.length()>0)
			plContour= plRings[0];
		
		Point3d pt[] = plContour.vertexPoints(false);
		Vector3d vDir[0];
		// collect vectors of very small segments starting at the same location to retrieve the direction vec
		PLine plCopy = plContour;
		plCopy.convertToLineApprox(dEps*10);
		Point3d ptCopy[] = plCopy.vertexPoints(false);
		
		for(int i=0;i<pt.length()-1;i++)
		{		
			for(int j=0;j<ptCopy.length()-1;j++)	
			{	
				double d = Vector3d(ptCopy[j]-pt[i]).length();
				if (Vector3d(ptCopy[j]-pt[i]).length()<dEps)
				{
					Vector3d vec = ptCopy[j+1]-ptCopy[j];
					vec.normalize();
					vDir.append(vec);
					vDir[vDir.length()-1].vis(pt[i],i);
					break;
				}
				
			}
		}
		
		if (pt.length()>0)
			plTool.addVertex(pt[0]);
		for(int i=0;i<pt.length()-1;i++)
		{
			Point3d ptAdd = pt[i+1];
			//ptAdd.vis(3);
			if(i==pt.length()-2)
			{
				ptAdd = plContour.closestPointTo(pt[i+1]-vDir[0]*dEps);
				//ptAdd.vis(1);
			}

			plTool.addVertex(ptAdd,plContour.closestPointTo(pt[i]+vDir[i]*dEps));
		}

		//plTool.transformBy(vz*U(300));
		//plTool.vis(1);	
		
		if (plTool.vertexPoints(true).length()>1)
		{
			ElemMill elemMill(nZn*nSide,plTool,dMaxDepth,nToolIndexInstallation,nSide,_kTurnAgainstCourse,_kNoOverShoot);
			el.addTool(elemMill);
		}
		
	// build a solid subtract from tooling
		if (plContour.vertexPoints(true).length()>1)
		{
			SolidSubtract sosu(Body(plContour,el.zone(nZn).vecZ()*dMaxDepth,-1));
			sosu.excludeMachineForCNC(_kAnyMachine);
			sosu.addMeToGenBeamsIntersect(gbAll);
		}
		
	}	
	
//Map mapP = _ThisInst.mapWithPropValues(); 
//mapP.writeToXmlFile("c:\\temp\props.xml");

					







#End
#BeginThumbnail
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
,H`****`"BBB@#__9
`





#End
