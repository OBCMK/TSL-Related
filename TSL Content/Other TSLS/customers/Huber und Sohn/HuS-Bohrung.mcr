#Version 8
#BeginDescription
Version 1.1   th@hsbCAD.de   04.08.2009

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Bohrung in einem GenBeam (Stab, Platte oder Panel)
/// </summary>

/// <insert Lang=de>
/// Wählen Sie einen Stab (Platte, Panel) und geben den Einfügepunkt an. Die Ausrichtung der Bohrung entspricht
/// der negativen Z-Achse zum Zeitpunkt des Einfügens.
/// </insert>

/// <property Bohrungsrichtung Lang=de>
/// Wechselt zwischen der Ausrichtung parralel zur Z-Achse zum Zeitpunkt des Einfügens und der am nächsten dazu aus-
/// gerichteten Objektebene
/// </property>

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
/// This property enables a flexible group or layer control of the tsl
/// Valid entries are existing group names (i.e. House\Roof\Rafter), Layernames
/// or zone characters.
/// If you enter a valid group name the instance will be assigned to this group.
/// Entering a valid zone character (C,I,J,T,Z) will assign the instance to the 
/// designated layer of the group if the linked instance is also assigned to a group.
/// If the entered string is not a valid group name and not a valid zone character it
/// will assign the instance to a new layer with the given name. Invalid characters will
/// be automatically replaced.
/// </property>

/// History
/// Version 1.0   th@hsbCAD.de   04.08.2009
/// initial
/// Version 1.1   th@hsbCAD.de   04.08.2009
/// Elementtools appended

// standards and props
	U(1,"mm");
	double dEps = U(.01);
	String sArNY[] = {T("|No|"),T("|Yes|")};
	PropDouble dDiameter(0,U(13), T("|Diameter|"));
	String propNameDepth = T("|Depth|");
	PropDouble dDepth(1,U(13), propNameDepth);
	PropDouble dDiameterSink(2,U(0), T("|Diameter|") + " " + T("|Sinkhole|"));
	PropDouble dDepthSink(3,U(0), T("|Depth|") + " " + T("|Sinkhole|"));
	
	String sArDirection[] = {T("|Perpendicular to UCS|"), T("|Perpendicular to ECS|")};
	String propNameDirection = T("|Drill Direction|");
	PropString sDirection(0, sArDirection, propNameDirection);
	
	String propNameZone = T("|Zone|");
	int nArZn[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
	PropInt nZn(1,nArZn,T("|Zone|"),5);
	String sArCNC[] ={"Hundegger", "MFB", T("|Both|")};
	PropString sCNC(2,sArCNC,T("|CNC Assignment|"));
	PropInt nToolingIndex(2,1,T("|Toolindex|"));

	PropInt nColor(0,3,T("|Color|"));
	PropString sLayerGroup(1, "T", T("|Group, Layername or Zone Character|"));	
	sLayerGroup.setDescription(T("|Valid entries are existing group names (i.e. House\Roof\Rafter), Layernames or zone characters.|"));
	
//on insert
	if(_bOnInsert)
	{
		GenBeam gb = getGenBeam();
		_Entity.append(gb);
				
		_Pt0 = getPoint();	
	
		Vector3d vz = _ZU;
		int nDirection = sArDirection.find(sDirection);
		if (nDirection == 1)
			vz = gb.vecD(_ZU);		
		_Map.setVector3d("vz", vz);		
		return;
	}
// end on insert	


// the genbeam
	GenBeam gb;
	for (int i=0; i<_Entity.length(); i++)
	{
		setDependencyOnEntity(_Entity[i]);
		if (_Entity[i].bIsKindOf(GenBeam()))
		{
			GenBeam gbThis = (GenBeam)_Entity[i];
			gb=gbThis;
		}
	}
	if (!gb.bIsValid())
	{
		eraseInstance();
		return;	
	}

// test element link
	Element el;
	el = gb.element();
	int bHasElement = el.bIsValid();	
	
	
// declare Standards
	Vector3d vx, vy, vz;
	vx = _XU;
	vy = _YU;
	vz = _ZU;
	if (_Map.hasVector3d("vz"))
		vz = _Map.getVector3d("vz");

// ints
	int nCNC = sArCNC.find(sCNC);
	
// redefine direction if valid element link exists
	double dPosBackFront[2];
	if (bHasElement && vz.isParallelTo(el.vecZ()) && nZn!=0)
	{	
		vz = el.zone(nZn).vecZ();
		// collect thicknesses on each side
		int nSide = -1;
		for (int j=0;j<2;j++)
		{
				
			for (int i=0;i<5;i++)
			{
				Point3d ptZn = el.zone((i+1)*nSide).ptOrg();
				double dHZn =el.zone((i+1)*nSide).dH();
				Vector3d vzZn=el.zone((i+1)*nSide).vecZ();
				ptZn.transformBy(vzZn*dHZn);
				dHZn = vzZn.dotProduct(ptZn-el.ptOrg());
				if (dPosBackFront[j]<dHZn) dPosBackFront[j]=dHZn;
				if (i*nSide== nZn) break;
			}
			nSide*=-1;
		}
		dPosBackFront[0]-=el.dBeamWidth();
	}
	


// ints
	int nDirection = sArDirection.find(sDirection);

// relocate
	Plane pn(gb.ptCenSolid(),gb.vecD(vz));
	_Pt0 = Line(_Pt0,vz).intersect(pn,.5*gb.dD(vz)+dPosBackFront[1]);
	vz.vis(_Pt0,150);	

// directions
	Vector3d vzDrill = vz;
	if (nDirection == 1)
		vzDrill = gb.vecD(vz);
	vzDrill.vis(_Pt0,190);

// change depth by grip
	if (_PtG.length()>0 && _kNameLastChangedProp == "_PtG0")
	{
		dDepth.set(vzDrill.dotProduct(_Pt0-_PtG[0]));	
	}

// the drill depth
	double dDrillDepth = dDepth;
	if (dDrillDepth<=0 && nDirection == 0)
	{
		Point3d ptDrillStart = _Pt0;
		Point3d ptDrillEnd = Line(_Pt0,vz).intersect(pn,-(.5*gb.dD(vz)+dPosBackFront[0]));
		dDrillDepth= Vector3d(ptDrillStart -ptDrillEnd).length();
	}
	else if (dDrillDepth<=0 && nDirection == 1)
		dDrillDepth= gb.dD(vzDrill);
		
// the drill points
	Point3d ptDrillStart = _Pt0;
	Point3d ptDrillEnd = ptDrillStart -vzDrill*dDrillDepth;

// extra grip
	if (_PtG.length()<1)
		_PtG.append(ptDrillEnd);

// depth property, location or orientation changed
	String sArPropNames[] = {propNameDepth,propNameDirection, "_Pt0", propNameZone};
	if(_PtG.length()>0 && (sArPropNames.find(_kNameLastChangedProp)>-1))
	{
		_PtG[0] = ptDrillEnd;	
	}
	
// the vis points
	Point3d ptVisStart = ptDrillStart;
	Point3d ptVisEnd = ptDrillEnd;
	ptVisStart.vis(2);
	ptVisEnd .vis(2);	

// visualize
	Display dp(nColor);	
	PLine pl(ptVisStart,ptVisEnd);
	dp.draw(pl);
	PLine plDrillCirc(vzDrill),plDrillCircSink(vzDrill);
	plDrillCirc.createCircle(ptVisStart, vzDrill, dDiameter/2);
	plDrillCircSink.createCircle(ptVisStart, vzDrill, dDiameterSink/2);
	if (dDiameter>dDiameterSink)
	{
		dp.draw(plDrillCirc);
	}
	else
	{
		plDrillCirc.transformBy(-vzDrill*dDrillDepth);
		dp.draw(plDrillCirc);
		
		dp.draw(plDrillCircSink);
		plDrillCircSink.transformBy(-vzDrill*dDepthSink);
		dp.draw(plDrillCircSink);		
	}


			
// extent to ensure sloped drills			
	if (dDepth<=0)ptDrillEnd.transformBy(-vzDrill*dDrillDepth);
	ptDrillEnd.vis(2);
	
// the drill
	Drill dr(ptDrillStart+vzDrill*dDrillDepth, ptDrillEnd , dDiameter/2);
	if (nCNC==1)//MFB
		dr.excludeMachineForCNC(_kHundegger);
	gb.addTool(dr);
	Drill drSink(ptDrillStart+vzDrill*dDepthSink , ptDrillStart-vzDrill*dDepthSink, dDiameterSink/2);
	if (nCNC==1)//MFB
		drSink.excludeMachineForCNC(_kHundegger);
	if (dDiameterSink>dDiameter && dDepthSink>0)
		gb.addTool(drSink);							

// append drills to other element derived entities and append element tools if applicable
	if(bHasElement)
	{
		Sheet sh[0];
		sh= el.sheet();
		dr.addMeToGenBeamsIntersect(sh);
		drSink.addMeToGenBeamsIntersect(sh);	
		if (nCNC != 0)
		{
			ElemDrill elDr(nZn, ptVisStart, -vzDrill, dDrillDepth, dDiameter, nToolingIndex);
			el.addTool(elDr);
			ElemDrill elDrSink(nZn, ptVisStart, -vzDrill, dDepthSink, dDiameterSink, nToolingIndex);
			el.addTool(elDrSink);
		}
		
	}


// assignment
	if (sLayerGroup != "")
	{
		Entity ent = _Entity[0]; // assign your entity here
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
		if (!bFound)
		{
			String sLayer = sLayerGroup;
			sLayer.makeUpper();
	
		// group assignment via entity
			String sGroupChars[] = {'E','T', 'I','J','Z','C'};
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
	

#End
#BeginThumbnail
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
8$\3WNJZW:6L\5NJ$L<HK`\(WJ32'T/_9
`


#End
