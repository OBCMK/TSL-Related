#Version 8
#BeginDescription
#Versions
Version 1.0 19.03.2025 HSB-23733 initial version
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
//region <History>
// #Versions
// 1.0 19.03.2025 HSB-23733 initial version , Author Thorsten Huck

/// <insert Lang=en>
/// Select entities elements or individual genbeams and/pr trusses
/// </insert>

// <summary Lang=en>
// This tsl creates simple glue or nail lines
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "ElementToolApplication")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Add Entities|") (_TM "|Select Tool|"))) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Remove Entities|") (_TM "|Select Tool|"))) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Create Naillines|") (_TM "|Select Tool|"))) TSLCONTENT
//endregion


//region Constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;

	String tDefault =T("|_Default|");
	String tLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};

//region Dialog Service
	String sDialogLibrary = _kPathHsbInstall + "\\Utilities\\DialogService\\TslUtilities.dll";
	String sClass = "TslUtilities.TslDialogService";	
	String listSelectorMethod = "SelectFromList";
	String optionsMethod = "SelectOption";
	String simpleTextMethod = "GetText";
	String askYesNoMethod = "AskYesNo";
	String showNoticeMethod = "ShowNotice";
	String showMultilineNotice = "ShowMultilineNotice";
	String showDynamic = "ShowDynamicDialog";	

	String kRowDefinitions = "MPROWDEFINITIONS";
	String kControlTypeKey = "ControlType", kLabelType = "Label", kHeader = "Title", kIntegerBox = "IntegerBox", kTextBox = "TextBox", kDoubleBox = "DoubleBox", kComboBox = "ComboBox", kCheckBox = "CheckBox";
	String kHorizontalAlignment = "HorizontalAlignment", kLeft = "Left", kRight = "Right", kCenter = "Center", kStretch = "Stretch";	

//	String tToolTipColor = T("|Specifies the color of the override.|");
//	String tToolTipTransparency = T("|Specifies the level of transparency of the shape of the tool.|");	
//endregion 

	
//region Color and view	
	int bIsDark;{int n = getBackgroundTrueColor();bIsDark = ((rgbR(n) + rgbB(n) + rgbG(n)) / 3 < 127);}
	int grey = bIsDark?rgb(199,200,202):rgb(99,100,102);
	int white = bIsDark?rgb(255,255,255):rgb(0,0,0);	
	
	int lightblue = rgb(204,204,255);
	int blue = rgb(69,84,185);	
	int darkblue = rgb(26,50,137);	
	int yellow = rgb(241,235,31);
	int darkyellow = rgb(254, 204, 102);
	int orange = rgb(242,103,34);
	int red = rgb(205,32,39);
	int purple = rgb(147,39,143);
	int petrol = rgb(16,86,137);
	int green = rgb(19,155,72);	

	Vector3d vecXView = getViewDirection(0);
	Vector3d vecYView = getViewDirection(1);
	Vector3d vecZView = getViewDirection(2);
	double dViewHeight = getViewHeight();	
//endregion 	
	
	
	String sPainterCollection = "TSL\\ElementToolApplication\\";
	String tDefaultEntry = T("<|Default|>"), tDisabled = T("<|Disabled|>"), kDisabled = "Disabled";
//end Constants//endregion


//region Functions #FU
	
//region ArrayToMapFunctions

	//region Function GetDoubleArray
	// returns an array of doubles stored in map
	double[] GetDoubleArray(Map mapIn, int bSorted)
	{ 
		double values[0];
		for (int i=0;i<mapIn.length();i++) 
			if (mapIn.hasDouble(i))
				values.append(mapIn.getDouble(i));
				
		if (bSorted)
			values.sorted();		
				
		return values;
	}//endregion

	//region Function SetDoubleArray
	// sets an array of doubles in map
	Map SetDoubleArray(double values[], String key)
	{ 
		key = key.length() < 1 ? "value" : key;
		Map mapOut;
		for (int i=0;i<values.length();i++) 
			mapOut.appendDouble(key, values[i]);	
		return mapOut;
	}//endregion

	//region Function GetStringArray
	// returns an array of doubles stored in map
	String[] GetStringArray(Map mapIn, int bSorted)
	{ 
		String values[0];
		for (int i=0;i<mapIn.length();i++) 
			if (mapIn.hasString(i))
				values.append(mapIn.getString(i));
				
		if (bSorted)
			values.sorted();		
				
		return values;
	}//endregion

	//region Function SetStringArray
	// sets an array of strings in map
	Map SetStringArray(String values[], String key)
	{ 
		key = key.length() < 1 ? "value" : key;
		Map mapOut;
		for (int i=0;i<values.length();i++) 
			mapOut.appendString(key, values[i]);	
		return mapOut;
	}//endregion

	//region Function GetIntArray
	// returns an array of doubles stored in map
	int[] GetIntArray(Map mapIn, int bSorted)
	{ 
		int values[0];
		for (int i=0;i<mapIn.length();i++) 
			if (mapIn.hasInt(i))
				values.append(mapIn.getInt(i));
				
		if (bSorted)
			values.sorted();		
				
		return values;
	}//endregion

	//region Function SetIntArray
	// sets an array of ints in map
	Map SetIntArray(int values[], String key)
	{ 
		key = key.length() < 1 ? "value" : key;
		Map mapOut;
		for (int i=0;i<values.length();i++) 
			mapOut.appendInt(key, values[i]);	
		return mapOut;
	}//endregion

	//region Function GetBodyArray
	// returns an array of bodies stored in map
	Body[] GetBodyArray(Map mapIn)
	{ 
		Body bodies[0];
		for (int i=0;i<mapIn.length();i++) 
			if (mapIn.hasBody(i))
				bodies.append(mapIn.getBody(i));
	
		return bodies;
	}//endregion

	//region Function SetBodyArray
	// sets an array of bodies in map
	Map SetBodyArray(Body bodies[])
	{ 
		Map mapOut;
		for (int i=0;i<bodies.length();i++) 
			mapOut.appendBody("bd", bodies[i]);	
		return mapOut;
	}//endregion

	//region Function GetPlaneProfileArray
	// returns an array of PlaneProfiles stored in map
	PlaneProfile[] GetPlaneProfileArray(Map mapIn)
	{ 
		PlaneProfile pps[0];
		for (int i=0;i<mapIn.length();i++) 
			if (mapIn.hasPlaneProfile(i))
				pps.append(mapIn.getPlaneProfile(i));
	
		return pps;
	}//endregion

	//region Function SetPlaneProfileArray
	// sets an array of PlaneProfiles in map
	Map SetPlaneProfileArray(PlaneProfile pps[])
	{ 
		Map mapOut;
		for (int i=0;i<pps.length();i++) 
			mapOut.appendPlaneProfile("pp", pps[i]);	
		return mapOut;
	}//endregion

//End ArrayToMapFunctions //endregion 	 	


//region Function ZoneIndexOfPainter
	// returns the zoneindex of the painter filter, 99 if invalid
	int ZoneIndexOfPainter(String name)
	{ 
		int zoneIndex=99;
		String fullName = sPainterCollection+name; 
		PainterDefinition pd(fullName);
		if (pd.bIsValid())
		{ 
			String filter = pd.filter();
			filter.replace(" ", "");
			String tokens[] = filter.tokenize("=");
			for (int i=0;i<tokens.length()-1;i++) 
			{ 
				if (tokens[i].find("ZoneIndex", 0, false) >- 1)
				{ 
					String token = tokens[i + 1];
					int x = token.find(")",0, false);
					if (x>-1)
						token = token.left(x);
					zoneIndex = token.atoi();
					break;
				}				 
				 
			}//next i
		}		
		return zoneIndex;
	}//endregion

//region Function RemovePainterByZone
	// removes painters which refer to the specified zone index
	void RemovePainterByZone(String& painters[], int zone)
	{ 
		for (int i=painters.length()-1; i>=0 ; i--) 
		{ 
			int n = ZoneIndexOfPainter(painters[i]);
			if (n==zone)
				painters.removeAt(i);
			
		}//next i
			
		return;
	}//endregion

//region Function AcceptPainterByZone
	// accpets only painters which refer to the specified zone index
	void AcceptPainterByZone(String& painters[], int zone)
	{ 
		String out[0];
		for (int i=0;i<painters.length();i++) 
		{ 
			int n = ZoneIndexOfPainter(painters[i]);
			if (n==zone)
				out.append(painters[i]);
			
		}//next i
		painters = out;	
		return;
	}//endregion
	
//region Function GetBodyFromQuader
	// returns the body of a quader
	Body GetBodyFromQuader(Quader qdr)
	{ 
		CoordSys cs = qdr.coordSys();
		Vector3d vecX = cs.vecX();
		Vector3d vecY = cs.vecY();
		Vector3d vecZ = cs.vecZ();
		
		Body bd;
		if (qdr.dX()>dEps && qdr.dY()>dEps && qdr.dZ()>dEps)
		{ 
			bd = Body (qdr.pointAt(0, 0, 0), vecX, vecY, vecZ, qdr.dX(), qdr.dY(), qdr.dZ(), 0, 0, 0);	
		}
			
		return bd;
	}//endregion	

//region Function RoundToStep
	// rounds to a given ceiling, a negative value rounds down, a positive rounds up, sgn will be kept
	double RoundToStep(double value, double step)
	{ 
	// step = 0: do not round	
        if (step == 0 || value == 0)
        {
        	return value;
        }
          
        int sgn = abs(value) / value;
        double quotient = abs(value / step);
        int roundedQuotient =quotient;
        
        int bRoundUp =((step > 0 ? 1 :- 1) * (value > 0 ? 1 :- 1)) > 0;//step<0;// 
        
        if (bRoundUp)
	        roundedQuotient=quotient+ 0.999999999;
		value = roundedQuotient * abs(step)*sgn;
        return value;
	
	}//endregion


//region Function EntityCoordSys
	// returns the coordSys of the given entity (genbeam, truss)
	// the coordSys will be aligned with the given face where the longest of the remaining dimension of the body expresses vecX
	CoordSys EntityCoordSys(Entity ent, Body bd, Vector3d vecFace)
	{ 
		CoordSys cs;
		GenBeam gb = (GenBeam)ent;
		TrussEntity te = (TrussEntity)ent;
		if (gb.bIsValid())
		{
			cs= gb.coordSys();
			if (cs.vecX().isParallelTo(vecFace))
			{ 
				double dA = bd.lengthInDirection(cs.vecY());
				double dB = bd.lengthInDirection(cs.vecZ());
				if (dA>=dB)
					cs = CoordSys(cs.ptOrg(), cs.vecY(), cs.vecY().crossProduct(-vecFace), vecFace);
				else
					cs = CoordSys(cs.ptOrg(), cs.vecZ(), cs.vecZ().crossProduct(-vecFace), vecFace);	
			}
		}
		else if (te.bIsValid())
		{
			cs= te.coordSys();
			double dA = bd.lengthInDirection(cs.vecX());
			double dB = bd.lengthInDirection(cs.vecY());
			if (dA>=dB)
				cs = CoordSys(bd.ptCen(), cs.vecX(), cs.vecY().crossProduct(-vecFace), vecFace);
			else
				cs = CoordSys(bd.ptCen(), cs.vecY(), cs.vecY().crossProduct(-vecFace), vecFace);			
		}
		else
			reportNotice("\nEntityCoordSys: warning unsupported type");
		return cs;
	}//endregion



//region Function CollectContactCandidates
	// returns entities which are candidates for contact testing
	Entity[] CollectContactCandidates(PlaneProfile shadows[], Entity ents[], PlaneProfile ppRange)
	{ 
		Entity candidates[0];
		if (shadows.length()!=ents.length())
		{ 
			reportNotice("\nCollectContactCandidates: unexpected error");
			return candidates;
		}
	// find intersecting glueable areas
		for (int i=0;i<shadows.length();i++) 
		{ 
			PlaneProfile shadow= shadows[i]; 
			if (shadow.intersectWith(ppRange))
			{ 
				candidates.append(ents[i]);
				//{Display dpx(i); dpx.draw(shadow, _kDrawFilled,20);}
			}
			 
		}//next j			

		return candidates;
	}//endregion

//region Function CreateBodyFromProfile
	// returns a body similar to sheet.dbCreate(profile, thickness)
	Body CreateBodyFromProfile(PlaneProfile pp, double dThickness, int flag)
	{ 
		Body bd;
		
		CoordSys cs = pp.coordSys();
		Vector3d vecZ = cs.vecZ();
		
	// resolve into single voids
		PLine rings[] = pp.allRings(true, false);
		PLine openings[] = pp.allRings(false, true);		

		for (int r=0;r<rings.length();r++) 
		{ 
			Body bdr(rings[r],vecZ*dThickness ,flag);
			for (int r=0;r<openings.length();r++) 
				bdr.subPart(Body(openings[r], vecZ * dThickness * 3 , 0));
			
			if (bdr.volume()>pow(dEps,3))
			{ 
				bd.addPart(bdr);
				//if (bDebug){Display dpx(cnt+r); dpx.draw(ppr, _kDrawFilled,20);}
			}				
		}//next r
		
		return bd;
	}//endregion

//region Function GetBodies
	// returns the bodies of the entities
	Body[] GetBodies(Entity ents[], Vector3d vecFace)
	{ 
		Body bodies[0];
		for (int i=0;i<ents.length();i++) 
		{ 
			GenBeam gb = (GenBeam)ents[i];
			TrussEntity te = (TrussEntity)ents[i];
			
			Body bd;
			if (gb.bIsValid())
				bd = gb.envelopeBody(false, true);
			else if(te.bIsValid())
			{
				bd = te.realBody();
				
//				CoordSys cs = EntityCoordSys(te, bd, vecFace);
//				
//			// simplify
//				PlaneProfile pp = bd.shadowProfile(Plane(bd.ptCen(), cs.vecY()));
//				pp.removeAllOpeningRings();
//				Body bdSimple = CreateBodyFromProfile(pp, bd.lengthInDirection(cs.vecY()));
//				if (!bdSimple.isNull())
//					bd = bdSimple;
			}

	
			bodies.append(bd);
			 
		}//next i
		
		return bodies;
	}//endregion	
	
//region Function StretchPlaneProfileInDir
	// stretches the profile in the given direction
	void StretchPlaneProfileInDir(PlaneProfile& pp, Vector3d vecDir, double dist)//, int bStretchOpenings)
	{ 
		Vector3d vecZ = pp.coordSys().vecZ();
		Point3d pts[] = pp.getGripEdgeMidPoints();
		
		for (int i=0;i<pts.length();i++) 
		{ 
			Point3d pt1 = pts[i];
			Point3d pt2 = pt1 + vecDir * dEps;
			if (pp.pointInProfile(pt2)==_kPointOutsideProfile)
			{ 
				pp.moveGripEdgeMidPointAt(i, vecDir * dist);
				vecDir.vis(pt1, 4);
			}
		}
		return pp;
	}//endregion
	
//region Function GetSurfacesInDir
	// returns the surface planeprofiles in the given direction
	PlaneProfile[] GetSurfacesInDir(Body bd, Vector3d vecDir, int bOnlyCodirectional)
	{ 
		Map m;
		m.setBody("Body", bd);
		PlaneProfile pps[] = m.getBodyAsPlaneProfilesList("SimpleBody");
		for (int i=pps.length()-1; i>=0 ; i--) 
		{ 
			Vector3d vecZ = pps[i].coordSys().vecZ();
			if (bOnlyCodirectional && !vecZ.isCodirectionalTo(vecDir))
				pps.removeAt(i);
			else if (!bOnlyCodirectional && vecZ.dotProduct(vecDir)<0)
				pps.removeAt(i);
				
		}//next i
//		for (int i=0;i<pps.length();i++) 
//			{Display dpx(1); dpx.draw(pps[i], _kDrawFilled,20);} 
		
		return pps;
	}//endregion

//region Function IsCoplanarTo
	// returns if two planeprofiels are coplanar
	int IsCoplanarTo(PlaneProfile pp1, PlaneProfile pp2)
	{ 
		int bIsCoplanar;
		
		CoordSys cs1 = pp1.coordSys();
		CoordSys cs2 = pp2.coordSys();
		Vector3d vecZ1 = cs1.vecZ();
		Vector3d vecZ2 = cs2.vecZ();
		Point3d ptOrg1= cs1.ptOrg();
		Point3d ptOrg2= cs2.ptOrg();
		
		if (vecZ1.isParallelTo(vecZ2) && abs(vecZ1.dotProduct(ptOrg1-ptOrg2))<dEps)
			bIsCoplanar = true;
		return bIsCoplanar;
	}//endregion



//endregion 


//region JIG
	
	
//endregion 



//region Painters
	String sPainters[0],sAllPainters[] = PainterDefinition().getAllEntryNames().sorted();

	int nPainterManagementMode;
	
	for (int i=0;i<sAllPainters.length();i++) 
	{ 
		int bAdd = sAllPainters[i].find(sPainterCollection,0,false)==0;// && nPainterManagementMode>0;
		
		if (bAdd)
		{
			PainterDefinition pd(sAllPainters[i]);
			if (!pd.bIsValid())
			{ 
				continue;
			}
			
		// add painter name	
			String name = sAllPainters[i];
			if(nPainterManagementMode==0)
				name = name.right(name.length() - sPainterCollection.length());
			if (sPainters.findNoCase(name,-1)<0)
			{
				sPainters.append(name);
			}		
		}		 
	}//next i


//region Function CollectExistingZones
	// returns an array of zone indices
	int[] CollectExistingZones()
	{ 
		Entity ents[] = Group().collectEntities(true, Element(), _kModelSpace);
		int nZones[] = { };
		
		for (int i=0;i<ents.length();i++) 
		{ 
			Element el= (Element)ents[i]; 
			if (el.bIsValid())
				for (int z=-5;z<6;z++) 
					if (el.zone(z).dH()>dEps && nZones.find(z)<0)
						nZones.append(z);
						
			if (nZones.length()==11)
				break;
		}//next i
		return nZones;
	}//endregion	


	// add default painters if none exists
	int nDefaultZones[] ={ 1, 0 ,- 1};
	int nAllZones[] = CollectExistingZones();
	if (nAllZones.length()>0)
		nDefaultZones = nAllZones;
	for (int i=0;i<nDefaultZones.length();i++) 
	{ 
		int zoneIndex=nDefaultZones[i];
	// check if a painter exists referring to this zone
		int bExist;
		for (int j=0;j<sPainters.length();j++) 
		{ 
			int zoneIndexPainter = ZoneIndexOfPainter(sPainters[j]);
			if (zoneIndex==zoneIndexPainter)
			{ 
				bExist;
				break;
			}
		}//next j
		
		if (!bExist)
		{ 
			String name = T("|Zone| ") + zoneIndex;
			String fullName = sPainterCollection+name;
			PainterDefinition pd(fullName);
			if (!pd.bIsValid())
			{ 
				pd.dbCreate();
				if (zoneIndex==0)
				{
					pd.setType("Entity");
					pd.setFilter("(ZoneIndex = " + zoneIndex + ") and (DxfName = 'HSB_BEAMENT' or DxfName = 'HSBDBSETRUSS')");
				}
				else
				{
					pd.setType("GenBeam");
					pd.setFilter("ZoneIndex = " + zoneIndex);	
				}
				pd.setFormat("@(ElementNumber:D)");
				sPainters.append(name);
			}
		}

		
	}//next i

	//sPainters.insertAt(0, tDefaultEntry);		
//endregion 

//region Properties #PR
category = T("|Tool|");
	String tTTGlue = T("|Glueing|"), tTTNail = T("|Nailing|"), sToolTypes[] ={ tTTGlue, tTTNail};
	String sToolTypeName=T("|Type|");	
	PropString sToolType(nStringIndex++,sToolTypes.sorted() , sToolTypeName);	
	sToolType.setDescription(T("|Defines the ToolType|"));
	sToolType.setCategory(category);
	sToolType.setControlsOtherProperties(true);

	String sToolWidthName=T("|Width|");	
	PropDouble dToolWidth(nDoubleIndex++, U(5), sToolWidthName);	
	dToolWidth.setDescription(T("|Defines the ToolWidth|"));
	dToolWidth.setCategory(category);

	String sSpacingName=T("|Spacing|");	
	PropDouble dSpacing(nDoubleIndex++, U(200), sSpacingName);	
	dSpacing.setDescription(T("|Defines the spacing of a nailing line|"));
	dSpacing.setCategory(category);

	String sToolIndexName=T("|Tool Index|");	
	int nToolIndexs[]={1,2,3};
	PropInt nToolIndex(nIntIndex++, nToolIndexs, sToolIndexName);	
	nToolIndex.setDescription(T("|Defines the index of the tool.|"));
	nToolIndex.setCategory(category);



category = T("|Zone B|");
	String sPaintersB[0];sPaintersB = sPainters;
	RemovePainterByZone(sPaintersB, 0);
	String sFilterBName=T("|Upper Zone|");	
	PropString sFilterB(nStringIndex++, sPaintersB, sFilterBName);	
	sFilterB.setDescription(T("|Defines the upper zone of the tooling|"));
	sFilterB.setCategory(category);
	sFilterB.setControlsOtherProperties(true);

	String sMergeName=T("|Merge Value|");	
	PropDouble dMerge(nDoubleIndex++, U(0), sMergeName);	
	dMerge.setDescription(T("|The shape of the profiles to be glued will be merged if an intersection can be found with the given value|"));
	dMerge.setCategory(category);	
	
	String sOffsetBName=T("|Start/End Offset|");	
	PropDouble dOffsetB(nDoubleIndex++, U(0), sOffsetBName);	
	dOffsetB.setDescription(T("|Defines a tool's range by specifying its starting and ending offsets relative to its associated entity.|"));
	dOffsetB.setCategory(category);

category = T("|Zone A|");
	String sPaintersA[0];sPaintersA = sPainters;
	AcceptPainterByZone(sPaintersA, 0);
	//sPaintersA.insertAt(0, tDefaultEntry);
	String sFilterAName=T("|Lower Zone|");	
	PropString sFilterA(nStringIndex++, sPaintersA, sFilterAName);	
	sFilterA.setDescription(T("|Defines the lower zone of the tooling|"));
	sFilterA.setCategory(category);
	sFilterA.setControlsOtherProperties(true);

	String sOffsetAName=T("|Start/End Offset Lower|");	
	PropDouble dOffsetA(nDoubleIndex++, U(0), sOffsetAName);	
	dOffsetA.setDescription(T("|Defines a tool's range by specifying its starting and ending offsets relative to its associated entity.|"));
	dOffsetA.setCategory(category);

	if (sPaintersB.length()<1 || sPaintersA.length()<1)
	{ 
		reportNotice("\n" + T("|Unexpected error collecting required painter definitions.|"));
		eraseInstance();
		return;
	}

	
	
	

//End Properties//endregion 

//region Function setReadOnlyFlagOfProperties
	// sets the readOnlyFlag
	void setReadOnlyFlagOfProperties()
	{ 	
		dToolWidth.setReadOnly(sToolType == tTTGlue ? false: _kHidden);
		dSpacing.setReadOnly(sToolType == tTTNail ? false: _kHidden);
		if (sPaintersB.length()>0 && sPaintersB.findNoCase(sFilterB,-1)<0)
			sFilterB.set(sPaintersB[0]);
	
	// add entries which are below selected B
		int nZoneB = ZoneIndexOfPainter(sFilterB);	
		if (abs(nZoneB)>1)
		{ 
			int sgn = nZoneB / abs(nZoneB);
			for (int i=0;i<sPainters.length();i++) 
			{ 
				int nZone = ZoneIndexOfPainter(sPainters[i]);
				if (nZone!=0 && (sgn>0 && nZone<nZoneB) ||(sgn<0 && nZone>nZoneB) &&  sPaintersA.findNoCase(sPainters[i],-1)<0)
					sPaintersA.append(sPainters[i]);	 
			}//next i
			sPaintersA = sPaintersA.sorted();
			sFilterA.setEnumValues(sPaintersA);
		}
		if (sPaintersA.length()>0 && sPaintersA.findNoCase(sFilterA,-1)<0)
			sFilterA.set(sPaintersA[0]);				
		sFilterA.setReadOnly(sPaintersA.length()<2 && !bDebug?true:false);		
		
//		Property.setReadOnly(HideCondition?_kHidden:false);
		return;
	}//endregion	

//region OnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
	// silent/dialog
		if (_kExecuteKey.length()>0 && TslInst().getListOfCatalogNames(scriptName()).findNoCase(_kExecuteKey,-1)>-1)
			setPropValuesFromCatalog(_kExecuteKey);						
	// standard dialog	
		else	
		{
			setPropValuesFromCatalog(tLastInserted);
			setReadOnlyFlagOfProperties();
			while (showDialog("---") == _kUpdate) // _kUpdate means a controlling property changed.	
			{ 
				setReadOnlyFlagOfProperties(); // need to set hidden state
			}						
		}
		setReadOnlyFlagOfProperties();


	// create TSL
		TslInst tslNew;
		GenBeam gbsTsl[] = {};							
		Map mapTsl;	
		mapTsl.setInt("mode", 2);// Distribution mode
		int nProps[]={nToolIndex};			
		double dProps[]={dToolWidth,dSpacing, dMerge, dOffsetB,dOffsetB};				
		String sProps[]={sToolType, sFilterB, sFilterA};
	

	// prompt for elements
		PrEntity ssE(T("|Select elements, <Enter> to select  individual genbeams and/or trusses|"), Element());
	  	if (ssE.go())
			_Element.append(ssE.elementSet());
		
	// Groups of individuals creation		
		if (_Element.length()<1)
		{ 
			ssE = PrEntity(T("|Select genbeams and/or trusses|"), GenBeam());
			ssE.addAllowedClass(TrussEntity());
			Entity entsSet[0];
		  	if (ssE.go())
				entsSet.append(ssE.set());	
				
		// Collect groups beloning to the same element
			Map maps;
			for (int i=0;i<entsSet.length();i++) 
			{ 
				Entity ent = entsSet[i];
				Element el = ent.element();
				if (!el.bIsValid())
				{ 
					continue;
				}
				else
				{ 
					String key = el.number();
					if (maps.hasMap(key))
					{ 
						Map m = maps.getMap(key);
						Entity ents[] = m.getEntityArray("ent[]", "", "ent");
						ents.append(ent);
						m.setEntityArray(ents, true, "ent[]", "", "ent");
						maps.setMap(key, m);
					}
					else
					{ 
						Entity ents[] ={ent};
						Map m;
						m.setEntity("element", el);
						m.setEntityArray(ents, true, "ent[]", "", "ent");
						maps.setMap(key, m);				
					}	
				}				 
			}//next i
			
		// Groups of individuals	
			for (int i=0;i<maps.length();i++) 
			{ 
				Map m = maps.getMap(i);
				Entity ents[] = m.getEntityArray("ent[]", "", "ent");
				Entity entEl = m.getEntity("element");
				Element el = (Element)entEl;
				
				mapTsl.setEntityArray(ents, true, "ent[]", "", "ent");
				Entity entsTsl[] = {el};
				Point3d ptsTsl[] = {el.ptOrg()};
				tslNew.dbCreate(scriptName() , el.vecX() ,el.vecY(),gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);			
					 
			}//next i	
			eraseInstance();
			return;				
		}

	// Element creation					
		for (int i=0;i<_Element.length();i++) 
		{ 
			Element el = _Element[i]; 
			Entity entsTsl[] = {el};
			Point3d ptsTsl[] = {el.ptOrg()};
			tslNew.dbCreate(scriptName() , el.vecX() ,el.vecY(),gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);			
				 
		}//next i

		eraseInstance();
		return;
	}	
	setReadOnlyFlagOfProperties();
//endregion

//region Standards
	Element el = _Element.length() > 0? _Element[0] : Element();
	if (!el.bIsValid())
	{ 
		reportNotice("\n" + scriptName() + T(": |invalid element reference.|"));
		eraseInstance();
		return;
	}
	Vector3d vecX = el.vecX();
	Vector3d vecY = el.vecY();
	Vector3d vecZ = el.vecZ();
	Point3d ptOrg = el.ptOrg();

	// get individual set or all entities of element
	Entity ents[] = _Map.getEntityArray("ent[]", "", "ent");
	if (ents.length()<1)
	{
		ents= el.elementGroup().collectEntities(true, Entity(), _kModelSpace);
	}
	
	int nZoneB = ZoneIndexOfPainter(sFilterB);
	ElemZone zoneB = el.zone(nZoneB);

	Vector3d vecFace = zoneB.vecZ();		
	PainterDefinition pdB(sPainterCollection + sFilterB);
	setDependencyOnDictObject(pdB);
	Entity entsB[] = pdB.filterAcceptedEntities(ents);
	
	int nZoneA = ZoneIndexOfPainter(sFilterA);
	ElemZone zoneA = el.zone(nZoneA);
	
	PainterDefinition pdA(sPainterCollection + sFilterA);
	setDependencyOnDictObject(pdA);
	Entity entsA[] = pdA.filterAcceptedEntities(ents);



// Invalid set
	if (entsA.length()<1 || entsB.length()<1)
	{ 
		String msg;
		if (entsA.length() < 1 && entsB.length() < 1)
		{ 
			msg = T("|Could not find any entities in zones| ") + nZoneA + " + "+ nZoneB;
		}
		if (entsA.length() < 1)
		{
			msg = T("|Could not find any entities in zone| ")+ nZoneA;
		}
		else if (entsB.length() < 1)
			msg = T("|Could not find any entities in zone| ")+ nZoneB;

		if (bDebug)
		{
			msg += "\n" + T("|Review element| " + el.number());
			{Display dpxs(1); dpxs.textHeight(U(100));dpxs.draw(scriptName(),_Pt0, _XW,_YW,1,0,_kDevice);}
		}
		else
			msg += "\n" + T("|Tool will be erased from element| " + el.number());
		reportNotice("\n" + msg);
		if (!bDebug)
		{
			eraseInstance();
			return;
		}
	}

	PlaneProfile ppNN = el.noNailProfile(nZoneB);
	ppNN.unionWith(el.noNailProfile(nZoneA));
	//{Display dpx(1); dpx.draw(ppNN, _kDrawFilled,20);}


	Body bodiesB[] = GetBodies(entsB, -vecFace);
	Body bodiesA[] = GetBodies(entsA, -vecFace);
	


// Set beam width if not set and in nailing mode: roof elements if imported / created from IFC
	ElementRoof elr = (ElementRoof)el;
	if (nZoneA == 0 && elr.bIsValid() && elr.dBeamWidth()<=dEps && sToolType==tTTNail)
	{ 
		double max;
		for (int i=0;i<bodiesA.length();i++) 
		{ 
			double d = bodiesA[i].lengthInDirection(vecZ);
			if (d>max)
				max = d;
			 
		}//next i
		if (max > 0 )
			elr.setDBeamWidth(max);
		
	}
	
	
	
	
	setDependencyOnEntity(el);
	assignToElementGroup(el, true, nZoneB, 'E');
	addRecalcTrigger(_kGripPointDrag, "_Pt0");
	int bDrag = _bOnGripPointDrag && _kExecuteKey == "_Pt0";
	
//endregion 	

//region Trigger AddEntities
	String sTriggerAddEntities = T("|Add Entities|");
	addRecalcTrigger(_kContextRoot, sTriggerAddEntities );
	if (_bOnRecalc && _kExecuteKey==sTriggerAddEntities)
	{
		PrEntity ssE(T("|Select genbeams and/or trusses|"), GenBeam());
		ssE.addAllowedClass(TrussEntity());
		Entity entsSet[0];
	  	if (ssE.go())
			entsSet.append(ssE.set());	
			
		for (int i = 0; i < entsSet.length(); i++)
		{
			Entity ent = entsSet[i];
			Element eli = ent.element();
			if (!eli.bIsValid() || el != eli)
			{
				continue;
			}
			if (ents.find(ent)<0)
			{ 
				ents.append(ent);
			}	
		}
		_Map.setEntityArray(ents, true, "ent[]", "", "ent");
		setExecutionLoops(2);
		return;
	}//endregion	

//region Trigger RemoveEntities
	String sTriggerRemoveEntities = T("|Remove Entities|");
	addRecalcTrigger(_kContextRoot, sTriggerRemoveEntities );
	if (_bOnRecalc && _kExecuteKey==sTriggerRemoveEntities)
	{
		PrEntity ssE(T("|Select genbeams and/or trusses|"), GenBeam());
		ssE.addAllowedClass(TrussEntity());
		Entity entsSet[0];
	  	if (ssE.go())
			entsSet.append(ssE.set());	
			
		for (int i = 0; i < entsSet.length(); i++)
		{
			Entity ent = entsSet[i];
			int n = ents.find(ent);
			if (n>-1)+
				ents.removeAt(n);
		}
		_Map.setEntityArray(ents, true, "ent[]", "", "ent");
		setExecutionLoops(2);
		return;
	}//endregion

//region Trigger CreateNaillines
	int bCreateNail;
	String sTriggerCreateNaillines = T("|Create Naillines|");
	if (sToolType==tTTNail)
		addRecalcTrigger(_kContextRoot, sTriggerCreateNaillines );
	if (_bOnRecalc && _kExecuteKey==sTriggerCreateNaillines)
	{
		bCreateNail = true;
	}//endregion	

//region Collect bottom face profile groups
	Map maps;
	for (int i=0;i<bodiesB.length();i++) 
	{ 
		Body bd = bodiesB[i];
		GenBeam gb = (GenBeam)entsB[i];
		if (gb.bIsValid())
		{ 
			Vector3d vecXB = gb.vecX();
			Vector3d vecYB = vecXB.crossProduct(vecFace);
			
			Point3d pt = gb.ptCen() - vecFace * .5 * gb.dD(vecFace);
			Plane pn(pt, - vecFace);
			CoordSys cs(pt, vecXB, vecYB, -vecFace);
			PlaneProfile pp (cs);
			pp.unionWith(bd.extractContactFaceInPlane(pn, dEps));
			pp.subtractProfile(ppNN);// subtract no nail zones
			//pp.vis(i);
			
			if (bDrag || bDebug)
			{
				Display dpDrag(-1);
				dpDrag.trueColor(lightblue, 60);
				dpDrag.draw(pp, _kDrawFilled);
			}	
			
			double dZDist = RoundToStep(vecZ.dotProduct(ptOrg - pt), U(1));
			String key = "Z_"+dZDist;
			
			if (maps.hasMap(key))
			{ 
				Map m = maps.getMap(key);
				Entity ents[] = m.getEntityArray("ent[]", "", "ent");
				PlaneProfile pps[] = GetPlaneProfileArray(m);
				
				ents.append(gb);
				pps.append(pp);
				m = SetPlaneProfileArray(pps);
				m.setEntityArray(ents, true, "ent[]", "", "ent");
				maps.setMap(key, m);
			}
			else
			{ 
				Entity ents[] ={ gb};
				PlaneProfile pps[]={ pp}; 
				Map m;
				m = SetPlaneProfileArray(pps);
				m.setEntityArray(ents, true, "ent[]", "", "ent");
				maps.setMap(key, m);				
			}
			

			
		}
		bodiesB[i].vis(i); 
		 
	}//next i		
//endregion 	

//region Collect Shadows
	PlaneProfile ppShadows[0];
	for (int i=0;i<bodiesA.length();i++)
	{
		CoordSys cs = EntityCoordSys(entsA[i], bodiesA[i], vecZ);
		cs.vis(4);
		PlaneProfile pp(cs);
		pp.unionWith(bodiesA[i].shadowProfile(Plane(cs.ptOrg(), vecFace)));
		ppShadows.append(pp);
		//{Display dpx(1); dpx.draw(pp, _kDrawFilled,20);}
		//if (bDebug)
		//bodiesA[i].vis(i);	
	}
//endregion 

//region Collect Contact faces for each detected plane
	// this buffers all contact faces as looping through all combinations could be a performance issue
	Map mapContacts[0]; // the map array is synchronized with entsA, bodiesA etc
	for (int i=0;i<bodiesA.length();i++)
	{ 
		Body& bd = bodiesA[i];
		CoordSys cs = EntityCoordSys(entsA[i], bd, vecZ);
		
	// Collect surfaces (simplify the solid for trusses)
		Body bdSurface = bd;
		if (entsA[i].bIsKindOf(TrussEntity()))
		{ 
			PlaneProfile pp = bd.shadowProfile(Plane(bd.ptCen(), cs.vecY()));
			pp.removeAllOpeningRings();
			Body bdSimple = CreateBodyFromProfile(pp, bd.lengthInDirection(cs.vecY()),0);
			if (!bdSimple.isNull())
			{
				bdSurface = bdSimple;
						
			}
		}
		PlaneProfile ppSurfaces[] = GetSurfacesInDir(bdSurface, vecFace, true); //bOnlyCodirectional	
		
		PlaneProfile ppContacts[0];
		bd.vis(i);
		for (int j=0;j<maps.length();j++) 	
		{ 
			Map m = maps.getMap(j);
			PlaneProfile pps[] = GetPlaneProfileArray(m); 
			if (pps.length()<1){ continue;}
			
			PlaneProfile pp = pps.first();
			CoordSys csj = pp.coordSys();
			Plane pn(csj.ptOrg(), csj.vecZ());
			
			PlaneProfile ppContact(CoordSys(csj.ptOrg(), cs.vecX(), cs.vecY(), cs.vecZ()));
			for (int x=0;x<ppSurfaces.length();x++) 
			{ 
				
				int bIsCoplanar = IsCoplanarTo(ppSurfaces[x], pp);
				if (bIsCoplanar)
				{
					ppContact.unionWith(ppSurfaces[x]); 
				}
			}//next x
			
			//{Display dpx(j+1); dpx.draw(ppContact, _kDrawFilled,10);}
			//PlaneProfile ppc = bd.extractContactFaceInPlane(Plane(ppContact.coordSys().ptOrg(),ppContact.coordSys().vecZ() ), dEps);

			if (ppContact.area()>pow(dEps,2))//ppContact.intersectWith(ppc))//	
			{
				ppContacts.append(ppContact);
			
				if (bDrag || bDebug)
				{
					Display dpDrag(-1);
					dpDrag.trueColor(darkyellow, 60);
					dpDrag.draw(ppContact, _kDrawFilled);
				}
				
			}
			//{Display dpx(i+1); dpx.draw(ppContact, _kDrawFilled,80);}
		
		}
		Map m = SetPlaneProfileArray(ppContacts);
		mapContacts.append(m);
	}
	
//endregion 	

//region Loop by Z-Plane Groups and collect all possible segements
	LineSeg segs[0];
	for (int j=0;j<maps.length();j++) 
	{ 
		Map m = maps.getMap(j);
		
		Entity ents[] = m.getEntityArray("ent[]", "", "ent");
		PlaneProfile pps[] = GetPlaneProfileArray(m); 
		if (pps.length()<1){ continue;}
		
		PlaneProfile ppsX[0];
		if (dMerge>dEps)
		{ 
			CoordSys cs = pps.first().coordSys();
			PlaneProfile ppZone(cs);
			
			PLine openings[0];
			for (int i=0;i<pps.length();i++) 
			{ 
				PlaneProfile pp = pps[i];
				openings.append(pp.allRings(false, true));
				pp.shrink(-dMerge);
				ppZone.unionWith(pp);	 
			}//next i
			ppZone.shrink(dMerge);
			
			PLine rings[]=ppZone.allRings(true, false);
			for (int r=0;r<rings.length();r++) 
			{ 
				PlaneProfile pp(cs);
				pp.joinRing(rings[r],_kAdd);
				for (int o=0;o<openings.length();o++) 
					pp.joinRing(openings[o],_kSubtract);
				ppsX.append(pp);	
			}//next r
		}
		else
			ppsX = pps;


		for (int i=0;i<ppsX.length();i++) 
		{ 
			
			CoordSys cs = ppsX[i].coordSys();
			Plane pn(cs.ptOrg(), cs.vecZ());
		
			//{Display dpx(6); dpx.draw(ppsX[i], _kDrawFilled,80);}

			Entity candits[] = CollectContactCandidates(ppShadows, entsA, ppsX[i]);
			for (int j2 = 0; j2 < candits.length(); j2++)
			{
				int n = entsA.find(candits[j2]);
				if (n < 0) { continue; }
				PlaneProfile pp = ppsX[i];
				
				Map mapContact = mapContacts[n];
				PlaneProfile ppContacts[] = GetPlaneProfileArray(mapContact);
				
				PlaneProfile ppContact;
				for (int c = 0; c < ppContacts.length(); c++)
				{ 
					CoordSys csc = ppContacts[c].coordSys();
					if (abs(vecFace.dotProduct(cs.ptOrg()-csc.ptOrg()))<dEps)
					{ 
						ppContact = ppContacts[c];
						break;
					}
				}

			// get tool area from contact
				Vector3d vecXj = ppContact.coordSys().vecX();
				Vector3d vecYj = ppContact.coordSys().vecY();
				double dX = ppContact.dX();
				double dY = dToolWidth >= dEps ?dToolWidth : dEps;
				Point3d ptm = ppContact.ptMid();
				Vector3d vec = .5 * (vecXj * (dX-2*dOffsetA) + vecYj * dY);//
				PlaneProfile ppTool; 
				ppTool.createRectangle(LineSeg(ptm - vec, ptm + vec), vecXj, vecYj);

			// shorten top pp				
				StretchPlaneProfileInDir(pp, -vecXj, -dOffsetB);
				StretchPlaneProfileInDir(pp, vecXj, -dOffsetB);


				if (!ppContact.intersectWith(pp))
				{ 
					continue;					
				}
				
				if (!ppContact.intersectWith(ppTool))
				{ 
					continue;					
				}				

				ptm = ppContact.ptMid();
				LineSeg splits[] = ppContact.splitSegments(LineSeg(ptm - vecXj * U(10e4), ptm + vecXj * U(10e4)), true);
				segs.append(splits);
//				if (dToolWidth>dEps)
//				{
//					Display dpx(nToolIndex); 
//					dpx.draw(ppContact, _kDrawFilled,10);
//				}
					
			}// next j2
		}// next i
	}//next j
		
//endregion 

//region Dispaly, write SubMapX and set Pt0
	Map mapX;
	Point3d ptsSeg[0];
	for (int i=0;i<segs.length();i++) 
		ptsSeg.append(segs[i].ptMid()); 
	if (ptsSeg.length()>0)
		_Pt0.setToAverage(ptsSeg);
	
	Display dp(nToolIndex);
	dp.showInDxa(true);
	dp.elemZone(el, nZoneA, 'E');
	dp.showDuringSnap(false);
	
	if (sToolType==tTTGlue)
	{ 
		for (int i=0;i<segs.length();i++)
		{ 
			Point3d ptStart =segs[i].ptStart();
			Point3d ptEnd =segs[i].ptEnd();
			Vector3d vecXS = ptEnd - ptStart; vecXS.normalize();
			Vector3d vecYS = vecXS.crossProduct(-vecFace);
		
			Map m;
			m.setInt("ToolIndex", nToolIndex);
			m.setInt("Zone", nZoneA);
			m.setPoint3d("ptStart", ptStart);
			m.setPoint3d("ptEnd", ptEnd);
			
			if (dToolWidth>dEps)
			{
				PLine rect; 
				rect.createRectangle(LineSeg(ptStart - vecYS * .5 * dToolWidth, ptEnd + vecYS * .5 * dToolWidth), vecXS, vecYS);
				m.setPLine("Shape", rect);
				dp.draw(PlaneProfile(rect), _kDrawFilled,40);
			}
			mapX.appendMap("Glue", m);
		}
		
		if (dToolWidth<=dEps)
			dp.draw(segs);
		
		_ThisInst.setSubMapX("Glue[]", mapX);
	}
	else if (sToolType==tTTNail)
	{ 
		dp.draw(segs);
		
		_ThisInst.removeSubMapX("Glue[]");
		for (int i=0;i<segs.length();i++)
		{ 
			
			Point3d ptStart =segs[i].ptStart();
			Point3d ptEnd =segs[i].ptEnd();
			
			ElemNail enl(nZoneB, ptStart, ptEnd, dSpacing, nToolIndex);
							
			
			if (bCreateNail)
			{ 
				NailLine nl; nl.dbCreate(el, enl);
				nl.setColor(nZoneB); //set color of Nailing line				
			}
			else
				el.addTool(enl);

		}
	}
		
	if (bCreateNail || (!bDebug && segs.length()<1))
	{ 
		eraseInstance();
		return;
	}
	
//endregion 
	
//
//
////region Distribution Mode
//	if (_Map.getInt("mode")==2)
//	{ 
//		bDebug = true;
//		
//		{Display dpx(nToolIndex); dpx.draw(segs);}
//
//		
//		if (!bDebug)
//			eraseInstance();
//		return;
//	}
////endregion 




#End
#BeginThumbnail

#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints">
        <int nm="BreakPoint" vl="1328" />
        <int nm="BreakPoint" vl="1052" />
        <int nm="BreakPoint" vl="866" />
        <int nm="BreakPoint" vl="825" />
        <int nm="BreakPoint" vl="697" />
        <int nm="BreakPoint" vl="1294" />
        <int nm="BreakPoint" vl="838" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-23733 initial version" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="3/19/2025 3:59:21 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End