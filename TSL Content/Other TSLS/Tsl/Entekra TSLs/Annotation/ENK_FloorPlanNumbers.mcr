#Version 8
#BeginDescription
#Versions
1.2 04/05/2021 Switch PTG[0] and PT0, add prop for arrow length Author: Robert Pol
1.1 04/05/2021 Add leader Author: Robert Pol

1.0 03/05/2021 Pilot version Author: Robert Pol

This tsl will tag elements and openings, you can use any format using @(...)


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <history>
// #Versions
//1.2 04/05/2021 Switch PTG[0] and PT0, add prop for arrow length Author: Robert Pol
//1.1 04/05/2021 Add leader Author: Robert Pol
//1.0 03/05/2021 Pilot version Author: Robert Pol
/// </history>

/// <insert Lang=en>
/// Select entities, select properties or catalog entry and press OK
/// </insert>

/// <summary Lang=en>
/// This tsl displays the specified properties of an entity as tag. 
/// </summary>//endregion


// constants //region
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
	String sDefault =T("|_Default|");
	String sLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
	//endregion

	String sAttributeName=T("|Format|");	
	PropString sAttribute(nStringIndex++, "", sAttributeName);	
	sAttribute.setCategory(category);
	
	String sSelectionModes[] =
	{ 
		T("Wall"),
		T("|Opening|"),
		T("|All|")
	};
	
	String sSelectionModeName=T("|Selection Mode|");	
	PropString sSelectionMode(nStringIndex++, sSelectionModes, sSelectionModeName);	
	sSelectionMode.setCategory(category);
	
	int iAlignments[] =
	{
		-1,
		0,
		1
	};
	
	String sAlignmentsHorizontal[] = 
	{
		T("|Left|"),
		T("|Center|"),
		T("|Right|")
	};

	String sAlignmentsVertical[] = 
	{
		T("|Bottom|"),
		T("|Center|"),
		T("|Top|")
	};
// Display
	category=T("|Display|");
	
	String sDimStyleName=T("|Dimstyle|");	
	PropString sDimStyle(nStringIndex++, _DimStyles, sDimStyleName);
	sDimStyle.setCategory(category);

	String sTextHeightName=T("|Text Height|");	
	PropDouble dTextHeight(nDoubleIndex++, U(0), sTextHeightName);	
	dTextHeight.setCategory(category);
	
	String sArrowSizeName=T("|Arrow Size Percentage|");	
	PropInt iArrowSize(nIntIndex++, 1, sArrowSizeName);	
	iArrowSize.setCategory(category);
	
	String sVerticalOffsetName=T("|Vertical Offset Percentage|");	
	PropInt iVerticalOffset(nIntIndex++, 1, sVerticalOffsetName);	
	iVerticalOffset.setCategory(category);
	
	String sHorizontalOffsetName=T("|Horizontal Offset Percentage|");	
	PropInt iHorizontalOffset(nIntIndex++, 0, sHorizontalOffsetName);	
	iHorizontalOffset.setCategory(category);

	String sColorName=T("|Color|");	
	PropInt nColor(nIntIndex++, 0, sColorName);	
	nColor.setCategory(category);
	
	String sAlignmentHorizontalName=T("|Alignment Horizontal|");	
	PropString sAlignmentHorizontal(nStringIndex++, sAlignmentsHorizontal, sAlignmentHorizontalName);	
	sAlignmentHorizontal.setCategory(category);
	
	String sAlignmentVerticalName=T("|Alignment Vertical|");	
	PropString sAlignmentVertical(nStringIndex++, sAlignmentsVertical, sAlignmentVerticalName);	
	sAlignmentVertical.setCategory(category);


// bOnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
	// silent/dialog
		String sKey = _kExecuteKey;
		sKey.makeUpper();
	
		if (sKey.length()>0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
			for(int i=0;i<sEntries.length();i++)
			{
				sEntries[i] = sEntries[i].makeUpper();	
			}
			
			if (sEntries.find(sKey)>-1)
			{
				setPropValuesFromCatalog(sKey);
				setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
			}
			else
			{
				setPropValuesFromCatalog(sKey);
				setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
			}
		}	
		else	
		{
			showDialog();
			setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
		}
			
	Display dp(nColor);
	double dTextHeightStyle = dp.textHeightForStyle("O",sDimStyle);
	if (dTextHeight>0)
	{
		dTextHeightStyle=dTextHeight;

	}
	
	Entity ents[0];
	if (sSelectionMode == T("Wall"))
	{
		PrEntity ssE(T("|Select entity(s)"), ElementWallSF());
	  	if (ssE.go())
		{
			ents.append(ssE.set());
		}
	}
	else if (sSelectionMode == T("|Opening|"))
	{
		PrEntity ssE(T("|Select entity(s)"), OpeningSF());
	  	if (ssE.go())
		{
			ents.append(ssE.set());
		}		
	}
	else if (sSelectionMode == T("|All|"))
	{
		PrEntity ssE(T("|Select entity(s)"), ElementWallSF());
		ssE.addAllowedClass(OpeningSF());
	  	if (ssE.go())
		{
			ents.append(ssE.set());
		}		
	}
	
	// prepare tsl cloning
		TslInst tslNew;
		Vector3d vecXTsl= _XU;
		Vector3d vecYTsl= _YU;
		GenBeam gbsTsl[] = {};
		Entity entsTsl[1];// = {};
		Point3d ptsTsl[2];//= {};
		int nProps[]={};
		double dProps[]={};
		String sProps[]={};
		Map mapTsl;	
		String sScriptname = scriptName();

		for (int i=0;i<ents.length();i++) 
		{ 
			entsTsl[0]= ents[i];
			ElementWallSF wall = (ElementWallSF)ents[i];
			OpeningSF opening = (OpeningSF)ents[i];
			if (wall.bIsValid())
			{
				ptsTsl[0] = wall.ptArrow();
				ptsTsl[1] = wall.ptArrow() + wall.vecZ() * dTextHeightStyle * iVerticalOffset + wall.vecX() * dTextHeightStyle * iHorizontalOffset;
				vecXTsl = wall.vecX();
				vecYTsl = wall.vecZ();
			}
			else if (opening.bIsValid())
			{
				ptsTsl[0] = opening.coordSys().ptOrg() + opening.coordSys().vecX() * opening.width();
				ptsTsl[1] = opening.coordSys().ptOrg() + opening.coordSys().vecX() * opening.width() * 0.5 - opening.coordSys().vecZ() * dTextHeightStyle * iVerticalOffset - opening.coordSys().vecX() * dTextHeightStyle * iHorizontalOffset;
				vecXTsl = opening.coordSys().vecX();
				vecYTsl = opening.coordSys().vecY();
			}

			
			tslNew.dbCreate(scriptName(),vecXTsl, vecYTsl, gbsTsl, entsTsl, ptsTsl, sLastInserted, true, mapTsl, "", "");
		}
		

		eraseInstance();
		return;
	}	
// end on insert	__________________


// get entity ref
	if (_Entity.length()<1)
	{ 
		eraseInstance();
		return;
	}
	Entity entDefine = _Entity[0];
	assignToGroups(entDefine,'I');
	setDependencyOnEntity(entDefine);
	_ThisInst.setDrawOrderToFront(true);
	
	Map mapProp = entDefine.getAutoPropertyMap();
	
	if (_PtG.length() < 1)
	{
		eraseInstance();
		return;
	}
	Point3d ptGrip = _PtG[0];
	CoordSys cs;

// declare display
	Display dp(nColor);
	if (nColor<0)dp.color(entDefine.color());
	dp.dimStyle(sDimStyle);
	double dFactor = 1;
	double dTextHeightStyle = dp.textHeightForStyle("O",sDimStyle);
	if (dTextHeight>0)
	{
		dFactor=dTextHeight/dTextHeightStyle;
		dTextHeightStyle=dTextHeight;
		dp.textHeight(dTextHeight);
	}
// avoid duplicates
	if (_bOnDbCreated)
	{
		Entity ents[] = Group().collectEntities(true, TslInst(),_kModelSpace);
		for (int i=0;i<ents.length();i++) 
		{ 
			TslInst tsl= (TslInst)ents[i]; 
			if (tsl.bIsValid() && tsl!=_ThisInst && tsl.scriptName()==scriptName())
			{ 
				Entity entsTsl[] = tsl.entity();
			/// duplicate found
				if (entsTsl.find(entDefine)>-1)
				{ 
					reportMessage("\n" + scriptName() + ": " +T("|Duplicate found.|") + " " + T("|Tool will be deleted.|"));
					eraseInstance();
					return;	
				}
			}
			 
		}
	}
	Vector3d leaderVector(_PtG[0] - _Pt0);
	leaderVector.normalize();
	PLine leader(_PtG[0], _Pt0);
	dp.draw(leader);
	PLine arrow(_ZW);
	arrow.addVertex(_Pt0);
	arrow.addVertex(_Pt0 + leaderVector.rotateBy(15, _ZW) * dTextHeightStyle * iArrowSize);
	arrow.addVertex(_Pt0 + leaderVector.rotateBy(- 15, _ZW) * dTextHeightStyle * iArrowSize);
	arrow.close();
	PlaneProfile arrowProfile(arrow);
	dp.draw(arrowProfile, _kDrawFilled);
	dp.draw(entDefine.formatObject(sAttribute),_PtG[0], _XE, _YE,iAlignments[sAlignmentsHorizontal.find(sAlignmentHorizontal)],iAlignments[sAlignmentsVertical.find(sAlignmentVertical)], _kDevice);
	


			
	


	


	

	
	
	
	
	



#End
#BeginThumbnail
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
94`?ES7264+6UC!`Q!:.,*2.G`JQ10!__V=<_
`







#End
#BeginMapX

#End