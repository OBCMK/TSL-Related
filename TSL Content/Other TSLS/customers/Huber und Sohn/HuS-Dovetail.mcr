#Version 8
#BeginDescription
Version 1.2   th@hsbCAD.de   06.´02.2008



#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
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


// basics and props
	U(1,"mm");
	double dEps = U(0.001);
	String sArNY[] = {T("|No|"),T("|Yes|")};
	
	PropDouble dXWidth (1, U(38),T("|Width|"));
	PropDouble dYHeight(2, U(50),T("|Height|"));
	PropDouble dZDepth(3, U(28),T("|Depth|"));

	PropDouble dAlfa(4, 3,T("|Angle|"));
	PropDouble dPlanerDepth(5, U(2),T("|Planer Depth|"));
	PropDouble dMinLengthMale(6, U(500),T("|Min. Length Male|"));
	
	PropString sAddBc(1,sArNY,T("|Add Beamcut|"));
	PropString sAddKey(2,sArNY,T("|Add Keyhole|"));
		
	PropString sLayerGroup(3, "Z", T("|Group, Layername or Zone Character|"));					
	PropDouble dSnap(0, U(5),T("IntelliSelect"));
	dSnap.setDescription("Beschreibt den Bereich in welchem eine mögliche T-Verbindung liegen muss.");			
			
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,3,T("|Color|"));	
	
	reportMessage("\nsend");		
// on insert
	if (_bOnInsert)
	{
		showDialog();	
		//_Element.append(getElement());
		PrEntity ssE(T("|Select beams|"), Beam());
		Beam bm[0];
		if (ssE.go()) {
			bm= ssE.beamSet();
			reportMessage (bm.length() + " " + T("beams selected"));
		}	
		
		// declare TSL Props
		TslInst tsl;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam lstBeams[2];			// T-connection will be always made with 2 beams
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		
		// remove comments and add properties with correct enumeration
		//lstPoints.append(ptYourPoint);
		lstPropInt.append(nColor );
		
		lstPropDouble.append(dSnap);
		lstPropDouble.append(dXWidth );		
		lstPropDouble.append(dYHeight);
		lstPropDouble.append(dZDepth);
		lstPropDouble.append(dAlfa);
		lstPropDouble.append(dPlanerDepth);
		lstPropDouble.append(dMinLengthMale);			
			
								
		lstPropString.append(sDimStyle);
		lstPropString.append(sAddBc);
		lstPropString.append(sAddKey);
		lstPropString.append(sLayerGroup);		

		mapTsl.setInt("mode",1);// single = connection mode
				
		for (int i = 0; i < bm.length(); i++)
		{
			Beam bmFemale[0];
			//T connection
			int bOverWriteExisting = TRUE;	//TRUE=>Overwrite,  FALSE=>Not Overwrite
			double dRange = dSnap;		//ExtendDistanceAllowed
			
			// query all possible t-connections
			bmFemale = bm[i].filterBeamsTConnection(bm,dRange,bOverWriteExisting);
	
			//for each beam that makes contact, insert the local instance of this tsl
			if (bm[i].solidLength()<dMinLengthMale)
				continue;
			lstBeams[0] = bm[i];
			for (int j = 0; j < bmFemale.length();j++)
			{
				//reportMessage ("\ncreating");
				lstBeams[1] = bmFemale[j];	
				// create new instance	
				tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstElements, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString,_kModelSpace,mapTsl); 		
			}// next j	
		}// next i
		
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________

// ints
	int nMode = _Map.getInt("mode"); // 0 = element mode, 1 = single mode

	
// start code here
	dSnap.setReadOnly(TRUE);
	int bAddBc = sArNY.find(sAddBc,0);
	int bAddKey = sArNY.find(sAddKey,0);
	
// Vectors
	Vector3d  vx, vy, vz;

// element mode_________________________________________________________________________________________________________
	if (nMode == 0 && _Element.length()>0)
	{	
		
		// set the properties from catalog
		if (_Map.hasString("Catalog"))
			setPropValuesFromCatalog(_Map.getString("Catalog"));

		Element el = _Element[0];
		Point3d ptOrg = el.ptOrg();
		vx = el.vecX();
		vy = el.vecY();
		vz = el.vecZ();
		
		// collect all beams
		Beam bm[0], bmTmp[0];
		bmTmp= el.beam();
		
	// filter length and zone
		for (int b=0; b< bmTmp.length();b++)
			if(bmTmp[b].solidLength()>=dMinLengthMale && bmTmp[b].myZoneIndex()==0)
				bm.append(bmTmp[b]);	
		
	// declare TSL Props
		TslInst tsl;
		Vector3d vUcsX = vx;
		Vector3d vUcsY = vy;
		Beam lstBeams[2];			// T-connection will be always made with 2 beams
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		
		// remove comments and add properties with correct enumeration
		//lstPoints.append(ptYourPoint);
		lstPropInt.append(nColor );
		
		lstPropDouble.append(dSnap);
		lstPropDouble.append(dXWidth );		
		lstPropDouble.append(dYHeight);
		lstPropDouble.append(dZDepth);
		lstPropDouble.append(dAlfa);
		lstPropDouble.append(dPlanerDepth);
		lstPropDouble.append(dMinLengthMale);			
			
								
		lstPropString.append(sDimStyle);
		lstPropString.append(sAddBc);
		lstPropString.append(sAddKey);
		lstPropString.append(sLayerGroup);		

		mapTsl.setInt("mode",1);// single = connection mode
					
		for (int i = 0; i < bm.length(); i++)
		{
			Beam bmFemale[0];
			//T connection
			int bOverWriteExisting = TRUE;	//TRUE=>Overwrite,  FALSE=>Not Overwrite
			double dRange = dSnap;		//ExtendDistanceAllowed
			
			// query all possible t-connections
			bmFemale = bm[i].filterBeamsTConnection(bm,dRange,bOverWriteExisting);
	
			//for each beam that makes contact, insert the local instance of this tsl
			if (bm[i].solidLength()<dMinLengthMale)
				continue;
			lstBeams[0] = bm[i];
			for (int j = 0; j < bmFemale.length();j++)
			{
				//reportMessage ("\ncreating");
				lstBeams[1] = bmFemale[j];	
				// create new instance	
				tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstElements, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString,_kModelSpace,mapTsl); 		
			}// next j	
		}// next i
		
		eraseInstance();
		return;
	}
// single mode_________________________________________________________________________________________________________
	else if (nMode == 1)
	{
	// add triggers
		String sTrigger[] = {T("|Swap Direction|")};
		for (int i = 0; i < sTrigger.length(); i++)
			addRecalcTrigger(_kContext, sTrigger[i]);	
	
	
	// swap dir
		int nSwap = 1;
		if (_Map.hasInt("swap"))
			nSwap = _Map.getInt("swap");	
			
			
	// trigger0: swap
		if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
		{
			nSwap *=-1;
			 _Map.setInt("swap",nSwap);	
		}				
		
	// Beams
		Beam bm0,bm1;
		bm0 = _Beam[0];
		bm1 = _Beam[1];	



		int nArFilterTypes[] =  {_kStud,52,53};// studs, left stud, right stud
		Element el = bm0.element();

		vz = _Z1;	
		if (el.bIsValid())
		{
			vy = bm0.vecD(el.vecZ())*nSwap;
			// swap top of stud
			if (nArFilterTypes.find(bm0.type())>-1 && vz.isCodirectionalTo(el.vecY()))
				vy*=-1;			
		}
		else
		{
			vy = _Z0;
		}
		vx = vy.crossProduct(-vz);
		vx.vis(_Pt0,1);
		vy.vis(_Pt0,3);
		vz.vis(_Pt0,150);

	// ref point 
		Point3d ptRef = _Pt0+.5*vy*bm0.dD(vy)+vz*dPlanerDepth;
			
	// Cut
		Cut ct(ptRef,vz);
		//bm0.addTool(ct,1);
		
	// dovetail
		Dove dv(ptRef, vx, vy, vz,dXWidth, dYHeight, dZDepth, dAlfa, _kMaleEnd);
		bm0.addTool(dv,1);
		dv.setEndType(_kFemaleSide);
		dv.setAddKeyhole(bAddKey);
		bm1.addTool(dv);
		
		
	// the optional beamcut
		if (bAddBc)
		{
			BeamCut bc(ptRef, vx,vy,vz, bm0.dD(vx),bm0.dD(vy), 2*dPlanerDepth,0,-1,-1);
			bm1.addTool(bc);	
			
		}
		
	// Display
		Display dp(nColor);
		dp.draw(PLine(ptRef,ptRef+vz*dZDepth));	
	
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
	}
// invalid mode
	else
	{
		eraseInstance();	
		return;
	}	
	
	


#End
#BeginThumbnail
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
A`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`__9
`



#End
