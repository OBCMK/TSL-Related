#Version 8
#BeginDescription


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary>
/// This tsl creates a sphere at the end of a beam
/// </summary>

/// <insert>
/// Select a beam and an insertion point
/// </insert>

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
/// Temporare solution: Tool needs manual modifications in HH EKP !
/// </remark>


// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	PropDouble dToolRadius(0,U(80),T("|Tool Radius|"));	
	PropInt nColor(0,3,T("|Color|"));	
	PropString sLayerGroup(0, "T", T("|Group, Layername or Zone Character|"));	
	
// the 2d shape
	PLine pl(_Z0);
	pl.createCircle(_Pt0-_X0*dToolRadius,_Z0,dToolRadius);
	//pl.vis(1);

// find the intersection to the beam edge
	double dHeight;
	Point3d ptInt[] = pl.intersectPoints(Line(_Beam[0].ptCen()-.5*_Y0*_W0,_X0));	
	if (ptInt.length()>0)
		dHeight=_X0.dotProduct(_Pt0-ptInt[1]);
	else
		return;
		
// the pline for segments
	PLine plSeg(_Z0);
	plSeg.addVertex(ptInt[1]);
	plSeg.addVertex(_Pt0,dToolRadius,_kCCWise);
	plSeg.addVertex(ptInt[1]+_Y0*_W0,dToolRadius,_kCCWise);
	

// Display
	Display dp(nColor);
	dp.draw(plSeg);	
	
		
// the segments	
	plSeg.convertToLineApprox(_W0);
	plSeg.vis(3);		

// Build a subtraction body
	Body bd(_Pt0,_X0,_Y0,_Z0,2*dToolRadius,2*_W0,2*_H0,0,0,0);
	Body bdSub(_Pt0,_X0,_Y0,_Z0,2*dToolRadius,_W0,_H0,0,0,0);
	
	Point3d ptSeg[] = plSeg.vertexPoints(true);
	
	for (int p=0;p<ptSeg.length()-1;p++)
	{
		Vector3d vx,vy;
		vx =ptSeg[p+1]-ptSeg[p];
		vx.normalize();
		vy = vx.crossProduct(_Z0);
		//vy.vis((ptSeg[p]+ptSeg[p+1])/2,2);
		Cut ct(ptSeg[p],vy);
		CoordSys csRot;
		csRot.setToRotation(360/16,_X0,_Pt0);
		
		Vector3d vy2 = vy;
		for (int q=0;q<16;q++)
		{
			//vy2.vis(_Pt0,2);
			ct.excludeMachineForCNC(_kAnyMachine);
			bdSub.addTool(ct,0);
			ct.transformBy(csRot);
		}
	}
	bd.subPart(bdSub);
	bd.vis(1);	
	
// the ref point
	Point3d ptRef = _Pt0 - _X0 * dHeight;
	ptRef.vis(2);

// stretch me
	_Beam[0].addTool(Cut(_Pt0,_X0),1);
	
// add a head tenon
	Mortise ms(_Pt0,_Y0,_Z0,_X0, _W0,_H0,dHeight,0,0,-1);
	ms.setEndType(_kMaleEnd);
	ms.setRoundType(_kNotRound);
	ms.cuttingBody().vis(5);
	_Beam[0].addTool(ms);	
	
// the solid subtract
	SolidSubtract sosu(bd);
	_Beam[0].addTool(sosu);	
		
// assignment
	if (sLayerGroup != "")
	{
		Entity ent = _Beam[0]; // assign your entity here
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
$*`/_V0``
`

#End
