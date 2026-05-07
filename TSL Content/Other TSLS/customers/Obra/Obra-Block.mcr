#Version 8
#BeginDescription
/// Version 1.5   th@hsbCAD.de   13.03.2009
/// Griffveränderung deaktiviert, achsensymmetrisches spiegeln ermöglicht
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary>
/// This tsl displays a customized block and allows the optional insertion of
/// additional non graphical output information, such as screws, bolts etc
/// </summary>

/// <insert>
/// Insert the tsl and enter a valid block name. 
/// When a Block-drawing is used by the script, the script will first look in the table 
/// of loaded blocks to find a matching block name.
/// If no such block was found, the file system is checked if there exists a block with
/// the specified name. The file system is checked at the last used block load-path.
/// If the script execution finds that block drawing, it is inserted into the drawing automatically.
/// </insert>

/// <property Gruppe, Layername oder Zonenbuchstabe Lang=de>
/// Diese Eigenschaft gestattet dem Benutzer eine variable Steuerung der Layer,-
/// bzw Gruppenzuordnung des TSL's
/// Gültige Eingaben sind existierende Gruppennamen (z.B. Haus\Dach\Zange), freie 
/// Layernamen oder Zonenbuchstaben (C,I,J,T,Z)
/// Die Eingabe eines gültigen Gruppennamens ordnet das TSL der betreffenden Gruppe zu.
/// Wird ein gültiger Zonenbuchstabe eingegeben und ist das abhängige Bauteil einer Gruppe
/// zugeordnet, so wird das TSL dem entsprechenden Gruppenlayer zugewiesen und ist
/// dadurch über den Reiter Einstellungen in der Konsole steuerbar (I = Information, 
/// T = Werkzeug etc).
/// Entspricht die Eingabe weder einem gültigen Gruppennamen, noch einem Zonenbuchstaben,
/// so wird ein Layer mit dem angegebenen Namen erzeugt. Ungültige Buchstaben des
/// Layernamens werden automatisch ersetzt.
/// </property>

/// <property Group, Layername or Zone Character Lang=en>
/// This property enables a fleible group or layer control of the tsl
/// Valid entries are existing group names (i.e. House\Roof\Rafter), Layernames
/// or zone characters.
/// If you enter a valid group name the instance will be assigned to this group.
/// Entering a valid zone character (C,I,J,T,Z) will assign the instance to the 
/// designated layer of the group if the linked instance is also assigned to a group.
/// If the entered string is not a valid group name and not a valid zone character it
/// will assign the instance to a new layer with the given name. Invalid characters will
/// be automatically replaced.
/// </property>

/// <command name="Add Hardware">
/// If the user fires the context command 'user defined -> Add Hardware' one can append additional
/// non graphical information such as screws, bolts.
/// NOTE: the instance of the tsl will be renamed in the OPM, so you will not see the catalog entries
/// of the parent tsl.
/// The concept of appending hardware is driven by catalog entries, so one has to edit those entries in
/// order to insert the tsl efficiently.
/// </command>

/// <version  value=”1.1” date=”20january09”></version>


/// History
/// Version 1.5   th@hsbCAD.de   13.03.2009
/// Griffveränderung deaktiviert, achsensymmetrisches spiegeln ermöglicht
/// Version 1.4   th@hsbCAD.de   13.03.2009
/// Eigenschaftsbezeichnungen aktualisiert
/// Abhängigkeiten zwischen Block und Hardware verbessert
/// Version 1.3   th@hsbCAD.de   21.01.2009
/// Verbesserung des Teilevergleichs der Verbindungsmittel durch Abhängigkeit von Nummerierung
/// Version 1.2   th@hsbCAD.de   21.01.2009
/// Datenausgabe an hsbBOM als Strukturliste, Datenausgabe an Excel konventionell
/// Version 1.1   th@hsbCAD.de   20.01.2009
/// Abhängigkeit zum aktuellen BKS, frei drehbar
// basics and props
	U(1,"mm");

	String sArNY[] = { T("|No|"), T("|Yes|")};
	String sArCs[] = { T("|WCS|"), T("|UCS|")};

	PropString sName(3, "", T("|Name|"));	
	PropString sMat(4, "", T("|Material|"));	
	PropString sGrade(5, "", T("|Quality|"));	
	PropString sLabel(6, "", "Artikelnummer (Label)");	
	PropString sSubLabel(7, "", "Detail (PH)");	
	PropString sType(8, "", "Arbeitsgruppe");	
	PropString sInfo(9, "", T("|Information|"));	
		
	PropInt nQty(1, 1, T("|Quantity|"));
	
	PropDouble dLength(0, 0, T("|Length|"));
	PropDouble dWidth(1, 0, T("|Width|"));
	PropDouble dHeight(2, 0, T("|Height|"));
	PropDouble dDiameter(3, 0, T("|Diameter|"));

	PropString sShowPlan(2, sArNY, T("|Show plan view information|"));
	PropString sLayerGroup(0, "Z", T("|Group, Layername or Zone Character|"));	
	PropString sDimStyle(1,_DimStyles,T("|Dimstyle|"));
	PropInt nColor(0,3,T("|Color|"));
		
// on insert
	if (_bOnInsert)
	{	
		PropString sBlock(10, "", T("|Name of Block|"));
		PropString sHWList(11, "", T("|List of Hardware (separate by ';')|"));
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialogOnce();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);	

		_Pt0 = getPoint();
		
		PrPoint ssP("\n" + T("|Pick second Point (defines direction)|"),_Pt0); 
		if (ssP.go()==_kOk)// do the actual query
			_PtG.append(ssP.value());
		
	// declare the tslProps
		TslInst tslNew;
		Vector3d vUcsX = _XU;
		Vector3d vUcsY = _YU;
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		
		dArProps.append(dLength);
		dArProps.append(dWidth);		
		dArProps.append(dHeight);
		dArProps.append(dDiameter);			
		
		nArProps.append(nColor);
		nArProps.append(nQty);
				
		sArProps.append(sLayerGroup);
		sArProps.append(sDimStyle);
		sArProps.append(sShowPlan);			
		sArProps.append(sName);
		sArProps.append(sMat);	
		sArProps.append(sGrade);
		sArProps.append(sLabel);
		sArProps.append(sSubLabel);	
		sArProps.append(sType);	
		sArProps.append(sInfo);					
		sArProps.append(sBlock);	
	

		ptAr.append(_Pt0);
		ptAr.append(_PtG[0]);
		

		mapTsl.setString("HWList",sHWList);
		tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
			nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
	
			
		eraseInstance();	
		return;	
	}
// end on insert_______________________________________________________________________________________	
	
//ints
	//int nCs = sArCs.find(sCs,0);
	int bShowPlan = sArNY.find(sShowPlan);
	int nMode = _Map.getInt("Mode"); // 0 = block display mode
	String sCompare;
	
// Display
	Display dp(nColor);
	Display dpPlan(nColor);
	dpPlan.dimStyle(sDimStyle);
	dpPlan.addViewDirection(_ZW);


		
// coordinate system
	Vector3d vx,vy,vz=_ZE;
	//if (nCs == 1)// UCS
	//	vz = _ZU;

//export	
	Map mapSub;
	mapSub.setString("Name", sName);
	mapSub.setInt("Qty", nQty);
	if (dWidth>0) mapSub.setDouble("Width", dWidth);
	if (dLength>0) mapSub.setDouble("Length", dLength);
	if (dHeight>0) mapSub.setDouble("Height", dHeight);				
	if (dDiameter>0) mapSub.setDouble("Diameter", dHeight);
	mapSub.setString("Mat", sMat);
	mapSub.setString("Grade", sGrade);
	mapSub.setString("Info", sInfo);
	//mapSub.setString("Volume", "");						
	//mapSub.setString("Profile", "");	
	mapSub.setString("Label", sLabel);					
	mapSub.setString("Sublabel", sSubLabel);	
	mapSub.setString("Type",sType);

			
	// build a compare key
	sCompare = sCompare + sName+nQty + sLabel +"_"+ sSubLabel +"_"+ sType  + dLength+"_" + dHeight+"_" +dWidth + _ThisInst.groups();

// dxaoutput for hsbExcel
	dxaout("Name",sName);// description
	if (dWidth>0)  dxaout("Width", dWidth/U(1,"mm"));// width
	if (dLength>0) dxaout("Length", dLength/U(1,"mm"));// length
	if (dHeight>0) dxaout("Height", dHeight/U(1,"mm"));// length
	if (dDiameter>0) dxaout("Diameter", dDiameter/U(1,"mm"));// length

	dxaout("Group", _ThisInst.groups());// group
	dxaout("Label", sLabel);		
	dxaout("Sublabel", sSubLabel);					
	dxaout("Sublabel2", sType);	
	dxaout("Info", sInfo);	

	model(sName);
	material(sMat);	


// main block mode	
	if (nMode==false)
	{
		PropString sBlock(10, "", T("|Name of Block|"));
		PropString sHWList(11, "", T("|List of Hardware (separate by ';')|"));		
	// add triggers
		String sTrigger[] = {T("|Add Hardware|")};
		for (int i = 0; i < sTrigger.length(); i++)
			addRecalcTrigger(_kContext, sTrigger[i]);

	// add hardware on dbCreate
		if (_bOnDbCreated)
		{
		// declare the tslProps
			TslInst tslNew;
			Vector3d vUcsX = _XE;
			Vector3d vUcsY = _YE;
			Beam bmAr[0];
			Entity entAr[0];
			Point3d ptAr[0];
			int nArProps[0];
			double dArProps[0];
			String sArProps[0];
			Map mapTsl;
							
			int n;
			String sList = _Map.getString("HWList");
			entAr.append(_ThisInst);
			while (sList.token(n)!="")
			{
				String sToken = sList.token(n);
				sToken.trimLeft();
				sToken.trimRight();
				sToken.makeUpper();

				ptAr.setLength(0);
				//if (sShowPlan== sArNY[1])
					ptAr.append(_Pt0 -_YW *dpPlan.textHeightForStyle("O",sDimStyle)*1.2);
				//else
				//	ptAr.append(_Pt0);						
				ptAr.append(ptAr[0]-_YW * 2*(n+1)*dpPlan.textHeightForStyle("O",sDimStyle)*1.2);

				mapTsl.setInt("Mode",1);

				tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
				tslNew.setPropValuesFromCatalog(sToken);	
				tslNew.transformBy(Vector3d(0,0,0));
				n++;	
			}
		}	
			
	// trigger0: add Hardware
		if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
		{
			sBlock.setReadOnly(true);
			sHWList.setReadOnly(true);
			TslInst tsl = _ThisInst;
	   		tsl.setCatalogFromPropValues("thisInstance");
			sDimStyle.set(tsl.propString(1));
			
		// clear settings
			tsl.setPropValuesFromCatalog(T("|_Default|"));	
			setOPMKey("Hardware");
			showDialog();	
			
		// declare the tslProps
			TslInst tslNew;
			Vector3d vUcsX = _XW;
			Vector3d vUcsY = _YW;
			Beam bmAr[0];
			Entity entAr[0];
			Point3d ptAr[0];
			int nArProps[0];
			double dArProps[0];
			String sArProps[0];
			Map mapTsl;
			
			dArProps.append(dLength);
			dArProps.append(dWidth);		
			dArProps.append(dHeight);
			dArProps.append(dDiameter);			
			
			nArProps.append(nColor);
			nArProps.append(nQty);
					
			sArProps.append("BlockBeschriftung");
			sArProps.append(sDimStyle);
			sArProps.append(sArNY[1]);			
			sArProps.append(sName);
			sArProps.append(sMat);	
			sArProps.append(sGrade);
			sArProps.append(sLabel);
			sArProps.append(sSubLabel);	
			sArProps.append(sType);	
			sArProps.append(sInfo);					

			if (_ThisInst.propString(2)== sArNY[1])
				ptAr.append(_ThisInst.gripPoint(1));
			else
				ptAr.append(_Pt0);						
			ptAr.append(ptAr[0]-_YW *dpPlan.textHeightForStyle("O",sDimStyle)*1.2);

			entAr.append(_ThisInst);
			
			mapTsl.setInt("Mode",1);
			tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
			tslNew.transformBy(Vector3d(0,0,0));
			setOPMKey("");	
			int ret = tsl.setPropValuesFromCatalog("thisInstance");		
		}

	// preset name if empty
		if (sName == "")
			sName.set(sBlock);
				
	// repos grip and get vecs		
		_PtG[0] = _PtG[0]-vz * vz.dotProduct(_PtG[0]-_Pt0);
		vx = _XE;_PtG[0]-_Pt0;
		vx.normalize();
		vy = _YE;//vx.crossProduct(-vz);
	
		vx.vis(_Pt0,1);
		vy.vis(_Pt0,3);
		vz.vis(_Pt0,150);	
	
	// draw
		Block bl(sBlock);
		dp.draw(bl ,_Pt0,vx,vy,vz);
		
		
	// data collector
		_Map.setMap("TSLBOM", mapSub);


	// verify parts
		int nPosParts[0];
		Map mapShop, mapParts;
		mapShop = _Map.getMap("TslShop");
		mapParts = mapShop.getMap("parts");
		Entity entParts[0];
		for (int m=0;m<mapParts.length();m++)
		{
			if (mapParts.hasMap(m))
			{
				Map mapPart = mapParts.getMap(m);
				String s = mapParts.keyAt(m);
				Entity ent = mapPart.getEntity(s);
				
				if (!ent.bIsValid() || entParts.find(ent)>-1)
				{
					mapParts.removeAt(m,true);				
				}
				// it is a tsl being linked
				else if (ent.bIsKindOf(TslInst()))
				{
					TslInst tslPart =  (TslInst)ent;
					// get the map of the linked
					Map mapHW = tslPart.map();		
					
					// test if the linked tsl knows me as it's parent
					String sMyParent = mapHW.getString("myParent");
					String sThisIs = _ThisInst.handle();							
					if (sThisIs == sMyParent)
					{
						PLine(tslPart.ptOrg(),_Pt0).vis(m);
						nPosParts.append(tslPart.posnum());
						entParts.append(ent);	
					}	
					else
						mapParts.removeAt(m,true);	

				}
			}		
		}
	// order appended part numbers
		String sCompareSubparts;
		for (int i=0;i<nPosParts.length();i++)
			for (int j=0;j<nPosParts.length()-1;j++)
			{
				if (nPosParts[j]>nPosParts[j+1])
					nPosParts.swap(j,j+1);	
			}
		for (int i=0;i<nPosParts.length();i++)
			sCompareSubparts	= sCompareSubparts+"_" + String(nPosParts[i]);
			
		sCompare = sCompare  + 	"_Subparts" + sCompareSubparts;
		
		mapShop.setMap("parts",mapParts);
		_Map.setMap("TslShop", mapShop);
	}
// end block mode
	
	
	
// Hardware mode	
	else if(nMode == 1)
	{
		
		setOPMKey("Hardware");
		setExecutionLoops(2);
		sShowPlan.setReadOnly(true);	
		sShowPlan.set(sArNY[1]);
		bShowPlan = sArNY.find(sShowPlan);
		TslInst tsl;
		if (_Entity.length()>0)
		{
			setDependencyOnEntity(_Entity[0]);
			if (_Entity[0].bIsKindOf(TslInst()))
				tsl = (TslInst)_Entity[0];
		
		}
		
		// check props
		if (tsl.bIsValid())
		{
			sDimStyle.setReadOnly(true);	
			sDimStyle.set(tsl.propString(1));
	
		// maps
			Map mapParts,mapShop,mapParent;
			
		// get parent
			mapParent = tsl.map();
			mapShop = mapParent.getMap("TslShop");	
			mapParts = mapShop.getMap("parts");
			
			
		// set parent map
			mapSub.setEntity(_ThisInst.handle(),_ThisInst);//
			mapParts.setMap(_ThisInst.handle(), mapSub);
			mapShop.setMap("parts", mapParts);		
			mapParent.setMap("TslShop", mapShop);
			tsl.setMap(mapParent);
		
		// store the parent tsl in map
			_Map.setString("myParent", tsl.handle());
			
			PLine (tsl.ptOrg()+_XW*U(10),_Pt0+_XW*U(10)).vis(211);
		}	
		
			
		//dpPlan.draw(sName,_Pt0,_XW,_YW,0,0);	
		
	}		
	
	
// draw information with a box and a guideline in plan view
	// requires declarations of
	//    String sDimStyle; // the dimstyle
	//    String sDesc; 	// the text to be displayed
	//    int nColor; 		// the text color be displayed	
	//		bShowPlan;			// flag if info to be shown
	// if multiple grip points are in use change index of _PtG[...]
	if (bShowPlan)
	{
		String sDesc;
		if (sName.length()>0)
			sDesc = sName;
		//else
		//	sDesc = sBlock;

		Point3d ptRef;
		if (nMode == 0 && _PtG.length() < 2)
			_PtG.append(_Pt0 + (_YW + _XW) * U(300));
		
		if (nMode == 0) 
			ptRef = _PtG[1];
		else
			ptRef = _PtG[0];
		
		dpPlan.draw(sDesc,ptRef,  _XW, _YW, 1, 0, _kDevice);
		
		PLine plBox;
		double dBoxLength, dBoxHeight, dBoxXOffset;
		dBoxLength = dpPlan.textLengthForStyle(sDesc,sDimStyle);
		dBoxXOffset = dpPlan.textLengthForStyle("O",sDimStyle);
		dBoxLength += 2*dBoxXOffset;		
		dBoxHeight= dpPlan.textHeightForStyle(sDesc,sDimStyle) * 1.2;		
		plBox.createRectangle(LineSeg (ptRef - (_XW*dBoxXOffset+_YW * dBoxHeight), ptRef+(_XW*(dBoxLength+2*dBoxXOffset)+_YW*dBoxHeight)), _XW, _YW);
		PLine plGuide(_Pt0, plBox.closestPointTo(_Pt0));
		dpPlan.draw(plBox);
		dpPlan.draw(plGuide);		
	}	




// assignment
	if (sLayerGroup != "")
	{	
		// find group name
		int bFound;
		Group grAll[] = Group().allExistingGroups();
		for (int i=0;i<grAll.length();i++)
			if (grAll[i].name() == sLayerGroup)
			{
				bFound=true;
				grAll[i].addEntity(_ThisInst,TRUE,0,'T');
				break;	
			}
	
		// no valid groupname found, assuming it is a layername
		if (!bFound && _Entity.length()>0)
		{
			Entity ent = _Entity[0]; // assign your entity here
			String sLayer = sLayerGroup;
			sLayer.makeUpper();
	
		// group assignment via entity
			String sGroupChars[] = {'T', 'I','J','Z','C'};
			int nFindChar = sGroupChars.find(sLayer);
			if (sLayer.length()==1 && nFindChar >-1)// if you want to allow manual layer assignments replace <1> with <_bOnDbCreated>)
			{
				//overwrite the automatic layer assignment 
				assignToLayer(ent.layerName());
				Group grEnt[0];
				grEnt = ent.groups();
				for (int g = 0; g < grEnt.length(); g++)	
					grEnt[g].addEntity(_ThisInst, false, ent.myZoneIndex(),sLayer.getAt(0));
				if (grEnt.length()<1)
					assignToLayer(sLayerGroup);	
			}
		// create a new layer and/or assign it to it
			else
				assignToLayer(sLayerGroup);
		}
	}


// set the compare key
	setCompareKey(sCompare);		


#End
#BeginThumbnail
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
IH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`__]D`
`





#End
