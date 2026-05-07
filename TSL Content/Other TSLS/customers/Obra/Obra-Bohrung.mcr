#Version 8
#BeginDescription
Version 1.0   th@hsbCAD.de   26.01.2009
    - erzeugt eine freie Bohrung

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary>
/// This tsl creates a potential drill tool for one or multiple beams
/// </summary>

/// <insert>
/// Select an insertion point and a second point to determine the direction and depth.
/// Select optional beams or append beams at a later stage by using the custom command add entity
/// </insert>

/// <property Modus Lang=de>
/// Das aktuelle BKS wird für die Erstellung des ECS (Objekt-Koordinaten-System) verwendet.
/// Das ECS kann durch Befehle wie 'DREHEN' und 'SPIEGELN' verändert werden.
/// Modus ECS XY-Ebene: der zweite Griffpunkt wird automatisch in die XY-Ebene des ECS projiziert.
/// Modus 3D: der zweite Griffpunkt kann dreidimensional gewählt werden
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
/// This property enables a fleible group or layer control of the tsl
/// Valid entries are existing group names (i.e. House\Roof\Rafter), Layernames
/// or zone characters.
/// If you enter a valid group name the instance will be assigned to this group.
/// Entering a valid zone character (C,I,J,T,Z) will assign the instance to the 
/// designated layer of the group if the linked instance is also assigned to a group.
/// If the entered string is not a valid group name and not a valid zone character it
/// will assign the instance to a new layer with the given name. Invalid characters will
/// be automatically replaced.
/// </property>

/// <remark>
/// It is the users responsibility to relocate the grips for sloped drills.
/// </remark>

/// <version  value=”1.0” date=”26january09”></version>

// basics and prop
	U(1,"mm");
	double dEps = U(.001);
	PropDouble dDiam(0,U(14),T("|Diameter|"));
	PropDouble dSink1Depth (1,U(0),T("|Depth Sinkhole|") + " 1"); 	//Beam sinkhole Drill Depth		
	PropDouble dSink1Diam(2,U(0),T("|Diameter Sinkhole|") + " 1"); //Beam sinkhole Drill Diameter	
	PropDouble dSink2Depth (4,U(0),T("|Depth Sinkhole|") + " 2"); 	//Beam sinkhole Drill Depth	
	PropDouble dSink2Diam(3,U(0),T("|Diameter Sinkhole|") + " 2"); //Beam sinkhole  Drill Diameter

	String sArMode[] = {T("|ECS XY-Plane|"),T("|3D|")};
	PropString sMode(1, sArMode, T("|Mode|"));	
	
	PropInt nColor(0,3,T("|Color|"));		
	PropString sLayerGroup(0, "T", T("|Group, Layername or Zone Character|"));	
	

// on insert
	if (_bOnInsert)
	{
		showDialog();
		_Pt0 = getPoint(T("Select Point"));

		PrPoint ssP("\n" + T("|Select 2. Point|"),_Pt0); 
		if (ssP.go()==_kOk)
			_PtG.append(ssP.value());

		
		PrEntity ssE(T("|Select a set of beams|" + " " + T("|(optional)|")), Beam());
		if (ssE.go())
			_Beam.append(ssE.beamSet());
		
		
		if (_PtG.length()<1)
			eraseInstance();	
		return;
	}

// ints
	int nMode = sArMode.find(sMode,0);

// add triggers
	String sTrigger[] = {T("|Add Entity|")};//, T("|Add Hardware|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);


// project _PtG to xy plane of ECS
	if (nMode==0)
		_PtG[0] = _PtG[0]- _ZE * _ZE.dotProduct(_PtG[0]-_Pt0);

// intersect body
	Body bd(_Pt0,_PtG[0], dDiam);
	
// trigger0: add Beam
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		PrEntity ssE(T("|Select beams|"), Beam());		
		Beam bm[0];
		if (ssE.go())
			bm = ssE.beamSet();
		for (int i=0;i<bm.length();i++)
			if (bm[i].envelopeBody().hasIntersection(bd))
				_Beam.append(bm[i]);
	}

	
// the standards
	Vector3d vx = _PtG[0]-_Pt0;
	double dL = vx.length();
	vx.normalize();
	
// the drills
	Drill dr(_Pt0,_PtG[0], dDiam/2);
	Drill dr1(_Pt0,_Pt0+vx*dSink1Depth , dSink1Diam/2);
	Drill dr2(_PtG[0],_PtG[0]-vx*dSink2Depth , dSink2Diam/2);

// plines
	PLine pl,pl1,pl2;
	pl.createCircle(_Pt0,vx,dDiam/2);
	pl1.createCircle(_Pt0,vx,dSink1Diam/2);
	pl2.createCircle(_PtG[0],-vx,dSink2Diam/2);		
	
// add me
	dr.addMeToGenBeamsIntersect(_Beam);		
	if (dSink1Depth>0 && dSink1Diam>0)
		dr1.addMeToGenBeamsIntersect(_Beam);
	if (dSink2Depth>0 && dSink2Diam>0)
		dr2.addMeToGenBeamsIntersect(_Beam);		
		
// display
	Display dp(nColor);
		dp.draw(pl);
		pl.transformBy(vx*Vector3d(_Pt0-_PtG[0]).length());
		dp.draw(pl);		
		dp.draw(PLine(_Pt0,_PtG[0]));
	if (dSink1Depth>0 && dSink1Diam>0)
	{
		dp.draw(pl1);
		pl1.transformBy(vx*dSink1Depth);
		dp.draw(pl1);		
	}
	if (dSink2Depth>0 && dSink2Diam>0)
	{
		dp.draw(pl2);
		pl2.transformBy(-vx*dSink2Depth);
		dp.draw(pl2);		
	}	
	
// assignment
	if (sLayerGroup != "")
	{
		Entity ent;
		if (_Beam.length()>0)
			ent = _Beam[0]; // assign your entity here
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
			String sGroupChars[] = {	'T', 'I','J','Z','C'};
			int nFindChar = sGroupChars.find(sLayer);
			if (sLayer.length()==1 && nFindChar >-1 && ent.bIsValid())// if you want to allow manual layer assignments replace <1> with <_bOnDbCreated>)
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
DBU":^6("[FB2*23NR(6*C\"[_G3OI85E>Y8I#"@`H`*`/__9
`

#End
