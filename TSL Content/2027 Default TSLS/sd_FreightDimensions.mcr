#Version 8
#BeginDescription
version value="1.9" date="30mar2020" author="thorsten.huck@hsbcad.com"
HSB-7140 base and top layer of package are shown with contact extents
HSB-6960 top layer of package will be displayed if selected
base layer of package will be displayed if selected
item labels prepared (disabled)

This tsl defines hatching and dimensions for the hsbFreight solution. It may only be inserted into the block definition of a multipage
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl defines hatching and dimensions for the hsbFreight solution. It may only be inserted into the block definition of a multipage /// </summary>

/// History
///<version value="1.9" date="30mar2020" author="thorsten.huck@hsbcad.com"> HSB-7140 base and top layer of package are shown with contact extents </version>
///<version value="1.8" date="11mar2020" author="thorsten.huck@hsbcad.com"> HSB-6960 top layer of package will be displayed if selected </version>
///<version value="1.7" date="04feb2020" author="thorsten.huck@hsbcad.com"> base layer of package will be displayed if selected </version>
///<version value="1.6" date="31may16" author="thorsten.huck@hsbCAD.de"> item labels prepared (disabled) </version>
///<version value="1.5" date="15apr16" author="thorsten.huck@hsbCAD.de"> package number suppressed if not dependent from truck </version>
///<version value="1.4" date="24mar16" author="thorsten.huck@hsbCAD.de"> supports dimensions of defining package </version>
///<version value="1.3" date="24mar16" author="thorsten.huck@hsbCAD.de"> supports packages and trucks </version>
///<version value="1.2" date="18mar16" author="thorsten.huck@hsbCAD.de"> debug messages deactivated </version>
///<version value="1.1" date="18sep15" author="thorsten.huck@hsbCAD.de"> Packages are labeled, Package hatching is not overlaying contour of items </version>
///<version value="1.0" date="11sep15" author="thorsten.huck@hsbCAD.de"> initial </version>

// constants
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=projectSpecial().find("debugTsl",0)>-1 || _bOnDebug;
	
// categories
	String sCategoryStereotype = T("|Stereotypes|");
	String sCategoryDisplay= T("|Display|");
	String sCategoryText = T("|Text|");
	
	String sStereotypeExtremeDefault=T("|total|");
	PropString sStereotypeExtremes(nStringIndex++,sStereotypeExtremeDefault,"   " +T("|Extreme|"));
	sStereotypeExtremes.setDescription(T("|Specifies the Stereotype of|") + " "  + T("|extreme dimensions|") + ", "  + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));
	sStereotypeExtremes.setCategory(sCategoryStereotype);	

	String sPropertiesName =T("|Properties|");
	PropString sProperties(nStringIndex++,"Name",sPropertiesName );
	sProperties.setDescription(T("|Defines the properties to be displayed.|") + " " + T("|Separate multiple entries with a semicolon.|"));
	sProperties.setCategory(sCategoryDisplay);	

//// Text properties
	//PropDouble dTxtH(nDoubleIndex++,U(20),T("|Text Height|"));
	//dTxtH.setDescription(T("|0 = byEntity|"));
	//dTxtH.setCategory(sCategoryText);	

	//PropInt nColorBack(nIntIndex++, 0, T("|Background Color|"));	
	//nColorBack.setDescription(T("|Sets the background color of texts, 0 = deactivated|"));	
	//nColorBack.setCategory(sCategoryText);

	//String sStrategies[] = {T("|Disabled|"), T("|X-Axis|"),T("|Y-Axis|"),T("|Polar|")};
	//String sStrategyName=T("|Collision Prevention|");
	//PropString sStrategy(nStringIndex++,sStrategies,sStrategyName);
	//sStrategy.setDescription(T("|Defines the strategy how a potential collision of texts will be resolved.|"));
	//sStrategy.setCategory(sCategoryText);


// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
	// silent/dialog
		String sKey = _kExecuteKey;
		sKey.makeUpper();

		if (sKey.length()>0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
			for(int i=0;i<sEntries.length();i++)
				sEntries[i] = sEntries[i].makeUpper();	
			if (sEntries.find(sKey)>-1)
				setPropValuesFromCatalog(sKey);
			else
				setPropValuesFromCatalog(T("|_LastInserted|"));					
		}		
		showDialog();
				
		_Entity.append(getEntity());
		_Pt0 = getPoint("Select point near tool");
		return;
	}
//end on insert________________________________________________________________________________

// on MapIO
	if (_bOnMapIO)
	{
		int nInd;
		
		if (_Map.hasString(nInd)){sStereotypeExtremes.set(_Map.getString(nInd++));}
		if (_Map.hasString(nInd)){sProperties.set(_Map.getString(nInd++));}		
		//if (_Map.hasString(nInd)){sStrategy.set(_Map.getString(nInd++));}	
		
		//if (_Map.hasString(nInd)){dTxtH.set(_Map.getString(nInd++).atof());}	
		
		//if (_Map.hasString(nInd)){nColorBack.set(_Map.getString(nInd++).atoi());}	



	// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();
		
	// interpret the properties, and fill _Map
		nInd=0;
		_Map.setString(nInd++,sStereotypeExtremes);	
		_Map.setString(nInd++,sProperties);			
		//_Map.setString(nInd++,sStrategy);	
		//_Map.setString(nInd++,dTxtH);		
		//_Map.setString(nInd++,nColorBack);									
		return;
	}

// resolve properties by map
	{
		int nInd;
		String sKey;
		sKey = nInd;	if (_Map.hasString(sKey)){sStereotypeExtremes.set(_Map.getString(sKey)); nInd++;}
		sKey = nInd;	if (_Map.hasString(sKey)){sProperties.set(_Map.getString(sKey)); nInd++;}
		//sKey = nInd;	if (_Map.hasString(sKey)){sStrategy.set(_Map.getString(sKey)); nInd++;}
		//sKey = nInd;	if (_Map.hasString(sKey)){dTxtH.set(_Map.getString(sKey).atof()); nInd++;}
		//sKey = nInd;	if (_Map.hasString(sKey)){nColorBack.set(_Map.getString(sKey).atoi()); nInd++;}	
		
		if(bDebug)reportMessage("\nsStereotypeExtremes" + "= "+sStereotypeExtremes);
		if(bDebug)reportMessage("\nsProperties" + "= "+sProperties);
		//if(bDebug)reportMessage("\nsStrategy" + "= "+sStrategy);
		//if(bDebug)reportMessage("\ndTxtH" + "= "+dTxtH);
		//if(bDebug)reportMessage("\nnColorBack" + "= "+nColorBack);
			
	}

// extract property names
	String sList = sProperties;
	String sPropertyNames[0];
	while (sList.length()>0 || sList.find(";",0)>-1)
	{
		String sToken = sList.token(0);	
		sToken=sToken.trimLeft().trimRight().makeUpper();	
		sPropertyNames.append(sToken);
				
		int x = sList.find(";",0);
		sList.delete(0,x+1);
		sList.trimLeft();	
		if (x==-1)sList = "";	
	}
	
// the defining entity
	Entity entDefine;
	if (_Entity.length()>0)
		entDefine= _Entity[0];

// validate defineing entity
	if (!entDefine.bIsValid()) 
	{
		reportMessage("\n"+scriptName() +": " + T("|No defining entity found. !Instance erased.|"));
		eraseInstance();
		return;
	}

	if (!entDefine.bIsKindOf(TslInst())) 
	{
		reportMessage("\n"+scriptName()+": defining entity is not of type TSL");
		return;	
	}		
	
// collect showset entities
	TslInst tslDefine = (TslInst)entDefine;
	Map mapDefine = tslDefine .map();
	TslInst tslPackages[0];
	int bIsTruck;
	if (mapDefine.getInt("isPackageContainer")) 
	{
		tslPackages.append(tslDefine );
	}
	else if (!mapDefine.getInt("isTruckContainer")) 
	{
		reportMessage("\n"+scriptName()+": defining entity is not a truck container.");
		return;
	}	
	else	
		bIsTruck=true;

// validate defining entity 		
	if (!tslDefine.bIsValid()) 
	{
		reportMessage("\n"+scriptName() +": " + entDefine.typeDxfName() + " " + T("|No valid truck entity found. !Instance erased.|"));
		eraseInstance();
		return;
	}	
	
// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String(scriptName());	
	String sThisStereotype="*";	
	
// Coordinate System
	Vector3d vecX=_XW, vecY=_YW, vecZ=_ZW;
	Point3d ptOrg = tslDefine.ptOrg();

	Plane pnXZ(ptOrg, vecY);
	Vector3d vecZView = vecY;
	
// collect packages which are assigned to this truck
	if (bIsTruck)
	{
		Entity entsTruck[] = tslDefine.entity();
		for (int i=0;i<entsTruck.length();i++)
		{
			Entity ent = entsTruck[i];
			if (ent.bIsKindOf(TslInst()))
			{
				TslInst tsl = (TslInst)ent;
				Map map = tsl.map();
				if (!map.getInt("isPackageContainer"))
					continue;	
				tslPackages.append(tsl);	
			}	
		}	
	}
	if(bDebug)reportMessage("\n"+scriptName() +": Truck " + tslDefine.propString(0) + " has " +tslPackages.length() + " packages attached");				

//// declare a global display to achieve required size
	//Display dp(1);
	//String sThisDimStyle;
	//if (_DimStyles.length()>0)sThisDimStyle=_DimStyles[0];
	//dp.dimStyle(sThisDimStyle);
	//dp.textHeight(dTxtH);

//// declare an array of profiles to avoid text interferences
	//PlaneProfile ppProtect;
	//int nStrategy = sStrategies.find(sStrategy,0);
	
// set text vecs
	Vector3d vecXTxt = _XW;
	Vector3d vecYTxt = _ZW;
				

// collect items which are assigned to the packages
	vecZView = -_YW;
	TslInst tslItems[0];	
	PlaneProfile ppFronts[0],ppSides[0];
	PlaneProfile ppBaseFront,ppBaseSide(CoordSys(_PtW,_XW,_YW,_ZW));
	for (int p=0;p<tslPackages.length();p++)
	{
		TslInst& t = tslPackages[p];
		Entity entsItems[] = t.entity();
		for (int i=0;i<entsItems.length();i++)
		{
			Entity ent = entsItems[i];
			if (ent.bIsKindOf(TslInst()))
			{
				TslInst tsl = (TslInst)ent;
				Map map = tsl.map();
				if (!map.getInt("isFreightItem"))
					continue;	
				if (tslItems.find(tsl)<0)
				{
					tslItems.append(tsl);
					if(bDebug)reportMessage("\nitem " + i + " " + tsl.handle() + " of package " + p + " collected");	
					
				//// add hatch requests to side and front view	
					Body bd = tsl.realBody();

				//// side
					vecZView = -_YW;
					double dD = bd.lengthInDirection(vecZView);
					PlaneProfile ppSide = bd.shadowProfile(Plane(bd.ptCen()+vecZView*.5*dD, vecZView));
					ppSide.shrink(U(3));// dEps did'nt plot the edges of an item
					ppSides.append(ppSide);
	
				//// front
					vecZView = -_XW;
					dD = bd.lengthInDirection(vecZView);
					PlaneProfile ppFront = bd.shadowProfile(Plane(bd.ptCen()+vecZView*.5*dD, vecZView));
					ppFront.shrink(U(3));// dEps
					ppFronts.append(ppFront);
				}
			}	
		}
		
	// append base layer hatching
		Map m = t.subMapX("Hsb_PackageParent");
		double dBaseThickness =m.getDouble("PackageData\\BaseLayerThickness");
		double dX = m.getVector3d("vecX").length();
		double dY = m.getVector3d("vecY").length();
		Body bd = t.realBody();
		
		if (dBaseThickness>0)
		{ 
			PlaneProfile pp;
			Point3d pt = t.ptOrg();
			
			PlaneProfile ppFace = bd.extractContactFaceInPlane(Plane(pt, -_ZW), dEps);
			if (ppFace.area()>pow(dEps,2))
			{ 
				LineSeg segFace = ppFace.extentInDir(_XW);
				dX = abs(_XW.dotProduct(segFace.ptStart()-segFace.ptEnd()));
				dY = abs(_YW.dotProduct(segFace.ptStart()-segFace.ptEnd()));
				pt = segFace.ptMid();
			}
			
		// declare hatch request
			pp.createRectangle(LineSeg(pt-_XW*.5*dX, pt + _XW * .5*dX + _ZW * dBaseThickness), _XW, _ZW);
			DimRequestHatch drSide(strParentKey, pp);
			drSide.addAllowedView(_YW , true); 
			drSide.setStereotype("BaseLayer");	
			drSide.vis(1);
			addDimRequest(drSide); // append to shop draw engine collector	

			
			
		// declare hatch request
			pp.createRectangle(LineSeg(pt- _YW * .5*dY, pt + _YW * .5*dY + _ZW * dBaseThickness), _YW, _ZW);
			DimRequestHatch drFront(strParentKey, pp);
			drFront.addAllowedView(_XW , true); 
			drFront.setStereotype("BaseLayer");	
			drFront.vis(1);
			addDimRequest(drFront); // append to shop draw engine collector				
			
		}
		

	// append top layer hatching
		double dTopThickness =m.getDouble("PackageData\\TopLayerThickness");
		
		if (dTopThickness>0)
		{ 
			PlaneProfile pp;
			
			double dZ = bd.lengthInDirection(vecZ);
			Point3d pt = t.ptOrg() + vecZ * dZ;

			PlaneProfile ppFace = bd.extractContactFaceInPlane(Plane(pt, _ZW), dEps);
			if (ppFace.area()>pow(dEps,2))
			{ 
				LineSeg segFace = ppFace.extentInDir(_XW);
				dX = abs(_XW.dotProduct(segFace.ptStart()-segFace.ptEnd()));
				dY = abs(_YW.dotProduct(segFace.ptStart()-segFace.ptEnd()));
				pt = segFace.ptMid();
			}


		// declare hatch request XZ view
			pp.createRectangle(LineSeg(pt-_XW*.5*dX, pt + _XW * .5*dX - _ZW * dTopThickness), _XW, _ZW);
			DimRequestHatch drSide(strParentKey, pp);
			drSide.addAllowedView(_YW , true); 
			drSide.setStereotype("TopLayer");	
			drSide.vis(1);
			addDimRequest(drSide); // append to shop draw engine collector	

			
			
		// declare hatch request YZ view
			pp.createRectangle(LineSeg(pt- _YW * .5*dY, pt + _YW * .5*dY - _ZW * dTopThickness), _YW, _ZW);
			DimRequestHatch drFront(strParentKey, pp);
			drFront.addAllowedView(_XW , true); 
			drFront.setStereotype("TopLayer");	
			drFront.vis(1);
			addDimRequest(drFront); // append to shop draw engine collector				
			
		}
	}


	
// add side view hatch
	vecZView = -_YW;
	for (int i=0;i<ppSides.length();i++)	
	{
	// Side
		if (tslItems.length()<i)continue;
		PlaneProfile ppSide=ppSides[i];
		Point3d ptOrgThis = ppSide.coordSys().ptOrg(); 
	// subtract any other Side view which is located more up to the Side
		for (int j=0;j<ppSides.length();j++)
		{
			if (j==i)continue;
			Point3d ptOrgOther = ppSides[j].coordSys().ptOrg(); 
			if (vecZView.dotProduct(ptOrgThis-ptOrgOther)<dEps)
				ppSide.subtractProfile(ppSides[j]);	
		}
		if (ppSide.area()<pow(dEps,2))
		{
			if (bDebug)reportMessage("\n	Item " + i + " of package " + tslItems[i].color() + " completely hidden in Side view");
			continue;
		}
		
	// declare hatch request
		DimRequestHatch drSide(strParentKey, ppSide);
		drSide.addAllowedView(vecZView , true); 
		drSide.setStereotype(tslItems[i].color());
		// drSide.vis(i); // visualize for debugging 		
		// set hatch seems not to work in 20.0.115
		////if (_HatchPatterns.find("SOLID")>-1)
		////{
			////Hatch hatch("SOLID",1);
			////dr.setHatch(hatch,1);//tslItems[i].color());
		////}					
		addDimRequest(drSide); // append to shop draw engine collector						
	}

// add front view hatch
	vecZView = -_XW;
	for (int i=0;i<ppFronts.length();i++)	
	{
	// front
		if (tslItems.length()<i)continue;
		PlaneProfile ppFront=ppFronts[i];
		Point3d ptOrgThis = ppFront.coordSys().ptOrg(); 
	// subtract any other front view which is located more up to the front
		for (int j=0;j<ppFronts.length();j++)
		{
			if (j==i)continue;
			Point3d ptOrgOther = ppFronts[j].coordSys().ptOrg(); 
			if (vecZView.dotProduct(ptOrgThis-ptOrgOther)<dEps)
				ppFront.subtractProfile(ppFronts[j]);	
		}
		if (ppFront.area()<pow(dEps,2))
		{
			if (bDebug)reportMessage("\n	Item " + i + " of package " + tslItems[i].color() + " completely hidden in front view");
			continue;
		}
		
	// declare hatch request
		DimRequestHatch drFront(strParentKey, ppFront);
		drFront.addAllowedView(vecZView , true); 
		drFront.setStereotype(tslItems[i].color());
		// drFront.vis(i); // visualize for debugging 		
		// set hatch seems not to work in 20.0.115
		////if (_HatchPatterns.find("SOLID")>-1)
		////{
			////Hatch hatch("SOLID",1);
			////dr.setHatch(hatch,1);//tslItems[i].color());
		////}					
		addDimRequest(drFront); // append to shop draw engine collector						
	}
	
//// add tags
	//vecZView = -vecY;
	//for (int i=0;i<tslItems.length();i++)
	//{
		//TslInst tsl =  tslItems[i];
		//GenBeam gbs[] = tsl.genBeam();
		//Point3d ptLoc = tsl.ptOrg();
		//if (gbs.length()>0)
		//{
		//// collect display data
			//Map mapIO;
			//for (int i=0;i<sPropertyNames.length();i++)
				//mapIO.appendString("PropertyName", sPropertyNames[i]);
			//mapIO.setEntity("Entity", gbs[0]);
			//TslInst().callMapIO("hsbFreight-Item", mapIO);	
			//Map mapTags = mapIO;
			
			//for (int m=mapTags.length()-1;m>=0;m--)
			//{
				//String sTxt = mapTags.getString(m);
				//if(bDebug)reportMessage("\nText " + i + " " + sTxt  + " of îtem found");	
			//// text height						
				//double dThisTxtH = dTxtH;// initialize text height by text height property
				////if (dThisTxtH<=0) dThisTxtH=mapRequest.getDouble("textHeight"); // text height <=0 means use text height of request
				//if (dThisTxtH>0)
					//dp.textHeight(dThisTxtH); // overwrite dimstyle textheight
				//else
				//{
					//dThisTxtH =dp.textHeightForStyle("O",sThisDimStyle);
				//}

			//// define a box around the text
				//double dXTxt = dp.textLengthForStyle(sTxt,sThisDimStyle);
				//double dYTxt = dp.textHeightForStyle("O",sThisDimStyle);
				//double dXFlag=0, dYFlag = 0;
				
			//// scale text dimensions to current
			////reportMessage("\n before x: " + dXTxt + " y: " + dYTxt);
				//if (abs(dYTxt-dThisTxtH)>dEps && dYTxt > 0)
				//{	
					//double f = dThisTxtH/dYTxt;	
					//dYTxt =dThisTxtH;
					//dXTxt *=f;
				//}

				//LineSeg seg(ptLoc-.6*(vecXTxt*dXTxt+vecYTxt*dYTxt),ptLoc+.6*(vecXTxt*dXTxt+vecYTxt*dYTxt));
				//PLine pl; pl.createRectangle(seg, vecXTxt, vecYTxt);
				////pl.transformBy(vecXTxt*dXFlag*.4*dXTxt+vecYTxt*dYFlag*.4*dYTxt);
				
			//// test interference
				//int bDebugInterference = false;
				//if (ppProtect.area()>pow(dEps,2) && nStrategy>0)
				//{
					//Vector3d vec = vecXTxt;
					//if (nStrategy==2)vec = vecYTxt;
					//double dDelta = dThisTxtH*.5;//
					//Point3d ptLocTest=ptLoc;
					//PlaneProfile ppAdd(pl);
					//PlaneProfile ppTest =ppProtect;
					//ppTest.intersectWith(ppAdd);
					//int nCnt;
					//CoordSys csMirr; csMirr.setToMirroring(Plane(seg.ptMid(), vec));
					//CoordSys csRot; csRot.setToRotation(22.5, _ZW, ptLoc);
					//while(ppTest.area()>pow(dEps,2) && nCnt<100)
					//{
					//// for translation strategies mirror location
						//if (nStrategy<3)
						//{
						//// test in positive direction	
							//ppAdd.transformBy(vec*dDelta );
							//ptLocTest.transformBy(vec*dDelta);
							//ppTest=ppProtect;
							//ppTest.intersectWith(ppAdd);
							//if (bDebugInterference ){ Display dpDebug(nCnt);dpDebug.draw(ppAdd);}				
							//if (ppTest.area()<pow(dEps,2)) break;							

						//// test in negative direction	
							//ppAdd.transformBy(csMirr);
							//ptLocTest.transformBy(csMirr);
							//ppTest=ppProtect;
							//ppTest.intersectWith(ppAdd);	
							//if (bDebugInterference ){ Display dpDebug(nCnt);dpDebug.draw(ppAdd);}					
							//if (ppTest.area()<pow(dEps,2)) break;
							
							//ppAdd.transformBy(csMirr);
							//ptLocTest.transformBy(csMirr);
						//}
					//// for polar strategy rotate location
						//else if (nStrategy==3)
						//{
							//int bOk;
							//for (int r=0; r<16;r++)
							//{
								//ppAdd.transformBy(vec*dDelta);
								//ptLocTest.transformBy(vec*dDelta);
								//ppTest=ppProtect;
								//ppTest.intersectWith(ppAdd);	
								//if (bDebug){ Display dpDebug(nCnt);dpDebug.draw(ppAdd);}					
								//if (ppTest.area()<pow(dEps,2)) 
								//{
									//bOk=true;
									//break;	
								//}
								//ppAdd.transformBy(-vec*dDelta);
								//ptLocTest.transformBy(-vec*dDelta);							
								
								//vec.transformBy(csRot);															
							//}	
							//if (bOk)break;
							//dDelta += dThisTxtH*.5;
						//}						
						//nCnt++;
					//}
					
					//ptLoc=ptLocTest;
					//ppProtect.unionWith(ppAdd);
					//if (bDebugInterference ){ Display dpDebug(nCnt);dpDebug.draw(ppAdd, _kDrawFilled);}	
				//}
				//else
					//ppProtect=PlaneProfile(pl);
			
			//// draw filled background
				//if (nColorBack>0)
				//{
					
					//PLine plRec;
					//plRec.createRectangle(LineSeg(ptLoc-.6*(vecXTxt*dXTxt +vecYTxt*dYTxt),ptLoc+.6*(vecXTxt*dXTxt +vecYTxt*dYTxt)), vecXTxt, vecYTxt);	
					////if (bDebug)
					////{							
						////dp.color(nColorBack);
						////dp.draw(PlaneProfile(plRec),_kDrawFilled);
						////dp.color(1);
					////}
					////else
					//{
						
						//if(bDebug)reportMessage("\n"+ scriptName() + "adding hatch in  vecZView " +vecZView );

					//// declare hatch request
						//DimRequestHatch drHatch(strParentKey, PlaneProfile(plRec));
						//drHatch.addAllowedView(vecZView , true); 
						//drHatch.setStereotype(tsl.color());			
						//addDimRequest(drHatch); // append to shop draw engine collector				
						
					//}
				//}
			//// draw the text					
				//if (bDebug)
					//dp.draw(sTxt,ptLoc,vecXTxt , vecYTxt , dXFlag, dYFlag,_kDevice);						
										
				//DimRequestText drt(strParentKey, sTxt ,ptLoc-.5*(vecXTxt*dXTxt-vecYTxt*dYTxt) , vecXTxt , vecYTxt ); 
				//drt.setStereotype("Text");
				//drt.addAllowedView(vecZView  , true);
				//addDimRequest(drt);				
			//}			
		//}
	//}	

// write a label for each package
	if (bIsTruck) // 1.5
		for (int p=0;p<tslPackages.length();p++)
		{	
			CoordSys csPack = tslPackages[p].coordSys();
			DimRequestText drt(strParentKey, "Pak."+(p+1) ,tslPackages[p].ptOrg(), csPack.vecX(), csPack.vecZ()); 
			drt.setStereotype("Text");
			drt.addAllowedView(tslPackages[p].coordSys().vecY() , true);
			addDimRequest(drt);			
	
			DimRequestText drtFront(strParentKey, "Pak."+(p+1) ,tslPackages[p].ptOrg(), -csPack.vecY(), csPack.vecZ()); 
			drtFront.setStereotype("Text");
			drtFront.addAllowedView(tslPackages[p].coordSys().vecX() , true);
			addDimRequest(drtFront);	
		}

	
// add extreme 				
	
// 
// get mapX
// write stacking parent data		
	vecZView = vecY;
	Map mapX=entDefine.subMapX("Hsb_TruckParent");
	if (!bIsTruck)
		mapX=entDefine.subMapX("Hsb_PackageParent");
	if(mapX.getString("MyUid")==tslDefine.handle())
	{
		Point3d ptRef = tslDefine.ptOrg();
		Vector3d vecX1 = mapX.getVector3d("vecX");
		Vector3d vecY1 = mapX.getVector3d("vecY");
		Vector3d vecZ1 = mapX.getVector3d("vecZ");
		
		Point3d ptsDim[] = {ptRef, ptRef+vecX1};
		Vector3d vecXDim = vecX;
		Vector3d vecYDim = vecZ;
		
		
	// create XY requests
		for (int i=0;i<3;i++)
		{
			for (int p=0;p<ptsDim.length();p++)
			{
				DimRequestPoint dr(strParentKey , ptsDim[p], vecXDim , vecYDim );//					
				dr.setStereotype(sStereotypeExtremes);
				dr.addAllowedView(vecZView, true);//bAlsoReverseDirection); //vecView
				if (p==0)	dr.setIsChainDimReferencePoint(true);	
				else			dr.setNodeTextCumm("<>");
				ptsDim[p].vis(i);							
				//dr.vis(ab+i); // visualize for debugging 
				addDimRequest(dr); // append to shop draw engine collector
			}// next p
			if (i==0)
			{
				Point3d pts[] = {ptRef, ptRef+vecZ1};
				vecXDim = vecZ;
				vecYDim = -vecX;	
				ptsDim=pts;				
			}
			else if (i==1)
			{
				Point3d pts[] = {ptRef-.5*vecY1, ptRef+.5*vecY1};
				vecXDim = vecY;
				vecYDim = -vecZ;
				ptsDim=pts;
				vecZView = vecX;					
			}
			
			
			
		}// next i		
		
	}
		
#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$L`9`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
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
76:W]&T<Z7YC-,)&D`!`7`&*U:*`/_]ET
`







#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo">
    <lst nm="TSLINFO">
      <lst nm="TSLINFO" />
    </lst>
  </lst>
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End