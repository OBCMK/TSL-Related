#Version 8
#BeginDescription
#Versions
Version 2.7 19.06.2024 HSB-22278 a new property 'Prefix' has been added to support prefix based indexing of the assembly name
Version 2.6 31.05.2024 HSB-22130 Add command to highlight entities of the assembly 
Version 2.5 02.05.2024 HSB-21727 posnum assignment improved
Version 2.4 21.03.2024 HSB-21717 catching solid tolerances for posnum generation
Version 2.3 19.01.2024 HSB-21168 new properties to specify start posnum of assembly and its items
Version 2.2 01.12.2023 HSB-20820 new option to rotate coordSys
Version 2.1 24.11.2023 HSB-20646 comparison key ignores box location but considers assembly properties for posnum creation
Version 2.0 22.11.2023 HSB-20646 new property to enable/diable automatic numbering of assembeld genbeams, supporting massgroups as parent container if it contains genbeams
Version 1.9 12.09.2023 HSB-20036 assembly name (format) and information written to submapX "AssemblyDefinition.Name" and "AssemblyDefinition.Information"
Version 1.8 12.09.2023 HSB-20026 new read only property 'weight', base point set to point of gravity

Version 1.7 20.07.2023 HSB-19578 coordsys on legacy creation adjusted
Version 1.6 20.07.2023 HSB-19578 legacy creation based on stud assemblies added, bounding dimensions published as length, width and height
Version 1.5 20.07.2023 HSB-19490 property 'Name' renamed to 'Format' accepting format expressions, automatic posnum generation added
Version 1.4 20.04.2023 HSB-18761 bugfix collection entity is referenced and in block edit mode
Version 1.3 16.03.2023 HSB-15141 beta version of method to collect quader from collectionEntity renamed
Version 1.2 07.03.2023 HSB-18207 supports assemblies containing curved beams
Version 1.1 06.03.2023 HSB-18207 performance enhanced, new commands to alter coordinate system
Version 1.0 03.03.2023 HSB-18207 initial version of assembly definition


This tsl defines an assembly.


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 7
#KeyWords 
#BeginContents
//region Part #1
		
//region <History>
// #Versions
// 2.7 19.06.2024 HSB-22278 a new property 'Prefix' has been added to support prefix based indexing of the assembly name , Author Thorsten Huck
// 2.6 31.05.2024 HSB-22130 Add command to highlight entities of the assembly Author: Marsel Nakuci
// 2.5 02.05.2024 HSB-21727 posnum assignment improved , Author Thorsten Huck
// 2.4 21.03.2024 HSB-21717 catching solid tolerances for posnum generation , Author Thorsten Huck
// 2.3 19.01.2024 HSB-21168 new properties to specify start posnum of assembly and its items , Author Thorsten Huck
// 2.2 01.12.2023 HSB-20820 new option to rotate coordSys , Author Thorsten Huck
// 2.1 24.11.2023 HSB-20646 comparison key ignores box location for posnum creation but considers assembly properties , Author Thorsten Huck
// 2.0 22.11.2023 HSB-20646 new property to enable/diable automatic numbering of assembeld genbeams, supporting massgroups as parent container if it contains genbeams , Author Thorsten Huck
// 1.9 12.09.2023 HSB-20036 assembly name (format) and information written to submapX "AssemblyDefinition.Name" and "AssemblyDefinition.Information" , Author Thorsten Huck
// 1.8 12.09.2023 HSB-20026 new read only property 'weight', base point set to point of gravity , Author Thorsten Huck
// 1.7 20.07.2023 HSB-19578 coordsys on legacy creation adjusted , Author Thorsten Huck
// 1.6 20.07.2023 HSB-19578 legacy creation based on stud assemblies added, bounding dimensions published as length, width and height , Author Thorsten Huck
// 1.5 20.07.2023 HSB-19490 property 'Name' renamed to 'Format' accepting format expressions, automatic posnum generation added , Author Thorsten Huck
// 1.4 20.04.2023 HSB-18761 bugfix collection entity is referenced and in block edit mode , Author Thorsten Huck
// 1.3 16.03.2023 HSB-15141 beta version of method to collect quader from collectionEntity renamed , Author Thorsten Huck
// 1.2 07.03.2023 HSB-18207 supports assemblies containing curved beams , Author Thorsten Huck
// 1.1 06.03.2023 HSB-18207 performance enhanced, new commands to alter coordinate system , Author Thorsten Huck
// 1.0 03.03.2023 HSB-18207 initial version of assembly definition, Author Thorsten Huck
// 
/// <insert Lang=en>
/// Select entities to build an assembly
/// </insert>

// <summary Lang=en>
// This tsl defines an assembly.
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "AssemblyDefinition")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Add Entities|") (_TM "|Select tool|"))) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Remove Entities|") (_TM "|Select tool|"))) TSLCONTENT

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
	
	
	String tDisabledEntry = T("<|Disabled|>");
	String kPreviousPos = "previousPos";
//end Constants//endregion

//region Functions
	
	

	//region Function filterTslsByName
	// returns all tsl instances with a certain scriptname
	// ents: the array to search, if empty all tsls in modelspace are taken
	// names: the names of the tsls to be returned, all if empty
	TslInst[] FilterTslsByName(Entity ents[], String names[])
	{ 
		TslInst out[0];
		int bAll = names.length() < 1;
		
		if (ents.length()<1)
			ents = Group().collectEntities(true, TslInst(),  _kModelSpace);
		
		for (int i=0;i<ents.length();i++) 
		{ 
			TslInst t= (TslInst)ents[i]; 
			//reportNotice("\ngetTslsByName: " + t.scriptName() +" "+names);
			if (t.bIsValid())
			{
				if (!bAll && names.findNoCase(t.scriptName(),-1)>-1)
					out.append(t);	
				else if (bAll)
					out.append(t);									
			}
				
		}//next i

		return out;
	
	}//endregion	
	
	
//endregion 

//region Properties
	String sAllPainters[] = PainterDefinition().getAllEntryNames().sorted();
	
//region Painter Collections
	String sPainterCollection = "Assembly\\";
	String sPainters[0];
	for (int i=0;i<sAllPainters.length();i++) 
	{ 
		PainterDefinition pd(sAllPainters[i]);
		if (!pd.bIsValid() || pd.format().find("@(",0, false)<0)
			continue;
	
		if (sAllPainters[i].find(sPainterCollection,0,false)==0)
		{
			String s = sAllPainters[i];
			s = s.right(s.length() - sPainterCollection.length());
			if (sPainters.findNoCase(s,-1)<0)
				sPainters.append(s);
		}		 
	}//next i
	int bFullPainterPath = sPainters.length() < 1;
	if (bFullPainterPath)
	{ 
			
		for (int i=0;i<sAllPainters.length();i++) 
		{ 
			String s = sAllPainters[i];
			PainterDefinition pd(s);
			if (!pd.bIsValid() || pd.format().find("@(",0, false)<0)
				continue;		
	
			if (sPainters.findNoCase(s,-1)<0)
				sPainters.append(s);
		}//next i		
	}
	
//region AutoCreate Certain definitions
	String tLegacyAssemblySelectionSet = T("|Legacy Assemblies|");
	if (_bOnInsert ||_bOnDebug)	
	{ 
		Entity ents[] = Group().collectEntities(true,TslInst(),  _kModelSpace);
		int bHasLegacy;
		for (int i=0;i<ents.length();i++) 
		{ 
			TslInst t= (TslInst)ents[i]; 
			if (t.scriptName().find("studassembly",0,false)>-1)
			{ 
				bHasLegacy = true;
				break;
			}
			 
		}//next i
		
		if (bHasLegacy && sPainters.findNoCase(tLegacyAssemblySelectionSet,-1)<0)
		{ 
			String name = tLegacyAssemblySelectionSet;
			String painter = sPainterCollection + name;
			PainterDefinition pd(painter);	
			if (!pd.bIsValid())
			{ 
				pd.dbCreate();
				if (pd.bIsValid())
				{ 
					pd.setType("TslInstance");
					pd.setFilter("Contains(ScriptName,'studassembly')");
					pd.setFormat("@(ScriptName)");
				}
			}	
				
			if (pd.bIsValid() && sPainters.findNoCase(name,-1)<0)
				sPainters.append(name);		
		}			
	}
//endregion 	

	sPainters.insertAt(0, tDisabledEntry);
//endregion 	
	

category = T("|Creation|");
	String sPainterName=T("|Filter|");	
	String sPainterDesc = T(" |If a painter collection named 'Assembly' is found, only painters of this collection are considered.|");
	PropString sPainter(0, sPainters, sPainterName);	
	sPainter.setDescription(T("|Defines the painter definition to filter entities.|") +sPainterDesc );
	sPainter.setCategory(category);
	int nPainter = sPainters.find(sPainter);
	if (nPainter<0){ nPainter=0;sPainter.set(sPainters[nPainter]);}
	String sPainterDef = bFullPainterPath ? sPainter : sPainterCollection + sPainter;

	String sPrefixName=T("|Prefix|");	
	PropString sPrefix(7, "", sPrefixName,1);	
	sPrefix.setDescription(T("|Defines a prefix of the assembly.|") + T("|A prefix will be used to create incremental indices for the assemblies containing the same prefix.|"));
	sPrefix.setCategory(category);
	
	String sStartPosAssemblyName=T("|Start PosNum Assembly|");	
	PropInt nStartPosAssembly(nIntIndex++, 1, sStartPosAssemblyName);	
	nStartPosAssembly.setDescription(T("|Defines the first potential posnum of an assembly.|") + T(" |If the posnum is already occupied the next available posnum will be given.|"));
	nStartPosAssembly.setCategory(category);

	String tDisabled = T("<|Disabled|>"), tAutoPos = T("|Automatic|"), sApplyPosnums[] ={ tDisabled, tAutoPos};
	String sApplyPosNumName=T("|Apply PosNums|");	
	PropString sApplyPosNum(6, sApplyPosnums, sApplyPosNumName,1);	
	sApplyPosNum.setDescription(T("|Defines the if nested entities will get an automatic posnum assigned|") + T("|Note: The posnums of the nested entities are used to compare the content of an assmbly.|"));
	sApplyPosNum.setCategory(category);
	sApplyPosNum.setControlsOtherProperties(true);
	
	String sStartPosName=T("|Start PosNum|");	
	PropInt nStartPos(nIntIndex++, 1, sStartPosName);	
	nStartPos.setDescription(T("|Defines the first potential posnum of an item of the assembly.|") + T(" |If the psonum is already occupied the next available posnum will be given.|") + 
	T(" |Only relevant if| ") + sApplyPosNumName + " = " + tAutoPos );
	nStartPos.setCategory(category);
	if (!bDebug && !_bOnInsert && sApplyPosNum == tDisabled)
		nStartPos.setReadOnly(_kHidden);

	
category = T("|General|");
	String sFormatName=T("|Format|");	
	PropString sFormat(1, T("|Assembly| @(PosNum)"), sFormatName);	
	sFormat.setDescription(T("|Defines the name of the assembly by using format variables|"));
	sFormat.setCategory(category);
	
	String sMaterialName=T("|Material|");	
	PropString sMaterial(2, "", sMaterialName);	
	sMaterial.setDescription(T("|Defines the Material|"));
	sMaterial.setCategory(category);

	String sGradeName=T("|Grade|");	
	PropString sGrade(3, "", sGradeName);	
	sGrade.setDescription(T("|Defines the Grade|"));
	sGrade.setCategory(category);
	
	String sQualityName=T("|Quality|");	
	PropString sQuality(4, "", sQualityName);	
	sQuality.setDescription(T("|Defines the Quality|"));
	sQuality.setCategory(category);
	
	String sInformationName=T("|Information|");	
	PropString sInformation(5, "", sInformationName);	
	sInformation.setDescription(T("|Defines the Information|"));
	sInformation.setCategory(category);
	
	String sWeightName=T("|Weight|");	
	PropDouble dWeight(1, U(0), sWeightName,_kNoUnit);	
	dWeight.setDescription(T("|Defines the Weight|"));
	dWeight.setCategory(category);
	dWeight.setReadOnly(true);

category = T("|Display|");
	String sScaleName=T("|Scale|");	
	PropDouble dScale(0, 1, sScaleName, _kNoUnit);	
	dScale.setDescription(T("|Defines the scale of the symbol, value must be >0|"));
	dScale.setCategory(category);

	
//End Properties//endregion 

//region OnInsert
	if(_bOnInsert)
	{
		
//		sFormat.setReadOnly(_kHidden);
//		sMaterial.setReadOnly(_kHidden);
//		sGrade.setReadOnly(_kHidden);
//		sQuality.setReadOnly(_kHidden);
//		sInformation.setReadOnly(_kHidden);
		
		
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
	// silent/dialog
		if (_kExecuteKey.length()>0 && TslInst().getListOfCatalogNames(scriptName()).findNoCase(_kExecuteKey,-1)>-1)
			setPropValuesFromCatalog(_kExecuteKey);						
	// standard dialog	
		else if (sPainters.length()>1)// has the disabled entry	
			showDialog();
		
		int nPainter = sPainters.find(sPainter);
		if (nPainter<0){ nPainter=0;sPainter.set(sPainters[nPainter]);}
		
	// Collect assemblies of this dwg
		Entity entsAss[] = Group().collectEntities(true, TslInst(), _kModelSpace);

	// prompt for entities
		Entity ents[0];
		PrEntity ssE(T("|Select entities|"), Entity());
		if (ssE.go())
			ents.append(ssE.set());
	
	
	/// remove entities which are already assembled
		int numRejected;
		for (int i=0;i<entsAss.length();i++) 
		{ 
			TslInst t= (TslInst)entsAss[i];
			if (t.bIsValid()&& t.scriptName()==scriptName())
			{ 
				Entity entsT[] = t.entity();
				for (int j=ents.length()-1; j>=0 ; j--) 
					if (entsT.find(ents[j])>-1)
					{
						//reportMessage("\n"+ents[j].handle() + " refused");
						ents.removeAt(j); 
						numRejected++;
					}
			}		 
		}//next i

		if (nPainter>0)
		{ 
			sPainterDef = bFullPainterPath ? sPainter : sPainterCollection + sPainter;
			PainterDefinition pd(sPainterDef);
			ents = pd.filterAcceptedEntities(ents);
		}

		_Entity = ents;	
		
	//region Create single instances for each potential massgroup and remove from list
		for (int i=_Entity.length()-1; i>=0 ; i--) 
		{ 
			Entity e =_Entity[i]; 
			MassGroup mg = (MassGroup)e;
			if (mg.bIsValid())
			{ 
			// create TSL
				TslInst tslNew;;
				GenBeam gbsTsl[] = {};		Entity entsTsl[] = {mg};		Point3d ptsTsl[] = {mg.coordSys().ptOrg()};
				int nProps[]={nStartPosAssembly,nStartPos};	double dProps[]={dScale};		String sProps[]={tDisabledEntry,sFormat, sMaterial, sGrade, sQuality, sInformation,sApplyPosNum};
				Map mapTsl;	
							
				tslNew.dbCreate(scriptName() , _XU ,_YU,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);
				_Entity.removeAt(i);
			}
		}//next i
		
		
			
	//endregion 	

		
		if (numRejected>0)
			reportMessage("\n" + scriptName() + ": " + numRejected + T("|already linked to ther assemblies.|"));
		
		if (ents.length()<1)
			eraseInstance();
		return;
	}			
//endregion 

//region References
	Entity entDefine,ents[0];
	ents = _Entity;		
	if (ents.length() < 1)
	{
		//reportNotice("\nno entities");
		eraseInstance();
		return;
	}
	
//region MassGroup Assembly: append all nested entities
	if (_Entity.length()>0 && _Entity[0].bIsKindOf(MassGroup()))
	{ 
		MassGroup mg = (MassGroup)_Entity[0];
		_Entity.append(mg.entity());
		ents = _Entity;
		int n = ents.find(mg);
		if (n>-1)
			ents.removeAt(n);
	}
//endregion 	
	
	if (_kNameLastChangedProp==sStartPosAssemblyName)
	{ 
		_ThisInst.releasePosnum();
		setExecutionLoops(2);
		return;
	}	
	
	
//endregion 

//END Part 1//endregion 



//region Get Map Based definitiuon
	Vector3d vecX=_XE, vecY=_YE, vecZ=_ZE;
	Map mapX = _ThisInst.subMapX("AssemblyDefinition");
	int bDrag = _bOnGripPointDrag && _kExecuteKey == "_Pt0";
	int bApplyPosNum = sApplyPosNum == tAutoPos;
	int bRecalc = _kNameLastChangedProp == sPrefixName || _bOnDbCreated;
	if (bRecalc)
		setExecutionLoops(2);
//endregion 

//region Create assembly instances by filter or legacy tsl
	if (nPainter>0)
	{ 
		PainterDefinition pd(sPainterDef);
		String format = pd.formatToResolve();
		String ftr = pd.formatToResolve();
		
		int numCreated;
		
	//region Legacy conversion creation
		if (sPainter == tLegacyAssemblySelectionSet)
		{ 
			TslInst tslNew;				Vector3d vecXTsl= _XW;			Vector3d vecYTsl= _YW;					
			int nProps[]={nStartPosAssembly,nStartPos};	double dProps[]={dScale};		String sProps[]={tDisabledEntry,sFormat, sMaterial, sGrade, sQuality, sInformation,sApplyPosNum};
			Map mapTsl;					GenBeam gbsTsl[0];
			mapTsl.setInt("SwapYZ", true); // a simple work aroundto set ECS of legacies
			
		// Create per definition tsl	
			for (int i=0;i<ents.length();i++) 
			{ 
				TslInst t= (TslInst)ents[i];
								
			// collect entities	
				Entity entsTsl[] = t.entity();
				GenBeam gbs[] = t.genBeam();
				for (int j=0;j<gbs.length();j++) 
					entsTsl.append(gbs[j]); 
		
				Point3d ptsTsl[] = {t.ptOrg()}; 

				if (!bDebug)
					tslNew.dbCreate(scriptName() , vecXTsl ,vecYTsl,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl); 
				if (tslNew.bIsValid())
				{
					numCreated++;	
					tslNew.transformBy(Vector3d(0, 0, 0));
				}
					
			}//next i

			reportNotice("\n" + numCreated + T(" |assemblies created|"));
			if ( ! bDebug)eraseInstance();
			return;
		}
	//endregion 	
		
	
	//region Creation Filtering by label, sublable etc
	// Collect values
		String sUniques[0];
	
		String sNames[ents.length()];
		for (int i=0;i<ents.length();i++) 
		{ 
			Entity& e = ents[i]; 
			
			String f = e.formatObject(ftr);
			if (f == format)f = ""; //refuse items which do not return a filter result
			sNames[i]=f;
			
		// collect unique filter conditions	
			if (f.length()>0 && sUniques.findNoCase(f,-1)<0)
				sUniques.append(f);			
		}//next i
		
	//region Create by unique 
		TslInst tslNew;				Vector3d vecXTsl= _XW;			Vector3d vecYTsl= _YW;
		GenBeam gbsTsl[] = {};		Point3d ptsTsl[] = {_Pt0};
		int nProps[]={nStartPosAssembly,nStartPos};	double dProps[]={dScale};				String sProps[]={tDisabledEntry,sFormat, sMaterial, sGrade, sQuality, sInformation, sApplyPosNum};
		Map mapTsl;	

		
		for (int i=0;i<sUniques.length();i++) 
		{ 
			String unique = sUniques[i];
			Entity entsTsl[0];
			double volumes[0];
			for (int j=0;j<ents.length();j++) 
				if (sNames[j]==unique)
				{
					entsTsl.append(ents[j]); 
					Body bd = ents[j].realBody();
					volumes.append(bd.volume());
					if (bDebug)
					{ 
						bd.transformBy(_XW * U(4));
						if(bDebug)bd.vis(i);
					}					

				}
				
		// order by volume
			for (int a=0;a<entsTsl.length();a++) 
				for (int b=0;b<entsTsl.length()-1;b++) 
					if (volumes[b]<volumes[b+1])
					{
						entsTsl.swap(b, b + 1);
						volumes.swap(b, b + 1);
					}
			
			if (entsTsl.length()>0)
				ptsTsl[0] = entsTsl.first().realBody().ptCen();

			if (bDebug)
			{ 
				Display dp(i);
				dp.textHeight(U(40));
				dp.draw(unique, ptsTsl[0], _XW, _YW, 0, 0, _kDeviceX);
			}
			else if (entsTsl.length()>0)
			{
				Entity e=entsTsl.first();
				sProps[1] = unique;
				sProps[2] = e.formatObject("@(Material:D)");
				sProps[3] = e.formatObject("@(Grade:D)");
				sProps[4] = e.formatObject("@(Quality:D)");
				sProps[5] = e.formatObject("@(Information:D)");
				
				tslNew.dbCreate(scriptName() , vecXTsl ,vecYTsl,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);
				if (tslNew.bIsValid())
					numCreated++;
			}
		}//next i	
		//endregion 

	//endregion 	

		if (!bDebug)
		{ 
			reportNotice("\n" + numCreated + T(" |assemblies created|"));
			eraseInstance();
			return;
		}
	}
//endregion 

//region Assembly	
	sPainter.setReadOnly(bDebug?false:_kHidden);
	Body bodies[ents.length()];
	CoordSys cs(); // the coordSys of the assembly is derived from the biggest entity
	double dMaxVol;
	int bHasCurvedStyle;

//region Release items posnums
	if((_kNameLastChangedProp == sApplyPosNumName ||_kNameLastChangedProp == sStartPosName) && bApplyPosNum)
	{
	// Collect existing posnums
		GenBeam gbs[0];
		int posnums[0], cnt;
		for (int i=0;i<ents.length();i++) 
		{ 
			GenBeam g = (GenBeam)ents[i];
			if (g.bIsValid())
			{
				int n = g.posnum();
				if (n>0)
				{ 
					cnt++;
					g.releasePosnum(false);
					gbs.append(g);
					posnums.append(n);				
				}
			}
		}
		
//	// Release any related posnum	

//		Entity entsGb[] = Group().collectEntities(true, GenBeam(), _kModelSpace);
//		for (int i=0;i<entsGb.length();i++) 
//		{ 
//			GenBeam g = (GenBeam)ents[i];
//			if (g.bIsValid())
//			{
//				int n = g.posnum();
//				if (posnums.find(n) >- 1)
//				{
//					g.releasePosnum(false);
//					cnt++;
//				}
//			}
//		}		
		if (cnt>-0)
			reportMessage("\n" + T("|Releasing| ") +cnt + T(" |posnums of related genbeams.|"));

		setExecutionLoops(2);
		return;
	}
//endregion 





//region Collect bodies and coordSys
	Point3d pts[0];
	GenBeam genBeams[0];
	String sDefinitions[0];
	for (int i=0;i<ents.length();i++) 
	{ 
		Entity e = ents[i]; 
		setDependencyOnEntity(e);
		
		Beam b = (Beam)e;
		GenBeam g = (GenBeam)e;
		MetalPartCollectionEnt ce = (MetalPartCollectionEnt)e;
		BlockRef bref = (BlockRef)e;
		CoordSys csI();
		
		Body bd;
		if (b.bIsValid())
		{
			csI = b.coordSys();	csI.vis(2);
			bd = b.envelopeBody(false, true);
			
			CurvedStyle curve = b.curvedStyle();
			if (curve != _kStraight)
			{ 
				bHasCurvedStyle = true;
				if(bDebug)curve.closedCurve().vis(6);
			}
			
			
			if (bApplyPosNum && b.posnum()<0)
				b.assignPosnum(nStartPos<1?1:nStartPos, true);	
			genBeams.append(b);	
			
		}
		else if (g.bIsValid())
		{
			csI = g.coordSys();csI.vis(3);
			bd = g.envelopeBody(false, true);
			
			if (bApplyPosNum && g.posnum()<0)
				g.assignPosnum(nStartPos<1?1:nStartPos, true);	
			genBeams.append(g);	
		}	
		else if (ce.bIsValid())
		{ 
			String def = ce.definition();
			sDefinitions.append("mpce_" + def); // prefix definition to distinguish between brefs and ces	
			
			
			csI = ce.coordSys();csI.vis(4);
			Quader qdr = ce.bodyExtents();
			Vector3d vec = qdr.pointAt(1, 1, 1) - qdr.pointAt(-1, - 1, - 1);
			if (!vec.bIsZeroLength())//HSB-18761
			{ 
				bd = Body(qdr.pointAt(0, 0, 0), csI.vecX(), csI.vecY(), csI.vecZ(), qdr.dX(), qdr.dY(), qdr.dZ(), 0, 0, 0);
				if(bDebug)bd.vis(3);					
			}	
		}
		else if (bref.bIsValid())
		{ 
			String def = bref.definition();
			sDefinitions.append("bref_" + def); // prefix definition to distinguish between brefs and ces
			
			csI = bref.coordSysScaled();csI.vis(6);
			Block block(def);
			LineSeg seg = block.getExtents();
			seg.transformBy(csI);
			seg.vis(2);
			Point3d pt1 = seg.ptStart(), pt2 = seg.ptEnd();
			double dX = abs(csI.vecX().dotProduct(pt2-pt1));
			double dY = abs(csI.vecY().dotProduct(pt2-pt1));
			double dZ = abs(csI.vecZ().dotProduct(pt2-pt1));
			
			bd = Body(seg.ptMid(), csI.vecX(), csI.vecY(), csI.vecZ(), dX, dY, dZ, 0, 0, 0);			
			if(bDebug)bd.vis(4);
		}				
		else	
		{			
			bd = e.realBody();
			sDefinitions.append("ent_" + e.typeDxfName());csI.vis(7);
		}
		
		if (!bd.isNull())
		{
			//reportNotice("\ni"+i  + e.formatObject(": @(ScriptName:D)@(Label:D) - @(Posnum:PL3;0:D) - @(Typename)"));
			bodies[i] = bd;
			pts.append(bd.allVertices());
			double d = bd.volume();
			if (d > dMaxVol)
			{
				entDefine = e;
				dMaxVol = d;
				cs = csI;

			}
		}
	}//next i

	int bHasInvalidPosnum;
	for (int i=0;i<genBeams.length();i++) 
	{ 
		int pos = genBeams[i].posnum();
		if (pos<1)
		{ 
			bHasInvalidPosnum = true;
			break;
		}
		 
	}//next i
	



//endregion 

//region Trigger 
	//AddEntities
	String sTriggerAddEntities = T("|Add Entities|");
	addRecalcTrigger(_kContextRoot, sTriggerAddEntities );
	if (_bOnRecalc && _kExecuteKey==sTriggerAddEntities)
	{

	// Collect assemblies of this dwg
		Entity entsAss[] = Group().collectEntities(true, TslInst(), _kModelSpace);

	// prompt for entities
		Entity ents2[0];
		PrEntity ssE(T("|Select entities|"), Entity());
		if (ssE.go())
			ents2.append(ssE.set());


	
	/// remove entities which are already assembled
		int numRejected;
		for (int i=0;i<entsAss.length();i++) 
		{ 
			TslInst t= (TslInst)entsAss[i];
			if (t.bIsValid()&& t.scriptName()==scriptName() && t!=_ThisInst)
			{ 
				Entity entsT[] = t.entity();
				for (int j=ents2.length()-1; j>=0 ; j--) 
					if (entsT.find(ents2[j])>-1)
					{
						reportMessage("\n"+ents2[j].handle() + T( " |cannot be added as it belongs to another assembly.|"));
						ents2.removeAt(j); 
						numRejected++;
					}
			}		 
		}//next i


		for (int i=0;i<ents2.length();i++) 
		{ 
			Entity e = ents2[i];
			TslInst t = (TslInst)e;
			int n = _Entity.find(e);
			if (n<0)
			{
				if(t.bIsValid() &&  t.scriptName() == scriptName()) 
				{ 
					continue;
				}
				_Entity.append(e);
			}
				
		}//next i

		setExecutionLoops(2);
		return;
	}
	
	//RemoveEntities
	String sTriggerRemoveEntities = T("|Remove Entities|");
	addRecalcTrigger(_kContextRoot, sTriggerRemoveEntities );
	if (_bOnRecalc && _kExecuteKey==sTriggerRemoveEntities)
	{

	// prompt for entities
		Entity ents2[0];
		PrEntity ssE(T("|Select entities|"), Entity());
		if (ssE.go())
			ents2.append(ssE.set());
		
		for (int i=0;i<ents2.length();i++) 
		{ 
			Entity e = ents2[i];
			int n = _Entity.find(e);
			if (n>-1 && _Entity.length()>1)
				_Entity.removeAt(n);
		}//next i

		setExecutionLoops(2);
		return;
	}	

	

	//FlipX-Axis
	String sTriggerFlipX = T("|Flip X-Axis|");
	int bFlipX = _Map.getInt("FlipX");
	addRecalcTrigger(_kContextRoot, sTriggerFlipX);
	if (_bOnRecalc && _kExecuteKey==sTriggerFlipX)
	{
		bFlipX = bFlipX?false:true;	
		_Map.setInt("FlipX", bFlipX);
		setExecutionLoops(2);
		return;
	}

	//FlipY-Axis
	String sTriggerFlipY = T("|Flip Y-Axis|");
	int bFlipY = _Map.getInt("FlipY");
	addRecalcTrigger(_kContextRoot, sTriggerFlipY);
	if (_bOnRecalc && _kExecuteKey==sTriggerFlipY)
	{
		bFlipY = bFlipY?false:true;	
		_Map.setInt("FlipY", bFlipY);
		setExecutionLoops(2);
		return;
	}

	//FlipZ-Axis
	String sTriggerFlipZ = T("|Flip Z-Axis|");
	int bFlipZ = _Map.getInt("FlipZ");
	addRecalcTrigger(_kContextRoot, sTriggerFlipZ);
	if (_bOnRecalc && _kExecuteKey==sTriggerFlipZ)
	{
		bFlipZ = bFlipZ?false:true;	
		_Map.setInt("FlipZ", bFlipZ);
		setExecutionLoops(2);
		return;
	}

	//Trigger SwapXY
	String sTriggerSwapXY = T("|Swap XY-Axis|");
	int bSwapXY = _Map.getInt("SwapXY");	
	addRecalcTrigger(_kContextRoot, sTriggerSwapXY );
	if (_bOnRecalc && _kExecuteKey==sTriggerSwapXY)
	{
		bSwapXY = bSwapXY?false:true;	
		_Map.setInt("SwapXY", bSwapXY);	
		setExecutionLoops(2);
		return;
	}

	//Trigger SwapYZ
	String sTriggerSwapYZ = T("|Swap YZ-Axis|");
	int bSwapYZ = _Map.getInt("SwapYZ");	
	addRecalcTrigger(_kContextRoot, sTriggerSwapYZ );
	if (_bOnRecalc && _kExecuteKey==sTriggerSwapYZ)
	{
		bSwapYZ = bSwapYZ?false:true;	
		_Map.setInt("SwapYZ", bSwapYZ);	
		setExecutionLoops(2);
		return;
	}
	
	//Trigger SwapXZ
	String sTriggerSwapXZ = T("|Swap XZ-Axis|");
	int bSwapXZ = _Map.getInt("SwapXZ");	
	addRecalcTrigger(_kContextRoot, sTriggerSwapXZ );
	if (_bOnRecalc && _kExecuteKey==sTriggerSwapXZ)
	{
		bSwapXZ = bSwapXZ?false:true;	
		_Map.setInt("SwapYZ", bSwapXZ);	
		setExecutionLoops(2);
		return;
	}
	
	
//region Trigger RotateX
	double dRotationX = _Map.getDouble("RotationX");
	String sTriggerRotateX = T("|Rotate X-Axis|");
	addRecalcTrigger(_kContextRoot, sTriggerRotateX );
	if (_bOnRecalc && _kExecuteKey==sTriggerRotateX)
	{
		_Map.setDouble("RotationX", getDouble(T("|Rotation Angle|") + " ("+dRotationX+")"))	;	
		setExecutionLoops(2);
		return;
	}//endregion
	// HSB-22130
	int nHighlight=_Map.getInt("Highlight");
//region Trigger HighlightGenbeams
	String sTriggerHighlightGenbeams = T("|Highlight Entities|");
	if(nHighlight)
		sTriggerHighlightGenbeams = T("|Don't highlight Entities|");
	addRecalcTrigger(_kContextRoot, sTriggerHighlightGenbeams );
	if (_bOnRecalc && (_kExecuteKey==sTriggerHighlightGenbeams || _kExecuteKey==sDoubleClick))
	{
		_Map.setInt("Highlight",!nHighlight);
		
		setExecutionLoops(2);
		return;
	}//endregion
	
	if(nHighlight)
	{ 
		Display dp(2),dpTop(2);
		// Iso
		dp.addHideDirection(_ZW);
		// Top
		dpTop.addViewDirection(_ZW);
		
		for (int ig=0;ig<_Entity.length();ig++) 
		{ 
			Body bd=_Entity[ig].realBody();
			PlaneProfile pp=bd.shadowProfile(Plane(bd.ptCen(),_ZW));
			PlaneProfile ppDir=bd.shadowProfile(Plane(bd.ptCen(),getViewDirection()));
//			if(gensArray.find(_Entity[ig])<0)
			{ 
				dp.draw(_Entity[ig].realBody());
				dpTop.draw(pp,_kDrawFilled,40);
				dp.draw(ppDir,_kDrawFilled,40);
				dp.draw(ppDir);
			}
		}//next ig
	}
	
//endregion	

//region Detect max dimension relative to coordSys
	double dX, dY, dZ;
	Point3d ptCen=_Pt0;
	for (int i=0;i<3;i++) 
	{ 
		Vector3d vecDir = i==0?cs.vecX():(i==1?cs.vecY():cs.vecZ());
		
		Line ln(_Pt0, vecDir);
		Point3d ptsDir[] = ln.orderPoints(ln.projectPoints(pts), dEps);
		if (ptsDir.length() < 1)continue;
		
		Point3d ptm = (ptsDir.last() + ptsDir.first()) * .5;
		ptCen += vecDir * vecDir.dotProduct(ptm - ptCen);
		
		double dD = abs(vecDir.dotProduct(ptsDir.last() - ptsDir.first()));
		
	// HSB-21717 catch tolerances on geometry comparison: Multiply by 100 to preserve two decimal places
		{
		    double rounded = round(dD * 100);
		    // Divide by 100 to restore the original scale
		    dD=rounded / 100;
		}
		if (i == 0) dX = dD;
		else if (i == 1) dY = dD;
		else dZ = dD;			
	}//next i		
//endregion 

//region Build assembly coordSys from max dimensions
	vecX = cs.vecX();
	vecY = cs.vecY();
	vecZ = cs.vecZ();
	
	// always pointing upwards in world
	if (!vecX.isPerpendicularTo(_ZW) && vecX.dotProduct(_ZW)<0)
	{ 
		vecX *= -1;
		vecY *= -1;
	}
	
	// vecY maps the second largest dimension
	if (!bHasCurvedStyle && dZ>dY)
	{ 
		Vector3d vec = vecY;
		vecY = vecZ;
		vecZ = vec;
		double d = dY;
		dY = dZ;
		dZ = d;
	}

	
	if (bFlipX)
	{ 
		vecX *= -1;
		vecY *= -1;
	}
	if (bFlipY)
	{ 
		vecY *= -1;
		vecZ *= -1;
	}
	if (bFlipZ)
	{ 
		vecX *= -1;
		vecZ *= -1;
	}
	if (bSwapXY)
	{ 
		Vector3d vec = vecY;
		vecY = vecX;
		vecX = - vec;
		
		double d = dY;
		dY = dX;
		dX = d;
	}
	if (bSwapYZ)
	{ 
		Vector3d vec = vecY;
		vecY = vecZ;
		vecZ = - vec;
		
		double d = dY;
		dY = dZ;
		dZ = d;
	}
	if (bSwapXZ)
	{ 
		Vector3d vec = vecX;
		vecX = vecZ;
		vecZ = - vec;
		
		double d = dX;
		dX = dZ;
		dZ = d;
	}	
	if (dRotationX!=0)
	{ 
		CoordSys csRot;
		csRot.setToRotation(dRotationX, vecX, ptCen);
		vecY.transformBy(csRot);
		vecZ.transformBy(csRot);
	}
	CoordSys csx(ptCen, vecX, vecY, vecZ);
	
	
	if(bDebug)csx.vis(7);//bodies.length());
	
//endregion 

//endregion 

//region Draw Linked during drag
	if (bDrag)
	{ 
		Display dpJig(3), dpTxt(255);
		dpTxt.textHeight(getViewHeight() / 25);
		Plane pn(_PtW, vecZView);
		for (int i=0;i<ents.length();i++) 
		{ 
			GenBeam gb = (GenBeam)ents[i];
			pn = Plane(bodies[i].ptCen(), vecZView);
			PlaneProfile pp = bodies[i].shadowProfile(pn);
			
			int c = ents[i].color();
			if (gb.bIsValid() && gb.posnum()<1)
			{
				c = 1;
				dpJig.transparency(20);	
				dpTxt.draw(T("|Invalid PosNum|"), pp.ptMid(), _XW, _YW, 0, 0, _kDevice);
			}
			else
				dpJig.transparency(50);
			dpJig.color(c);
			dpJig.draw(bodies[i]);
			dpJig.draw(pp,_kDrawFilled);
			
		}//next i

		return;	
	}	
//endregion

//region Get shadows in main view directions
	PlaneProfile ppX(CoordSys(ptCen, -vecY, -vecZ, vecX));
	PlaneProfile ppY(CoordSys(ptCen, vecX, -vecZ, vecY));
	PlaneProfile ppZ(csx);
	Plane pnX(ptCen, vecX);
	Plane pnY(ptCen, vecY);
	Plane pnZ(ptCen, vecZ);
	for (int j=0;j<3;j++) 
	{ 	
		PlaneProfile& ppj= j==0?ppX:(j==1?ppY:ppZ);
		Plane pn(ptCen, ppj.coordSys().vecZ());
		for (int i=0;i<bodies.length();i++) 
		{ 
			PlaneProfile pp= bodies[i].shadowProfile(pn);
			pp.shrink(-dEps);
			ppj.unionWith(pp);		 
		}//next i
		ppj.shrink(dEps);
		
		
		
	}//next j	
	
	if (bDebug)
	{ 
		ppX.vis(1);
		ppY.vis(3);
		ppZ.vis(150);	
	}

//endregion 


//region Property Resolving

	
//region Weight and COG
	Point3d ptCenGrav = ptCen;	
	double weight;
	{ 
		Map mapIO;
		Map mapEntities;
		for (int i=0;i<ents.length();i++)
		{
			Entity& e = ents[i];
			GenBeam gb = (GenBeam)e;
			if (gb.bIsValid() && gb.bIsDummy())
			{ 
				continue;
			}
			String ss = e.typeDxfName();
			if (e.realBodyTry().isNull())
			{ 
				continue;
			}
			mapEntities.appendEntity("Entity", e);
			
			Map mapIO2;
			Map mapEntities2;
			mapEntities2.appendEntity("Entity", e);
			mapIO2.setMap("Entity[]",mapEntities2);
			TslInst().callMapIO("hsbCenterOfGravity", mapIO2);
			
			Map mapX;
			mapX.setDouble("Weight", mapIO2.getDouble("Weight"));
			e.setSubMapX("COG", mapX);			
		}

		mapIO.setMap("Entity[]",mapEntities);
		TslInst().callMapIO("hsbCenterOfGravity", mapIO);
		ptCenGrav = mapIO.getPoint3d("ptCen");// returning the center of gravity
		weight = mapIO.getDouble("Weight");// returning the weight	
		dWeight.set(weight);
	}//endregion 

	
//region Format Resolving #1
	String k;
	String vars[] = _ThisInst.formatObjectVariables();
	Map mapAdd;

	
	String varsDef[] = entDefine.formatObjectVariables();
	String sTypeDef ="Ref_";//entDefine.formatObject("@(TypeName)");
	
	for (int i=0;i<varsDef.length();i++) 
	{ 
		k = sTypeDef+varsDef[i];
		if (vars.findNoCase(k, -1)>-1){ continue;}
		
		String value = entDefine.formatObject("@(" + varsDef[i] + ")");
		if (k.find("isParallelTo",0,false)>-1 || k.find("isPerpendicularTo",0,false)>-1)
			mapAdd.setString(k, value); 
		else if (k.find("Height",0,false)>-1 || k.find("Width",0,false)>-1  || k.find("Length",0,false)>-1   || k.find("Depth",0,false)>-1)
			mapAdd.setDouble(k, value.atof(), _kLength); 
		else if (k.find("Index",0,false)>-1)
			mapAdd.setInt(k, value.atoi()); 

		else if (k.find("Volume",0,false)>-1) 
			mapAdd.setDouble(k, value.atof(),_kVolume); 
		else
			mapAdd.setString(k, value); 
		vars.append(k);

	}//next i
	
	
	
		
//endregion 	

//endregion 	

//region PosNumCriteria
	int pos = _ThisInst.posnum();
	int bPosHasChanged;
	
	String sName=sFormat, sResolvedPrefix=sPrefix;
	
	k="PrefixIndex";		int nPrefixIndex=_Map.hasInt(k)?1:_Map.getInt(k);
	k="PrefixIncrement";	int nPrefixIncrement=_Map.hasInt(k)?1:_Map.getInt(k);
	
	if (!bDrag)
	{ 
	//region collect and append posnums
		int posnums[0];// collection of posnums to build posnum criteria of the assembly
		// HSB-20646 string  params added
		String compareKey = dX+"_"+dY+"_"+dZ + "_" + sMaterial+ "_" + sGrade+ "_" + sQuality+ "_" + sInformation+"_"+sResolvedPrefix;
		
		// HSB-21727 considering mirrored assemblies
		Point3d ptX; ptX.setToAverage(ppX.getGripVertexPoints());ptX.vis(1);
		Point3d ptY; ptY.setToAverage(ppY.getGripVertexPoints());ptY.vis(3);
		Point3d ptZ; ptZ.setToAverage(ppZ.getGripVertexPoints());ptZ.vis(150);		
		
		double dxy = vecY.dotProduct(ptX - ptCen); dxy = round(dxy * 100)/100;
		double dxz = vecZ.dotProduct(ptX - ptCen); dxz = round(dxz * 100)/100;
		double dyx = vecX.dotProduct(ptY - ptCen); dyx = round(dyx * 100)/100;
		double dyz = vecZ.dotProduct(ptY - ptCen); dyz = round(dyz * 100)/100;
		double dzx = vecX.dotProduct(ptZ - ptCen); dzx = round(dzx * 100)/100;
		double dzy = vecY.dotProduct(ptZ - ptCen); dzy = round(dzy * 100)/100;
		
		compareKey += "__" + dxy+"_" + dxz+"_" + dyx+"_" + dyz+"_" + dyz+"_" + dzx+"_" + dzy;
		//reportNotice("\n" + _ThisInst.handle() + " " + compareKey);
		
		for (int i=0;i<genBeams.length();i++) 
		{  
			int pos = genBeams[i].posnum();
			if (pos >- 1)posnums.append(pos);
		}//next i
		posnums = posnums.sorted();
		for (int i=0;i<posnums.length();i++) 
			compareKey += "_"+posnums[i]; 				
		//endregion 	

 	//region collect and append definitions		
		sDefinitions= sDefinitions.sorted();
		for (int i=0;i<sDefinitions.length();i++) 
			compareKey += "-"+sDefinitions[i];
		//endregion 
		
//	//region collect and append sorted xyz coordinates of centroid, deprecated HSB-20646
//		if(0)
//		{ 
//			
//			Vector3d vecs[]= { vecX, vecY, vecZ};
//			for (int j=0;j<vecs.length();j++) 
//			{ 
//				//compareKey+="\n";
//				double dists[0];
//				for (int i=0;i<bodies.length();i++) 
//				{ 
//					Point3d pti= bodies[i].ptCen();
//					double d = vecs[j].dotProduct(pti - ptCen);
//					dists.append(d); 
//				}//next i
//				
//				dists = dists.sorted();
//				for (int i=0;i<dists.length();i++) 
//					compareKey += (j==0?"x":(j==1?"y":"z")) + dists[i];	 
//					
//			}//next j		
//		}//endregion 
	
		//reportNotice("\ncomp: " + compareKey);
		
		setCompareKey(compareKey);	
		
		
		if (pos<0 || compareKey!=_Map.getString("compareKey"))
		{ 
			_ThisInst.releasePosnum();
			_ThisInst.assignPosnum(nStartPosAssembly, true); 
			pos = _ThisInst.posnum();
		}
		
		_Map.setString("compareKey", compareKey);
		
		bPosHasChanged = _Map.hasInt(kPreviousPos) && _Map.getInt(kPreviousPos) != pos;
		if (bPosHasChanged)
		{ 
			_Map.removeAt("PrefixIndex", true);
			nPrefixIndex = 0;
			setExecutionLoops(2);
		}
	}

//endregion 

//region Assembly Symbol Solid
	double dAxisMin = U(20);
	double dXS=dAxisMin*dScale, dYS=dAxisMin*dScale, dZS=dAxisMin*dScale;
	if (dX>=dY && dX>=dZ)
	{ 
		dXS *= 2;
		if (dY>=dZ)
			dZS *= .5;
		else
			dYS *= .5;
	}
	else if (dY>=dX && dY>=dZ)
	{ 
		dYS *= 2;
		if (dX>=dZ)
			dZS *= .5;
		else
			dXS *= .5;
	}
	else
	{ 
		dZS *= 2;
		if (dX>=dY)
			dYS *= .5;
		else
			dXS *= .5;
	}
	
	Display dpModel(bHasInvalidPosnum?1:-1);
	double dDims[] ={ dXS, dYS, dZS};
	dDims = dDims.sorted();
	double textHeight = dDims.length()>0?.25*dDims.first():U(20);
	dpModel.textHeight(textHeight);
	
	
//endregion 

//region Format Resolving #2


	k="posnum"; if (vars.findNoCase(k,-1)<0)	{mapAdd.setInt(k, pos); vars.append(k);}	
	k="Length"; if (vars.findNoCase(k,-1)<0)	{mapAdd.setDouble(k, dX); vars.append(k);}
	k="Width"; if (vars.findNoCase(k,-1)<0)		{mapAdd.setDouble(k, dY); vars.append(k);}
	k="Height"; if (vars.findNoCase(k,-1)<0)	{mapAdd.setDouble(k, dZ); vars.append(k);}
	k="Weight"; if (vars.findNoCase(k,-1)<0)	{mapAdd.setDouble(k, weight);vars.append(k);}

	if (sPrefix.find("@(",0,false)>-1)
		sResolvedPrefix = _ThisInst.formatObject(sPrefix, mapAdd).trimLeft().trimRight();
	
//region Prefix based Increment		
	if (sResolvedPrefix.length()>0)
	{ 
		String prefix = sResolvedPrefix.makeUpper();
		if (bDebug)reportNotice("\n"+_ThisInst.handle()+ " "+prefix+" executing...");
		
	// Collect all assemblies with the same resolved prefix
		Entity ents[0];
		String names[] = { (bDebug?"AssemblyDefinition":scriptName())};
		TslInst assemblies[0],tsls[] = FilterTslsByName(ents, names);
		int nUniquePosNums[0], nUniqueIndices[0];
		for (int i=0;i<tsls.length();i++) 
		{ 
			TslInst& t = tsls[i];
			Map m = t.map();
			String prefixI = m.getString("PrefixResolved").makeUpper();
			if (prefixI==prefix)// || posI!=pos)
			{			
				int posI = t.posnum();
				if (nUniquePosNums.find(posI)<0)
					nUniquePosNums.append(posI);
				
				int index = m.getInt("PrefixIndex");
				if (index>0 && nUniqueIndices.find(index)<0)
					nUniqueIndices.append(index);
					
				if (posI == pos)
					assemblies.append(t);
	
			}
		}//next i
		nUniquePosNums = nUniquePosNums.sorted();
		nUniqueIndices = nUniqueIndices.sorted();
		
	// keep existing pposnum
		int bKeepExisting;
	
		//reportNotice("\nPosnum has " +(bPosHasChanged?"":"not")+ " changed " + pos + " vs "  + _Map.getInt(kPreviousPos));
		if (!bPosHasChanged && assemblies.length()>0 && nUniquePosNums.find(pos)>-1)
		{ 
			//reportNotice("\n"+assemblies.length() + " assemblies found with pos " + pos + ":" + nUniquePosNums);
			TslInst& t = assemblies.first();
			int prefixIndex = t.map().getInt("PrefixIndex");
			if (prefixIndex>0)
			{
				bKeepExisting = true;
				nPrefixIndex = prefixIndex;
				//reportNotice("...keep "+prefixIndex);
			}
			
			 
		}//next i
	// assign new index	
		if (!bKeepExisting)
		{ 
			//reportNotice("\nAssign new, Loop "+_kExecutionLoopCount + "\n	"+_ThisInst.handle() + " "+ nUniquePosNums + " contains ? "+_ThisInst.posnum() + "\n	uniqueindices: " + nUniqueIndices);			
			nPrefixIndex=1;
			for (int i=0;i<nUniqueIndices.length();i++) 
			{ 
				if (nPrefixIndex==nUniqueIndices[i])
				{
					nPrefixIndex++;
				}
				else // accept free index
				{ 
					break;
				}				
			}

			//k = "PrefixIndex"; 		if (_Map.getInt(k)!=nPrefixIndex)		_Map.setInt(k, nPrefixIndex);
			//nPrefixIndex= nUniquePosNums.length()<1?1:nUniquePosNums.find(_ThisInst.posnum())+1;			
		}
		
		//reportNotice("\nPrefixIndex = " + nPrefixIndex);

	// Get increment from current prefix group // TODO to be verified
		if (sFormat.find("@(PrefixIncrement",0,false)>-1)
		{ 
		// order by posnum ascending
			for (int i=0;i<assemblies.length();i++) 
				for (int j=0;j<assemblies.length()-1;j++) 
					if (assemblies[j].posnum()>assemblies[j+1].posnum())
						assemblies.swap(j, j + 1);
			nPrefixIncrement=assemblies.find(_ThisInst)+1;
			
		// Trigger siblings	
			if (bRecalc)
			{ 
				for (int i=0;i<assemblies.length();i++) 
				{ 
					TslInst& t = assemblies[i];
					if (t!=_ThisInst)
					{ 
						t.transformBy(Vector3d(0, 0, 0));
						if (bDebug)reportNotice("\nupdating " + t.handle() + " by " + _ThisInst.handle());						
					}
				}				
			}	
		}

		
		
		
		
	}
	//endregion 	

//		
//	_Map.setDouble("Length", dX);
//	_Map.setDouble("Width", dY);
//	_Map.setDouble("Height", dZ);



	if (sFormat.find("@(",0,false)>-1)
		sName = _ThisInst.formatObject(sFormat, mapAdd);
	sFormat.setDefinesFormatting(_ThisInst,mapAdd);
	sPrefix.setDefinesFormatting(_ThisInst,mapAdd);

	k = "Length"; 		if (abs(_Map.getDouble(k)-dX)>dEps)	_Map.setDouble(k, dX);
	k = "Width"; 		if (abs(_Map.getDouble(k)-dY)>dEps)	_Map.setDouble(k, dY);
	k = "Height"; 		if (abs(_Map.getDouble(k)-dZ)>dEps)	_Map.setDouble(k, dZ);
	

	k = "Name"; 			if (_Map.getString(k)!=sName)			_Map.setString(k, sName);
	k = "Prefix"; 			if (_Map.getString(k)!=sPrefix)			_Map.setString(k, sPrefix);	
	k = "PrefixResolved"; 	if (_Map.getString(k)!=sResolvedPrefix)	_Map.setString(k, sResolvedPrefix);		
	k = "PrefixIncrement"; 	if (_Map.getInt(k)!=nPrefixIncrement)	_Map.setInt(k, nPrefixIncrement);
	
	k = "PrefixIndex"; 		if (_Map.getInt(k)!=nPrefixIndex)		_Map.setInt(k, nPrefixIndex);
	_Map.setInt(kPreviousPos, pos);



	
		
	Body bd(ptCenGrav, vecX, vecY, vecZ, dXS, dYS, dZS, 0, 0, 0);
	dpModel.draw(sName, ptCenGrav, vecX, vecY, 0, 0,_kDevice);
	dpModel.draw(bd);
	
//endregion 


//region Extent subMapX of asssembled entitities with coordSys relation
	//TODO needs reqork using DataLink
//	// this will be needed to identify items in relation to the view direction in shopdrawings
//	Vector3d vecDirs[] = { vecX, vecY, vecZ};
//	String keys[] ={ "IsCodirectionalToAssemblyX", "IsCodirectionalToAssemblyY", "IsCodirectionalToAssemblyZ"};
//	for (int i=0;i<ents.length();i++) 
//	{ 
//		Entity& e= ents[i]; 
//		Quader qdr = e.bodyExtents();
//		Point3d pt = qdr.pointAt(0, 0, 0);
//		//qdr.vecX().vis(pt, 1);		qdr.vecY().vis(pt, 3);		qdr.vecZ().vis(pt, 150);
//
//		Map m;
//		m.setString("Name", sName);
//		m.setString("Information", sInformation);
//
//		for (int j=0;j<vecDirs.length();j++) 
//		{ 
//			Vector3d vecDQ= qdr.vecD(vecDirs[j]);
//			double dD = qdr.dD(vecDQ);
//			Point3d pt1 = pt - vecDQ * .5 * dD;
//			Point3d pt2 = pt + vecDQ * .5 * dD;
//
//			double d1 = abs(vecDQ.dotProduct(pt1 - ptCen));
//			double d2 = abs(vecDQ.dotProduct(pt2 - ptCen));
//			
//			Point3d ptX = d1 > d2 ? pt1 : pt2;
//			
//			Vector3d vecDir = ptX - pt; vecDir.normalize();	
//			//if(bDebug)vecDir.vis(ptX, j==0?1:(j==1?3:150));
//
//			m.setInt(keys[j],vecDQ.isCodirectionalTo(vecDir));
//			
//		}//next j
//		e.setSubMapX("AssemblyDefinition", m);		 
//	}//next i
	
//endregion 


//region Display coordinate axises
	_Pt0 = ptCenGrav;
	
	Point3d ptAxis=ptCenGrav;
	double dXAxis = .5*dX;	if(dX > dAxisMin*2) dXAxis = dAxisMin*2;
	double dYAxis = .5*dY;	if(dY > dAxisMin) dYAxis = dAxisMin ;
	double dZAxis = .5*dZ;	if(dZ > dAxisMin) dZAxis = dAxisMin ;
	if (dScale > 0)
	{
		dXAxis *= dScale;
		dYAxis *= dScale;
		dZAxis *= dScale;
	}

	//PLine plReference (_PtG[0], _PtG[1]);
	PLine plXPos (ptAxis, ptAxis+vecX*dXAxis);
	PLine plXNeg (ptAxis, ptAxis-vecX*dXAxis);
	PLine plYPos (ptAxis, ptAxis+vecY*dYAxis);
	PLine plYNeg (ptAxis, ptAxis-vecY*dYAxis);
	PLine plZPos (ptAxis, ptAxis+vecZ*dZAxis);
	PLine plZNeg (ptAxis, ptAxis-vecZ*dZAxis);

	Display dpAxis(-1);
	dpAxis.color(1);		dpAxis.draw(plXPos);
	//dpAxis.color(14);		dpAxis.draw(plXNeg);
	dpAxis.color(3);		dpAxis.draw(plYPos);
	//dpAxis.color(96);		dpAxis.draw(plYNeg);
	dpAxis.color(150);		dpAxis.draw(plZPos);
	//dpAxis.color(154);		dpAxis.draw(plZNeg);
//endregion 

//region Publish data
	_XE = vecX;
	_YE = vecY;
	_ZE = vecZ;
	
	if (!bDrag)
	{ 
		mapX = Map();
		mapX.setVector3d("vecX", vecX);
		mapX.setVector3d("vecY", vecY);
		mapX.setVector3d("vecZ", vecZ);
		mapX.setPlaneProfile("ppX", ppX);
		mapX.setPlaneProfile("ppY", ppY);
		mapX.setPlaneProfile("ppZ", ppZ);
		
		if (entDefine.bIsValid())
			assignToGroups(entDefine, 'T');
			
		_ThisInst.setSubMapX("AssemblyDefinition", mapX);
		
		
	}

	
	addRecalcTrigger(_kGripPointDrag, "_Pt0");	
	if(bDebug)_Pt0.vis(1);
//endregion 





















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
        <int nm="BreakPoint" vl="1542" />
        <int nm="BreakPoint" vl="364" />
        <int nm="BreakPoint" vl="1327" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-22278 a new property 'Prefix' has been added to support prefix based indexing of the assembly name" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="6/19/2024 11:19:44 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-22130: Add command to highlight entities of the assembly" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="5/31/2024 8:16:09 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21727 posnum assignment improved" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="5/2/2024 9:28:09 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21717 catching solid tolerances for posnum generation" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="3/21/2024 9:25:54 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21168 new properties to specify start posnum of assembly and its items" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="1/19/2024 11:26:08 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20820 new option to rotate coordSys" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="12/1/2023 2:55:04 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20646 comparison key ignores box location for posnum creation" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="11/24/2023 4:39:26 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20646 new property to enable/diable automatic numbering of assembeld genbeams, supporting massgroups as parent container if it contains genbeams" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="11/22/2023 3:07:10 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20036 assembly name (format) and information written to submapX &quot;AssemblyDefinition.Name&quot; and &quot;AssemblyDefinition.Information&quot;" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="9/12/2023 10:08:05 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20026 new read only property 'weight', base point set to point of gravity" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="9/12/2023 9:00:37 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19578 coordsys on legacy creation adjusted" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="7/20/2023 1:54:03 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19578 legacy creation based on stud assemblies added, bounding dimensions published as length, width and height" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="7/20/2023 1:21:03 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19490 property 'Name' renamed to 'Format' accepting format expressions, automatic posnum generation added" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="7/20/2023 10:14:49 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18761 bugfix collection entity is referenced and in block edit mode" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="4/20/2023 4:43:56 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-15141 beta version of method to collect quader from collectionEntity renamed" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="3/16/2023 8:21:04 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18207 supports assemblies containing curved beams" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="3/7/2023 12:04:48 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18207 performance enhanced, new commands to alter coordinate system" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="3/6/2023 3:25:09 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18207 initial version of assembly definition" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="3/3/2023 8:41:15 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End