#Version 8
#BeginDescription
This tsl displays the specified properties of an entity as tag or as text

#Versions
Version 4.5 11.09.2024 HSB-22633 supports hsbMake and hsbShare display, plain text supported
Version 4.4 18/06/2024 HSB-22250: Remove the change in 4.3; not needed
Version 4.3 14/06/2024 HSB-22250: modify for the format @(DATALINK.f_Package.InternalMapx.TOPPANEL)
Version 4.2 21.12.2023 HSB-21005 surfaceQualityStyles will swap to closest corresponding face when applied to shopdrawings in non front views
Version 4.1 02.11.2023 HSB-20902 version conflict resolved ( HSB-19490 / HSB-20543) supports XRefName if the defining entity is nested in a XRef. XRef-Path purged as prefix from result, i.e. ElementNumber
Version 4.0 27.11.2023 HSB-20739 leader points towards corresponding face when using SurfaceQualityBottomStyle or SurfaceQualityTopStyle . Color = -1 uses color of quality and can be mapped to specific color using Alias 'SQ'
Version 3.9 20.07.2023 HSB-19490 supports the virtual format 'Quantity' if the tsl has been numbered, the variable will resolve as '0' if it is not numbered
Version 3.8 01.06.2023 HSB-19085 supports the virtual format 'Quantity' if the genbeam has been numbered, the variable will resolve as '0' if it is not numbered. Dimstyles which are associated to non linear dimensions are not shown anymore
Version 3.7 23.05.2023 HSB-19014 assignment to shopdrawviewport in blockspace corrected
Version 3.6 15.05.2023 HSB-18972 nested selection accesible for block and external references, empty resolving does not show value if variable exists
Version 3.5 05.05.2023 HSB-18903 hidden xref property will not select nested items of block references. auto format added for blockrefs and massgroups,  if the tag is linked to a blockreference the tag will become a static text if the blockreference is exploded
Version 3.4 04.05.2023 HSB-18776 assignment to layer 0 (no group assignment) only active during creation or on property change
Version 3.3 04.05.2023 TRU-285 TrussEntity: TrussMark added as default format
Version 3.2 03.05.2023 HSB-18776 bugfix aligned orientations respect entity alignment
Version 3.1 03.05.2023 HSB-18776 cloning supports xref entities
Version 3.0 02.05.2023 HSB-18776 new properties to select xref content and and to control layer assignment, new placement when multiple entities are selected
Version 2.9 20.04.2023 HSB-18736 visible entity can be assigned during insert, multiple insert improved
Version 2.8 19.04.2023 HSB-18695 catching zero solids when dragging
Version 2.7 18.04.2023 HSB-18695 new context commands to clone tag and to assign visible reference / layer override
Version 2.6 17.04.2023 HSB-18681 outline drawn at correct page location on creation
Version 2.5 05.04.2023 HSB-18357 revision cloud display improved on short texts
Version 2.4 17.03.2023 HSB-18357 leader and revision cloud display improved
Version 2.3 15.02.2023 HSB-19972 boundings improved, new property transparency can create filled opaque background
Version 2.2 15.12.2022 HSB-17353 new revision cloud style
Version 2.1 15.12.2022 HSB-17353 MetalPartCollectionEntity: Performance imroved, new property for equality distinction, new formats to calculate and display equality based 'Quantity' and 'TotalWeight'
Version 2.0 12.12.2022 HSB-17297 Alignments and Scale Properties added
Version 1.9 24.06.2022 HSB-15792 new property leader linetype, supports auto reation in modelspace if defined in blockspace with a shopdraw viewport
Version 1.8 16.11.2021 HSB-13819  guidelline will be suppressed if location is inside of shape
Version 1.7 22.09.2021 HSB-13249 guidelline will be suppressed if linked entity is opening and location is inside of opening
Version 1.6 01.07.2021 HSB-12441 - new context command with additional properties to control redrawing of outline of the entity 
Version 1.5 30.06.2021 HSB-12441 enhanced display, full format variable support 































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 4
#MinorVersion 5
#KeyWords 
#BeginContents
//region Part #1

//region <History>
//#Versions
// 4.5 11.09.2024 HSB-22633 supports hsbMake and hsbShare display, plain text supported, Author Thorsten Huck
// 4.4 18/06/2024 HSB-22250 Remove the change in 4.3; not needed Marsel Nakuci
// 4.3 14/06/2024 HSB-22250 modify for the format @(DATALINK.f_Package.InternalMapx.TOPPANEL) Marsel Nakuci
// 4.2 21.12.2023 HSB-21005 surfaceQualityStyles will swap to closest corresponding face when applied to shopdrawings in non front views , Author Thorsten Huck
// 4.1 02.11.2023 HSB-20902 version conflict resolved ( HSB-19490 / HSB-20543) supports XRefName if the defining entity is nested in a XRef. XRef-Path purged as prefix from result, i.e. ElementNumber
// 4.0 27.11.2023 HSB-20739 leader points towards corresponding face when using SurfaceQualityBottomStyle or SurfaceQualityTopStyle . Color = -1 uses color of quality and can be mapped to specific color using Alias 'SQ' , Author Thorsten Huck
// 3.9 20.07.2023 HSB-19490 supports the virtual format 'Quantity' if the tsl has been numbered, the variable will resolve as '0' if it is not numbered. , Author Thorsten Huck
// 3.8 01.06.2023 HSB-19085 supports the virtual format 'Quantity' if the genbeam has been numbered, the variable will resolve as '0' if it is not numbered. Dimstyles which are associated to non linear dimensions are not shown anymore , Author Thorsten Huck
// 3.7 23.05.2023 HSB-19014 assignment to shopdrawviewport in blockspace corrected , Author Thorsten Huck
// 3.6 15.05.2023 HSB-18972 nested selection accesible for block and external references, empty resolving does not show value if variable exists , Author Thorsten Huck
// 3.5 05.05.2023 HSB-18903 hidden xref property will not select nested items of block references. auto format added for blockrefs and massgroups,  if the tag is linked to a blockreference the tag will become a static text if the blockreference is exploded
// 3.4 04.05.2023 HSB-18776 assignment to layer 0 (no group assignment) only active during creation or on property change , Author Thorsten Huck
// 3.3 04.05.2023 TRU-285 TrussEntity: TrussMark added as default format , Author Thorsten Huck
// 3.2 03.05.2023 HSB-18776 bugfix aligned orientations respect entity alignment , Author Thorsten Huck
// 3.1 03.05.2023 HSB-18776 cloning supports xref entities , Author Thorsten Huck
// 3.0 02.05.2023 HSB-18776 new properties to select xref content and and to control layer assignment, new placement when multiple entities are selected , Author Thorsten Huck
// 2.9 20.04.2023 HSB-18736 visible entity can be assigned during insert, multiple insert improved , Author Thorsten Huck
// 2.8 19.04.2023 HSB-18695 catching zero solids when dragging , Author Thorsten Huck
// 2.7 18.04.2023 HSB-18695 new context commands to clone tag and to assign visible reference / layer override , Author Thorsten Huck
// 2.6 17.04.2023 HSB-18681 outline drawn at correct page location on creation , Author Thorsten Huck
// 2.5 05.04.2023 HSB-18357 revision cloud display improved on short texts , Author Thorsten Huck
// 2.4 17.03.2023 HSB-18357 leader and revision cloud display improved , Author Thorsten Huck
// 2.3 15.02.2023 HSB-19972 boundings improved, new property transparency can create filled opaque background , Author Thorsten Huck
// 2.2 15.12.2022 HSB-17353 new revision cloud style , Author Thorsten Huck
// 2.1 15.12.2022 HSB-17353 MetalPartCollectionEntity: Performance imroved, new property for equality distinction, new formats to calculate and display equality based 'Quantity' and 'TotalWeight' , Author Thorsten Huck
// 2.0 12.12.2022 HSB-17297 Alignments and Scale Properties added , Author Thorsten Huck
// 1.9 24.06.2022 HSB-15792 new property leader linetype, supports auto creation in modelspace if defined in blockspace with a shopdraw viewport , Author Thorsten Huck
// 1.8 16.11.2021 HSB-13819  guidelline will be suppressed if location is inside of shape , Author Thorsten Huck
// 1.7 22.09.2021 HSB-13249 guidelline will be suppressed if linked entity is opening and location is inside of opening , Author Thorsten Huck
// 1.6 01.07.2021 HSB-12441 - new context command with additional properties to control redrawing of outline of the entity , Author Thorsten Huck
// 1.5 30.06.2021 HSB-12441 enhanced display, full format variable support , Author Thorsten Huck
/// <version value="1.4" date="29Sep2017" author="thorsten.huck@hsbcad.com"> empty format expresses posnum, format takes multiple arguments </version>
/// <version value="1.2" date="21jun2017" author="thorsten.huck@hsbcad.com"> checking and avoiding duplicates </version>
/// <version value="1.1" date="21jun2017" author="thorsten.huck@hsbcad.com"> posnum will be assigned if not present </version>
/// <version value="1.0" date="21jun2017" author="thorsten.huck@hsbcad.com"> initial </version>
/// <insert Lang=en>
/// Select entities, select properties or catalog entry and press OK
/// </insert>

// <summary Lang=en>
// This tsl displays the specified properties of an entity as tag. 
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "ScriptName")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|Select Tag|") (_TM "|Assign Visible Entity|"))) TSLCONTENT
//endregion


//region Constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;

	String sDefault =T("|_Default|");
	String kLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};

// distinguish if current background is light or dark	
	int bIsDark;{int n = getBackgroundTrueColor();bIsDark = ((rgbR(n) + rgbB(n) + rgbG(n)) / 3 < 127);}
	int white = bIsDark?rgb(255,255,255):rgb(0,0,0);
	int grey = bIsDark?rgb(199,200,202):rgb(99,100,102);

	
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

	String k;
	String kAllowedView = "vecAllowedView", tDisabled = T("<|Disabled|>"), kLocation = "RelativeLocation", kContinuous="Continuous",
	kBlockCreationMode = "BlockCreationMode", 
	tHorizontal = T("|Horizontal|"), tVertical=T("|Vertical|"),tAlignedX = T("|X-Aligned|"), tAlignedY = T("|Y-Aligned|"),
	tDefaultEntry = T("<|Default|>"), tNoGroupAssignment =T("|No group assigment|"),
	kQuantity = "Quantity";
//end Constants//endregion

//region Functions
	

	//region Function replaceString
	// returns
	// t: the tslInstance to 
	void replaceString(String& text, String sFind, String sReplace)
	{ 
		int x = text.find(sFind,0,false);
		if (x>-1)
		{ 
			String left = text.left(x);
			String right = text.right(text.length()-sFind.length()-x);
			text = left + sReplace + right;
			
		}
		
		return;
	}//End replaceString //endregion	
	
	
//endregion 

//region JIG
	int nc = -1;
	Display dpJig(-1),dpWhite(-1), dp(nc);
	dpWhite.showInDxa(true);
	dp.showInDxa(true);

// Jig Insert
	String kJigInsert = "JigInsert";
	if (_bOnJig && _kExecuteKey==kJigInsert) 
	{
	    Point3d ptJig = _Map.getPoint3d("_PtJig"); // running point		
		
		int x = - 1;
	    PlaneProfile pp = _Map.getPlaneProfile("pp");
	    PLine pl = _Map.getPLine("pl");
	    
	    PlaneProfile pps[0];
	    PLine plines[0];

		Vector3d vecXRead=_Map.getVector3d("vecXRead");
		Vector3d vecYRead=_Map.getVector3d("vecYRead");
		String dimStyle=_Map.getString("dimStyle");
		double textHeight=_Map.getDouble("textHeight");
		String text=_Map.getString("text");
		int flagX=_Map.getInt("flagX");
		int flagY=_Map.getInt("flagY");

	    CoordSys cs (ptJig, _XU, _YU, _ZU);
	    if (pp.area()>pow(dEps,2))
	    {
	    	cs = pp.coordSys();
	    	pps.append(pp);
	    	x = 0;
	    }
	    else if (pl.length()>dEps)
	    {
	    	cs = pl.coordSys();
	    	plines.append(pl);
	    	x = 1;
	    }

	    ptJig.setZ(cs.ptOrg().Z());
    
	    PLine plGuide;
	    plGuide.addVertex(ptJig); 
	    PLine plGuide2 = plGuide;
	    
	    if (x==0)
	    	plGuide.addVertex(pp.closestPointTo(ptJig)); 
	    else if (x==1)
	    	plGuide.addVertex(pl.closestPointTo(ptJig));     
	   
		if (_Map.hasPlaneProfile("ppv"))
		{
			PlaneProfile ppv = _Map.getPlaneProfile("ppv");
			pps.append(ppv);
			plGuide2.addVertex(ppv.closestPointTo(ptJig)); 
		}
		else if (_Map.hasPLine("plv"))
		{
			PLine plv = _Map.getPLine("plv");
			plines.append(plv);	
			plGuide2.addVertex(plv.closestPointTo(ptJig)); 
		}
	   

	    dpJig.trueColor(darkyellow);
	    
	    
	    dpJig.dimStyle(dimStyle);
	    dpJig.textHeight(textHeight);

		dpJig.draw(plGuide);

		if (plGuide2.length()>0)
	    {
	    	dpJig.trueColor(lightblue);
	    	dpJig.draw(plGuide2);
	    }

	    for (int i=0;i<pps.length();i++)
	    { 
	    	dpJig.trueColor(i==0?darkyellow:lightblue, 80);
	    	dpJig.draw(pps[i], _kDrawFilled);
	    }
	    for (int i=0;i<plines.length();i++)
	    { 
	    	dpJig.trueColor(i==0?darkyellow:lightblue);
	    	dpJig.draw(plines[i]);
	    }	    

		dpJig.trueColor(darkyellow,0);
	    dpJig.draw(text, ptJig+_ZU*U(50), vecXRead, vecYRead, flagX, flagY);
	    
	    return;
	}
//endregion 
	
// Viewport
	String kJigViewport = "JigViewport";
	if (_bOnJig && _kExecuteKey==kJigViewport) 
	{
	    Point3d ptJig = _Map.getPoint3d("_PtJig"); // running point		
		
	    PlaneProfile pps[0];
	    for (int i=0;i<_Map.length();i++) 
	    	if (_Map.hasPlaneProfile(i))
	    		pps.append(_Map.getPlaneProfile(i));
		if (pps.length()>0)
			ptJig.setZ(pps[0].coordSys().ptOrg().Z());

	    
	    Display dp(-1);
	    dp.trueColor(lightblue, 50);

	    double dMin = U(10e6);
	    int n;
	    for (int i=0;i<pps.length();i++) 
	    { 
	    	double d = (pps[i].closestPointTo(ptJig)-ptJig).length();
	    	if (d<dMin)
	    	{ 
	    		dMin = d;
	    		n = i;
	    	}	    	 
	    }//next i
	    for (int i=0;i<pps.length();i++)
	    { 
	    	dp.trueColor(n==i?darkyellow:lightblue, n==i?0:50);
	    	dp.draw(pps[i], _kDrawFilled);
	    }  
	    return;
	}	
	
//endregion 

//region DialogMode
	int nDialogMode = _Map.getInt("DialogMode");
	if (nDialogMode>0)
	{ 
		if (nDialogMode == 1)
		{
			setOPMKey("SetDisplay");
			
			
			String sZoneName = T("|Zone|");
			
			Map mapZones = _Map.getMap("Zone[]");
			int nZones[0];
			for (int i=0;i<mapZones.length();i++) 
			{ 
				int zone =mapZones.getInt(i);
				nZones.append(zone);
				 
			}//next i
			int nReadOnly;
			if (nZones.length()<1)
			{
				nZones.append(0);
				nReadOnly = _kHidden;
			}
			
			
			PropInt nZone(nIntIndex++, nZones, sZoneName);
			nZone.setDescription(T("|Defines the Zone|"));
			nZone.setCategory(category);
			nZone.setReadOnly(nReadOnly);
			
			String sDrawOutlineName = T("|Draw Outline|");
			PropString sDrawOutline(nStringIndex++, sNoYes, sDrawOutlineName);
			sDrawOutline.setDescription(T("|Defines if the outline will be drawn|"));
			sDrawOutline.setCategory(category);
			
			category = T("|Display|");
			String sColorName = T("|Color|");
			PropInt nColor(nIntIndex++, 0, sColorName);
			nColor.setDescription(T("|Defines the Color|"));
			nColor.setCategory(category);
			
			String sTransparencyName = T("|Transparency|");
			PropInt nTransparency(nIntIndex++, 0, sTransparencyName);
			nTransparency.setDescription(T("|Defines the Transparency|"));
			nTransparency.setCategory(category);
			
			String sFillColorName = T("|Fill Color|");
			PropInt nFillColor(nIntIndex++, 0, sColorName);
			nFillColor.setDescription(T("|Defines the fill color if transparency is in the range 0 < value < 100|"));
			nFillColor.setCategory(category);
		}

		return;		
	}
//End DialogMode//endregion

//region Grouping
	String sGroupings[] = { tDefaultEntry, tNoGroupAssignment};
	
	// custom grouping HSB-18776
	{ 
		String parentGroup = "07 BEMASSUNG & BESCHRIFTUNG".makeUpper();//
	
		Group groups[] = Group().allExistingGroups();
		for (int i=0;i<groups.length();i++) 
		{ 
			String s1 = groups[i].namePart(0); 
			String s2 = groups[i].namePart(1);
			String s3 = s1+"\\"+s2;
			s1.makeUpper();
			if (s1==parentGroup && s2.length()>0)
				sGroupings.append(s3);		
		}//next i
	}	
	
	
//endregion 

//region Properties #1
	String sFormatName=T("|Format|");	
	PropString sFormat(0, "", sFormatName);	
	sFormat.setDescription(T("|Defines format expression to be displayed|"));
	sFormat.setCategory(category);

	String sXRefModeName=T("|XRef/Block Selection Mode|");
	String tXrefNested = T("|Entities inside Reference|"), tXref =T("|XRef/Block|") ;
	String sXRefModes[] = {tXrefNested ,tXref };
	PropString sXRefMode(8, sXRefModes, sXRefModeName);	
	sXRefMode.setDescription(T("|Defines if entities inside of an external or block reference will be tagged or if the defining entity represents the item to be tagged.|"));
	sXRefMode.setCategory(category);
	sXRefMode.setReadOnly(bDebug?false:_kHidden);
	
	String tRefShowSet=T("|Show Set|"), tRefDefineSet = T("|Defining Entity|");
	String sReferences[] = { tRefShowSet, tRefDefineSet};
	String sReferenceName=T("|Reference Multipage|");	
	PropString sReference(6, sReferences, sReferenceName);	
	sReference.setDescription(T("|Defines the type of reference.|") + T("|When attached to shopdrawing viewports or a multipage one can select the reference to be the defining entity or to the show set.|"));
	sReference.setCategory(category);

	String sGroupAssignmentName=T("|Group Assignment|");	
	PropString sGroupAssignment(9, sGroupings, sGroupAssignmentName);	
	sGroupAssignment.setDescription(T("|Defines to layer to assign the instance|, ") + tDefaultEntry + T(" = |byEntity|"));
	sGroupAssignment.setCategory(category);


	String sEqualityFormatName=T("|Equality Format|");	
	PropString sEqualityFormat(7, "", sEqualityFormatName);	
	sEqualityFormat.setDescription(T("|Defines the condition to determine equality of properties to count the item|"));
	sEqualityFormat.setCategory(category);
	sEqualityFormat.setReadOnly(bDebug?false:_kHidden); // only available for certain types

// Alignment
category = T("|Alignment|");
	String sDirections[] = { tHorizontal, tVertical, tAlignedX, tAlignedY};
	String sDirectionName=T("|Direction|");	
	PropString sDirection(2, sDirections, sDirectionName);	
	sDirection.setDescription(T("|Defines the direction of the tag|"));
	sDirection.setCategory(category);
	
	String tTopLeft= T("|Top-Left|"), tTopCenter = T("|Top-Center|"), tTopRight = T("|Top-Right|"),
		tMidLeft = T("|Mid-Left|"), tMidCenter = T("|Mid-Center|"), tMidRight = T("|Mid-Right|"),
		tBottomLeft = T("|Bottom-Left|"), tBottomCenter = T("|Bottom-Center|"), tBottomRight = T("|Bottom-Right|");
	String sAlignments[] ={ tTopLeft, tTopCenter, tTopRight, tMidLeft, tMidCenter, tMidRight, tBottomLeft, tBottomCenter, tBottomRight};
	String sAlignmentName=T("|Alignment|");	
	PropString sAlignment(5, sAlignments, sAlignmentName);	
	sAlignment.setDescription(T("|Defines the Alignment|"));
	sAlignment.setCategory(category);

// Display
category=T("|Display|");

	String sStyles[] = { T("|Text|"), T("|Box|"), T("|Revision Cloud|")};
	String sStyleName=T("|Style|");	
	PropString sStyle(3, sStyles, sStyleName,1);	
	sStyle.setDescription(T("|Defines the Style|"));
	sStyle.setCategory(category);
	int nStyle = sStyles.find(sStyle);
	if (nStyle < 0)nStyle = 0;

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
	}	
//endregion 
	String sDimStyleName=T("|Dimstyle|");	
	PropString sDimStyle(1, sDimStyles, sDimStyleName);
	sDimStyle.setCategory(category);
	String dimStyle = sSourceDimStyles[sDimStyles.find(sDimStyle,0)];
	if (_DimStyles.findNoCase(dimStyle ,- 1) < 0)dimStyle = _DimStyles.first();
	

	String sTextHeightName=T("|Text Height|");	
	PropDouble dTextHeight(nDoubleIndex++, U(0), sTextHeightName,_kLength);	
	dTextHeight.setDescription(T("|Defines the Text Height|") + " " + T("|(0 = by dimstyle)|"));
	dTextHeight.setCategory(category);

	String sColorName=T("|Color|");	
	PropInt nColor(nIntIndex++, 0, sColorName);	
	nColor.setDescription(T("|Defines the Color|")+ " " + T("|(0 = by Instance, -1 = by Entity)|") +
		TN("|The color can also be defined by the quality of a surface quality style of a panel. In order to map certain colors set the color to - 1 and create an alias definition named 'SQ' mapping each quality with a color.|"));
	nColor.setCategory(category);	

	String sTransparencyName = T("|Transparency|");
	PropInt nTransparency(nIntIndex++, 0, sTransparencyName);
	nTransparency.setDescription(T("|Defines the Transparency of the background|") + 
		T("|A value between 1 and 99 will fill the background of the tag with the given transparency in white|") +
		T("|A value between -1 and -99 will fill the background of the tag with the given transparency with the selected text color|"));
	nTransparency.setCategory(category);


	String sLineTypes[0]; sLineTypes=_LineTypes.sorted();
	sLineTypes.insertAt(0, tDisabled);
	String sLeaderLineTypeName=T("|Leader Linetype|");	
	PropString sLeaderLineType(4, sLineTypes, sLeaderLineTypeName, sLineTypes.length()>1?1:0);	
	sLeaderLineType.setDescription(T("|Defines the linetype of the leader or not to show any leader.|"));
	sLeaderLineType.setCategory(category);		
	if (sLineTypes.find(sLeaderLineType,-1)<0) // auto correct upper/lower case
	{
		int n = sLineTypes.findNoCase(sLeaderLineType ,- 1);
		if (n>-1)
			sLeaderLineType.set(sLineTypes[n]);		
		else
			sLeaderLineType.set(tDisabled);
	}	
//End Properties//endregion 

//region bOnInsert #1
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
	
	//region Dialog
	// get current space and property ints
		int bInLayoutTab = Viewport().inLayoutTab();
		int bInPaperSpace = Viewport().inPaperSpace();
		int bInBlockSpace, bHasSDV;
		int mode;

	// find out if we are block space and have some shopdraw viewports
		Entity entsSDV[0], entPages[0];
		if (!bInLayoutTab)
		{
			entsSDV= Group().collectEntities(true, ShopDrawView(), _kMySpace);
			entPages= Group().collectEntities(true, MultiPage(), _kMySpace);
		// shopdraw viewports found and no genbeams or multipages are found
			if (entsSDV.length()>0)
			{ 
				bHasSDV = true;
				Entity ents[]= Group().collectEntities(true, GenBeam(), _kMySpace);
				ents.append(entPages);
				if (ents.length()<1)
				{ 
					bInBlockSpace = true;
					sXRefMode.set(tXref); //cannot be an xref	
				}
			}
		}
		
	// don't show reference if not of shopdraw type	
		if (entsSDV.length()<1 && entPages.length()<1 )
		{
			sReference.set(tRefDefineSet);
			sReference.setReadOnly(bDebug?false:_kHidden);
		}
		
	// show xref property	
		Entity entBrefs[]= Group().collectEntities(true, BlockRef(), _kMySpace);
		AcadDatabase dbs[] = _kCurrentDatabase.xrefDatabases();
		if (!bInBlockSpace && (dbs.length()>0 || entBrefs.length()>0))
			sXRefMode.setReadOnly(false);
	
	// silent/dialog
		if (_kExecuteKey.length()>0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());	
			if (sEntries.findNoCase(_kExecuteKey,-1)>-1)
				setPropValuesFromCatalog(_kExecuteKey);
			else
				setPropValuesFromCatalog(kLastInserted);					
		}	
	// standard dialog	
		else	
			showDialog();	
			
	// the xRefMode could have been set to 'allow nested' from a previous call, but the property could be hidden if no xrefs are found	
	// HSB-18903
		if (dbs.length()<1 && entBrefs.length()<1)
			sXRefMode.set(tXref);	
			
	//endregion 		
		
	//region Prompt for entities
		int bAllowNested = sXRefMode == tXrefNested;
		Entity ents[0];
		PrEntity ssE;
		if (bInBlockSpace)
		{ 
			ssE = PrEntity(T("|Select shopdraw viewports|"), ShopDrawView());
			mode = 5;
		}
		else if (bHasSDV)
		{ 
			ssE = PrEntity(T("|Select references (multipages or model entities|"), ShopDrawView());
			ssE.addAllowedClass(Entity());
			mode = 5;
			
		}		
		else
		{
			ssE = PrEntity(T("|Select entities|"), Entity());	
			ssE.allowNested(bAllowNested);
		}

		if (ssE.go())
			ents.append(ssE.set());


	// Shopdraw Viewports selected, remove any entity not being a ShopDrawView 
		for (int i=0;i<ents.length();i++) 
		{ 
			if (ents[i].bIsKindOf(ShopDrawView()))
			{ 
				for (int j=ents.length()-1; j>=0 ; j--) 
					if (!ents[j].bIsKindOf(ShopDrawView()))
						ents.removeAt(j);
				mode = 5;
				break;
			}	 
		}//next i
		
	// Remove entities of hsbEntityTag
		if (mode!=5)
		{ 
			for (int i=ents.length()-1; i>=0 ; i--) 
			{ 
				int bErase;
				TslInst t=(TslInst)ents[i]; 
				BlockRef bref=(BlockRef)ents[i]; 
				if (t.bIsValid() && t.scriptName()==scriptName())
					bErase = true;
				else if (!bref.bIsValid())
				{ 
					Quader q = ents[i].bodyExtents();		
					if (ents[i].getPLine().length()<dEps && (q.pointAt(1,1,1)-q.pointAt(-1,-1,-1)).bIsZeroLength())
						bErase = true;			
				}
					
				if(bErase)
				{
					ents.removeAt(i);
				}	
			}//next i			
		}

		_Entity = ents;
		
	//endregion 
		
		
		if (!_ZU.isParallelTo(vecZView))
		{ 
			reportNotice("\n*** " + scriptName() + " ***" + 
			TN("|The current view direction is parallel to the current Z-Axis of the UCS.|") + 
			TN("|The instance will only be visible in the view direction of the Z-Axis of the UCS at time of insertion.|"));
		}
		
		//reportNotice("\nOnInsert #1 has entities "+ _Entity.length() + " in mode " + mode);//XX
	}
	
//endregion 

//region Get Entity
	

//region Get show and define set
	int mode = _Map.getInt("mode");
	if (_bOnDbCreated)setExecutionLoops(2);
	int bIsBlockCreationMode = _Map.getInt(kBlockCreationMode);
	if (_Entity.length()<1 && bIsBlockCreationMode) 
	{ 
		if (bDebug)		reportNotice("\nbIsBlockCreationMode no entity yet");
		return;
	}
	else if (_Entity.length()>0 && _Map.hasInt(kBlockCreationMode)) 
	{
		if (bDebug)reportNotice("\nbIsBlockCreationMode entity found " + _ThisInst.handle() + " " + _Entity[0].handle());
		
//		_Map.removeAt(kBlockCreationMode, true);
		
	// the revision cloud will not be drawn at location
//		pushCommandOnCommandStack("_HSB_Recalc");
//	 	pushCommandOnCommandStack("(handent \""+_ThisInst.handle()+"\")");
//		pushCommandOnCommandStack("(Command \"\")");	
		
	}

	String sBlockName;
	int bIsBlock;
	Entity defineSet[0],showSet[0],entDefine;
	if (_Entity.length()>0)
	{
		entDefine= _Entity[0];
		
		if (_Map.getInt("isPageDependant") && !entDefine.bIsKindOf(MultiPage())) // autopurge if multipage has been deleted
		{ 
			//reportNotice("\nauto purge isPageDependant " );//XX
			eraseInstance();
			return;
		}
		
	}
	else if (_BlockNames.findNoCase(_Map.getString("BlockName"))>-1)
	{ 
		sBlockName =_Map.getString("BlockName") ;// has a valid block name instead
		bIsBlock = true;
		sFormat.set(_Map.hasString("Text")?_Map.getString("Text"):sBlockName);
	}
	else if (!_bOnInsert)
	{
		eraseInstance();
		return;
	}			
//END showset //endregion 

//region CoordSys and alignment
	CoordSys ms2ps, ps2ms,cs;
	double scale = 1;		
	Point3d ptRef = _Pt0;

	Map mapAdditional;


	Vector3d vecX = _XU;
	Vector3d vecY = _YU;
	Vector3d vecZ = _ZU;	
	Vector3d vecXRead = vecX;
	Vector3d vecYRead = vecY;
	Vector3d vecRead = - vecX + 3 * vecY;	vecRead.normalize();

	Body bd;
	Quader qdr;	
	int flagX, flagY;
	int nAlignment = sAlignments.findNoCase(sAlignment);

	// vertical
	if (nAlignment >= 0 && nAlignment < 3)flagY = -1;
	else if (nAlignment >= 3 && nAlignment < 6)flagY = 0;
	else if (nAlignment >= 5 && nAlignment < 9)flagY = 1;
	
	//horizontal
	if (nAlignment ==0 || nAlignment==3 || nAlignment==6)flagX = 1;
	else if (nAlignment ==1 || nAlignment==4 || nAlignment==7)flagX = 0;
	else if (nAlignment ==2 || nAlignment==5 || nAlignment==8)flagX = -1;		
	
	// vertical Direction
	if (sDirection == tVertical)// vertical
	{ 
		vecXRead = vecY;
		vecYRead = -vecX;
	}		
//endregion 	

//region Display	
	nc = nColor >- 1 || bIsBlock ? nColor : entDefine.color(); // color may be overwritten by facecolor
	dpWhite.trueColor(rgb(255, 255, 254));
	dp.showInDxa(true);	
	
	if (!bDebug)
	{ 
		dp.addViewDirection(_ZU);
		dp.addViewDirection(-_ZU);
	
		dpWhite.addViewDirection(_ZU);
		dpWhite.addViewDirection(-_ZU);		
	}

	dp.trueColor(grey);
	dp.dimStyle(dimStyle);
	double textHeight = dTextHeight;
	if (textHeight<=0)
		textHeight = dp.textHeightForStyle("O", sDimStyle);
	else
		dp.textHeight(textHeight);		
//endregion 

//region Shopdraw Related

//region MultiPage
	MultiPage page = (MultiPage)entDefine;
	PlaneProfile ppViewports[0];
	int nIndexView = -1;
	
	MultiPageView mpvs[0], mpv;
	Vector3d vecAllowedView = _Map.getVector3d(kAllowedView);
	int bHasPage;
	
	if (page.bIsValid())
	{
	// keep relative löocation to multipage 
		Point3d ptOrg = page.coordSys().ptOrg();
		if (_Map.hasVector3d("vecOrg") && _kNameLastChangedProp!="_Pt0")// && !_bOnDbCreated)
		{
			_Pt0 = ptOrg + _Map.getVector3d("vecOrg");	
			_Pt0.setZ(0);
			ptRef = _Pt0; // HSB-18681 
		}

	// get show and define set	
		defineSet= page.defineSet();	
		showSet= page.showSet();	
		if (defineSet.length()<1)
		{
			reportMessage("\n"+ scriptName() + T("|no define set found|"));
			eraseInstance();
			return;
		}
		
	// make it dependent from the multipage	
		setDependencyOnEntity(page);
		_Map.setInt("isPageDependant", true); // add a flag to autoerase the instance if page is purged
//	// add dependency to referenced entity	
//		{ 
//			Entity e = defineSet.first();
//			_Entity.append(e);
//			setDependencyOnEntity(e);
//		}

		if (showSet.length()>0 && sReference==tRefShowSet)
			entDefine = showSet.first();	
		else
			entDefine = defineSet.first();
	
	// Get views
		mpvs = page.views();
		if (mpvs.length()<1)
		{ 
			reportMessage("\n"+ scriptName() + T("|Invalid multipage with no views| ")+T("|Tool will be deleted.|"));
			eraseInstance();
			return;
		}
		bHasPage = true;
		
	//region OnInsert of multipage mode
		if (_bOnInsert)
		{ 
		//region Collect all viewport profiles and the associated multipage view
			Map mapArgs;
			PlaneProfile ppVPs[0];
			MultiPageView mpvs[] = page.views();
			for (int j=0;j<mpvs.length();j++) 
			{ 
				MultiPageView& mpv = mpvs[j];				
//				ms2ps = mpv.modelToView();
//				ps2ms = ms2ps;
//				ps2ms.invert();						

				PlaneProfile pp(cs);
				pp.joinRing(mpv.plShape(), _kAdd);
				
				ppVPs.append(pp);
				mapArgs.appendPlaneProfile("pp", pp);


			}//next j			
		//endregion	
		
		//region Select a viewport of the multipage
			if (ppVPs.length() >1)
			{
				Point3d pt;
				
				PrPoint ssP(T("|Select viewport|")); //second argument will set _PtBase in map
				ssP.setSnapMode(TRUE, 0); // turn off all snaps
				int nGoJig = - 1;
				while (nGoJig != _kOk && nGoJig != _kNone)
				{
					nGoJig = ssP.goJig(kJigViewport, mapArgs);
					if (nGoJig == _kOk)
					{
						pt = ssP.value(); //retrieve the selected point
						pt.setZ(0);
						
						// get the inde of the closest viewport
						double dMin = U(10e6);
						
						for (int i = 0; i < ppVPs.length(); i++)
						{
							double d = (ppVPs[i].closestPointTo(pt) - pt).length();
							if (d < dMin)
							{
								dMin = d;

								MultiPageView view = mpvs[i];
								ms2ps = view.modelToView();
								ps2ms = ms2ps;
								ps2ms.invert();
							}
						}//next i
					}
					else if (nGoJig == _kCancel)
					{
						eraseInstance(); //do not insert this instance
						return;
					}
				}
				ssP.setSnapMode(false,0); // turn off all snaps
			}
		//endregion 		
		
		// store model view	
			vecAllowedView = _ZW;
			vecAllowedView.transformBy(ps2ms);
			vecAllowedView.normalize();
			_Map.setVector3d(kAllowedView, vecAllowedView);	
			//_Pt0 += _ZW * _ZW.dotProduct(ptOrg - _Pt0);		
		
		
		
		}
	//endregion 	

		
		
	// Collect bounds of viewports and distinguish selected if has been set
		for (int i=0;i<mpvs.length();i++) 
		{ 
			mpv = mpvs[i];
			PlaneProfile pp(cs);
			pp.joinRing(mpv.plShape(), _kAdd);	pp.extentInDir(_XW).vis(i);
			ppViewports.append(pp);
			
			ms2ps = mpv.modelToView();
			ps2ms = ms2ps;	
			ps2ms.invert();

			if (!vecAllowedView.bIsZeroLength() && ps2ms.vecZ().isParallelTo(vecAllowedView))
			{	
				nIndexView = i;	
				//reportMessage(("\nView ") + nIndexView + " detected " + vecAllowedView);				
				break;
			}
		}		

	// Select closest if nothing selected	
		if (nIndexView<0)
		{ 
			double dist = U(10e5);
			for (int i=0;i<ppViewports.length();i++) 
			{ 
				ppViewports[i].extentInDir(_XW).vis(i);
				double d = Vector3d(ppViewports[i].extentInDir(_XW).ptMid() - _Pt0).length();
				if (d<dist)
				{ 
					nIndexView = i;
					dist = d;
				}				 
			}//next i
		}
		if (nIndexView <0)
		{
			reportMessage("\n"+ scriptName() + T("|Unexpected error| ")+T("|Tool will be deleted.|"));
			eraseInstance();
			return;
		}
		ms2ps = mpvs[nIndexView].modelToView();
		ps2ms =ms2ps;
		ps2ms.invert();
		
		Vector3d vecA(1, 0, 0);
		Vector3d vecB=vecA;
		vecB.transformBy(ms2ps);
		double scale = vecA.length() / vecB.length();
		if (_Map.hasDouble("PlotScale"))
			scale*=_Map.getDouble("PlotScale");
			
		
		mapAdditional.setDouble("ScaleFactor", scale);

	
	// populate additional properties to formatting	
		Map mapData = page.subMapX("AssemblyData");
		for (int i=0;i<mapData.length();i++) 
		{ 
			if (mapData.hasInt(i))
				mapAdditional.setInt(mapData.keyAt(i),mapData.getInt(i)); 
			else if (mapData.hasDouble(i))
				mapAdditional.setDouble(mapData.keyAt(i),mapData.getDouble(i)); 
			else if (mapData.hasString(i))
				mapAdditional.setString(mapData.keyAt(i),mapData.getString(i)); 
		}//next i
		
		if (!_bOnInsert)
			_Map.setVector3d("vecOrg", _Pt0 - ptOrg);
		
	}

		
//endregion 	
		
//region ShopDrawView
	ShopDrawView sdv= (ShopDrawView)entDefine; 
	int bHasSDV = sdv.bIsValid();	
	PlaneProfile ppSDV(cs);
	if (bHasSDV)
	{
		PLine pl;
		pl.createConvexHull(Plane(_PtW, _ZW), sdv.gripPoints());
		PlaneProfile pp(pl);
		pp.createRectangle(pp.extentInDir(_XW), _XW, _YW);
		ppSDV.unionWith(pp);
	}
	ShopDrawView sdvs[0];
	if (mode==5 || bHasSDV)//|| sdv.bIsValid(
	{ 
		//if(bDebug)reportNotice("\nentering mode 5 " );//XX
		sEqualityFormat.setReadOnly(false);

		for (int i=0;i<_Entity.length();i++) 
		{ 
			ShopDrawView _sdv= (ShopDrawView)_Entity[i]; 
			if (_sdv.bIsValid() && sdvs.find(_sdv)<0)
				sdvs.append(_sdv);			 
		}//next i	

		if (sdvs.length()<1)
		{ 
			reportMessage(TN("|No view detected|"));
			eraseInstance();
			return;
		}
		
		double dPlotScale = _Map.getDouble("PlotScale");
		if (dPlotScale <= 0)dPlotScale = 25.0;

	//region On Generate ShopDrawing
		if(_bOnGenerateShopDrawing)
		{ 
			
		// Get multipage from _Map
			Entity entCollector = _Map.getEntity(_kOnGenerateShopDrawing +"\\entCollector");
			Map mapTslCreatedFlags = entCollector.subMapX("mpTslCreatedFlags");
			String uid = _Map.getString("UID"); // get the UID from map as instance does not exist onGenerateShopDrawing
			int bIsCreated = mapTslCreatedFlags.hasInt(uid);		
			
			ViewData viewDatas[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets, 0);
			int nIndFound = ViewData().findDataForViewport(viewDatas, sdv);//find the viewData for my view
			if (!bIsCreated && entCollector.bIsValid() && nIndFound>-1)
			{ 						
				ViewData viewData = viewDatas[nIndFound];
			
			// Transformations
				CoordSys ms2ps = viewData.coordSys();
				CoordSys ps2ms = ms2ps;
				ps2ms.invert();
				
				Vector3d vecAllowedView = _ZW;
				vecAllowedView.transformBy(ps2ms);
				vecAllowedView.normalize();
				
				Vector3d vecDir = _Map.getVector3d("vecDir");
				if (vecDir.bIsZeroLength())vecDir = _XW;


			// create TSL
				TslInst tslNew;
				GenBeam gbsTsl[] = {};		Entity entsTsl[] = {entCollector};			Point3d ptsTsl[] = {_Pt0};
				int nProps[]={nColor,nTransparency};
				double dProps[]={dTextHeight};
				String sProps[]={sFormat,sDimStyle,sDirection,sStyle,sLeaderLineType,sAlignment,sReference, sEqualityFormat,sXRefMode,sGroupAssignment};
				Map mapTsl;	

				if (sFormat.find("ScaleFactor",0, false)>-1)
					mapTsl.setDouble("PlotScale", dPlotScale);						
				mapTsl.setInt(kBlockCreationMode, true);
				mapTsl.setVector3d("vecOrg", _Pt0 - _PtW); // relocate to multipage
				tslNew.dbCreate(scriptName() , _XW ,_YW,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);	
				if (tslNew.bIsValid())
				{
					//tslNew.setPropValuesFromMap(_Map.getMap("properties"));
					tslNew.transformBy(Vector3d(0, 0, 0));
					
				// flag entCollector such that on regenaration no additional instances will be created	
					if (!bIsCreated)
					{
						bIsCreated=true;
						mapTslCreatedFlags.setInt(uid, true);
						entCollector.setSubMapX("mpTslCreatedFlags",mapTslCreatedFlags);
					}
				}		
			}
			return;			
		}
				
	//endregion 

	//region Draw Setup of Blockspace
		else
		{ 
			
			
		//region Append most default variables as we don't know the entity type
			String vars[] = _ThisInst.formatObjectVariables("GenBeam");
			for (int j=0;j<3;j++) 
			{ 
				String _vars[] = _ThisInst.formatObjectVariables(j==0?"Sheet":(j==1?"Panel":"MetalPartCollectionEntity")); 
				for (int i=0;i<_vars.length();i++) 
					if (vars.findNoCase(_vars[i],-1)<0)
						vars.append(_vars[i]); 
		 
			}//next j
			String sDoubleVars[] = { "Width", "Height", "Length", "SolidWidth", "SolidHeight", "SolidLength", "SizeX", "SizeY", "SizeZ", "GroupFloorHeight", "GroupHeight"};
			String sIntVars[] = { "ColorIndex", "Posnum"};
			
			Map mapAdd;
			for (int i=0;i<vars.length();i++) 
			{ 
				String key = vars[i];
				if (sDoubleVars.findNoCase(key,-1)>-1)
					mapAdd.appendDouble(key,U(500)+ i*U(1), _kLength); 
				else if (sIntVars.findNoCase(key,-1)>-1)
					mapAdd.appendDouble(key,i+1);
				else
					mapAdd.appendString(vars[i],vars[i]); 
				 
			}//next i
			
			mapAdd.setDouble("ScaleFactor",25.0,_kNoUnit);	
			sFormat.setDefinesFormatting(_ThisInst, mapAdd);				
		//endregion 


		//region Trigger Set Plot ScaleFactor
			if (sFormat.find("ScaleFactor",0, false)>-1)
			{ 
				String sTriggerSetPlotScaleFactor = T("|Set Plot Scale Factor|");
				addRecalcTrigger(_kContextRoot, sTriggerSetPlotScaleFactor );
				if (_bOnRecalc && (_kExecuteKey==sTriggerSetPlotScaleFactor || _kExecuteKey==sDoubleClick))
				{
					double d = getDouble(T("|Enter Plot Scale Factor| (" + dPlotScale + ")"));
					if (d>0)
						_Map.setDouble("PlotScale", d, _kNoUnit);
					setExecutionLoops(2);
					return;
				}				
			}
			//endregion	


		// Store
			_Map.setString("UID", _ThisInst.uniqueId()); // store UID to have access during _kOnGenerateShopDrawing
			Display dp(-1);
			dp.trueColor(grey);
			dp.dimStyle(dimStyle);
			double textHeight = dTextHeight;
			if (textHeight<=0)
				textHeight = dp.textHeightForStyle("O", sDimStyle);
			else
				dp.textHeight(textHeight);	
			
			dp.draw(sFormat, _Pt0, _XW, _YW, flagX, flagY);
			return;
		}
	//endregion 		
	}
		

//endregion 		

	if (!page.bIsValid() && sdvs.length()<1)
	{
		sReference.set(tRefDefineSet);
		sReference.setReadOnly(bDebug?false:_kHidden);
	}

//endregion 

//region Get Object Variables
	Entity entFormat = entDefine;
	String sThisFormat = sFormat; // allow default formatting	
	
		int bIsXref;
	String sXRefName = entDefine.xrefName();
	if (sXRefName.length()>0)
	{ 
		bIsXref = true;
		if (!mapAdditional.hasString("XRefName"))
			mapAdditional.setString("XRefName", sXRefName);		
	}		 
	MetalPartCollectionEnt ce = (MetalPartCollectionEnt)entDefine;
	GenBeam gb = (GenBeam)entDefine;
	Sip sip = (Sip)entDefine;;
	TslInst tsl = (TslInst)entDefine;
	Element el = (Element)entDefine;
	Opening opening = (Opening)entDefine;
	EntPLine epl= (EntPLine)entDefine;
	TrussEntity truss = (TrussEntity)entDefine;
	BlockRef bref = (BlockRef)entDefine;
	MassGroup mg= (MassGroup)entDefine;
	MasterPanel master= (MasterPanel)entDefine;

	int nFaceColor=-1, nFaceQuality; // 0 by default, Sip: -1 = bottom, 1 = top




	if(gb.bIsValid())
	{ 
	
		
		
		if (sip.bIsValid())
		{ 
			Vector3d vecz = sip.vecZ();
			vecz.transformBy(ms2ps); vecz.normalize();		
	
			int bIsBottomStyleFormat = sThisFormat.find("SurfaceQualityBottomStyle", 0, false) >- 1;
			int bIsTopStyleFormat = sThisFormat.find("SurfaceQualityTopStyle", 0, false) >- 1;
			int bAllowAutoSwitch = bHasPage && sThisFormat.find("SurfaceQuality", 0, false) >- 1 && !vecz.isParallelTo(_ZW) && bIsBottomStyleFormat!=bIsTopStyleFormat;

			
		// auto replace surface quality format if not in front view to achieve surface quality which is most aligned with closest ppoint of tag
			if (bAllowAutoSwitch)
			{ 
				
				bd=Body(sip.plEnvelope(), sip.vecZ()*sip.dH(),1);//.envelopeBody(true, true);

				Body bdx = bd;
				bdx.transformBy(ms2ps);
				
				
				Plane pn(_Pt0, _ZW);
			
				PlaneProfile pp(CoordSys());
				pp.unionWith(bdx.shadowProfile(pn));	//pp.vis(1);	
				PLine rings[] = pp.allRings(true, false);
				if(rings.length()>0)
				{ 
					bdx = Body(rings[0], _ZW * bdx.lengthInDirection(vecz), 0);
					
				}
				bdx.vis(3);
				
				
				Point3d ptx = pp.closestPointTo(_Pt0);
	
				Line lnz(ptx, vecz);
				Point3d pts[] = lnz.orderPoints(bdx.intersectPoints(lnz),dEps);

				int nFace;
				if (pts.length()>1)
				{ 
					double d0 = (pts.first() - ptx).length();
					double d1 = (pts.last() - ptx).length();
					nFace = d0 < d1 ?- 1 : 1;

					if (nFace==1 && bIsBottomStyleFormat)
					{ 
						replaceString(sThisFormat, "SurfaceQualityBottomStyle", "SurfaceQualityTopStyle");
					}
					else if (nFace==-1 && bIsTopStyleFormat)
					{ 
						replaceString(sThisFormat, "SurfaceQualityTopStyle","SurfaceQualityBottomStyle");
					}	
					bIsBottomStyleFormat = sThisFormat.find("SurfaceQualityBottomStyle", 0, false) >- 1;
					bIsTopStyleFormat = sThisFormat.find("SurfaceQualityTopStyle", 0, false) >- 1;
					
					if (sFormat!=sThisFormat)
						sFormat.set(sThisFormat);
				}
				ptx.vis(nFace==-1?1:2);				
				vecz.vis(ptx, 150);

			
			}
		
		
			
			if (bIsBottomStyleFormat)
			{
				nFaceQuality = -1;
				nFaceColor = sip.formatObject("@(SurfaceQualityBottomStyle.Quality:A;SQ)").atoi();
			}
			else if (bIsTopStyleFormat)
			{ 
				nFaceQuality = 1;
				nFaceColor = sip.formatObject("@(SurfaceQualityTopStyle.Quality:A;SQ)").atoi();
			}				
		}

		bd=gb.envelopeBody(true, true);
		qdr = gb.quader(true);	
		if (sThisFormat.length() < 1)sThisFormat = "@(PosNum)";
		
	// append quantity if this genbeam has been numbered and format has been requested
		int pos = gb.posnum();
		if (gb.posnum()>-1 && sThisFormat.find("@("+ kQuantity, 0, false)>-1)
		{ 	
			int qty;
			Entity ents[0];
			if (entDefine.bIsKindOf(Beam()))
				ents = Group().collectEntities(true, Beam(), _kModelSpace);
			else if (entDefine.bIsKindOf(Sheet()))
				ents = Group().collectEntities(true, Sheet(), _kModelSpace);			
			else if (entDefine.bIsKindOf(Sip()))
				ents = Group().collectEntities(true, Sip(), _kModelSpace);			
			
			for (int i=0;i<ents.length();i++) 
			{ 
				GenBeam g= (GenBeam)ents[i]; 
				if (g.bIsValid() && g.posnum()== pos)
					qty++;	 
			}//next i
	
			mapAdditional.setInt("Quantity", qty);
		}
		else 
			mapAdditional.setInt("Quantity", 0);
	}
	else if (el.bIsValid())
	{ 
		qdr = el.bodyExtents();
		if (sThisFormat.length() < 1)sThisFormat = "@(ElementNumber)";
	}
	else if (tsl.bIsValid())
	{ 
		CoordSys cst = tsl.coordSys();
		if (sThisFormat.length() < 1)sThisFormat = "@(ScriptName)";
		bd = entDefine.realBody();

	// HSB-19490 append quantity if this tsl has been numbered and format has been requested
		int pos = tsl.posnum();
		if (pos>-1 && sThisFormat.find("@("+ kQuantity, 0, false)>-1)
		{ 	
			int qty;
			Entity ents[] = Group().collectEntities(true, TslInst(), _kModelSpace);			
			
			for (int i=0;i<ents.length();i++) 
			{ 
				TslInst t= (TslInst)ents[i]; 
				if (t.bIsValid() && t.posnum()== pos)
					qty++;	 
			}//next i
	
			mapAdditional.setInt("Quantity", qty);
		}
		else 
			mapAdditional.setInt("Quantity", 0);	
	
		if (tsl.formatObjectVariables().findNoCase("posnum",-1)<0)
			mapAdditional.setInt("posnum", pos);
	

	// get some kind of solid to get a profile to snap to	
		if (bd.isNull() && !tsl.map().hasPLine("plRoute"))
		{ 
			Point3d pts[] = tsl.gripPoints();
			if (pts.length()>1)
				for (int i=0;i<pts.length()-1;i++) 
				{ 
					Body bdx(pts[i], pts[i + 1], U(1));
					bd.addPart(bdx);
				}//next i
			
			if (bd.isNull())
				bd = Body(tsl.ptOrg(), cst.vecX(), cst.vecY(), cst.vecZ(), U(1), U(1), U(1), 0, 0, 0); 
		}
		qdr = Quader(bd.ptCen(),cst.vecX(), cst.vecY(), cst.vecZ(), 
			bd.lengthInDirection(cst.vecX()), bd.lengthInDirection(cst.vecY()), bd.lengthInDirection(cst.vecZ()));
		//bd.vis(2);
	}
	else if (opening.bIsValid())
	{ 
		Opening& o = opening;
		CoordSys cso = o.coordSys();
		Vector3d vecXO= cso.vecX(), vecYO =cso.vecY(), vecZO=cso.vecZ();
		
		PLine pl = o.plShape();pl.vis(3);
		el = o.element();
		Quader q = o.bodyExtents();
		qdr = q;
		Vector3d vecQ = qdr.pointAt(1, 1, 1) - qdr.pointAt(-1, -1, -1);
		if (!vecQ.bIsZeroLength())
			bd=Body(q.pointAt(0, 0, 0), vecXO, vecYO, vecZO, q.dD(vecXO), q.dD(vecYO), q.dD(vecZO), 0, 0, 0);
		else
			bd = Body(pl, el.vecZ() * U(10), 0);
		if (sThisFormat.length() < 1)sThisFormat = "@(Width)x@(Height)";

		//bd.vis(2);
	}
	else if (ce.bIsValid())
	{ 
		if (sThisFormat.length() < 1)sThisFormat = "@(Definition)";
		sEqualityFormat.setReadOnly(false);
		sEqualityFormat.setDefinesFormatting(ce, mapAdditional);
		
		String def = ce.definition();
		MetalPartCollectionDef cd(def);
		
		qdr = ce.bodyExtents();
		Vector3d vecQ = qdr.pointAt(1, 1, 1) - qdr.pointAt(-1, -1, -1);
		if (!vecQ.bIsZeroLength())
			bd = Body(qdr.pointAt(0, 0, 0), qdr.vecX(), qdr.vecY(), qdr.vecZ(), qdr.dX(), qdr.dY(), qdr.dZ(), 0, 0, 0);
	
	// rebuild simlified solid for the sake of performance	
		if (bd.isNull())
		{ 
			GenBeam gbs[] = cd.genBeam();
			Entity ents[] = cd.entity();
			for (int i=0;i<gbs.length();i++) 
				bd.combine(gbs[i].envelopeBody(true, true)); 
			for (int i=0;i<ents.length();i++) 
			{ 
				if (gbs.find(ents[i])>-1){ continue;}
				Body b = ents[i].realBody();
				if (!b.isNull())
					bd.combine(b); 			 
			}//next i
			bd.transformBy(ce.coordSys());			
		}

		String keys[] = cd.subMapXKeys();
		for (int i=0;i<keys.length();i++) 
		{ 
			Map m = cd.subMapX(keys[i]);
			for (int j=0;j<m.length();j++) 
			{ 
				if (m.hasDouble(j))
					mapAdditional.setDouble(keys[i]+"_"+m.keyAt(j), m.getDouble(j));
				else if (m.hasInt(j))
					mapAdditional.setInt(keys[i]+"_"+m.keyAt(j), m.getInt(j));
				else if (m.hasString(j))
					mapAdditional.setString(keys[i]+"_"+m.keyAt(j), m.getString(j));	
				 
			}//next j	 
		}//next i


	// count ces based on equality format
		String sEQ1 = ce.formatObject(sEqualityFormat, mapAdditional).makeUpper();
		Entity entsCE[] = Group().collectEntities(true, MetalPartCollectionEnt(), _kModelSpace);
		int qty;
		for (int i=0;i<entsCE.length();i++) 
		{ 
			MetalPartCollectionEnt ce2= (MetalPartCollectionEnt)entsCE[i];
			if (!ce2.bIsValid() || def!=ce2.definition()){ continue;}
			
			if (sEQ1==ce2.formatObject(sEqualityFormat, mapAdditional).makeUpper()) 
				qty++;
		}//next i
		mapAdditional.setInt("Quantity", qty);
		if (mapAdditional.hasDouble("MetalStyleData_WEIGHT"))
			mapAdditional.setDouble("TotalWeight", qty*mapAdditional.getDouble("MetalStyleData_Weight"));
		
		//bd.vis(6);
	}
	else if (truss.bIsValid())
	{ 
		qdr = entDefine.bodyExtents();
		sThisFormat = sThisFormat.length() < 1 ?"@(TrussMark:D)": sThisFormat;
	}
	else if (epl.bIsValid())
	{ 
		PLine pl = epl.getPLine();
		CoordSys csp = pl.coordSys();
		int isClosed = pl.isClosed();
		if (isClosed)
		{ 
			PlaneProfile pp(csp);
			pp.joinRing(pl, _kAdd);
			qdr = Quader(pp.ptMid(), csp.vecX(), csp.vecY(), csp.vecZ(), pp.dX(), pp.dY(), U(1), 0, 0, 0 );
		}
		else if (pl.length()>dEps)
		{ 
			qdr = Quader(pl.ptMid(), csp.vecX(), csp.vecY(), csp.vecZ(), U(10), U(10), U(1), 0, 0, 0 );
		}
		else
		{ 
			reportMessage("\n" + scriptName() + T(" |Polyline cannot be tagged|"));			
			eraseInstance();
			return;
		}
		if (sThisFormat.length() < 1)
			sThisFormat = isClosed?T("|Area|: ")+"@(Area)":T("|Length|: ")+"@(Length)";
		mapAdditional.setDouble("Length", pl.length(), _kLength);
		mapAdditional.setDouble("Area", pl.area(), _kArea);
		
	}
	else if (bref.bIsValid())
	{ 
		qdr = entDefine.bodyExtents();
		sThisFormat = sThisFormat.length() < 1 ?"@(BlockName:D)": sThisFormat;
	}
	else if (mg.bIsValid())
	{ 
		mapAdditional= entDefine.getAutoPropertyMap();

		if (mapAdditional.hasString(T("|Description|")))
			sThisFormat = sThisFormat.length() < 1 ?mapAdditional.hasString(T("@(|Description|)")): sThisFormat;	
		else
			sThisFormat = sThisFormat.length() < 1 ? (T("|Massgroup| ")+"@(Handle:D)"): sThisFormat;			

	}
	else if (master.bIsValid())
	{ 
		bd = Body(master.plShape(), _ZW * master.dThickness(), - 1);	//bd.vis(6);
		sThisFormat = sThisFormat.length() < 1 ?"@(Number)": sThisFormat;
	}	
	else if (bHasSDV)
	{ 
		;//reportNotice("\nshopdraw view" );//XX
	}
	else if (entDefine.bIsValid())
	{
		
		qdr = entDefine.bodyExtents();
		if ((qdr.pointAt(-1,-1,-1)-qdr.pointAt(1,1,1)).length()>dEps)
			bd=Body (qdr.pointAt(0, 0, 0), qdr.vecX(), qdr.vecY(), qdr.vecZ(), qdr.dX(), qdr.dY(), qdr.dZ(), 0, 0, 0);
		else if (!_bOnInsert)
		{ 
			reportMessage("\n" + scriptName() + " "+ entDefine.typeDxfName() + T(" |not supported|"));			
			eraseInstance();
			return;
		}
	}

	if (!el.bIsValid())
		el = entDefine.element();

// transform to model if multipage dependent
	if (bHasPage)
	{ 
		bd.transformBy(ms2ps);
		qdr.transformBy(ms2ps);
	}	

//endregion 

//region Get Aligned Reading directions
	Vector3d vecQdr = qdr.pointAt(1, 1, 1) - qdr.pointAt(-1, - 1 ,- 1);
	
	{ 
//		Vector3d vecXLoc  = _XU, vecYLoc= _YU;
//		Point3d ptIns=_Pt0;//#q
		if (!vecQdr.bIsZeroLength())//
		{ 
//			vecXLoc = qdr.vecD(vecX);
//			if ((sDirection==tAlignedX ||sDirection==tAlignedY) && !qdr.vecX().isParallelTo(_ZU))
//				vecXLoc = qdr.vecX();	
//			
//			
//			vecYLoc = vecXLoc.crossProduct(-_ZU);	vecYLoc.normalize();
//			vecXLoc = vecYLoc.crossProduct(-_ZU);
//			if (vecXLoc.dotProduct(_XU) < 0)
//				vecXLoc *= -1;		
//			vecYLoc = vecXLoc.crossProduct(-_ZU);
//			
//			
			if (sDirection==tAlignedX ||sDirection==tAlignedY)
			{ 
				if (!qdr.vecX().isParallelTo(_ZU))
					vecXRead = sDirection==tAlignedX?qdr.vecX():qdr.vecY();		
				else
					vecXRead = sDirection==tAlignedX?qdr.vecD(vecX):qdr.vecD(vecY);			
			}
	
		}
				
		
		if(vecXRead.isCodirectionalTo(-_YU) || vecXRead.dotProduct(_XU)<-1e-5)
			vecXRead *= -1;
		vecYRead = vecXRead.crossProduct(-_ZU);		vecYRead.normalize();

		
//		vecXRead.vis(_Pt0, 4);
//		vecYLoc.vis(_Pt0, 3);
//	
//		if (!vecQdr.bIsZeroLength())
//		{ 
//			PlaneProfile ppQdr(CoordSys(_Pt0, vecXLoc, vecYLoc, _ZU));
//			Body bd(qdr.pointAt(0, 0, 0), qdr.vecX(), qdr.vecY(), qdr.vecZ(), qdr.dX(), qdr.dY(), qdr.dZ(), 0, 0, 0);
//			ppQdr.unionWith(bd.shadowProfile(Plane(_Pt0, _ZU)));
//			ppQdr.vis(3);
//			double dX = ppQdr.dX();
//			double dY = ppQdr.dY();		
//			
//			ptIns = ppQdr.ptMid();vecXRead.vis(ptIns, 1);
//			ptIns -= vecXLoc *flagX *(.5 *dX + textHeight)+vecYLoc *flagY*( .5 * dY+ textHeight);
//	
//			//vecXRead.vis(ptIns, 1);		vecYRead.vis(ptIns, 3);
//			vecXLoc.vis(ptIns, 2);		vecYLoc.vis(ptIns, 4);
//	
//			if(bDebug)
//				dp.draw("Text " + flagX + "/" + flagY, ptIns, vecXRead, vecYRead, flagX, flagY);		
//		}		
	}

			
//endregion 
		
//endregion 

//region bOnInsert #2
	if(_bOnInsert)
	{
		Entity ents[0];
		ents = _Entity;

		int nAlignment = sAlignments.findNoCase(sAlignment);
		// vertical
		if (nAlignment >= 0 && nAlignment < 3)flagY = -1;
		else if (nAlignment >= 3 && nAlignment < 6)flagY = 0;
		else if (nAlignment >= 5 && nAlignment < 9)flagY = 1;
		
		//horizontal
		if (nAlignment ==0 || nAlignment==3 || nAlignment==6)flagX = 1;
		else if (nAlignment ==1 || nAlignment==4 || nAlignment==7)flagX = 0;
		else if (nAlignment ==2 || nAlignment==5 || nAlignment==8)flagX = -1;	



	//region Single instance
		Point3d pt;
		if (ents.length()==1)
		{ 
			Entity e = ents[0];
			Map mapArgs;
			mapArgs.setVector3d("vecXRead", vecXRead);
			mapArgs.setVector3d("vecYRead", vecYRead);
			mapArgs.setString("dimStyle", sDimStyle);
			mapArgs.setDouble("textHeight", textHeight);
			mapArgs.setInt("flagX", flagX);
			mapArgs.setInt("flagY", flagY);
			mapArgs.setString("text", e.formatObject(sThisFormat,mapAdditional));
			
			Point3d ptRef = _PtW;
			CoordSys cs;
		
		// Get snap shape
			PlaneProfile pp;
			
		// try viewport	
			if (bHasPage)
			{ 
				pp = ppViewports[nIndexView];
			}

		// try quader	
			if (pp.area()<pow(U(1),2))
			{ 
				Quader q = e.bodyExtents();
				if (q.dX()>dEps && q.dY()>dEps && q.dZ()>dEps) // HSB-18695 catching zero bodies (i.e. tool tsls)
				{ 
					ptRef = q.pointAt(0, 0, 0);
					Body bd(ptRef, q.vecX(), q.vecY(), q.vecZ(), q.dX(), q.dY(), q.dZ(), 0, 0, 0);
					pp = bd.shadowProfile(Plane(ptRef, _ZU));
					cs = CoordSys(ptRef, _XU, _YU, _ZU);
					mapArgs.setPlaneProfile("pp", pp);
				}				
			}

		// try polyline	
			if (pp.area()<pow(U(1),2))
			{ 
				PLine pl = e.getPLine();
				if (pl.isClosed() && !pl.coordSys().vecZ().isPerpendicularTo(_ZU))
				{
					pp.joinRing(pl, _kAdd);	
					mapArgs.setPlaneProfile("pp", pp);
				}
				else if (pl.length()>0)
				{ 
					mapArgs.setPLine("pl", pl);
				}
				else
				{ 
					Point3d pts[] = e.gripPoints();
					if (pts.length()>0)
					{
						pl.createConvexHull(Plane(pts.first(), _ZU),pts);
						mapArgs.setPLine("pl", pl);
					}
				}
			}


		//region Show Jig
			String prompt = (bHasPage || bHasSDV)?T("|Select point|") :T("|Select point [Assign Visible Entity]|");
			PrPoint ssP(prompt); // second argument will set _PtBase in map
		    int nGoJig = -1;
		    while (nGoJig != _kOk && nGoJig != _kNone)
		    {
		        nGoJig = ssP.goJig(kJigInsert, mapArgs); 
		        if (bDebug)reportMessage("\ngoJig returned: " + nGoJig);
		        
		        if (nGoJig == _kOk)
		        {
		            pt = ssP.value(); //retrieve the selected point
		        }
		        else if (nGoJig == _kKeyWord)
		        { 
		            if (ssP.keywordIndex() == 0)
		           	{ 
		           		
		           	// prompt for entities
		           		Entity entsV[0];
		           		PrEntity ssEV(T("|Select additional entity as visible reference|") + T(", |<Empty> removes existing|"), Entity());
		           		if (ssEV.go())
		           			entsV.append(ssEV.set());

						if (entsV.length()>0 && entsV.first() != e)
						{
							Entity ev = entsV.first();
							_Map.setEntity("VisibleEntity", ev);

						// try quader
							PlaneProfile ppv;
							Quader q = ev.bodyExtents();
							if (q.dX()>dEps && q.dY()>dEps && q.dZ()>dEps) 
							{ 
								Body bd(q.pointAt(0, 0, 0), q.vecX(), q.vecY(), q.vecZ(), q.dX(), q.dY(), q.dZ(), 0, 0, 0);
								ppv = bd.shadowProfile(Plane(ptRef, _ZU));
								mapArgs.setPlaneProfile("ppv", ppv);
							}
							
						// try polyline	
							if (ppv.area()<pow(U(1),2))
							{ 
								PLine plv = ev.getPLine();
								if (plv.isClosed() && !plv.coordSys().vecZ().isPerpendicularTo(_ZU))
								{
									ppv.joinRing(plv, _kAdd);	
									mapArgs.setPlaneProfile("ppv", ppv);
								}
								else if (plv.length()>0)
								{ 
									mapArgs.setPLine("plv", plv);
								}
								else
								{ 
									Point3d pts[] = ev.gripPoints();
									if (pts.length()>0)
									{
										plv.createConvexHull(Plane(pts.first(), _ZU),pts);
										mapArgs.setPLine("plv", plv);
									}
								}
							}								
						}
						else // remove visible
						{ 
							_Map.removeAt("VisibleEntity", true);
							mapArgs.removeAt("ppv", true);
							mapArgs.removeAt("plv", true);
						}
		           	}
		        }
		        else if (nGoJig == _kCancel)
		        { 
		            eraseInstance(); // do not insert this instance
		            return; 
		        }
		    }			
		//End Show Jig//endregion 

//			_Entity.append(e);
			_Pt0 = pt;
			return;
		}			
	//endregion 

	//region Multiple instances
		else if (ents.length()>1)
		{ 
		// create TSL
			TslInst tslNew;				Map mapTsl;
			int bForceModelSpace = true;	
			String sExecuteKey,sCatalogName = kLastInserted;
			String sEvent="OnDbCreated"; // "OnElementConstructed", "OnRecalc", "OnMapIO"...
			GenBeam gbsTsl[] = {};			
	
			
			if (sAlignment == tTopLeft)sAlignment.set(tBottomLeft);
			else if (sAlignment == tTopCenter)sAlignment.set(tBottomCenter);
			else if (sAlignment == tTopRight)sAlignment.set(tBottomRight);

			else if (sAlignment == tBottomLeft)sAlignment.set(tTopLeft);
			else if (sAlignment == tBottomCenter)sAlignment.set(tTopCenter);
			else if (sAlignment == tBottomRight)sAlignment.set(tTopRight);	
	

			int nProps[]={nColor,nTransparency};			
			double dProps[]={dTextHeight};				
			String sProps[]={sFormat,sDimStyle ,sDirection,sStyle,sLeaderLineType,sAlignment,sReference,sEqualityFormat,sXRefMode,sGroupAssignment};
			if (mode > 0)mapTsl.setInt("mode", mode);
		
		
		
			for (int i=0;i<ents.length();i++) 
			{ 
				Entity& e = ents[i];		
				Entity entsTsl[] = {};
				Point3d ptsTsl[] = {pt};
	
				Quader q = e.bodyExtents();
				Vector3d vecSeg = q.pointAt(1, 1, 1) - q.pointAt(-1, - 1 ,- 1);
				PLine pl = ents[i].getPLine();
				Point3d pts[] = e.gripPoints();
				
				Vector3d vecXLoc  = _XU, vecYLoc= _YU;
				if (vecSeg.length()>dEps)
				{ 
					pt=q.pointAt(0,0,0);
					vecXLoc = q.vecD(_XU);//#q
					if ((sDirection==tAlignedX ||sDirection==tAlignedY) && !q.vecX().isParallelTo(_ZU))
						vecXLoc = q.vecX();	

					vecYLoc = vecXLoc.crossProduct(-_ZU);	vecYLoc.normalize();
					vecXLoc = vecYLoc.crossProduct(-_ZU);
					if (vecXLoc.dotProduct(_XU) < 0)
						vecXLoc *= -1;		
					vecYLoc = vecXLoc.crossProduct(-_ZU);					

					PlaneProfile ppQdr(CoordSys(pt, vecXLoc, vecYLoc, _ZU));
					Body bd(q.pointAt(0, 0, 0), q.vecX(), q.vecY(), q.vecZ(), q.dX(), q.dY(), q.dZ(), 0, 0, 0);
					ppQdr.unionWith(bd.shadowProfile(Plane(pt, _ZU)));
					double dX = ppQdr.dX();
					double dY = ppQdr.dY();		
					
					pt = ppQdr.ptMid();
					pt -= vecXLoc *flagX *(.5 *dX + textHeight)+vecYLoc *flagY*( .5 * dY + textHeight);
					ptsTsl[0] = pt;


				}					
				else if (pl.length()>dEps)
					ptsTsl[0] = pl.ptStart();
				else if (pts.length()>0)
					ptsTsl[0].setToAverage(pts);	
				else
				{ 
					reportMessage("\n" + ents[i].typeDxfName() +  T(": |Could not determine insertion point, try with single selection|"));
					continue;
					
				}
				entsTsl.append(ents[i]);
				
				tslNew.dbCreate(scriptName() , _XU ,_YU,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);			
				
				
				//tslNew.dbCreate(scriptName() , vecXView ,vecYView,gbsTsl, entsTsl, ptsTsl, sCatalogName, bForceModelSpace, mapTsl, sExecuteKey, sEvent);  
			}//next i
					
		}
			
	//endregion 	

		eraseInstance();
		return;
	}	
// end on insert	__________________//endregion

//endregion End Part #1

//region General
	_ThisInst.setDrawOrderToFront(true);
	setDependencyOnEntity(entDefine);
	addRecalcTrigger(_kGripPointDrag, "_Pt0");	
	sFormat.setDefinesFormatting(entFormat, mapAdditional);
	sXRefMode.setReadOnly(bDebug?false:_kHidden);

	Entity entVisible = _Map.getEntity("VisibleEntity");
	Point3d ptExtremes[] = bd.extremeVertices(_ZU);
	
	if (sGroupAssignment==tDefaultEntry && (entVisible.bIsValid() ||entDefine.bIsValid()))
	{ 
		if (entVisible.bIsValid()) // HSB-18695
		{ 
			Group groups[] = entVisible.groups();
			if (groups.length()<1)
				assignToLayer("0");
			else
				assignToGroups(entVisible, 'I');
		}
		else if (el.bIsValid())
		{ 
			assignToElementGroup(el, true, 0, 'E');
			dp.elemZone(el, entDefine.myZoneIndex(), 'E');
			LineSeg seg = el.segmentMinMax();
			ptExtremes.append(seg.ptStart());
			ptExtremes.append(seg.ptEnd());
			
			// add unknown HSB-13819 is supported by @(ElementInformation)
			// k = "Information"; if (sVariables.findNoCase(k,-1)<0){mapAdditional.setString(k, el.information());sVariables.append(k);	}
		}
		else
			_ThisInst.assignToGroups(entDefine, 'I');		
	}
	else if (sGroupAssignment==tNoGroupAssignment && (_bOnDbCreated || _kNameLastChangedProp==sGroupAssignmentName))
	{ 
		assignToLayer("0");	
	}	
	else if (_bOnDbCreated || _kNameLastChangedProp==sGroupAssignmentName)
	{ 
		Group gr;
		gr.setName(sGroupAssignment);
		if (gr.bExists())
		{ 
			gr.addEntity(_ThisInst, true, 0, 'I');
		}
	}

		
	ptExtremes = Line(ptRef, vecZ).orderPoints(ptExtremes, dEps);
	if (ptExtremes.length()>0 && !bHasPage)
		ptRef += vecZ* (vecZ.dotProduct(ptExtremes.last()-ptRef)+U(1));
	ptRef.vis(2);
	
	Plane pn(bd.ptCen(), vecZ);pn.vis(3);
	if (bHasPage)
	{
		pn=Plane(page.coordSys().ptOrg(), vecZ);
		_Pt0.setZ(0);
	}
		
// on drag	
	if (_bOnGripPointDrag &&  _kExecuteKey=="_Pt0")
	{ 
		Entity ents[] = {entDefine};
		if (entVisible.bIsValid())ents.append(entVisible);


		dpJig.trueColor(darkyellow, 70);

		for (int i=0;i<ents.length();i++) 
		{ 
			Entity e = ents[i]; 
			PLine pl = e.getPLine();
			
			PlaneProfile pp;
			if (pl.isClosed())
			{ 
				pp.joinRing(pl, _kAdd);
			}
			else
			{
				Quader q = e.bodyExtents();
				if (q.dX()>dEps && q.dY()>dEps && q.dZ()>dEps) // HSB-18695 catching zero bodies (i.e. tool tsls)
				{ 
					Body bd(q.pointAt(0, 0, 0), q.vecX(), q.vecY(), q.vecZ(), q.dX(), q.dY(), q.dZ(), 0, 0, 0);
					pp = bd.shadowProfile(pn);
				}	
			}

			dpJig.draw(pp, _kDrawFilled);	
			dpJig.trueColor(lightblue, 70);
		}//next i

	}
	
	
	
	
//endregion 

//region Trigger CloneTag // HSB-18695
	String sTriggerCloneTag = T("|Clone Tag|"); 
	if (!bIsBlock && !bHasSDV)
		addRecalcTrigger(_kContextRoot, sTriggerCloneTag );
	if (_bOnRecalc && _kExecuteKey==sTriggerCloneTag)
	{	
	// prompt for entities	
		PrEntity ssE;
		if (entDefine.bIsKindOf(MetalPartCollectionEnt()))
			ssE = PrEntity(T("|Select metalpart|"), MetalPartCollectionEnt());
		else if (entDefine.bIsKindOf(Beam()))
			ssE = PrEntity(T("|Select beam|"), Beam());
		else if (entDefine.bIsKindOf(Sheet()))
			ssE = PrEntity(T("|Select sheet|"), Sheet());			
		else if (entDefine.bIsKindOf(Sip()))
			ssE = PrEntity(T("|Select panel|"), Sip());			
		else if (entDefine.bIsKindOf(TslInst()))
			ssE = PrEntity(T("|Select TSL|"), TslInst());			
		else if (entDefine.bIsKindOf(MasterPanel()))
			ssE = PrEntity(T("|Select masterpanel|"), MasterPanel());			
		else if (entDefine.bIsKindOf(Element()))
			ssE = PrEntity(T("|Select element|"), Element());			
		else if (entDefine.bIsKindOf(Opening()))
			ssE = PrEntity(T("|Select opening|"), Opening());						
		else if (entDefine.bIsKindOf(TrussEntity()))
			ssE = PrEntity(T("|Select truss|"), TrussEntity());			
		
		int bAllowNested = sXRefMode == tXrefNested;
		
		ssE.allowNested(bAllowNested);
		
		
		int nProps[]={nColor,nTransparency};			
		double dProps[]={dTextHeight};				
		String sProps[]={sFormat,sDimStyle ,sDirection,sStyle,sLeaderLineType,sAlignment,sReference,sEqualityFormat,sXRefMode,sGroupAssignment};
	
		while(ssE.go())
		{ 
			Entity ents[0];
			ents.append(ssE.set());
			
			for (int i=0;i<ents.length();i++) 
			{ 
				Entity e = ents[i]; 
				
			// prompt for point input
				PrPoint ssP(TN("|Select point|")); 
				if (ssP.go() == _kOk)
				{
					Point3d pt = ssP.value();
					
				// create TSL
					TslInst tslNew;
					GenBeam gbsTsl[] = {};		Entity entsTsl[] = {e};			Point3d ptsTsl[] = {pt};					
					Map mapTsl;	
								
					tslNew.dbCreate(scriptName() , _XU ,_YU,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);				
				}
				 
			}//next i

			if (ents.length()<1)
				break;
		}

		
		setExecutionLoops(2);
		return;
	}//endregion	

//region Trigger AssignVisibleEntity // HSB-18695
	String sTriggerAssignVisibleEntity = T("|Assign Visible Entity|");
	if (!bHasSDV)
		addRecalcTrigger(_kContextRoot, sTriggerAssignVisibleEntity );
	if (_bOnRecalc && _kExecuteKey==sTriggerAssignVisibleEntity)
	{
		Entity ent = getEntity(T("|Select new entity as visible reference|"));
		if (ent == entDefine)
			return;
			
		PrPoint ssP(TN("|Select point|") + T(", |<Enter> = current location|"), _Pt0); 
		if (ssP.go()==_kOk) 
			_Pt0 = ssP.value();
		
		_Map.setEntity("VisibleEntity", ent);
		setExecutionLoops(2);
		return;
	}
	

	String sTriggerResetVisibleEntity = T("|Release Visible Entity|");
	if (entVisible.bIsValid())
		addRecalcTrigger(_kContextRoot, sTriggerResetVisibleEntity );
	if (_bOnRecalc && _kExecuteKey==sTriggerResetVisibleEntity)
	{
		PrPoint ssP(TN("|Select point|") + T(", |<Enter> = current location|"), _Pt0); 
		if (ssP.go()==_kOk) 
			_Pt0 = ssP.value();		

		_Map.removeAt("VisibleEntity", true);
		setExecutionLoops(2);
		return;
	}
//endregion	

//region Trigger DrawOutline
	// this map is used to define a potential drawing of the outline of the tagged entity
	// it allows drawing the outline drawing on another zone than the entity zoneindex
	Map mapOutline = _Map.getMap("DrawOutline");
	int bDrawOutline = mapOutline.getInt("Draw");
	String sTriggerDrawOutline =T("|Redraw Draw Outline|");	
	if (!page.bIsValid() && !bHasSDV)
	{ 
		addRecalcTrigger(_kContextRoot, sTriggerDrawOutline);
		if (_bOnRecalc && _kExecuteKey==sTriggerDrawOutline)
		{
			// create TSL
			TslInst tslDialog;			Map mapTsl;						
			GenBeam gbsTsl[] = {};		Entity entsTsl[] = {};			Point3d ptsTsl[] = {ptRef};
			int nProps[] ={ };			double dProps[] ={ };			String sProps[] ={ };		
		
			if (el.bIsValid())
			{ 
				Map mapZones;
				for (int i=-5;i<6;i++) 
				{ 
					ElemZone zone = el.zone(i);
					if(zone.dH()>dEps)
						mapZones.appendInt("Zone", i);
					 
				}//next i
				mapTsl.setMap("Zone[]",mapZones);
			}
		
		
		
			mapTsl.setInt("DialogMode",1);
			
			int zone = mapOutline.hasInt("Zone")?mapOutline.getInt("Zone"):entDefine.myZoneIndex();
			String sDrawOutline = bDrawOutline ? sNoYes[1]: sNoYes[0];
			int color = mapOutline.hasInt("Color")?mapOutline.getInt("Color"):nColor;
			int transparency = mapOutline.hasInt("transparency")?mapOutline.getInt("transparency"):0;
			int fillColor = mapOutline.hasInt("FillColor")?mapOutline.getInt("FillColor"):nColor;
	
			sProps.append(sDrawOutline);
	
			nProps.append(zone);
			nProps.append(color);
			nProps.append(transparency);
			nProps.append(fillColor);
			
			tslDialog.dbCreate(scriptName() , _XW,_YW,gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps,_kModelSpace, mapTsl);						
			if (tslDialog.bIsValid())
			{
				int bOk = tslDialog.showDialog();
				if (bOk)
				{ 
	
					sDrawOutline = tslDialog.propString(0);
					zone = tslDialog.propInt(0);
					color = tslDialog.propInt(1);
					transparency = tslDialog.propInt(2);
					fillColor = tslDialog.propInt(3);
		
					mapOutline.setInt("Draw", sNoYes.find(sDrawOutline));
					mapOutline.setInt("Zone",zone );
					mapOutline.setInt("Color",color );
					mapOutline.setInt("transparency",transparency );
					mapOutline.setInt("FillColor",fillColor );
					_Map.setMap("DrawOutline",mapOutline);
				}
				tslDialog.dbErase();
			}
			setExecutionLoops(2);
			return;
		}
				
	}

		
//endregion 

//region Display
	String text;
	if (bIsBlock)
		text = sFormat;
	else
	{
		text= entDefine.formatObject(sThisFormat, mapAdditional);
		
		// remove xRefPath prefix
		if (bIsXref)
		{ 
			int cnt = text.length();
			String arg = sXRefName + "|";
			int x = arg.length();
			int n = text.find(arg, 0, false);
			while(n>-1 && cnt>0)
			{ 
				
				String left = text.left(n);
				String right = text.right(text.length()-n-x);
				text = left + right;
				n = text.find(arg, 0, false);
				cnt--;
			}
		}					  
		if (bref.bIsValid())
		{ 
			_Map.setString("BlockName", bref.definition());
			_Map.setString("Text", text);
		}
		
	}
	
	int bIsPlainText = text.length() > 0 && text == sFormat && sFormat.find("@(", 0, false) < 0;
	int bIsNotResolved = text.length()<1 || (text == sFormat && !bHasSDV);
	
	if (bIsNotResolved && !bIsNotResolved)
	{ 
		
	// Collect available variables	
		String vars[] = entDefine.formatObjectVariables();
		for (int i=0;i<mapAdditional.length();i++) 
		{ 
			String var = mapAdditional.keyAt(i); 
			if (vars.findNoCase(var,-1)<0)
				vars.append(var);
		}//next i
	
	// Collect variables of format, if any can be resolved do not show in setup mode
		int bOk = sThisFormat.length()==0;
		if (!bOk)
		{ 
			String sIn = sThisFormat;
			int n = sIn.length();
			while (n>3)
			{ 
				int x1 = sIn.find("@(",0,false);
				int x2 = sIn.find(")",x1,false);
				
				String var;
				if (x1>-1 && x2>x1)
				{ 
					sIn = sIn.right(sIn.length() - x1);
					
					x1 = 0;
					x2 = sIn.find(")",x1,false);
					String sOut = sIn.right(sIn.length()-x2-1);
					int x3 = sIn.find(":",x1,false);
					
					var = sIn.left(x3>-1?x3:x2);
					var = var.right(var.length()-2);
					
				// the variable used in format coudl be found	
					if (vars.findNoCase(var,-1)>-1)
					{ 
						bOk = true;
						break;
					}

					sIn = sOut;
					if (sIn.length()<n)
						n = sIn.length();
				}
				
				n--;
			}			
		}

		
	// if the text cannot be resolved dump instance on tool layer
		if (!bOk)
		{ 
			dp.transparency(80);
			if (entDefine.groups().length()>0 && sGroupAssignment!=tNoGroupAssignment)
				assignToGroups(entDefine, 'T');
			dp.draw(sThisFormat, _Pt0, vecXRead, vecYRead, flagX, flagY,_kDevice);
			return;
		}
	
	}


// box and guideline
	Point3d ptText = ptRef;
	PlaneProfile pp(CoordSys(ptRef, vecXRead, vecYRead, vecXRead.crossProduct(vecYRead)));
	PLine plDef;
	if (ppSDV.area()>pow(dEps,2))
	{
		pp = ppSDV;
		dp.draw(ppSDV);
	}
	else if (!bd.isNull() && nFaceQuality!=0 && sip.bIsValid())
	{
		CoordSys csp = pp.coordSys();
		Plane pnFace(sip.ptCen() + sip.vecZ() * nFaceQuality * 0.5 * sip.dH(), sip.vecZ());
		pnFace.transformBy(ms2ps);
		PlaneProfile ppf = bd.extractContactFaceInPlane(pnFace, dEps);

		Vector3d vecZS = sip.vecZ();
		vecZS.transformBy(ms2ps);
		if (vecZ.isPerpendicularTo(vecZS))
		{
			CoordSys cs = sip.coordSys(); cs.transformBy(ms2ps);
			LineSeg seg = ppf.extentInDir(cs.vecX());
			plDef = PLine(seg.ptStart(), seg.ptEnd());
			plDef.projectPointsToPlane(pn, vecZ);
			//plDef.vis(6);
		}
		else
			ppf.project(Plane(csp.ptOrg(), csp.vecZ()), vecZ, dEps);		
		pp.unionWith(ppf);
		//Display dp(4); dp.draw(ppf, _kDrawFilled, 50);
	}
	else if (!bd.isNull())
		pp.unionWith(bd.shadowProfile(pn));
	else
	{ 
		plDef = entDefine.getPLine();
		if (plDef.isClosed())
			pp.joinRing(plDef, _kAdd);
	}
	
	Point3d ptCen = pp.ptMid();
	if (pp.area()<pow(dEps,2) && plDef.length()>0)
	{ 
		ptCen = plDef.ptStart();
	}
	//pp.vis(1);
	
	
	double dX = dp.textLengthForStyle(text, sDimStyle, textHeight);
	double dY = dp.textHeightForStyle(text, sDimStyle, textHeight);
	
	PLine plShape;
	{ 
		Vector3d vec = .5*(vecXRead*dX+vecYRead*dY);
		Point3d pt = ptRef + .5 * (flagX * vecXRead * dX + flagY * vecYRead * dY);
		
		plShape.createRectangle(LineSeg(pt-vec, pt+vec), vecXRead, vecYRead);
		plShape.offset(-.25*textHeight, true);
		
		if (nStyle==2)
		{ 
			plShape.vis(3);
			
			double revOffset = dX > dY ? dY : dX;
			revOffset *= .3;
			if (revOffset < textHeight)
				revOffset = textHeight * .5;
			
			PLine plOut;plOut.createRectangle(LineSeg(pt-vec, pt+vec), vecXRead, vecYRead);
			plOut.offset(-revOffset, true);			plOut.vis(12);
			
			PLine plx(vecZ);			
			double dL = plShape.length();
			double dDist = dL / textHeight*2.4;//*8.5;
			if (dDist < revOffset)
				dDist = revOffset*2.4;
			
			int num = dL / dDist + .999;
			if (num < 6)
			{ 
				num = 6;
				dDist = dL / num;
				
			}
			double d1 = .25*textHeight;
			Point3d ptA1 = plShape.getPointAtDist(d1);
			Point3d pt1 = ptA1;
			Point3d	pt2 = plShape.getPointAtDist(dDist);//dL*.15);
			//pt1.vis(3);		pt2.vis(6);
			
			plx.addVertex(pt1);
			double bulge = tan(22.5);
			for (int i=0;i<num;i++) 
			{ 
				double d1 = plShape.getDistAtPoint(pt1);
				double d2 = plShape.getDistAtPoint(pt2);
				if (d2<=dEps && d1>0)
					d2 = plShape.length();
				double d3 = (d1 + d2) * .5;
				Point3d pt3 =plShape.getPointAtDist(d3);// (pt1 + pt2) * .5;
								
				pt3 = plShape.closestPointTo(pt3);		//pt3.vis(252);
				pt3 = plOut.closestPointTo(pt3);		//pt3.vis(1);
				plx.addVertex(pt2, pt3);

				pt1 = pt2;
				d1 = plShape.getDistAtPoint(pt2);
				d2 = plShape.getDistAtPoint(pt2) + dDist;// * .15;
				if (d2 > dL && abs(dL-d1)>dEps)
				{
					plx.addVertex(ptA1, tan(44));//pt3);
					break;
				}
				else
				{ 
					pt2 = plShape.getPointAtDist(d2);
				}
	
				plx.vis(i);
			}//next i
			plx.vis(2);
			plx.close();
			plShape = plx;
		}
	
		
	}
	Point3d ptA = ptRef - vecYRead * .5 * dY + vecXRead* .25 * textHeight;
	Point3d ptB = ptRef + vecYRead * .5 * dY + vecXRead * (dX+.25*textHeight);
	Point3d ptm = (ptA + ptB) * .5;
	ptText = _Pt0;//ptm;
	ptText +=vecXRead*.125*textHeight;

	vecXRead.vis(ptText, 1);

// draw box or revision cloud
	PlaneProfile ppBox(plShape);
	if (nFaceColor > 0 && nColor < 0)nc = nFaceColor;
	dp.color(nc);
	if (nStyle >0)
	{
		dp.draw(ppBox);
		
		int n = abs(nTransparency);
		if (n>0 && n<100)
		{ 
			if (nTransparency<0)
				dp.draw(ppBox, _kDrawFilled,abs(nTransparency));			
			else
				dpWhite.draw(ppBox, _kDrawFilled,nTransparency);
		}
	}
	
	// publish
	Map mapX;
	mapX.setPlaneProfile("TextArea", ppBox);
	_ThisInst.setSubMapX("Sequencing", mapX);
	
// Leader
	int bDrawLeader = sLeaderLineType != tDisabled;
	if (bDrawLeader)
	{ 
		if (bHasPage)
			pp.project(pn, _ZW, dEps);
		PlaneProfile ppBound = pp;
		ppBound.removeAllOpeningRings();
		Point3d ptNext = ppBound.closestPointTo(ptm);
	
	//Display dp(6); dp.draw(pp, _kDrawFilled, 50);
	
	
	// no solid or closed pline
		int bHasBound = ppBound.area() > pow(dEps, 2);
		if (!bHasBound && plDef.length()>0)
			ptNext = plDef.closestPointTo(ptm);
		
		Vector3d vecXG = vecXRead;
		Vector3d vecYG = vecYRead;
		if (vecXG.dotProduct(ptm - ptCen) > 0)vecXG *= -1;
		if (vecYG.dotProduct(ptm - ptCen) > 0)vecYG *= -1;
		
		Point3d pt1 = plShape.closestPointTo(ptm + vecXG * .5 * dX);		
		Point3d pt2 = pt1 + vecXG * textHeight;
		Point3d pt3 = ppBound.closestPointTo(pt2+vecXG*textHeight);	
		if (!bHasBound && plDef.length()>0)
			pt3 = plDef.closestPointTo(pt2+vecXG*textHeight);
	
		if (tsl.bIsValid() && pp.area()<pow(dEps,2))
		{ 
			PLine pl = tsl.map().getPLine("plRoute");
			if (pl.length()>dEps)pt3 = pl.closestPointTo(pt2 + vecXG * textHeight);
		}
		
		pt1 = plShape.closestPointTo(pt3);
		Vector3d vecNear = pt1 - pt3;vecNear.normalize();
		if (vecXG.dotProduct(pt3-pt1)>textHeight)
		{
			pt1 = plShape.closestPointTo(ppBox.ptMid()+vecXG*.5*dX);
			pt2 = pt1 + vecXG * textHeight;
		}
		else
		{ 
			pt1 += vecXG * textHeight;
			pt1 = plShape.closestPointTo(pt1);
			pt2 = pt1 - vecNear * textHeight;
			vecNear.vis(pt1,4);		
		}
		
		Point3d pt4 = plShape.closestPointTo(pt3);		pt4.vis(4);		pt3.vis(3);

		if ((pt3 - pt4).length()<dTextHeight)
			bDrawLeader = false;
			
		if (bDrawLeader && bHasBound)
			pt3 = ppBound.closestPointTo(pt2);
			
			
			
		double d13 = (pt1 - pt3).length();
//		vecXG.vis(pt1,1);
		pt1.vis(1);pt2.vis(2);pt3.vis(3);	
		
		PLine plLeader(pt1, pt2, pt3);
		if (plLeader.length()<dTextHeight)
			bDrawLeader = false;
		else if (ppBound.pointInProfile(pt1)!=_kPointOutsideProfile || 
			ppBound.pointInProfile(pt2)!=_kPointOutsideProfile)
			bDrawLeader = false;
		
		ppBound.vis(2);	plShape.vis(6);
		
		if (bDrawLeader)
		{
			dp.draw(plLeader);	
			
			if (nFaceQuality!=0)
			{ 
				PLine c;
				c.createCircle(pt3, vecZ, dTextHeight * .1);
				c.convertToLineApprox(dEps);
				dp.draw(c);
				dp.color(mapOutline.getInt("fillColor"));
				dp.draw(PlaneProfile(c), _kDrawFilled, mapOutline.getInt("transparency"));
				dp.color(nc);
			}
			
		}

	}
	
// text	
			
	dp.transparency(0);
	dp.draw(text, ptText, vecXRead, vecYRead, flagX, flagY,_kDevice);

// outline
	if (bDrawOutline)
	{
		int transparency = mapOutline.getInt("transparency");
		int color = mapOutline.getInt("color");
		
	// draw on zone override
		if (el.bIsValid())
		{ 
			int zone = mapOutline.getInt("zone");
			dp.elemZone(el, zone, 'I');			
		}

	// draw filled	
		if (transparency>0 && transparency< 100)
		{ 
			int fillColor = mapOutline.getInt("fillColor");	
			dp.color(fillColor);
			dp.draw(pp,_kDrawFilled, transparency);
		}
		dp.color(color);
		dp.draw(pp);
	}
		
//End Display//endregion 

	if (bIsBlockCreationMode)
	{
		_Map.removeAt(kBlockCreationMode, true);
	}
	
	





























#End
#BeginThumbnail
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
94`?ES7264+6UC!`Q!:.,*2.G`JQ10!__V=<_
`






























#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints">
        <int nm="BreakPoint" vl="2425" />
        <int nm="BreakPoint" vl="1209" />
        <int nm="BreakPoint" vl="1205" />
        <int nm="BreakPoint" vl="2098" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-22633 supports hsbMake and hsbShare display, plain text supported" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="9/11/2024 4:49:23 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-22250: Remove the change in 4.3; not needed" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="6/18/2024 9:56:53 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-22250: modify for the format @(DATALINK.f_Package.InternalMapx.TOPPANEL)" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="6/14/2024 2:30:14 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-21005 surfaceQualityStyles will swap to closest corresponding face when applied to shopdrawings in non front views" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="12/21/2023 3:28:41 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20902 version conflict resolved ( HSB-19490 / HSB-20543) supports XRefName if the defining entity is nested in a XRef. XRef-Path purged as prefix from result, i.e. ElementNumber" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="12/12/2023 9:59:27 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20739 leader points towards corresponding face when using SurfaceQualityBottomStyle or SurfaceQualityTopStyle . Color = -1 uses color of quality and can be mapped to specific color using Alias 'SQ'" />
      <int nm="MajorVersion" vl="4" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="11/27/2023 11:43:27 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19490 supports the virtual format 'Quantity' if the tsl has been numbered, the variable will resolve as '0' if it is not numbered." />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="7/20/2023 10:19:58 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19085 supports the virtual format 'Quantity' if the genbeam has been numbered, the variable will resolve as '0' if it is not numbered. Dimstyles which are associated to non linear dimensions are not shown anymore" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="6/1/2023 9:29:50 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19014 assignment to shopdrawviewport in blockspace corrected" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="5/23/2023 10:31:38 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18972 nested selection accesible for block and external references, empty resolving does not show value if variable exists" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="5/15/2023 10:34:04 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18903 hidden xref property will not select nested items of block references. auto format added for blockrefs and massgroups" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="5/5/2023 10:35:29 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18776 assignment to layer 0 (no group assignment) only active during creation or on property change" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="5/4/2023 9:42:37 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="TRU-285 TrussEntity: TrussMark added as default format" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="5/4/2023 8:11:08 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18776 bugfix aligned orientations respect entity alignment" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="5/3/2023 2:43:32 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18776 cloning supports xref entities" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="5/3/2023 1:05:40 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18776 new properties to select xref content and and to control layer assignment, new placement when multiple entities are selected" />
      <int nm="MajorVersion" vl="3" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="5/2/2023 5:35:41 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18736 visible entity can be assigned during insert, multiple insert improved" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="4/20/2023 11:05:34 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18695 catching zero solids when dragging" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="4/19/2023 4:05:19 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18695 new context commands to clone tag and to assign visible reference / layer override" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="4/18/2023 4:18:58 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18681 outline drawn at correct page location on creation" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="4/17/2023 1:58:55 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18357 revision cloud display improved on short texts" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="4/5/2023 2:13:05 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18357 leader and revision cloud display improved" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="3/17/2023 10:35:43 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-19972 boundings improved, new property transparency can create filled opaque background" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="2/15/2023 10:40:26 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-17353 new revision cloud style" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="12/15/2022 3:20:46 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-17353 MetalPartCollectionEntity: Performance imroved, new property for equality distinction, new formats to calculate and display equality based 'Quantity' and 'TotalWeight'" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="12/15/2022 11:49:56 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-17297 Alignments and Scale Properties added" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="12/12/2022 9:57:33 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-15792 new property leader linetype, supports auto reation in modelspace if defined in blockspace with a shopdraw viewport" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="6/24/2022 1:14:36 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-13819  guidelline will be suppressed if location is inside of shape" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="11/16/2021 9:28:00 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-13249 guidelline will be suppressed if linked entity is opening and location is inside of opening" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="9/22/2021 1:54:08 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-12441 - new context command with additional properties to control redrawing of outline of the entity" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="7/1/2021 10:39:22 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-12441 enhanced display, full format variable support" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="6/30/2021 10:48:06 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End