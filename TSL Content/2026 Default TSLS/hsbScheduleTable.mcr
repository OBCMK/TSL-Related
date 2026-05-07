#Version 8
#BeginDescription
#Versions
Version 2.2 17.06.2024 HSB-22211 supporting implictly summary type function for metalPartCollections

Version 2.1 25.03.2024 HSB-21702 Erase instance in shopdraw if invalid data; dont show table 
Version 2.0 26.02.2024 HSB-21522 bugfix duplictaed quantity of element genbeam lists
Version 1.9 07.02.2024 HSB-21386 bugfix collecting hardware with query, collecting nested tools from genbeams
Version 1.8 05.02.2024 HSB-21276 grade display fixed
Version 1.7 24.11.2023 HSB-20703 sub-nested entities further enhanced (stacking)
Version 1.6 23.11.2023 HSB-20703 bugfix crashing acad, nested entities enhanced, grip behaviour enhanced, new property to toggle header appearance
Version 1.5 22.11.2023 HSB-20701 quantity fixed
Version 1.4 17.11.2023 HSB-20449 hardware added, new property painter added
Version 1.3 14.11.2023 HSB-20550 bounding shape published
Version 1.2 08.11.2023 HSB-20449 tsl property support added
Version 1.1 25.10.2023 HSB-20449 viewport support added
Version 1.0 24.10.2023 HSB-20449 innitial version of hsbScheduleTable












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
//region <History>
// #Versions
// 2.2 17.06.2024 HSB-22211 supporting implictly summary type function for metalPartCollections, Author Thorsten Huck
// 2.1 25.03.2024 HSB-21702 Erase instance in shopdraw if invalid data; dont show table Marsel Nakuci
// 2.0 26.02.2024 HSB-21522 bugfix duplictaed quantity of element genbeam lists , Author Thorsten Huck
// 1.9 07.02.2024 HSB-21386 bugfix collecting hardware with query, collecting nested tools from genbeams  , Author Thorsten Huck
// 1.8 05.02.2024 HSB-21276 grade display fixed , Author Thorsten Huck
// 1.7 24.11.2023 HSB-20703 sub-nested entities further enhanced (stacking) , Author Thorsten Huck
// 1.6 23.11.2023 HSB-20703 bugfix crashing acad, nested entities enhanced, grip behaviour enhanced, new property to toggle header appearance , Author Thorsten Huck
// 1.5 22.11.2023 HSB-20701 quantity fixed , Author Thorsten Huck
// 1.4 17.11.2023 HSB-20449 hardware added, new property painter added , Author Thorsten Huck
// 1.3 14.11.2023 HSB-20550 bounding shape published , Author Thorsten Huck
// 1.2 08.11.2023 HSB-20449 tsl property support added , Author Thorsten Huck
// 1.1 25.10.2023 HSB-20449 viewport support added , Author Thorsten Huck
// 1.0 24.10.2023 HSB-20449 innitial version of hsbScheduleTable , Author Thorsten Huck

/// <insert Lang=en>
/// Select entities and specify desired report
/// </insert>

// <summary Lang=en>
// This tsl creates a schedule table based on excel report definitions
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "hsbScheduleTable")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Add Entities") (_TM "|Select schedule table|"))) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Remove Entities") (_TM "|Select schedule table|"))) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Select Report") (_TM "|Select schedule table|"))) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Update Report Definition") (_TM "|Select schedule table|"))) TSLCONTENT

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

	String sDialogLibrary = _kPathHsbInstall + "\\Utilities\\DialogService\\TslUtilities.dll";
	String sClass = "TslUtilities.TslDialogService";	
	String listSelectorMethod = "SelectFromList";
	String optionsMethod = "SelectOption";
	String simpleTextMethod = "GetText";
	String askYesNoMethod = "AskYesNo";
	String showNoticeMethod = "ShowNotice";
	String showMultilineNotice = "ShowMultilineNotice";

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
	
	String strAssemblyPath = _kPathHsbInstall + "\\Utilities\\hsbExcel\\hsbExcel.dll";
	String strType = "hsbSoft.Cad.Reporting.ReportTslHelper";
	String kAscending = "Ascending", kDescending = "Descending";
	String kSummary = "Sum", kUnknown = "Unknown", kNone = "None";
	String tAll = T("|All partial reports|");
	Display dpTxt(-1), dpBackGround(-1);
	
	String kBlockSpaceMode = "BlockSpaceMode";
	int indexOfMovedGrip =  Grip().indexOfMovedGrip(_Grip);
//end Constants//endregion

//region Functions

	//region Entity functions

//	//region Function addTslEntities
//	// appends additional entities of a tsl
//	// t: the tslInstance to 
//	void addNestedEntities(Entity parents[], Entity& ents[])
//	{ 
//
//		for (int j=0;j<parents.length();j++) 
//		{ 
//			Entity parent = parents[j]; 
//
//			TslInst t =(TslInst)parent; 		
//			if (t.bIsValid())
//			{ 
//				GenBeam gbs[] = t.genBeam();
//				for (int i=0;i<gbs.length();i++) 
//					if (!gbs[i].bIsDummy() && ents.find(gbs[i])<0 && parents.find(gbs[i])<0)
//						ents.append(gbs[i]);
//		
//				Entity entsT[] = t.entity();
//				for (int i=0;i<entsT.length();i++) 
//					if (ents.find(entsT[i])<0 && parents.find(entsT[i])<0)
//						ents.append(entsT[i]);	
//				continue;
//			}
//
//			MetalPartCollectionEnt ce =(MetalPartCollectionEnt)parent; 		
//			if (ce.bIsValid())
//			{ 
//				MetalPartCollectionDef cd(ce.definition());
//				GenBeam gbs[] = cd.genBeam();
//				for (int i=0;i<gbs.length();i++) 
//					if (!gbs[i].bIsDummy() && ents.find(gbs[i])<0 && parents.find(gbs[i])<0)
//						ents.append(gbs[i]);
//		
//				Entity entsT[] = cd.entity();
//				for (int i=0;i<entsT.length();i++) 
//					if (ents.find(entsT[i])<0 && parents.find(entsT[i])<0)
//						ents.append(entsT[i]);			
//				continue;
//			}
//			Element el=(Element)parent; 		
//			if (el.bIsValid())
//			{ 
//				GenBeam gbs[] = el.genBeam();
//				for (int i=0;i<gbs.length();i++) 
//					if (!gbs[i].bIsDummy() && ents.find(gbs[i])<0 && parents.find(gbs[i])<0)
//						ents.append(gbs[i]);
//
//				{
//					Opening list[] = el.opening();
//					for (int i=0;i<list.length();i++) 
//						if (ents.find(list[i])<0 && parents.find(list[i])<0)
//							ents.append(list[i]);					
//				}
//				{
//					TslInst list[] = el.tslInstAttached();
//					for (int i=0;i<list.length();i++) 
//						if (ents.find(list[i])<0 && parents.find(list[i])<0)
//							ents.append(list[i]);					
//				}
//				{
//					NailLine list[] = el.nailLine();
//					for (int i=0;i<list.length();i++) 
//						if (ents.find(list[i])<0 && parents.find(list[i])<0)
//							ents.append(list[i]);					
//				}						
//				{
//					SawLine list[] = el.sawLine();
//					for (int i=0;i<list.length();i++) 
//						if (ents.find(list[i])<0 && parents.find(list[i])<0)
//							ents.append(list[i]);					
//				}								
//				continue;
//			}	
//			MasterPanel master =(MasterPanel)parent; 		
//			if (master.bIsValid())
//			{ 
//				ChildPanel childs[] = master.nestedChildPanels();
//				for (int i=0;i<childs.length();i++) 
//				{
//					Sip panel = childs[i].sipEntity();
//					if (ents.find(panel)<0 && parents.find(panel)<0)
//						ents.append(panel);
//				}	
//				continue;
//			}				
//		}//next j
//		
//		//reportNotice("\naddNestedEntities: " +parents.length() + " + "+ents.length());
//
//		return;
//	}//End addTslEntities //endregion


	//region Function addNestedEntities
	// appends additional entities of a tsl
	// t: the tslInstance to 
	void addNestedEntities(Entity parent, Entity& ents[])
	{ 
		int bLog = false;
		
		
		GenBeam g =(GenBeam)parent; 		
		if (g.bIsValid())
		{ 
			Entity entsT[] = g.eToolsConnected();
			if(bLog)reportNotice("\naddNestedEntities: "+ parent.formatObject("@(scriptName:D) @(Type:D) @(Style:D) @(Name:D) ") + entsT.length()); 
			for (int i=0;i<entsT.length();i++) 
				if (ents.find(entsT[i])<0 && parent!=entsT[i])
					ents.append(entsT[i]);	
			return;
		}		
		
		
		TslInst t =(TslInst)parent; 		
		if (t.bIsValid())
		{ 
			GenBeam gbs[] = t.genBeam();
			if(bLog)reportNotice("\naddNestedEntities: "+ parent.formatObject("@(scriptName:D) @(Type:D) @(Style:D) @(Name:D) ") + gbs.length()); 
			 	
			
			for (int i=0;i<gbs.length();i++) 
				if (!gbs[i].bIsDummy() && ents.find(gbs[i])<0)
					ents.append(gbs[i]);
	
			Entity entsT[] = t.entity();
			for (int i=0;i<entsT.length();i++) 
				if (ents.find(entsT[i])<0 && parent!=entsT[i])
					ents.append(entsT[i]);	
			return;
		}
		MetalPartCollectionEnt ce =(MetalPartCollectionEnt)parent; 		
		if (ce.bIsValid())
		{ 
			MetalPartCollectionDef cd(ce.definition());
			GenBeam gbs[] = cd.genBeam();
			for (int i=0;i<gbs.length();i++) 
				if (!gbs[i].bIsDummy() && ents.find(gbs[i])<0)
					ents.append(gbs[i]);
	
			Entity entsT[] = cd.entity();
			for (int i=0;i<entsT.length();i++) 
				if (ents.find(entsT[i])<0 && parent!=entsT[i])
					ents.append(entsT[i]);			
			return;
		}
	
		MasterPanel master =(MasterPanel)parent; 		
		if (master.bIsValid())
		{ 
			ChildPanel childs[] = master.nestedChildPanels();
			for (int i=0;i<childs.length();i++) 
			{
				Sip panel = childs[i].sipEntity();
				if (ents.find(panel)<0)
					ents.append(panel);
			}	
			return;
		}				
		MultiPage page=(MultiPage)parent; 		
		if (page.bIsValid())
		{ 
			Entity entsT[] = page.showSet();;
			for (int i=0;i<entsT.length();i++) 
				if (ents.find(entsT[i])<0 && parent!=entsT[i])
					ents.append(entsT[i]);	
			
			entsT = page.defineSet();;
			for (int i=0;i<entsT.length();i++) 
				if (ents.find(entsT[i])<0 && parent!=entsT[i])
					ents.append(entsT[i]);	

			return;
		}
		Section2d section=(Section2d)parent; 		
		if (section.bIsValid())
		{ 
			ClipVolume clip = section.clipVolume();
			if (clip.bIsValid())
			{ 
				Entity entsT[] = clip.entitiesInClipVolume();;
				for (int i=0;i<entsT.length();i++) 
					if (ents.find(entsT[i])<0 && parent!=entsT[i])
						ents.append(entsT[i]);	
				return;				
			}

		}	
//		ElementMulti multi=(ElementMulti)parent; 		
//		if (multi.bIsValid())
//		{ 
//			if(bLog)reportNotice("\naddNestedEntities: "+parent.typeDxfName()+" "+ parent.formatObject("@(scriptName:D) @(Type:D) @(Style:D) @(Name:D)"));
//			SingleElementRef refs[]= multi.singleElementRefs();
//			for (int j=0;j<refs.length();j++) 
//			{ 
//				reportNotice("\nref "+j + " "+ refs[j].number()); 	
//
//				Entity entsT[] =refs[j].entitiesFromMultiElementBuild(); 
//				for (int i=0;i<entsT.length();i++) 
//				{
//					Element el = (Element)entsT[i];
//					if (el.bIsValid() && ents.find(entsT[i])<0 && parent!=entsT[i])
//					{
//						ents.append(entsT[i]);
//						reportNotice("\nentsT "+i + " "+ entsT[i].typeDxfName() + " "+ entsT[i].formatObject("@(scriptName:D) @(Type:D) @(Style:D) @(Name:D)")); 	
//					}
//				} 
//			}//next i
//			return;
//		}

		Element el=(Element)parent; 		
		if (el.bIsValid())
		{ 
			if(bLog)reportNotice("\naddNestedEntities: "+parent.typeDxfName()+" "+ parent.formatObject("@(scriptName:D) @(Type:D) @(Style:D) @(Name:D)"));
			GenBeam gbs[] = el.genBeam();
			for (int i=0;i<gbs.length();i++) 
				if (!gbs[i].bIsDummy() && ents.find(gbs[i])<0)
					ents.append(gbs[i]);

			{
				Opening list[] = el.opening();
				for (int i=0;i<list.length();i++) 
					if (ents.find(list[i])<0)
						ents.append(list[i]);					
			}
			{
				TslInst list[] = el.tslInstAttached();
				for (int i=0;i<list.length();i++) 
					if (ents.find(list[i])<0)
						ents.append(list[i]);					
			}
			{
				NailLine list[] = el.nailLine();
				for (int i=0;i<list.length();i++) 
					if (ents.find(list[i])<0)
						ents.append(list[i]);					
			}						
			{
				SawLine list[] = el.sawLine();
				for (int i=0;i<list.length();i++) 
					if (ents.find(list[i])<0)
						ents.append(list[i]);					
			}								
			return;
		}

		return;
	}//End addNestedEntities //endregion

	//region Function orderEntities
	// orders entitities by given sort directions and properties and returns the quantity if numbered
	// ents: the entities to be ordered
	
	int[] orderEntities(Entity& ents[],String sSortingArgs[], int bSortingDescendings[], int nSortingIndices[])
	{ 
		int quantities[0]; 
		Entity entsX[0];
		
	//region order sorting args in reverse order
		for (int i=0;i<nSortingIndices.length();i++) 
			for (int j=0;j<nSortingIndices.length()-1;j++) 
				if (nSortingIndices[j]<nSortingIndices[j+1])
				{
					nSortingIndices.swap(j, j + 1);
					sSortingArgs.swap(j, j + 1);	
					bSortingDescendings.swap(j, j + 1);
				}
	//endregion 

	//region collect unique entities	
		String keys[0];
		for (int i=0;i<ents.length();i++) 
		{ 
			Entity& e= ents[i];
			String key = e.handle();
			int pos = e.formatObject("@(PosNum)").atoi();
			String style = e.formatObject("@(Definition:D)");// TODO metalPartCollectionStyle
			
			
			if (pos>0)
				key = e.typeName() + "_"+pos;
			else if (style.length()>0)
				key = e.typeName() + "_"+style;
				
			int n = keys.findNoCase(key ,- 1);
			if (n<0)
			{ 
				keys.append(key);
				entsX.append(e);
				quantities.append(1);
			}
			else
			{ 
				quantities[n] += 1;
			}
		}//next i
		ents = entsX;
	//endregion 
	
	//region order by args
		for (int x=0;x<sSortingArgs.length();x++) 
		{ 
			String arg = sSortingArgs[x]; 
			if (arg.right(1)==")")
			{ 
				arg = arg.left(arg.length() - 1);
				arg += ":PL10;0)";
			}
			
			
			int bDescending= bSortingDescendings[x]; 
			
			String values[0];
			for (int i=0;i<ents.length();i++) 
				values.append(ents[i].formatObject(arg));

		// order alphabetically
			for (int i=0;i<values.length();i++) 
				for (int j=0;j<values.length()-1;j++) 
					if (((values[j]>values[j+1]) && !bDescending) || (values[j]<values[j+1] && bDescending))
					{
						quantities.swap(j, j + 1);
						values.swap(j, j + 1);
						ents.swap(j, j + 1);
					} 
		}//next i
			
	//endregion 

		return quantities;
	}//End orderEntities //endregion
		
	//endregion 

	//region Report Functions

	Map getMapFromHardware(HardWrComp hwc)
	{
		Map m;
		
		m.setString("articleNumber",hwc.articleNumber());
		m.setString("name",hwc.name());
		m.setString("description",hwc.description());
		m.setString("manufacturer",hwc.manufacturer());
		m.setString("model",hwc.model());
		m.setString("material",hwc.material());
		m.setString("group",hwc.group());
		m.setString("category",hwc.category());
		m.setString("notes",hwc.notes());
		
		m.setInt("quantity",hwc.quantity());
		m.setInt("countType",hwc.countType());
		
		m.setDouble("dScaleX",hwc.dScaleX());
		m.setDouble("dScaleY",hwc.dScaleY());
		m.setDouble("dScaleZ",hwc.dScaleZ());		
		
		m.setEntity("linkedEntity", hwc.linkedEntity() );
		
		return m;
	}



	//region Function getGripIndexByName
	// returns the index of a grip by a given name
	int getGripIndexByName(String name)
	{ 
		int out=-1;		
		for (int i=0;i<_Grip.length();i++) 
			if (_Grip[i].name()==name)
			{
				out=i;
				break;
			}

		
		return out;
	}//End getGripIndexByName //endregion

	//region Function getSubReports
	String[] getSubReports(String report)
	{ 
		String out[0];
		
	// GetReportSections
		// CallDotNet1 method that accepts the following parameters in the input array.
		// Index 0 - the full path of the company folder.
		// Index 1 - the name of the report to get the sections for.
		String args[0];
		args.append(_kPathHsbCompany);	
		args.append(report);	
		out = callDotNetFunction1(strAssemblyPath, strType, "GetReportSections", args);
		out.sorted();
		if (out.length()>1)
			out.insertAt(0,tAll);
		return out;
	}//End getSubReports //endregion

	//region Function getReports
	// returns
	// t: the tslInstance to 
	String[] getReports()
	{ 
		String out[0];
		
		// CallDotNet1 method that accepts the following parameters in the input array.
		// Index 0 - the full path of the company folder.
		// all reports are returned
		String args[0];
		args.append(_kPathHsbCompany);
		out = callDotNetFunction1(strAssemblyPath, strType, "Reports", args);		
		
		out.sorted();
		return out;
	}//End getReports //endregion
	
	//region Function getReportSections
	// returns
	// t: the tslInstance to 
	void getReportSections(String report, Map& mapDefs)
	{ 

	// GetReportSections
		// CallDotNet1 method that accepts the following parameters in the input array.
		// Index 0 - the full path of the company folder.
		// Index 1 - the name of the report to get the sections for.
		String args[0];
		args.append(_kPathHsbCompany);	
		args.append(report);	
		String sections[] = callDotNetFunction1(strAssemblyPath, strType, "GetReportSections", args);
		sections.sorted();
		
		Map m;
		m.setString("report", report);
		if (sections.length()>1)
		{ 
			sections.insertAt(0,tAll);
			for (int j=0;j<sections.length();j++) 
			{ 
				m.setString("section", sections[j]);
				mapDefs.appendMap("Def", m);	 
			}//next j			
		}
		else
			mapDefs.appendMap("Def", m);

		return;

	}//End getReportSections //endregion	
		
	//region Function getDefNames
	// returns
	// t: the tslInstance to 
	String[] getDefNames(Map mapDefs, String& reports[], String& sections[])
	{ 
		String out[0];
		
		
		for (int i=0;i<mapDefs.length();i++) 
		{ 
			Map m = mapDefs.getMap(i);
			String report = m.getString("report");
			String section= m.getString("section");
			
			reports.append(report);
			sections.append(section);

			out.append(report + (section.length()>0?"-":"") + section);
			 
		}//next i

		return out;
	}//End getDefNames //endregion
	
	//region Function getReportMap
	// returns the report definition as map
	// report: the name of the report
	Map getReportMap(String report)
	{ 
		Map mapIn;
		mapIn.setString("ReportName", report);	
		mapIn.setString("CompanyPath", _kPathHsbCompany);	
		Map mapReport = callDotNetFunction2(strAssemblyPath, strType, "GetReportDefinition", mapIn);
		return mapReport;
	}//End getReportMap //endregion	
	
	//region Function getCellExtents
	// draws a cell and returns its shape
	PlaneProfile getCellExtents(String text, Point3d ptLoc, Vector3d vecX, Vector3d vecY, Display display, double textHeight, String dimStyle)
	{ 
		display.dimStyle(dimStyle);
		if (textHeight>0)display.textHeight(textHeight);
		
		double marginX = textHeight;// * .5;
		double marginY = textHeight;

		double dX = display.textLengthForStyle(text, dimStyle, textHeight);
		double dY = display.textHeightForStyle(text, dimStyle, textHeight);
		if (dX<dEps || dY<dEps)
			return PlaneProfile();
	
		Vector3d vecZ = vecY.crossProduct(vecY);
		CoordSys cs(ptLoc, vecX, vecY, vecZ);
		Vector3d vec = .5 * (vecX * (dX+marginX)-vecY* (dY+marginY));

		Point3d ptCen = ptLoc + vec;
		Point3d ptTxt = ptCen;//ptCen +vecX*alignHorizontal*.5*dX;	//ptTxt.vis(6);
		PlaneProfile pp(cs); 
		pp.createRectangle(LineSeg(ptCen-vec, ptCen+vec), vecX, vecY);

		return pp;
	}//End getCellExtents //endregion

	//region Function getEntitiesOfType
	// returns the entities of the specified type

	Entity[] getEntitiesOfType(Entity ents[], String typeName, String query)
	{ 
		Entity out[0];
		
		String type = "Entity";

		if (typeName.find("Model.Sip", 0, false) >- 1)type = "Panel";
		else if (typeName.find("Model.Beam", 0, false) >- 1)type = "Beam";
		else if (typeName.find("Model.Sheet", 0, false) >- 1)type = "Sheet";		
		else if (typeName.find("Model.CollectionEntity", 0, false) >- 1)type = "MetalPartCollectionEntity";
		else if (typeName.find("Model.TslInstance", 0, false) >- 1)type = "TslInstance";
		else if (typeName.find("Model.ElementWallStickFrame", 0, false) >- 1)type = "ElementWallStickFrame";
		else if (typeName.find("Model.HardwareComponent", 0, false) >- 1)type = "ToolEnt";
		else if (typeName.find("Model.MasterPanel", 0, false) >- 1)type = "MasterPanel";
		
		
		
		String tempName = "__ReportDef__";
		PainterDefinition pd(tempName);
		if (!pd.bIsValid())
			pd.dbCreate();

		if (pd.bIsValid())
		{ 
			pd.setType(type);
			if (query.length()>0 && type!="ToolEnt") // HSB-21386
			{
				pd.setFilter(query);
			}
			out = pd.filterAcceptedEntities(ents);
			pd.dbErase();
		}

//		if(bDebug)
//			for (int i=0;i<out.length();i++) 
//				reportNotice("\ngetEntitiesOfType: accepting " +i + " " +out[i].typeDxfName()); 
		


		return out;
	}//endregion

	//region Function getFormatArgument
	// returns the formatting argument from property or mapkey/path	
	// propName: the name of the property
	// sMapKey: the submapx key
	// sMapPath: the path of the submapx

	
	String getFormatArgument(String propName, String sMapKey, String sMapPath, int nRounding, String lengthUnit)
	{ 
		String arg;

	// force type of some known properties
		String sInts[] ={ "PosNum", "*Qty", "*QtyPosnum"};
		String sStrings[] ={ "Name", "Material", "Label", "SubLabel", "SubLabel2", "Information", "Description", "ArticleNumber", "Manufacturer","Style", "Group", "Manufacturer", "Grade"};		
		
		int bAsInt = propName.length()>0 && sInts.findNoCase(propName ,- 1) >- 1;
		int bAsString = propName.length()>0 && sStrings.findNoCase(propName ,- 1) >- 1;
		
		int bAddRounding = !bAsString && !bAsInt && lengthUnit!=kUnknown && nRounding>-1;
		
		String convUnit;
		if (lengthUnit!=kUnknown && !bAsString && !bAsInt)
		{ 
			if (lengthUnit=="Millimeter")
				convUnit = ":CU;mm";
			else if (lengthUnit=="Centimeter")
				convUnit = ":CU;cm";	
			else if (lengthUnit=="Meter")
				convUnit = ":CU;m";	
			else if (lengthUnit=="Feet")
				convUnit = ":CU;ft";
			else if (lengthUnit=="Inch")
				convUnit = ":CU;in";	
		}

	// purge potential pipes	
		if (propName.find("|",0, false)>-1)	propName = T(propName);
		
	//Special: convert some property names
		if (propName.find("SurfaceQuality",0,false)>-1 && propName.find("StyleName",0,false)>-1)
			propName = propName.left(propName.length() - 4);
		if ((propName.find("SurfaceQualityBottom",0,false)==0 || propName.find("SurfaceQualityTop",0,false)==0) &&  propName.right(5).makeUpper()!="STYLE")
			propName += "Style";

		else if (propName.find("Group.Name",0,false)>-1)
		{
			int n1 = propName.find("Group.Name", 0 ,false);
			int n2 = propName.find(".", n1 ,false);
			propName = propName.left(n2)+propName.right(propName.length()-n2-1);
		}
		else if (sMapKey.find("Group.Name",0,false)>-1)
		{
			int n1 = sMapKey.find("Group.Name", 0 ,false);
			int n2 = sMapKey.find(".", n1 ,false);
			sMapKey = sMapKey.left(n2)+sMapKey.right(sMapKey.length()-n2-1);
		}

	// TslProperty
		if (propName.find("*TslProperty",0,-1)>-1)
		{ 
			arg = "@(" +sMapPath;
			if (bAddRounding)
				arg += ":RL" + nRounding;			
			arg+= ":D;" + "\"" +"---"+"\"" + ")";
		}
	// format given
		else if (sMapKey.find("@(",0,false)>-1)
		{
			arg = sMapKey;
			if (arg.left(1)=="'")
				arg = arg.right(arg.length() - 1);
		}
	// property set
		else if (sMapKey.length()>0 && sMapPath.length()>0)
		{
			arg = "@(" + sMapKey + "." + sMapPath;
			arg += convUnit;
			if (bAddRounding)
				arg += ":RL" + nRounding;
				
			arg+= ":D;" + "\"" +"---"+"\"" + ")";							
		}
	/// empty column
		else if (propName.length()<1)
		{ 
			arg = "    ";
		}
	// default: byProperty name
		else
		{
			arg = "@(" + propName;
			arg += convUnit;
			if (bAddRounding)
				arg += ":RL" + nRounding;					
			arg+= ":D;" + "\"" +"---"+"\"" + ")";	
		}


		return arg;
	}//End getFormatArgument //endregion

	//endregion 

	//region Draw Functions

	//region Function drawCell
	// draws a cell and returns its shape
	void drawCell(String text, PlaneProfile pp, Display display, Display dispBack, int color, int colorBack,int colorBorder,  int transparency, double textHeight, String dimStyle, int alignHorizontal)
	{ 
		
		display.dimStyle(dimStyle);
		if (textHeight>0)display.textHeight(textHeight);

		
		double marginX = textHeight * .5;
		double marginY = textHeight;

		double dX = pp.dX();
		double dY = pp.dY();
		if (dX<dEps || dY<dEps)
			return PlaneProfile();
	
		CoordSys cs = pp.coordSys();
		Vector3d vecX = cs.vecX();
		Vector3d vecY = cs.vecY();

		Point3d ptCen = pp.ptMid();
		Point3d ptTxt = ptCen +vecX*alignHorizontal*(.5*dX-marginX);	//ptTxt.vis(6);

		if (colorBack < 256)	dispBack.color(colorBack);
		else					dispBack.trueColor(colorBack);			
		if (transparency>0)
			dispBack.draw(pp, _kDrawFilled,transparency);
		
		if (color < 256)	display.color(color);
		else				display.trueColor(color);
		display.transparency(0);
		display.draw(text, ptTxt, vecX, vecY, -alignHorizontal ,0);	
		
		if (colorBorder < 256)	display.color(colorBorder);
		else					display.trueColor(colorBorder);			
		display.draw(pp);
	
		return;
	}//End drawCell //endregion

	//region Function drawGetCell
	// draws a cell and returns its shape
	void drawGetCell(String text, Point3d ptLoc, Vector3d vecX, Vector3d vecY, Display display, Display dispBack, int color, int colorBack, int transparency, double textHeight, String dimStyle, int alignHorizontal)
	{ 
		if (color < 256)	display.color(color);
		else				display.trueColor(color);
		display.dimStyle(dimStyle);
		if (textHeight>0)display.textHeight(textHeight);
		
		if (colorBack < 256)	dispBack.color(colorBack);
		else					dispBack.trueColor(colorBack);		
		
		double marginX = textHeight * .5;
		double marginY = textHeight;

		double dX = display.textLengthForStyle(text, dimStyle, textHeight);
		double dY = display.textHeightForStyle(text, dimStyle, textHeight);
		if (dX<dEps || dY<dEps)return;
	
		Vector3d vecZ = vecY.crossProduct(vecY);
		CoordSys cs(ptLoc, vecX, vecY, vecZ);
		Vector3d vec = .5 * (vecX * (dX+marginX)-vecY* (dY+marginY));

		Point3d ptCen = ptLoc + vec;
		Point3d ptTxt = ptCen +vecX*alignHorizontal*.5*dX;	//ptTxt.vis(6);
		PlaneProfile pp(cs); 
		pp.createRectangle(LineSeg(ptCen-vec, ptCen+vec), vecX, vecY);
		
		dispBack.draw(pp);
		if (transparency>0)
			dispBack.draw(pp, _kDrawFilled,transparency);
			
		display.draw(text, ptTxt, vecX, vecY, -alignHorizontal ,0);		
	
		return;
	}//End drawGetCell //endregion
			
	//endregion 

//END Functions //endregion 

//region PreRequisites Painters and Dimstyles

	//region Painters

	String tDisabledEntry = T("<|Disabled|>");
	String tBySelection = T("<|bySelection|>");

// Get or create default painter definition
	String sPainterCollection;// = "TSL\\Stacking\\";
	String sPainters[0],sAllPainters[] = PainterDefinition().getAllEntryNames().sorted();
	for (int i=0;i<sAllPainters.length();i++) 
	{ 
		if (sPainterCollection.length()<1 || sAllPainters[i].find(sPainterCollection,0,false)==0)
		{
			PainterDefinition pd(sAllPainters[i]);
			if (!pd.bIsValid()){continue;}
			
		// add painter name	
			String name = sAllPainters[i];
			name = name.right(name.length() - sPainterCollection.length());
			if (sPainters.findNoCase(name,-1)<0)// && name!=tSelectionPainter)
				sPainters.append(name);
		}		 
	}//next i
	
//// Create Default Painters	
//	if (_bOnInsert || _bOnRecalc)
//	{ 
//		String types[] ={"Beam", "Panel"};
//		String names[] ={tPDBeams, tPDPanels};
//		String formats[] =
//		{
//			"@(SolidLength:RL0:PL5;0)_@(SolidHeight:RL0:PL5;0)", 
//			"@(SolidHeight:RL0:PL3;0)_@(SolidLength:RL0:PL5;0)_@(SolidWidth:RL0:PL5;0)"
//		};
//		for (int i=0;i<types.length();i++) 
//			createPainter(sPainters, types[i], "", formats[i], sPainterCollection, names[i]);	
//	}

	sPainters.sorted();	
	sPainters.insertAt(0, tDisabledEntry);
	//END Painters //endregion

	//region DimStyles
	// Find DimStyle Overrides, order and add Linear only
	String sDimStyles[0], sSourceDimStyles[0];
	{ 
	// append potential linear overrides	
		String sOverrides[0];
		for (int i=0;i<_DimStyles.length();i++) 
		{ 
			String dimStyle = _DimStyles[i]; 
			int n = dimStyle.find("$0", 0, false);	// indicating it is a linear override of the dimstyle
			if (n>-1 && sSourceDimStyles.find(dimStyle,-1)<0)
			{
				sDimStyles.append(dimStyle.left(n));
				sSourceDimStyles.append(dimStyle);
			}
		}//next i
		
	// append all non overrides	
		for (int i = 0; i < _DimStyles.length(); i++)
		{
			String dimStyle = _DimStyles[i]; 
			int nx = dimStyle.find("$", 0, false);	// <0 it is not any override of the dimstyle
			if (nx<0 && sDimStyles.findNoCase(dimStyle)<0)
			{ 
				sDimStyles.append(dimStyle);
				sSourceDimStyles.append(dimStyle);				
			}
		}

	// order alphabetically
		for (int i=0;i<sDimStyles.length();i++) 
			for (int j=0;j<sDimStyles.length()-1;j++) 
				if (sDimStyles[j]>sDimStyles[j+1])
				{
					sDimStyles.swap(j, j + 1);
					sSourceDimStyles.swap(j, j + 1);
				}
	}//endregion
		
//PreRequisites //endregion 

//region Properties
	String sSubReports[0],sReports[] = getReports();	
	String sReportName=T("|Report Definition|");	
	PropString sReport(0, sReports, sReportName);
	int bIsStaticEntry;
	if (!_bOnInsert)
	{
	// append entry of stored report 	
		bIsStaticEntry= sReports.findNoCase(sReport ,- 1)<0;
		if (bIsStaticEntry)
			sReports.insertAt(0, sReport);
		sReport = PropString (0, sReports, sReportName);	
	}
	sReport.setCategory(category);

	if (!bIsStaticEntry && sReport.length()>0 && indexOfMovedGrip<0)
		sSubReports = getSubReports(sReport);
	String sSubReportName=T("|Sub Report|");	
	PropString sSubReport(1, sSubReports, sSubReportName);	
	sSubReport.setDescription(T("|Defines the SubReport|"));
	sSubReport.setCategory(category);
	
	if (!bIsStaticEntry && sSubReports.length()>0 && sSubReports.findNoCase(sSubReport,-1)<0)
		sSubReport.set(sSubReports.first());
	//sSubReport.setReadOnly(sSubReports.length() < 2 || bIsStaticEntry? _kHidden: true);

	String sPainterName=T("|Filter|");	
	PropString sPainter(5, sPainters, sPainterName);	
	sPainter.setDescription(T("|Defines the painter definition to filter the entities|"));
	sPainter.setCategory(category);

category = T("|Display|");
	String sDimStyleName=T("|Dimstyle|");	
	PropString sDimStyle(2, sDimStyles, sDimStyleName);	
	sDimStyle.setDescription(T("|Defines the Dimstyle|"));
	sDimStyle.setCategory(category);
	String dimStyle = sSourceDimStyles[sDimStyles.find(sDimStyle,0)];
	if (_DimStyles.findNoCase(dimStyle ,- 1) < 0)dimStyle = _DimStyles.first();

	String sTextHeightName=T("|Text Height|");	
	PropDouble dTextHeight(nDoubleIndex++, U(100), sTextHeightName,_kLength);	
	dTextHeight.setDescription(T("|Defines the text height|") + T(", |0 = byDimstyle|"));
	dTextHeight.setCategory(category);
	
	String sColorName=T("|Color|");	
	PropInt nColor(nIntIndex++, 0, sColorName);	
	nColor.setDescription(T("|Defines the color|, ") + T("|0 = byReference|"));
	nColor.setCategory(category);

	String tStyleDefault = T("|Default|"), tStylePattern = T("|Pattern|"), tStylePatternHighlight=  T("|Pattern + Highlight 1st column|"), tStyleHighlight=T("|Highlight 1st column|"), sStyles[] ={tStyleDefault, tStylePattern, tStylePatternHighlight, tStyleHighlight };
	String sStyleName=T("|Style|");	
	PropString sStyle(3, sStyles, sStyleName);	
	sStyle.setDescription(T("|Defines the Style|"));
	sStyle.setCategory(category);

	String tABottom= T("|Bottom|"), tATop = T("|Top|"), sAlignments[] = {tABottom, tATop};
	String sAlignmentName=T("|Alignment|");	
	PropString sAlignment(4, sAlignments, sAlignmentName);	
	sAlignment.setDescription(T("|Defines how the table aligns to the insertion point|"));
	sAlignment.setCategory(category);

category = T("|Header|");
//	String sDescriptionName=T("|Description|");	
//	PropString sDescription(7, T("|Schedule Table| ")+ "@(TypeName:D)", sDescriptionName);	
//	sDescription.setDescription(T("|Defines the header of the schedule table|"));
//	sDescription.setCategory(category);
//	sDescription.setDefinesFormatting(_ThisInst);
	
	String tGrid = T("|Grid Lines|"),tHeaderMain = T("|Main Header|"), tHeaderAll=  T("|All Headers|"), tHeaderNone=T("|None|"), 
		sHeaders[] ={tHeaderMain,tHeaderAll, tHeaderNone };
	String sHeaderName=T("|Header|");	
	PropString sHeader(6, sHeaders, sHeaderName);	
	sHeader.setDescription(T("|Defines which headers to be shown|"));
	sHeader.setCategory(category);


//End Properties//endregion 

//region OnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }

		sSubReport.setReadOnly(_kHidden);

	// get all reports
		Map mapDefs;
		for (int i=0;i<sReports.length();i++) 
			getReportSections(sReports[i], mapDefs); 			

	// get combined report / section names
		String reports[0], sections[0]; 
		String names[] = getDefNames(mapDefs, reports, sections);

		sReport = PropString (0, names, sReportName);
		sReport.setDescription(T("|Defines the Report Definition|"));	
			
	// silent/dialog
		if (_kExecuteKey.length()>0 && TslInst().getListOfCatalogNames(scriptName()).findNoCase(_kExecuteKey,-1)>-1)
			setPropValuesFromCatalog(_kExecuteKey);						
	// standard dialog	
		else	
			showDialog();
		
	// identify selected subreport from combined list		
		int n = names.findNoCase(sReport ,- 1);		
		if (n >- 1 && sections.length()>n)
		{
			sReport.set(reports[n]);
			sSubReport.set(sections[n]);
		}

	// get current space and property ints
		int bInLayoutTab = Viewport().inLayoutTab();
		int bInPaperSpace = Viewport().inPaperSpace();
		int bInBlockSpace, bHasSDV;
		
	// find out if we are block space and have some shopdraw viewports
		Entity entsSDV[0];
		if (!bInLayoutTab)
		{
			entsSDV= Group().collectEntities(true, ShopDrawView(), _kAllSpaces);
		
		// shopdraw viewports found and no genbeams or multipages are found
			if (entsSDV.length()>0)
			{ 
				bHasSDV = true;
				Entity ents[]= Group().collectEntities(true, GenBeam(), _kAllSpaces);
				ents.append(Group().collectEntities(true, MultiPage(), _kAllSpaces));
				if (ents.length()<1)
				{ 
					bInBlockSpace = true;
				}
			}
		}

	//region Prompt for references
		Entity ents[0], showSet[0];
		MultiPage page;
		Section2d section; ClipVolume clipVolume;
		int bHasPage, bIsViewport, bIsHsbViewport, bHasSection;
		Element el;
		
	// Paperspace Viewport	
		if (bInLayoutTab && bInPaperSpace)
		{
			Viewport vp;
			_Viewport.append(getViewport(T("|Select a viewport|")));
			vp = _Viewport[_Viewport.length()-1]; 
			//dScale = vp.dScale();
			bIsViewport=true;			
		}
	// Model
		else
		{ 
		// prompt for entities
			PrEntity ssE;
			if (bInBlockSpace)
			{ 
				ssE = PrEntity(T("|Select shopdraw viewports|"), ShopDrawView());
			}	
			else
			{ 
				ssE = PrEntity(T("|Select entities|"), Entity());
				ssE.allowNested(true);
			}						
			if (ssE.go())
				ents.append(ssE.set());		
			
		// set to block space
			if (bInBlockSpace || bHasSDV)
			{ 
				ShopDrawView sdvs[0];
				for (int i=0;i<ents.length();i++) 
				{ 
					ShopDrawView sdv= (ShopDrawView)ents[i]; 
					if (sdv.bIsValid())
					{
						_Entity.append(sdv);
						_Pt0 = getPoint();			
						_Map.setInt(kBlockSpaceMode,true);
						return;
					}	 
				}//next i
			}			
		}

	// if a multipage or an element has been selected, ignore the rest of the sset			
		for (int i=0;i<ents.length();i++) 
		{ 
			page = (MultiPage)ents[i]; 
			section = (Section2d)ents[i]; 
			if (page.bIsValid())
			{
				bHasPage = true;
				_Entity.append(page);
				break;
			}
			else if (section.bIsValid())
			{
				bHasSection = true;	
				_Entity.append(section);
				break;
			}			
			el = (Element)ents[i]; 
		}//next i		

		if (!bHasPage && !bHasSection)
		{ 
			_Entity = ents;
		}

	//endregion 

	// store copy of report definition
		Map mapReport = getReportMap(sReport).getMap("ReportDefinition");
		_Map.setMap("ReportDefinition", mapReport);
		_Pt0 = getPoint();
		return;
	}			
//endregion 

//region Events
	if (_bOnDbCreated)setExecutionLoops(2);	

//endregion 


//region Standards
	
	
	Map mapReport, mapSections;
	if (indexOfMovedGrip<0)
	{ 
		sReport.setReadOnly(_kReadOnly);
		sReport.setDescription(T("|The name of the current report definition.|") + T("|Doubleclick to change definition|"));	
	
		mapReport = _Map.getMap("ReportDefinition");
		if (mapReport.length()<1)
		{ 
			mapReport = getReportMap(sReport).getMap("ReportDefinition");
			_Map.setMap("ReportDefinition", mapReport);
		}
		mapSections = mapReport.getMap("SectionCollection[]");
		if (mapSections.length()<1)
		{ 
			reportNotice("\n" + sReport + T(": |could not find any definitions|"));
			eraseInstance();
			return;
		}		
	}



	Display dp(nColor);
	dp.dimStyle(dimStyle);
	double textHeight = dTextHeight;
	if(textHeight<0)
		textHeight = dp.textHeightForStyle("O", dimStyle);
	else
		dp.textHeight(textHeight);


	Entity showSet[0]; showSet = _Entity;
	Element el;
	
	int bIsHsbViewport, bIsViewport = _Viewport.length()>0;
	int bAddPattern = sStyle == tStylePattern || sStyle == tStylePatternHighlight;
	int bAddHighlight = sStyle == tStylePatternHighlight || sStyle == tStyleHighlight;
	int bHeaderMain = sHeader == tHeaderMain, bHeaderAll = sHeader == tHeaderAll, bHeaderNone = sHeader == tHeaderNone;



	Vector3d vecX = bIsViewport?_XW:_XU;
	Vector3d vecY = bIsViewport?_YW:_YU;
	Vector3d vecZ = bIsViewport?_ZW:_ZU;
	int nDirY = sAlignment == tABottom ? 1 :- 1;
	Vector3d vecYDir = nDirY*vecY;	
	Line lnX(_Pt0, vecX);
	if (bDebug)dp.draw(scriptName(), _Pt0, _XW, _YW, 1, nDirY*2);

	if (bDebug)
	{ 
		for (int i=0;i<showSet.length();i++) 
		{ 
			reportNotice("\ndefineSet "+i + " "+ showSet[i].typeDxfName() + " "+ showSet[i].formatObject("@(scriptName:D) @(Type:D) @(Style:D) @(Name:D)")); 
			 
		}//next i
	}



//endregion 

//region Collect showset
	int bHasSDV;
	ShopDrawView sdvs[0];
	PlaneProfile ppSDVs[0];
	Entity entsAllNested[0];
	if (indexOfMovedGrip<0)
	{ 

		for (int i=0;i<_Entity.length();i++) 
		{ 
			ShopDrawView sdv= (ShopDrawView)_Entity[i]; 
			if (sdv.bIsValid())
			{
				bHasSDV = true;
				sdvs.append(sdv);
			//region Get bounds of viewports		
				PlaneProfile pp(CoordSys());
				Point3d pts[] = sdv.gripPoints();
				Point3d ptCen= sdv.coordSys().ptOrg();
				double dX = U(1000), dY =dX; // something			
				for (int i=0;i<2;i++) 
				{ 
					Vector3d vec = i == 0 ? _XW : _YW;
					pts = Line(_Pt0, vec).orderPoints(pts);
					if (pts.length()>0)	
					{
						double dd = vec.dotProduct(pts.last() - pts.first());
						if (i == 0)dX = dd;
						else dY = dd;
					}
					 
				}//next i
				
				PLine pl;
				Vector3d vec = .5 * (_XW * dX + _YW * dY);
				pl.createRectangle(LineSeg(ptCen - vec, ptCen + vec), _XW, _YW);
				pp.joinRing(pl, _kAdd);		
				//pp.extentInDir(_XW).vis(1);	
				
				ppSDVs.append(pp);
			//endregion 				
		
			}
		}//next i	

	// Viewport Mode
		if (bIsViewport)
		{ 
			Viewport vp= _Viewport[_Viewport.length()-1];
			el = vp.element();
			bIsHsbViewport = el.bIsValid();
			_Pt0.setZ(0);	
			
		// reset entity array on setting viewport layout
			if (bIsHsbViewport)
			{ 
				showSet.append(el);
				GenBeam genbeams[] = el.genBeam();
				for (int i=0;i<genbeams.length();i++) 
					showSet.append(genbeams[i]); 
				TslInst tsls[] = el.tslInstAttached();
				for (int i=0;i<tsls.length();i++) 
					showSet.append(tsls[i]); 
			}		
		}	
		
	// On generate shopdrawing -> mode 2
		else if (_bOnGenerateShopDrawing && bHasSDV)
		{
			Entity entDefine;	
		// interprete the list of ViewData in my _Map
			ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,2); // 2 means verbose
			
		// use the first entity / ShopDrawView for defining the show set from the define set.
				
			int nIndFound = ViewData().findDataForViewport(arViewData, sdvs.first());// find the viewData for my view
			if (nIndFound>=0) 
			{ 
			// my entView its viewdata is found at index nIndFound
				ViewData vwData = arViewData[nIndFound];
				showSet = vwData.showSetEntities();
	//			for (int i=0;i<showSet.length();i++) 
	//				reportNotice("\naccepting showset " +i + " " +showSet[i].typeDxfName()); 
				Entity defineSet[] = vwData.showSetDefineEntities();
	
				if (defineSet.length()>0)
					entDefine = defineSet.first();	
			}
			if (!entDefine.bIsValid()) 
			{
				reportMessage("\nError in "+scriptName()+": no define set entity found.");
				return;
			}	
		}// END IF if (_bOnGenerateShopDrawing && _kExecuteKey==_kShopDrawViewDataShowSet )			

	//region Collect and append nested items
		Entity entsNested[0];
		for (int i=0;i<showSet.length();i++) 
		{
			Entity e= showSet[i];
			int bIsAssemblyDef = e.formatObject("@(scriptName:D)").makeUpper()==("ASSEMBLYDEFINITION");
			if (sPainter!=tDisabledEntry || bIsAssemblyDef)
				addNestedEntities(e, entsNested);
		}
		{ 
			Entity ents1[0], ents2[0];
			ents1 = entsNested;
			for (int j=0;j<2;j++) 
			{ 
				for (int i=0;i<ents1.length();i++) 
				{ 
					Entity e= ents1[i];
					TslInst t = (TslInst)e;
					if (t.bIsValid() && t.scriptName().left(5).makeUpper()=="STACK")
					{
						addNestedEntities(e, ents2);
					}
					else if (t.bIsValid() && t.scriptName().left(5).makeUpper()=="SDR-T")//left(18).makeUpper()=="ASSEMBLYDEFINITION")
					{
						addNestedEntities(e, ents2);						
					}
				}
				entsNested.append(ents2);
				ents1 = ents2;
				ents2.setLength(0);
			}//next j
		}
		showSet.append(entsNested);		
		entsAllNested.append(entsNested);	
		// HSB-21522 purge set: avoid duplicates
		{ 
			Entity temps[0];
			for (int i=0;i<showSet.length();i++) 
				if (temps.find(showSet[i])<0)
					temps.append(showSet[i]);
			showSet = temps;		
		}
		
		if (bDebug)
			for (int i=0;i<showSet.length();i++) 
				reportNotice("\n"+i + " " + showSet[i].formatObject("@(ScriptName:D) @(TypeName:D)")); 
		
		
		if (sPainter!=tDisabledEntry)
		{ 
			PainterDefinition pd(sPainter);
			if (pd.bIsValid())
				showSet = pd.filterAcceptedEntities(showSet);
		}
	//endregion 

	}
//endregion 



//region Grip Management #GM

	//_Grip.setLength(0);
	Point3d ptLoc=_Pt0;
	int bDrag, bOnDragEnd, bDragLocation,bDragEndLocation, bMoved;
	Grip grip;
	Vector3d vecOffsetApplied;
		
	if (indexOfMovedGrip>-1)
	{ 
		grip = _Grip[indexOfMovedGrip];
		vecOffsetApplied = grip.vecOffsetApplied();		
		bDrag = _bOnGripPointDrag && _kExecuteKey=="_Grip";
		bOnDragEnd = !_bOnGripPointDrag;	
		bDragLocation = grip.name() == "Location";
		bDragEndLocation = grip.name() == "End";
	}
	else
	{ 
		addRecalcTrigger(_kGripPointDrag, "_Grip");	
		_ThisInst.setAllowGripAtPt0(false);			
	}

	

//region Dragging Column Width
	if (bDrag && grip.name().find("Column", 0, false)>-1)
	{ 
		String tokens[] = grip.name().tokenize("_");
		
		int nEnd = getGripIndexByName("End");
		Point3d ptEnd = nEnd >- 1 ? _Grip[nEnd].ptLoc() : _PtW;

		int nPrevious = tokens[1].atoi()-1;
		if (nPrevious>-1)
			nPrevious = getGripIndexByName("Column_" + nPrevious);
		
		Point3d pt1 = nPrevious<0?ptLoc:_Grip[nPrevious].ptLoc();
		Point3d pt2 = grip.ptLoc();
		pt2+=vecY*vecY.dotProduct(ptEnd-pt2);
		double dx = vecX.dotProduct(pt2 - pt1);
		if (dx<=dEps)
		{ 
			dp.trueColor(red);
			PLine pl(pt1, pt1 + vecYDir * 2*textHeight);
			dp.draw(pl);
			return;
		}
		
		dp.trueColor(lightblue, 50);
	
		PlaneProfile pp;	 
		pp.createRectangle(LineSeg(pt1, pt2), vecX, vecY);
		dp.draw(pp, _kDrawFilled);
//		
//		setExecutionLoops(2);
		return;
	}
//endregion 

// Collect and order column grips
	Grip grips[0]; int nColumns[0], nGripIndices[0]; double dWidthColumns[0];

	if (_Grip.length() < 1)
	{
		{ 
			Grip g;
			g.setPtLoc(_Pt0);
			g.setVecX(vecX);
			g.setVecY(vecY);			
			g.addHideDirection(vecX);
			g.addHideDirection(vecY);			
			g.setColor(40);
			g.setShapeType(_kGSTCircle);
			g.setName("Location");
			g.setIsRelativeToEcs(false);
			g.setToolTip(T("|Moves the location of the schedule table|"));				
			_Grip.append(g); 
			g.setColor(9);
			g.setPtLoc(_Pt0+ (vecX+vecY)*textHeight);
			g.setName("End");
			g.setIsRelativeToEcs(false);
			g.setToolTip(T("|Moves the location of the schedule table|"));				
			_Grip.append(g); 			
		}		
	}
	else
	{ 
		
		for (int i = 0; i < _Grip.length(); i++)
		{
			Grip& g = _Grip[i];
			String name = g.name();
			if (name.find("Location", 0, false) == 0)
				ptLoc = g.ptLoc();
			else if (name.find("Column", 0, false) == 0)
			{
				String tokens[] = name.tokenize("_");
				int c = tokens[1].atoi();
				grips.append(g);
				nColumns.append(c);
				nGripIndices.append(i);
				dWidthColumns.append(textHeight*10);
			}
		}

	// order by column index
		for (int i=0;i<grips.length();i++) 
			for (int j=0;j<grips.length()-1;j++) 
				if (nColumns[j]>nColumns[j+1])
				{	
					grips.swap(j, j + 1);
					nColumns.swap(j, j + 1);
					nGripIndices.swap(j, j + 1);
					dWidthColumns.swap(j, j + 1);
				}

		if (!bOnDragEnd && !bDrag)
			for (int i=0;i<grips.length();i++) 
			{ 
				Grip& g = grips[i];
				int c = nColumns[i];
				int n = nGripIndices[i];
				Point3d pt = lnX.closestPointTo(g.ptLoc());
				Point3d ptPrev = (i == 0 ? _Pt0 : grips[i - 1].ptLoc());
				double dx = vecX.dotProduct(pt - ptPrev);
				if (dx<dEps)
				{ 
					pt = ptPrev + vecYDir * (i + 1) * textHeight / 8;
					dx = 0;
				}
	
				dWidthColumns[i] = dx;
				if (_Grip.length()>n)
				{
					_Grip[n].setPtLoc(pt);
					_Grip[n].setColor(dx<=0?253:4);
					g.setPtLoc(pt);
				}
			}//next i

	}	


	if (bOnDragEnd)
	{
		Grip g = grip;
		String name = g.name();
		if (bDragLocation)
			_Pt0 =ptLoc;//+= vecOffsetApplied;
//		else if (bDragEndLocation)
//			_Pt0 += vecOffsetApplied;			
		else if (name.find("Column",0,false)>-1 && vecOffsetApplied.dotProduct(vecX)>0)
		{ 
			String tokens[] = name.tokenize("_");
			
			int this = tokens[1].atoi();
			for (int i=this+1;i<grips.length();i++) 
			{
				int n = nGripIndices[i];
				_Grip[n].setPtLoc(_Grip[n].ptLoc()+vecOffsetApplied);
			}
//			
//			
//			for (int i=0;i<_Grip.length();i++) 
//			{ 
//				Grip& g = _Grip[i];
//				String name = g.name();
//				String tokens2[] = name.tokenize("_");
//				if (tokens2.length()>1)
//				{ 
//					int next = tokens[1].atoi();
//					if (next>nThis)
//						g.setPtLoc(g.ptLoc() + vecOffsetApplied);
//				}
//				 
//			}//next i			
		}
	
			
		setExecutionLoops(2);
		return;
	}
	
	
	
	
	
//End Grip Management #GM //endregion 

//region Loop Definitions
	int bCreateSubReport = !bDebug && sSubReport == tAll && _kExecutionLoopCount==1;
//	
	String sHeaderText;// = sDescription;
//	if (showSet.length()>0)
//		sHeaderText = showSet[0].formatObject(sHeaderText);
	double dYHeader = dp.textHeightForStyle(sHeaderText, dimStyle, textHeight) + textHeight;	
	
	Point3d ptx = ptLoc; // offset by headerheight


//Header Content
////
//	int nGripEnd = getGripIndexByName("End");
//	if (nGripEnd>-1 && sHeaderText.length()>0)
//	{
//		
//		Point3d pt1 = _Pt0, pt2 = pt1 + vecX * vecX.dotProduct(_Grip[nGripEnd].ptLoc() - pt1)+vecYDir*dYHeader;
//		PlaneProfile pp;
//		pp.createRectangle(LineSeg(pt1, pt2), vecX, vecY);
//		drawCell(sHeaderText, pp, dp, dpBackGround, nColor, 0,nColor, 0,  textHeight, dimStyle, 0);
//					
//	}

	double dTableHeight, dTableWidth;
	for (int jj=0;jj<mapSections.length();jj++) 
	{ 
		
		Map mapSection = mapSections.getMap(jj);
		String sSectionName = mapSection.getString("SheetName");
		if (sSubReport!=tAll && sSectionName!=sSubReport)
		{ 
			continue;
		}

		Map mapRowDefinitions = mapSection.getMap("RowDefinition[]");
		int numRows;
		
		
	// Specify column widths	
		double dColumnWidths[0];
		dColumnWidths = dWidthColumns;
		int bColumnByGrips[0];
		for (int i=0;i<dColumnWidths.length();i++)
			bColumnByGrips.append(true);	
//		for (int i=0;i<_Grip.length();i++) 
//		{ 
//			int nThis = getGripIndexByName("Column_" + i);
//			int nPrevious = getGripIndexByName("Column_" + (i-1));
//			
//			Point3d ptThis = nThis >- 1 ? _Grip[nThis].ptLoc() : ptLoc;			
//			Point3d ptPrevious = nPrevious >- 1 ? _Grip[nPrevious].ptLoc() : ptLoc;
//			
//			if (nThis>-1)
//			{ 
//				double d = vecX.dotProduct(ptThis - ptPrevious);
//				dColumnWidths.append(d);
//				bColumnByGrips.append(true);
//			}	 
//		}//next i

		for (int j=0;j<mapRowDefinitions.length();j++) 
		{ 
			Map mapRowDefinition= mapRowDefinitions.getMap(j);
			String rowName = mapRowDefinition.getString("Name");
			String rowType = mapRowDefinition.getString("Type");
			String sQuery = mapRowDefinition.getString("Query");
			Map mapColumns = mapRowDefinition.getMap("Columns[]");

		// get entities of specified type
			Entity ents[] = getEntitiesOfType(showSet, rowType, sQuery);
			
//		// remove nested 
//			if (sPainter==tDisabledEntry)
//				for (int a=ents.length()-1; a>=0 ; a--) 
//				{ 
//					if (entsAllNested.find(ents[a])>-1)
//						ents.removeAt(a); 			
//				}//next a


			if (bDebug && ents.length()>0)
			{ 
				reportNotice("\nrowType" +rowType + " contains entities " + ents.length());
			}

			Map mapRow,mapRows;
			double rowHeight;
			
		// lists of formatting argument and width per column	
			String sArgs[0]; 
			//double dColumnWidths[0];
			
		// list of sorting properties	
			String sSortingArgs[0];
			int bSortingDescendings[0];
			int nSortingIndices[0];
			
		// list of summary columns
			int nSummaryIndices[0];
			double dSummaries[0];
			int nSummaries[0];
			
			int nColumnIndexRowSummary=-1;
			
			
		//region get header and formatting args
		
			Map mapCells;
			for (int a=0;a<mapColumns.length();a++) 
			{ 
				Map m = mapColumns.getMap(a);
				int nColumn = m.getInt("Column");
				
				String sPropName = m.getString("PropertyName");
				String sHeaderName= m.getString("DisplayName");
				String sLengthUnit = m.getString("LengthUnit");
				String SortDirection = m.getString("SortDirection");
				String MapKey = m.getString("MapKey");
				String MapPath = m.getString("MapPath");
				String SummaryType= m.getString("SummaryType");
				String SummaryFunction= m.getString("SummaryFunction");
				if (SummaryFunction==kSummary)
				{
					nSummaryIndices.append(a);
					dSummaries.append(0);
					nSummaries.append(0);
				}
				if (SummaryType==kSummary) // last appearance of summary type, Row SummaryType = Sum
				{ 
					nColumnIndexRowSummary = a;
				}				
				
				int UnitType = m.getInt("UnitType");
				int nSortIndex = m.getInt("SortIndex");
				int nRounding = m.getInt("Rounding");				
				int bDescending = m.getString("SortDirection") == kDescending;

				String arg = getFormatArgument(sPropName, MapKey, MapPath, nRounding, sLengthUnit);
				sArgs.append(arg);
				
				if (nSortIndex>-1)
				{ 
					nSortingIndices.append(nSortIndex);
					bSortingDescendings.append(bDescending);
					sSortingArgs.append(arg);
				}
				

				String text = sHeaderName;// + "\n" + sPropName;
				if (text.find("|",0, false)>-1)text = T(text);
				
				PlaneProfile pp = getCellExtents(text, ptx, vecX, vecY, dp, textHeight, dimStyle);
				
				double dX = pp.dX();
				double dY = pp.dY();
				
				if (dColumnWidths.length()<a+1)
				{
					dColumnWidths.append(dX);
					bColumnByGrips.append(false);
				}
				if (bHeaderNone || (j>0 && !bHeaderAll)){ continue;}// don't draw header
						
				
			// write output cell	
				Map mapCell;
				mapCell.setInt("columnIndex", a);
				mapCell.setInt("alignmment", 0);
				mapCell.setDouble("dX", dX);
				mapCell.setDouble("dY", dY);
				mapCell.setString("text", text);
				mapCells.appendMap("Cell", mapCell);
				
				rowHeight = rowHeight < dY ? dY:rowHeight;

			}//next a			
			
			
			mapRow.setDouble("rowHeight", rowHeight);
			dTableHeight += rowHeight;
			mapRow.setMap("Cell[]", mapCells);
			mapRows.appendMap("Row", mapRow);
			mapCells=Map();					
		//endregion 


			int quantities[] = orderEntities(ents, sSortingArgs, bSortingDescendings, nSortingIndices);


		//region Hardware Data
			if (rowType.find("HardwareComp",0, false)>-1)
			{ 
			
			// try to interprete the query
				String sCatQuery;
				{ 
					String tokens[] = sQuery.tokenize("=");
					if (tokens.length()==2)
					{ 
						String s = tokens[1];
						if (s.left(1)=="'" && s.right(1)=="'")
						{ 
							s = s.right(s.length() - 1);
							sCatQuery = s.left(s.length() - 1);	
						}
					}
				}

			
			// Summarized export // HSB-21386
				if (nSummaryIndices.length()>0)
				{ 
				// collect all hardware components
					HardWrComp hwcs[0];					
					for (int a=0;a<ents.length();a++)
					{ 
						ToolEnt e= (ToolEnt)ents[a];
						if (!e.bIsValid() || e.numHardWrComps()<1){ continue;}
						
						HardWrComp _hwcs[0];	
						_hwcs.append(e.hardWrComps());
						for (int b=_hwcs.length()-1; b>=0 ; b--) 
						{ 
							if (sCatQuery.length()>0 && _hwcs[b].category().find(sCatQuery,0,false)<0)
							{ 
								_hwcs.removeAt(b);
								continue;
							}
							_hwcs[b].setLinkedEntity(e); 
							
						}//next b
						
						hwcs.append(_hwcs);
							
					}
	
				// summarize
					HardWrComp hwcsX[0];
					String articles[0];//in synch with hwcs
					for (int h=0;h<hwcs.length();h++)  
					{ 
						HardWrComp hwc = hwcs[h]; 
						int qty = hwc.quantity();
						String article = hwc.articleNumber();
						int n = articles.findNoCase(article ,- 1);
						if (n<0)
						{
							hwcsX.append(hwc);
							articles.append(article);
						}
					// increment summarize fields	
						else
						{ 
							HardWrComp& hwx = hwcsX[n];
							for (int j=0;j<nSummaryIndices.length();j++) 
							{  
								String arg = sArgs[nSummaryIndices[j]];
								if(arg.find("ScaleX",0,false)>-1)
									hwx.setDScaleX(hwx.dScaleX() + hwc.dScaleX()*qty);
								else if(arg.find("ScaleY",0,false)>-1)
									hwx.setDScaleY(hwx.dScaleY() + hwc.dScaleY()*qty);	
								else if(arg.find("ScaleZ",0,false)>-1)
									hwx.setDScaleZ(hwx.dScaleZ() + hwc.dScaleZ()*qty);	
								else if(arg.find("Quantity",0,false)>-1)
									hwx.setQuantity(hwx.quantity() + qty);										
							}//next j
						}
					}//next h

					rowHeight = 0;
					for (int h=0;h<hwcsX.length();h++) 
					{ 
						HardWrComp hwc= hwcsX[h]; 
						Entity e = hwc.linkedEntity();
						int qty = hwc.quantity();
						for (int i = 0; i < sArgs.length(); i++)
						{
							String arg = sArgs[i];
							Map mapAdd;
							mapAdd.setInt("*Qty", qty);
							mapAdd.setInt("*QtyPosNum",qty );//quantities[a]
							mapAdd.setDouble("ScaleX", hwc.dScaleX());
							mapAdd.setDouble("ScaleY", hwc.dScaleY());
							mapAdd.setDouble("ScaleZ", hwc.dScaleZ());
							
							mapAdd.setString("articleNumber", hwc.articleNumber());
							mapAdd.setString("category", hwc.category());							
							mapAdd.setString("countType", hwc.countType());
							mapAdd.setString("Description", hwc.description());
							mapAdd.setString("groupname", hwc.group());
							mapAdd.setString("Model", hwc.model());
							mapAdd.setString("manufacturer", hwc.manufacturer());
							mapAdd.setString("material", hwc.material());
							mapAdd.setString("name", hwc.name());
							mapAdd.setString("notes", hwc.notes());

							String text = e.formatObject(arg, mapAdd);
							
						// find out if text shall be treated as double or int	
							int bAsDouble, bAsInt;
							double dText = text.atof();
							int nText = text.atoi();					
							{ 
								if ((String)dText == text)
									bAsDouble=true;
								else if ((String)nText == text)
									bAsInt=true;						
							}

						// try to convert if tagged as summary column
							int si = nSummaryIndices.find(i);
							if (si>-1 && bAsDouble)dSummaries[si] += dText*qty;
							else if (si>-1 && bAsInt)nSummaries[si] += nText*qty;
		
							PlaneProfile pp = getCellExtents(text, ptx, vecX, vecY, dp, textHeight, dimStyle);					
							double dX = pp.dX();
							double dY = pp.dY();
		
							
							if (dColumnWidths[i]<dX && !bColumnByGrips[i])
								dColumnWidths[i] = dX;
								
							Map mapCell;
							mapCell.setEntity("ent", e);
							mapCell.setInt("columnIndex", i);
							mapCell.setInt("alignmment", (bAsDouble|| bAsInt)?1:-1);
							mapCell.setDouble("dX", dX);
							mapCell.setDouble("dY", dY);
							mapCell.setString("text", text);
							mapCells.appendMap("Cell", mapCell);
							
							//ptx += vecX*pp.dX();
							rowHeight = rowHeight < pp.dY() ? pp.dY():rowHeight;
						}//next i
					
						mapRow.setDouble("rowHeight", rowHeight);
						dTableHeight += rowHeight;
						mapRow.setMap("Cell[]", mapCells);
						mapRows.appendMap("Row", mapRow);
						
						mapCells=Map();	

					}//next h					
				
					
					
					
				}
			
			
			// By entity
				else
				{ 
					for (int a=0;a<ents.length();a++)
					{ 
						rowHeight = 0;
						ToolEnt e= (ToolEnt)ents[a];
						if (!e.bIsValid() || e.numHardWrComps()<1){ continue;}
						HardWrComp hwcs[] = e.hardWrComps();
						
						for (int h=0;h<hwcs.length();h++) 
						{ 
							HardWrComp hwc= hwcs[h]; 
							
	
							for (int i = 0; i < sArgs.length(); i++)
							{
								String arg = sArgs[i];
								Map mapAdd;
								mapAdd.setInt("*Qty", quantities[a]);
								mapAdd.setInt("*QtyPosNum", quantities[a]);
								mapAdd.setDouble("ScaleX", hwc.dScaleX());
								mapAdd.setDouble("ScaleY", hwc.dScaleY());
								mapAdd.setDouble("ScaleZ", hwc.dScaleZ());
								
								mapAdd.setString("articleNumber", hwc.articleNumber());
								mapAdd.setString("category", hwc.category());							
								mapAdd.setString("countType", hwc.countType());
								mapAdd.setString("Description", hwc.description());
								mapAdd.setString("groupname", hwc.group());
								mapAdd.setString("Model", hwc.model());
								mapAdd.setString("manufacturer", hwc.manufacturer());
								mapAdd.setString("material", hwc.material());
								mapAdd.setString("name", hwc.name());
								mapAdd.setString("notes", hwc.notes());
	
								String text = e.formatObject(arg, mapAdd);
								
							// find out if text shall be treated as double or int	
								int bAsDouble, bAsInt;
								double dText = text.atof();
								int nText = text.atoi();					
								{ 
									if ((String)dText == text)
										bAsDouble=true;
									else if ((String)nText == text)
										bAsInt=true;						
								}

							// try to convert if tagged as summary column
								int si = nSummaryIndices.find(i);
								if (si>-1 && bAsDouble)dSummaries[si] += dText*quantities[a];
								else if (si>-1 && bAsInt)nSummaries[si] += nText*quantities[a];
			
								PlaneProfile pp = getCellExtents(text, ptx, vecX, vecY, dp, textHeight, dimStyle);					
								double dX = pp.dX();
								double dY = pp.dY();
			
								
								if (dColumnWidths[i]<dX && !bColumnByGrips[i])
									dColumnWidths[i] = dX;
									
								Map mapCell;
								mapCell.setEntity("ent", e);
								mapCell.setInt("columnIndex", i);
								mapCell.setInt("alignmment", (bAsDouble|| bAsInt)?1:-1);
								mapCell.setDouble("dX", dX);
								mapCell.setDouble("dY", dY);
								mapCell.setString("text", text);
								mapCells.appendMap("Cell", mapCell);
								
								//ptx += vecX*pp.dX();
								rowHeight = rowHeight < pp.dY() ? pp.dY():rowHeight;
							}//next i
						
							mapRow.setDouble("rowHeight", rowHeight);
							dTableHeight += rowHeight;
							mapRow.setMap("Cell[]", mapCells);
							mapRows.appendMap("Row", mapRow);
							
							mapCells=Map();	

						}//next h
						
						
						
					}					
				}
			
				
				
				
				
				

			}
		//endregion 
	
		//region Entity Data
			else
			{ 
				
				int xr = mapRows.length();
				
				Map mapNewRows;
				for (int a=0;a<ents.length();a++) 
				{ 
					rowHeight = 0;
					Entity e= ents[a]; 
//					MasterPanel mp = (MasterPanel)e;

					mapRow = Map();
					mapRow.setEntity("ent", e);
	
					for (int i=0;i<sArgs.length();i++) 
					{ 
						String arg = sArgs[i];
						Map mapAdd;
						mapAdd.setInt("*Qty", quantities[a]);
						mapAdd.setInt("*QtyPosNum", quantities[a]);
//						if (mp.bIsValid())mapAdd.setDescription("Description", mp.);
						
						String text = e.formatObject(arg, mapAdd);
						
					// find out if text shall be treated as double or int	
						int bAsDouble, bAsInt;
						double dText = text.atof();
						int nText = text.atoi();					
						{ 
							if ((String)dText == text)
								bAsDouble=true;
							else if ((String)nText == text)
								bAsInt=true;						
						}
						
						
					// try to convert if tagged as summary column
						int si = nSummaryIndices.find(i);
						if (si>-1 && bAsDouble)dSummaries[si] += dText*quantities[a];
						else if (si>-1 && bAsInt)nSummaries[si] += nText*quantities[a];
	
						PlaneProfile pp = getCellExtents(text, ptx, vecX, vecY, dp, textHeight, dimStyle);					
						double dX = pp.dX();
						double dY = pp.dY();
	
						
						if (dColumnWidths[i]<dX && !bColumnByGrips[i])
							dColumnWidths[i] = dX;
							
						Map mapCell;
						mapCell.setEntity("ent", e);
						mapCell.setInt("columnIndex", i);
						mapCell.setInt("alignmment", (bAsDouble|| bAsInt)?1:-1);
						mapCell.setDouble("dX", dX);
						mapCell.setDouble("dY", dY);
						mapCell.setString("text", text);
						mapCells.appendMap("Cell", mapCell);
						
						//ptx += vecX*pp.dX();
						rowHeight = rowHeight < pp.dY() ? pp.dY():rowHeight;
					}//next i
					
					mapRow.setDouble("rowHeight", rowHeight);
					dTableHeight += rowHeight;
					mapRow.setMap("Cell[]", mapCells);
					mapNewRows.appendMap("Row", mapRow);
					//mapRows.appendMap("Row", mapRow);
					mapCells=Map();	
					//ptx += vecX*vecX.dotProduct(_Pt0 - ptx) - vecY * rowHeight;
				}//next a
				
//			// Increment row quantity for identical rows
//				Map mapSummarizedRows;
//				if (nColumnIndexRowSummary>-1 && mapNewRows.length()>1)
//				{ 
//					int cnt = mapNewRows.length() - 1;
//					for (int a=mapNewRows.length()-1; a>0 ; a--) 
//					{ 
//						Map mapRowA = mapNewRows.getMap(a);
//						
//
//						for (int b=a-1; b>=0 ; b--) 
//						{ 
//							Map mapCellsA = mapRowA.getMap("Cell[]");
//							Map mapCellsB = mapNewRows.getMap(b).getMap("Cell[]");
//							
//							if (mapCellsA.length()==mapCellsB.length())
//							{ 
//								int bMatch=true;
//								for (int c=0;c<mapCellsA.length();c++) 
//								{ 
//									if (c==nColumnIndexRowSummary){ continue;}
//
//
//									String textA = mapCellsA.getMap(c).getString("text");	
//									String textB = mapCellsB.getMap(c).getString("text");	
//									if (textA!=textB)
//									{ 
//										bMatch = false;
//										break;
//									}		
//								}//next c
//								
//								if (bMatch)
//								{ 
//									Map mapCellA= mapCellsA.getMap(nColumnIndexRowSummary);
//									Map mapCellB= mapCellsB.getMap(nColumnIndexRowSummary);
//									
//									// find out if text shall be treated as double or int
//									String textA = mapCellA.getString("text");
//									String textB = mapCellB.getString("text");
//									
//									int bAsDouble, bAsInt;
//									double dTextB= textB.atof(), dTextA = textA.atof();
//									int nTextB = textB.atoi(), nTextA = textA.atoi();					
//									{ 
//										if ((String)dTextA == textA)
//											bAsDouble=true;
//										else if ((String)nTextA == textA)
//											bAsInt=true;						
//									}
//									if (!bAsDouble && bAsInt){ continue;}
//	
//									String text;
//									if (bAsInt)
//									{ 
//										text = nTextA + nTextB;
//	
//									}
//									else if (bAsDouble)
//									{ 
//										text = dTextA + dTextB;
//									}
//									
//									
//									PlaneProfile pp = getCellExtents(text, ptx, vecX, vecY, dp, textHeight, dimStyle);					
//									double dX = pp.dX();
//									double dY = pp.dY();
//
//									mapCellA.setDouble("dX", dX);
//									mapCellA.setDouble("dY", dY);
//									mapCellA.setString("text", text);
//									
//									Map mapNewCells;// = mapNewRows.getMap(a).getMap("Cell[]");
//									for (int c=0;c<mapCellsA.length();c++) 
//									{ 
//										if (c!=nColumnIndexRowSummary)
//											mapNewCells.appendMap("Cell", mapCellsA.getMap(c));
//										else
//											mapNewCells.appendMap("Cell", mapCellA);
//											
//									}
//									
//									mapRowA.setMap("Cell[]", mapNewCells);
//									
//									//mapNewRows.removeAt(a, false);//mapNewRows.length()-1, false);
//									mapNewRows.removeAt(b, true);//mapNewRows.length()-1, false);
//									//mapNewRows.appendMap("Row", mapRowA);
//									//mapNewRows.swapLastWith(a);
//									//mapNewRows.setMap("Cell[]", mapNewCells);
//								}// End match
//							}
//						}//next b
//						
//						mapNewRows.removeAt(mapNewRows.length()-1, true);
//						cnt=mapNewRows.length() - 1;
//						mapSummarizedRows.appendMap("Row", mapRowA);
//
//					}//next a
//					mapNewRows = mapSummarizedRows;
//					
//					int g = 3;
//				}
				
				for (int a=0;a<mapNewRows.length();a++) 
				{ 
					Map mapRow = mapNewRows.getMap(a); 
					mapRows.appendMap("Row", mapRow);
					 
				}//next a
				
				
				
				
			}
			
		//endregion 

	
		// create column width grips
			if (!bCreateSubReport)
			{ 
				Point3d pt = ptx;
				for (int i=0;i<dColumnWidths.length();i++) 
				{ 
					pt += vecX * dColumnWidths[i];
					
					String name = "Column_" + i;
					if (getGripIndexByName(name)<0)
					{ 
						Grip g;
						g.setPtLoc(pt);
						g.setVecX(vecX);
						g.setVecY(vecY);			
						g.addHideDirection(vecX);
						g.addHideDirection(vecY);			
						g.setColor(4);
						g.setShapeType(_kGSTDiamond);
						g.setName("Column_"+i);
						g.setToolTip(T("|Defines the width of the column|"));	
						g.setIsRelativeToEcs(true);
						_Grip.append(g);						
					}
				}//next i			
			}

			int bDrawSummary = ents.length() > 0 && nSummaryIndices.length() > 0;
			if (bDrawSummary)
				dTableHeight += 2 * textHeight;
			if (sAlignment==tATop)
				ptx += vecY * dTableHeight;


			
		// draw cells
			for (int a=0;a<mapRows.length();a++) 
			{ 
				Map mapRow= mapRows.getMap(a);
				double rowHeight = mapRow.getDouble("rowHeight");
				Map mapCells = mapRow.getMap("Cell[]");
				for (int i=0;i<mapCells.length();i++) 
				{ 					
					Map m = mapCells.getMap(i);
					Entity e = m.getEntity("ent");
					int alignment = m.getInt("alignmment"); 
					int columnIndex = m.getInt("columnIndex"); 
					String text = m.getString("text");
					double columnWidth = dColumnWidths[columnIndex];
					PlaneProfile pp;
					pp.createRectangle(LineSeg(ptx, ptx + vecX * columnWidth - vecY * rowHeight), vecX, vecY);
					//pp.vis(2);
					
					int textColor= nColor == -2 ? e.color() : nColor;
					int borderColor= nColor == -2 ? e.color() : nColor;
					int fillColor = 0;
					int nTransparencyFill= 0;
					
					
					if (bAddHighlight && columnIndex==0 && e.bIsValid())
					{ 
						int c = e.color();
						TslInst t = (TslInst)e;
						if (t.bIsValid() && (t.scriptName().find("StackPack", 0,false)>-1 || t.scriptName().find("StackEntity", 0,false)>-1 || t.scriptName().find("StackSpacer", 0,false)>-1))
						{
							c=t.color();
						}
					// use color of linked reference	
						else if (e.subMapX("DataLink").length()>0)
						{ 
							if (e.subMapX("DataLink").getEntity("StackPack").bIsValid())
								c=e.formatObject("@(DataLink.StackPack.ColorIndex:D)").atoi();
							else if (e.subMapX("DataLink").getEntity("StackEntity").bIsValid())
								c=e.formatObject("@(DataLink.StackEntity.ColorIndex:D)").atoi();						
						}
							
						if (c > 0)
						{
							fillColor = c;
							nTransparencyFill = 30;
							
							if (fillColor != 7 || fillColor != 255)textColor=7;
							else textColor=7;
						}
					}
					else if (bAddPattern && a>0 && a%2==0)
					{ 
						fillColor = lightblue;
						nTransparencyFill = 60;
					}
					
					//PlaneProfile drawCell(String text, PlaneProfile pp, Display display, Display dispBack, int color, int colorBack, int transparency, double textHeight, String dimStyle, int alignHorizontal)
					drawCell(text, pp, dp, dpBackGround, textColor, fillColor,borderColor, nTransparencyFill,  textHeight, dimStyle, alignment);
					// HSB-21702
					if(bHasSDV)
						if(text.find("@",-1,false)>-1)
						{ 
							reportMessage("\n"+scriptName()+" "+T("|Invalid data found in shopdraw, instance will be deleted|"));
							eraseInstance();
							return;
						}
					ptx += vecX*pp.dX();
				}//next i
				
				numRows++;
				ptx += vecX*vecX.dotProduct(ptLoc - ptx) - vecY * rowHeight; 
			}//next a
				
		// draw summary
			if (bDrawSummary)
			{
				rowHeight = 2 * textHeight;
				for (int a=0;a<sArgs.length();a++) 
				{ 
					int columnIndex = a;
					String arg = sArgs[a];
					int si = nSummaryIndices.find(a);
					
					int nRounding;				
					{ 
						int n = arg.find(":RL", 0, false);
						if (n>-1 && arg.length()>n+1)
						{
							String srl = arg.getAt(n + 3);
							nRounding = srl.atoi();					
						}
					}
	
					double columnWidth = dColumnWidths[columnIndex];
					PlaneProfile pp;
					pp.createRectangle(LineSeg(ptx, ptx + vecX * columnWidth - vecY * rowHeight), vecX, vecY);
					
					String text = " ";
					if (si>-1)
					{
						Map m;
						if (dSummaries[si])
							m.setDouble("ColumnSum", dSummaries[si]);
						else if (nSummaries[si])
							m.setInt("ColumnSum", nSummaries[si]);	
							
						arg = 	"@(ColumnSum:RL" + nRounding + ":D)";
						text = _ThisInst.formatObject(arg, m);
					}
					drawCell(text, pp, dp, dpBackGround, nColor, 0,nColor, 0,  textHeight, dimStyle, 1);
					ptx += vecX*pp.dX();
				}
				ptx += vecX*vecX.dotProduct(ptLoc - ptx) - vecY * rowHeight; 
				numRows++;
			}
			else if (!bHasSDV && ents.length()<1 && bDebug)
			{ 
				//assignToGroups(_ThisInst, 'T');
				Display dpx(0);
				dpx.trueColor(red, 20);
				dpx.dimStyle(dimStyle);
				dpx.textHeight(textHeight);
				dpx.draw(T("|No entities found in selection set of type| ") + rowType, _Pt0, vecX, vecY, 1, nDirY*2);
				//dp.color(nColor);
			}
			
		}//next j
		
	// set end grip, used to identity table dimensions during drag	
		{ 
			for (int i=0;i<dColumnWidths.length();i++) 
				dTableWidth+=dColumnWidths[i]; 
			int n = getGripIndexByName("End");	
			if (n>-1)
			{ 
				_Grip[n].setPtLoc(ptLoc + vecX * dTableWidth - vecYDir * dTableHeight);
			}			
		}

		
	// create individual tables per subreport	
		if (bCreateSubReport && numRows>1)
		{ 
		// create TSL
			TslInst tslNew;
			GenBeam gbsTsl[] = {};		Entity entsTsl[] = {};	Point3d ptsTsl[] = {ptLoc};
			int nProps[]={nColor};		double dProps[]={dTextHeight};	String sProps[]={sReport,sSectionName, sDimStyle, sStyle, sAlignment, sHeader };
			Map mapTsl;
			entsTsl = _Entity;
			mapTsl = _Map;			
			if (!bDebug)
				tslNew.dbCreate(scriptName() , vecX ,vecY,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);
			else
				reportNotice("\n	creating subreport if not in debug " + numRows + " " + sSectionName);
			ptLoc = ptx;	
			
		}
		
	}//next jj
	
	
	{ 
		int n = getGripIndexByName("End");
		PlaneProfile ppScheduleRange; ppScheduleRange.createRectangle(LineSeg(_Pt0, _Grip[n].ptLoc()), vecX, vecY);
		_Map.setPlaneProfile("Shape", ppScheduleRange);		//ppScheduleRange.vis(6);
	}
	
	
	
	
	if (bCreateSubReport)
	{ 
		eraseInstance();
		return;
	}
//endregion 



//region TRIGGER


//region Trigger AddEntities
	String sTriggerAddEntities = T("|Add Entities|");
	addRecalcTrigger(_kContextRoot, sTriggerAddEntities );
	if (_bOnRecalc && _kExecuteKey==sTriggerAddEntities)
	{	
	// prompt for entities
		PrEntity ssE(T("|Select entities|"), Entity());
		if (ssE.go())
			_Entity.append(ssE.set());

		setExecutionLoops(2);
		return;
	}//endregion	

	String sTriggerRemoveEntities = T("|Remove Entities|");
	addRecalcTrigger(_kContextRoot, sTriggerRemoveEntities );
	if (_bOnRecalc && _kExecuteKey==sTriggerRemoveEntities)
	{
	
	// prompt for entities
		Entity ents[0];
		PrEntity ssE(T("|Select entities|"), Entity());
		if (ssE.go())
			ents.append(ssE.set());

		for (int i = 0; i < ents.length(); i++)
		{
			int n = _Entity.find(ents[i]);
			if (n >- 1)
				_Entity.removeAt(n);
		}
		setExecutionLoops(2);
		return;
	}//endregion	


//region Trigger SelectReport
	String sTriggerSelectReport = T("|Select Report|");
	addRecalcTrigger(_kContextRoot, sTriggerSelectReport );
	if (_bOnRecalc && (_kExecuteKey==sTriggerSelectReport || _kExecuteKey==sDoubleClick))
	{

		Map mapDefs;
		{ 
			for (int i=0;i<sReports.length();i++) 
				getReportSections(sReports[i], mapDefs); 			
		}

			
		String reports[0], sections[0]; 
		String names[] = getDefNames(mapDefs, reports, sections);
		int nSelected = names.findNoCase(sReport ,- 1);

		Map mapIn,mapItems;
		mapIn.setString("Title", T("|Report Definitions|"));
		mapIn.setString("Prompt", T("|Select a new report definition.|"));
		mapIn.setInt("EnableMultipleSelection", false);
		if (nSelected>-1)mapIn.setInt("IsSelected", nSelected);
		
		for (int i = 0; i < names.length(); i++)
		{ 
			
			Map m;
			m.setString("Text", names[i]);
			//m.setString("ToolTip", sScriptNames[i]);
			//m.setInt("IsSelected", sScripts.find(sScriptNames[i])>-1?1:0);
			mapItems.appendMap("Item", m);	
		}				
		mapIn.setMap("Items[]", mapItems);
		
		Map mapOut = callDotNetFunction2(sDialogLibrary, sClass, listSelectorMethod, mapIn);// optionsMethod,listSelectorMethod				
		if (mapOut.length()>0)
		{ 
			nSelected = mapOut.getInt("SelectedIndex");
			
			if (nSelected>-1)
			{ 
				sReport.set(reports[nSelected]);
				sSubReport.set(sections[nSelected]);
			}
	
			Map mapReport = getReportMap(sReport).getMap("ReportDefinition");
			_Map.setMap("ReportDefinition", mapReport);			
		}

		_Grip.setLength(0);
		setExecutionLoops(2);
		return;
	}//endregion	

//region Trigger UpdateReportDefinition
	String sTriggerUpdateReportDefinition = T("|Update Report Definition|");
	if (!bIsStaticEntry)addRecalcTrigger(_kContextRoot, sTriggerUpdateReportDefinition );
	if (_bOnRecalc && _kExecuteKey==sTriggerUpdateReportDefinition)
	{
		Map mapReport = getReportMap(sReport).getMap("ReportDefinition");
		_Map.setMap("ReportDefinition", mapReport);
		setExecutionLoops(2);
		return;
	}//endregion	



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
        <int nm="BreakPoint" vl="2391" />
        <int nm="BreakPoint" vl="779" />
        <int nm="BreakPoint" vl="387" />
        <int nm="BreakPoint" vl="2343" />
        <int nm="BreakPoint" vl="575" />
        <int nm="BreakPoint" vl="731" />
        <int nm="BreakPoint" vl="683" />
        <int nm="BreakPoint" vl="213" />
        <int nm="BreakPoint" vl="2099" />
        <int nm="BreakPoint" vl="2186" />
        <int nm="BreakPoint" vl="2189" />
        <int nm="BreakPoint" vl="2113" />
        <int nm="BreakPoint" vl="2184" />
        <int nm="BreakPoint" vl="2171" />
        <int nm="BreakPoint" vl="2179" />
        <int nm="BreakPoint" vl="2110" />
        <int nm="BreakPoint" vl="1751" />
        <int nm="BreakPoint" vl="365" />
        <int nm="BreakPoint" vl="1759" />
        <int nm="BreakPoint" vl="2017" />
        <int nm="BreakPoint" vl="394" />
        <int nm="BreakPoint" vl="379" />
        <int nm="BreakPoint" vl="1755" />
        <int nm="BreakPoint" vl="390" />
        <int nm="BreakPoint" vl="1627" />
        <int nm="BreakPoint" vl="1647" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-22211 supporting summary type function" />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="6/17/2024 4:24:00 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-21702: Erase instance in shopdraw if invalid data; dont show table" />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="3/25/2024 10:09:30 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-21522 bugfix duplictaed quantity of element genbeam lists" />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="2/26/2024 3:57:19 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-21386 bugfix collecting hardware with query, collecting nested tools from genbeams " />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="9" />
      <str nm="DATE" vl="2/7/2024 3:35:03 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-21276 grade display fixed" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="8" />
      <str nm="DATE" vl="2/5/2024 2:51:22 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-20703 sub-nested entities further enhanced (stacking)" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="7" />
      <str nm="DATE" vl="11/24/2023 4:10:59 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-20703 bugfix crashing acad, nested entities enhanced, grip behaviour enhanced, new property to toggle header appearance" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="6" />
      <str nm="DATE" vl="11/23/2023 4:33:04 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-20701 quantity fixed" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="5" />
      <str nm="DATE" vl="11/22/2023 9:50:49 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-20449 hardware added, new property painter added" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="4" />
      <str nm="DATE" vl="11/17/2023 3:55:48 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-20550 bounding shape published" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="3" />
      <str nm="DATE" vl="11/14/2023 4:08:49 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-20449 tsl property support added" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="11/8/2023 4:40:44 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-20449 viewport support added" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="10/25/2023 11:51:25 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-20449 innitial version of hsbScheduleTable" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="10/24/2023 3:39:45 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End