#Version 8
#BeginDescription
/// Version 2.2    th@hsbCAD.de   14.05.2010
/// Sondertext für Darstellung Klappladen und Schiebeladen in Fensterliste ergänzt


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary>
/// This tsl enables the visualization of opening directions and shutter devices. It is also a
/// required prerequisite to create a graphical schedule table with the tsl BF-Fensterliste
/// </summary>

/// <insert>
/// Select any opening with hsbData
/// <command name="Reread Symbols">
/// The symbols are stored with the instance of this tsl. This command reloads the symbols from file.
/// </command>

/// <remark>
/// Baufritz design copyright applies.
/// This tsl is dependent from user defined window, door or assembly
/// styles as well as from custom defined property sets.
/// </remark>

/// History
/// Version 2.2    th@hsbCAD.de   14.05.2010
/// Sondertext für Darstellung Klappladen und Schiebeladen in Fensterliste ergänzt
/// Version 2.1    th@hsbCAD.de   20.04.2010
/// Symbolgriff wird beim Einfügen außermittig platziert
/// Version 2.0    th@hsbCAD.de   19.04.2010
/// Sonderdarstellung Klappladen (von außen) korrigiert
/// Version 1.9    th@hsbCAD.de   26.03.2010
///   - Symboländerung nun auch für Außentüren innerhalb TürFensterkombinationen
/// Version 1.8    th@hsbCAD.de   23.03.2010
/// Abhängigkeit zwischen Fenstern und TF-Kombis ergänzt
/// Version 1.7    th@hsbCAD.de   08.03.2010
///  - Lage des Symboltextes nicht unterhalb der oberen Öffnungskante
/// Version 1.6    th@hsbCAD.de   08.03.2010
/// - Nummerierung vollständig überarbeitet. Die Nummerierung ist nun nicht mehr abhängig von der Positionsnummer des TSL's,
///   sondern wird als Wert mit der Instanz gespeichert
/// - neue Befehle im Kontextmenü zum löschen und setzen der Nummer, sowie um eine Überschreibung der Standardnotiz bei
///   entfernten Öffnungen zu definieren
/// - die Darstellung des Öffnungsstempels bleibt auch erhalten, wenn die Öffnung gelöscht wurde. Sobald die Objetreferenz gelöscht
///    wurde ändert sich der inhalt des Kontextbefehls
/// Version 1.5    th@hsbCAD.de   03.11.2008
/// Version 1.4    th@hsbCAD.de   20.10.2008
///    - Anschlagsseite
///    - Darstellung Anschlagssymbol in Planansicht deaktiviert
/// Version 1.3    th@hsbCAD.de   09.10.2008
///    - Kurzbezeichungen vereinheitlicht
/// Version 1.2    th@hsbCAD.de   29.07.2008
///    - neues Einfügeverhalten: wird der Befehl mit einem Katalogeintrag aufgerufen, so wird kein Dialog angezeigt
/// Version 1.1    th@hsbCAD.de   28.07.2008
///    - Einfügen von Duplikaten unterbunden
///    - Darstellung Öffnungssymbol Sonderformen verbessert
///    - automatische Nummerierung in Abhängigkeit aller vorhandenen Fenster und/oder Türen
///    - Lage Anschlußsymbol verschoben
/// Version 1.0    th@hsbCAD.de   25.07.2008
///    - definiert Öffnungssymbole und ordnet Eigenschaftssätze zu

// basics and prop
	U(1,"mm");
	PropInt nStartNumber (1,1,T("|Start Number|"));	
	PropInt nColor (0,154,T("|Color|"));	
	PropString sLineType(1,_LineTypes,T("|Linetype|"));
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	//_PtG.setLength(0);
	
	// the names of the property sets, need to be valid
	String sPropSetFrameWindow = "Fenstercontainer";
	String sPropSetWindow = "Fenster";
	String sPropSetDoor = "Türen";
	String sPropSetFrameDoor = "Türcontainer";
	
	String sArCategory[] = {"Fenster", "Außentüren","Innentüren", "Tore"};
	String sArCategoryKey[] = {"FE", "AT","IT", "TOR"};

	
// COPY 0 START___________________________SYMBOL DEFINITION___________________________________________
	String sPath = _kPathHsbCompany+ "\\TSL\\hsbSymbolRecords.xml";
// COPY 0 START___________________________SYMBOL DEFINITION___________________________________________

	
// on insert
	if (_bOnInsert)
	{
		
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);
		
		PrEntity ssE("|select windows, doors, openings|", OpeningSF());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();
		
		// declare the tsl props
		TslInst tslNew;
		Beam bmAr[0];
		Entity entAr[1];
		Point3d ptAr[1];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		
		sArProps.append(sDimStyle);
		sArProps.append(sLineType);
		nArProps.append(nColor);	
		nArProps.append(nStartNumber);
					
	// loop all openings
		for (int i=0; i< ents.length();i++)
		{	
			// the opening
			Opening op =(Opening)ents[i];

			// get the coordSys of the linked element
			Element el = op.element();
			if (!el.bIsValid())
				continue;

			// check if tag is already appended
			TslInst tsl[] = el.tslInst();
			int nFound;
			for (int i=0;i<tsl.length();i++)
			{
				Entity ents[] = tsl[i].entity();
				if (tsl[i].scriptName() == scriptName() && ents.find(op)>-1)
					nFound=true;	
			}
			
			if (nFound)
			{
				reportNotice("\n" + scriptName()+ " " + T("|is already attached to:|"));
				reportNotice("\n   " + T("|Entity handle|") + ": " + op.handle());
				reportNotice("\n   " + T("|Element|") + ": " + el.number());
				reportNotice("\n   " + T("|Size|") + ": " + op.width() +"x" + op.height());				
				continue;	
			}
		
			Vector3d vx,vy,vz;
			vx = el.vecX();
			vy = el.vecY();
			vz = el.vecZ();	
			
			// the midpoint of the opening
			PlaneProfile ppOp(op.plShape());
			LineSeg ls = ppOp.extentInDir(vx);
			Point3d ptMid = ls.ptMid();
			
			ptAr[0] = ptMid;									
			entAr[0] = ents[i];
			
			tslNew.dbCreate(scriptName(), vx,vy,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
		}// next i
		
		eraseInstance();
		return;	
	}
// end on insert_______________________________________________________________________________________________

// get the opening from entity and set dependency
	OpeningSF op;
	Opening opChilds[0];	
	for (int i=0;i<_Entity.length();i++)
	{
		
		
		if (_Entity[i].bIsKindOf(OpeningSF()) && !op.bIsValid())
		{
			setDependencyOnEntity(_Entity[i]);
			Entity ent;
			ent = _Entity[i];
			op = (OpeningSF )ent;
			//break;	
		}	
		else if (!_Entity[i].bIsKindOf(OpeningSF())	)
		{
			setDependencyOnEntity(_Entity[i]);	
		}
	}

	int bObjectErased;
	if (!op.bIsValid() && !_Map.getEntity("el").bIsValid())
	{
		eraseInstance();
		return;	
	}		
	else if (!op.bIsValid() && _Map.getEntity("el").bIsValid())
	{
		bObjectErased=true;
	}	

// on creation
	if (_bOnDbCreated)
	{
		// read the symbol map from file
		_Map.readFromXmlFile(sPath);
		_Map.setString("objectErasedMessage","entfallen");
	}	


	
// add triggers
	String sTrigger[0];
	sTrigger.append(T("|Assign Number|"));
	if (bObjectErased)	
		sTrigger.append(T("|Notes Override|"));
	else	
	{
		sTrigger.append(T("|Erase Number|"));
		sTrigger.append(T("|Reread Symbols|"));
	}

	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		int nOldNumber = _Map.getInt("number");
		String s = getString(T("|Enter start number or press <Enter>|") + " <" + nOldNumber + ">");
		int n=s.atoi();
		if ((String)n==s && n>0)
			nStartNumber.set(n);
		else
			reportMessage("\n" + T("|Please enter an integer.|"));
		
	}		
// trigger1: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		if (bObjectErased)
		{
			String s = getString(T("|Notes override|") + " <" + _Map.getString("objectErasedMessage")+ ">");
			if (s.length()>0)
				_Map.setString("objectErasedMessage",s);	
		}
		else
			_Map.setInt("number",0);
	}
// trigger2: 
	if (!bObjectErased && _bOnRecalc && _kExecuteKey==sTrigger[2]) 
	{
		Map mapXml;
		mapXml.readFromXmlFile(sPath);
		// append / overwrite existing map
		for (int i = 0; i < mapXml.length();i++)
			_Map.setMap(mapXml.keyAt(i), mapXml.getMap(i));
	}


// get the coordSys of the linked element
	Element el = op.element();
	if (!el.bIsValid())
	{
		Entity ent = 	_Map.getEntity("el");
		el =(Element) ent;
	}
	if (!el.bIsValid())
	{
		eraseInstance();
		return;	
	}
	_Map.setEntity("el",el);	

	Point3d ptOrg = el.ptOrg();
	Vector3d vx,vy,vz,vxOp;
	vx = el.vecX();
	vy = el.vecY();
	vz = el.vecZ();
	vxOp = op.coordSys().vecX();
	assignToElementGroup(el,true,0,'E');

// the midpoint of the opening
	op.plShape().vis(3);
	PlaneProfile ppOp(op.plShape());
	LineSeg ls = ppOp.extentInDir(vx);
	Point3d ptMid = ls.ptMid();
	ptMid.vis(3);
	
// detect and store the category
	int nCat = sArCategoryKey.find(op.description());
	_Map.setInt("category",nCat);	

// on creation or reassignment find valid number and store it
	if (_bOnDbCreated || (_bOnRecalc && _kExecuteKey==sTrigger[0]) || _kNameLastChangedProp==T("|Start Number|") )
	{	
	// collect all instances in the (grouped) dwg
		Group grAll[0];
		TslInst tslAllTags[0];

		grAll = Group().allElementGroups();
		for (int i=0; i< grAll.length();i++)
		{
			Element elGr = grAll[i].elementLinked();
			elGr.plEnvelope().vis(i);
			if (elGr.bIsValid())
			{
			// collect the associated object tsl
				TslInst tslAttached[0];
				tslAttached= elGr.tslInst();
				for (int t =0; t< tslAttached.length(); t++)
				{
					String s = tslAttached[t].scriptName();
					s.makeUpper();
					if (s=="BF-ÖFFNUNGSSTEMPEL" && tslAttached[t]!=_ThisInst && tslAttached[t].bIsValid())
					{
						tslAllTags.append(tslAttached[t]);
					}
				}
			}
		}
	
	// collect instances with same category
		TslInst tslTags[0];
		int nAllCategories[0];		
		for (int i=0; i< tslAllTags.length();i++)
		{	
			int n=-1;
			if (tslAllTags[i].map().hasInt("category"))
				n=tslAllTags[i].map().getInt("category");
				
			if (n==nCat)
			{
				tslTags.append(tslAllTags[i]);
				nAllCategories.append(n);						
			}
		}
	
	// collect all existing numbers
		int nMain[0];
		for (int i = 0; i < tslTags.length(); i++)
		{
			Map map = tslTags[i].map();
			if (map.hasInt("number"))
			{
				int n = map.getInt("number");
				
				//if (nMain.find(n)<0 && n>0)
					nMain.append(n);	
			}					
			else
				nMain.append(0);	
		}

	// find next free number
		int nFree=nStartNumber;
		for (int i = 0; i < tslTags.length(); i++)
		{
			for (int j= 0; j< tslTags.length(); j++)
			{
				if(nAllCategories[j]!=nCat) continue;
				int n = nMain.find(nFree);
				
				if(n>-1 && nAllCategories[n]==nCat)
					nFree++;
				else if (n>-1 && nAllCategories[n]!=nCat) continue;	
			}
		}
		_Map.setInt("number",nFree);	
		
	// write message to console if startnumber and assigned number are different
		if (nFree!=nStartNumber)
		{
			reportNotice("\n\n***** " + scriptName() + " *********************************************************\n"+
			 T("|The requested Number|") + " " + nStartNumber + " " + T("|is already used|") +  ", "  + nFree + " " + T("|will be assigned|") + 
			 "\n****************************************************************************************");	
		}
		nStartNumber.set(nFree);
	}

/*
// get pos num - the posnum is derived from the posnum of the TslInst in dependency of the opening type
	int nPos=1;
	for (int i =0; i< tslAllTags.length(); i++)
	{
		// get the opening
		Entity ents[] = tslAllTags[i].entity();
		for (int e =0; e< ents.length(); e++)
			if (ents[e].bIsKindOf(OpeningSF()))
			{	
				OpeningSF opTag = (OpeningSF)ents[e];

				
				if (opTag.description() == op.description() && tslAllTags[i].posnum()<_ThisInst.posnum())
				{
					nPos++;
					if (_bOnDebug)
					{
						reportNotice("\n tag"+ opTag.description());
						reportNotice("\n op"+ op.description());
						reportNotice("\n tag pos"+ tslAllTags[i].posnum());
						reportNotice("\n this pos"+ _ThisInst.posnum());																
						
					}							
				}
			}
	}
	if (_bOnDebug)
		reportNotice("\n this posnum = "+ nPos);
	//int nPos = _ThisInst.posnum();
	
	if (_ThisInst.posnum() < 0)
		sPos = T("|Assign pos num|");
	else if (nCat < 0)
		sPos = T("|Invalid Opening Category|");
	else
		sPos = nPos;	
*/
	String sPos = _Map.getInt("number");
	
// assign propsets by cat
	String sSetFrame, sSetFilling;
	if ( nCat == 0)// window
	{
		sSetFrame = sPropSetFrameWindow;
		sSetFilling = sPropSetWindow;
		op.removePropSet(sPropSetDoor);	
		op.removePropSet(sPropSetFrameDoor);	

		if (op.openingType() == _kAssembly)
		{
			op.attachPropSet(sSetFrame );	
			op.removePropSet(sSetFilling );	
		}
		if (op.openingType() == _kWindow)
		{
			op.attachPropSet(sSetFrame );	
			op.attachPropSet(sSetFilling );
			opChilds.append(op);	
		}
	}
	if((op.openingType()==_kDoor || op.openingType()==_kAssembly) && op.description()!= "FE")
	{
		sSetFrame = sPropSetFrameDoor;
		sSetFilling = sPropSetDoor;
		op.removePropSet(sPropSetWindow);	
		op.removePropSet(sPropSetFrameWindow);				
		if (nCat == 1)// exterior doors
		{
			op.attachPropSet(sSetFrame );
			op.attachPropSet(sSetFilling );
		}
		else if (nCat == 2)// interior doors
		{
			op.attachPropSet(sSetFrame );
			op.attachPropSet(sSetFilling );
		}
		else if (nCat == 3)// garage
		{
			op.attachPropSet(sSetFrame );
			op.attachPropSet(sSetFilling );			
		}
		// single door, append to childs
		if (op.openingType() == _kDoor)	
			opChilds.append(op);	
	}

// declare extended opening data maps
	Map mapFrame, mapFilling;

// get/set extended opening data
	mapFrame = op.getAttachedPropSetMap(sSetFrame );
	mapFrame.setString("Nummer",sPos);	
	op.setAttachedPropSetFromMap(sSetFrame , mapFrame);	

// query children openings on assemblies, childrens must be appended to element group !!
	if (op.openingType() == _kAssembly)
	{
		Group gr = el.elementGroup();
		Entity ents[] = gr.collectEntities(true,Opening(),_kModelSpace);
		for (int i =0; i< ents.length(); i++)
		{

			Opening opChild = (Opening)ents[i];	
		// the midpoint of the opening
			PlaneProfile ppChild(opChild.plShape());
			LineSeg ls = ppChild.extentInDir(vx);
			Point3d ptMidChild = ls.ptMid();
			
			if (ppOp.pointInProfile(ptMidChild) != _kPointOutsideProfile && opChild != op)
			{
				// append to Entity array
				if (_Entity.find(ents[i])<0)
				{
					_Entity.append(ents[i]);
					setDependencyOnEntity(_Entity[_Entity.length()-1]);	
				}				
				
				
				opChilds.append(opChild);	
				ptMidChild.vis(i);
			}
		}		
	// order childs in element vx
		for (int i =0; i< opChilds.length(); i++)
			for (int j =0; j< opChilds.length()-1; j++)
			{
				double d1,d2;
				d1 = vx.dotProduct(opChilds[j].coordSys().ptOrg()-ptOrg);
				d2 = vx.dotProduct(opChilds[j+1].coordSys().ptOrg()-ptOrg);
				if (d1>d2)
					opChilds.swap(j,j+1);	
			}
	}// end type assembly

// reset the property set of the childs if it is an assembly	
	int bChildHasDoor;
	if (op.openingType() == _kAssembly)
	{	
		for (int i =0; i< opChilds.length(); i++)
		{
			if(opChilds[i].openingType() == _kDoor)
				bChildHasDoor=true;;
				
			// attach custom property set
			opChilds[i].attachPropSet(sSetFilling);
			// remove frame prop sets
			opChilds[i].removePropSet(sPropSetFrameWindow );
			opChilds[i].removePropSet(sPropSetFrameDoor);
		}	
	}	


// Display
	Display dpElement(nColor),dpElement2(nColor), dpPlan(nColor),dpPlan2(nColor);		
	dpElement.dimStyle(sDimStyle);
	dpElement2.dimStyle(sDimStyle);
	dpElement2.lineType(sLineType);
	dpElement.addViewDirection(vz);
	dpElement.addHideDirection(vy);
	dpElement2.addHideDirection(vy);
	
	dpPlan.dimStyle(sDimStyle);
	dpPlan.addViewDirection(vy);
	double dTxtHeightPlan = dpPlan.textHeightForStyle("O",sDimStyle);	
	
	dpPlan2.dimStyle(sDimStyle);
	dpPlan2.addViewDirection(vy);
	if (_Map.getInt("number")<1) dpPlan2.color(1);
	double dTxtHeightPlan2 = dpPlan2.textHeightForStyle("O",sDimStyle)*1.25;

// get upper corners, left and right
	Point3d ptLR[0];
	ptLR.append(ls.ptStart());
	ptLR.append(ls.ptEnd());
	ptLR= Line (_Pt0, vx).orderPoints(ptLR);
	for (int i =0; i< ptLR.length(); i++)
	{
		PLine pl;
		pl.createRectangle(LineSeg(ptLR[i]+vx*U(1)+vy*U(10000),ptLR[i]-vx*U(1)-vy*U(10000)),vx,vy);
		PlaneProfile ppLR(pl);
		ppLR.intersectWith(ppOp);
		LineSeg lsLR = ppLR.extentInDir(vx);
		ptLR[i] = lsLR.ptMid() + vy * .5*abs(vy.dotProduct(lsLR.ptStart()-lsLR.ptEnd()));	
		if (i == 0) ptLR[i].transformBy(-vx *1.5 * dTxtHeightPlan2);	
		else ptLR[i].transformBy(vx *1.5 * dTxtHeightPlan2);	
	}
	
// create grips if not set
	for (int i =0; i< 2; i++)
	{
		if (i>ptLR.length()-1) continue;
		double dOffset = vz.dotProduct(ptLR[i]-(ptOrg))-el.dPosZOutlineFront() - 1.5 * dTxtHeightPlan;
		if (_PtG.length()<i+1)
			_PtG.append(ptLR[i]-vz*dOffset);	
	}	
	if (_PtG.length()<3)
	{
		double dOffset = vz.dotProduct(ptOrg-ptMid)+el.dPosZOutlineBack() - 1.5 * dTxtHeightPlan2;
		_PtG.append(ptMid+vz*dOffset-vx * U(350));// locate symbol grip offseted from center	
	}

// relocate grips, absolute z-movement downwards not allowed for symbol grips
	for (int i =0; i<_PtG.length(); i++)
	{
		if(ptLR.length()>i)
		{
			double dY = vy.dotProduct(ptLR[i]-_PtG[i]);
			if (dY>0)
				_PtG[i].transformBy(vy*dY);
		}
		_PtG[i].vis(i);
	}	
	
// declare symbol boundary pline
	PLine plTag(vy);
	double dTagDiameter = dTxtHeightPlan2 *1.5;
	if (bObjectErased && _Map.hasPLine("objectErasedPLine"))
		plTag = _Map.getPLine("objectErasedPLine");	
	// display rectangle for any door but entrance doors
	else if (op.openingType() == _kDoor && nCat !=1)
		plTag.createRectangle(LineSeg(_PtG[2]- (vx+vz)*dTagDiameter/2,_PtG[2]+ (vx+vz)*dTagDiameter/2),vx,vz);
	// display octagon for all entrance doors
	else if ((op.openingType() == _kDoor || bChildHasDoor)&& nCat ==1)
	{
		plTag.addVertex(_PtG[2]- (vx-vz)*dTagDiameter/2);
		plTag.addVertex(_PtG[2]+ (vx+vz)*dTagDiameter/2);		
		plTag.addVertex(_PtG[2]- (vz)*dTagDiameter/2);	
		plTag.close();
		plTag.transformBy(-vz*.1*dTagDiameter);
		// octagon
			//plTag.createRectangle(LineSeg(_PtG[2]- (vx+vz)*dTagDiameter/2,_PtG[2]+ (vx+vz)*dTagDiameter/2),vx,vz);
			//PlaneProfile pp(plTag);
			//CoordSys csRot;
			//csRot.setToRotation(45,vy,_PtG[2]);
			//PlaneProfile pp1=pp;
			//pp1.transformBy(csRot);
			//pp.intersectWith(pp1);
			//PLine pl[]=pp.allRings();
			//if (pl.length()>0)
				//plTag=pl[0];
	}
	else
		plTag.createCircle(_PtG[2], vy, dTagDiameter/2);
	_Map.setPLine("objectErasedPLine",plTag);	

// collector of symbol definitions and text
	Map mapSymAndTxt;
	
// draw content	
	dpPlan2.draw(plTag);
	dpPlan2.draw(_Map.getInt("number"),_PtG[2],vx,vy,0,0,_kDevice);		
	if (!op.bIsValid())
	{
		dpPlan2.draw( _Map.getString("objectErasedMessage"),_PtG[2],vx,vy,0,4,_kDevice);		
		return;
	}	

	
	
// define drive symbol
	PLine plDrive(vy),plDriveCross(vy);
	double dDriveDiam = dTxtHeightPlan *.5;
	plDrive.createCircle(_Pt0, vy, dDriveDiam );
	plDriveCross.addVertex(_Pt0-vx * dDriveDiam );
	plDriveCross.addVertex(_Pt0+vx * dDriveDiam );		
	plDriveCross.addVertex(_Pt0);	
	plDriveCross.addVertex(_Pt0+vz * dDriveDiam );	
	plDriveCross.addVertex(_Pt0-vz * dDriveDiam );	
	CoordSys csRot;
	csRot.setToRotation(45, vy,_Pt0);
	plDriveCross.transformBy(csRot);
	
// define drive text
	if (nCat == 0)
	{
		String sDriveTxt = mapFrame.getString("Verschattung");
		String sArDriveLong[] = {"Jalousie Elektro","Rolladen Elektro","Klappladen Innenöffner","Jalousie Kurbel","Rolladen Kurbel","Klappladen"};	
			
		String sAnschlussLage =mapFrame.getString("Anschluss-Lage");		
		String sArAlign[] = {"Links","Links doppelt", "links einfach - rechts doppelt","Rechts doppelt","Rechts", "rechts einfach - links doppelt", "Beide", "Beide doppelt"};
		
		CoordSys csDrive;
		for (int i =0; i< 2; i++)
		{
			int nAlign = sArAlign.find(sAnschlussLage);
			String sExtraNote; // the display of these texts is desired to be swaped from viewing side
			if (((nAlign==0 || nAlign==1 || nAlign==2 || nAlign==5) && i==0) || 
				((nAlign==2 || nAlign==3 || nAlign==4 || nAlign==5) && i==1) || nAlign==6 || nAlign==7)
			{
				// store elementview in global collector
				Map mapPline;
				mapPline.setInt("color", nColor);
				mapPline.setString("lineType", T("|Continuos|"));
								
				csDrive.setToTranslation( _PtG[i]-_Pt0);
				PLine pl;
				String sDriveTxtShort = sDriveTxt.left(1);
				Point3d ptDriveTxtShort = _PtG[i]+vx * 1.2*dDriveDiam;
				if (sDriveTxt.find("Elektro",0)>-1)
					sDriveTxtShort=sDriveTxtShort+"E";
				else if (sDriveTxt.find("Kurbel",0)>-1)			
					sDriveTxtShort=sDriveTxtShort+"K";				
				else if (sDriveTxt.find("Innenöffner",0)>-1)			
					sDriveTxtShort=sDriveTxtShort+"I";	
				else if (sDriveTxt=="keine")			
					sDriveTxtShort="";	
				//planview
				pl = plDrive;
				pl.transformBy(csDrive);
				// draw symbol only for shutters with a drive
				if (sDriveTxtShort!= "" && sDriveTxtShort !="K")
					dpPlan.draw(pl);
			
				pl = plDriveCross;
				pl.transformBy(csDrive);
				// draw symbol only for shutters with a drive
				if (sDriveTxtShort!= "" && sDriveTxtShort !="K")
					dpPlan.draw(pl);	
				dpPlan.draw(sDriveTxtShort,ptDriveTxtShort ,vx,vz,1,0,_kDevice);		
			
				ptDriveTxtShort = _PtG[i]+vy * 1.2*dDriveDiam;			
				//planview klappladen
				if (sDriveTxt.find("Klappladen",0)>-1 || sDriveTxt.find("Schiebeladen",0)>-1)
				{	
					Vector3d  vxKl;
					double dKWidthLeft,dKWidthRight, dKWidth;
					int bDouble;
					if (nAlign!=4)// any left
					{
						dKWidthLeft=op.width();
						if (i==0) sExtraNote = "RE";
					}
					if (nAlign!=0)// any right
					{
						dKWidthRight=op.width();
						if (i==1) sExtraNote = "LE";
					}
					if (nAlign==1 || nAlign==5 || nAlign==7)// any left double	
					{
						dKWidthLeft*=.5;
						if (i==0) sExtraNote = "RD";
					}
					if (nAlign==2 || nAlign==3 || nAlign==7)// any right double	
					{
						dKWidthRight*=.5;	
						if (i==1) sExtraNote = "LD";
					}
					if (nAlign==2 || nAlign==5 || nAlign==6 || nAlign==7)// any both
					{
						dKWidthLeft*=.5;						
						dKWidthRight*=.5;
					}							
	
					// KL right side
					if (i==1) 
					{
						vxKl = vx;	
						dKWidth = dKWidthRight;
						// draw double KL
						if (nAlign==2 || nAlign==3 || nAlign==7) 
							bDouble = true;
					}
					// KL left side				
					else		
					{
						vxKl = -vx;	
						dKWidth = dKWidthLeft;
						// draw double KL
						if (nAlign==1 || nAlign==5 || nAlign==7) 
							bDouble = true;					
					}
					ptLR[i].vis(2);	
					Point3d ptKl = ptLR[i] +vz *(vz.dotProduct(ptOrg-ptMid)+el.dPosZOutlineBack()-.3*dTxtHeightPlan);	
					ptKl.transformBy(vy*(vy.dotProduct((ptOrg+vy*op.sillHeight())-ptKl)-.33*dTxtHeightPlan))	;
					ptKl .vis(i);
	
					PLine plKl(ptKl ,ptKl +vxKl*dKWidth ,ptKl +vxKl*dKWidth - vz * .33*dTxtHeightPlan , ptKl- vz * .33*dTxtHeightPlan );	
					plKl.close();
					plKl.transformBy(-vxKl*1.5 * dTxtHeightPlan2);
					dpPlan.draw(PlaneProfile(plKl),_kDrawFilled);	
					
					// store mirrored in global collector
					CoordSys csKl;
					csKl.setToMirroring(Line(ptKl,vz));
					CoordSys csPlan2Element;
					csPlan2Element.setToAlignCoordSys(ptKl , vx,vz,vy,ptKl ,vx,vy,vz);
					csKl.transformBy(csPlan2Element);
					PLine pl = plKl;
					pl.transformBy(csKl);
					mapPline.setPLine("pl", pl);	
					mapPline.setInt("drawFilled", true);
					mapPline.setString("txt",sDriveTxtShort);		
					mapSymAndTxt.setMap("pl"+mapSymAndTxt.length(),mapPline);
					
					// double KL
					if (bDouble)	
					{
						plKl.transformBy(-vz*.5*dTxtHeightPlan);
						dpPlan.draw(PlaneProfile(plKl),_kDrawFilled);	
						
						plKl.transformBy(csKl);
						mapPline.setPLine("pl", plKl);		
						mapPline.setInt("drawFilled", true);
								
						mapSymAndTxt.setMap("pl"+mapSymAndTxt.length(),mapPline);
					}					
				}// end planview klappladen
			
				// element view
				//if (sDriveTxt.find("Innenöffner",0)>-1)			
				//	sDriveTxtShort="LI";	
				csDrive.setToAlignCoordSys(_Pt0, vx,-vz,vy,_PtG[i], vx,vy,vz);
				pl = plDrive;	
				pl.transformBy(csDrive);
				// draw symbol only for shutters with a drive
				if (sDriveTxtShort!= "" && (sDriveTxtShort !="K" || sDriveTxtShort !="S"))
				{
					dpElement.draw(pl);				
					mapPline.setPLine("pl", pl);		
					mapPline.setInt("drawFilled", false);
				}			
				mapSymAndTxt.setMap("pl"+mapSymAndTxt.length(),mapPline);
		
				pl = plDriveCross;	
				pl.transformBy(csDrive);
				// draw symbol only for shutters with a drive
				if (sDriveTxtShort!= "" && (sDriveTxtShort !="K" || sDriveTxtShort !="S"))
				{
					dpElement.draw(pl);				
					mapPline.setPLine("pl", pl);
						
					mapPline.setInt("drawFilled", false);
				}	
										
				mapSymAndTxt.setMap("pl"+mapSymAndTxt.length(),mapPline);
				dpElement.draw(sDriveTxtShort,ptDriveTxtShort ,vx,vy,0,1,_kDevice);	
		
				Map mapTxt;
				mapTxt.setPoint3d("ptTxt",ptDriveTxtShort);
				mapTxt.setString("txt",sDriveTxtShort);	
				mapSymAndTxt.setMap("txt"+mapSymAndTxt.length(),mapTxt);	

			// strange inverted short text to display for klapp and schiebe
				if (sDriveTxt.find("Klappladen",0)>-1 || sDriveTxt.find("Schiebeladen",0)>-1)
				{
					mapTxt.setPoint3d("ptTxt",ptDriveTxtShort - vy * op.height());
					mapTxt.setString("txt",sExtraNote);	
					mapSymAndTxt.setMap("txt"+mapSymAndTxt.length(),mapTxt);	
				}
				
			}
		}	
	}// end category window

// element view opening symbol from xml	

	
// COPY 2 START___________________________SYMBOL DEFINITION___________________________________________

	// loop all child openings
	for (int c=0;c<opChilds.length();c++)
	{
		// try window
		Map mapOpChild = opChilds[c].getAttachedPropSetMap(sPropSetWindow);
		// catch as door
		if (mapOpChild.length()<1)
			mapOpChild = opChilds[c].getAttachedPropSetMap(sPropSetDoor);	
			 
		Vector3d vxChild = opChilds[c].coordSys().vecX();
	// symbol scaling and location
		Point3d ptSymOrg = opChilds[c].coordSys().ptOrg() + .5 * vxChild * opChilds[c].width()+ vy*0.5*opChilds[c].height();
		vxChild.vis(ptSymOrg,c);

		double dScaleX, dScaleY;
		dScaleX = opChilds[c].width()/U(1000);
		dScaleY = opChilds[c].height()/U(1000);	
		
	// make sure your script has the following variables
		String sCat=scriptName();
		sCat.makeUpper();			//	: defines the category of the symbol	
		String sSymbolName = mapOpChild.getString("Anschlag");	//	: defines the symbol name
		// String sDimStyle					: defines the dimstyle of optional text
			
	// NOTE: do not clear the content of _Map during execution	

	// UCS to display
		Vector3d vxSym, vySym, vzSym;
		vxSym = -vxChild; // modify by your local display vectors
		vySym = vy; // modify by your local display vectors
		vzSym = vxSym.crossProduct(vySym); // modify by your local display vectors
	
	// get symbol from map
		Map  mapCategory,mapSymbol, mapPlines, mapTxt;
		// get the category
		if (_Map.hasMap(sCat))		mapCategory = _Map.getMap(sCat);
		else							mapCategory = _Map.getMap(T("|Undefined|"));		
		mapSymbol = mapCategory.getMap(sSymbolName);
	
		CoordSys csSym;
		csSym.setToAlignCoordSys(mapSymbol.getPoint3d("ptOrg"),mapSymbol.getVector3d("vx"),mapSymbol.getVector3d("vy"),mapSymbol.getVector3d("vz"),
			ptSymOrg, vxSym*dScaleX, vySym*dScaleY, vzSym);//*dScaleSymbol, vySym*dScaleSymbol, vzSym*dScaleSymbol);

	// the opening shape pp
		PlaneProfile ppShape(op.plShape());
	
	// get PLines, hatch and text to draw
		for (int i = 0; i < mapSymbol.length(); i++)
		{
			double dHatchAngle = mapSymbol.getDouble("hatchAngle");
			double dHatchScale= mapSymbol.getDouble("hatchScale");;			
			if (dHatchScale<=0)dHatchScale = 1;
			
			if (mapSymbol.hasMap("PLine"+i))
			{
				mapPlines = mapSymbol.getMap("PLine"+i);
				{
					for (int p = 0; p < mapPlines.length(); p++)
					{
						PLine pl(vzSym);
						pl = mapPlines.getPLine("pl"+p);
						pl.transformBy(csSym);	
						String sHatch = mapPlines.getString("Hatch");
						int nSymColor = mapPlines.getInt("Color");	
						dpElement2.color(nSymColor);
						
						// trim symbol to shape
						PLine plConverted = pl;
						plConverted.convertToLineApprox(op.width()/20);
						Point3d pt[] = plConverted.vertexPoints(false);
						PLine plTrimmed[0];
						for (int x = 0; x < pt.length()-1; x++)
						{
							// both points are valid
							if (ppShape.pointInProfile(pt[x])!=_kPointOutsideProfile &&
								ppShape.pointInProfile(pt[x+1])!=_kPointOutsideProfile)
								plTrimmed.append(PLine(pt[x], pt[x+1]));
							// trim the segment
							else
							{
								PLine plToTrim(pt[x], pt[x+1]);
								Vector3d vxP = pt[x+1]-pt[x];
								vxP.normalize();
								
								Point3d ptX[] = op.plShape().intersectPoints(Plane(pt[x], vxP.crossProduct(vz)));
								if (ptX.length()>1)
									plTrimmed.append(PLine(ptX[0], ptX[1]));
							}		
							
						}

						if (_HatchPatterns.find(sHatch)>-1)
						{
							Hatch hatch (sHatch,dHatchScale);
							hatch.setAngle(dHatchAngle);							
							dpElement2.draw(PlaneProfile(pl),hatch);
						}	
						
						// store in global collector and draw pline
						Map mapPline;
						for (int x = 0; x < plTrimmed.length(); x++)
						{
							mapPline.setPLine("pl", plTrimmed[x]);
							mapPline.setInt("color", nSymColor);
							mapPline.setString("linetype", sLineType);
							mapSymAndTxt.setMap("pl"+mapSymAndTxt.length(),mapPline);
				
							dpElement2.draw(plTrimmed[x]);	
						}
					}
				}	
			}
			if (mapSymbol.hasMap("Text"))
			{
				dpElement2.color(nColor);
				mapTxt = mapSymbol.getMap("Text");
				{
					for (int p = 0; p < mapTxt.length(); p++)
					{
						Point3d ptTxt = mapTxt.getPoint3d("ptOrg");
						ptTxt.transformBy(csSym);
						dpElement2.draw(mapTxt.getString("Text"),ptTxt,vxSym, vySym, 0,0);
						;			
					}
				}	
			}
		}
	}// next c
// COPY 2 END___________________________SYMBOL DEFINITION___________________________________________	

// compare key
	setCompareKey(String(_ThisInst));
	
		
// publish the aligned symbols for other tsl's
	_Map.setMap("SymAndTxt",mapSymAndTxt);
	




	

	












#End
#BeginThumbnail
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
K`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/_V0``
`












#End
