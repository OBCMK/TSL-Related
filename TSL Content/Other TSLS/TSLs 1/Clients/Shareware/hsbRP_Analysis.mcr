#Version 7
#BeginDescription
Version 2.4   20.08.2008   th@hsbCAD.de
DE   Einheiten der Flächenauswertung bei bestimmten Zeichnungseinheiten korrigiert
EN   units of area calculation for specific drawing units fixed
Version 2.3   22.06.2007   th@hsbCAD.de
DE Differenzfläche in Tabelle ergänzt
EN brut / net difference added to table
Version 2.2   22.06.2007   th@hsbCAD.de
DE Kompatibilität hsbCAD Version 12.5
EN compatibilty hsbCAD release 12.5
Version 2.1   21.06.2007   th@hsbCAD.de
DE bugFix Tabelle Dachflächen
EN bugFix Schedule data roof areas
Version 2.0   23.03.2007   th@hsbCAD.de
DE  bugFix Dachflächenberechnung
   - die Grafikspalte wird nun auch nach den maximalen Dachabmessungen skaliert
EN  bugFix roofplane detection, column of graphics scales also to max roof dimension
	
Version 1.9   22.03.2007   th@hsbCAD.de
DE  Dachflächenfenster und freie Öffnungen (geschlossene Polylinien) ergänzt
    - neue Eigenschaft 'Gruppe der Analysetabelle' ergänzt.
    - neuer Kontextbefehl 'Öffnung ergänzen'
    - bei Dachflächen werden nun die Brutto und Nettoflächen ausgewiesen
EN  Roofplane openings and free openings (closed pline) added
   - new property 'Group analysis BOM' added
   - new context command to add an opening
   - roofplane bom now supports brut and net areas

Version 1.8   26.02.2007   th@hsbCAD.de
DE Tabellendarstellung erweitert
   - Traufflächen und Dachflächen werden über das TSL hsbRP_EaveArea
     dargestellt und ausgewertet
   (neue schreibgeschützte Eigenschaft 'Typ")
   - Dachflächen werden gelistet und erhalten eine Minivoransicht
   - neue Eigenschaften zur Gruppierung und Darstellung
EN  table content completly revised
   - table contains sepearte lsitings of roof areas, eave areas and roof lines
   - previews are shown for roof areas and eave areas
   - if a hip or valley rafter cuts the hip/valley line a sectional display of this beam
     is added
   - all satellites have a dynmic link to the master
   - eave areas and roof areas are displayed by TSL hsbRP_EaveArea (new write
     protected property 'type')
   - new properties for grouping and display
Version 1.7   20.02.2007   th@hsbCAD.de
DE Tabellendarstellung vollständig überarbeitet
   - Tabelle enthält Dachlinien und Traufflächen
   - schneidet ein Kehl-/ oder Gratsparren die Kontur der
     Dachlinie, so wird in der Tabelle eine vereinfachte
     Einzelteilzeichnung erzeugt
   - dynamische Abhängigkeit zu Satelliten erzeugt
Version 1.6   16.01.2007   dt@hsb-cad.com
DE dxi Export ergänzt
EN dxi export supported
Version 1.5   04.12.2006   th@hsbCAD.de
DE Erläuterung zur Gruppentrennung korrigiert - es wird nur ein einfacher
     Backslash benötigt um die Ebenen zu trennen
EN Explanation for grouping structure corrected - you need only to enter 
     a single backslash to seperate the levels
Version 1.4   07.11.2006   th@hsbCAD.de
DE Schraffur ergänzt
   - benötigt hsbRP_EaveArea 1.3, hsbRP_Roofline 1.3
EN Hatch pattern added
   - requires  hsbRP_EaveArea 1.3, hsbRP_Roofline 1.3
Version 1.3   12.10.2006   th@hsbCAD.de
   - bugfix
Version 1.2   07.06.2006   th@hsbCAD.de
DE alle Einheiten in Tabelle verfügbar
EN all units in table display supported
Version 1.1   12.05.2006   th@hsbCAD.de
DE  Kontextbefehle ergänzt
   - Gruppenzuordnung ergänzt
EN  new context commands
   - groups added
Version 1.0   28.04.2005   th@hsbCAD.de
   - analysiert Dachflächen auf ihre Verschneidungslinien und generiert diese in
     der  Zeichnung (TSL hsbRP_Roofline)
   - die optionale Auswahl einer geschlossenen Polylinie, welche die äußere
     Wandkontur beschreibt, bewirkt zusätzlich die Definition der Traufbereiche
     (TSL hsbRP_EaveArea)
   - Datenausgabe optional zusätzlich in MS Excel (benötigt hsbExcel.dvb)
   - die Option 'Dachlinien und Traufflächen löschen = Ja' löscht nur den
     Auswahlsatz

   - analizes roofplanes for its intersecting lines and generates those in the
    drawing
     (TSL hsbRP_Roofline)
   - the optional selection of a closed polyline which is representing the outline
     shape will generate areas of the overhang at the eave
    (TSL hsbRP_EaveArea)  
   - data evaluation optional to MS Excel possible (requires hsbExcel.dvb)
   - the option 'delete rooflines and eave areas' deletes only the selection set















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 2
#MinorVersion 4
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  hsbRP_Analysis
// Description	:  analyzises roofplanes, inserts rooflines and roof/eave areas
// Author			:  th@hsbCAD.de
// Date			:	28.04.2005
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 22.03.07	th@hsbCAD.de	Roofplane openings and free openings (closed pline) added, new property 'Group analysis BOM' added
// 23.03.07	th@hsbCAD.de bugFix roofplane detection, column of graphics scales also to max roof dimension	
//
// COPYRIGHT
//  ---------
//  Copyright (C) 2007 by
//  hsb SYSTEMS gmbh
//  Germany
//
//  The program may be used and/or copied only with the written
//  permission from hsb SYSTEMS gmbh., or in accordance with
//  the terms and conditions stipulated in the agreement/contract
//  under which the program has been supplied.
//
//  All rights reserved.
// #########################################################################


// basics and props
	U(1,"mm");
//	PropString sRoofGroup(1,1,T("Roof Group"));
	String sArAreaType[] = {T("|Roof area|"),T("|Eave area|")};
	// hatch pattern
	String sArHatch[0];
	sArHatch.append(T("None"));
	sArHatch.append(_HatchPatterns);	
	PropString sGroupMain(9,"",T("|Group analysis BOM (seperate Level by '\')|"));	
	String sArUnit[] = {"mm", "cm", "m", "inch", "feet"};
	PropString sUnit(2,sArUnit,"   " + T("|Unit|"),2);	
	int nArDecimals[] = {0,1,2,3,4};
	PropInt nDecimals(0,nArDecimals,"   " + T("|Decimals|"),2);		
	PropInt nDecimalsArea(3,nArDecimals,"   " + T("|Decimals Area|"),2);
	PropInt nColorTable (5,143,"   " + T("|Color of table|"));	
	PropString sDimStyle(0,_DimStyles,"   " + T("Dimstyle"));
	PropString sDimStyleShop(7,_DimStyles,"   " + T("|Dimstyle Shopdrawing|"));	
		
	PropString sGroup0(4,"",T("|Group Roofline (seperate Level by '\')|"));	//
	PropInt nColor (1,9,"   " + T("|Color|"));		
	PropString sGroup1(5,"",T("|Group Eave Area (seperate Level by '\'|)"));	
	PropInt nColor1 (2,93,"   " + T("|Color|") + " ");	
	PropString sMat(3,"","   " + T("|Material|"));	
	PropString sHatch(6,sArHatch,"   " + T("|Hatch pattern|"));	
	PropDouble dHatchScale(0,U(30),"   " + T("|Hatch scale|"));	
	
	
	PropString sGroup2(1,"",T("|Group Roof area (seperate Level by '\')|"));	
	PropInt nColor2 (4,7,"   " + T("|Color|") + "  ");	
	PropString sHatch2(8,sArHatch,"   " + T("|Hatch pattern|") + " ");	
	PropDouble dHatchScale2(1,U(30),"   " + T("|Hatch scale|") + " ");	
	


				
// on insert
	if (_bOnInsert){
		showDialog();
		//get roofelement sset	
		PrEntity ssRP(T("Select roofplanes and (optional) hsbRPxx-Tsl's to delete"), ERoofPlane());
		ssRP.addAllowedClass(TslInst());
		ERoofPlane er0[0];
  		if (ssRP.go()){
			Entity ents[0];
    		ents = ssRP.set();
			int nCountERoofs = 0;
			for (int i = 0; i < ents.length(); i++){
				if (ents[i].bIsKindOf(ERoofPlane()))
				{
					// store as entity in global map
					_Map.setEntity("er" + nCountERoofs , ents[i]);
					nCountERoofs++;
				}
				else if(ents[i].bIsKindOf(TslInst()))
				{
					// check tsl name
					TslInst tslDelete;
					tslDelete = (TslInst)ents[i];
					String sScriptName = tslDelete.scriptName();
					sScriptName.makeUpper();
					if (sScriptName == "HSBRP_ROOFLINE" || sScriptName == "HSBRP_EAVEAREA")	
						tslDelete.dbErase();
					
				}
			}
		}	
		//get roofelement sset	
		PrEntity ssRPOp(T("Select (optional) roofplane openings, (optional) plines which describe openings"), ERoofPlaneOpening());
		ssRPOp.addAllowedClass(EntPLine());	

  		if (ssRPOp.go()){
			Entity ents[0];
    		ents = ssRPOp.set();
			int nCountERoofsOpenings = 0;
			for (int i = 0; i < ents.length(); i++){
				if(ents[i].bIsKindOf(ERoofPlaneOpening()))
				{
					// store as entity in global map
					_Map.setEntity("erOp" + nCountERoofsOpenings , ents[i]);
					nCountERoofsOpenings ++;					
				}
				else if(ents[i].bIsKindOf(EntPLine()))
				{
					// store as entity in global map
					_Map.setEntity("erOp" + nCountERoofsOpenings , ents[i]);
					nCountERoofsOpenings ++;					
				}
			}
		}	
		
		// select optional polyline for eave area
		Entity entsPl[0];
		while (entsPl.length() < 1) {
			PrEntity ssE("\n" + T("select optional a closed polyline"), EntPLine()); 
		   if (ssE.go()==_kOk){  // do the actual query
				entsPl = ssE.set();
				_Map.setEntity("plOl", entsPl[0]);
			}
			else // no proper selection
		   		break; // out of infinite while
		}
	//}
		
		_Pt0 = getPoint(T("Insertion point of table"));
		
		return;
	}// end on insert_____________________________________________________________________________________________
	


// add triggers
	String sTrigger[] = {T("Delete Rooflines"), T("Delete Eave Areas"), 
		T("Delete All"),T("Generate Rooflines"), T("Generate Eave Areas"), 
		T("Generate all"),"----------", T("|Add opening|")};
	String sTriggerMsg[] = {T("Select Rooflines"),T("Select Eave Areas"),
		T("Select Eave Areas + Rooflines"), "", "", ""};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: delete rooflines
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		PrEntity ssRP(sTriggerMsg[sTrigger.find(_kExecuteKey)], TslInst());
		if (ssRP.go())
		{
			Entity ents[0];
    		ents = ssRP.set();
			for (int i = 0; i < ents.length(); i++){
				TslInst tsl;
				tsl = (TslInst)ents[i];
				if (tsl.scriptName() == "hsbRP_Roofline"){
					reportMessage("\n" + "..." +T("deleting") + " " + tsl.scriptName());
					tsl.dbErase();
				}
			}//next i
		}	// end if go
	}// end if trigger
// trigger1: delete eave areas
	else if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		PrEntity ssRP(sTriggerMsg[sTrigger.find(_kExecuteKey)], TslInst());
		if (ssRP.go())
		{
			Entity ents[0];
    		ents = ssRP.set();
			for (int i = 0; i < ents.length(); i++){
				TslInst tsl;
				tsl = (TslInst)ents[i];
				if (tsl.scriptName() == "hsbRP_EaveArea")
				{
					// remove from map
					for(int m = 0; m < _Map.length(); m++)
						if (_Map.keyAt(m).left(4) == "EAVE")
						{
							Entity ent = _Map.getEntity(_Map.keyAt(m));
							if (ent.bIsValid())
							{
								TslInst tslMap = (TslInst)ent;
								if (tslMap == tsl)
								{
									_Map.removeAt(m,FALSE);
									reportMessage("\n" + "..." +T("remove eavearea from local database"));
								}
							}
						}
					reportMessage("\n" + "..." +T("deleting") + " " + tsl.scriptName());
					tsl.dbErase();
				}
			}//next i
		}	// end if go
	}// end if trigger	
// trigger2: delete roofline and eave areas
	else if (_bOnRecalc && _kExecuteKey==sTrigger[2]) 
	{
		PrEntity ssRP(sTriggerMsg[sTrigger.find(_kExecuteKey)], TslInst());
		if (ssRP.go())
		{
			Entity ents[0];
    		ents = ssRP.set();
			for (int i = 0; i < ents.length(); i++){
				TslInst tsl;
				tsl = (TslInst)ents[i];
				if (tsl.scriptName() == "hsbRP_Roofline" ||tsl.scriptName() == "hsbRP_EaveArea"){
					reportMessage("\n" + "..." +T("deleting") + " " + tsl.scriptName());
					tsl.dbErase();
				}// endif
			}//next i
		}	// end if go
	}// end if trigger		



// trigger7: add opening
	else if (_bOnRecalc && _kExecuteKey==sTrigger[7]) 
	{
		//get roofelement sset	
		PrEntity ssRPOp(T("Select (optional) roofplane openings, (optional) plines which describe openings"), ERoofPlaneOpening());
		ssRPOp.addAllowedClass(EntPLine());	

  		if (ssRPOp.go()){
			Entity ents[0];
    		ents = ssRPOp.set();
			int nCountERoofsOpenings = 0;
			
			
			for (int i = 0; i < ents.length(); i++)
			{
				// find next free index
				int nFree;
				for(int m = 0; m < _Map.length(); m++)
					if (_Map.keyAt(m).left(4) == "erOp")
						nFree++;
						
				// store as entity in global map			
				if(ents[i].bIsKindOf(ERoofPlaneOpening()))
					_Map.setEntity("erOp" + nFree , ents[i]);					
				else if(ents[i].bIsKindOf(EntPLine()))
					_Map.setEntity("erOp" + nFree , ents[i]);
			}
		}
	}

	
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(9);	
	if (nColor1 > 255 || nColor1 < -1) nColor1.set(93);	
		
// find valid roofplane
	ERoofPlane er[0];
	ERoofPlaneOpening erOp[0];
	PLine plErOp[0];
		
	for (int i = 0; i < _Map.length(); i++){
		Entity ent;
		if (_Map.hasEntity("er" + i))
		{
			ent =  _Map.getEntity("er" + i);
			if (_Entity.find(ent)< 0)
				_Entity.append(ent);
			ERoofPlane erp = (ERoofPlane)ent;
			if (erp.bIsValid())
				er.append(erp);
		}
		if (_Map.hasEntity("erOp" + i))
		{
			ent =  _Map.getEntity("erOp" + i);
			if (_Entity.find(ent)< 0)
				_Entity.append(ent);
				
			if (ent.bIsKindOf(ERoofPlaneOpening ()))
			{
				ERoofPlaneOpening erpOp = (ERoofPlaneOpening )ent;
				if (erpOp.bIsValid())
					erOp.append(erpOp);
			}
			else if (ent.bIsKindOf(EntPLine ()))
			{
				EntPLine epl = (EntPLine)ent;
				if (epl.bIsValid())
				{
  					PLine pl = epl.getPLine();
					plErOp.append(pl);
				}
			}
		}
	}
	
// declare standards and collect plines
	CoordSys cs[0];
	Vector3d vx[0],vy[0],vz[0];
	Point3d ptOrg[0];
	PLine pl[0];

	for (int i = 0; i < er.length(); i++){
		cs.append(er[i].coordSys()); 
		ptOrg.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		//vx[i].vis(_Pt0,1);
		//vy[i].vis(_Pt0,3);
		vz[i].vis(_Pt0,150);
		pl.append(er[i].plEnvelope());
	}
	


// check if eroofplane is an opening
	int bIsOpening[0];
	int nLinkedRoofplane[pl.length()];
	for (int i = 0; i < pl.length(); i++){	
		nLinkedRoofplane[i] = -1;	
		PlaneProfile ppOl(pl[i]);
		ppOl.vis(i);
		int bIsHole = FALSE;
		for (int j = 0; j < pl.length(); j++){	
			
			// check if not the same eroofs and in same plane
			if (i != j && vz[i].isParallelTo(vz[j]) && 
			    abs(vz[i].dotProduct(ptOrg[i] - ptOrg[j])) < U(0.01)){
				pl[j].vis(3);	
				Point3d ptPl[] = pl[j].vertexPoints(TRUE);
				int nVertexChecker;
				for (int k = 0; k < ptPl.length(); k++){
					if (ppOl.pointInProfile(ptPl[k]) == _kPointInProfile)
						nVertexChecker++;	
				}// next k
				if(nVertexChecker == ptPl.length())
				{
					bIsHole = TRUE;
					nLinkedRoofplane[j] = i;
				}
			}// end if		
		}// next j	
		
		bIsOpening.append(bIsHole);
		if (bIsHole)
			pl[i].vis(2);
		
	}// next i

// ints
	int nUnit = sArUnit.find(sUnit);
	int nLUnit = 2;
	if (nUnit> 2)
		nLUnit = 4;	

//Display
	Display dp(nColorTable), dpShop(nColor);
	dp.dimStyle(sDimStyle);
	dpShop.dimStyle(sDimStyleShop);	
	
// find outline
	PLine plOl;
	
	if (_Map.hasEntity("plOl")) {
		Entity ent;
		ent =  _Map.getEntity("plOl");
		Point3d ptGrip[] = ent.gripPoints();
		for (int i = 0; i < ptGrip.length(); i++)
			plOl.addVertex(ptGrip[i]);
		plOl.close();
		plOl.setNormal(_ZW);
	}
			
// declare list of segments and its linked eroofs
	LineSeg lsAr[0];
	String sArTypeList[0];
	ERoofPlane erAr0[0];		
	ERoofPlane erAr1[0];	

// declare predefined opening RL descriptions
	String sOpRLDesc[] = {"",T("|Opening top|"),T("|Opening bottom|"),T("|Opening left|"),T("|Opening right|"),
		T("|Opening left sloped|"),T("|Opening right sloped|")};
// analyze all roofplanes
	for (int i = 0; i < er.length(); i++){

	// find free openings and eroofplaneopenings in roof
		// collect eroofplaneopenings in roof
		PLine plOp[0];
		for (int j=0;j<erOp.length();j++)
			if (erOp[j].plEnvelope().coordSys().vecZ().isParallelTo(vz[i]))
				plOp.append(erOp[j].plEnvelope());
		// collect and project free openings
		for (int j=0;j<plErOp.length();j++)
		{
			plErOp[j].projectPointsToPlane(Plane(ptOrg[i], vz[i]),_ZW);
			plOp.append(plErOp[j]);
		}
			
		PlaneProfile ppSub[0];
		// collect opening pp's
		for (int j=0;j<plOp.length();j++)
		{
			plOp[j].projectPointsToPlane(Plane(er[i].coordSys().ptOrg(),er[i].coordSys().vecZ()),_ZW);
			PlaneProfile ppOp(plOp[j]);
			PlaneProfile ppEr(er[i].plEnvelope());
			ppOp.intersectWith(ppEr);
			if (ppOp.area() > U(10))
				ppSub.append(ppOp);
					
			//ppOp.vis(5);
		}
		
		// identify linesegs
		for (int j=0;j<ppSub.length();j++)
		{
			PLine plSub[0];
			plSub = ppSub[j].allRings();
			if (plSub.length() < 1) continue;
			Point3d ptMid;
			ptMid.setToAverage(plSub[0].vertexPoints(TRUE));
			Point3d ptSub[] = plSub[0].vertexPoints(FALSE);
			
			
			
			for (int p=0;p<ptSub.length()-1;p++)
			{
				LineSeg ls(ptSub[p], ptSub[p+1]);
				Vector3d  vxRL = ptSub[p+1]-ptSub[p];
				String sSegLength;
				sSegLength.formatUnit(vxRL.length(),2,2);
				vxRL.normalize();									vxRL.vis(ptSub[p],1);
				Vector3d  vyRL = vz[i].crossProduct(vxRL);		vyRL.vis(ptSub[p],2);	

				int nFlip = 1;
				if (vyRL.dotProduct(ptMid - ptSub[p]) < 0)
					nFlip *= -1;

				double dLocX, dLocY;
				dLocX = vx[i].dotProduct(ls.ptMid()- ptMid);
				dLocY = vy[i].dotProduct(ls.ptMid()- ptMid);
				int n;
				// invalid if line is on er.envelope
				if (er[i].plEnvelope().isOn(ls.ptMid()))
					n=0;
				// parallel
				else if (vxRL.isParallelTo(vx[i]))
				{
					// top
					if (dLocY > 0)	n = 1;
					// bottom
					else	n = 2;	
				}
				// orthogonal accelerating
				else if (vxRL.isParallelTo(vy[i]))
				{
					// left
					if (dLocX < 0) n = 3;
					// right
					else	n = 4;	
				}				
				// accelerating
				else
				{
					// left
					if (dLocX < 0 || dLocY < 0) n = 5;
					// right
					else	n = 6;	
				}				

				if (_bOnDebug && n!= 0)
					dp.draw(sOpRLDesc[n] + " " + T("Length") + ": " +sSegLength, ls.ptMid(), -nFlip * vxRL, (nFlip * vxRL).crossProduct(_ZW), 0,2);
				
				else if(n!= 0 && (_bOnDbCreated || (_bOnRecalc && (_kExecuteKey==sTrigger[3] || _kExecuteKey==sTrigger[5]))))
				{
					// declare tsl props
					TslInst tslRL;
					Vector3d vecUcsX = vxRL;
					Vector3d vecUcsY = vyRL;
					Beam lstBeams[0];
					Entity lstEntities[0];
					int lstPropInt[0];
					double lstPropDouble[0];
					String lstPropString[0];
					
					lstPropInt.append(nDecimals);	
									
					Point3d lstPoints[0];
					lstPoints.append(ls.ptStart());
					lstPoints.append(ls.ptEnd());	
					if (nFlip == 1)
						lstPoints.swap(0,1);
					lstPropString.append(sDimStyle);	
					lstPropString.append(sOpRLDesc[n]);
					lstPropString.append(sUnit);	
					lstPropString.append(sGroup0);	
					Map mapTsl;
					mapTsl.setEntity("er0", er[i]);
					tslRL.dbCreate("hsbRP_Roofline", vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl ); // create new instance
			
					// find next free index
					int nFree;
					for(int m = 0; m < _Map.length(); m++)
						if (_Map.keyAt(m).left(3) == "RL_")
							nFree++;
					
					// append the roofline tsl to the list of linked tsl's
					_Map.setEntity("RL_"+nFree, tslRL);	
					if (_Entity.find(tslRL)< 0)
					_Entity.append(tslRL);
				}// end on create it	
			}// next ptSub
		}// next ppSub
		
		
		

		
		// add tsl eave area as container for roof area calculation
		if(_bOnDbCreated || (_bOnRecalc && _kExecuteKey==sTrigger[5]))
		{
			PLine pl = er[i].plEnvelope();
			TslInst tsl;
			// declare tsl props
			String strScriptName = "hsbRP_EaveArea"; // name of the script
				
			Vector3d vecUcsX = er[i].coordSys().vecX();
			Vector3d vecUcsY = er[i].coordSys().vecY();
			Beam lstBeams[0];
			Entity lstEntities[0];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			
			lstPropInt.append(nDecimals);
			lstPropInt.append(nColor2);			
					
			Point3d ptEave[0];
			ptEave = pl.vertexPoints(TRUE);
			Point3d ptMidEave;
			ptMidEave.setToAverage(ptEave);
			Point3d lstPoints[0];
			lstPoints.append(ptMidEave);
			lstPoints.append(ptMidEave - _XW * U(200));
								
			for (int q = 0; q < ptEave.length(); q++)
				lstPoints.append(ptEave[q]);
					
						
			lstPropString.append(sDimStyle);	
			lstPropString.append(sMat);
			lstPropString.append(sUnit);			
			lstPropString.append(sGroup2);	
			lstPropString.append(T("Roof") + " " + (i+1));	
			lstPropString.append(sHatch2);	
			lstPropString.append(sArAreaType[0]);	
			lstPropDouble.append(dHatchScale2);	
						
			Map mapTsl;
			mapTsl.setEntity("er", er[i]);	
			
			// translate subtraction planeprofiles into plines
			int nIndex = 0;
			for (int q = 0; q < ppSub.length(); q++)
			{
				PLine plSub[] = ppSub[q].allRings();
				int nIsOp[] = ppSub[q].ringIsOpening();
				for (int r = 0; r < plSub.length(); r++)	
				{
					if (!nIsOp[r])
					{
						mapTsl.setPLine("plSub"+nIndex, plSub[r]);
						nIndex++;
					}
				}// next r
			}// next q
	
	
	
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString,TRUE, mapTsl ); // create new instance	
					
			// append the eavearea tsl to the list of linked tsl's
			int nFree;
			for(int m = 0; m < _Map.length(); m++)
				if (_Map.keyAt(m).left(4) == "EAVE")
					nFree++;
			_Map.setEntity("EAVE_"+nFree, tsl);	
				if (_Entity.find(tsl)< 0)
					_Entity.append(tsl);
						
			if (_bOnDebug)reportNotice("\ni" + i + " free:" + nFree);				
		}
		
		
		

		
		//Eavearea
		if (_Map.hasEntity("plOl")) {
			// bring outline to roofplane
			plOl.projectPointsToPlane(Plane(ptOrg[i], vz[i]), _ZW);
			PlaneProfile ppOl=(plOl);
			PlaneProfile ppEave(pl[i]);
			ppEave.subtractProfile(ppOl);
		
			int bPPIsOutside = FALSE;
			PLine plEave[] = ppEave.allRings();
			for (int j = 0; j < plEave.length(); j++){
				Point3d ptPlEave[] = plEave[j].vertexPoints(TRUE);
				for (int k = 0; k < ptPlEave.length(); k++){
					int ptIs = ppOl.pointInProfile(ptPlEave[k]);
					if (ptIs == _kPointOutsideProfile)
						bPPIsOutside = TRUE;
				}				
			}
		
			//dp.draw(ppEave,_kDrawFilled);
			if(((_bOnRecalc && (_kExecuteKey==sTrigger[4] || _kExecuteKey==sTrigger[5])) || _bOnDbCreated) && bPPIsOutside){
						

				PLine plPPEave[] = ppEave.allRings();
				
				
				for (int p = 0; p<plPPEave.length(); p++){
					TslInst tsl;
					// declare tsl props
					String strScriptName = "hsbRP_EaveArea"; // name of the script
					
					Vector3d vecUcsX = _XW;
					Vector3d vecUcsY = _YW;
					Beam lstBeams[0];
					Entity lstEntities[0];
					int lstPropInt[0];
					double lstPropDouble[0];
					String lstPropString[0];
			
					lstPropInt.append(nDecimals);
					lstPropInt.append(nColor1);			
					
					Point3d ptEave[0];
					ptEave = plPPEave[p].vertexPoints(TRUE);
					Point3d ptMidEave;
					ptMidEave.setToAverage(ptEave);
					Point3d lstPoints[0];
					lstPoints.append(ptMidEave);
					lstPoints.append(ptMidEave - _XW * U(200));
								
					for (int q = 0; q < ptEave.length(); q++)
						lstPoints.append(ptEave[q]);
					
						
					lstPropString.append(sDimStyle);	
					lstPropString.append(sMat);
					lstPropString.append(sUnit);			
					lstPropString.append(sGroup1);	
					lstPropString.append(T("Roof") + " " + (i+1));	
					lstPropString.append(sHatch);	
					lstPropString.append(sArAreaType[1]);						
					lstPropDouble.append(dHatchScale);	
						
					Map mapTsl;
					mapTsl.setEntity("er", er[i]);				
					tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, 
								lstPropInt, lstPropDouble, lstPropString,TRUE, mapTsl ); // create new instance	
					
					// append the eavearea tsl to the list of linked tsl's
					int nFree;
					for(int m = 0; m < _Map.length(); m++)
						if (_Map.keyAt(m).left(4) == "EAVE")
							nFree++;
					_Map.setEntity("EAVE_"+nFree, tsl);	
					if (_Entity.find(tsl)< 0)
						_Entity.append(tsl);
						
					if (_bOnDebug)reportNotice("\ni" + i + " p:" + p + " free:" + nFree);	
				}
			
			}
		}// end Outline for eave area found
		
		
		
		// get segments from roof
		Point3d ptPl[0];
		ptPl = pl[i].vertexPoints(TRUE);
		LineSeg ls[0];
				
		for (int p = 0; p < ptPl.length();  p++){
			int n = p+1;
			if (p == ptPl.length()-1)
				n = 0;
			ls.append(LineSeg(ptPl[p], ptPl[n]));
			ptPl[p].vis(i);
			ptPl[p].vis(i);
					
		}// next p
		
		// check if at least 1 point is on  pline e
		for (int l = 0; l < ls.length();  l++){
			String sType;
			Vector3d vxSeg;
			vxSeg = ls[l].ptEnd() - ls[l].ptStart();
			vxSeg.normalize();
			//vxSeg.vis(ls[l].ptMid(),i);
			// assume all segments are single segments	
			int bSingleSeg = TRUE;
			for (int e = 0; e < er.length(); e++){		
			// make sure plines are are different
				if (i != e) {
					
					if ( (pl[e].isOn(ls[l].ptStart()) && pl[e].isOn(ls[l].ptStart() + vxSeg * U(1)) ) ||
					 (pl[e].isOn(ls[l].ptEnd()) && pl[e].isOn(ls[l].ptEnd() - vxSeg * U(1)) ) ||
					 (pl[e].isOn(ls[l].ptMid()) ) ){
						// segment's vector must point upwards
						if (_ZW.dotProduct(ls[l].ptMid() - (ls[l].ptMid()- vxSeg * U(1))) < 0)
							vxSeg = -vxSeg;
							
						//check hip/valley
						Point3d ptL;
						Vector3d vxN = _ZW.crossProduct(vxSeg);
						vxN.vis(ls[l].ptMid(),i);
						ptL = ls[l].ptMid() + vxN * U(100);
						
						PlaneProfile pp(pl[i]);
						int nIsIn = pp.pointInProfile(ptL);
						int nFlip = 1;
						if (nIsIn == 0)
							nFlip = -1;
						ptL.vis(nIsIn);
						Vector3d vzN = vz[i].crossProduct(nFlip * vz[e]);
						
						if (vxSeg.isPerpendicularTo(_ZW)){//horizontal segment
							ls[l].vis(20);						
							vzN.vis(ls[l].ptMid(),20);
							sType = T("Ridge");
					
						}
						else if (vzN.dotProduct(_ZW) < 0){// hip
							ls[l].vis(2);
							vzN.vis(ls[l].ptMid(),2);
							sType = T("Hip");
						}
						else{// valley
							ls[l].vis(5);
							vzN.vis(ls[l].ptMid(),5);	
							sType = T("Valley");							
						}	
						
						// append segment to list if it's not already in
						int nSegInList = FALSE;
						Vector3d vSegA, vSegB, vSegC, vSegD;
						vSegB = ls[l].ptStart() - ls[l].ptEnd();
						for (int s = 0; s < lsAr.length(); s++){
							double lx, ly, lz, sx, sy, sz;
							lx = ls[l].ptMid().X();
							ly = ls[l].ptMid().Y();
							lz = ls[l].ptMid().Z();	
							sx = lsAr[s].ptMid().X();
							sy = lsAr[s].ptMid().Y();
							sz = lsAr[s].ptMid().Z();	
							//reportNotice("\nL=" + l + " lx:" + lx + " sx:" + sx + " ly:" + ly + " sy:" + sy + " lz:" + lz + " sz:" + sz);
							if ((lx >= sx - U(0.1) && lx <= sx + U(0.1)) && 
								 (ly >= sy - U(0.1) && ly <= sy + U(0.1)) &&
								 (lz >= sz - U(0.1) && lz <= sz + U(0.1)))
								nSegInList = TRUE;
						}
						if (!nSegInList){
							lsAr.append(ls[l]);
							erAr0.append(er[i]);
							erAr1.append(er[e]);	
							sArTypeList.append(sType);
						}
						
						// flag as single segment												
						bSingleSeg = FALSE;
					}
				}// next e
				
		
			}// end if i!=e
			if (bSingleSeg){
				if (vxSeg.isPerpendicularTo(_ZW)){//horizontal segment
					//ls[l].vis(1);
					sType = T("Traufe");							
				}
				else{
					if (vxSeg.isParallelTo(vy[i])){
						ls[l].vis(3);
						sType = T("Ortgang");
					}	
					else{
						ls[l].vis(4);
						sType = T("Steigende Traufe");						
					}
				}

				// append segment to list if it's not already in
					lsAr.append(ls[l]);
					erAr0.append(er[i]);
					erAr1.append(er[i]);	
					sArTypeList.append(sType);	
									
			}
			String sSegLength;
			sSegLength.formatUnit(Vector3d(ls[l].ptStart()-ls[l].ptEnd()).length(), 2,0);
			if (_bOnDebug)
				dp.draw(sType + " " + T("Length") + ": " +sSegLength, ls[l].ptMid(), vxSeg, vxSeg.crossProduct(_ZW), 1,2,_kDevice);
			
		}// next l
	}// next i

// end analysis_________________________________________________________________________________	


	
	for (int i = 0; i < lsAr.length(); i++){
		int bAtRidge[0];
		if(sArTypeList[i] == T("Hip Line")){
			for (int j = 0; j < lsAr.length(); j++){
				if(j!=i){
					double dSS,dSE,dEE,dES;
					dSS = Vector3d(lsAr[i].ptStart() - lsAr[j].ptStart()).length();
					dES = Vector3d(lsAr[i].ptEnd() - lsAr[j].ptStart()).length();
					dSE = Vector3d(lsAr[i].ptStart() - lsAr[j].ptEnd()).length();
					dEE = Vector3d(lsAr[i].ptEnd() - lsAr[j].ptEnd()).length();	
					if (sArTypeList[j] == T("Ridge Line") &&
						(dSS <= U(0.1) || dES <= U(0.1) || dSE <= U(0.1) || dEE <= U(0.1) ) )
						bAtRidge.append(TRUE);
				}
			}
		}
		if (bAtRidge.length() == 2){
			sArTypeList[i] = T("Verfallgrat");
		}				
	}

	
	if(_bOnDbCreated || (_bOnRecalc && (_kExecuteKey==sTrigger[3] || _kExecuteKey==sTrigger[5]))){
		TslInst tslRL;
		// declare tsl props
		String strScriptName = "hsbRP_Roofline"; // name of the script
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Beam lstBeams[0];
		Entity lstEntities[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		
		lstPropInt.append(nDecimals);	


		for (int i = 0; i < lsAr.length(); i++){
			String lstPropString[0];
			Point3d lstPoints[0];
			lstPoints.append(lsAr[i].ptStart());
			lstPoints.append(lsAr[i].ptEnd());	
			lstPropString.append(sDimStyle);	
			lstPropString.append(sArTypeList[i]);
			lstPropString.append(sUnit);	
			lstPropString.append(sGroup0);	
			Map mapTsl;
			mapTsl.setEntity("er0", erAr0[i]);
			mapTsl.setEntity("er1", erAr1[i]);	
			tslRL.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl ); // create new instance
			
			// append the roofline tsl to the list of linked tsl's
			_Map.setEntity("RL_"+i, tslRL);	
			if (_Entity.find(tslRL)< 0)
				_Entity.append(tslRL);	
		}// next i
	}// end if onDbcreated|| trigger

// Group
	if (sGroupMain != "")
	{
		Group gr0();
		gr0.setName(sGroupMain);
		gr0.addEntity(_ThisInst, FALSE);
	}
	if (sGroup0 != "")
	{
		Group gr0();
		gr0.setName(sGroup0);
		gr0.addEntity(_ThisInst, FALSE);
	}
	if (sGroup1 != "")
	{
		Group gr1();
		gr1.setName(sGroup1);
		gr1.addEntity(_ThisInst, FALSE);
	}
	if (sGroup2 != "")
	{
		Group gr2();
		gr2.setName(sGroup2);
		gr2.addEntity(_ThisInst, FALSE);
	}

// start BOM
	String sArRooflineNames[0],sArRooflineLength[0], sArRooflineAngle[0],sArRooflineHipAngle[0];
	double dArRooflineLength[0];
	String sArRooflinePosnum[0];
	int nBeamPosnum[0], bHasBeam = FALSE;
	TslInst tslRL[0];
	//collect rooflines
	for (int i = 0; i < _Map.length(); i++)
		if (_Map.hasEntity("RL_"+i))
		{
			// cast to tsl
			Entity ent = _Map.getEntity("RL_"+i);
			TslInst myRL 	= (TslInst)ent;
			
			if (myRL.bIsValid())
			{
				String str;
				Map mapSub = myRL.map();
				Map mapBom = mapSub.getMap("TSLBOM");
				sArRooflineNames.append(mapBom.getString("Name"));// type
				dArRooflineLength.append(mapBom.getDouble("Length"));
				sArRooflinePosnum.append(myRL.posnum());	
				if (mapBom.getDouble("Angle")!=0)
				{
					str.formatUnit(mapBom.getDouble("Angle"), 2 , nDecimals);
					str = str + "°";	
				}
				sArRooflineAngle.append(str);
				str = "";	
				if (mapBom.getDouble("AngleHip")!=0)
				{
					str.formatUnit(mapBom.getDouble("AngleHip"), 2 , nDecimals);
					str = str + "°";		
				}	
				sArRooflineHipAngle.append(str);
				Beam bm[0];
				bm = myRL.beam();	
				if (bm.length() > 0)
				{
					nBeamPosnum.append(bm[0].posnum());
					bHasBeam = TRUE;	
				}
				else
					nBeamPosnum.append(-1);		
				tslRL.append(myRL);		
			}
		}
	// order rooflines
	for (int i = 0; i < sArRooflineNames.length(); i++)
	{
		for (int j = 0; j < sArRooflineNames.length()-1; j++)
		{
			String sComp1, sComp2;
			sComp1 = sArRooflineNames[j] + sArRooflinePosnum[j] + String(nBeamPosnum[j]);
			sComp2 = sArRooflineNames[j+1] + sArRooflinePosnum[j+1] + String(nBeamPosnum[j+1]);
			if (sComp1>sComp2)
			{
				String sTmp = sArRooflineNames[j];
				sArRooflineNames[j] = sArRooflineNames[j+1];
				sArRooflineNames[j+1] = sTmp ;

				double dTmp = dArRooflineLength[j];
				dArRooflineLength[j] = dArRooflineLength[j+1];
				dArRooflineLength[j+1] = dTmp ;

				sTmp = sArRooflinePosnum[j];
				sArRooflinePosnum[j] = sArRooflinePosnum[j+1];
				sArRooflinePosnum[j+1] = sTmp ;

				sTmp = sArRooflineAngle[j];
				sArRooflineAngle[j] = sArRooflineAngle[j+1];
				sArRooflineAngle[j+1] = sTmp ;
				
				sTmp = sArRooflineHipAngle[j];
				sArRooflineHipAngle[j] = sArRooflineHipAngle[j+1];
				sArRooflineHipAngle[j+1] = sTmp ;

				int nTmp= nBeamPosnum[j];
				nBeamPosnum[j] = nBeamPosnum[j+1];
				nBeamPosnum[j+1] = nTmp ;

				TslInst tslTmp= tslRL[j];
				tslRL[j] = tslRL[j+1];
				tslRL[j+1] = tslTmp;				
			}
		}
	}	


// collect areas
	String sArEaveMat[0],sArEavePosnum[0];
	double dArEaveArea[0],dArEaveAreaNet[0];
	int nArAreaType[0];
	TslInst tslArea[0];
	PlaneProfile ppTotalRoof, ppTotalEave;
	for (int i = 0; i < _Map.length(); i++)
		if (_Map.hasEntity("EAVE_"+i))
		{
			// cast to tsl
			Entity ent = _Map.getEntity("EAVE_"+i);
			TslInst myEave 	= (TslInst)ent;
			
			if (myEave.bIsValid())
			{
				String str;
				Map mapSub = myEave.map();
				Map mapBom = mapSub.getMap("TSLBOM");
				sArEaveMat.append(mapBom.getString("Mat"));// type
				dArEaveArea.append(mapBom.getDouble("Area"));
				dArEaveAreaNet.append(mapBom.getDouble("AreaNet"));
				sArEavePosnum.append(myEave.posnum());	
				nArAreaType.append(sArAreaType.find(myEave.propString(6)));
				tslArea.append(myEave);
				
				// add rings to total roof shape
				if (myEave.propString(6) == sArAreaType[0])
					if (ppTotalRoof.area() < U(10))
						ppTotalRoof = PlaneProfile(mapBom.getPLine("pl"));
					else
						ppTotalRoof.joinRing(mapBom .getPLine("pl"),_kAdd);
				else
					if (ppTotalEave.area() < U(10))
						ppTotalEave= PlaneProfile(mapBom.getPLine("pl"));
					else
						ppTotalEave.joinRing(mapBom .getPLine("pl"),_kAdd);

			}
		}

	// order eaveareas
	for (int i = 0; i < sArEaveMat.length(); i++)
	{
		for (int j = 0; j < sArEaveMat.length()-1; j++)
		{
			String sComp1, sComp2;
			sComp1 = sArEaveMat[j] + nArAreaType[j];
			sComp2 = sArEaveMat[j+1] + nArAreaType[j+1];
			
			if (sComp1>sComp2)
			{
				String sTmp = sArEaveMat[j];
				sArEaveMat[j] = sArEaveMat[j+1];
				sArEaveMat[j+1] = sTmp ;
				
				sTmp = sArEavePosnum[j];
				sArEavePosnum[j] = sArEavePosnum[j+1];
				sArEavePosnum[j+1] = sTmp ;

				double dTmp = dArEaveArea[j];
				dArEaveArea[j] = dArEaveArea[j+1];
				dArEaveArea[j+1] = dTmp ;

				dTmp = dArEaveAreaNet[j];
				dArEaveAreaNet[j] = dArEaveAreaNet[j+1];
				dArEaveAreaNet[j+1] = dTmp ;
				
				int nTmp = nArAreaType[j];
				nArAreaType[j] = nArAreaType[j+1];
				nArAreaType[j+1] = nTmp ;
				
				TslInst tslTmp= tslArea[j];
				tslArea[j] = tslArea[j+1];
				tslArea[j+1] = tslTmp;		
			}
		}
	}	


// get max width of columns
	double dColWidth[0], dMaxWidth, dRowHeight = dp.textHeightForStyle("O", sDimStyle);
	String sArCol1[0], sArCol2[0], sArCol3[0],sArCol4[0],sArCol5[0],sArCol6[0];
	double dArCol3[0];
	int bIsHeader[0];
	TslInst tslCol[0];
	double dSum;
	
	// headers roofline
		sArCol1.append(T("|Length of Rooflines|") + " [" + sUnit + "]");
		sArCol2.append(T(""));		
		sArCol3.append(T(""));	
		sArCol4.append(T(""));
		sArCol5.append(T(""));
		sArCol6.append(T(""));
		dArCol3.append(0);
		tslCol.append(TslInst());
		bIsHeader.append(TRUE);

		sArCol1.append(T("|Name|"));
		sArCol2.append(T("|Pos|"));		
		sArCol3.append(T("|Length|"));
		sArCol4.append(T("|base angle|"));
		sArCol5.append(T("|hip/valley|"));
		sArCol6.append(T("|section|"));
		dArCol3.append(0);
		tslCol.append(TslInst());
		bIsHeader.append(TRUE);

	// add roofline data
		for (int i = 0; i < sArRooflineNames.length()-1; i++)
		{
			String sComp1, sComp2;
			sComp1 = sArRooflineNames[i] + sArRooflineHipAngle[i] + String(nBeamPosnum[i]);
			sComp2 = sArRooflineNames[i+1] + sArRooflineHipAngle[i+1] + String(nBeamPosnum[i+1]);

			if (sComp1 != sComp2)
			{
				//if (dSum == 0)
				//	dSum = dArRooflineLength[i];
				//else
					dSum += dArRooflineLength[i];
				sArCol1.append(sArRooflineNames[i]);
				sArCol2.append(sArRooflinePosnum[i]);
				String sLength;
				sLength.formatUnit(dSum/U(1,sUnit,nLUnit ), nLUnit , nDecimals);
				sArCol3.append(sLength);
				sArCol4.append(sArRooflineAngle[i]);
				sArCol5.append(sArRooflineHipAngle[i]);
				sArCol6.append("");
				tslCol.append(tslRL[i]);
				bIsHeader.append(0);
				dSum = 0;
			}
			else
				dSum = dSum + dArRooflineLength[i];	
				
			if (i == sArRooflineNames.length()-2)
			{
				dSum += dArRooflineLength[i+1];
				sArCol1.append(sArRooflineNames[i+1]);
				sArCol2.append(sArRooflinePosnum[i+1]);				
				String sLength;
				sLength.formatUnit(dSum/U(1,sUnit,nLUnit ), nLUnit , nDecimals);
				sArCol3.append(sLength);
				sArCol4.append(sArRooflineAngle[i+1]);
				sArCol5.append(sArRooflineHipAngle[i+1]);	
				sArCol6.append("");
				tslCol.append(tslRL[i+1]);			
				bIsHeader.append(0);	
			}		
		}
		
						
	// header eave/roof area
		if (sArEaveMat.length()> 0)
			if(nArAreaType[0] == 0)// roof area
			{
				sArCol1.append(sArAreaType[0] + " [" + sUnit + "²]");
				sArCol1.append(T("|Name|"));
				
			}
			else// eave area
			{
				sArCol1.append(sArAreaType[1] + " [" + sUnit + "²]");
				sArCol1.append(T("|Material|"));
			}		
		sArCol2.append(T(""));		
		sArCol3.append(T(""));	
		sArCol4.append(T(""));
		sArCol5.append(T(""));
		sArCol6.append(T(""));
		dArCol3.append(0);
		tslCol.append(TslInst());
		bIsHeader.append(TRUE);
		
		sArCol2.append(T(""));		
		sArCol3.append(T("|Brut|"));
		sArCol4.append(T("|Net|"));
		sArCol5.append(T("|Diff. Area|"));
		sArCol6.append(T(""));
		dArCol3.append(0);
		tslCol.append(TslInst());
		bIsHeader.append(TRUE);

	// determine the actual area type (roof or eave)
		int nActualType = -1;
		if (sArEaveMat.length()> 0) nActualType = nArAreaType[0];
		
	// add area data
		double dSumRoofArea,dSumRoofAreaNet,dSqrt;
		for (int i = 0; i < sArEaveMat.length()-1; i++)
		{
			String sComp1, sComp2;
			sComp1 = sArEaveMat[i] + nArAreaType[i];
			sComp2 = sArEaveMat[i+1] + nArAreaType[i+1];
	
			if (nArAreaType[i] == 0)
				sComp1 = sComp1 + tslArea[i].propString(4);	//name
			if (nArAreaType[i+1] == 0)
				sComp2 = sComp2 + tslArea[i+1].propString(4);	//name
			
			// single position output === roofarea
			if (nArAreaType[i] == 0)
			{
				dSumRoofArea += dArEaveArea[i];
				dSumRoofAreaNet += dArEaveAreaNet[i];
				sArCol1.append(tslArea[i].propString(4));	//name
				sArCol2.append("");								// posnum
				String sArea;
				
				dSqrt = U(1,"mm")/U(1,sUnit,nLUnit)*sqrt(dArEaveArea[i]);
				sArea.formatUnit(dSqrt*dSqrt , nLUnit , nDecimalsArea);
				sArCol3.append(sArea);
				
				dSqrt = U(1,"mm")/U(1,sUnit,nLUnit)*sqrt(dArEaveAreaNet[i]);
				sArea.formatUnit(dSqrt*dSqrt , nLUnit , nDecimalsArea);
				sArCol4.append(sArea);
				dSqrt = U(1,"mm")/U(1,sUnit,nLUnit)*sqrt((dArEaveArea[i]-dArEaveAreaNet[i]));
				sArea.formatUnit(dSqrt*dSqrt , nLUnit , nDecimalsArea);
				// suppress zeros
				if (sArea != "0")
					sArCol5.append(sArea);
				else
					sArCol5.append("");
				sArCol6.append("");
				tslCol.append(tslArea[i]);
				bIsHeader.append(FALSE);

			// sum roof area
				if (sComp1 != sComp2)
				{
					sArCol1.append(T("|total area|"));
					sArCol2.append("");
					String sArea;
					dSqrt = U(1,"mm")/U(1,sUnit,nLUnit)*sqrt(dSumRoofArea);
					sArea.formatUnit(dSqrt*dSqrt , nLUnit , nDecimalsArea);
					sArCol3.append(sArea);
					dSqrt = U(1,"mm")/U(1,sUnit,nLUnit)*sqrt(dSumRoofAreaNet);
					sArea.formatUnit(dSqrt*dSqrt , nLUnit , nDecimalsArea);
					sArCol4.append(sArea);
					sArCol5.append("");
					sArCol6.append("");
					tslCol.append(TslInst());
					bIsHeader.append(FALSE);				
				}	

				// 
				if (i == sArEaveMat.length()-2)
				{
					dSumRoofArea += dArEaveArea[i+1];
					dSumRoofAreaNet += dArEaveAreaNet[i+1];
					sArCol1.append(tslArea[i+1].propString(4));
					sArCol2.append("");	//sArCol2.append(sArEavePosnum[i+1]);				
					String sArea;
					dSqrt = U(1,"mm")/U(1,sUnit,nLUnit)*sqrt(dArEaveArea[i+1]);
					sArea.formatUnit(dSqrt*dSqrt , nLUnit , nDecimalsArea);	
					sArCol3.append(sArea);
					dSqrt = U(1,"mm")/U(1,sUnit,nLUnit)*sqrt(dArEaveAreaNet[i+1]);
					sArea.formatUnit(dSqrt*dSqrt , nLUnit , nDecimalsArea);					
					sArCol4.append(sArea);
					sArCol5.append("");
					sArCol6.append("");
					tslCol.append(tslArea[i+1]);
					bIsHeader.append(FALSE);
					
					
					// sum roof area
					if (sComp1 != sComp2)
					{
						sArCol1.append(T("|total area|"));
						sArCol2.append("");
						String sArea;
						dSqrt = U(1,"mm")/U(1,sUnit,nLUnit)*sqrt(dSumRoofArea);
						sArea.formatUnit(dSqrt*dSqrt , nLUnit , nDecimalsArea);		
						sArCol3.append(sArea);
						dSqrt = U(1,"mm")/U(1,sUnit,nLUnit)*sqrt(dSumRoofAreaNet);
						sArea.formatUnit(dSqrt*dSqrt , nLUnit , nDecimalsArea);						
						sArCol4.append(sArea);
						sArCol5.append("");
						sArCol6.append("");
						tslCol.append(TslInst());
						bIsHeader.append(FALSE);				
					}	
					
				}	
			
			
			

				
			// insert header for area type [1]
				if (nArAreaType[i] != nArAreaType[i+1])
				{
					sArCol1.append(sArAreaType[nArAreaType[i+1]] + " [" + sUnit + "²]");
					sArCol2.append(T(""));		
					sArCol3.append(T(""));	
					sArCol4.append(T(""));
					sArCol5.append(T(""));
					sArCol6.append(T(""));
					dArCol3.append(0);
					tslCol.append(TslInst());
					bIsHeader.append(TRUE);
		
					if (nArAreaType[i+1] == 0)
						sArCol1.append("");
					else
						sArCol1.append(T("|Material|"));
					sArCol2.append(T(""));		
					sArCol3.append(T("|Area|"));
					sArCol4.append(T(""));
					sArCol5.append(T(""));
					sArCol6.append(T(""));
					dArCol3.append(0);
					tslCol.append(TslInst());
					bIsHeader.append(TRUE);
				}	
			}// endif roofarea output
			
			
			else// eave areas
			{
				if (sComp1 != sComp2)
				{
					dSum += dArEaveArea[i];
					sArCol1.append(sArEaveMat[i]);
					sArCol2.append("");//sArCol2.append(sArEavePosnum[i]);
					String sArea;
					dSqrt = U(1,"mm")/U(1,sUnit,nLUnit)*sqrt(dSum);
					sArea.formatUnit(dSqrt*dSqrt , nLUnit , nDecimalsArea);		
					sArCol3.append(sArea);
					sArCol4.append("");
					sArCol5.append("");
					sArCol6.append("");
					tslCol.append(tslArea[i]);
					bIsHeader.append(0);
					dSum = 0;			
				}
				else
					dSum = dSum + dArEaveArea[i];	
				
				if (i == sArEaveMat.length()-2 || nArAreaType[i]==0)
				{
					dSum +=dArEaveArea[i+1];
					if (nArAreaType[i]==0)// type roof
						sArCol1.append(tslArea[i].propString(4));
					else
						sArCol1.append(sArEaveMat[i+1]);
					sArCol2.append("");	//sArCol2.append(sArEavePosnum[i+1]);				
					String sArea;
					dSqrt = U(1,"mm")/U(1,sUnit,nLUnit)*sqrt(dSum);
					sArea.formatUnit(dSqrt*dSqrt , nLUnit , nDecimalsArea);	
					sArCol3.append(sArea);
					sArCol4.append("");
					sArCol5.append("");
					sArCol6.append("");
					tslCol.append(tslArea[i+1]);
					bIsHeader.append(0);
				}					
			}// end eave areas
			
			
	
		}		
				
	U(1,"mm");
	// max width column 0, don't take absolute header		
		for (int i = 1; i < sArCol1.length(); i++)
		{
			double dMyWidth = dp.textLengthForStyle(sArCol1[i], sDimStyle);
			if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth;
		}
		dColWidth.append(dMaxWidth + dRowHeight);

	// max width column 1	
		dMaxWidth =0;
		for (int i = 1; i < sArCol2.length(); i++)
		{
			double dMyWidth = dp.textLengthForStyle(sArCol2[i], sDimStyle);
			if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth;
		}
		dColWidth.append(dMaxWidth + dRowHeight);
		
	// max width column 2	
		dMaxWidth =0;	
		for (int i = 1; i < sArCol3.length(); i++)
		{
			double dMyWidth = dp.textLengthForStyle(sArCol3[i], sDimStyle);
			if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth;
		}
		dColWidth.append(dMaxWidth + dRowHeight);

	// max width column 3	
		dMaxWidth =0;	
		for (int i = 1; i < sArCol4.length(); i++)
		{
			double dMyWidth = dp.textLengthForStyle(sArCol4[i], sDimStyle);
			if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth;
		}
		dColWidth.append(dMaxWidth + dRowHeight);

	// max width column 4	
		dMaxWidth =0;	
		for (int i = 1; i < sArCol5.length(); i++)
		{
			double dMyWidth = dp.textLengthForStyle(sArCol5[i], sDimStyle);
			if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth;
		}
		dColWidth.append(dMaxWidth + dRowHeight);

	// max width column 5	
		dMaxWidth =U(300);	
		for (int i = 1; i < sArCol6.length(); i++)
		{
			double dMyWidth = dp.textLengthForStyle(sArCol6[i], sDimStyle);
			if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth;
		}
		
		// complete roof
		LineSeg lsPP = ppTotalRoof.extentInDir(_XW);
		double dHeight = abs(_YW.dotProduct(lsPP.ptStart()-lsPP.ptEnd()));
		double dScale;
		if (dHeight > 0)
			dScale = U(300) / dHeight ;
					
		// max width from roofplane _XW size
		double dMyWidth = abs(_XW.dotProduct(lsPP.ptStart()-lsPP.ptEnd())) * dScale;
		if (dMyWidth > dMaxWidth)	dMaxWidth = dMyWidth;
		
		dColWidth.append(dMaxWidth + dRowHeight);

// START DRAWING TABLE______________________________________________________________________________________________
	Point3d ptRef;
	double dRefOffset;
	Vector3d vxTxtOff = -_XW * 0.2 * dRowHeight;
	// draw row col 5
	// draw this row first to collect dynamic row height
	double dRowH[0];
	for (int i = 0; i < dColWidth.length(); i++)
		dRefOffset += dColWidth[i];
	ptRef = _Pt0 + _XW * dRefOffset;								ptRef.vis(5);
	
	PLine plHor(ptRef, ptRef - _XW * dRefOffset);
	dp.draw(plHor);

	Point3d ptRefOld;
	for (int i = 0; i < sArCol6.length(); i++)
	{
		ptRefOld = ptRef;
		String sScript = tslCol[i].scriptName();
		sScript.makeUpper();
		// draw header
		//reportNotice("\ndraw line " + i + ", header:" + bIsHeader[i]);
		if (bIsHeader[i]) 
		{
			dp.draw(sArCol6[i],ptRef - _XW * 0.5 * dColWidth[5],  _XW, _YW, 0,-1.8);
			ptRef.transformBy(-_YW * dRowHeight * 2);				ptRef.vis(i);
			dRowH.append(dRowHeight * 1.5);
			PLine plHor(ptRef, ptRef - _XW * dRefOffset);
			//dp.color(myCol);
			dp.draw(plHor);
		}
		// draw data
		else
		{
			dRowH.append(dRowHeight);
			double dShopTxtHeight = dpShop.textHeightForStyle("O",sDimStyleShop);
		// add beam related graphics	
			//get the beam
			Beam bm[0];
			bm = tslCol[i].beam();
			if (bm.length() > 0)
			{
				
				PlaneProfile pp = bm[0].realBody().shadowProfile(Plane(bm[0].ptCen(),bm[0].vecX()));
				LineSeg lsPP = pp.extentInDir(bm[0].vecZ());

				double dNewHeight = abs(bm[0].vecZ().dotProduct(lsPP.ptStart()-lsPP.ptEnd()))
					+ 2 * dShopTxtHeight ;
				if (dNewHeight  > dRowH[i])
					dRowH[i]= dNewHeight ;
				Point3d ptCenDraw = ptRef - _XW * 0.5 * dColWidth[5] - _YW * (0.5 * dRowH[i] + dShopTxtHeight);	ptCenDraw.vis(222);

			
				CoordSys cs;
				cs.setToAlignCoordSys(bm[0].ptCen(), bm[0].vecX(),bm[0].vecY(),bm[0].vecZ(),ptCenDraw, _ZW,_XW,_YW);
				pp.transformBy(cs);

				dpShop.color(bm[0].color());
				dpShop.draw(pp);
				dpShop.color(nColorTable);
					
				// get dim points
				PLine pl[] = pp.allRings();
				if (pl.length() > 0)
				{
					DimLine dlHor(ptRef - _YW * 1.5 * dShopTxtHeight , _XW, _YW);
					DimLine dlVer(ptRef - _XW * 1.5 * dShopTxtHeight , _YW, -_XW);
					Point3d pts[] = pl[0].vertexPoints(true);
					Dim dimHor(dlHor,"<>","<>",_kDimPerp);
					Dim dimVer(dlVer,"<>","<>",_kDimDelta);
					dimVer.setDeltaOnTop(FALSE);
					for (int p = 0; p < pts.length(); p++)
					{
						dimHor.append(pts[p]);
						if (_YW.dotProduct(ptCenDraw-pts[p])<0)
							dimVer.append(pts[p]);
					}
					dpShop.draw(dimHor);	
					dpShop.draw(dimVer);	
				}// end valid pl
			}// end valid beam
		// add area related graphics
			else if (sScript == "HSBRP_EAVEAREA")
			{
				

				double dNewHeight = U(300)	+ dShopTxtHeight ;
				if (dNewHeight  > dRowH[i])
					dRowH[i]= dNewHeight ;
				Point3d ptCenDraw = ptRef - _XW * 0.5 * dColWidth[5] - _YW * (0.5 * dRowH[i]);	ptCenDraw.vis(222);
		
				CoordSys cs;
				cs.setToAlignCoordSys(lsPP.ptMid(), _XW,_YW,_ZW,ptCenDraw, _XW * dScale,_YW * dScale,_ZW * dScale);
				PlaneProfile pp = ppTotalRoof;
				pp.transformBy(cs);		
				dpShop.color(nColorTable);		
				dpShop.draw(pp);
				
				// single roofplane
				if (tslCol[i].propString(6) == sArAreaType[0])
				{
					
					Map mapSub = tslCol[i].map();
					Map mapBom = mapSub.getMap("TSLBOM");
					PLine plSingle = mapBom.getPLine("pl");
					pp = PlaneProfile(plSingle);
					
					// subtract openings from hatch area
					for (int m = 0; m < mapSub.length(); m++)
					{
						String sToken = mapSub.keyAt(m);
						if (sToken.left(5) == "plSub")
							pp.subtractProfile(PlaneProfile(mapSub.getPLine(m)));
					}
					
					
				
					dpShop.color(nColor2);
				}
				// eave area
				else
				{
					pp = ppTotalEave;
					pp.subtractProfile(PlaneProfile(plOl));
					dpShop.color(nColor1);
				}
				pp.transformBy(cs);	
				dpShop.draw(pp,_kDrawFilled);
				dpShop.color(nColorTable);
			
			}	
			PLine plHor(ptRef, ptRef - _XW * dRefOffset);
			dp.draw(plHor);
			ptRef.transformBy(-_YW * (dRowH[i] + dRowHeight * 0.4));	
			plHor = PLine(ptRef, ptRef - _XW * dRefOffset);
			dp.draw(plHor);
			ptRef.vis(i);
		}// else: not header
		PLine plVer(ptRef,ptRefOld );//ptRef + _YW * _YW.dotProduct(_Pt0 - ptRef)
		dp.draw(plVer);
		
	}// next i
	
	plHor = PLine (ptRef, ptRef - _XW * dRefOffset);
	dp.draw(plHor);	
	// end column 5

								
	// draw rows col 1
		dRefOffset = 0;
		ptRef = _Pt0 + _XW * dRefOffset;					ptRef.vis(0);
		ptRefOld = ptRef;
		for (int i = 0; i < sArCol1.length(); i++)
		{
			
			if (bIsHeader[i]) 
			{
				dp.draw(sArCol1[i],ptRef - vxTxtOff ,  _XW, _YW, 1,-1.8);
				ptRef.transformBy(-_YW * (dRowH[i] + dRowHeight * 0.5));
			}
			else
			{
				dp.draw("  " + sArCol1[i],ptRef - vxTxtOff ,  _XW, _YW, 1,-1.3);
				ptRef.transformBy(-_YW * (dRowH[i] + dRowHeight * 0.4));		
			}
			ptRef.vis(i);
			PLine plVer(ptRef,ptRefOld );//ptRef + _YW * _YW.dotProduct(_Pt0 - ptRef)
			dp.draw(plVer);
		}
		//plVer = PLine(ptRef, ptRef + _YW * _YW.dotProduct(_Pt0 - ptRef));
		//dp.draw(plVer);

		

	// draw rows col 2
		dRefOffset = dColWidth[0] + dColWidth[1];
		ptRef = _Pt0 + _XW * dRefOffset;					ptRef.vis(1);	
			
		for (int i = 0; i < sArCol2.length(); i++)
		{
			
			if (bIsHeader[i]) 
			{
				dp.draw(sArCol2[i],ptRef + vxTxtOff ,  _XW, _YW, -1.1,-1.8);
				ptRef.transformBy(-_YW * (dRowH[i] + dRowHeight * 0.5));
				if (i>0 && !bIsHeader[i-1] || i == 0)ptRefOld = ptRef;		
			}
			else
			{
				dp.draw(sArCol2[i],ptRef + vxTxtOff ,  _XW, _YW, -1.3,-1.3);
				ptRef.transformBy(-_YW * (dRowH[i] + dRowHeight * 0.4));		
			}
			PLine plVer(ptRef,ptRefOld );//ptRef + _YW * _YW.dotProduct(_Pt0 - ptRef)
			dp.draw(plVer);
	
			ptRef.vis(i);	
								
		}
	
		
	// draw rows col 3
		dRefOffset += dColWidth[2];
		ptRef = _Pt0 + _XW * dRefOffset;					ptRef.vis(2);
		for (int i = 0; i < sArCol3.length(); i++)
		{
			if (bIsHeader[i]) 
			{
				dp.draw(sArCol3[i],ptRef + vxTxtOff ,  _XW, _YW, -1.1,-1.8);
				ptRef.transformBy(-_YW * (dRowH[i] + dRowHeight * 0.5));
				if (i>0 && !bIsHeader[i-1] || i == 0)ptRefOld = ptRef;
			}
			else
			{
				dp.draw(sArCol3[i],ptRef + vxTxtOff ,  _XW, _YW, -1.3,-1.3);
				ptRef.transformBy(-_YW * (dRowH[i] + dRowHeight * 0.4));		
			}
			PLine plVer(ptRef,ptRefOld );//ptRef + _YW * _YW.dotProduct(_Pt0 - ptRef)
			dp.draw(plVer);
			ptRef.vis(i);
		}
		//plVer = PLine(ptRef, ptRef + _YW * _YW.dotProduct(_Pt0 - ptRef));
		//dp.draw(plVer);
		
	// draw rows col 4
		dRefOffset += dColWidth[3];
		ptRef = _Pt0 + _XW * dRefOffset;					ptRef.vis(3);
		for (int i = 0; i < sArCol4.length(); i++)
		{
			if (bIsHeader[i]) 
			{
				dp.draw(sArCol4[i],ptRef + vxTxtOff ,  _XW, _YW, -1.1,-1.8);
				ptRef.transformBy(-_YW * (dRowH[i] + dRowHeight * 0.5));
				if (i>0 && !bIsHeader[i-1] || i == 0)ptRefOld = ptRef;
			}
			else
			{
				dp.draw(sArCol4[i],ptRef + vxTxtOff ,  _XW, _YW, -1.3,-1.3);
				ptRef.transformBy(-_YW * (dRowH[i] + dRowHeight * 0.4));		
			}
			PLine plVer(ptRef,ptRefOld );//ptRef + _YW * _YW.dotProduct(_Pt0 - ptRef)
			dp.draw(plVer);			
			ptRef.vis(i);				
		}
		//plVer = PLine(ptRef, ptRef + _YW * _YW.dotProduct(_Pt0 - ptRef));
		//dp.draw(plVer);	
		
	// draw rows col 5
		dRefOffset += dColWidth[4];
		ptRef = _Pt0 + _XW * dRefOffset;					ptRef.vis(4);
		for (int i = 0; i < sArCol5.length(); i++)
		{
			if (bIsHeader[i]) 
			{
				dp.draw(sArCol5[i],ptRef + vxTxtOff ,  _XW, _YW, -1.1,-1.8);
				ptRef.transformBy(-_YW * (dRowH[i] + dRowHeight * 0.5));
				if (i>0 && !bIsHeader[i-1] || i == 0)ptRefOld = ptRef;
			}
			else
			{
				dp.draw(sArCol5[i],ptRef + vxTxtOff ,  _XW, _YW, -1.3,-1.3);
				ptRef.transformBy(-_YW * (dRowH[i] + dRowHeight * 0.4));		
			}	
			PLine plVer(ptRef,ptRefOld );//ptRef + _YW * _YW.dotProduct(_Pt0 - ptRef)
			dp.draw(plVer);			
			ptRef.vis(i);	
		}
		//plVer = PLine(ptRef, ptRef + _YW * _YW.dotProduct(_Pt0 - ptRef));
		//dp.draw(plVer);	



	
// end BOM

// set dependencies
	for (int i = 0; i < _Entity.length();i++)
		setDependencyOnEntity(_Entity[i]);













#End
#BeginThumbnail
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
J`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#__9
`





#End
