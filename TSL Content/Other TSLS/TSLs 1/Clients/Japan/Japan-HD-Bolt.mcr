#Version 8
#BeginDescription
Version 1.0   15.05.2008   th@hsbCAD.de
   - creates a bolt and drills all selected beams as well as all beams of appended elements
   - used by TSL Japan-HD-MW
   - manual insertion supported relative to current UCS
   - supports TSL hsbBOM


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	double dArLengthBolt[]={U(300),U(400),U(500),U(600),U(800),U(1000),U(1100)};
	PropDouble dLengthBolt(0, dArLengthBolt, T("|Length|")); 	
	PropDouble dLengthOffset(1, U(50), T("|Offset|")); 
	PropDouble dDiameter(2, U(16), T("|Diameter|"));
	PropInt nColor(0,253, T("|Color|"));
	PropString sDimStyle(0, _DimStyles, T("Dimstyle"));	
	
	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
		PrEntity ssE(T("|Select beams|"), Beam());
		_Pt0 = getPoint();
		Beam bm[0];
		Entity ents[0];
		if (ssE.go())
			bm = ssE.beamSet();
		_Beam.append(bm);	
		
		_Map.setVector3d("vx", -_ZU);
		_Map.setVector3d("vy", _YU);
		_Map.setVector3d("vz", _XU);		
		return;
	}
	
// declare standards
	Vector3d vx,vy,vz;
	if (_Map.hasVector3d("vx"))
	{
		vx = _Map.getVector3d("vx");
		vy = _Map.getVector3d("vy");
		vz = _Map.getVector3d("vz");
	}	
	else
	{
		vx = _XU;
		vy = _YU;vy.vis(_Pt0,3);
		vz = _ZU;
	}

// set dependent location/orientation for slave
	if (_Map.getInt("isSlave") && _Entity.length()>0 )
	{
		setDependencyOnEntity(_Entity[0]);
		Entity ent = _Entity[0];
		TslInst tsl = (TslInst)ent;
		if(tsl.map().hasPoint3d("ptBolt"))
			_Pt0 = _Pt0 - vy*vy.dotProduct(_Pt0-tsl.map().getPoint3d("ptBolt"));
		setExecutionLoops(2);
	}	

// add triggers
	String sTrigger[] = { T("|Add Beam|"), T("|Remove Beam|"),T("|Add Floor/Wall Element|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: Add Beam
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		Beam bmAdd = getBeam();
		if (_Beam.find(bmAdd )<0)
			_Beam.append(bmAdd);
	}
// trigger1: Remove Beam
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		Beam bmRemove = getBeam();
		int nFind = _Beam.find(bmRemove);
		if (nFind>-1)
			_Beam.removeAt(nFind);
	}	
// trigger2: Add Floor Element
	if (_bOnRecalc && _kExecuteKey==sTrigger[2]) 
	{
		PrEntity ssE(T("|Select a set of floor or wall elements|"), ElementRoof());
		ssE.addAllowedClass(ElementWallSF());
		if (ssE.go()) 
			_Element.append(ssE.elementSet());
	}


// collect genbeams
	GenBeam gb[0];
	for (int i = 0; i < _Beam.length(); i++)	
		gb.append(_Beam[i]);
	for (int i = 0; i < _Element.length(); i++)		
		gb.append(_Element[i].genBeam(0));		
		
// define drill
	Drill dr (_Pt0, _Pt0 + vx * (dLengthBolt-dLengthOffset),dDiameter/2);
	dr.addMeToGenBeamsIntersect(gb);	

// define body
	Body bdZyl(_Pt0-vx*dLengthOffset, _Pt0 + vx * (dLengthBolt-dLengthOffset),dDiameter/2);

// assigning
	if (_Element.length()>0)
		assignToElementGroup(_Element[0],TRUE,0, 'Z');
	else if (_Beam.length()>0)
		assignToGroups(_Beam[0]);
		
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.addHideDirection(-vx);
	dp.draw(bdZyl);
	
// bom
	Map mapPart, mapBom;
	String sCompare;
	mapPart.setInt("Qty",1);

	mapPart.setDouble("Length",dLengthBolt);
	mapPart.setDouble("Diameter",dDiameter);
	mapPart.setString("Name", T("|Bolt|") + " " + "M" + dDiameter + " x " + dLengthBolt);
	mapPart.setString("Quality","");
	sCompare = String(dLengthBolt) + String (dDiameter);				
	_Map.setMap("TslBOM",mapPart);
					
// setCompare key
	setCompareKey(sCompare);	
				

#End
#BeginThumbnail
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
E`%-O%-3(9[G4@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!__V0``
`

#End
