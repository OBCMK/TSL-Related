#Version 8
#BeginDescription
/// Version 2.0   25.05.2009   th@hsbCAD.de

DE
erzeugt Blockverkämmungen aus Mehrfachbearbeitungen
es können beliebig viele TSL's zur kombinierten Anwendung an einer
Verkämmung definiert werden. Die Eigenschaftsdefinition dieser TSL's
erfolgt über frei definierbare Katalogeinträge

****HINWEIS***
Jedes TSL, welches über hsbLogNotch ausgeführt werden soll
muß mindestens einmal manuell eingefügt werden, um den Inhalt der Datei
<hsbCompany>\tsl\catalog\hsbLogNotchModes.xml zu aktualisieren. Bei Mehr-
platzbetrieb, kann diese Datei auf die einzelnen Arbeitsplätze kopiert werden.

EN
generates log notches by multiple tsl's
you can define a unlimited set of tsl's to perform a log notch. the properties
of each individual tsl are controlled via catalog entries of the related tsl

*** NOTE ***
Every TSL which will be inserted by the tsl hsbLogNotch needs to be inserted
once manually to a drawing which refers to the same company folder in order
to update the file '<hsbCompany>\tsl\catalog\hsbLogNotchModes.xml'.
In a multi user environment this file can be distributed or copied to every workstation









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
/// <remark Lang=de>
/// erzeugt Blockverkämmungen aus Mehrfachbearbeitungen
/// es können beliebig viele TSL's zur kombinierten Anwendung an einer
/// Verkämmung definiert werden. Die Eigenschaftsdefinition dieser TSL's
/// erfolgt über frei definierbare Katalogeinträge
/// 
/// Jedes TSL, welches über hsbLogNotch ausgeführt werden soll
/// muß mindestens einmal manuell eingefügt werden, um den Inhalt der Datei
/// <hsbCompany>\tsl\catalog\hsbLogNotchModes.xml zu aktualisieren. Bei Mehr-
/// platzbetrieb, kann diese Datei auf die einzelnen Arbeitsplätze kopiert werden.
/// </remark>

/// <remark Lang=en>
/// generates log notches by multiple tsl's
/// you can define a unlimited set of tsl's to perform a log notch. the properties
/// of each individual tsl are controlled via catalog entries of the related tsl
/// 
/// *** NOTE ***
/// Every TSL which will be inserted by the tsl hsbLogNotch needs to be inserted
/// once manually to a drawing which refers to the same company folder in order
/// to update the file '<hsbCompany>\tsl\catalog\hsbLogNotchModes.xml'.
/// In a multi user environment this file can be distributed or copied to every workstation
/// </remark>


/// History
/// Version 2.0   25.05.2009   th@hsbCAD.de
/// Translation issue fixed
/// Version 1.9   24.07.2008   th@hsbCAD.de
/// DE Einfügeverhalten bei geteilten Bohlen in der Verbindug verbessert (hsbRoundWoodMill u.ä.)
/// EN Insertion behaviour for splitted beams in the notch enhanced  (hsbRoundWoodMill and similar)
/// Version 1.8   24.07.2008   th@hsbCAD.de
/// DE Einfügeverhalten bei geteilten Bohlen in der Verbindug verbessert
/// EN Insertion behaviour for splitted beams in the notch enhanced
/// Version 1.7   18.06.2008   th@hsbCAD.de
/// DE Einfügemodus 'Stab' deaktiviert
/// EN insertion mode 'beam' deactivated
/// Version 1.6   05.06.2008   th@hsbCAD.de
/// EN bugFix rule beam above/below
/// DE bugFix Regel unterer/oberer Bohle
/// Version 1.5   27.05.2008   th@hsbCAD.de
/// EN   new rule beam with beam above/below
/// DE   neuer Regeltyp Bohle mit unterer/oberer Bohle
/// Version 1.4   24.04.2008   th@hsbCAD.de
/// Version 1.3   24.04.2008   th@hsbCAD.de
/// DE bugFix geteilte Bohlen
/// EN bugFix splitted logs
/// Version 1.2   17.04.2008   th@hsbCAD.de
/// DE
/// bugFix Mehrfach-Einfügung
/// EN bugFix multiple generation
/// Version 1.1   17.04.2008   th@hsbCAD.de
/// Version 1.0   11.04.2008   th@hsbCAD.de


// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	String sDesc = T("|Separate multiple entries by|") + " ';'";
	
	PropString sType(1, "", T("|Notch TSL|"));
	sType.setDescription(sDesc);
	PropString sCatalog(2, T("|Default|"), T("|Catalog Entry|"));
	sCatalog.setDescription(sDesc);
	PropDouble dStartHeight(0,U(0), T("|Start at Height|"));
	dStartHeight.setDescription(T("|Logs intersecting this start height will be taken for connection|"));	
	PropDouble dEndHeight(1,U(0), T("End at Height") + " " + T("(0 = full height)"));
	dEndHeight.setDescription(T("|Logs intersecting this end height will be taken for connection|"));	
	PropInt nColor(0, 37, T("|Color|"));
	nColor.setDescription(T("|Color of the log/log connection symbol|"));	
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));
		


// get creation mode from xml file
	// read the creation mode of valid tsl's in company/tsl/catalog
	String sPath = _kPathHsbCompany + "\\TSL\\Catalog\\hsbLogNotchModes.xml";
	Map mapMode;
	mapMode.readFromXmlFile(sPath);
	
	// store the map global, use global if no file
	Map mapCreationMode= _Map.getMap("creationModes");
	for (int i = 0; i < mapMode.length(); i++)
		if (mapMode.hasInt(i)) mapCreationMode.setInt(mapMode.keyAt(i), mapMode.getInt(i));	
	_Map.setMap("creationModes", mapCreationMode);	
	// Modes
		// 0 = Elements
		// 1 = beams per each element
		// 2 = beam / beam
		// 3 = beam / beam reverse
		// 4 = each beam single
		// 5 = each beam single with opposite element
		// 6 = each beam with the beam above of the opposite element


	
// on insert
	if (_bOnInsert)
	{
		String sMsg = T("|Select 2 walls|");
		ElementLog elLog[0];
		while (_Beam.length()<2 && _Element.length()<2)
		{
			PrEntity ssE(sMsg , ElementLog());
			//ssE.addAllowedClass(Beam());			
	  		if (ssE.go()){
				Entity ents[0];
	    		ents = ssE.set();
				for (int i = 0; i < ents.length(); i++){
				// append only elements if first entity is of type element
					if (ents[i].bIsKindOf(ElementLog()) && _Beam.length() < 1)
					{
						ElementLog el =(ElementLog)ents[i];
						if (_Element.find(el)<0)
						{
							_Element.append(el);
							elLog.append(el);
							sMsg = T("|Select other element|");		
						}
						else
							sMsg = T("|Invalid selection.|") + " " + T("|Select other element|");
						 
					}
				// append only beams if first entity is of type beam
					else if(ents[i].bIsKindOf(Beam()) && _Element.length() < 1)
					{
						Beam bm =(Beam)ents[i];
						// get elementlog from beam
						Element el = bm.element();
						ElementLog elLogTemp = (ElementLog)el;
						
						if (_Beam.find(bm)<0 && elLog.find(elLogTemp)<0)
						{
							elLog.append(elLogTemp);	
							_Beam.append(bm);
							sMsg = T("|Select other beam|");		
						}							
						else
							sMsg = T("|Invalid selection.|") + " " + T("|Select other beam|");						
					}
				}// next i
			}// endif go()	
		}// do loop
		
		
	// the mode
		int nMode;//0=element, 1=beam	

	// check if this script is already attached to a connection		
		Entity ents[0];
		String sScriptName, sInstName;
		sScriptName = scriptName();
		sScriptName.makeUpper();
		TslInst tslList[0];
		if (_Element.length() > 1)
		{
			nMode = 0;
			tslList =  elLog[0].tslInstAttached();
		}
		else if (_Beam.length() > 1)
		{
			nMode = 1;
			Entity entTools[] = _Beam[0].eToolsConnected();
			for (int t = 0; t < entTools.length(); t++)  
				if (entTools[t].bIsKindOf(TslInst()))
					tslList.append((TslInst)entTools[t]);	
		}					

		// collect all entities or beams from the tsl instances
		for (int t = 0; t < tslList.length(); t++)
		{
			sInstName = tslList[t].scriptName();
			sInstName.makeUpper();
			if (sInstName == sScriptName && nMode==0)
				ents.append(tslList[t].entity());
			else if (sInstName == sScriptName && nMode==1)
			{
				Beam bm[] =  tslList[t].beam();
				for (int t = 0; t < bm.length(); t++) 
					ents.append((Entity)bm[t]);
			}
		}// next t

		// check if the instance is already attached
		int bErr = false;
		if (nMode==0)	
		{
			if(ents.find(_Element[0])>-1 && ents.find(_Element[1])>-1)		bErr = true;
		}
		else if (nMode==1)	
		{	
			int nFound0, nFound1;
			nFound0 = ents.find(_Beam[0]);
			nFound1 = ents.find(_Beam[1]);
			// if the beams are found in the same sequence the tsl is already linked
			if (nFound0 == 0 && nFound1 == 1)				bErr = true;
		}
		
		// notify user
		if (bErr)
		{
			reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("Incorrect user input.") + "\n" + 
			T("An instance of this tsl is already attached to this connection.") + "\n" + 
			T("Tsl will be deleted.") + "\n" +
			"*****************************************************************");
			eraseInstance();
			return;
		}
	// end already attached

		showDialog(T("|_Default|")); 
		return;
	}	
//end on insert________________________________________________________________________________
//_______________________________________________________________________________________________

// log elements
	ElementLog elLog[0];

// build arrays
	String sArType[0], sArCatalog[0];
	String sList;
	sList = sType;
	for (int i = 0; i < 2; i++)// separate all props
	{
		int nCnt;
		while (sList.length()>0 || sList.find(";",0)>-1)
		{
			String sToken = sList.token(0);	
			sToken.trimLeft();
			sToken.trimRight();		
			//sToken.makeUpper();
			//double dToken = sToken.atof();
			//int nToken = sToken.atoi();
			if (i==0)					sArType.append(sToken);
			else if (i==1)			sArCatalog.append(sToken);
			int x = sList.find(";",0);
			sList.delete(0,x+1);
			sList.trimLeft();	
			if (x==-1)
				sList = "";	
			
			nCnt++;
		}
		if (i == 0)	sList = sCatalog;
	}	

// the display text
	String sKey[0],sVal[0], sTmp;
	
// set catalog array to same length as type and append default for invalid entries
	sArCatalog.setLength(sArType.length());
	for (int i = 0; i < sArType.length(); i++)	
	{
		if (sArCatalog[i] == "")
			sArCatalog[i] = T("|Default|");
		sKey.append(T("|Type|"));	 sVal.append(sArType[i]);
		sKey.append(T("|Catalog|"));	 sVal.append(sArCatalog[i]);	
			
	}
	sKey.append(T("|Start|"));	 	sTmp.formatUnit(dStartHeight, sDimStyle)	;	sVal.append(sTmp);			
	sKey.append(T("|End|"));	 	sTmp.formatUnit(dEndHeight, sDimStyle)	;	sVal.append(sTmp);	


	
// detect mode and collect log elements
	int nMode;
	if (_Element.length() > 1)
	{
		nMode = 0;
		for (int i = 0; i<_Element.length();i++)
		{
			Element elTmp = _Element[i];
			elLog.append((ElementLog)elTmp);		
		}
		
	}
	else if(_Beam.length() > 1)
	{
		nMode = 1;
		for (int i = 0; i<_Beam.length();i++)
		{
			Element elTmp = _Beam[i].element();
			elLog.append((ElementLog)elTmp);		
		}	
	}
	else
	{
		eraseInstance();
		return;
	}	


	
// UI display
	Display dp(nColor);	
	dp.textHeight(5);			


// element mode
	if (nMode==0)
	{
	// declare standards
		Element el[0];
		el = _Element;
		Point3d ptOrg[0];
		Point3d ptMid[0];
		Vector3d vx[0],vy[0],vz[0];
		double dH[0],dW[0];
		for (int i=0; i<el.length(); i++)
		{
			ptOrg.append(el[i].ptOrg());	
			vx.append(el[i].vecX());		vx[i].vis(ptOrg[i], 1);
			vy.append(el[i].vecY());		vy[i].vis(ptOrg[i], 3);
			vz.append(el[i].vecZ());		vz[i].vis(ptOrg[i], 150);	
			dH.append(el[i].dBeamHeight());
			dW.append(el[i].dBeamWidth());
			Point3d ptOl[] = el[i].plOutlineWall().vertexPoints(TRUE);
			Point3d ptOlMid;
			ptOlMid.setToAverage(ptOl);
			ptMid.append(ptOlMid);			ptMid[i].vis(i);
			assignToElementGroup(el[i], FALSE,0, 'E');
			if (_Entity.find(el[i])<0)
				_Entity.append(el[i]);
			setDependencyOnEntity(_Entity[i]);
		}	
		
	// get origin connecting vectors			
		_Pt0 = Line(ptOrg[0]-vz[0]*.5*dW[0],vx[0]).intersect(Plane(ptOrg[1], vz[1]),-.5*dW[1]);
		_Pt0.vis(1);
		Vector3d vxC[0];
		for (int i=0; i<el.length(); i++)
		{
			ptMid[i] = ptMid[i] - vz[i]*vz[i].dotProduct(_Pt0-ptMid[i]);
			vxC.append(_Pt0-ptMid[i]);
			vxC[i].normalize();
			vxC[i].vis(ptMid[i],i);	
		}		
	
	// get intersection pline
		PlaneProfile pp(el[0].plOutlineWall());
		pp.intersectWith(PlaneProfile (el[1].plOutlineWall()));
		if (pp.area() < U(1)*U(1))
		{
			reportNotice("\n" + T("|Elements do not intersect.|"));
			eraseInstance();
			return;	
		}
		pp.shrink(-U(1));
		PLine plRings[] = pp.allRings();

	


	// intersection body
		PLine plInt;
		if (plRings.length()>0)
			plInt = plRings[0];
		else
			plInt.createRectangle(LineSeg(_Pt0 - 0.5*(vx[0]+vz[0])*dW[0],_Pt0 + 0.5*(vx[0]+vz[0])*dW[0] ), vx[0], vz[0]);
		double dIntLength = abs(dEndHeight-dStartHeight);
		if (dIntLength <= 0)	dIntLength = U(20000);
		Body bdInt(plInt, vy[0] * dIntLength, 1);
		bdInt.transformBy(vy[0]*dStartHeight);		
		bdInt.vis(3);	
		
	// intersect with wall bodies
		for (int i = 0; i < el.length();i++)
		{
			LineSeg lsEl = el[i].segmentMinMax();
			Body bdEl(lsEl.ptMid(), vx[i], vy[i], vz[i], 
				abs(vx[i].dotProduct(lsEl.ptStart()-lsEl.ptEnd())),
				abs(vy[i].dotProduct(lsEl.ptStart()-lsEl.ptEnd())),
				abs(vz[i].dotProduct(lsEl.ptStart()-lsEl.ptEnd())),
				0,0,0);
			bdEl.vis(5);
			bdInt.intersectWith(bdEl);
		}
		bdInt.vis(2);	
		dIntLength = bdInt.lengthInDirection(vy[0]);	
		
	// collect all beams
		Beam bmAll0[0], bmAll1[0];
		bmAll0 = el[0].beam();
		bmAll1 = el[1].beam();	
		bmAll0 = vy[0].filterBeamsPerpendicularSort(bmAll0);
		bmAll1 = vy[1].filterBeamsPerpendicularSort(bmAll1);
		//bmAll0 = vxC[0].filterBeamsParallelUnique(bmAll0);
		//bmAll1 = vxC[1].filterBeamsParallelUnique(bmAll1);
		
	// collect valid beams	
		Beam bm0[0], bm1[0];
		for (int i = 0; i < bmAll0.length(); i++){
			
			if (bdInt.hasIntersection(bmAll0[i].envelopeBody())){
				bm0.append(bmAll0[i]);
				bmAll0[i].realBody().vis(3);
			}		
		}
		for (int i = 0; i < bmAll1.length(); i++){
			if (bdInt.hasIntersection(bmAll1[i].envelopeBody())){
				bm1.append(bmAll1[i]);			
			}		
		}	

	// draw symbol
		int nShow = true;
		if (bm0.length()>1 && bm1.length()>1)
			nShow = false;
		if (nShow==true)
		{
			dp.draw(pp);

		// draw the info
			double dTxtH = dW[0] / (sKey.length()+4);
			dp.textHeight(dW[0] / (sKey.length()+6));
			Point3d ptTxt = _Pt0 - vz[0]*0.5 * (sKey.length()-1) * dTxtH  ;
			for (int i = 0; i < sKey.length();i++)
			{
				dp.draw(sKey[i] + ": " + sVal[i], ptTxt, vx[0], vz[0],0,0,_kDevice)	;
				ptTxt.transformBy(vz[0] * 1.1*dTxtH );	
			}
		}
		else
		{
			PLine plCirc;
			plCirc.createCircle(_Pt0,vy[0], U(10));	
			dp.draw(plCirc);
			
		}
		
	// on element constructed
		if ((bm0.length()>0&&bm1.length()>0) && (_bOnElementConstructed || _bOnDbCreated))
		{		
		// compose an ordered array of all connecting beams
			Beam bmC[0];
			bmC= bm0;
			bmC.append(bm1);
			bmC= vy[0].filterBeamsPerpendicularSort(bmC);
			reportMessage("\n" + bmC.length() + " are filtered, " + sArType.length() + " entries are listed" + _ThisInst);
		// declare tsl props
			TslInst tsl;			
			Vector3d vxTsl = vx[0];
			Vector3d vyTsl = vy[0];			
			int nProps[0];
			double dProps[0];
			String sProps[0];	
			Map mapTsl;	
			Beam arBm[2];
			Entity arEnts[0];
			Point3d arPt[1];			
			
			mapTsl.setDouble("startHeight", dStartHeight);		
			mapTsl.setDouble("endHeight", dEndHeight);	
			mapTsl.setInt("color", nColor);	
			mapTsl.setString("dimStyle", sDimStyle);	
									
		// loop all tsl entries
			for (int t = 0; t < sArType.length(); t++)
			{	
				String sScriptName = sArType[t]; // name of the script
				mapTsl.setString("catalog", sArCatalog[t]);
				mapTsl.setDouble("NotchIntersectionLength", dIntLength);

			// get creation mode from map	
				int nCreationMode = -1;
				if(_Map.getMap("creationModes").hasInt(sScriptName))
					nCreationMode  = _Map.getMap("creationModes").getInt(sScriptName);

				if (nCreationMode<0)
				{
					reportNotice("\n"+sScriptName + " " + T("|cannot be executed.|") +"\n" +T("|This can have the following reasons|") + ":" + "\n" +
					"   1) " + T("The name of the TSL is not spelled correct|") + "\n"+
					"   2) " + T("The TSL was not inserted manually once to update the list of recognized TSL's|") + "\n"+
					"   3) " + T("The TSL is not designed to be used with|") + " " + scriptName());		
				}		
				else
					reportMessage("\n"+sScriptName + " " + T("|created with mode|") +" " + nCreationMode);				
			// insert connecting tsl's in different modes
				// 0 = Elements
				// 1 = beams per each element
				// 2 = beam / beam
				// 3 = beam / beam reverse
				// 4 = each beam single
				// 5 = each beam single with opposite element
				// 6 = each beam with the beam above of the opposite element		
					
			// the tsl will be inserted beams per element. the tsl will require min 1 beam, 
				if (nCreationMode == 0)
				{
					vxTsl = _XW;	
					vyTsl = _YW;
					arEnts.setLength(0);
					arBm.setLength(0);
					for (int i = 0; i < el.length(); i++)
						arEnts.append(el[i]);	
					tsl.dbCreate(sScriptName, vxTsl,vyTsl,arBm, arEnts,arPt,
						nProps, dProps,sProps, _kModelSpace, mapTsl );	
				} 
				else if (nCreationMode == 1 && bm0.length()>0 && bm1.length()>0) 
				{
					arPt[0] = _Pt0 + vy[0]* dStartHeight;		
					arBm.setLength(0);
					arBm = bm0;
					for (int i = 0; i < 2; i++)
					{
						vxTsl = vxC[i];	
						vyTsl = vy[i];
						tsl.dbCreate(sScriptName, vxTsl,vyTsl,arBm, arEnts,arPt,
								nProps, dProps,sProps, _kModelSpace, mapTsl );					
						arBm = bm1;
					}
				}
			// the tsl will be inserted beam/beam. the tsl will require two beams, 
			// where each beam connects is the tool for the one above 
				else if (nCreationMode == 2)
				{
					for (int i = 0; i < bmC.length()-1; i++)
					{
						arBm.setLength(2);
						// get element XY from beam element
						Element elBm = bmC[i].element();
						if (elBm.bIsValid())
						{
							vxTsl = elBm.vecX();	
							vyTsl = elBm.vecY();
						}
						
						arBm[0] = bmC[i];
						mapTsl.setEntity("bm0", arBm[0]);		
										
					// if the sorted beams are parallel it means that they are split in the notch and check if above exists
						if (!bmC[i].vecX().isParallelTo(bmC[i+1].vecX()))
						{
							arBm[1] = bmC[i+1];
							mapTsl.setEntity("bm1", arBm[1]);
							
						}
						else if (bmC[i].vecX().isParallelTo(bmC[i+1].vecX()) && i+2 < bmC.length())
						{
							// link to very next one
							arBm[1] = bmC[i+2];
							mapTsl.setEntity("bm1", arBm[1]);
						}
						
					// create connection			
						if (arBm[0].bIsValid() && arBm[1].bIsValid())
						{
							tsl.dbCreate(sScriptName, vxTsl,vyTsl,arBm, arEnts,arPt,
								nProps, dProps,sProps, _kModelSpace, mapTsl );
							//arBm.swap(0,1);
							//tsl.dbCreate(sScriptName, vxTsl,vyTsl,arBm, arEnts,arPt,
							//	nProps, dProps,sProps, _kModelSpace, mapTsl ); 						
						}	
					// duplicate connection if upper beam is splitted
						if (i+2 < bmC.length())
							if (bmC[i+1].vecX().isParallelTo(bmC[i+2].vecX()))
							{
								arBm[1] = bmC[i+2];
								mapTsl.setEntity("bm1", arBm[1]);	
								tsl.dbCreate(sScriptName, vxTsl,vyTsl,arBm, arEnts,arPt,
								nProps, dProps,sProps, _kModelSpace, mapTsl );
							}
					
							
					}// END loop beams
				}
			// the tsl will be inserted beam/beam reverse. the tsl will require two beams, 
			// where each beam connects with the one below and above 
				else if (nCreationMode == 3) 
					for (int i = 0; i < bmC.length(); i++)
					{
						// get element XY from beam element
						Element elBm = bmC[i].element();
						if (elBm.bIsValid())
						{
							vxTsl = elBm.vecX();	
							vyTsl = elBm.vecY();
						}
	
						arBm[0] = bmC[i];
						if (i<bmC.length()-1)
							arBm[1] = bmC[i+1];
						else				
							break;//arBm[1] = bmC[i-1];	
							
					// make sure the beams are not parallel				
						if (!arBm[0].vecX().isParallelTo(arBm[1].vecX()))
						{
							tsl.dbCreate(sScriptName, vxTsl,vyTsl,arBm, arEnts,arPt,
								nProps, dProps,sProps, _kModelSpace, mapTsl );
							arBm.swap(0,1);
							tsl.dbCreate(sScriptName, vxTsl,vyTsl,arBm, arEnts,arPt,
								nProps, dProps,sProps, _kModelSpace, mapTsl ); 						
						}		
					}// END loop beams
			// the tsl will be inserted on a single beam ref 		
				else if (nCreationMode == 4)
				{
					arBm.setLength(1);
					for (int i = 0; i < bmC.length(); i++)
					{
						arBm[0] = bmC[i];
						arPt[0] = _Pt0;
						// get element XZ from beam element
						Element elBm = bmC[i].element();
						if (elBm.bIsValid())
						{
							vxTsl = elBm.vecX();	
							vyTsl = -elBm.vecZ();
						}
						tsl.dbCreate(sScriptName, vxTsl,vyTsl,arBm, arEnts,arPt,
								nProps, dProps,sProps, _kModelSpace, mapTsl );
					}	
				} 	
			// the tsl will be inserted on a single beam ref and the opposite element		
				else if (nCreationMode == 5)
				{
					arBm.setLength(1);
					arEnts.setLength(1);
					Beam bm[0];
					bm = bm0;
					Element elOpp = el[1];
					for (int i = 0; i < 2; i++)
					{
						arEnts[0] = elOpp;
						for (int j = 0; j < bm.length(); j++)
						{
							arBm[0] = bm[j];
							mapTsl.setEntity("bm0", bm[j]);
							tsl.dbCreate(sScriptName, vxTsl,vyTsl,arBm, arEnts,arPt,
								nProps, dProps,sProps, _kModelSpace, mapTsl );	
						}				
						bm = bm1;
						elOpp = el[0];
					}				
				} 
			// 6 = each beam single with the beam above and below of opposite element ( 1 required)
				else if (nCreationMode == 6)
				{
					for (int i = 0; i < bmC.length(); i++)
					{
						mapTsl.removeAt("additionalBeams",true);
						arBm.setLength(0);
						// get element XY from beam element
						Element elBm = bmC[i].element();
						if (elBm.bIsValid())
						{
							vxTsl = elBm.vecX();	
							vyTsl = elBm.vecY();
						}
	
						arBm.append(bmC[i]);
						if (i>0)
							arBm.append(bmC[i-1]);	
						if (i<bmC.length()-1)
						{
							if(bmC[i].vecX().isParallelTo(bmC[i+1].vecX()))
							{
								Map map;
								map.setEntity(bmC[i+1].handle(), bmC[i+1]);
								mapTsl.setMap("additionalBeams",map);	
							}
							else
								arBm.append(bmC[i+1]);
						}
						
						if (arBm.length()<2)
							continue;	

							
					// make sure the beams are not parallel				
						if (!arBm[0].vecX().isParallelTo(arBm[1].vecX()))
						{
							tsl.dbCreate(sScriptName, vxTsl,vyTsl,arBm, arEnts,arPt,
								nProps, dProps,sProps, _kModelSpace, mapTsl );			
						}	
					}// next i			
				} 
			}
		}// END _bOnElementConstructed || _bOnDbCreated)			
	}	// END element mode ____________________________________________________________________________________


	
			









#End
#BeginThumbnail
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
GJI?9&N2%49S@#I6<FW)R>C;;?YFD8J$8Q6T4DODK(N4AA0`4`?_9
`






#End
