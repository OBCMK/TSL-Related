#Version 8
#BeginDescription
/// Version 1.5   13.11.2009   th@hsbCAD.de
/// Achseverschiebung



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL definiert eine Bohrung oder Bohrungsverteilung in einer TSL-Detailbibliothek
/// </summary>

/// <remark Lang=de>
/// Erzeugt Abhängigkeiten zu LUX-DE_Verschraubung
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>


/// History
/// Version 1.5   13.11.2009   th@hsbCAD.de
/// Achseverschiebung
/// Version 1.4   22.10.2009   th@hsbCAD.de
/// Projekt-TSL umbenannt (LUX-DE_Verschraubung)
/// Version 1.3   17.02.2009   th@hsbCAD.de
/// Abhängigkeitsdefinition ergänzt
/// Version 1.2   30.01.2009   th@hsbCAD.de
/// Beschreibung ergänzt
/// Version 1.1   th@hsbCAD.de   13.03.2008
///    - Abhängigkieten zur Ansichtsrichtung des Hauptdetails ergänzt
/// Version 1.0   th@hsbCAD.de   15.02.2008
///    - definiert eine Bohrungsverteilung im TSL Detail
///    - setzt das TSL LUX-DE_Verschraubung' in der Projektzeichnung vorraus


// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	int nArSide[] = {1,2,3,4};
	PropDouble dDiameter(0,U(100),T("|Diameter|"));
	PropDouble dDepth(1,0,T("|Depth|"));	
	PropDouble dLengthSlotted(2,U(100),T("|Length slotted hole|"));
	dLengthSlotted.setDescription(T("|If the height or length is set to zero no contacting beams will be detected|"));
	PropDouble dHeightSlotted(3,0,T("|Height slotted hole|"));	
	dHeightSlotted.setDescription(T("|If the height or length is set to zero no contacting beams will be detected|"));
	PropDouble dDistribution(4,U(100),T("|Max. Spacing|"));
	PropDouble dEdgeOffset(5,U(100),T("|Offset Edge|"));
	PropDouble dAxisOffset(6,0,T("|Offset Axis|"));		
	String sArView[] = { "XZ", "YZ"};


	//int nArZn[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
	//PropInt nZn(1, nArZn, T("|Zone|"),5);
	int nZn=0;
	String sArSide[] = {T("|this Side|"),T("|Both|"),T("|opposite Side|")};	
	PropString sSide(0, sArSide, T("|Side|"));	
	PropInt nColor(0, 3, T("|Color|"));	
		
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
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
	vx = _XW;
	vy = _YW;
	vz = _ZW;	
	
// ints
	int nSide = sArSide.find(sSide,0);	

		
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
	String sView = mapDetail.getString("View");
	int nView = sArView.find(sView,0);	
	Map mapZone = mapDetail.getMap("Zone"+nZn);		
	
// get thickness and location of zone
	double dThickness = mapZone.getDouble("Thickness");
	Point3d ptG = tsl.gripPoint(mapZone.getInt("Grip"));
	ptG.vis(3);
	
// relocate dependent from detail type and zone
	double dDisplayDepth=U(60);
	if (nView)
	{
		_Pt0 =  ptG-_XW*dDisplayDepth+ vy*dAxisOffset;	
		if (dDepth>0)
			dDisplayDepth	= dDepth;		
	}
	else
		_Pt0 =  ptG-_XW*dEdgeOffset + vy*dAxisOffset;
	
// plines
	PLine plRec(_ZW);
	plRec.createRectangle(LineSeg(_Pt0 - vy*.5*dDiameter,_Pt0 +vx*dDisplayDepth+ vy*.5*dDiameter ), vx,vy);

	PLine plCirc(_ZW);
	plCirc.createCircle(_Pt0,_ZW,.5*dDiameter);
	plCirc.vis(1);

	PLine plSlotted(_ZW);
	if (nView)
	{
		plSlotted.addVertex(_Pt0 + vx*(dLengthSlotted-.5*dHeightSlotted) -vy*.5*dHeightSlotted);
		plSlotted.addVertex(_Pt0 + vx*(dLengthSlotted-.5*dHeightSlotted) +vy*.5*dHeightSlotted,dHeightSlotted/2,_kCCWise);//
		plSlotted.addVertex(_Pt0 +vx*.5*dHeightSlotted +vy*.5*dHeightSlotted);	
		plSlotted.addVertex(_Pt0 +vx*.5*dHeightSlotted -vy*.5*dHeightSlotted,dHeightSlotted/2,_kCCWise);	
	}
	else
	{
		plSlotted.addVertex(_Pt0 + vx*.5*(dLengthSlotted-dHeightSlotted) -vy*.5*dHeightSlotted);
		plSlotted.addVertex(_Pt0 + vx*.5*(dLengthSlotted-dHeightSlotted) +vy*.5*dHeightSlotted,dHeightSlotted/2,_kCCWise);//
		plSlotted.addVertex(_Pt0 - vx*.5*(dLengthSlotted-dHeightSlotted) +vy*.5*dHeightSlotted);	
		plSlotted.addVertex(_Pt0 - vx*.5*(dLengthSlotted-dHeightSlotted) -vy*.5*dHeightSlotted,dHeightSlotted/2,_kCCWise);	
	}
	plSlotted.close();
	plSlotted.vis(2);

			
// Display
	Display dp(nColor);
	dp.dimStyle(tsl.propString(0));
	dp.textHeight(dThickness/12);
	if (dLengthSlotted>0 && dHeightSlotted>0)
		dp.draw(plSlotted);		
	if (nView)
	{
		dp.draw(plRec);
		dp.draw(T("|Max. Spacing|") + ": " + dDistribution, _Pt0 - vx *dThickness/12 , vx,vy, -1, 1.5);		
		dp.draw(T("|Offset Edge|") + ": " + dEdgeOffset, _Pt0 - vx * dThickness/12, vx,vy, -1, -1.5);
		dp.lineType("STRICHPUNKTX2");
		dp.draw(PLine(_Pt0 - vx*U(10), _Pt0+vx*(dDisplayDepth+U(10))))	;		
	}
	else
	{
		dp.draw(plCirc);
		dp.draw(plSlotted);	
	
		plCirc.transformBy(-vx*dDistribution);
		plSlotted.transformBy(-vx*dDistribution);	
		dp.draw(plCirc);
		dp.draw(plSlotted);	
	
		
	// dimline
		Point3d pts[0];
		//pts.append(ptG);
		pts.append(_Pt0);
		pts.append(_Pt0-vx*dDistribution);
		
		DimLine dl(ptG+vy*dThickness,vx,vy);
		Dim dim(dl,pts,"max. "+"<>","<>",_kDimDelta);
		dp.draw(dim);		
	}


// append list of update events
	String sArNameLastChangedProp[0];
	sArNameLastChangedProp.append("_Pt0");
	sArNameLastChangedProp.append(	T("|Diameter|"));		
	sArNameLastChangedProp.append(	T("|Depth|"));	
	sArNameLastChangedProp.append(T("|Length slotted hole|"));		
	sArNameLastChangedProp.append(	T("|Height slotted hole|"));	
	sArNameLastChangedProp.append(T("|Max. Spacing|"));		
	sArNameLastChangedProp.append(	T("|Offset Edge|"));	
	sArNameLastChangedProp.append(	T("|Offset Axis|"));		
	sArNameLastChangedProp.append(T("|Color|"));
	sArNameLastChangedProp.append(T("|Detail View|"));
	
	for (int i = 0; i < _PtG.length(); i++)	
		sArNameLastChangedProp.append("_PtG"+i);

// build tsl data map
	Map mapTsl;
	mapTsl.setString("scriptName", "LUX-DE_Verschraubung");

	mapTsl.setEntity("ent", _ThisInst);
	mapTsl.setString("myHandle", _ThisInst.handle());
	mapTsl.setString("dependencyType", "Edge");
	mapTsl.setEntity("entParent", tsl);	
	mapTsl.setString("parentHandle", tsl.handle());	
	
	if (nView)
	{
		mapTsl.setVector3d("vx", -vy);	
		mapTsl.setVector3d("vy", -vz);
		mapTsl.setVector3d("vz", vx);				
	}
	else
	{		
		mapTsl.setVector3d("vx", -vz);	
		mapTsl.setVector3d("vy", vy);
		mapTsl.setVector3d("vz", vx);		
	}
	mapTsl.getVector3d("vx").vis(_Pt0,1);
	mapTsl.getVector3d("vy").vis(_Pt0,3);
	mapTsl.getVector3d("vz").vis(_Pt0,150);
	
	mapTsl.setPoint3d("ptOrg", _Pt0);
	mapTsl.setVector3d("vOffset", _Pt0-tsl.ptOrg());

	mapTsl.setDouble("propDouble0", dDiameter);
	mapTsl.setDouble("propDouble1",dDepth);
	mapTsl.setDouble("propDouble2", dLengthSlotted);
	mapTsl.setDouble("propDouble3",dHeightSlotted);
	mapTsl.setDouble("propDouble4", dDistribution);	
	mapTsl.setDouble("propDouble5", dEdgeOffset);
	mapTsl.setDouble("propDouble6", dAxisOffset);

		
	mapTsl.setInt("propInt0", nColor);	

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
M\;W_`,#$_P#C54**/9Q\_O?^8>T?E]R+_G:1_P`^-[_X&)_\:K7TWQ-8Z79F
MVCTF65#(9,RW?()`!Z(/[HKF:*4J,)*S_-FE+$U:4E.F[-=5HSL?^$VL_P#H
M!_\`DV?_`(FC_A-K/_H!_P#DV?\`XFN.HK/ZI1_E.K^U\?\`\_I?>SL?^$VL
M_P#H!_\`DV?_`(FC_A-K/_H!_P#DV?\`XFN.HH^J4?Y0_M?'_P#/Z7WL['_A
M-K/_`*`?_DV?_B:/^$VL_P#H!_\`DV?_`(FN.HH^J4?Y0_M?'_\`/Z7WL['_
M`(3:S_Z`?_DV?_B:/^$VL_\`H!_^39_^)KCJ*/JE'^4/[7Q__/Z7WL['_A-K
M/_H!_P#DV?\`XFJ'_"87?_/C9?E)_P#%USM%5'#4H[10GFV.>]:7_@3.B_X3
M"[_Y\;+\I/\`XNBN=HJO84OY5]Q/]J8[_G]/_P`"?^84445J<(4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%=!I$BZ
M-HLNN>2C7LDYM;!I"<1D1DRRKM((DC+P%2>`7)`)7*YU:G)&Z5WT7]?CY:C2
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
-4O?_``(?_&BBB@#_V?04
`




#End
