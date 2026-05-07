#Version 8
#BeginDescription
/// Version 1.1   30.07.2009   th@hsbCAD.de
/// bugfix Übersetzung
   - definiert eine Fräsung im Detail
   - setzt das TSL 'hsbMultiBeamCut' in der Projektzeichnung vorraus






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// Version 1.1   30.07.2009   th@hsbCAD.de
/// bugfix Übersetzung
/// Version 1.0   14.02.2008   th@hsbCAD.de
///   - definiert eine Fräsung im Detail
///   - setzt das TSL 'hsbMultiBeamCut' in der Projektzeichnung vorraus


// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	int nArSide[] = {1,2,3,4};
	PropDouble dDepth(1,U(100),T("|Depth|"));	
	PropDouble dWidth(0,U(100),T("|Width|"));
	//PropDouble dAngle(2,0,T("|Angle|"));

	//int nArZn[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
	//PropInt nZn(1, nArZn, T("|Zone|"),5);
	int nZn=0;
	String sArSide[] = {T("|Top|"),T("|Both|"),T("|Bottom|")};	
	PropString sSide(0, sArSide, T("|Side|"));	
	PropInt nColor(0, 3, T("|Color|"));	
		
// on insert
	if (_bOnInsert)
	{
		showDialog();	
		Beam bm[0];		

		// select either a beam or a detail tsl
		PrEntity ssE(T("|Select detail|"), TslInst());
		Entity ents[0];
		if (ssE.go())
			ents= ssE.set();

		for (int i = 0; i<ents.length();i++)
		{
			if(ents[i].bIsKindOf(TslInst()))
			{
				TslInst tsl;
				tsl = (TslInst)ents[i];
				String sScriptName = tsl.scriptName();	
				sScriptName.makeUpper();
				// find detailgenbeam or main detail
				if (sScriptName=="LUX-DE_DETAIL")
				{
					_Pt0 = getPoint(T("|Select insertion point|"));
					_PtG.append(_Pt0-_XW*dWidth);
					_Entity.append(tsl);
					break;
				}
			}
		}		

		if (_Entity.length() <1)
			eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________

// standards
	Vector3d vx,vy,vz;
	CoordSys csTransform;

// ints
	int nSide = sArSide.find(sSide,0);
		
// Display
	//Display dp(-1);
	//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDeviceX);	
	


// get the linked detail tsl from entity
	if (_Entity.length()<1)
	{
		eraseInstance();
		return;	
	}
	Entity ent = _Entity[0];
	TslInst tsl = (TslInst)ent;
	if (!tsl.bIsValid())
	{
		eraseInstance();
		return;	
	}
	setDependencyOnEntity(_Entity[0]);

// add triggers
	String sTrigger[] = {T("Update")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);


// detect detail type
	int nDetailType = -1;// 0 = main detail, 1 = genBeam
	String sScriptName = tsl.scriptName();	
	sScriptName.makeUpper();
	// find detailgenbeam or main detail
	if (sScriptName.find("DETAILGENBEAM",0)>-1)
		nDetailType =1;
	else if (sScriptName.find("DETAIL",0)>-1)
		nDetailType =0;

// make sure valid tsl type
	if (nDetailType<0)
	{
		eraseInstance();
		return;	
	}
	
// collect submaps of main detail
	Map mapMain = tsl.map();
	Map mapDetail = mapMain.getMap(tsl.propString(1));
	Map mapZone = mapDetail.getMap("Zone"+nZn);		
	
// get thickness and location of zone
	double dThickness = mapZone.getDouble("Thickness");
	Point3d ptG = tsl.gripPoint(mapZone.getInt("Grip"));
	ptG.vis(3);
	
// relocate dependent from detail type and zone
	_Pt0 = _Pt0 - _YW * _YW.dotProduct(_Pt0-ptG)	;
	_PtG[0] = _PtG[0] - _YW * _YW.dotProduct(_PtG[0]-_Pt0)	;

// events
	if (_kNameLastChangedProp == "_PtG0")
		dWidth.set(_XW.dotProduct(_Pt0-_PtG[0]));
	if (_kNameLastChangedProp == T("|Width|"))
		_PtG[0] = _PtG[0]-_XW * (dWidth-_XW.dotProduct(_Pt0-_PtG[0]));
		dWidth.set(_XW.dotProduct(_Pt0-_PtG[0]));
		
		
// display
	CoordSys csMirr;
	csMirr.setToMirroring(Line(_Pt0,_XW));
	
	Display dp(nColor);
	PLine plSym(_ZW);
	plSym.addVertex(_Pt0+_YW*0.5*dThickness);
	plSym.addVertex(_Pt0+_YW*(0.5*dThickness-dDepth));
	plSym.addVertex(_Pt0 - _XW * dWidth+_YW*(0.5*dThickness-dDepth));
	plSym.addVertex(_Pt0 - _XW * dWidth+_YW*(0.5*dThickness)	);


	Point3d ptCirc = (_Pt0+_PtG[0])/2;
	ptCirc  = ptCirc  - _YW * _YW.dotProduct(ptCirc -_Pt0)	;
	ptCirc.vis(8);
	
	double dMin = dDepth;
	if (dMin>abs(dWidth)) dMin = abs(dWidth);
	PLine plCirc(_ZW);
	plCirc.createCircle(ptCirc+0.5*_YW*(dThickness-dDepth),_ZW,.5*dMin);
	PlaneProfile ppCirc(plCirc);
	PlaneProfile ppCircRing(plCirc);

	ppCircRing.shrink(.1*dMin);	
	ppCircRing.vis(6);	
	ppCirc.subtractProfile(ppCircRing);
	
	if (nSide <2)
	{
		dp.draw(plSym);
		dp.draw(ppCirc,_kDrawFilled);
	}
	if (nSide >0)
	{
		plSym.transformBy(csMirr);
		ppCirc.transformBy(csMirr);
		dp.draw(plSym);
		dp.draw(ppCirc,_kDrawFilled);
	}
	
	
// append list of update events
	String sArNameLastChangedProp[0];
	sArNameLastChangedProp.append("_Pt0");
	sArNameLastChangedProp.append(	T("|Depth|"));		
	sArNameLastChangedProp.append(	T("|Width|"));	
	sArNameLastChangedProp.append(T("|Side|"));		
	sArNameLastChangedProp.append(	T("|Color|"));	

	for (int i = 0; i < _PtG.length(); i++)	
		sArNameLastChangedProp.append("_PtG"+i);

// build tsl data map
	Map mapTsl;
	mapTsl.setString("scriptName", "hsbMultiBeamCut");	
	mapTsl.setEntity("ent", _ThisInst);
	mapTsl.setString("myHandle", _ThisInst.handle());
	mapTsl.setEntity("entParent", tsl);	
	mapTsl.setString("parentHandle", tsl.handle());			
	mapTsl.setVector3d("vDir", _XW);	
	

	mapTsl.setPoint3d("ptOrg", _Pt0);
	mapTsl.setVector3d("vOffset", _Pt0-tsl.ptOrg());

	mapTsl.setDouble("propDouble0", dDepth);
	mapTsl.setDouble("propDouble1", U(500));// assuming this fits eevery beam size
	mapTsl.setString("propString0", T("|Center|"));
	mapTsl.setString("propString1", sSide);
	mapTsl.setInt("propInt0", nColor);	
	
	mapTsl.setVector3d("vGrip0", _PtG[0]-_Pt0);	



// get path and last chnaged prop
	String sPath = mapMain.getString("UsedPath");	

// update
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]
		|| (_bOnDbCreated || sArNameLastChangedProp.find(_kNameLastChangedProp)>-1))
	{
	// set tsl map
		mapZone.setMap(_ThisInst.handle(),mapTsl);
		mapDetail.setMap("Zone"+nZn, mapZone);
		mapMain.setMap(tsl.propString(1), mapDetail);
		
		tsl.setMap(mapMain);		
		tsl.setPropString(0,tsl.propString(0));
		mapMain.writeToXmlFile(sPath); 	
		reportMessage("\n" + scriptName() + " " + T("|has updated|") + " " + sPath);
	}
	
	// place these lines at the end of the script
// trigger0: update completed
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
	 	reportMessage("\n" + T("|Updating Completed.|"));
	}		





#End
#BeginThumbnail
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
M"()C$,$2!,$QB&`)@N`81+`$07`,(EB"(#@&$2Q!$!R#")8@"(Y!!$L0!,<@
M@B4(@F,0P1($P3&(8`F"X!A$L`1!<`PB6((@.`81+$$0'(,(EB`(CD$$2Q`$
MQR"")0B"8Q#!$@3!,8A@"8+@&$2P!$%P#")8@B`X!A$L01`<@PB6(`B.001+
M$`3'(((E"()C$,$2!,$QB&`)@N`81+`$07`,(EB"(#@&$2Q!$!R#")8@"(Y!
M!$L0!,<@@B4(@F,0P1($P3&(8`F"X!A$L`1!<`PB6((@.`81+$$0'(,(EB`(
MCD$$2Q`$QR"")0B"8Q#!$@3!,8A@"8+@&$2P!$%P#")8@B`X!A$L01`<@PB6
M(`B.001+$`3'(((E"()C$,$2!,$QB&`)@N`81+`$07`,(EB"(#@&$2Q!$!R#
M")8@"(Y!!$L0!,<@@B4(@F,0P1($P3&(8`F"X!A$L`1!<`PB6((@.`81+$$0
M'(,(EB`(CD$$2Q`$QR"")0B"8Q#!$@3!,8A@"8+@&$2P!$%P#")8@B`X!A$L
M01`<@PB6(`B.001+$`3'(((E"()C$,$2!,$QB&`)@N`81+`$07`,(EB"(#@&
M$2Q!$!R#")8@"(Y!!$L0!,<@@B4(@F,0P1($P3&(8`F"X!A$L`1!<`PB6((@
>.`81+$$0',/_`3X4C+Z[/>KA`````$E%3D2N0F""
`


#End
