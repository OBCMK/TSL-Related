#Version 8
#BeginDescription
This TSL adds additional dimpoints in dependency of enriched showsets

version  value="1.2" date="16oct12" author="th@hsbCAD.de"> 
bugfixes displaying posnum and name of display extension tsl's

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
/// <summary Lang=en>
/// This TSL adds additional dimpoints in dependency of enriched showsets

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine.
/// It needs to be attached to the ruleset of the multipage style.
/// </insert>


///<version  value="1.2" date="16oct12" author="th@hsbCAD.de"> bugfixes displaying posnum and name of display extension tsl's</version>
///<version  value="1.1" date="31may12" author="th@hsbCAD.de">initial</version>


// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	int bDebug;//=true;
// on insert
	if (_bOnInsert) {
		
		_Entity.append(getEntity());
		_Pt0 = getPoint(T("|Select point|"));
		return;
	}
//end on insert________________________________________________________________________________


// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"StereoExtremes","StereoAssembly", "ShowInView","ShowPosNum"};
	String sCustomMapTypes[] = {"String","String","int", "int"};
	String sNoStereo = "---";
// on MapIO
	String sArShowInView[] = {T("|all Views|"), T("|XY-View|"),T("|XZ-View|"),T("|YZ-View|"), T("|not XY-View|"),T("|not XZ-View|"),T("|not YZ-View|")};	
	String sArShowPosNum[] = {T("|None|"), T("|PosNum|"), T("|Name|"),  T("|PosNum|") +" + " + T("|Name|")};	

	//String sArAssemblyDimMode[] = {T("|Low Detail|"),T("|High Detail|"),T("|Low Detail|") + " " + T("|Assembly|"),T("|High Detail|")+ " " + T("|Assembly|")};

	if (_bOnMapIO)
	{
		// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};

		PropString ShowInView(2,sArShowInView,T("|Show Dimensions in View|"));
		ShowInView.setDescription(T("|Specifies the Views where Assembly Dimensions will be shown.|"));

		PropString StereotypeExtremes(0,"Extremes",T("|Stereotype|") + " " +T("|Extreme Dimensioning|"));
		StereotypeExtremes.setDescription(T("|Specifies the Stereotype for the|") + " "  + T("|Extreme Dimensioning|") + " " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));

		PropString StereotypeAssembly(1,"Assembly",T("|Stereotype|") + " " +T("|Assembly Dimensioning|"));
		StereotypeAssembly.setDescription(T("|Specifies the Stereotype for the|") + " "  + T("|Assembly Dimensioning|") + " " + T("|Stereotype needs to be set in the Layoutdefinition|") + " " + T("|Enter '---' to suppress dimensions|"));

		PropString ShowPosNum(3,sArShowPosNum,T("|Show Description|"));
		ShowPosNum.setDescription(T("|Determines if a PosNum and Name is shown for the assembled part|"));


	// init the stereotypes with the defaults
		if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],"Extremes");
		if(!_Map.hasString(sCustomMapSettings[1]))		_Map.setString(sCustomMapSettings[1],"Assembly");

											
	// find value in _Map, if found, change the property values
		StereotypeExtremes.set(_Map.getString(sCustomMapSettings[0]).trimLeft().trimRight());
		StereotypeAssembly.set(_Map.getString(sCustomMapSettings[1]).trimLeft().trimRight());
		ShowInView.set(sArShowInView[_Map.getString(sCustomMapSettings[2]).atoi()]);
		ShowPosNum.set(sArShowPosNum[_Map.getString(sCustomMapSettings[3]).atoi()]);		
		
		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();
		int nInd;
		// interpret the properties, and fill _Map
																						_Map.setString(sCustomMapSettings[0],StereotypeExtremes.trimLeft().trimRight());
																						_Map.setString(sCustomMapSettings[1],StereotypeAssembly.trimLeft().trimRight());
		nInd = sArShowInView.find(ShowInView,0); 		if (nInd>0)  	_Map.setString(sCustomMapSettings[2],nInd);
		nInd = sArShowPosNum.find(ShowPosNum,0); 		if (nInd>0)  	_Map.setString(sCustomMapSettings[3],nInd);
						
		return;
	}


// declare the map of options
	Map mapOption;
	
// append user defined map settings to the options map
	for (int s = 0;s<sCustomMapSettings.length();s++)	
	{
		for (int i = 0;i<_Map.length();i++)
		{
			if (_Map.keyAt(i).makeUpper()==sCustomMapSettings[s].makeUpper() && _Map.hasString(i))
			{
				if (sCustomMapTypes.length() < s)
					;
				else if (sCustomMapTypes[s] == "int")
					mapOption.setInt(sCustomMapSettings[s],_Map.getString(i).atoi()); 	
				else if (sCustomMapTypes[s] == "double")
					mapOption.setDouble(sCustomMapSettings[s],_Map.getString(i).atof()); 						
				else
					mapOption.setString(sCustomMapSettings[s],_Map.getString(i)); 
			}
		}
	}

// stereotype definition
	String sStereotypeExtremes="*";
	sStereotypeExtremes=mapOption.getString(sCustomMapSettings[0]);
	int bAddExtremes=true;
	if (sStereotypeExtremes==sNoStereo)bAddExtremes=false;

	String sStereotypeAssembly="*";
	sStereotypeAssembly=mapOption.getString(sCustomMapSettings[1]);
	int bAddAssembly=true;
	if (sStereotypeAssembly==sNoStereo)bAddAssembly=false;

// ints
	//T("|all Views|"), T("|XY-View|"),T("|XZ-View|"),T("|YZ-View|"), T("|not XY-View|"),T("|not XZ-View|"),T("|not YZ-View|")};
	int nShowInView = mapOption.getInt(sCustomMapSettings[2]);
	int nArViewXY[] = {0,1,5,6};
	int nArViewXZ[] = {0,2,4,6};
	int nArViewYZ[] = {0,3,4,5};

	int nShowPosNum = mapOption.getInt(sCustomMapSettings[3]);

	
// debug
	if(bDebug)reportMessage("\n"+scriptName() +": " + T("|starting...|")+nShowInView );

// constants
	double dGuidelineOffset = U(5);


// get potential map from entCollector
	Entity entCollector= _Map.getEntity("Generation\\entCollector");
	Map mapEntCollector = entCollector.subMap("subMapShowset");
	if (bDebug)mapEntCollector.writeToDxxFile(_kPathDwg + "\\"+scriptName() + "sub.dxx");

// the defining entity
	Entity entDefine;
	if (_Entity.length()>0)
		entDefine=_Entity[0];
	else
		return;
		
// declare standards
	Vector3d vx,vy,vz;
	Point3d ptOrg;
	
// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = scriptName();

// get the type of the defining entity, one of the following types should become valid
	MassGroup mgDef;
	MetalPartCollectionEnt mceDef;
	TslInst tslDef;
	GenBeam gbDef;
	Body bdDef = entDefine.realBody();
	
// define the main coord sys through the defining entity
	CoordSys csDef;
	if (entDefine.bIsKindOf(GenBeam()))
	{
		gbDef= (GenBeam)entDefine;
		csDef = CoordSys(gbDef.ptCen(),gbDef.coordSys().vecX(),gbDef.coordSys().vecY(),gbDef.coordSys().vecZ());
	}
	else if (entDefine.bIsKindOf(MassGroup ()))
	{
		mgDef= (MassGroup )entDefine;
		csDef = mgDef.coordSys();
	}		
	else if (entDefine.bIsKindOf(MetalPartCollectionEnt ()))
	{
		mceDef= (MetalPartCollectionEnt )entDefine;
		csDef = mceDef.coordSys();
	}			
	else if (entDefine.bIsKindOf(TslInst ()))
	{
		tslDef= (TslInst )entDefine;
		csDef = tslDef.coordSys();
	}	
	else
	{
		reportMessage("\n" + scriptName() + " " + T("|reports an invalid entity type.|"));
		return;	
	}
	vx = 	csDef .vecX();
	vy = 	csDef .vecY();
	vz = 	csDef .vecZ();
	ptOrg = csDef.ptOrg();
	
	if (bDebug)
		reportMessage("\n" + scriptName() + " handle: " + entDefine.handle());



// collect showset entities from the submap of the entCollector and build one united body
	Map mapViewDatas = mapEntCollector.getMap("ShopdrawViewdataShowset\\ViewData[]");
	Map mapViewData = mapViewDatas.getMap(0);
	Map mapHandles = mapViewData.getMap(0);
	Entity entsShowset[0];
	Body bdShowset[0];
	CoordSys csShowset[0];
	Body bdAll;
	
	for(int x=0;x<mapHandles.length();x++)
	{
		if (mapHandles.hasEntity(x))
		{
			Entity ent = mapHandles.getEntity(x);
			Body bd = ent.realBody();
			bdAll.addPart(bd);
			if (entDefine == ent) 
				continue;
			entsShowset.append(ent);
			bdShowset.append(bd);
		}	
	}	

// standard view directions
	Vector3d vxArView[] = {vx,vx,vz};
	Vector3d vyArView[] = {vy,-vz,vy};
	int nArDebugColor[] = {1,3,150};
	
// collect dimSnap and outline pp per view	
	PLine plDimSnap[0];
	PlaneProfile ppOutline[0];
	PlaneProfile ppOutlineDef[0];
	for (int v=0; v<vxArView.length(); v++) 
	{
		Vector3d vxView = vxArView[v];
		Vector3d vyView = vyArView[v];
		Vector3d vzView = vxView.crossProduct(vyView);
		PlaneProfile pp =bdAll.shadowProfile(Plane(bdAll.ptCen(),vzView));

		pp.shrink(-dGuidelineOffset);

		PLine plRings[] =pp.allRings();;
		int bIsOp[] = pp.ringIsOpening();
		PLine plOutline;
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r] && plOutline.area()<plRings[r].area())
				plOutline = plRings[r];	
		plDimSnap.append(plOutline);	
		pp.shrink(dGuidelineOffset);
		ppOutlineDef.append(bdDef.shadowProfile(Plane(bdAll.ptCen(),vzView)));
		ppOutline.append(bdAll.shadowProfile(Plane(bdAll.ptCen(),vzView)));
	}
	
// loop showset Entities
	for (int e=0; e<entsShowset.length(); e++) 
	{
		Entity ent =entsShowset[e];
		CoordSys cs;
		int nPosNum=-1;
		String sName;
		String sArAvailablePropSetNames[0];

		MassGroup mgShow;
		MetalPartCollectionEnt mceShow;
		TslInst tslShow;
		GenBeam gbShow;
		
		Map mapRequests;


	// get name of entity by first property set which contains a string property 'name'	
		for(int i=0;i<sArAvailablePropSetNames.length();i++)
		{	
			Map map = ent.getAttachedPropSetMap(sArAvailablePropSetNames[i]);
			int bOk=false;
			for (int m=0;m<map.length();m++)
				if (map.keyAt(m).makeUpper()=="NAME")
				{
					sName=map.getString(m);
					bOk=true;
					break;
				}
		}// next i
	

	// defining entity is a genBeam		
		if (ent.bIsKindOf(GenBeam()))
		{
			gbShow=(GenBeam)ent;
			cs=gbShow.coordSys();
			nPosNum = gbShow.posnum();
		}
	// massGroup
		else if (ent.bIsKindOf(MassGroup ()))
		{
			mgShow=(MassGroup)ent;
			cs=mgShow.coordSys();
			nPosNum = mgShow.subMapX("hsbPosNum").getInt("POSNUM");
			
		// get all property set names
			sArAvailablePropSetNames = MassGroup().availablePropSetNames();
			
		// get the coordsys of the ecs marker if defined	
			Entity entsMg[]=mgShow.entity();
			for (int e=0; e<entsMg.length();e++)
				if (entsMg[e].bIsKindOf(EcsMarker()))
				{
					EcsMarker ecs = (EcsMarker)entsMg[e];
					cs=ecs.coordSys();
					break;
				}
		}		
	// 	MetalPartCollectionEnt 
		else if (ent.bIsKindOf(MetalPartCollectionEnt ()))
		{
			mceShow=(MetalPartCollectionEnt )ent;
			cs=mceShow.coordSys();
			
		// get all property set names
			sArAvailablePropSetNames = MetalPartCollectionEnt().availablePropSetNames();			
		}	
	// TslInst 		
		else if (ent.bIsKindOf(TslInst ()))
		{
			tslShow=(TslInst)ent;
			cs=tslShow.coordSys();
			nPosNum = tslShow.posnum();
			if (tslShow.bIsValid())
			{
				if(tslShow.map().hasMap("DimRequest[]"))
					mapRequests = tslShow.map().getMap("DimRequest[]");
					
			// consult linked hardware to display name
				HardWrComp hwComps[] = tslShow.hardWrComps();
				if (hwComps.length()>0 && hwComps[0].name().length()>0)
					sName = hwComps[0].name();		
				else if (hwComps.length()>0 && hwComps[0].description().length()>0)
					sName = hwComps[0].description();		
				else if (hwComps.length()>0 && hwComps[0].model().length()>0)
					sName = hwComps[0].model();	
				if (bDebug) reportMessage("\nName assigned from Hardware: " + sName);
			//	Map map = tslShow.map().getMap("DimRequest[]");
			// append requests in case others contribute as well	
			//	for (int m=0; m<map.length();m++)
			//		mapRequests.appendMap(map.keyAt(m), map.getMap(m));
			}
		}
	// not supported sub type	
		else
		{
			reportMessage("\n" + ent.typeDxfName() + " " + T("|is not supported.|"));
			continue;	
		}	

	// print collected entities to the command line	
		if (bDebug)
		{
			reportMessage("\n	Name: " + sName+ "\n	"+entsShowset.length() + " entities collected\n	" +  entsShowset);
		}
				
	// loop views ________________________________________________________________________________________________loop views
		for (int v=0; v<vxArView.length(); v++) 
		{
		// the view	
			Vector3d vxView = vxArView[v];
			Vector3d vyView = vyArView[v];
			Vector3d vzView = vxView.crossProduct(vyView);
			
			
		// validate allowed views for dimensioning
			int bOk;
			// XY
			if (v==0 && (nArViewXY.find(nShowInView)>-1))bOk=true;
			else if (v==1 && (nArViewXZ.find(nShowInView)>-1))bOk=true;
			else if (v==2 && (nArViewYZ.find(nShowInView)>-1))bOk=true;
			if (!bOk)continue;					
			
			Plane pnView (bdAll.ptCen(),vzView);
			LineSeg segDef = ppOutlineDef[v].extentInDir(vxView);
			LineSeg segAll = ppOutline[v].extentInDir(vxView);

			
		// three different dim approaches can apply
			// 1	entity contains a user defined dimRequest, points will be added accordingly		
			// 2	entity is parallel to the view, dimpoints will be added as DimrequestPoint to chain
			// 3	entity is not aligned to view	(not supported yet)
		
		// CASE 1
			if (tslShow.bIsValid() && mapRequests.length()>0)
			{
				for (int e=0; e<mapRequests.length();e++)
				{
					Map mapRequest = mapRequests.getMap(e);
					Vector3d vxDimline, vyDimline, vzDimline;
					Point3d ptDim[0];
					vzDimline= mapRequest.getVector3d("vecZ");
					if (!vzDimline.isParallelTo(vzView))continue;
					vxDimline= mapRequest.getVector3d("vecX");
					vyDimline= mapRequest.getVector3d("vecY");					

				// dimRequestText
					if (mapRequests.keyAt(e).find("Text",0)>-1)
					{
						String sTxt = mapRequest.getString("Text");	
						Point3d ptLoc = mapRequest.getPoint3d("point");
						Vector3d vxChoord=vxDimline+vyDimline; vxChoord.normalize();
						DimRequestText drt(strParentKey, sTxt, ptLoc, vxDimline, vxChoord); 
						drt.addAllowedView(vzView, TRUE); //vecView
						addDimRequest(drt);						
					}
				// dimRequestPoint
					else
					{	
						ptDim= pnView.projectPoints(mapRequest.getPoint3dArray("points"));
						//double dRadius = mapRequest.getDouble("radius");
						String sThisStereotype = mapRequest.getString("Stereotype");
						if (sThisStereotype=="")sThisStereotype ="*";
						
						ptDim.append(segDef .ptStart());
						ptDim.append(segDef .ptEnd());					
						ptDim= Line(_Pt0,vxDimline).orderPoints(ptDim);					
					// loop all points of this request 
						for (int p=0; p<ptDim .length();p++)	
						{
							// snap to outline contour
							Point3d pt = ptDim[p];
							Point3d ptNext[] = plDimSnap[v].intersectPoints(Plane(pt,vxDimline));
							ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
							if (ptNext.length()>0)	pt=ptNext[0];		
							
							DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);	// + sThisStereoType
							dr.setStereotype(sThisStereotype);
							dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
							addDimRequest(dr); // append to shop draw engine collector									
						}
						
					// add posnum if applicable
						if (nShowPosNum>0)
						{
							String sTxt;
						// add posnum to txt	
							if (nShowPosNum==1 || nShowPosNum==3)
							{
								sTxt = nPosNum;
								if (nPosNum<10)sTxt = "00" +sTxt ;
								else if (nPosNum<100)sTxt = "0" +sTxt;
								if(nShowPosNum==3) sTxt+=" ";
							}
						// add name to text	
							if (nShowPosNum>1) 
								sTxt += sName;
						
						// add dimrequesttext
							if(sTxt.length()>0)
							{		
								Point3d ptLoc =cs.ptOrg();
								Vector3d vxChoord=vxView+vyView; vxChoord.normalize();
								DimRequestText drt(strParentKey, sTxt, ptLoc, vxView, vxChoord); 
								drt.addAllowedView(vzView, TRUE); //vecView
								addDimRequest(drt);
							}							
						}// END showPosNum							
					}
					
				} // next e request of requests
				
	
			}
		// END IF CASE 1				
			
		// 2 validate orientation of additional shown entity to be dimensioned as dimRequestPoint
			else if (vxView.isParallelTo(cs.vecX()) || vxView.isParallelTo(cs.vecY()) || vxView.isParallelTo(cs.vecZ()) 
				&& bAddAssembly)
			{
				// draw dim snap in debug
				if (bDebug)
				{
					DimRequestPLine dpl("xxx" , plDimSnap[v],nArDebugColor[v]);
					dpl.addAllowedView(vzView,true);
					addDimRequest(dpl); 
				}
				

				// loop main dim directions XY
				Vector3d vxArDimline[] = {vxView ,vyView};
				for (int xy=0; xy<vxArDimline.length();xy++)	
				{	
					Vector3d vxDimline = vxArDimline[xy];
					Vector3d vyDimline = vxDimline.crossProduct(-vzView);		
										
					Point3d ptDim[] = bdShowset[e].extremeVertices(vxDimline);
					ptDim.append(segDef .ptStart());
					ptDim.append(segDef .ptEnd());
					Line ln(_Pt0,vxDimline);
					ptDim= ln.orderPoints(ln.projectPoints(ptDim));
					
				// swap side in relation to entDefine org					
					if (vyDimline.dotProduct(cs.ptOrg()-ptOrg)<dEps)
					{
						vyDimline*=-1;	
					}

				
				// at least 3 points required
					if (ptDim.length()<3)continue;	
				
				// add dimRequests	
					for (int p=0; p<ptDim .length();p++)	
					{
						// snap to outline contour
						Point3d pt = ptDim[p];
						Point3d ptNext[] = plDimSnap[v].intersectPoints(Plane(pt,vxDimline));
						ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
						if (ptNext.length()>0)	pt=ptNext[0];		
						
						DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);	// + sThisStereoType
						dr.setStereotype(sStereotypeAssembly);
	
						//dr.setNodeTextCumm(s);	
						dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
						//dr.vis(xy); // visualize for debugging 
						addDimRequest(dr); // append to shop draw engine collector									
					}
				}// next xy
				
			// add posnum if applicable
				if (nShowPosNum>0)
				{
					String sTxt;
				// add posnum to txt	
					if (nShowPosNum==1 || nShowPosNum==3)
					{
						sTxt = nPosNum;
						if (nPosNum<10)sTxt = "00" +sTxt ;
						else if (nPosNum<100)sTxt = "0" +sTxt;
						if(nShowPosNum==3) sTxt+=" ";
					}
				// add name to text	
					if (nShowPosNum>1) 
						sTxt += sName;
				
				// add dimrequesttext
					if(sTxt.length()>0)
					{		
						Point3d ptLoc = bdShowset[e].ptCen();
						Vector3d vxChoord=vxView+vyView; vxChoord.normalize();
						DimRequestText drt(strParentKey, sTxt, ptLoc, vxView, vxChoord); 
						drt.addAllowedView(vzView, TRUE); //vecView
						addDimRequest(drt);
					}							
				}// END showPosNum	
			}// END parallel to view	
				
				
			// add extremes
				if (bAddExtremes)
				{
					Point3d ptDim[] = {segAll.ptStart(),segAll.ptEnd()};	
					// loop main dim directions XY
					Vector3d vxArDimline[] = {vxView ,vyView};
					for (int xy=0; xy<vxArDimline.length();xy++)	
					{	
						Vector3d vxDimline = vxArDimline[xy];
						Vector3d vyDimline = vxDimline.crossProduct(-vzView);		
						ptDim = Line(_Pt0,vxDimline).orderPoints(ptDim);
						
					// add dimRequests	
						for (int p=0; p<ptDim .length();p++)	
						{
							// snap to outline contour
							Point3d pt = ptDim[p];
							Point3d ptNext[] = plDimSnap[v].intersectPoints(Plane(pt,vxDimline));
							ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
							if (ptNext.length()>0)	pt=ptNext[0];		
							
							DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);	// + sThisStereoType
							dr.setStereotype(sStereotypeExtremes);
							
						// hide chain values
							if (bDebug && p== ptDim.length()-1)
								dr.setNodeTextCumm("#574");
						// hide chain values	
							else
								dr.setNodeTextCumm(" ");
							
							dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
							addDimRequest(dr); // append to shop draw engine collector									
						}	
					}// next xy				
				}	
				
	
			}// next view v ________________________________________________________________________________________________loop views
	} //next entShowset e	

// debug
	if(bDebug)reportMessage("\n"+scriptName() +": " + T("|...ending!|"));


#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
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
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BF/
M(D2;I'5%R!EC@<\"E1UD171@R,,JRG((]:`'5'+*(8BY!;&`%'4DG`'XFI*@
MO+<75I)`RHZO@,CCY77/*GV(R#]:3V$]M!D=_!(T*?,'E+`(1R"O#`]N""/?
MMFK59UMIBP?9VX5H20%1CM"?/M4#I@!L#CM6C1&]M11O;4***CFGBMX6FGE2
M*)>6=V"J/J33*)****`"BBB@`HHHH`****`"HVAB=MS1(Q/<J*DHH`C^SP?\
M\8_^^11]G@_YXQ_]\BI**`(_L\'_`#QC_P"^11]G@_YXQ_\`?(J2B@"/[/!_
MSQC_`.^11]G@_P">,?\`WR*DHH`C^SP?\\8_^^11]G@_YXQ_]\BI**`(/L<7
M]Z?_`+_O_C1]CB_O3_\`?]_\:GHI60K(@^QQ?WI_^_[_`.-'V.+^]/\`]_W_
M`,:GHHL@LB#['%_>G_[_`+_XT?8XO[T__?\`?_&IZ*+(+(@^QQ?WI_\`O^_^
M-'V.+^]/_P!_W_QJ>BBR"R(/L<7]Z?\`[_O_`(T?8XO[T_\`W_?_`!J>BBR"
MR(/L<7]Z?_O^_P#C1]CB_O3_`/?]_P#&IZ*+(+(@^QQ?WI_^_P"_^-'V.+^]
M/_W_`'_QJ>BBR"R(/L<7]Z?_`+_O_C1]CB_O3_\`?]_\:GHHL@LB#['%_>G_
M`._[_P"-'V.+^]/_`-_W_P`:GHHL@LB#['%_>G_[_O\`XT?8XO[T_P#W_?\`
MQJ>BBR"R(/L<7]Z?_O\`O_C1]CB_O3_]_P!_\:GHHL@LB#['%_>G_P"_[_XT
M?8XO[T__`'_?_&IZ*+(+(S;_`$.TU*W6"X>X,.\,\?GL5D`_A8$\J>XJR+*(
M``-,`.PG?_&K-%'*MQ<JO>Q!]CB_O3_]_P!_\:/L<7]Z?_O^_P#C4]%%D.R(
M/L<7]Z?_`+_O_C1]CB_O3_\`?]_\:GHHL@LB#['%_>G_`._[_P"-5[C2+:[:
M+SFG9(W601M,Q5F4A@2"><$=_KU`(OT4.*8.*?0****8PHHHH`****`"BBB@
M`HHHH`9+((8GE;.U%+''H*\\E^,.C[-UOI][(",@ML4']37HCH'C9#T8$&OD
M:SN###-:2??M7,?/<`D#^6*PKRE%)Q/6RFAAZ\Y1KKT/7;WXS7,F(M.T>))6
M.`\\Q<#\`!_.N@^'?C\^*WNK&[,7VVW);=&-H=<XZ>WZ_A7@SE4AEW3^5*4R
MQVD[%)]NYIGA_4KO0-:AU#2)UDGA^8J5*AE'4'/MQ^-8PJRO=L]3$Y?04/9T
MX)-];W:[:7OZ_P":/KJBL'PCXGM/%OA^'4[7Y2?DEBSDQN.H_P`^M;U=B=U=
M'R\X.$G&6Z"BBBF2%%%%`!13!(C2-&'4NH!90>1GVI]`!44TZ6Z!Y"<%U08!
M/+$*.GN:EJ&YB,T2HI`Q(C<_[+`_TIQM=7$[VT&&\B#[`&+$X08^^1G./I@Y
M_P#KBIHY$EB22,Y1U#*?4&J;6<OVB*4%#Y+NZ#)&[=G.>.,9]^E6;6$V]I#"
M3DQHJ9]<#%7)12T)BY7U)J***S+"BFET5E4LH9N%!/)^E.H`****`"BBB@`H
MHHH`****`"BBB@`HHIH=&=D#J67&Y0>1GIF@!U%%%`$<LJ00O*Y(1%+'`R>/
M:F&ZC$QB`+..,#N<9VY/?'./2GSQF6WDC!P64J"?<56>TE%R949"/-\X`YZ[
M-F/IC)S^E7%1:U(DY+8M12"6))`"`P!`/6GU#:P_9[=8^."3@=!DDX'L,X%3
M5+M?0I7MJ%1SRB"!Y6!*H,D+UQ4E079Q;L28=G\0F^Z1[G\O\\T15V@D[(F'
M3I2U%;E/LZ".02*HVA@<YQQ4M#T8+8****0PHHHH`****`"BBB@`KY7\5^'I
MM(\=ZI:N?):29YXNC!HV8LI_G^5?5%>7?%3P-J.NWEIKFDA&FM83%+``2\P+
M?*%P,<;FZUG5BW'0[LOJPIUTY[,\6FA6*.<.=S,%WGIN^89I8XX+>2SEB7:)
M&97&<^U=OHOPTUVXUZUCU[3)XM-G!65XI4++W'3..0*[ZX^#/A>6W\J)[^!A
M]UTGR5/K@@BN6-&;1[U;,\/2J*VO:VO6YN>#O!^E^%K:2329;KR;Q4=XI9`R
MYQP1QD'!Q7456T^U-CIUM:&5I3!$L?F,,%L#&3BK-=J5D?+5)<TF[W"BBBF0
M0_98_P"]-_W^?_&C[+'_`'IO^_S_`.-3457-+N+E78R=.TV"&XOVS(TKS#?)
MYC!F^1<9(/09P/05H?98_P"]-_W^?_&H[7_CXO?^NP_]%I5JKJ3DY7;[?D1"
M$4K)=R'[+'_>F_[_`#_XT?98_P"]-_W^?_&IJ*CFEW+Y5V(?LL?]Z;_O\_\`
MC1]EC_O3?]_G_P`:FHHYI=PY5V(?LL?]Z;_O\_\`C1]EC_O3?]_G_P`:FHHY
MI=PY5V,S^S8AJZSM+.Y,3!%:5L1@%<[>_/?Z#TJ[]EC_`+TW_?Y_\:'_`./V
M+_KF_P#-:FJI3D[:DQA%7T(?LL?]Z;_O\_\`C1]EC_O3?]_G_P`:FHJ>:7<K
ME78A^RQ_WIO^_P`_^-'V6/\`O3?]_G_QJ:BCFEW#E78A^RQ_WIO^_P`_^-'V
M6/\`O3?]_G_QJ:BCFEW#E78A^RQ_WIO^_P`_^-'V6/\`O3?]_G_QJ:BCFEW#
ME78A^RQ_WIO^_P`_^-'V6/\`O3?]_G_QJ:BCFEW#E78A^RQ_WIO^_P`_^-9^
MG:;%!/?G?,\C7&6D:0AF^12`2,9P#@>PK6JK:_\`'Q>_]=A_Z+2KC.7+)7_J
MY$H1NG8D^RQ_WIO^_P`_^-'V6/\`O3?]_G_QJ:BHYI=R^5=B'[+'_>F_[_/_
M`(T?98_[TW_?Y_\`&IJ*.:7<.5=B'[+'_>F_[_/_`(T?98_[TW_?Y_\`&IJ*
M.:7<.5=B'[+'_>F_[_/_`(UG:OI$5[;)&\]RB"6,D+,W/SK[_7Z'GJ!6O4-U
M_J5_ZZ1_^ABJIU)1FFF1.$7%IH9I\20:;:Q1($18E"JHP`,59J&S_P"/*W_Z
MYK_*IJF?Q,J/PH****DH****`"BBB@`HHHH`*P?%6NOHFFK]G7==W#>7",9P
M>YQW^GJ16]7'^-DN!=:-<6]I-<?9YFD98U)Z%3C@<=*`,Q-%\:WJB:747A+<
MA&N"I'X*,"I+/5=>\-:G;V^NN9[2X;:)"P;:<]0W7OR#5_\`X32__P"A9OO_
M`![_`.)K`\4:Q>:U;VWFZ/=6:0R;B\@)!S^`I@>GT4@^Z/I2T@"BBB@#/\[6
M/^?&Q_\``U__`(U1YVL?\^-C_P"!K_\`QJM"B@#-5]65F*Z?8`L<M_IC\G`'
M_/+T`IWG:Q_SXV/_`(&O_P#&JT**`,_SM8_Y\;'_`,#7_P#C5'G:Q_SXV/\`
MX&O_`/&JT**`,_SM8_Y\;'_P-?\`^-4>=K'_`#XV/_@:_P#\:K0HH`S_`#M8
M_P"?&Q_\#7_^-4>=K'_/C8_^!K__`!JM"B@#-,FK;@WV"PR`0#]L?_XU[4[S
MM8_Y\;'_`,#7_P#C5:%%`&?YVL?\^-C_`.!K_P#QJCSM8_Y\;'_P-?\`^-5H
M44`9_G:Q_P`^-C_X&O\`_&J/.UC_`)\;'_P-?_XU6A10!G^=K'_/C8_^!K__
M`!JCSM8_Y\;'_P`#7_\`C5:%%`&?YVL?\^-C_P"!K_\`QJCSM8_Y\;'_`,#7
M_P#C5:%%`&?YVL?\^-C_`.!K_P#QJFM<ZNC(#8666.!_IC^A/_/+VK2J*;_6
MP?\`70_^@M0!4\[6/^?&Q_\``U__`(U35?5E9BNGV`+'+?Z8_)P!_P`\O0"M
M*B@#/\[6/^?&Q_\``U__`(U1YVL?\^-C_P"!K_\`QJM"B@#/\[6/^?&Q_P#`
MU_\`XU1YVL?\^-C_`.!K_P#QJM"B@#/\[6/^?&Q_\#7_`/C5'G:Q_P`^-C_X
M&O\`_&JT**`,_P`[6/\`GQL?_`U__C5-:XOT*&ZLK583(BDQW3,P)8`$`QC/
M)'>M*JFH_P#'LG_7>'_T8M`"YNX_DBM[?RUX7,Q'';C92^9??\^UO_W_`&_^
M(JS15<R[?F3RON9UK<WQU2XMKF"/R@BRQR1OG:#QM/`R<ACGTK1JM'_R%)_^
MN,?_`*$]6:=1J^BML*"=M6%%%%069=O=7XUVZLYX$:U\M9H9D?E0>-C#`YRK
M$$9]*U*J1_\`(8N?^N$7_H4E6ZF.Q,=@HHHJB@K+UG7[+08XWO/,_>Y"+&N2
M<=?;O6I67K>@V6NVZ1W8<&/)C=&P5)Z^QZ=Z`.>D\2Z]J\9_L32GAAQG[1/C
MI[9X_G6%H>EWWC&:6:^U.7R[=AD-\QR>>!T'2MB+P?K&G`R:/K@9".$<$*1^
MH/Y5GZ/<ZCX+-Q'>:6\L,SKF2.0$*1[C/KWQ3`]*'`Q10.112`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`J*;_6P?]=#_
M`.@M4M13?ZV#_KH?_06H`EHHHH`****`"BBB@`HHHH`*J:C_`,>R?]=X?_1B
MU;JIJ/\`Q[)_UWA_]&+0!;HHHH`SK@D7=P!)Y9,<`!P>[L,<>O3/;-%E(\EP
M#L=(VC)0F4N)!D<C)R,?3G/M4NQ9-1N4=593!'E6&0?F>K*0Q1XV1HNT;1A0
M,#T^E;.22M_6QDHMN_\`6X^BBBL34J1_\ABY_P"N$7_H4E6ZJ1_\ABY_ZX1?
M^A25;I(F.P4444R@KDO&EY<M)8:-;R"(7[[))/09`Q^O-=;6-XBT!-<LT"N8
MKJ$EH)0?NGW]N*`+.C:8NCZ7%8K,\JQYPS`#J<X_6N-U^VN/"6IIK-I>/*;J
M5O.BD`PPZX..W\N*2_U7Q?H<*_;);4QYVK(Q0EOPX)_*FZ1#+XOU"-]8U*&1
M(!N2TB8!C]0!TX]S3`]#C8/&K@8W`'%.I.G2EI`%%%%`!153[)/_`-!&Y_[Y
MC_\`B*/LD_\`T$;G_OF/_P"(H`MT5E:)=7%S_:"7$IE-O>/"C%0#M`4C.`!W
M-:M`!1110`4444`%%%%`!161JEQ<IK&DVL-P\,=PTHDV*I)VIN'W@>XJY]DG
M_P"@C<_]\Q__`!%`%NBJGV2?_H(W/_?,?_Q%9K7T@C22*\N2PEMSLE2/#1R2
M!0W"]QN[@C'(H`W:***`"BBB@`HHHH`*BF_UL'_70_\`H+5+44W^M@_ZZ'_T
M%J`):@^T$R2(D,C;#M)&W&<`]S[BIZKV_P#K[O\`ZZC_`-`6@!_G/_S[2_FO
M^-'G/_S[2_FO^-17>HVEB8UN)@LDAQ'&H+._^ZHR3^`I4U"R=0RW<!4]")!0
M%R3SG_Y]I?S7_&CSG_Y]I?S7_&I`00"#P:6@"+SG_P"?:7\U_P`:/.?_`)]I
M?S7_`!J6B@"+SG_Y]I?S7_&J>I3R"T4BUF/[^'@%/^>B_P"U6C534?\`CV3_
M`*[P_P#HQ:`'I<^;#%+%#(Z2('!&T8!&>YIWGR?\^LWYI_\`%5%I?_()LO\`
MK@G_`*"*MT[KL*WF9=K=2MKUU!-;O'F!&C;&05!;J1P#DGCT&:U*K1_\A2?_
M`*XQ_P#H3U9JZC3>BZ+\B:::7WA1116994C_`.0Q<_\`7"+_`-"DJW52/_D,
M7/\`UPB_]"DJW21,=@HHHIE!4$UY:VS!9[F&(D9`=PN?SJ>L?6_#5CKSP/=F
M56A!"F-@,@XZ\'TH`XLPV>L^.KV/5KL&V0,82)0%(XV@'TP2:;XGTK2-(M[:
MZT6[/VKSL`1S[R."<C'3G'YU9B\/>&I-<N]+S?`VL?F/-YB[`!C.>.,9KGD?
M0&OBK6EZMD6V^<)P7`]2-N/PI@>OV9E-E;F?_7&-?,_WL<_K4]16X1;:(1MN
MC"#:WJ,<&I:0!1110`50T[43?[_W04*BMN5]P^;/RDX&&&.1VR/6H;6RM;^(
M7%W%'-=!V!=U^:%@3\JG^';T!&,XW=\U9TN9Y]/21SN^9PC_`-]`Q"-GOE0#
MGWH`H>'3F36<9_Y"4@Y'^RE;=8GAT8DUG_L)2?\`H*5MT`%%%%`!1110`444
M4`8>JG_BI=`'/WY^W_3(U>N-0\C4([78AWA<9DPS9)'RKCG`&3SP*I:J/^*E
MT`_[<_\`Z*-6[]B;JT@D8I:RLPD8'[[8^5#Z`\G/^R!_%@@&A63J-K;VFG(E
MM!%"K7ENS"-`H)\Z/GCO4BVUMI]];1V44<`EW^9#$@52H'W\#N#M&?\`:^F*
M4\EY)8C[2#M^TVA!9-I#F9=RCU4<`'OZGJ0#?HHHH`****`"BBB@`J*;_6P?
M]=#_`.@M4M13?ZV#_KH?_06H`EJO;_Z^[_ZZC_T!:L57M_\`7W?_`%U'_H"T
M`95[,VF>(/M\UI<SVL]O';B6WA:8PL'<G**"V&W+R!@;!G'%7=,61GO+IXGB
M6YF$B1R##!0BKDCL3MZ>F,@'(K0HH`X>V\=W5U>WJ1:8C0P032+MF^8-&<$/
MQQD8/MN4<GIMVNN3SZQ:67DVQ2:V$[%)B7C!4$;E([DD`9)(!/8BM*'2]/ME
MF6"QMHQ,")0D2CS!Z-QSU/6FII&F1WJWJ:=:+=J,"=8%$@&W;@-C/W>/IQ6,
M8U%NS",*JWE<NT445L;A534?^/9/^N\/_HQ:MU4U'_CV3_KO#_Z,6@`TO_D$
MV7_7!/\`T$5;JII?_()LO^N"?^@BK=`%:/\`Y"D__7&/_P!">K-5H_\`D*3_
M`/7&/_T)ZLU4]_N_(F.WWA1114E%2/\`Y#%S_P!<(O\`T*2K=5(_^0Q<_P#7
M"+_T*2K=)$QV"HV<*U252N),3$4RB?S/>C?[U4$@J17"C<S!1VR<4`>>Z_8Z
MKI>LZF]M&6M]0!4N!G*D@D>QSD4RZMS8^`XK/$;W5Q="2148,4';..G0?G27
MNF2:[XUO;6ZNA#P6B8C<"@QM`Y].?P-7C\.X0/\`D+I_WZ'_`,51<#N-.B-K
MI=I;L<F*%$)]P!5H&H(5$<$:`YV*%SZX&*D#8XI7'8?R.E,+XXI0U!P1@BE<
M+#);*TG??-:P2/C&YXP35;2[.ZM%D%Q.7!"@*9&DY&<ON;D;N/E'`QQU-:-0
M6UY!=JQA<MMZ@J5..QP1R#V/0]JH1E>'#F36?^PE+VQ_"M;E8GA[_6ZS_P!A
M*3_T%*VZ`"HI[A+=0760YX_=Q,__`*"#4M<_XPO[[3M'2;3VE63S@K&)-S;=
MK?[#]\?PG\.M3.7*KDSERQ<C;@N$G4E%D`'_`#TB9/\`T("I:\OC\1^,Y+CR
MI+:XB4S"4.;4`B/&TQ8P<$-@]2<9YK<MKOQ`G@1KV\NIX=1D1'1_*64J"JG)
M1(@5&2<@JY'J:RC73Z,PAB8RZ,[2BN!EU7Q+NO?(EN0T>D&<)-I^!'.`IP#@
M!BPW``,W.<K\O.G8:EK,OC$VDL<_V`6P<LT.$R40@[M@YW%Q]X],;1C-4JR;
MM8I5XMVLR_JI_P"*FT`?[<_;_IF>]6;RPGN=2BEW9MPH#*9G`&"=V8Q\K[@<
M?-]W&1SBJ^J_\C)H'_72?_T4:TY+V"*ZCMG9A+)]T!"0.N,G&!G!QD\XXK4W
M'0VMO;;O(@BBW=?+0+GZXJKK/_'C'_U]VW_HY*T*P;G3(M.L1Y;LVZYM%Q@`
M`+.N#@#KSR>IH`WJ***`"BBB@`HHHH`*BF_UL'_70_\`H+5+44W^M@_ZZ'_T
M%J`):KV_^ON_^NH_]`6K%5[?_7W?_74?^@+0!8HK"NDAO/%*6E[*WE1VRS6T
M'F%5E<LX<LH^_M`3@Y`W9QW$VFI(TEY%%>3FVAF"0G<'XV*2-S`DX8MR2?3M
M0!KT5@#QAH@N)X#=OF"-Y&E:)@CJAVMM;&&P>.._2KD.NV$VH16*/)YTJ;TS
M$P4_*&QNQC=M(.,YP:A5(OJ0JD'LS3HHHJRPJIJ/_'LG_7>'_P!&+5NJFH_\
M>R?]=X?_`$8M`!I?_()LO^N"?^@BK=5-+_Y!-E_UP3_T$5;H`K1_\A2?_KC'
M_P"A/5FJT?\`R%)_^N,?_H3U9JI[_=^1,=OO"BBBI**D?_(8N?\`KA%_Z%)5
MNJD?_(8N?^N$7_H4E6Z2)CL%95V^VZ<?3^5:M8E^^V]D_#^0IE#U)9@H_&L;
MQ)X=.NS6\B7`A,2E3E-V1G([CWK6C+(.G6ID#/D`X],U',58X8^!75MIU)?K
MY)_^*IR^`6<8&J+_`-^3_P#%5UTT;P_?''KVJ,,Z\J:JXK&K"IBAC0'.U0N?
M7`Q3_,QP16;'>R)P5!JY#.LH!/6I92)U<9ZC\:?NJ+8.HIV2/<5-QV+-5K2P
MM[%6$",,@`EG9S@=!EB2`,G`Z#)]:E>>&.:.%Y8UEESY:%@&?')P.^*JZ==W
M%UO\^!HP`K*2C)USE<-U*X&3T.>,=!J9E'PVNU]9''_(3E/`Q_"M;E8?APYD
MUG@C_B92=?\`=2MR@`HHHH`****`"BBB@##U5?\`BI]`;CAYQTY_U9K3EL+>
M:[CNG5S)'C&)&"G&<94'#8R2,@X/(Y%9FJG_`(J70!@XWS\_]LC5ZXN[B/48
MH4A+1,%R1&QR23GYAPNT#//7/&.X!>K#O+];VS51&R$7%G(,G(*/,NT_7@Y'
M;W&#6O!<0W,>^":.5,D;HV##(ZCBJ&IP0V^GHL,4<:M>6[$(H4$F=,GCO0!J
M4444`%%%%`!1110`5%-_K8/^NA_]!:I:BF_UL'_70_\`H+4`2U7M_P#7W?\`
MUU'_`*`M6*KV_P#K[O\`ZZC_`-`6@!+W3[+4H!!?6EO=0A@XCGB#J&'0X(ZC
MUJ>.-(HUCC14C0!551@`#H`*=10!S=IX,T^TFNI!/=2&>.6,!V4^6LG7:=N>
M`,#)('.!R<Z%KHB6FI+>)>W3;8%@6%RA1448X^7(R>3@\D#L`*U**A4XK9&:
MI06R"BBBK-`JIJ/_`![)_P!=X?\`T8M6ZJ:C_P`>R?\`7>'_`-&+0`:7_P`@
MFR_ZX)_Z"*MU4TO_`)!-E_UP3_T$5;H`K1_\A2?_`*XQ_P#H3U9JM'_R%)_^
MN,?_`*$]6:J>_P!WY$QV^\****DHJ1_\ABY_ZX1?^A25;JI'_P`ABY_ZX1?^
MA25;I(F.P5C7,._49G?[@VX'KP*V:P[Z8C4)$&>,?R%*;=M#2.X_CCT]ZLJ2
MJ_*!6-,9)!R<(.B_UID=Y<0./GW*.S5G8NYO`AA\R`>QJ%[2/DIE#^8_*J\&
MIPS_`"GY']#5E9>1CFIU0]&4)XI(7&Y05/\`$.E0A]C<$CW%;1.1UQ[U6DLH
M77!!4_WE_P`*I3[BY2M'J#QGYAN'Y&KT-Y%+C:X'L>M8UU:3Q`E$+(/XE]/I
M5,2,,'./>JLGJB;M'06D5E+8W1O4A=]Q-X)P#MP2P#9_A`Y7/;![U:TIG;3H
MR^<!G$9/>,,0A_%=IJQ);02RI+)#&\B?=9D!*_0]JJZ;82V6_?,K`JJ[57`R
M,Y<\_>;(S]/QK0@I^'1B36?^PE)_Z"E;=87AHN7UK>H4_P!IR\`YXPN/TQ6[
M0`4444`%%%%`!1110!B:J/\`BI=`/^W/_P"BC5G5-C36B707[`S-YN_[I;&$
M5\\;3D]?X@H[U4U4O_PE/A\`#9NN,G/.?+X_K5ZYT][B_CGWH$4*,%,L,$Y`
MYQA@<'Z?D`)(D46K6_D!5F92)508S&!P6^C``9]6QWK/F&H"Q/V[.W[7:[=^
MW=N\Y=V-O&SIMS\W7/:MN&W@ME*P0QQ*3DA%"@_E6(=1?5K=(!"JRBX@<".3
M>N%D#,"2!AE"G<.V5&23B@#H****`"BBB@`HHHH`*BF_UL'_`%T/_H+5+44W
M^M@_ZZ'_`-!:@"6J]O\`Z^[_`.NH_P#0%JQ5>W_U]W_UU'_H"T`4KF[OY=7-
MA8-;Q>5"DTTL\;2<,S!5"AE_N-SG\*6WO[PSW,$EJDIMW"%H7PSY4,&VMP!R
M1]X]*?=:9))J4=_:WCV\PC\J1=@9)4!)`8=<@DX((QN/K5BRLQ9QR9D>6260
MR22-C+,<#MT```'L!UZTF)HL`Y4$@@XZ'M2UYSIL'BRYOM1N9Y=0A+64H4.2
M$\PX*&),X4]@",@#)Y.!NZ6-1'B6/SAJGDBS59&G(,+/M7A1V((.6.22Q'0"
MLHU;]#&-?FM[K.IHK$\3ZO-HVGPS0RVL.^4HTMT,H@$;N,C<O)*A1SU;OTKD
M)/B%JD:2R/;V*IGH,EK?E\+)N=02P52#E1R>IPK.=:,'9A/$0@[,]*JIJ/\`
MQ[)_UWA_]&+4\$C2V\<C(8V=`Q0]5)'2H-1_X]D_Z[P_^C%K4W#2_P#D$V7_
M`%P3_P!!%6ZJ:7_R";+_`*X)_P"@BK=`&=<G;=7)$FP^5#R`>?G?CCGGIQZT
MMDTQN")HF@.TX1I6DWC(^;)X&/3KSVHGCDEN[I(BH8P18W=/O/GL?Y&I+>U>
MWG&T1F+806"A7)R,9P,'OZ?2MVURV_K9&"3YK_UN7****P-S,N#MOKLB7R_W
M$`W8SGYWXXYYZ<<\\4W3WN&O,3P/;_(V(VG:7>,K\V3P,>G7GM3YXI9K^[CB
M<(S0P`D@'Y=[[N"".F>U.M;%[:\\P.C1LC;L1HF"2,!<#.,9ZGTZ]L];F5G<
MT*Y[53"+J82,<\<)UZ"NAKB=>O98=8NHE8;#MXQ_LBJDF]C:+L5/M3HWR2-M
M[9J>.^1CB48/J.E9/F"CS!3<4P39LL$891U85%]IE@/R2,!]>*RQ+CD'%2_:
MR5PV#QP:7*/F->#6I(^)#D>U3-K3$$!EZ]:YXR#KGFD\P4N2(<S.B75V'\8_
M$U%)>V\W^M09_O+U%87F"E$G(H4$@YF>E6]PES'O3((.&4]4/H?>HK2_AO"X
MC#JR@-AQ@E&SM8>QP?RYP1BEGMV+B>!@LZX'S$[77^Z?S.#V/KR"VP2W6)O(
MB,;`A9$;)*$#[O/89XQQCIQ5DF?X=(,FLX/_`#$I/_04K;K#\.Y\S6<D9_M*
M3H/]E*W*`"BBB@`HHHH`****`,352/\`A)=`&>=\_'_;(UHRWT<5VMNRR$D*
M6<#Y4W$A<GW((XSTYQD9SM5S_P`)+H'(QOGR,?\`3(U=NTB:ZC*1>9=@`KR=
MJCG#-CC')QGGKCO0!//<&(K'&@DF?[J;L<=R3V'O]/6BWMA"6D=O,G?[\A'7
MV`[#V_'DDDK;VZP*3N9Y&QOD8Y+'^@Z\#@9.*FH`****`"BBB@`HHHH`*BF_
MUL'_`%T/_H+5+44W^M@_ZZ'_`-!:@"6J]O\`Z^[_`.NH_P#0%JQ5>W_U]W_U
MU'_H"T`6**H7FJQVMU':)!<7-RZ[_*@0$JN<;B20H&>.3_(TL>JVCJQ=S`4.
MV03*4V-@':2>,X(Z'Z47L)NVY>HI`0P!!!!Y!'>EH&,>-)$*.BLIZAAD4>6F
MYCL7+8W''7'2GT4`%5-1_P"/9/\`KO#_`.C%JW534?\`CV3_`*[P_P#HQ:`#
M2_\`D$V7_7!/_015NJFE_P#()LO^N"?^@BK=`%:/_D*3_P#7&/\`]">K-5H_
M^0I/_P!<8_\`T)ZLU4]_N_(F.WWA1114E%2/_D,7/_7"+_T*2K=5(_\`D,7/
M_7"+_P!"DJW21,=@KSWQ-QK]S@\_)Q_P$5Z%7!>(HG'B&=E0@/MS)GD?*!@>
ME#=BTKF(=X&=K8^E-WGT-+<2-`=@)V_7BJWVESU)QZ4)L+(L>;CBCS*B6XCZ
M.F1[5;MSI<JXE>2(^N>M)RMT!*_4A\RCS*MM9V#OB&]7';)%*FCF3_5S[OHN
M?ZTO:1ZE<C*?F4+)\PK2'ARX/28?BAI?^$:N5P?/BSZ8-+VL.X>SEV/1ZK3V
MV^3SX3Y=P``&[,!_"P[CD_3)Q5FBM"#F_#]WY1U4SV]S&SW\C`"WD8=%!P0N
M",@C(]*V?[1@_N7/_@+)_P#$TK:=8N[.]E;LS'))B4DG\J3^R]/_`.?&V_[\
MK_A0`?VC!_<N?_`63_XFC^T8/[ES_P"`LG_Q-']EZ?\`\^-M_P!^5_PH_LO3
M_P#GQMO^_*_X4`']HP?W+G_P%D_^)H_M&#^Y<_\`@+)_\31_9>G_`//C;?\`
M?E?\*/[+T_\`Y\;;_ORO^%`!_:,']RY_\!9/_B:/[1@_N7/_`("R?_$T?V7I
M_P#SXVW_`'Y7_"C^R]/_`.?&V_[\K_A0!C:K<O/XAT(6L4N[S)@7E@=47,1Z
MD@9Z'`ZGZ9(WK>W2W0X+.[<O(YRSGU/^`P!V`IL5C:0/OAM88WZ;DC`/Z58H
M`****`"BBB@`HHHH`****`"HIO\`6P?]=#_Z"U2U%-_K8/\`KH?_`$%J`):K
MV_\`K[O_`*ZC_P!`6K%5[?\`U]W_`-=1_P"@+0!F7ZZA8:PVHV=@;^*:".":
M&.54E78SE67>0I'[QLY8=![U=TZ"9#<W-P@BDN9!)Y0;=L`55`)Z$_+DX]<9
M(`-7J*`.%M_'5[=27#0Z=')&MM//&JORIC(&UR<`'!!.`<9`Y/3;T[6[N]UA
M;5H(/)-NLK&-R7C)52"W8`EB`O7C/0\:L.FV%L'$%E;1!QM?RXE7</0X'-.2
MQLXKC[1':0)-C'F+&`V,8QGKTK&,)K=F$85%:\BQ1116QN%5-1_X]D_Z[P_^
MC%JW534?^/9/^N\/_HQ:`#2_^039?]<$_P#015NJFE_\@FR_ZX)_Z"*MT`5H
M_P#D*3_]<8__`$)ZLU6C_P"0I/\`]<8__0GJS53W^[\B8[?>%%%%245(_P#D
M,7/_`%PB_P#0I*MU4C_Y#%S_`-<(O_0I*MTD3'8*XC791_;ERD0,DBA2RC@+
M\HZFNWKA_$]Y'8ZJ0JJ9II$X/IM`)/X5%171K!V9D7]GN@+R2[6'.`O'TK`R
MV"<'`ZFM'4==$[M%`J[<[<D<U1M=22TNB/*62#=\P/4BB/,D#LV1^92>971)
MHVF:Q"TFFW`CDZE,]/JO^%8=]I-YIK`7*;5/W7'*G\:(U8R=NH2IR6I#YE*)
M2O0D?2JI++P0:3S/>M"#J)]2EN;&&Y2>42*NR3#D?,.!CZ]:IVVMWD4@#7,[
M+GCYS6*MPZ*0&X/44@D)<<]ZA06Q3F]SWFBBBK)"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"HIO];!_UT/\`Z"U2U%-_K8/^NA_]!:@"
M6J]O_K[O_KJ/_0%JQ5>W_P!?=_\`74?^@+0!++-%!&9)I$C0?Q.P`_.G_2N>
MOI+&#Q7%/JK0I&ELOV*2?`1)2S"3:3P'(\L#OC-2Z590-)=O;-)':"8?9A%*
MRQ@!%R54';MW9XQC.>N:3$[FY16`OC'1//GA-V_[B)Y3(T3!'5#ABK8PW/''
M?I5RUUZPN]1%C$\GG&(2@M&P4Y`.T-C!8!@2/0_6I52+V9*J0>S-.BBBK+"J
MFH_\>R?]=X?_`$8M6ZJ:C_Q[)_UWA_\`1BT`&E_\@FR_ZX)_Z"*MU4TO_D$V
M7_7!/_015N@"M'_R%)_^N,?_`*$]6:K1_P#(4G_ZXQ_^A/5FJGO]WY$QV^\*
M***DHJ1_\ABY_P"N$7_H4E6ZJ1_\ABY_ZX1?^A25;I(F.P5Y)XTF8>+KS+8V
M!`O/0;%/]:];KQ3Q[)CQI?CT\O\`]%K3*,VU@GO)_+MT9CUX'05`7P2,]*VO
M"&NQZ;>-#<*GD2D#>>J'IGZ>M:/C'18F<W]D@#X_>HB\-_M#'>LO:-3Y6C3D
MO#F1S$%W-;2B6"5XY!T9#@UT.F^,)%!@U9/M4!_BVC</J.A%<@')X]*3S,54
MH1ENB(R<=CT1M"TG7(3<:9.(R.R<C/H5[5S.IZ3<:7,4F4A?X9,?*WXUB0W<
MMNX>"5XW_O(Q4_I76Z1XSF\M;;48OM*GCS%QN`]QT-96J4]4[HU3A/=69S1<
MKP<BA9/F'UKMKG0-,UR,7%C)Y)(Y=!\H/H5[&N3O]"U/3)?WML[1@\2QC<I'
MKD=/QK2-6,M.I$J;CJ>]4445H0%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%13?ZV#_KH?_06J6HIO];!_P!=#_Z"U`$M5[?_`%]W_P!=
M1_Z`M6*B-O&79_G!8Y.UV&3C'8^U`$M%1?9T_O2_]_6_QH^SI_>E_P"_K?XT
M`<UIW@>ST\7.+J:3S87AC#*H$"L,$+QDCT!)P..Y)OV6@SV>L+?'5)I84@$"
M6S1KM10%'!ZC)4$XZGZ"M;[.G]Z7_OZW^-'V=/[TO_?UO\:S5**V1DJ,%LB6
MBHOLZ?WI?^_K?XT?9T_O2_\`?UO\:T-26JFH_P#'LG_7>'_T8M3?9T_O2_\`
M?UO\:IZE:QM:*"TV#/#TF<?\M%]Z`)M+_P"039?]<$_]!%6ZA^S1;$0;E5%"
MJJ.R@`?0T?98_P"]-_W^?_&GH+4AA='U2Y"L&VQ1J<'.#E^#5RLRWLHH==N9
MXS(&:",.OF$JYRWS$'N`H&?2M.KJ6OIV7Y$T[VU\_P`PHHHK,LJ1_P#(8N?^
MN$7_`*%)5NJD?_(8N?\`KA%_Z%)5NDB8[!7A_P`0CCQIJ!XX\O\`]%K7N%>)
M?$.)X_&=^S+\LB1LI]1L5?Y@T-V+2N<M%*P<;<9]37H6@3&.SCAEG,@'0L>G
MM["O-(IQ%*K$;@IZ>M=!97=S>7,<$3_9XY&`+C[^/;TK&LF:TG8Z/Q3X>(B;
M4;)/FSF:-1G_`($!_.N'DD5UR#R.OO7K>GHMI:10-(3"%"JSMD_B:X_Q=X7-
MG(^HV,>86RTL:C[GN!Z>M8T*R^%FM6EIS(X[S*DAED$BK%DNQV@#N:ILX#<'
MBGP7'DRA^<@<8]:['L<BW.RU34OL=KIVB1RL#$`]TT;<[CSC/^>U=C9ZND%B
M)+FX#X`.0.F>@]SVKQU;D^<9&/)ZFNHTS5(;N_M8Y)-MO"X?:<_/(/NC\.OU
MKEK0=D=-.HKL]VHHHKK.8****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`*@N6$9A<JY"OSM0L1\I["IZ*`*_VV+^Y/\`]^'_`,*/ML7]R?\`
M[\/_`(58HH`K_;8O[D__`'X?_"C[;%_<G_[\/_A5BB@"O]MB_N3_`/?A_P#"
MC[;%_<G_`._#_P"%6**`*_VV+^Y/_P!^'_PH^VQ?W)_^_#_X58HH`K_;8O[D
M_P#WX?\`PJM>W,<D,:JLH)GA^]$RC_6+W(K1JIJ/_'LG_7>'_P!&+0!;HHHH
M`I-,D%_<2/G:(8AP.Y9P!^9J=)]T@C:-XV(+`-CD#&>A/J*KR*[WUPL>W)BB
MX;H1N?(_$9%+96C6S`[(4W)^\$2@#=VQ@`XZ]:U:C:[W_P"`9)N^G]:EVBBB
MLC4J1_\`(8N?^N$7_H4E6ZJ1_P#(8N?^N$7_`*%)5NDB8[!7EGQ,L?-EEOT!
MW6Q"R<=48`?H<5ZG7`^,UEEGNH`,Q2IM?_OD"L<1+E2?F=%%7;7D>(LQ4]:T
M(+S:5$3OO'\2G&/Q[5B2EHYGC8_,C%3^!Q0DTF0B%LD\`=S6K5T9IV9WBW=S
M>VL::C?[K3`(B0X#GMN/4_2NBT+Q7;-=Q:1=R%C(=L#,.GHA_H:X[3/"]\;=
M;G5[W^SK5A\BL=TKGT5>W^>*Z#2+6QTARVG6S><PP+FZ.Z3'LHX6N"HZ>J6O
MH=<.:Z;T*?C'PE)9O)J%A'FVR3)$HY3W'M_*N'\RO9+75$01Z??W0\Z;(AW$
M;W]L?UKAO%_@^>R>34M/CW6I^:6-1S&?4#T_E6U"M]F9%:C]J)RGF5:M+WR'
M08/W@<@\BLHN1UI4D^=?J*ZFDSE3LSZXHJI_9T']^Y_\"I/_`(JC^SH/[]S_
M`.!4G_Q5,"W153^SH/[]S_X%2?\`Q5']G0?W[G_P*D_^*H`MT54_LZ#^_<_^
M!4G_`,51_9T']^Y_\"I/_BJ`+=%5/[.@_OW/_@5)_P#%4?V=!_?N?_`J3_XJ
M@"W153^SH/[]S_X%2?\`Q5']G0?W[G_P*D_^*H`MT54_LZ#^_<_^!4G_`,51
M_9T']^Y_\"I/_BJ`+=%5/[.@_OW/_@5)_P#%4?V=!_?N?_`J3_XJ@"W153^S
MH/[]S_X%2?\`Q5']G0?W[G_P*D_^*H`MT54_LZ#^_<_^!4G_`,51_9T']^Y_
M\"I/_BJ`+=%5/[.@_OW/_@5)_P#%4?V=!_?N?_`J3_XJ@"W153^SH/[]S_X%
M2?\`Q5']G0?W[G_P*D_^*H`MT54_LZ#^_<_^!4G_`,51_9T']^Y_\"I/_BJ`
M+=%5/[.@_OW/_@5)_P#%4?V=!_?N?_`J3_XJ@"W153^SH/[]S_X%2?\`Q5']
MG0?W[G_P*D_^*H`MT54_LZ#^_<_^!4G_`,51_9T']^Y_\"I/_BJ`+=5-1_X]
MD_Z[P_\`HQ:/[.@_OW/_`(%2?_%4U[&VCV.QN&`=<!KAV&=PQP6QUQ0!=HJ$
MVR,Q):7GGB5A_6C[+'_>F_[_`#_XT]!:C(_^0I/_`-<8_P#T)ZLUF6FCI9:M
M<WT4TF+A0'B9B1D'ALD]>W^3G3JJG+?W7?8F%[>\K!1114%E2/\`Y#%S_P!<
M(O\`T*2K=4(=+BMM5GOX9)%-PH$L98E6(Z,!V/;T_'.;])7ZDQO;4*X/6IV?
M7]1M&R1\KJS#A/W:#']?SKO*\W\127L7C"=VN(18C9F+R_F/R#^+Z\US8S^'
M\SJPWQGD'BJU6QUB54SB0^:"??K^N:I6&K-I[JUK!$)^TKC<P/MG@?E7:^,]
M)\_3I;K8!);L"#CDIGG_`!_"O,6<HY'0BKHR52%F353A.Z.XM=4"W(N[MI;F
M\;A4SO<_0=%'Y5M6::C?W'G3.-/@`X6,AI#]2>!^5<3H6JP63EYOW:XP7"Y+
M5U,6N-=2B/1H/M;_`,3OE8D^I[_05SU(M.R7S-823ZG5:?I=E8.\T0=YG'SS
MS.6<_B>GX5J:;X@L;K4#I0E\Z4)N)5=RJ/1CT%<W9Z5<72,=8O)+AF_Y80DQ
MQ*/3C!;\:UX(++1K-B%@LK5>6QA%_'WKDFUWNSHC=;:',^-?`PM%EU/2D8PC
M+2P#GR_=?;V[5YTCXD7ZU[GH?B./69KB*""X:TC'R7A3$;^PSRWUQ7*>+?`T
M"JVHZ7$%5<M)".W<D>WM750Q#C[E0QK4%+WH'O5%0^?)_P`^LWYI_P#%4>?)
M_P`^LWYI_P#%5Z7*SAYD345#Y\G_`#ZS?FG_`,51Y\G_`#ZS?FG_`,51RL.9
M$U%0^?)_SZS?FG_Q5'GR?\^LWYI_\51RL.9$U%0^?)_SZS?FG_Q5'GR?\^LW
MYI_\51RL.9$U%0^?)_SZS?FG_P`51Y\G_/K-^:?_`!5'*PYD345#Y\G_`#ZS
M?FG_`,51Y\G_`#ZS?FG_`,51RL.9$U%0^?)_SZS?FG_Q5'GR?\^LWYI_\51R
ML.9$U%0^?)_SZS?FG_Q5'GR?\^LWYI_\51RL.9$U%0^?)_SZS?FG_P`51Y\G
M_/K-^:?_`!5'*PYD345#Y\G_`#ZS?FG_`,51Y\G_`#ZS?FG_`,51RL.9$U%0
M^?)_SZS?FG_Q5'GR?\^LWYI_\51RL.9$U%0^?)_SZS?FG_Q5'GR?\^LWYI_\
M51RL.9$U%0^?)_SZS?FG_P`51Y\G_/K-^:?_`!5'*PYD345#Y\G_`#ZS?FG_
M`,51Y\G_`#ZS?FG_`,51RL.9$U%0^?)_SZS?FG_Q5'GR?\^LWYI_\51RL.9$
MU0W7^I7_`*Z1_P#H8H\^3_GUF_-/_BJI:C<W1BCAMK23SI)$VLX!1`&&6;!S
M@>G?\R*A!N2)G)*+-.BBBLRPHHHH`****`"BBB@`KSGQ9]M;6[M8;6!U^3:S
MR8_A7K7HU>=^)[V[77KR*/2UE1`FR3S@"^57/&.`*X<?=4U;O_F=.%^-^ADW
M%M]JLU#E=TL95UZ@-C!_"O$]2@,42MM*NC%)`>Q''\Z]FTZ\NY)[J"[M$@!_
MU.)`Q8]_TK@_'.CFWU&:905CO(_,4#IYB_>'UZ'\ZPPM1QE9G17AS1NCE=),
M`E$DP#X_A(R!^%>A6FN:=96R&65!Z1QC+'_@(YKRBV0/.$9F4>W6O0O##:99
M0L[O#;Q@?.[L%R?<FM\5%;O4PH-[(Z6UO-;UU&;3T&DV8^4SW$>Z9_\`=7HO
MU-:-EH-E9YDN$;4;OJ;B]/F-^&>!^%4I/$R"U4Z193:@>@=/W<2_5VP#^&:R
MY;2^UH[M7U)]A_Y<;`D)C_:;JQKB]YK7W5^/^?WG3IZLZ-?%%O9"=+ZYARK;
M8;6T4R2_BJY_I5G1-;O;E99KVQ6UAW#R4>3,A'JPZ#Z5QM_&UC:I:VU[!H]D
M.#\ZJ2/YD^]5'\:Z7I$`M]/1[Z;`!EDX4'UYY-4J5U[BO?\`KT_,7M+?$['T
MK1117LGFA1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5P_B)F36;A
MELWEX7D.JC[H]37<5Y_XFE==>N$5B!\G3_=%>?F7\)>OZ,ZL)\;]#GV2?[;#
M(M@Y`;)8S*-F>_O61XNA-QHLS@$&W/G#Z#AOTS^5:]S,Y/7M46P7C)#-S')&
M59?4$$&N&A*[OV.R2TL>$228N#(G'S9%;VA-&[&XEC25T(`:?YE0^RC^9K#O
M$$=Y,BC"JQ`J)7900K$`CG!ZU[4H<\;'F*7+(]+G\3Z9;LIN[N69E7Y8(T&T
M?EP/IQ6!J?C6[NI/)TR(P1'A>,L3[`?_`%ZYS2[5+W5+:UD+*DL@5BO7!KWN
MW\/:5X/TJ6;3+*(W$<1?SYQOD)Q_>[#V&*XJL:5"UU=_@=%-SJWL['E=GX"\
M5:THNY8%A67D2W<@4D?3EA^5;.G>%?"^GWJ03WL^M:@C#?!9Q%HU/H2..OJ1
M56SU2_\`%%WYNI7LYBDN-K6\3E(\?0<G\37IMA:P6\"06\20Q`<)&H4?I4UJ
0U2-DW]W]?Y%TZ<'M^)__V;6\
`


#End
