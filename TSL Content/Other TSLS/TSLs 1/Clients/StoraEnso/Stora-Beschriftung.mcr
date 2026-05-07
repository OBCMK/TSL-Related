#Version 8
#BeginDescription
/// Version 1.9   th@hsbCAD.de   13.07.2010
/// bugfix Inkrementierung Hauptnummer
/// Die Zuordnung zur Ebene wird beim Einfügen erzwungen um auch nicht zugeordnete Panele beschriften zu können



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL generiert eine Zeichenkette zur Beschriftung eines Panels
/// und ordnet dieses einer Gruppe zu. Der Benutzer kann zwischen verschiedenen
/// Optionen der Nummerierung wählen und so das Erscheinungsbild der Beschriftung
/// für den Endkunden beeinflussen. Die Gruppenstruktur ist dabei einheitlich gemäß
/// der Stora-Enso Werksnorm gehalten. Lediglich die Gruppennamen der einzelnen
/// Panels entsprechen der Nummernstruktur.
/// </summary>

/// <remark=de>
/// See tutorial for further details
/// </remark>


/// History
/// Version 1.9   th@hsbCAD.de   13.07.2010
/// bugfix Inkrementierung Hauptnummer
/// Die Zuordnung zur Ebene wird beim Einfügen erzwungen um auch nicht zugeordnete Panele beschriften zu können
/// Version 1.8   th@hsbCAD.de   30.06.2010
/// bugfix Inkrementierung
/// die nächste Nummer wird immer als gültig angenommen und kann nun nach einer Lerrauswahl geändert werden
/// Version 1.7   th@hsbCAD.de   27.04.2010
/// Der Projektname wird in den Kommentar geschrieben, so dass dieser in der Darstellung des ChildPanels erscheinen kann
/// Version 1.6   th@hsbCAD.de   26.04.2010
/// Beschriftung für Panele mit Elementzuordnung verbessert
/// Version 1.5   th@hsbCAD.de   21.04.2010
/// debug Textinformationen entfernt
/// Version 1.4   th@hsbCAD.de   21.04.2010
/// Ebenenüberschreibung wird bei Bedarf von SolidToPanel übernommen
/// Version 1.3   th@hsbCAD.de   08.03.2010
/// Regeln zur Definition einer Überschreibung geändert
/// Automatischer Aufruf von Stora-SolidToPanel möglich
/// Version 1.2   th@hsbCAD.de   08.03.2010
/// Wenn der erste Listeneintrag der Ebene gewählt ist, erzeugt eine Überschreibung eine neue Ebenengruppe
/// Reihenfolge Eigenschaften angepaßt
/// Version 1.1   th@hsbCAD.de   05.03.2010
/// bugfixes
/// Änderung des Einfügeverhaltens
/// zusätzliche Trennzeichen-Steuerung
/// neue Option zur Kontrolle der nächsten Vorschlagsnummer
/// führende Nullen optional auch für Teilenummer
/// Version 1.0   th@hsbCAD.de   05.03.2010
/// initial

// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};	
	double dEps(U(0.1));
	int nDebug=true;

// query all house groups	
	Group grHouses[] = Group().subGroups(FALSE); 
	Group grHouse;
	
	if (grHouses.length()==1)
		grHouse = grHouses[0];
	// try to identify projectName as house group	
	else if (grHouses.length()>1)
	{
		for(int i=0;i<grHouses.length();i++)	
			if (grHouses[i].namePart(0).makeUpper() == projectName().makeUpper())
			{
				grHouse = grHouses[i];
				break;	
			}
	}
// no valid house group detected
	if (grHouse.namePart(0)=="")
	{
		reportNotice("\n\n******** "+scriptName() + ": " + T("|No valid Object in hsbConsole|")+" ********");
		reportNotice("\n"+T("|The object name must match the project name or only one object\nmay be in the structure of the hsbConsole.|") + " " + T("|Tool will be deleted.|"));	
		reportNotice("\n**********************************************************************************************");
		eraseInstance();
		return; 				
	}
	
// query all second level groups
	String sArLevel[0];
	sArLevel.append(" - "+T("|Select Level or enter override|") +" - ");
	Group grAllGroups[] =grHouse.subGroups(false);
	for(int i=0;i<grAllGroups.length();i++)
	{
		String s = grAllGroups[i].namePart(1);
		if (s!="" && sArLevel.find(s)<0 && s.left(1)!="Z")
			sArLevel.append(s);	
	}
	// order entries
	for(int i=0;i<sArLevel.length();i++)	
		for(int j=0;j<sArLevel.length()-1;j++)	
			if(sArLevel[j]>sArLevel[j+1])
				sArLevel.swap(j,j+1);
				
	String sArSeparator[]= 	 { ".", "-", "_"," "};
	PropString sPrefix(3, "", T("|Prefix|"));
	PropString sSeparator1(4, sArSeparator,"   "+   T("|Separator|"));						

	PropString sLevel(5, sArLevel, T("|Level|"));	
	sLevel.setDescription("Sie müssen eine Ebene auswählen. Die Ebenen werden aus der bestehenden Konsolenstruktur ermittelt.");
	PropString sOverRide(1, "", T("|Description Override|"));
	PropString sSeparator2(6, sArSeparator, "   "+  T("|Separator|")+ " ");	
				
	PropInt nMainPos(0, 1, T("|Main Number|"));	
	int nArPad[] = {0,1,2,3};	
	PropInt nPadMain(1,nArPad,"   "+  T("|Pad number with zero's|"));		
	PropString sSeparator3(7, sArSeparator,"   "+   T("|Separator|")+"  ");
	
	String sArModeNextFree[]= 	 { T("|next free|"),  T("|next smallest free|")};	
	PropString sModeNextFree(8, sArModeNextFree,"   "+   T("|Next number|"));		
	PropString sSubPos(2, "", T("|Part Number|"));
	PropInt nPadSub(2,nArPad,"   "+  T("|Pad number with zero's|")+" ");


	//PropString sDimStyle(6, _DimStyles, T("|Dimstyle|"));	

// declare the tsl props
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
	String sScriptname = scriptName();


// on insert
	if (_bOnInsert)
	{
	// decide between delete and create mode	
		if (_kExecuteKey.makeUpper() == "DELETE")
		{
		// get sset	
			PrEntity ssE(T("|Select panel(s) to delete|"), Sip());
			Entity ents[0];
			if (ssE.go())
				ents = ssE.set(); 			
			
		// remove submap and label per entity		
			for(int i=0;i<ents.length();i++)
			{	
				Sip sip = (Sip)ents[i];
				sip.setLabel("");
				sip.setSubMap("myNumber",Map());	
			}			
			eraseInstance();
			return;
		}		
		
	// init dialog with catalog values
		setPropValuesFromCatalog(T("|_LastInserted|"));
	// override the property from catalog if map has next main set
	//	if (_Map.hasInt("mainPos"))
	//		nMainPos.set(_Map.getInt("mainPos"));	


		
	// after the first entity has been numbered prompt the user by command line	
		Entity entsNext[0];
		if (insertCycleCount()>1)
		{
			PrEntity ssENext(T("|Select panel(s)|") + ", " + T("|next number|")+ " <" + nMainPos + ">, " +T("|or press <Enter> to modify number|") , Sip());
			if (ssENext.go())
				entsNext = ssENext.set();		
			
			if (entsNext.length()<1)
			{	
				int n=getString(T("|Type next number or press <Enter>|") + " <" + nMainPos + ">").atoi();
				if (n>0)
					nMainPos.set(n);
			} 	
			setCatalogFromPropValues(T("|_LastInserted|"));
			//reportNotice("\ncycle" + insertCycleCount() + " next number: " + nMainPos);	
		}
		else
			nMainPos.set(1); 
		
		sLevel.set(sArLevel[0]);
		showDialogOnce("---");
		
	// if an override is set, create group if required and set level
		if (sOverRide!="")
		{
			Group grNew(grHouse.namePart(0) +"\\" + sOverRide);
			if (!grNew.bExists())		
				grNew.dbCreate();
			sLevel.set(sOverRide);
			setCatalogFromPropValues(T("|_LastInserted|"));
		}
		

	
	// correct level selected?		
		int nLevel=sArLevel.find(sLevel);		
		
	// subpart style must be given
		if(sSubPos=="")
		{
			reportNotice("\n\n******** "+scriptName() + ": " + T("|You must define a style of subpart numbering by specifying a potential subpart number.|")+" ********");
			reportNotice("\n"+T("|Although subpart numbering will only be executed if the main number exists or if multiple entities are selected.|") + " " + T("|Tool will be deleted.|"));	
			reportNotice("\n********************************************************************************************************************************************");
			eraseInstance();
			return; 	
		}			

	// get sset	
		Entity ents[0];
		if (entsNext.length()<1)
		{
			PrEntity ssE(T("|Select panel(s)|"), Sip());		
			if (ssE.go())
				ents = ssE.set(); 
		}
		else
			ents = entsNext;

	// erase the caller if nothing was selected
		if (ents.length()<1)
		{
			eraseInstance();	
			return;
		}
			
	// set the map		
		mapTsl = Map();	
		mapTsl.setInt("Mode",1);
		// flag if the clone should not use sub numbers
		if (ents.length()==1)
			mapTsl.setInt("SingleSelectionMode",1);
		else
			mapTsl.setInt("SingleSelectionMode",0);		

	// define target group
		String sDescription,sLabel, sMainPos;
		sDescription=sLevel;
		if (sOverRide!="")sDescription=sOverRide;	
		Group grThis(projectName() +"\\" + sDescription);
		if (!grThis.bExists())
			grThis.dbCreate();
				
	// create instance per entity		
		for(int i=0;i<ents.length();i++)
		{	
			// assign to level to achieve group based entity collection when numbering
			grThis.addEntity(ents[i],true);
			// clear the map, entity and point array
			entAr.setLength(0);
			ptAr.setLength(0);

			entAr.append(ents[i]);
			
			// create tsl
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
		}

	// increment main pos
		//if (ents.length()==1)
		{
			int n=nMainPos;
			n++;
			nMainPos.set(n);
			_Map.setInt("mainPos", n);
			setCatalogFromPropValues(T("|_LastInserted|"));
			if (nDebug)reportNotice("\nMainPos on end of insert:" + nMainPos);
		}
	
	// do not erase the caller as showDialogOnce would not work			
		return;	
	}	
// end on insert	
// ______________________________________________________________________________________________________________________________________

// get mode, erase the caller when done with selection
	if (_Map.getInt("Mode")<1)
	{
		eraseInstance();	
		return;
	}	

// on creation take properties from catalog
	if (_bOnDbCreated) 
	{
		if (_Map.hasString("CatalogEntry"))
		{
			setPropValuesFromCatalog(_Map.getString("CatalogEntry"));
			nMainPos.set(_Map.getInt("mainpos"));
			sSubPos.set(_Map.getString("subpos"));
			sLevel.set(_Map.getString("level"));
			// when created through catalog entry a potential override is already set as level, so the override of this just needs to be cleared
			sOverRide.set("");
		}		
		else
			setPropValuesFromCatalog(T("|_LastInserted|"));
	}
	//setExecutionLoops(2);

// make sure the sip is valid
	Sip sip;
	if (_Entity.length()<1 && _Entity[0].bIsKindOf(Sip()))
	{
		eraseInstance();	
		return;
	}	
	else
	{
		Entity ent = _Entity[0];
		sip = (Sip)ent;
		_Sip.append(sip);
		_Pt0 = sip.ptCen();
	}
	
// ints
	int nSeparator1 = sArSeparator.find(sSeparator1,0);	
	int nSeparator2 = sArSeparator.find(sSeparator2,0);	
	int nSeparator3 = sArSeparator.find(sSeparator3,0);
	int bSingleSelectionMode = _Map.getInt("SingleSelectionMode");
	
// copy SubPos
	String mySubPos = sSubPos;
	if (bSingleSelectionMode) mySubPos ="";
						
// identify type of subpos
	int nTypeSubPos; // 0=no sub pos, 1 =numeric, 2=alphanumeric small, 3 = alphanumeric capital
	if (sSubPos!="")
	{
		int nSubPos = sSubPos.atoi();
		if ((String)nSubPos == sSubPos)
			nTypeSubPos = 1;
		else
		{
			String s = sSubPos;
			s.makeUpper();
			if (s==sSubPos)
				nTypeSubPos = 3;
			else
				nTypeSubPos = 2;		
		}	
	}
	String sArAbc[]={"a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z"};

// identify groupings, assuming that the first found second level is this group
	String sDescription,sLabel, sMainPos;
	sDescription=sLevel;
	if (sOverRide!="")sDescription=sOverRide;	
	Group grThis(projectName() +"\\" + sDescription);
	/*
	for (int i = 0; i < grAllGroups.length(); i++)
	{
		if (grAllGroups[i].namePart(1)==sLevel && grAllGroups[i].namePart(2)=="")
		{
			grThis = grAllGroups[i];
			break;
		}
	}
	*/
	
// flag if this sip is assigned to an element
	int bThisHasElement = sip.element().bIsValid(); 	
	
	
// collect all existing sips
	Entity entSips[0];
	if (bThisHasElement)
		entSips = sip.element().elementGroup().collectEntities(true,Sip(),_kModelSpace);
	else
	{
		entSips = grThis.collectEntities(true,Sip(),_kModelSpace);
		if (nDebug) reportNotice("\n" + entSips.length() + " ents collected from " + grThis.name());
	}
	Sip sipAll[0];
	for (int i = 0; i < entSips.length(); i++)
		sipAll.append((Sip)entSips[i]);	

// collect all existing main and sub pos numbers in this level
	int nMain[0];
	int nSub[0];
	if (nDebug) reportNotice("\n" + sipAll.length() + " sips found");
	for (int i = 0; i < sipAll.length(); i++)
	{
		Map mapNumber = sipAll[i].subMap("myNumber");
		if (mapNumber.hasInt("main"))
		{
			nMain.append(mapNumber.getInt("main"));			
			if (mapNumber.hasInt("sub"))
				nSub.append(mapNumber.getInt("sub"));
			else
				nSub.append(-1);				
		}
		else
		{
			nMain.append(-1);
			nSub.append(-1);
		}
		if (nDebug) reportNotice("\n" +i + " has Main/sub " + nMain[i] + "/" + nSub[i]);
	}	

// test if requested number is available
	int bIsAvailable=true;
	int nIndexThis=-1;
	for (int i = 0; i < sipAll.length(); i++)
	{
		if (sipAll[i]==sip)
		{
			nIndexThis=i;
			continue;	
		}
		if (nMainPos==nMain[i])
		{
			bIsAvailable=false;
			break;	
		}
	}
	
// deactivate sub numbering if requetsted from caller
	if(bSingleSelectionMode)
		mySubPos ="";	

// activate subpart numbering
	if (!bIsAvailable)
	{
		reportMessage(TN("|The requested number is not available, sub part numbering activated.|"));
		mySubPos = sSubPos;	
	}

// if the main number is not available or part numbering is activated create a valid sub number
	int nSubPos;
	if (!bIsAvailable || mySubPos!="") //
	{
		int nFreeSub =1;
		if (mySubPos!="")
		{
			// test alphanumeric request
			String s=mySubPos;
			s.makeLower();
			int n = sArAbc.find(s)+1;
			if(n>0)
				nFreeSub=n;
		// set the start free sub to requested value
			else
			{
				int x = sSubPos.atoi();
				if ((String)x==sSubPos)
					nFreeSub=x;	
				
			}
		}

		//reportNotice("\nnext free sub pos num is " + nFreeSub);
		

		
		for (int i = 0; i < sipAll.length(); i++)
		{
			int bOtherHasElement = sipAll[i].element().bIsValid();
			for (int j = 0; j< sipAll.length(); j++)
			{
				if (sipAll[j]==sip|| i==j)	continue;
				
				

			// element based nubering requires an element link for both	
				if(bThisHasElement && !bOtherHasElement) continue;		
			// element based nubering requires the same element link for both
				if(bThisHasElement && bOtherHasElement && sipAll[i].element()!= sip.element()) continue;
									
				if (nFreeSub ==nSub[j] && nMainPos==nMain[j])
				{
					nFreeSub++;
					if (_bOnDebug) reportNotice("\n     nFreeSub incr: " + j);
				}
				if (j==sipAll.length()-1 && _bOnDebug)//
				{
					reportNotice("\nsipAll:"+ i + " with current label " + sipAll[j].label());
					reportNotice("\n   main pos:"+ nMain[j] + "  requested " + nMainPos);
					reportNotice("\n   sub pos:"+ nSub[j] + "  nFreeSub: " + nFreeSub);	
				}		
			}
		}
		nSubPos=nFreeSub;
		//reportNotice("\nnextfree ssubpos " + nSubPos + " typePos= " + nTypeSubPos);		
	}
	
// build and set the number______________________________________________________________________

// if the sip is assigned to an element replace the main pos by the element number
	if (sip.element().bIsValid())	
	{
		Element el = sip.element();
		sMainPos = el.number();
	}
	else// take the requested number
		sMainPos=nMainPos;

// compose the label		
	if (sPrefix!="")	 sLabel = (String)sPrefix+(String)sSeparator1;
	for (int i=0;i<=nPadMain;i++)
		if (sMainPos.length()<(i+1))	sMainPos = "0"+sMainPos;
	sLabel = sLabel +sDescription+sSeparator2+sMainPos;

// store the number in submap
	Map mapNumber;
	String sThisSubPos;
	mapNumber.setInt("main",nMainPos);
// add sub pos if requested
	if (nSubPos>0)
	{
		mapNumber.setInt("sub",nSubPos);
		
		if (nTypeSubPos==1)
		{
			sThisSubPos = nSubPos;	
			for (int i=0;i<=nPadSub;i++)
				if (sThisSubPos .length()<(i+1))	sThisSubPos = "0"+sThisSubPos;		
		}	
	// translate subPos to alphanumeric
		else if (nTypeSubPos>1)
		{
		// append two digit abc
			if (nSubPos>26)
			{
				for (int i=0;i<26;i++)
					for (int j=0;j<26;j++)
						sArAbc.append(sArAbc[i]+sArAbc[j]);
			}
		// ensure string matching
			if (nSubPos>sArAbc.length())
				sThisSubPos = "invalid Range";
		// transform to alphanumeric
			else
				sThisSubPos = sArAbc[nSubPos-1];
		// capital alphanumeric			
			if (nTypeSubPos>2)
				sThisSubPos.makeUpper();	
		}
	// compose the label	
		sLabel = sLabel +sSeparator3+sThisSubPos;	
	}
	
// set label and submap	
	sip.setLabel(sLabel);
	sip.setInformation(projectName());
	if(nIndexThis>-1)
		nMain[nIndexThis]=nMainPos;	
	sip.setSubMap("myNumber",mapNumber);	

		

// assign to 3rd level group with sip name
	Group grSip;
	String sNamePart2 = sMainPos;
	if (sThisSubPos!="")
		sNamePart2 = sNamePart2 +sSeparator3+sThisSubPos;	
	if (grThis.namePart(0)!="" && grThis.namePart(1)!="")
		grSip=Group(projectName()+"\\" + sDescription + "\\" + sNamePart2 );		
		
// test if element based sub numbering is active
	if (bThisHasElement  && nSubPos==1)
	{	
		grSip.addEntity(sip,false);	
		grSip=sip.element().elementGroup();
	}
	else
	{
		if (!grSip.bExists())
			grSip.dbCreate();
			
		if (bThisHasElement)	
			grSip.addEntity(sip,false);
		else
		{
			// release a potential previous link...
			grSip.addEntity(sip,true);	
			// ... but link it to the level again
			grThis.addEntity(sip,false);
		}	
	}

	
// erase empty groups 
	Group grLevel[] = Group(grThis.namePart(0)+"\\" + grThis.namePart(1)).subGroups(false);
	for (int i = grLevel.length()-1; i > 0; i--)
	{
		int nNumSips = grLevel[i].collectEntities(true,Sip(),_kModelSpace).length();
		int nNumEnts = grLevel[i].collectEntities(true,Entity(),_kModelSpace).length();
		if (nNumSips<1 && nNumSips==nNumEnts)
		{
			String s = grLevel[i].name();
			int b=grLevel[i].dbErase();
			reportMessage("\n" + s + " " + T("|erased|"));
		}
	}

// find next free number
	int nModeNextFree=sArModeNextFree.find(sModeNextFree);
	int nFree = 1;
	if (nModeNextFree==0)
	{
		nFree = nMainPos+1;
	}
	for (int i = 0; i < sipAll.length(); i++)
	{
		int bFound=false;
		for (int j = 0; j < sipAll.length(); j++)
		{
			if (nFree==nMain[j])
			{
				bFound=true;
				nFree++;
				break;	
			}
		}
	}			


// reporting
	String sRequested = TN("|Requested|") + ": " + sPrefix + sSeparator1 + sDescription+sSeparator2+ nMainPos;
	if (!bSingleSelectionMode)
		sRequested =sRequested + sSeparator3 + sSubPos;
	reportMessage("\n\n*** "+scriptName() + " " + T("|Report|") + " ***");
	reportMessage(sRequested);
	reportMessage("\n" + T("|Assigned|") + ": " +  + sLabel);
	
// if subPos numbering is deactivated write suggestion of next free number to the last inserted entry
	if (mySubPos=="")
	{
		int nTmp = nMainPos;
		nMainPos.set(nFree);
		//reportNotice("\nnext free should be " + nFree + ", this one set to " + nTmp);		
		setCatalogFromPropValues(T("|_LastInserted|"));
	}
	
		
// erase the instance when done
	eraseInstance();
	return;







#End
#BeginThumbnail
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
?`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`__V2B@
`








#End
