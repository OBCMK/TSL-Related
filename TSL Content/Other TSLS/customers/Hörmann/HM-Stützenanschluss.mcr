#Version 8
#BeginDescription


#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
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


/// initial
// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};

	PropDouble dDepth(1, U(20),T("|Depth|"));	
	dDepth.setDescription(T("|The depth of the tool|"))	;
	PropDouble dSnap(0, U(5),T("|IntelliSelect|"));	
	dSnap.setDescription(T("|The range where a T-Connection will be detected|"))	;
	PropInt nColor(0,3,T("|Color|"));	
	nColor.setDescription(T("|The color of the entity|"))	;
	PropString sLayerGroup(0, "T", T("|Group, Layername or Zone Character|"));
	sLayerGroup.setDescription(T("|The layer of this entity. See help for more details.|"))	;
	
// on insert
	if (_bOnInsert)
	{
		showDialog();	
		PrEntity ssE(T("|Select beams|"), Beam());
		Beam bm[0];
		if (ssE.go()) {
			bm= ssE.beamSet();
			reportMessage (bm.length() + " " + T("beams selected"));
		}	
		
		// declare TSL Props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[2];			// T-connection will be always made with 2 beams
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		
		// remove comments and add properties with correct enumeration	
		dArProps.append(dSnap);
		dArProps.append(dDepth);		

		nArProps.append(nColor);	
		sArProps.append(sLayerGroup);			
	
		for (int i = 0; i < bm.length(); i++)
		{
			Beam bmFemale[0];
			//T connection
			int bOverWriteExisting = TRUE;	//TRUE=>Overwrite,  FALSE=>Not Overwrite
			double dRange = dSnap;		//ExtendDistanceAllowed
			
			// query all possible t-connections
			bmFemale = bm[i].filterBeamsTConnection(bm,dRange,bOverWriteExisting);
	
			//for each beam that makes contact, insert the local instance of this tsl
			bmAr[0] = bm[i];
			for (int j = 0; j < bmFemale.length();j++)
			{
				bmAr[1] = bmFemale[j];	
				// create new instance	
				tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps); 		
			}// next j	
		}// next i
		
		eraseInstance();
		return;
	}	
//end on insert__



// erase conditions
	if (dDepth<=0 || _Beam[0].vecX().isParallelTo(_Beam[1].vecX()))
	{
		eraseInstance();
		return;			
	}

// the beams
	Beam bm0,bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];
		
//Cut
	bm0.addTool(Cut(_Pt0+ _Z1* dDepth,_Z1),1);

// Vectors
	Vector3d vx, vy, vz;
	vx = bm1.vecX();
	vy = bm0.vecD(vx);
	vz = vx.crossProduct(vy);
	vz.normalize();
	vx = _Z1.crossProduct(-vz);
	vy = bm0.vecD(vx);
		
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);

// stretch
	bm0.addTool(Cut(_Pt0+ _Z1* dDepth,_Z1),1);	

// doubles
	double dX, dY=U(1000), dZ=U(1000);

// side 1
	// cut
	Vector3d vyHalf1 = vy+_Z1;
	vyHalf1.normalize();	
	Point3d pt1 = Line(_Pt0,vx).intersect(Plane(_Pt0,vy),.5*bm0.dD(vy));
	vyHalf1.vis(pt1,3);
	bm0.addTool(Cut(pt1,vyHalf1),0);
	
	// beamcut
	Vector3d vxHalf1 = vyHalf1.crossProduct(vz);	
	vxHalf1.vis(pt1,1);
	Point3d pt11 = Line(pt1, vxHalf1).intersect(_Plf, dDepth);
	dX = Vector3d(pt1-pt11).length();	
	if (dX>0 && dY>0 && dZ>0)
	{
		BeamCut bc(pt1,vxHalf1,vyHalf1,vz,dX,dY,dZ,1,-1,0 );
		//bc.cuttingBody().vis(2);
		bm1.addTool(bc);
	}
	
// side 2
	Vector3d vyHalf2 = -vy+_Z1;
	vyHalf2.normalize();	
	Point3d pt2 = Line(_Pt0,vx).intersect(Plane(_Pt0,vy),-.5*bm0.dD(vy));
	vyHalf2.vis(pt2,3);
	bm0.addTool(Cut(pt2,vyHalf2),0);	
	
	// beamcut
	Vector3d vxHalf2 = vyHalf2.crossProduct(vz);	
	vxHalf2.vis(pt2,1);
	Point3d pt22 = Line(pt2, vxHalf2).intersect(_Plf, dDepth);
	dX = Vector3d(pt2-pt22).length();	
	if (dX>0 && dY>0 && dZ>0)
	{
		BeamCut bc(pt2,vxHalf2,vyHalf2,vz,dX,dY,dZ,-1,-1,0 );
		//bc.cuttingBody().vis(2);
		bm1.addTool(bc);
	}

// center beamcut
	dX =dDepth*2;
	dY = Vector3d(pt11-pt22).length();	
	Point3d ptCen = (pt11+pt22)/2;
	if (dX>0 && dY>0 && dZ>0)
	{
		BeamCut bc(ptCen ,_Z1,vx,vz,dX,dY,dZ,-1,0,0 );
		//bc.cuttingBody().vis(2);
		bm1.addTool(bc);
	}
	
// verify connection (beams have been moved such that there is not t-connection anymore)
	LineBeamIntersect lbi1 (_Pt0-vz*.5*bm0.dD(vz), _X0, bm1, 1);
	LineBeamIntersect lbi2 (_Pt0+vz*.5*bm0.dD(vz), _X0, bm1, 1);
	if (!lbi1.bHasContact() && !lbi2.bHasContact())
	{
		bm0.addToolStatic(Cut(_Pt0,_Z1),1);
		eraseInstance();
		return;			
	} 	
	
// display
	Display dp(171);
	dp.draw(PLine(pt1,pt11,pt22,pt2));	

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
8P136FPFKJQ-L%(8H7'2@!0N*`'!:`/_9
`

#End
