#Version 8
#BeginDescription
/// Version 2.0    th@hsbCAD.de   14.05.2010
/// Sonderdarstellung Schiebeladen/Klappladen Text (von auﬂen) aktiviert
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates graphical window and door schedule table
/// </summary>

/// <insert>
/// To insert this tsl select an insertion point and all openings you want to display
/// </insert>

/// <property name="Reload entries from file">
/// this popeerty updates the list from which the user can select  an entry
///</ property >

/// <remark>
/// Requires the usage of the tsl 'BF-÷FFNUNGSSTEMPEL', a custom block to display the frame 
/// and some specific style settings. See details in tutorial.
/// </remark>

/// <remark>
/// Baufritz design copyright applies
/// </remark>

/// History
/// Version 2.0    th@hsbCAD.de   14.05.2010
/// Sonderdarstellung Schiebeladen/Klappladen Text (von auﬂen) aktiviert
/// Version 1.9    th@hsbCAD.de   12.05.2010
/// Sonderdarstellung Schiebeladen/Klappladen(von auﬂen) deaktiviert
/// Version 1.8    th@hsbCAD.de   11.05.2010
/// Sonderdarstellung Schiebeladen (von auﬂen) korrigiert
/// Version 1.7    th@hsbCAD.de   19.04.2010
/// Sonderdarstellung Klappladen (von auﬂen) korrigiert
/// Version 1.6   08.03.2010   th@hsbCAD.de
///    - Symboltexte oberhalb Symbol
/// Version 1.5   08.03.2010   th@hsbCAD.de
///    - Klapp- und Schiebel‰den werden von auﬂen betrachtet
/// Version 1.4   10.08.2008   th@hsbCAD.de
///    - Seitendarstellung mit neuen Eigenschaften
///    - Eigenschaft 'Kopfzeile' gestattet Eingabe einer zus‰tzlichen Beschriftung
///    - Eigenschaft 'ƒnderung durch Benutzer' zeigt den Namen des ‰ndernden Benutzers und aktualisiert das ƒnderungsdatum
///    - durch das Kontextmen¸ 'ƒnderungsdatum aktualisieren' kann das ƒnderungsdatum jederzeit auf das aktuelle Datum aktualisiert werden
/// Version 1.3   30.07.2008   th@hsbCAD.de
///    - Darstellung Zeichungsrahmen deaktiviert
/// Version 1.2   29.07.2008   th@hsbCAD.de
///    - Abmessungen werden f¸r das Seitenlayout korrekt ¸bergeben
///    - Darstellung fl‰chenb¸ndiger T¸ren und Tore erg‰nzt (abh‰ngig von Rahmenbreite)
///    - erweiterter Eigenschaftssatz 'T¸ren' erfoderlich (Rahmenbreite) 
///    - Vorsortierung nach Positionsnummer erg‰nzt
///    - neues Einf¸geverhalten: wird der Befehl mit einem Katalogeintrag aufgerufen, so wird kein Dialog angezeigt
/// Version 1.1   28.07.2008   th@hsbCAD.de
///    - vom Standard abweichender Blockname wird korrekt verwendet
/// Version 1.0   25.07.2008   th@hsbCAD.de
///    - erzeugt eine Fensterliste gem‰ﬂ des Darstellungssatzes 'Ansicht 1-50'


// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};

	PropDouble dScale(0, 1, T("|Scale Factor|"));
	//PropString sXX(0, "hsbCAD", T("String"));	
	PropInt nColor(0, 254, T("|Color|"));
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));	
	
	String sArCategory[] = {"Fenster", "Auﬂent¸ren","Innent¸ren", "Tore"};
	String sArCategoryKey[] = {"FE", "AT","IT", "TOR"};
	
	// the names of the property sets, need to be valid
	String sPropSetFrameWindow = "Fenstercontainer";
	String sPropSetWindow = "Fenster";
	String sPropSetDoor = "T¸ren";
	String sPropSetFrameDoor = "T¸rcontainer";
	
	int nDebugNr = 0;
			
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		PrEntity ssE("|select windows, doors and assemblies or press <Enter> to select all|", OpeningSF());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();
		
		// get all
		if (ents.length() < 1)
		{
			Group grAll[0];
			grAll = Group().allElementGroups();
			for (int i=0; i< grAll.length();i++)
			{
				Element elGr = grAll[i].elementLinked();
				if (elGr.bIsValid())
				{
					Opening opGr[] = elGr.opening();
					for (int o=0; o< opGr.length();o++)
						ents.append(opGr[o]);
				}
				//ents.append(grAll[i].collectEntities(false, OpeningSF(), _kModelSpace));	
			}
		}
				
		// order openings by keyword of the ACA field description
		for (int i=0; i< ents.length();i++)
			for (int j=0; j< ents.length()-1;j++)
			{	
				String sDesc1, sDesc2;
				sDesc1 = ((Opening)ents[j]).description();
				sDesc2 = ((Opening)ents[j+1]).description();
				if (sDesc1>sDesc2)
					ents.swap(j,j+1);
			}	

		// order openings by posnum
		for (int i=0; i< ents.length();i++)
			for (int j=0; j< ents.length()-1;j++)
			{	
				Opening op1, op2;
				op1 = (Opening)ents[j];
				op2 = (Opening)ents[j+1];
				String sSet;
				if (op1.description()=="FE")	sSet=sPropSetFrameWindow;
				else	sSet=sPropSetFrameDoor;			
				if (op1.description()==op2.description())
				{
					int nPos1, nPos2;
					nPos1 = op1.getAttachedPropSetMap(sSet).getString("Nummer").atoi();
					nPos2 = op2.getAttachedPropSetMap(sSet).getString("Nummer").atoi();
					if (nPos1>nPos2)
						ents.swap(j,j+1);
				}
			}
						
		setOPMKey(T("|Page|"));	
		PropDouble dSizeX(1, U(10500), T("|X-Size|"));
		PropDouble dSizeY(2, U(14500), T("|Y-Size|"));	
		PropString sBlock(1, "PlankopfFensterliste", T("|Block Name|"));	
		PropDouble dOffsetX(3, U(10), T("|X-Offset|"));
		PropDouble dOffsetY(4, U(10), T("|Y-Offset|"));
		
		
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);

		_Pt0 = getPoint();			
			
		// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[0];
		Entity entAr[1];
		Point3d ptAr[1];
		int nArProps[1];
		double dArProps[0];
		String sArProps[0];
		nArProps[0] = nColor;
		dArProps.append(dScale);
		sArProps.append(sDimStyle);
		
		Map mapTsl;

		Point3d ptRef = _Pt0 + _XW * dOffsetX - _YW * dOffsetY;	
		Point3d ptPageRef = _Pt0;			
		double dMaxRowHeight;
		
		// pages
		int nPageNr = 1;
		_Map.setInt("page",nPageNr );
		TslInst tslPages[0];
		String sCategory;
		
	// loop all openings
		int bNewPage=true, bNewCategory; 
		for (int i=0; i< ents.length();i++)
		{	
			Opening op =(Opening)ents[i];
			String sCategoryKey= op.description();// the category of this opening
			
			// convert category abreviation into full text
			if(sArCategoryKey.find(sCategoryKey)>-1)
				sCategory = sArCategory[sArCategoryKey.find(sCategoryKey)];	
			else
				sCategory = sCategoryKey;
			
			// debug message, type 1
			if (nDebugNr == 1)	
			{
				reportNotice("\nEntity i: " +i+ " Category: " +sCategory );
				reportNotice("\n   Type: " +ents[i].typeDxfName());				
				reportNotice("\n   new Page: " +bNewPage);	
			}
				
			// get the coordSys of the linked element
			Element el = op.element();
			if (!el.bIsValid())
				continue;
			Vector3d vx,vy,vz;
			vx = el.vecX();
			vy = el.vecY();
			vz = el.vecZ();

			// the midpoint of the opening
			PlaneProfile ppOp(op.plShape());
			LineSeg ls = ppOp.extentInDir(vx);
			Point3d ptMid = ls.ptMid();
			
			// page feed different opening category
			if (i!=0 && op.description()!=((Opening)ents[i-1]).description())
			{
				bNewCategory=true;
			// convert previous category abreviation into full text
				String sPreviousCat = ((Opening)ents[i-1]).description();
				if(sArCategoryKey.find(sPreviousCat)>-1)
					sPreviousCat= sArCategory[sArCategoryKey.find(sPreviousCat)];	
				
			// number all pages of the same category
				for (int i = 0; i < tslPages.length();i++)
				{
					Map map = tslPages[i].map();
					map.setString("category", sPreviousCat);	
					Map mapPages;
					for (int j = 0; j< tslPages.length();j++)
						mapPages.setEntity("page"+j,tslPages[j]);
					map.setMap("pages", mapPages);
					tslPages[i].setMap(map);
				}				
				tslPages.setLength(0);
				nPageNr=1;	
			}	
			
		// create new block page
			if (bNewPage || bNewCategory)
			{
				// new ref point for page
				if (i!=0)// do not perform for first page
				{
					ptPageRef.transformBy(_XW*(dSizeX+dOffsetX));
					ptRef = ptPageRef + _XW * dOffsetX - _YW * dOffsetY;				
				}

				// debug message, type 1
				if (nDebugNr == 1)	
				{
					reportNotice("\n   create new page with Category: " +sCategory );
				}			
				TslInst tslPage;
				Entity entArPage[0];
				ptAr[0] = ptPageRef;
				Map mapTslPage;
				mapTslPage.setInt("frame",true);
				mapTslPage.setInt("page",nPageNr);
				mapTslPage.setString("category", sCategory);	
				
				// append page props
				sArProps.setLength(2);
				sArProps[1] = sBlock;
				
				dArProps.setLength(5);
				dArProps[1] = dSizeX;
				dArProps[2] = dSizeY;
				dArProps[3] = dOffsetX;
				dArProps[4] = dOffsetY;
																						
				tslPage.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTslPage); // create new instance
				if (tslPage.bIsValid())
					tslPages.append(tslPage);	
				
				bNewCategory=false;
				bNewPage = false;				
			}
			
			// set attached entity and refpoint
			entAr[0] = op;
			ptAr[0] = ptRef;
		
			// set length of shopdraw mode properties
			sArProps.setLength(1);
			dArProps.setLength(0);
			// create tsl
			tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
			
			if (tslNew.bIsValid())
			{	
				double dW,dH, dTxtH;	
				dW= tslNew.map().getDouble("maxWidth")	;
				dH = tslNew.map().getDouble("maxHeight")	;	
				dTxtH = tslNew.map().getDouble("textHeight")	;
				Point3d ptOrg = tslNew.ptOrg();
				
				// check if last tsl is within frame or needs to be relocated
				double dCheckX, dCheckY;
				dCheckX = _XW.dotProduct(ptOrg -ptPageRef ) + dW;
				
				// line feed
				if (dCheckX>dSizeX-2*dOffsetX)
				{
					double dXMove = (_XW.dotProduct(tslNew.ptOrg()-ptPageRef) - dOffsetX);
					ptRef.transformBy(-_XW*dXMove - _YW * (dMaxRowHeight+3+dTxtH));
					dCheckY = _YW.dotProduct(ptPageRef -ptRef) + dH;
					
					// page feed
					if (dCheckY>dSizeY-2*dOffsetY)
					{
						nPageNr++;
						ptPageRef.transformBy(_XW*(dSizeX+dOffsetX));
						ptRef = ptPageRef + _XW * dOffsetX - _YW * dOffsetY;;
						// create new block page
						TslInst tslPage;
						Entity entArPage[0];
						ptAr[0] = ptPageRef;
						Map mapTslPage;
						mapTslPage.setInt("frame",true);
						mapTslPage.setInt("page",nPageNr);
						mapTslPage.setString("category",sCategory );
						
						sArProps.setLength(2);
						sArProps[1] = sBlock;
						
						// append page props
						sArProps.setLength(2);
						sArProps[1] = sBlock;
						
						dArProps.setLength(5);
						dArProps[1] = dSizeX;
						dArProps[2] = dSizeY;
						dArProps[3] = dOffsetX;
						dArProps[4] = dOffsetY;
				
						tslPage.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
							nArProps, dArProps, sArProps,_kModelSpace, mapTslPage); // create new instance
						if (tslPage.bIsValid())
							tslPages.append(tslPage);
					}
					tslNew.transformBy(ptRef -tslNew.ptOrg());	
					
					// row height of the transformed tsl
					dMaxRowHeight=dH;			
				}							
				if (dMaxRowHeight<dH)	dMaxRowHeight=dH;
				ptRef.transformBy(_XW * (dW+3*dTxtH));			
			}	
		}// next i: opening entity

		// set the total page numbers of the last set of pages
		for (int i = 0; i < tslPages.length();i++)
		{
			Map map = tslPages[i].map();
			map.setString("category", sCategory);
			Map mapPages;
			for (int j = 0; j< tslPages.length();j++)
				mapPages.setEntity("page"+j,tslPages[j]);
			map.setMap("pages", mapPages);	
			//reportNotice("\npages : " +mapPages.length() + " set");	
			tslPages[i].setMap(map);
		}

		//_Map.setInt("frame",true);
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________

// frame
	if (_Map.getInt("frame"))
	{
		setOPMKey(T("|Page|"));		
		PropString sUserModify(3, "", T("|User Name Modification|"));
		PropString sHeader(2, "", T("|Header Text|"));
		PropDouble dHeaderTextHeight(5, U(140), T("|Header Text Height|"));
		PropDouble dSizeX(1, U(210), T("|X-Size|"));
		PropDouble dSizeY(2, U(297), T("|Y-Size|"));		
		PropDouble dOffsetX(3, U(10), T("|X-Offset|"));
		PropDouble dOffsetY(4, U(10), T("|Y-Offset|"));
		PropString sBlock(1, "PlankopfFensterliste", T("|Block Name|"));
		PropInt nPageNr(1, 1, T("|Page Number|"));


	// add triggers
		String sTrigger[] = {T("|Set Modification Date|")};
		for (int i = 0; i < sTrigger.length(); i++)
			addRecalcTrigger(_kContext, sTrigger[i]);	
	
	// trigger0: Set Modification Date upon request or if the user name has changed
		if ((_bOnRecalc && _kExecuteKey==sTrigger[0]) || _kNameLastChangedProp ==  T("|User Name Modification|")) 
		{
			String s;
			s.formatTime("%d.%m.%Y");
			_Map.setString("modificationDate",s);
		}
		
		//_Map.removeAt("modificationDate",true);
		
				
		PLine pl(_ZW);
		pl.createRectangle(LineSeg(_Pt0,_Pt0+_XW*dSizeX-_YW*dSizeY),_XW,_YW);
		Display dp(nColor);
		dp.dimStyle(sDimStyle);
		
		//dp.draw(pl);
		if (sBlock != "")
		{
			Block block(sBlock);
			dp.draw(block, _Pt0);
		}
		String sCategory,  sPage, sPages;
		sCategory = _Map.getString("category");
		if (sCategory.length() > 0)
			sCategory = sCategory+" :";
		
		// make the page number editable
		if (_bOnDbCreated)
			nPageNr.set(_Map.getInt("page"));
		sPage = nPageNr;
	
	// draw modified date / user
		double dTxtH = dp.textHeightForStyle("O",sDimStyle) * dScale;	
		dp.textHeight(dTxtH);
		if (_Map.hasString("modificationDate"))
		{
			Point3d ptLeft = _Pt0+_XW * U(510)*dScale-_YW*U(318)*dScale;
			ptLeft .vis(4);
			dp.draw(_Map.getString("modificationDate"), ptLeft , _XW,_YW,1,1);			
		}	
		if (sUserModify!="")
		{
			Point3d ptLeft = _Pt0+_XW * U(1435)*dScale-_YW*U(318)*dScale;
			ptLeft .vis(4);
			dp.draw(sUserModify, ptLeft , _XW,_YW,1,1);			
		}			
	// collect the total page number from the pages appendeed to the map
		int nTotalPages;
		Map mapPages = _Map.getMap("pages");
		Entity entAllPages[0];
		for (int i=0;i<mapPages.length();i++)
			if (mapPages.getEntity("page"+i).bIsValid())
				nTotalPages++;
		sPages = nTotalPages;
		
		
		Point3d ptRight = _Pt0+_XW*(dSizeX-dTxtH )-_YW*.5*dTxtH;
		ptRight.vis(4);
		dp.draw(sCategory + T("|Page|") + " " + sPage + "/" + sPages, ptRight , _XW,_YW,-1.0,-1);
		
	// draw potential header
		if (sHeader!="")
		{
			Point3d ptMid = _Pt0+_XW*.5*(dSizeX-dTxtH )-_YW*.5*dTxtH;
			ptMid .vis(4);
			dp.textHeight(dHeaderTextHeight);
			dp.draw(sHeader, ptMid , _XW,_YW,0,-1);			
			
		}
		
		
		
		return;	
		
	}



















// get the opening from entity and set dependency
	OpeningSF op;
	for (int i=0;i<_Entity.length();i++)
	{
		if (_Entity[i].bIsKindOf(OpeningSF ()))
		{
			Entity ent;
			ent = _Entity[i];
			setDependencyOnEntity(_Entity[i]);
			op = (OpeningSF )ent;
			break;	
		}	
		
	}
	if (!op.bIsValid())
	{
		eraseInstance();
		return;	
	}	

		
// get the coordSys of the linked element
	Element el = op.element();
	Vector3d vx,vy,vz;
	vx = el.vecX();
	vy = el.vecY();
	vz = el.vecZ();
	Point3d ptOrg = el.ptOrg();
	
// the midpoint of the opening
	PlaneProfile ppOp(op.plShape());
	LineSeg ls = ppOp.extentInDir(vx);
	Point3d ptMid = ls.ptMid();

// get the property set to be used
	String sSetFrame, sSetFilling;
	if((op.openingType() == _kDoor || op.openingType() == _kAssembly) && op.description() != "FE")
	{
		sSetFrame = sPropSetFrameDoor;
		sSetFilling = sPropSetDoor;
	}
	else if(op.openingType() == _kWindow || op.openingType() == _kAssembly)
	{
		sSetFrame = sPropSetFrameWindow;
		sSetFilling = sPropSetWindow;
	}	
	
// get/set extended opening data
	Map mapFrame, mapChild;
	mapFrame = op.getAttachedPropSetMap(sSetFrame );	
					
// query children openings on assemblies, childrens must be appended to element group !!
	Opening opChilds[0];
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
			ptMidChild .vis(i);
			if (ppOp.pointInProfile(ptMidChild) != _kPointOutsideProfile && opChild != op)
			{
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

	}
	else
		opChilds.append(op);

// collect glass type from childs
	String sArGlassType[0];
	for (int i =0; i< opChilds.length(); i++)
	{
		String sSet;
		if((opChilds[i].openingType() == _kDoor || opChilds[i].openingType() == _kAssembly) && op.description() != "FE")
			sSet = sPropSetDoor;	
		else
			sSet = sPropSetWindow;
	
		mapChild = opChilds[i].getAttachedPropSetMap(sSet);
		String s = mapChild.getString("Verglasung");
		if (sArGlassType.find(s)<0)
			sArGlassType.append(s);
	}
	
// concatenate glass types if multiple
	String sGlassType;
	for (int i =0; i< sArGlassType.length(); i++)
	{
		if (i==0)
			sGlassType = sArGlassType[i];
		else
			sGlassType = sGlassType + ", " + sArGlassType[i];	
	}	


// get the associated object tsl
	TslInst tslAttached[0], tslTag;
	tslAttached= op.tslInstAttached();
	for (int i =0; i< tslAttached.length(); i++)
	{
		String s = tslAttached[i].scriptName();
		s.makeUpper();
		if (s=="BF-÷FFNUNGSSTEMPEL")
			{
				tslTag = 	tslAttached[i];
				int n = _Entity.find(tslTag);
				if (n<0)
				{
					_Entity.append(tslTag);
					n = _Entity.length()-1;
				}
				setDependencyOnEntity(_Entity[n]);
				break;
			}
	}
	
	
// query opening data
	String sDataHeader[0],sData[0];
	String s,s2;

	// pos num
	sDataHeader.append(T("|Pos|"));
	sData.append(mapFrame.getString("Nummer"));

	// width x height
	s.formatUnit(op.width(), sDimStyle);
	s2.formatUnit(op.height(), sDimStyle);
	sDataHeader.append(T("|B x H|"));
	sData.append(s + " x " + s2);
	
	// glass
	if (sGlassType != "")
	{
		sDataHeader.append("Verglasung");
		sData.append(sGlassType);	
	}
	
	// shading and blinds
	int bViewFromOutSide;
	if (mapFrame.getString("Verschattung") != "")
	{
		sDataHeader.append("Verschattung");
		String s = mapFrame.getString("Verschattung");
		sData.append(s);
		s.makeUpper();
		if (s.find("KLAPPLADEN",0)>-1 || s.find("SCHIEBELADEN",0)>-1)
			bViewFromOutSide=true;
	}	

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	double dTxtH = dp.textHeightForStyle("O",sDimStyle) * dScale;	
	dp.textHeight(dTxtH );
	
// the bodies to be shown
	Body bd[0], bdAll;
	bdAll = op.realBody(vz, "Ansicht 1-50");
	bd.append(bdAll);	
	
// collect child bodies
	PlaneProfile ppWindowFrames;
	PLine plWindowSymbols[0];
	for (int i =0; i< opChilds.length(); i++)
	{
		String sSet;
		if((opChilds[i].openingType() == _kDoor || opChilds[i].openingType() == _kAssembly) && op.description() != "FE")
			sSet = sPropSetDoor;	
		else
			sSet = sPropSetWindow;	
		Map mapOpChild = opChilds[i].getAttachedPropSetMap(sSet) ;
		
		Body bdChild(opChilds[i].realBody(vz, "Ansicht 1-50"));
		bdAll.addPart(bdChild);
		bd.append(Body(bdChild));		

		// collet frame width to display
		PlaneProfile ppChild = bdChild.shadowProfile(Plane(_Pt0,vz));

		// get biggest ring
		PLine pl[]=ppChild.allRings();
		int bIsOp[]=ppChild.ringIsOpening();
		double dMax;
		PLine plChild;
		for (int r = 0; r<pl.length();r++)
			if(pl[r].area()>dMax && !bIsOp[r])
			{
				plChild = pl[r];
				dMax = pl[r].area();	
			}		

		ppChild = PlaneProfile(plChild);
		ppChild.shrink(mapOpChild.getDouble("Rahmenbreite"));

		// stretch vertical if of type door
		if (opChilds[i].openingType() == _kDoor)
		{
			// get the grip points of the profile
			Point3d pnts[0];
			pnts = ppChild.getGripEdgeMidPoints(); // get all the mid edge grip points
			// determine which point is closest to bottom of opening
			Point3d ptMidBottom = ptMid - vy*(vy.dotProduct(ptMid-ptOrg)-op.sillHeight());
			int nInd = -1;
			double dDistMin = 0;
			for (int p=0; p<pnts.length(); p++)
			{
				double dDist = Vector3d(ptMidBottom -pnts[p]).length();
				if (p==0 || dDist<dDistMin)
				{
					dDistMin = dDist;
					nInd = p;
				}
			}
			// move a grip point with a vector towards _PtG[0]
			if (nInd>=0) 
				ppChild.moveGripEdgeMidPointAt(nInd, ptMidBottom -pnts[nInd]);
		}

		if (ppWindowFrames.area() < U(1)*U(1))
			ppWindowFrames = ppChild;
		else
			ppWindowFrames.unionWith(ppChild);
	}
	
// if it is an assembly and does not have any childs, the basic shape will be drawn
	if (op.openingType() == _kAssembly && opChilds.length()<1)
	{
		ppWindowFrames = PlaneProfile(op.plShape());	
		ppWindowFrames.transformBy(vx * .5*op.width() - vy*.5*op.height());
	}
	
// get boundary		
	PlaneProfile ppBd = bdAll.shadowProfile(Plane(ptMid,vz));
	LineSeg lsBd = ppBd.extentInDir(vx);
	double dH = abs(vy.dotProduct(lsBd.ptStart()-lsBd.ptEnd()))*dScale;
	double dW = abs(vx.dotProduct(lsBd.ptStart()-lsBd.ptEnd()))*dScale;
	
// the transformation to World
	CoordSys csToWcs;
	Point3d ptRef = _Pt0;	
	// transform such that the ref point is the upper left corner
	ptRef.transformBy(_XW*(.5*dW+3*dTxtH)-_YW*(.5*dH+dTxtH));	

	// align and scale
	csToWcs.setToAlignCoordSys(ptMid,vx,vy,vz,ptRef,_XW*dScale,_YW*dScale,_ZW*dScale);
	CoordSys csToWcsOutside = csToWcs;
	if (bViewFromOutSide)
		csToWcsOutside.setToAlignCoordSys(ptMid,vx,vy,vz,ptRef,-_XW*dScale,_YW*dScale,_ZW*dScale);		
	
	// project
	CoordSys csToProj; csToProj.setToProjection(Plane(_Pt0,_ZW),_ZW);
	csToWcs.transformBy(csToProj); // combine transformations
		
// transform to upper left corner of table
	ptRef.transformBy(-_XW*(.5*dW)-_YW*(.5*dH+3*dTxtH));		

// draw the opening	
	LineSeg lsDisp[0];
	for (int i=0;i<bd.length();i++)
	{	
		LineSeg ls[0];
		ls.append(bd[i].hideDisplay(CoordSys(ptRef,vx,vy,vz),false,false,false));
		// transform segments
		ls= csToWcs.transformLineSegs(ls);
		dp.draw(ls);
		lsDisp.append(ls);
	}

// draw windowframe ( since ACA does not provide 3d offseted window frame in sectional/model view
	ppWindowFrames.transformBy(csToWcs);
	dp.draw(ppWindowFrames);

// draw opening symbols
	// get symbols from tagged tsl
	if (tslTag.bIsValid())
	{
		Map mapSymAndTxt = 	tslTag.map().getMap("SymAndTxt");
		for (int i = 0; i<mapSymAndTxt .length();i++)
			if (mapSymAndTxt .hasMap("pl"+i))
			{
				Map mapPline = mapSymAndTxt .getMap("pl"+i);
				PLine pl = mapPline.getPLine("pl");
			
				String sDriveTxtShort = mapPline.getString("txt");
				String sExtraNote = mapPline.getString("extraNote");

			// swap display for klapp - and schiebeladen	
				//if (sDriveTxtShort.find("K",0)>-1 || sDriveTxtShort.find("S",0)>-1)
				//	pl.transformBy(csToWcsOutside);
				//else
					pl.transformBy(csToWcs);
				pl.setNormal(_ZW);
				if (mapPline.hasString("extraNote"))
					dp.draw(sExtraNote ,pl.ptMid(), _XW,_YW, 0,1);				
				
				dp.color(mapPline.getInt("color"));
				dp.lineType(mapPline.getString("lineType"));
				if (mapPline.getInt("drawFilled"))
					dp.draw(PlaneProfile(pl),_kDrawFilled);					
				else
					dp.draw(pl);

			}
			else if (mapSymAndTxt .hasMap("txt"+i))
			{
				Map mapTxt = mapSymAndTxt .getMap("txt"+i);
				String sTxt = mapTxt.getString("txt");
				Point3d ptTxt = mapTxt.getPoint3d("ptTxt");
				ptTxt.transformBy(csToWcs);
				ptTxt.vis(3);
				dp.color(mapTxt.getInt("color"));
				dp.lineType(T("|Continuos|"));
				dp.draw(sTxt,ptTxt, _XW,_YW, 0,1);
			}
		// reset color
		dp.color(nColor);
	}	

// get max width
	double dMaxWidth,dMaxHeaderWidth;
	for (int i=0;i<sDataHeader.length();i++)	
	{
		double d = dp.textLengthForStyle(sDataHeader[i],sDimStyle)* dScale;
		if (d>dMaxHeaderWidth) dMaxHeaderWidth=d;
	}
	for (int i=0;i<sDataHeader.length();i++)	
	{	
		double d = dp.textLengthForStyle(sData[i],sDimStyle)* dScale+ dTxtH+dMaxHeaderWidth;
		if (d>dMaxWidth) dMaxWidth=d;	
	}
	
// draw all txt
	for (int i=0;i<sDataHeader.length();i++)
	{
		dp.draw(sDataHeader[i],ptRef,  _XW,_YW,1,-1);
		dp.draw(sData[i],ptRef+ _XW*(dMaxHeaderWidth+dTxtH),  _XW,_YW,1,-1);
		ptRef.transformBy(-_YW*2*dTxtH);
	}	
	
// check if opening width increases dMaxWidth
	Point3d ptSeg[0];
	for (int i=0;i<lsDisp.length();i++)		
	{
		ptSeg.append(lsDisp[i].ptStart());
		ptSeg.append(lsDisp[i].ptEnd());
	}
	ptSeg = Line(_Pt0,_XW).orderPoints(ptSeg);
	if (ptSeg.length()>0)
	{
		ptSeg[0].vis(1);
		ptSeg[ptSeg.length()-1].vis(2);		
		double d = abs(_XW.dotProduct(ptSeg[0]-ptSeg[ptSeg.length()-1]));
		if (d>dMaxWidth) dMaxWidth=d;	
	}	
	dMaxWidth += 4*dTxtH;
	
// detect max height
	double dMaxHeight = _YW.dotProduct(_Pt0-ptRef);

// store the boundaries
	_Map.setDouble("maxWidth", dMaxWidth);
	_Map.setDouble("maxHeight", dMaxHeight);			
	_Map.setDouble("txtHeight", dTxtH);				












#End
#BeginThumbnail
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
LM82G2^RJM27SY*2_(Y8TXK&5:OVO8TH^5E.L_P`SU6N<Z@H`*`"@`H`__]D`
`











#End
