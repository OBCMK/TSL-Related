#Version 8
#BeginDescription
/// Version 1.9   16.11.2009   th@hsbCAD.de
/// DE   bei ungleichen Wandhöhen wird  nun die Start- und Endhöhe korrekt berücksichtigt
///      um auch halbe Verbindungen zu berücksichtigen, stellen Sie bitte sicher, dass die 
///      gewählte Endhöhe die Oberkante der betreffenden Bohle überragt
/// EN   bugfix for different wall heights and specified start and end height.
///      to ensure also half connections t be included specify end height such that the height at the upper
///      face of the last log is below the given endheight
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses Tsl erzeugt die Blockverkämmung Tiroler Schloss
/// </summary>

/// <insert>
/// Select 2 walls or press <Enter> to insert in beam mode. In beam mode select the beam and a reference point.
/// </insert>

/// <command name="Swap Direction X" Lang=en>
/// This command swaps the direction in X
///</ command >

/// <command name="Swap Direction Y" Lang=en>
/// This command swaps the direction in Y. This command is useful if you want to connect two 
/// tools with the same shape for an extended protrusion.
///</ command >

/// <command name="Swap Direction Y" Lang=de>
/// Dieser Befehl wechselt die Richtung in Y-Richtung. Anwendung bei zwei gleich orientierten Werkzeugen zur Erzeugung einer
/// verlängerten Durchdringung
///</ command >

///History
/// Version 1.9   16.11.2009   th@hsbCAD.de
/// DE   bei ungleichen Wandhöhen wird  nun die Start- und Endhöhe korrekt berücksichtigt
///      um auch halbe Verbindungen zu berücksichtigen, stellen Sie bitte sicher, dass die 
///      gewählte Endhöhe die Oberkante der betreffenden Bohle überragt
/// EN   bugfix for different wall heights and specified start and end height.
///      to ensure also half connections t be included specify end height such that the height at the upper
///      face of the last log is below the given endheight
/// Version 1.8   10.07.2008   th@hsbCAD.de
/// DE   neuer Kontextbefehl zum Wechsel der Y-Richtung
/// EN   new context command to swap Y-Alignment
/// Version 1.7   26.06.2008   th@hsbCAD.de
/// DE   Korrektur für komplexe Bauteile, Werkzeug wird nicht mehr gelöscht
/// EN   tool will not be deleted on complex beams 
/// Version 1.6   23.06.2008   th@hsbCAD.de


// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};

	// the tsl has various properties which depend on the mode
	// the tool shape propert depends on the tsl mode
	String sArMasterMacro[] = {T("|Convex|"),T("|Concave|"),T("|Diagonal|")};
	String sArMacro[] = {T("|Corner convex|"),T("|Corner concave|"),T("|Corner diagonal|"),
							T("|T-Connection convex (female)|"),T("|T-Connection concave (female)|"),T("|T-Connection diagonal (female)|"),
							T("|T-Connection convex (male)|"),T("|T-Connection concave (male)|"),T("|T-Connection diagonal (male)|")};
	int nArMacro[]={_kCConvex, _kCConcave, _kCDiagonal, _kTIConvex, _kTIConcave, _kTIDiagonal, _kTEConvex, _kTEConcave, _kTEDiagonal};	
	PropString sMacro;
	if (!_Map.getInt("isMaster"))
		sMacro = PropString(0,sArMacro, T("|Tool Shape|"));	
	else
		sMacro = PropString(0,sArMasterMacro, T("|Tool Shape|"));	

	PropDouble dTSGap (0, 0, T("|Gap|"));
	dTSGap .setDescription(T("|Gap of the tool|"));
	PropDouble dOffsetVertical (5, 0, T("|Vertical Offset|"));
	dOffsetVertical .setDescription(T("|Moves the tool in vertical direction|"));	
	PropDouble dOffsetThis (1, 0, T("|Seat width|"));
	dOffsetThis.setDescription(T("|The width of the seat cut or the diagonal milling|"));	
	PropDouble dOffsetOther (2, 0, T("|Seat depth|"));
	dOffsetOther.setDescription(T("|The depth of the seat cut or the diagonal milling|"));	
	PropDouble dDovetailAngle (3, 8, T("|Flankenwinkel|"));
	dDovetailAngle.setDescription(T("|The side angle|"));	
	PropDouble dExtraLength (4, 0, T("|Protrusion|"));
	dExtraLength .setDescription(T("|The protrusion of the connection|"));	

	PropInt nColor(0, 37, T("|Color|"));
	nColor.setDescription(T("|Color of the log/log connection symbol|"));		
	
// on insert
	if (_bOnInsert)
	{
		String sMsg = T("|Select 2 walls|") + ", " + T("|<Enter> to insert with beam mode|");
		PrEntity ssE(sMsg , Element());
		while (_Element.length()<2)
		{	
	  		if (ssE.go()){
				Entity ents[0];
	    		ents = ssE.set();
				for (int i = 0; i < ents.length(); i++){
				// append only elements if first entity is of type element
					if (ents[i].bIsKindOf(Element()))
					{
						Element el =(Element)ents[i];
						if (_Element.length() < 1)
						{
							_Element.append(el);
							sMsg = T("|Select other element|");
						}
						else if (_Element.find(el)<0)
						{
							if (!el.vecX().isParallelTo(_Element[0].vecX()))
								_Element.append(el);
							else
								sMsg = T("|Invalid selection.|") + " " + T("|Elements are parallel.|" + "\n");
							sMsg = sMsg +  T("|Select other element|");		
						}
						else
							sMsg = T("|Invalid selection.|") + " " + T("|Select other element|");
						 
					}
				}// next i
				if (_Element.length() < 1)
					break;
				ssE = PrEntity ("\n"+sMsg , Element());
			}// endif go()	
			else
				break;
		}// do loop
		
		
	// collect the tsl's attached to this element and verify that the same instance is not attached to the selected walls
		if (_Element.length()>0)
		{
			_Map.setInt("isMaster",true);
			
			// differ the opm key for the master
			setOPMKey(T("|Wall|"));
			
			// these properties are only needed on insert and for the master tsl
			PropString sDimStyle(1, _DimStyles, T("|Dimstyle|"));
			PropDouble dStartHeight(6,U(0), T("|Start at Height|"));
			dStartHeight.setDescription(T("|Logs intersecting this start height will be taken for connection|"));	
			PropDouble dEndHeight(7,U(0), T("End at Height") + " " + T("(0 = full height)"));
			dEndHeight.setDescription(T("|Logs intersecting this end height will be taken for connection|"));		
			sMacro = PropString(0,sArMasterMacro, T("|Tool|"));	
				
			TslInst tslAttached[0];
			tslAttached = _Element[0].tslInst();
			String sScriptName,sScriptNameAttached;
			sScriptName=scriptName(); sScriptName.makeUpper();
			int bFound;
			for (int t = 0; t < tslAttached.length();t++)
			{
			sScriptNameAttached = tslAttached[t].scriptName(); 
			sScriptNameAttached.makeUpper();
			Map map = tslAttached[t].map();
			//&& map.getInt("isMaster") 
			//reportNotice("\n"+ sScriptName + "//" + sScriptNameAttached); 
			if (sScriptName == sScriptNameAttached && tslAttached[t].map().getInt("isMaster"))//
			{
				// get the elements of this tsl
				Entity ents[] = tslAttached[t].entity();
				int nCnt;
				for (int e=0; e<ents.length();e++)
					if (_Element.find(ents[e])>-1)
					{
						nCnt++;
						//reportNotice("\nfound"+ nCnt);
					}
				if (nCnt >1)
				{
					reportNotice("\n*****************************************************************\n" + 
					scriptName() + ": " + T("|Incorrect user input.|") + "\n" + 
					T("|An instance of this tsl is already attached to this connection.|") + "\n" + 
					T("|Tsl will be deleted.|") + "\n" +
					"*****************************************************************");
					eraseInstance();
					return;	
				}

			}			
		}		
		}
		// go for beam selection
		else
		{
			Element elTest;
			_Beam.append(getBeam());
			elTest = _Beam[0].element();
			if (elTest.bIsValid())
				_Element.append(elTest);
				
			Beam bmOther[0];
			PrEntity ssB("|Select a other beams|", Beam());
			if (ssB.go())
				bmOther.append(ssB.beamSet());
			for (int i=0; i<bmOther.length(); i++)
			{
				elTest = bmOther[i].element();
				if (_Beam.find(bmOther[i])<0 && elTest.bIsValid())
				{
					_Beam.append(bmOther[i]);
					if (_Element.find(elTest)<0)
						_Element.append(elTest);
				}
			}
			
			if (_Beam.length()<2)
			{
					reportNotice("\n*****************************************************************\n" + 
					scriptName() + ": " + T("|Incorrect user input.|") + "\n" + 
					T("|You must select at least two beams which intersect and \nbelong to an element.|") + "\n" + 
					T("|Tsl will be deleted.|") + "\n" +
					"*****************************************************************");
					eraseInstance();
					return;						
			}
		}
		
		showDialogOnce();	
		return;	
	}
//end on insert________________________________________________________________________________
//_______________________________________________________________________________________________

// declare standards
	if (_Element.length() < 2)
	{
		eraseInstance();
		return;
	}
	
	Element el[0];
	el  = _Element;
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	PLine plOutline[0];
	for (int i=0; i<el.length(); i++)
	{
		ptOrg.append(el[i].ptOrg());	
		vx.append(el[i].vecX());		vx[i].vis(ptOrg[i], 1);
		vy.append(el[i].vecY());		vy[i].vis(ptOrg[i], 3);
		vz.append(el[i].vecZ());		vz[i].vis(ptOrg[i], 150);	
		plOutline.append(el[i].plOutlineWall());
	}


// detect mode_______________________________________________________________________________________________________________________
	if (_Map.getInt("isMaster"))
	{
	// differ the opm key for the master
		setOPMKey(T("|Wall|"));
	// these properties are only needed on insert and for the master tsl
		PropString sDimStyle(1, _DimStyles, T("|Dimstyle|"));
		PropDouble dStartHeight(6,U(0), T("|Start at Height|"));
		dStartHeight.setDescription(T("|Logs intersecting this start height will be taken for connection|"));	
		PropDouble dEndHeight(7,U(0), T("End at Height") + " " + T("(0 = full height)"));
		dEndHeight.setDescription(T("|Logs intersecting this end height will be taken for connection|"));
		
	// detect T or C Connection
		int bTConnection;
		int nIsOn[el.length()];
		int n=0,m=1;
		Point3d ptOn[0];
		
		//reportNotice("\nexecuting on element " + el[0].number() +"/" + el[1].number());
		
		for (int e=0; e<el.length();e++)
		{
			assignToElementGroup(el[e], FALSE,0, 'T');
			Point3d ptOutline[] = plOutline[n].vertexPoints(TRUE);
			for (int i =0; i < ptOutline.length(); i++)
				if (plOutline[m].isOn(ptOutline[i]))
				{
					nIsOn[n]++;
					ptOn.append(ptOutline[i]);	
				}
			n=1;
			m=0;
		}
		if (nIsOn[0]==2 && nIsOn[1]!=2)
		{
			bTConnection = true;	
		}
		else if (nIsOn[1]==2 && nIsOn[0]!=2)
		{
			bTConnection  = true;	
			el.swap(0,1);		
		}	
	
	// set _Pt0
		if (ptOn.length()>1)
			_Pt0.setToAverage(ptOn);
		else
			_Pt0 = Line(ptOrg[0]-vz[0]*.5*el[0].dBeamWidth(), vx[0]).intersect(Plane(ptOrg[1],vz[1]),-.5*el[1].dBeamWidth());	
				
	// intersectional body
		double dThisEndHeight = dEndHeight;
		if (dThisEndHeight<=0) dThisEndHeight = U(10000);
		Body bdInt(_Pt0 + vy[0]*dStartHeight, vx[0], vy[0], vz[0], U(50), dThisEndHeight-dStartHeight, U(50), 0,1,0);
		double dIntLength = abs(dEndHeight-dStartHeight);	
		//bdInt.vis(6);
	// intersect with wall bodies
		for (int i = 0; i < el.length();i++)
		{
			LineSeg lsEl = el[i].segmentMinMax();
			Body bdEl(lsEl.ptMid(), vx[i], vy[i], vz[i], 
				abs(vx[i].dotProduct(lsEl.ptStart()-lsEl.ptEnd())) +el[i].dBeamWidth()*2,
				abs(vy[i].dotProduct(lsEl.ptStart()-lsEl.ptEnd())),
				abs(vz[i].dotProduct(lsEl.ptStart()-lsEl.ptEnd()))+ +el[i].dBeamWidth()*2,
				0,0,0);
			bdEl.vis(i);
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
		
	// collect valid beams	
		Beam bm0[0], bm1[0];
		for (int i = 0; i < bmAll0.length(); i++){
			
			if (bdInt.hasIntersection(bmAll0[i].realBody())){
				bm0.append(bmAll0[i]);
				bmAll0[i].envelopeBody().vis(3);
			}		
		}
		for (int i = 0; i < bmAll1.length(); i++){
			if (bdInt.hasIntersection(bmAll1[i].realBody())){
				bm1.append(bmAll1[i]);			
				bmAll1[i].envelopeBody().vis(3);
			}		
		}		

	
	// on element constructed
		if ((bm0.length()>0&&bm1.length()>0) && (_bOnElementConstructed || _bOnDbCreated))
		{	
				
		// compose an ordered array of all connecting beams
			Beam bmC[0];
			bmC= bm0;
			bmC.append(bm1);
			bmC= vy[0].filterBeamsPerpendicularSort(bmC);	
			
		// declare tsl props
			TslInst tsl;			
			Vector3d vxTsl = vx[0];
			Vector3d vyTsl = vy[0];			
			int nProps[0];
			double dProps[0];
			String sProps[2];	
			Map mapTsl;	
			Beam arBm[0];
			Entity arEnts[2];
			Point3d arPt[1];	
			
			arEnts[0] = el[0];	
			arEnts[1] = el[1];
	
			nProps.append(nColor);	
				
			dProps.append(dTSGap);	
			dProps.append(dOffsetThis );	
			dProps.append(dOffsetOther );	
			dProps.append(dDovetailAngle );	
			dProps.append(dExtraLength );	
			dProps.append(dOffsetVertical );	
			//dProps.append(dStartHeight);						
			//dProps.append(dEndHeight);
			
			
			int nToolShape = sArMasterMacro.find(sMacro,0);
			
			for (int i = 0; i < bmC.length(); i++)
			{
				arBm.setLength(0);
				arBm.append(bmC[i]);

				//reportNotice("\n"+bmC[i].posnum() + bmC[i].element().number());
		
				// set the tool
				if (bTConnection)
				{
					if (nToolShape == 0)// convex
					{
						if (arBm[0].element() == el[0])	sProps[0]	= sArMacro[6];	
						else									sProps[0]	= sArMacro[3];
					}				
					else if (nToolShape == 1)// concave
					{
						if (arBm[0].element() == el[0])	sProps[0]	= sArMacro[7];	
						else									sProps[0]	= sArMacro[4];					
					}				
					else if (nToolShape == 2)// diagonal
					{
						if (arBm[0].element() == el[0])	sProps[0]	= sArMacro[8];	
						else									sProps[0]	= sArMacro[5];					
					}	
				}
				else
				{
					if (nToolShape == 0)// convex
					{
						if (arBm[0].element() == el[0])	sProps[0]	= sArMacro[0];
						else									sProps[0]	= sArMacro[1];	
					}				
					else if (nToolShape == 1)// concave
					{
						if (arBm[0].element() == el[0])	sProps[0]	= sArMacro[1];
						else									sProps[0]	= sArMacro[0];	
					}	
					else	// diagonal
																sProps[0]	= sArMacro[2];
				}	
				
						
				// append below additional				
				if (i>0)
				{
					arBm.append(bmC[i-1]);
				}
				// append above additional
				if (i<bmC.length()-1)	
				{
					arBm.append(bmC[i+1]);
					//reportNotice("\ni=" +i+ " " + bmC[i+1].color());
				}
				//reportNotice("\ni:" + i + "length: " + arBm.length());
				
				// default mill above last log
				sProps[1]	= sArNY[1];
				
				if (arBm.length() > 1)
				{	
					if (arBm[0].vecX().isParallelTo(arBm[1].vecX()))
						continue;
					arPt[0] = Line(arBm[0].ptCen(), arBm[0].vecX()).intersect(Plane(arBm[1].ptCen(), arBm[1].vecD(arBm[0].vecX())),0);	
					//reportNotice("\ncreating for qty beams : " + arBm.length());
					tsl.dbCreate(scriptName(), vxTsl,vyTsl,arBm, arEnts,arPt,
						nProps, dProps,sProps, _kModelSpace, mapTsl );
				}		
			}// next i
		}
		
		Display dp(nColor);
		dp.dimStyle(sDimStyle);
		if(bm0.length()<1||bm1.length()<1)
			dp.color(1);
		dp.draw(scriptName(),_Pt0,  vx[0], vz[0], 0,0, _kDevice);
		
		
	}// end the master mode	____________________________________________________________________________________________________________	
	
	
	// tooling mode_________________________TS___________________________TS_______________________________TS___________________________
	else
	{
		PropString sMillAbove(1, sArNY, T("|Mill above top log|"));
		int nMillAbove = sArNY.find(sMillAbove);
		
		// add triggers
		String sTrigger[] = {T("|Swap direction|") + " X", T("|Swap direction|") + " Y"};
		for (int i = 0; i < sTrigger.length(); i++)
			addRecalcTrigger(_kContext, sTrigger[i]);	
			
		// trigger0:
		int nDir=1;
		if (_Map.hasInt("dir"))
			nDir = _Map.getInt("dir");
		if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
		{
			nDir *=-1;
			_Map.setInt("dir",nDir);
		}	

		// trigger1:
		int nDirOther = 1;
		if (_Map.hasInt("dirOther"))
			nDirOther = _Map.getInt("dirOther");
		if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
		{
			nDirOther *=-1;
			_Map.setInt("dirOther",nDirOther );
		}	
					
	// execution loops
		setExecutionLoops(2);

	// stop
		if (_Beam.length() < 2)
		{
			eraseInstance();
			return;				
		}

	// assign beam below / above
		Beam bmBelow, bmAbove,bmThis, bmOther[0];
		bmThis= _Beam[0];
		assignToGroups(bmThis);
		Body bdThis = bmThis.realBody();
		bdThis = Body (bdThis.ptCen(), bmThis.vecX(), bmThis.vecY(), bmThis.vecZ(), 
			bdThis.lengthInDirection(bmThis.vecX()) + U(10), bdThis.lengthInDirection(bmThis.vecY()), bdThis.lengthInDirection(bmThis.vecZ()),0,0,0);
		bdThis.transformBy(bmThis.ptCen()-bdThis.ptCen());	
		//bdThis.vis(6);
		for (int i = 1; i < _Beam.length(); i++)
		{
			Body bdOther = _Beam[i].realBody();
			bdOther = Body (bdOther.ptCen(), _Beam[i].vecX(), _Beam[i].vecY(), _Beam[i].vecZ(), 
				bdOther.lengthInDirection(_Beam[i].vecX()), bdOther .lengthInDirection(_Beam[i].vecY()), bdOther .lengthInDirection(_Beam[i].vecZ()),0,0,0);
			bdOther.transformBy(_Beam[i].ptCen()-bdOther.ptCen());	
			//bdOther.vis(i);
			if (bdOther.intersectWith(bdThis))
				bmOther.append(_Beam[i]);
		}
		bmOther = _ZW.filterBeamsPerpendicularSort(bmOther);
		
	// err
		if (bmOther.length()<1)
		{
			reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("|Incorrect user input.|") + "\n" + 
			T("|At least two beams are required which intersect and \nbelong to an element.|") + "\n" + 
			T("|Tsl will be deleted.|") + "\n" +
			"*****************************************************************");			
			eraseInstance();	
			return;
	 	}
		if (bmOther[0].vecX().isParallelTo(bmThis.vecX()))
		{
			reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("|Incorrect user input.|") + "\n" + 
			T("|Secondary beams may not be parallel to main beam.|") + "\n" + 
			T("|Tsl will be deleted.|") + "\n" +
			"*****************************************************************");	
			eraseInstance();	
			return;
	 	}
	
	// append to beams and flag below/above
		int bHasAbove, bHasBelow;	
		for (int i = 0; i < bmOther.length();i++)
		{
			double dDist = vy[0].dotProduct(_Pt0 - bmOther[i].ptCen());
			if (dDist>0)
			{
				bHasBelow=TRUE;
				bmBelow = bmOther[i];
			}
			else if (dDist<0)
			{
				bHasAbove=TRUE;			
				bmAbove= bmOther[i];
			}
		}	

	// tool location
		Point3d ptTool = Line(bmThis.ptCen(), bmThis.vecX()).intersect(Plane(bmOther[0].ptCen(), bmOther[0].vecD(bmThis.vecX())),0);
		_Pt0 = ptTool;
		int nMacro = nArMacro[sArMacro.find(sMacro,0)];
		
	// tool vecs
		Vector3d vxThis, vxOther;
		vxThis = ptTool-bmThis.ptCen(); 	vxThis.normalize();
		Point3d ptOtherOnThis = bmOther[0].ptCen() - vy[0] * vy[0].dotProduct(bmOther[0].ptCen()-bmThis.ptCen());
		vxOther= ptTool-ptOtherOnThis ; 	vxOther.normalize();
		vxOther *= nDirOther;
		if(nMacro != _kTIConcave && nMacro != _kTIConvex && nMacro != _kTIDiagonal)
			vxOther *= nDir;
		else
			vxThis *= nDir;			
		ptTool.transformBy(vy[0]*dOffsetVertical);
		vxThis.vis(ptTool,3);	

	// collect POI
		Point3d ptTopBelow, ptBottomAbove;
		LineSeg lsBelow = bmBelow.realBody().shadowProfile(Plane(bmBelow.ptCen(), bmBelow.vecX())).extentInDir(vxThis);
		LineSeg lsBelowEnv = bmBelow.envelopeBody().shadowProfile(Plane(bmBelow.ptCen(), bmBelow.vecX())).extentInDir(vxThis);
		lsBelow.vis(3);
		lsBelowEnv.vis(1); 
		
		ptTopBelow = lsBelow.ptMid() + vy[0] * .5*abs(vy[0].dotProduct(lsBelow.ptStart()-lsBelow.ptEnd()));
		ptTopBelow.vis(3);
		
	// dovetailheight
		Element elThis = bmThis.element();
		ElementLog elLogThis = (ElementLog) elThis;
		double dDovetailHeight = 1/3*bmThis.dH()-dTSGap ;	
		double dVisHeight = bmThis.dH();	
		//double dRealHeightThis = bdThis.lengthInDirection(vy[0]);
		if (elLogThis.bIsValid())
		{
			dVisHeight =elLogThis.dVisibleHeight();
			//dRealHeightThis -= elLogThis.dTongue();
			dDovetailHeight = dVisHeight /2 - dTSGap ;//+ elLogThis.dTongue()
		}
		
	// tool offsets
		double dOffsetTool[] = {dOffsetThis,dOffsetOther};
		if (nMacro == 0 || nMacro == 1)
		{
			if (elThis == el[0])
				dOffsetTool.swap(0,1);
		}

	// beamcut above
		if (nMillAbove && bHasBelow && !bHasAbove && (nMacro!=3 && nMacro!=4 &&  nMacro!=5))
		{
			Point3d ptBc = ptTool - vy[0]*vy[0].dotProduct(ptTool-ptTopBelow);
			BeamCut bcBelow(ptBc+vxThis*dExtraLength, vxOther, vy[0].crossProduct(vxOther), vy[0], 2*bmThis.dD(vxOther), bmOther[0].dD(vxThis)+2*dExtraLength, U(500), 0,0,1);
			bcBelow.cuttingBody().vis(3);
			bmThis.addTool(bcBelow);
		}	

	
	// stretch on insert for t-connections
		//if (_bOnDbCreated && (nMacro == 6 || nMacro == 7 || nMacro == 8))
		//	bmThis.addToolStatic(Cut(ptTool + vxThis*.5 * bmOther[0].dD(vxThis), bmOther[0].vecD(vxThis)),2);
	// stretch flag
		int nStretch;
		if(nMacro != _kTIConcave && nMacro != _kTIConvex && nMacro != _kTIDiagonal)
			nStretch  = _kStretchOnInsert;
			
	// the tool
		TirolerSchloss ts(ptTool ,vxThis,vxOther,bmThis.dD(vxOther),bmOther[0].dD(vxThis), dOffsetTool[0],dOffsetTool[1], dDovetailHeight, dDovetailAngle, dExtraLength,nMacro);//[0]);
		bmThis.addTool(ts,nStretch);	

	// Display
		Display dp(nColor);//[0]);
		//dp.draw(scriptName(),ptTool, _XW,_YW, 0,0,_kDeviceX);
		
	// PlaneProfile	
		PlaneProfile pp;
		
		if (nMacro == 3 || nMacro == 4 || nMacro == 5)
			pp = bmThis.realBody().getSlice(Plane(ptTool, vxThis));			
		else
			pp = bmThis.realBody().extractContactFaceInPlane(Plane(ptTool+vxThis *(0.5*bmOther[0].dD(vxThis)+dExtraLength), vxThis),U(1000));
		dp.draw(pp);
		if (dExtraLength > 0)
		{
			LineSeg ls = pp.extentInDir(vxOther);
			PLine pl(ls.ptMid(),ls.ptMid()-vxThis*dExtraLength );
			dp.draw(pl);	
		}
	}
	
	











#End
#BeginThumbnail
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
EBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/_V8HH
`


#End
