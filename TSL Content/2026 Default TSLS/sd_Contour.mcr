#Version 8
#BeginDescription
version value="2.3" date="25mar19" author="thorsten.huck@hsbcad.com"
offset aligned chainrequests set to 25mm
ECS normalized



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 3
#KeyWords 
#BeginContents
/// History
///<version value="2.3" date="25mar19" author="thorsten.huck@hsbcad.com"> offset aligned chainrequests set to 25mm </version>
///<version value="2.2" date="21nov16" author="thorsten.huck@hsbcad.com"> ECS normalized </version>
///<version  value="2.1" date="02may16" author="thorsten.huck@hsbcad.com"> coordSys will be overruled by ECS if part of massgroup or collection entity </version>
///<version  value="2.0" date="20mar13" author="th@hsbCAD.de"> new property to specify the display set of the defining entity. Default = empty</version>
///<version  value="1.9" date="15mar13" author="th@hsbCAD.de">bugfix tsl dimensioning</version>
///<version  value="1.8" date="16may12" author="th@hsbCAD.de">MetalPartCollectionEntity supported (limited functionality)'</version>
///<version  value="1.7" date="14feb12" author="th@hsbCAD.de">bugfix and new options to specify custom dimrequests by tsl'</version>
/// bugfix drills
/// if a drill is defined by a cylindrical mass element it will override the contour detection 
/// of drills and will use the mass element orientation to specify the dimension
/// support of mapped dimRequests, TSL Authors can specify a custom map to trigger certain dimensions
/// sample:
///
/// 	Map mapRequest;
///	mapRequest.setPoint3dArray("points", Point3d[] points);
///	mapRequest.setVector3d("vecX", Vector3d vecX);
///	mapRequest.setVector3d("vecY", Vector3d vecY);
///	mapRequest.setVector3d("vecZ", Vector3d vecZ);
///	mapRequest.setDouble("radius", double radius);
///	mapRequest.setString("Stereotype", String stereotype);
///	mapRequest.setVector3d("AllowedView", Vector3d vecView);
///	mapRequests.appendMap("DimRequest",mapRequest);
///	_Map.setMap("Dimrequest[]", mapRequest);
///
/// Version 1.6   th@hsbCAD.de   07.10.2011
/// tsl based assemblies added
/// Version 1.5   th@hsbCAD.de   05.10.2011
/// Version 1.4   th@hsbCAD.de   19.08.2011
/// Profile cleanup added
/// Version 1.3   th@hsbCAD.de   03.08.2011
/// bugfix addAngles take 2
/// Version 1.2   th@hsbCAD.de   03.08.2011
/// bugfix addAngles
/// Version 1.1   th@hsbCAD.de   29.07.2011
/// initial beta

	int nDebug=0;// 2 = drill, 3 = Arc
		
// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	int bDebug=true;
// on insert
	if (_bOnInsert) {
		
		_Entity.append(getEntity());
		_Pt0 = getPoint(T("|Select point|"));
		return;
	}
//end on insert________________________________________________________________________________


// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"ChainContentDrill","DiameterUnit","AddExtremes", "AddAngles", "SegmentToArcLength","AssemblyDimMode","TextHeight","DisplayName"};
	String sCustomMapTypes[] = {"int","int","int","int","double","int","double","String"};


// on MapIO
	String sArChainContentDrill[] = {T("|Suppress Circle Detection|"),T("|Chain Dimension|"),T("|Chain Dimension with Diameter|"),T("|Diameter only as Chain Value|"), T("|Diameter at Reference Point of Chain|"),  T("|Individual|") +" " + T("|Diameter at  Reference Point|")};	
	String sArDiameterUnit[] = {T("|DWG Unit|"),"m","cm","mm","in","ft"};		


	String sArAddAngle[] = {T("|Add|"),T("|Add and suppress same angle near by|"),T("|Do not show|")};
	String sArAssemblyDimMode[] = {T("|Low Detail|"),T("|High Detail|"),T("|Low Detail|") + " " + T("|Assembly|"),T("|High Detail|")+ " " + T("|Assembly|")};
	if (_bOnMapIO)
	{
		// define property
		String sArNY[] = {T("|No|"),T("|Yes|")};

		PropString DisplaySetName(5,"",T("|Display Set Name|"));
		DisplaySetName.setDescription(T("|Defines the name of a Display Set to be used to analyse the instance, i.e. 'Detail' if the Displayset named Detail is to be used.|") + " " + T("|Default = empty|"));
		
		PropString ChainContentDrill(0,sArChainContentDrill,T("|Chain Content|") + " " + T("|Drill|"));
		ChainContentDrill.setDescription(T("|Controls the Circle Detection|") + " " +T("|Defines the text content of the chain dimension points|"));		
		PropString DiameterUnit(1,sArDiameterUnit,T("|Diameter Units|"));
		DiameterUnit.setDescription(T("|Sets the unit for any text which displays diameter or radius values|"));
		PropString AddExtremes(2,sArNY,T("|Additional Dimline Extremes|"));
		AddExtremes.setDescription(T("|Adds an additional dimline with the extreme dimpoints of the entity|"));
		PropString AddAngles(3,sArAddAngle,T("|Add Contour Angles|"));
		AddAngles.setDescription(T("|Adds angular dimensions if not 90°|"));
		PropDouble SegmentToArcLength(0,U(5),T("|Segment to Arc Length|"));
		SegmentToArcLength.setDescription(T("|Straight segments which could describe an Arc can be converted to an Arc|") + " " + T("|Sets the maximum length of segment which will be converted if applicable|"));	
		PropString AssemblyDimMode(4,sArAssemblyDimMode,T("|Assembly Dimensioning Mode|"));
		AssemblyDimMode.setDescription(T("|Specifies the level of detailing of the dimensions in an assembly|"));
		PropDouble TextHeight(1,U(150),T("|Text Height|"));
		TextHeight.setDescription(T("|The text height is used to set some offsets|"));
		//PropString NotchDimMode(3,sArNotchDimMode,sCustomMapSettings[3]);// NotchDimMode


	// make sure the offsets are not set to zero when called the first time
		//if(!_Map.hasString(sCustomMapSettings[0]))		_Map.setString(sCustomMapSettings[0],String().formatUnit(U(200),2,0));	
		//if(!_Map.hasString(sCustomMapSettings[2]))		_Map.setString(sCustomMapSettings[2],String().formatUnit(U(800),2,0));
		//if(!_Map.hasString(sCustomMapSettings[3]))		_Map.setString(sCustomMapSettings[3],String().formatUnit(U(1200),2,0));
		if(!_Map.hasString(sCustomMapSettings[4]))		_Map.setString(sCustomMapSettings[4],String().formatUnit(U(5),2,0));

												
	// find value in _Map, if found, change the property values
	
		ChainContentDrill.set(sArChainContentDrill[_Map.getString(sCustomMapSettings[0]).atoi()]);
		DiameterUnit.set(sArDiameterUnit[_Map.getString(sCustomMapSettings[1]).atoi()]);
		AddExtremes.set(sArNY[_Map.getString(sCustomMapSettings[2]).atoi()]);
		AddAngles.set(sArAddAngle[_Map.getString(sCustomMapSettings[3]).atoi()]);
		SegmentToArcLength.set(_Map.getString(sCustomMapSettings[4]).atof());
		AssemblyDimMode.set(sArAssemblyDimMode[_Map.getString(sCustomMapSettings[5]).atoi()]);
		TextHeight.set(_Map.getString(sCustomMapSettings[6]).atof());
		DisplaySetName.set(_Map.getString(sCustomMapSettings[7]));


		
		//offsetBaselineExtremes.set(_Map.getString(sCustomMapSettings[3]).atof());
		//offsetBaselineDrill.set(_Map.getString(sCustomMapSettings[4]).atof());
		//showIndividualDepth.set(sArIndividualDepthWidth[_Map.getString(sCustomMapSettings[0]).atoi()]);
		
		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();

		int nInd;
		// interpret the properties, and fill _Map
		// by checking the index default values will not be written to _Map
													_Map.setString(sCustomMapSettings[0],sArChainContentDrill.find(ChainContentDrill));	
													_Map.setString(sCustomMapSettings[1],sArDiameterUnit.find(DiameterUnit));	
													_Map.setString(sCustomMapSettings[2],sArNY.find(AddExtremes));
													_Map.setString(sCustomMapSettings[3],sArAddAngle.find(AddAngles));
		if (SegmentToArcLength>=0)			_Map.setString(sCustomMapSettings[4],SegmentToArcLength);	
													_Map.setString(sCustomMapSettings[5],sArAssemblyDimMode.find(AssemblyDimMode));
		if (TextHeight>=0)					_Map.setString(sCustomMapSettings[6],TextHeight);	
													_Map.setString(sCustomMapSettings[7],DisplaySetName);
		//if (offsetBaselineExtremes>=0)	_Map.setString(sCustomMapSettings[3],offsetBaselineExtremes);	
		//if (offsetBaselineDrill>=0)		_Map.setString(sCustomMapSettings[4],offsetBaselineDrill);				
		//nInd = sArIndividualDepthWidth.find(showIndividualDepth,0); 		if (nInd>0)  _Map.setString(sCustomMapSettings[0],nInd);
		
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

// properties
	int nChainContentDrill = mapOption.getInt(sCustomMapSettings[0]);
		// 0 = Suppress Circle Detection
		// 1 = Chain Dimension, Radius at drill
		// 2 = Chain Dimension with Diameter
		// 3 = Diameter only
		// 4 = Diameter at  Reference Point
		// 5 = Individual Diameter at  Reference Point
		if (_bOnDebug)nChainContentDrill =1;
	int nDiameterUnit = mapOption.getInt(sCustomMapSettings[1]);
	int bAddExtremes= mapOption.getInt(sCustomMapSettings[2]);
	int nAddAngles= mapOption.getInt(sCustomMapSettings[3]);
		// 0 = Add
		// 1 = Add and suppress same angle near by
		// 2 = Do not show
	int nDimMode= mapOption.getInt(sCustomMapSettings[5]);
		// 0 = low detail
		// 1 = high detail
		// 2 = low detail assemblies    
		// 3 = high detail assemblies
		
	// flag if defining entity contains nested childs
	int bIsAssembly;
	if (nDimMode==2 || nDimMode==3)bIsAssembly=true;
	

		
	double dSegmentToArcLength= mapOption.getDouble(sCustomMapSettings[4]);
	// set the default to 30mm if not specified
	if(!mapOption.hasDouble(sCustomMapSettings[4]))
		dSegmentToArcLength=U(30);
	double dTextHeight = mapOption.getDouble(sCustomMapSettings[6]);
	if(!mapOption.hasDouble(sCustomMapSettings[6]))
		dTextHeight =U(150);
	
	String sDisplaySet = mapOption.getString(sCustomMapSettings[7]);
	
	double dGuidelineOffset = U(5);

	// replace the string 'DWG Unit' by the current unit
	String sUnit=sArDiameterUnit[nDiameterUnit];
	if (nDiameterUnit==0)
	{
		if (U(1,"mm",3)==1)sUnit ="mm";
		else if (U(1,"cm",3)==1)sUnit ="cm";
		else if (U(1,"m",3)==1)sUnit ="m";
		else if (U(25.1,"mm",3)==25)sUnit ="in";	
		else sUnit = "ft";
	}


// set debug values
	if (_bOnDebug)
	{
		nChainContentDrill =0;
		nDiameterUnit=0;
		bAddExtremes=false;
		nAddAngles=0;
		dSegmentToArcLength=U(15);
		nDimMode=3;
		dTextHeight =U(50);
	}
	
		
// validate the entity
	MassGroup mg;
	MetalPartCollectionEnt mce;
	TslInst tsl;
	Entity entThis;
	if (_Entity.length()>0)
	{
		if(_Entity[0].bIsKindOf(TslInst()))
		{
			tsl = (TslInst)_Entity[0];
			entThis=	_Entity[0];
		}
		else if( _Entity[0].bIsKindOf(MassGroup()))
		{ 
			mg = (MassGroup)_Entity[0]; // would be valid if added to a massGroup in the drawing
			entThis=	_Entity[0];
		}	
		else if( _Entity[0].bIsKindOf(MetalPartCollectionEnt ()))
		{ 
			mce = (MetalPartCollectionEnt )_Entity[0]; // would be valid if added to a MetalPartCollectionEnt in the drawing
			entThis=	_Entity[0];
		}		
		/*	
		if (!tsl.bIsValid() && _Entity[0].bIsKindOf(TslInst()))
		{
			tsl= (TslInst)_Entity[0]; // when the shopdraw engine calls this Tsl, the _Entity array contains the tsl	
			entThis=	_Entity[0];
		}
		else if (!mg.bIsValid() && _Entity[0].bIsKindOf(MassGroup()))
		{
			mg= (MassGroup)_Entity[0];; // when the shopdraw engine calls this Tsl, the _Entity array contains the tsl	
			entThis=	_Entity[0];
		}
		*/			
	}

	if (!mg.bIsValid() && !tsl.bIsValid() && !mce.bIsValid() || _Entity.length()==0) {
		reportMessage("\n"+scriptName() +": " + T("|No Entity found!|") + " (" +_Entity[0].typeDxfName()+") "+ T("|Instance erased.|"));
		eraseInstance();
		return;
	}	
	else if (nDebug>0)
	{
		reportMessage("\n"+scriptName() +": " + T("|acts on|") + " " + _Entity[0].typeDxfName());	
	}

// collect entities of this
	Entity ents[0],entTools[0],entShapes[0];

// declare standards
	Vector3d vx,vy,vz;
	Point3d ptOrg;
	
// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String(scriptName());
	Map mapRequests;

// MassGroup collection
	if (mg.bIsValid())
	{
		ptOrg = mg.coordSys().ptOrg();
		vx = mg.coordSys().vecX();
		vy = mg.coordSys().vecY();
		vz = mg.coordSys().vecZ();	
		ents= mg.entity();		
	}
// MetalPartColEnt collection
	else if (mce.bIsValid())
	{
		ptOrg = mce.coordSys().ptOrg();
		vx = mce.coordSys().vecX();
		vy = mce.coordSys().vecY();
		vz = mce.coordSys().vecZ();	
		CollectionDefinition cd(mce.definition());
		ents= cd.entity();		
	}		
// TslInst 
	else if (tsl.bIsValid())
	{
		ptOrg = tsl.ptOrg();
		vx = tsl.coordSys().vecX();
		vy = tsl.coordSys().vecY();
		vz = tsl.coordSys().vecZ();			

	}

// overrule coordSys if ECS is defined
	for(int i=0;i<ents.length();i++)
	{
		Entity ent= ents[i];
		if (ent.bIsKindOf(EcsMarker()))
		{
			EcsMarker ecs=(EcsMarker)ent;
			CoordSys cs = ecs.coordSys();
			vx=cs.vecX(); vx.normalize();
			vy=cs.vecY(); vy.normalize();
			vz=cs.vecZ(); vz.normalize();
			break;
		}
	}	
	
	
	if (!bIsAssembly)
	{
		for (int e=0; e<ents.length();e++)
		{
			Entity ent=ents[e];
			if (ent.realBody().volume()<pow(dEps,3))continue;
			TslInst tsl = (TslInst)ent;
			if (tsl.bIsValid() && tsl.map().hasMap("DimRequest[]"))
			{
				Map map = tsl.map().getMap("DimRequest[]");
				for (int m=0; m<map.length();m++)
				{
					mapRequests.appendMap("DimRequest", map.getMap(m));
				}		
			}

			if ((!tsl.bIsValid() && !ent.bIsKindOf(MassElement())) && !ent.bIsKindOf(MassGroup())) continue;
			int nOperation = mg.operation(ent);
			if (nOperation==_kAOPAdditive)
			{ 
				entShapes.append(ent);
			}
			else if (nOperation==_kAOPSubtractive) 
			{
				entTools.append(ent); 
				
			// store as request	
				MassElement me = (MassElement)ent;
				if (me.bIsValid() && me.shapeType() == _kMSTCylinder)
				{	
					Point3d ptAr[0];
					ptAr.append(me.coordSys().ptOrg());
					Map mapRequest;
					mapRequest.setVector3d("vecX", me.coordSys().vecX());
					mapRequest.setVector3d("vecY", me.coordSys().vecY());
					mapRequest.setVector3d("vecZ", me.coordSys().vecZ());
					mapRequest.setPoint3dArray("points", ptAr);
					mapRequest.setDouble("radius", me.radius());
					mapRequests.appendMap("DimRequest", mapRequest);				
				}
					

				else if (nOperation==_kAOPIntersect) 
					;//strLines.append("operation: "+"_kAOPIntersect"); 
			}
		}
		if (entShapes.length()>1)bIsAssembly=true;
	}
	else if (nDebug>0)// debug
	{
		reportMessage("\n"+scriptName() + " reports " + ents.length() + " entities, is assembly: " + bIsAssembly + " assembly mode: " +sArAssemblyDimMode[nDimMode]);	
		
	}	

// ring collector declaration
	PLine plRings[0];
	int bIsOp[0];
	
// standard view directions
	Vector3d vxArView[] = {vx,vx,vz};
	Vector3d vyArView[] = {vy,-vz,vy};
	int nArDebugColor[] = {1,3,150};

// the body of the entity
	Body bdThis =  entThis.realBody();
	if (nDebug>0)
	{
		reportNotice("\n" + scriptName() + "\nBody volume " + bdThis.volume() + "\nCoordSys: " + vx +"/"+ vy+"/" + vz)	;
		
	}

// for low detail if it as an metalpart assembly which is defined by tsl, rebuild the body to dimension from the collected entities
	Body bdArAssembly[0];
	if (bIsAssembly)
	{
		Body bd;
		for (int e=0; e<ents.length(); e++)	
		{
			bdArAssembly.append(ents[e].realBody());
			bd.addPart(bdArAssembly[bdArAssembly.length()-1]);		
		}
		bdThis = bd;		
	}

// the Entities which intersect with the main body
	// TODO: check if filtering should be done in section tsl
	Entity entArSection[0];
	for (int e=0; e<ents.length(); e++)
		if (ents[e].realBody().hasIntersection(bdThis))
		{
			entArSection.append(ents[e]);
			//reportNotice("\njjj");	
		}


		
// loop views
	for (int v=0; v<vxArView.length(); v++) 
	{
		Vector3d vxView = vxArView[v];
		Vector3d vyView = vyArView[v];
		Vector3d vzView = vxView.crossProduct(vyView);
		Plane pnView (bdThis.ptCen(),vzView);
		Point3d ptDim[0];

	// for entities which have an additional display set stream the body from this set
		if (sDisplaySet!="")
		{
			bdThis =  entThis.realBody(vzView,sDisplaySet);
			if (bdThis.volume()<pow(dEps,3))
			{
				reportMessage("\n" + T("|Warning|") + " " + scriptName() + ": " + T("|No solid found with display set|") + " " + sDisplaySet);
				bdThis = entThis.realBody();	
			}
		}

	// the PP of the view, reconstruct by using joinRing to cleanUp
		PlaneProfile ppThis(CoordSys(bdThis.ptCen(),vxView,vyView,vzView));
		
	// if it as an metalpart assembly which is defined by tsl and option is set to low detail
		// rebuild the shadow by bounding boxes of all collected entities
		if (bIsAssembly && nDimMode==2)
		{
			PlaneProfile ppLowDetail(CoordSys(bdThis.ptCen(),vxView,vyView,vzView));
			for (int e=0; e<bdArAssembly.length(); e++)	
			{
				PlaneProfile pp = bdArAssembly[e].shadowProfile(pnView);
				LineSeg ls = pp.extentInDir(vxView);
				PLine pl;
				pl.createRectangle(ls,vxView,vyView);
				pp = PlaneProfile(pl);
				pp.shrink(-dEps);
				if (ppLowDetail.area()<pow(dEps,2))
					ppLowDetail=pp;
				else
					ppLowDetail.unionWith(pp);	
			}
			ppLowDetail.shrink(dEps);
			ppThis = ppLowDetail;

			plRings = ppThis.allRings();
			if (nDebug>0)
			{
				for (int r=0; r<plRings.length(); r++) 
				{
					EntPLine epl;
					epl.dbCreate(plRings[r]);
					epl.setColor(2);
	
					DimRequestPLine drpl1(strParentKey, plRings[r], r); 
					drpl1.addAllowedView(vzView, TRUE); 
					addDimRequest(drpl1); // append to shop draw engine collector
				}
			}
		}

		if (ppThis.area()<pow(dEps,2))
		{
			ppThis = bdThis.shadowProfile(pnView);
			if (_bOnDebug)
			{
				pnView.vis(v);
				ppThis.vis(v+10);	
			}
		}
		else
		{
			ppThis.unionWith(bdThis.shadowProfile(pnView));
		}
		
		if (_bOnDebug)
		{
			reportNotice("\nppThis.area: " + ppThis.area());		
			//ppThis.vis(v);
		}

	// reconstruct the profile to cleanup points on colinear segments
		plRings =ppThis.allRings();;
		bIsOp = ppThis.ringIsOpening();		
		ppThis = PlaneProfile(CoordSys(bdThis.ptCen(),vxView,vyView,vzView));
	
	
	
		for (int r=0; r<plRings.length(); r++) 
			if (!bIsOp[r])
				ppThis.joinRing(plRings[r],_kAdd);
		for (int r=0; r<plRings.length(); r++) 
			if (bIsOp[r])
				ppThis.joinRing(plRings[r],_kSubtract);

	// get offseted outline
		PlaneProfile ppDimSnap = ppThis;
		ppDimSnap.shrink(-dGuidelineOffset);	
		ppDimSnap.vis(v);	

	// get outer main contour
		plRings =ppDimSnap.allRings();;
		bIsOp = ppDimSnap.ringIsOpening();
		PLine plDimSnap;
		for (int r=0; r<plRings.length(); r++) 
		{
			if (!bIsOp[r] && plDimSnap.area()<plRings[r].area())
				plDimSnap = plRings[r];
		}
		
	// validate the outline, it must have at least 3 vertices
		if (plDimSnap.vertexPoints(true).length()<3)
		{
			reportMessage("\n"+scriptName() + " " + T("|reports no valid contour in view|") + " " + v + " " + vzView);
			continue;
		}

	// get all rings of this and debug main contour
		plRings =ppThis.allRings();;
		bIsOp = ppThis.ringIsOpening();
		LineSeg lsThis = ppThis.extentInDir(vxView);
		//lsThis.vis(3);
		
		PLine plContour;
		for (int r=0; r<plRings.length(); r++) 
		{
			if (!bIsOp[r] && plContour.area()<plRings[r].area())
				plContour= plRings[r];
		}
		Point3d ptContour[] = plContour.vertexPoints(true);
		
		if (nDebug>0)
		{
			for (int r=0; r<plRings.length(); r++) 
			{
				EntPLine epl;
				epl.dbCreate(plRings[r]);
				epl.setColor(4);

				DimRequestPLine drpl1(strParentKey, plRings[r], r); 
				drpl1.addAllowedView(vzView, TRUE); 
				addDimRequest(drpl1); // append to shop draw engine collector
			}
		}

	// collect entities which are alligned parallel to this view
		Entity entArView[0];
		for (int e=0; e<entArSection.length();e++)
		{	
			if (entArSection[e].bIsKindOf(MassGroup()))			
			{
				MassGroup mgSection =(MassGroup)entArSection[e];
			// get the entities of the parent massGroup
				Entity entsParent [] = mgSection.entity();
				for (int f=0; f<entsParent.length();f++)
				{
					Entity ent=entsParent[f];
					int nOperation = mgSection.operation(ent);
					/*
					if (nOperation==_kAOPAdditive && ent.bIsKindOf(MassElement()))
					{
						//reportNotice("\nis entsParent contains " + ent.typeDxfName() + " operation: " + nOperation );
						CoordSys cs = ((MassElement)ent).coordSys();
						if (vxView.isParallelTo(cs.()) || vxView.isParallelTo(cs.vecY()) || vxView.isParallelTo(cs.vecY()))
						{
							entArView.append(entsParent);
							break;// break f	
						}
					}
					*/
					if (nOperation==_kAOPAdditive && ent.bIsKindOf(MassGroup()))
					{
						//reportNotice("\nis entsParent is a massGroup" + ent.typeDxfName() + " operation: " + nOperation );
						MassGroup mgChild =(MassGroup)ent;
						Entity entsChild [] = mgChild.entity();
			
						for (int g=0; g<entsChild.length();g++)
						{
							Entity entChild=entsChild [g];
							int nOperationChild = mgChild.operation(entChild);
							//reportNotice("\nis entsParent contains " + ent.typeDxfName() + " operation: " + nOperation );
							if (nOperationChild==_kAOPAdditive && entChild.bIsKindOf(MassElement()))
							{
								CoordSys cs = ((MassElement)ent).coordSys();
								if (vxView.isParallelTo(cs.vecX()) || vxView.isParallelTo(cs.vecY()) || vxView.isParallelTo(cs.vecY()))
								{
									entArView.append(ent);
									break;// break g
								}
							}
						}	
					}
						
				}// next f	
			}		
		}// next e

		//for (int e=0; e<entArView.length();e++)
		//{	
		//	reportNotice("\n" + entArView[e].typeDxfName() + " " + entArView[e].notes());	
		//}

	// declare a collection of potential drills in this view
		Map mapDrills;
		Point3d ptArDrill[0];
		double dArDrillDiam[0];		
		double dArUniqueDrillDiam[0];	
		int nArQtyUniqueDrill[0];
		PLine plConvRings[0];
		int bConvIsOp[0];
		PLine plAllArcs[0];
		
	// collect arcs from contour
	// process all rings of ppThis
		for (int r=0; r<plRings.length(); r++) 
		{
		// suppress circle/drill detection if flagged	
			if (nChainContentDrill==0 && bIsOp[r]) {continue};
		// debug info
			if(0)
				reportNotice("\nview " + v + " pline: " + r + " has vertices: "+ plRings[r].vertexPoints(true).length() +" is opening " + bIsOp[r]);	
			
			
		// convert source pline
			Map mapIO;
			mapIO.setPLine("pline",plRings[r]);	
			mapIO.setDouble("MaxSegLength",dSegmentToArcLength);
			TslInst().callMapIO("mapIO_GetArcPLine", mapIO);
			PLine pl= mapIO.getPLine("pline");
		
		// store the conversion result
			plConvRings.append(pl);
			bConvIsOp.append(bIsOp[r]);
					
		// get all arcs of the conversion
			Map mapArcsThis = mapIO.getMap("Arc[]");
			for (int a=0;a<mapArcsThis.length();a++)
			{	
				Map mapArc = mapArcsThis .getMap(a);
			// flag if the source pline is an opening	
				mapArc.setInt("isOpening", bIsOp[r]);

				Point3d ptCen =mapArc.getPoint3d("ptCenter");
				Point3d ptChord =mapArc.getPoint3d("ptChord"); 
				PLine plArc = mapArc.getPLine("arc");
				plAllArcs.append(plArc);


			// identify circles
				if (pl.vertexPoints(true).length()<3 && plArc.vertexPoints(true).length()<3)
				{
					mapDrills.appendMap("Drill", mapArc);
					Vector3d vec = vxView+vyView;
					vec.normalize();
					double dL = (Vector3d(ptCen-ptChord ).length());
					ptChord = ptCen+vec*dL;						
					
				// collect drill locations and diameters
					if (bIsOp[r])
					{
						double dDiam = dL*2;
					// debug	
						if(0)
							reportNotice("\n   arc map " + a + " has vertices: "+ pl.vertexPoints(true).length() +" diameter" + dDiam);
					// collect unique drill diameters and qty per detected diameter
						int n = 	dArUniqueDrillDiam.find(dDiam);
						if (n<0)
						{
							dArUniqueDrillDiam.append(dDiam);
							nArQtyUniqueDrill.append(1);
						}
						else
						{
							nArQtyUniqueDrill[n] += 1;
						}
						
						ptArDrill.append(ptCen);
						dArDrillDiam.append(dL*2);		
					}// end if bIsOp
				
	
					
				}// end if identify circles	
				// add radial dimension to contour bulges
					else
					{
						DimRequestRadial drRad(strParentKey,ptCen,ptChord);
						drRad.addAllowedView(vzView, TRUE); //vecView
						addDimRequest(drRad);
						drRad.vis(6);
					}											
			}// next a arcs
		}// next r plRing
	
	
	// reduce drill plines and diamteres if matching entry found in dimrequests
	// store its coordSys to create separate aligned drill dimensions
		for (int e=0; e<mapRequests.length();e++)
		{
			Map mapRequest = mapRequests.getMap(e);
			Vector3d vecX, vecY, vecZ;
			Point3d pts[0];
			vecZ = mapRequest.getVector3d("vecZ");
			pts = pnView.projectPoints(mapRequest.getPoint3dArray("points"));
			//if (pts.length()>0)vecZ.vis(pts[0],2);
			if (!vecZ.isParallelTo(vzView))continue;
			vecX = mapRequest.getVector3d("vecX");
			vecY = mapRequest.getVector3d("vecY");	
			double dRadius = mapRequest.getDouble("radius");
			
			
		// loop all points of this request 
			for (int f=0; f<pts.length();f++)
			{
				Point3d ptCen = pts[f];//-vzView*vzView.dotProduct(ptArDrill[p]-ptCen);
				for(int p=ptArDrill.length()-1;p>=0;p--)
				{
					Point3d pt = ptArDrill[p]-vzView*vzView.dotProduct(ptArDrill[p]-ptCen);				
					if (Vector3d(ptCen-pt).length()<dEps && 
						abs(dArDrillDiam[p]-dRadius*2)<dEps)
						//&&	!(vecX.isParallelTo(vxView)|| vecX.isPerpendicularTo(vxView)))		
					{
					// remove from orthogonal array
						ptArDrill.removeAt(p);
						dArDrillDiam.removeAt(p);
						break;						
					}
				}// next p		
			}	
			
		} // next e request of requests

	// collect linesegments of contour
		LineSeg lsContour[0];
		for (int e=0; e<plConvRings.length();e++)		
			if (!bConvIsOp[e])
			{
				Point3d pt[]=plConvRings[e].vertexPoints(false);
				for (int p=0; p<pt.length()-1;p++)
				{
					lsContour.append(LineSeg(pt[p],pt[p+1]));
					//lsContour[lsContour.length()-1].vis(p);
				}
			}

		
	// create chain dims for aligned requests
		for (int e=0; e<mapRequests.length();e++)
		{
			Map mapRequest = mapRequests.getMap(e);
			Vector3d vecZ = mapRequest.getVector3d("vecZ");
			if (!vecZ.isParallelTo(vzView))continue;			
			Vector3d vecX = mapRequest.getVector3d("vecX");
			Vector3d vecY = mapRequest.getVector3d("vecY");
			String sThisStereoType= mapRequest.getString("Stereotype");
			Point3d pts[0];
			pts = pnView.projectPoints(mapRequest.getPoint3dArray("points"));
			
			
			double dDiameter = mapRequest.getDouble("radius")*2;
			String sDiameter;
			sDiameter.formatUnit(dDiameter/U(1,"mm")/U(1,sUnit), 2,3);
			
		// calc the average location of multiple diameter display		
			Point3d ptAverage;
			ptAverage.setToAverage(pts);
			String sQty;
			if (pts.length()>1)sQty=pts.length() + " x ";
			String sDimTxt = sQty + T("|Ø|") + sDiameter;
			Vector3d vecTextOffsetDirection = _XW+_YW; vecTextOffsetDirection.normalize();

			DimRequestText drTxt(strParentKey,sDimTxt ,ptAverage,_XW, vecTextOffsetDirection);
			drTxt.addAllowedView(vzView, TRUE); //vecView
			addDimRequest(drTxt);
			/*
			for (int p=0;p<pts.length();p++)
			{
				if(nChainContentDrill==1 || nChainContentDrill>3)
				{
					Vector3d vxChord = vxView+vyView;
					vxChord.normalize();
					Point3d ptChord = pts[p]+vxChord*dDiameter/2;
					DimRequestRadial drRad(strParentKey,pts[p],ptChord);
					drRad.addAllowedView(vzView, TRUE); //vecView
					//addDimRequest(drRad);
					drRad.vis(6);
				}
			}
			*/
			
			
			// loop main dim directions XY
			Vector3d vxArDimline[] = {vecX,vecY};
			int nFlipDrill=1;
			for (int xy=0; xy<vxArDimline.length();xy++)	
			{
				Vector3d vxDimline = vxArDimline[xy];
				Vector3d vyDimline = vxDimline.crossProduct(-vzView);	
				LineSeg lsDim;
				Point3d ptDim[0];
				for (int q=0;q<pts.length();q++)
				{			
					Point3d ptInt[] = plContour.intersectPoints(Plane(pts[q],vxDimline));
					
					ptInt = Line(pts[q],vyDimline).orderPoints(ptInt);
					
				// get closest intersection point in perp direction
					for (int p=0; p<ptInt.length();p++)	
					{
						//ptInt[p].vis(p);
						double dOff = vyDimline.dotProduct(ptInt[p]-pts[q]);
						if (dOff>0)
						{
							ptDim.append(ptInt[p]);	
						
							LineSeg lsThis;
						// find closest lineseg and append its vertices	
							double dMax = U(20000);
							for (int l=0; l<lsContour.length();l++)
							{
								
								double d = (ptInt[p]-lsContour[l].closestPointTo(ptInt[p])).length();
								if (d<dMax && !(lsContour[l].ptStart()-lsContour[l].ptEnd()).isPerpendicularTo(vxDimline))
								{
									lsDim= lsContour[l];
									dMax=d;	
								}
							}	
							lsDim.vis(e);
							//ptInt[p].vis(e);			
							break;// break ptInt
						}
					}// next p
				}// next q
				if ((lsDim.ptStart()-lsDim.ptEnd()).length()>dEps)
				{
					ptDim.append(lsDim.ptStart());
					ptDim.append(lsDim.ptEnd());				
				}
				ptDim = Line(_Pt0,vxDimline).orderPoints(ptDim);
				
				
				
			// get closest intersection point in perp direction
				for (int p=0; p<ptDim .length();p++)	
				{
					Point3d pt = ptDim[p];
					DimRequestPoint dr(strParentKey + sThisStereoType , pt, vxDimline, nFlipDrill*vyDimline);	
					dr.setStereotype(sThisStereoType);
					if (p==0)dr.setIsChainDimReferencePoint(true);					
					
					// content builder
					String s = " ";

					// 1 = Chain Dimension or 4 = Diameter only at Reference Point
					if (nChainContentDrill==1 || nChainContentDrill==4)
					{
						if (p==0)	s = " ";
						else			s = "<>"; 
					}
					else if (p>0 && nChainContentDrill==1)	s = "<>";// + "_0";
					// 2 = Chain Dimension with Diameter
					else if(nChainContentDrill==2)
					{
						if (p!=1)	s = " "; 	
						else			s = "<>"+ " " + T("|Ø|") + sDiameter;//+"_1;					
					}
					// 3 = Diameter only
					else if(nChainContentDrill==3 && xy==0)
					{
						if (p!=1)	s = " "; 	
						else			s = T("|Ø|") + sDiameter; 	
									
					}
					/* 4 = Diameter only at Reference Point
					else if(nChainContentDrill==4 || nChainContentDrill==5)
					{
						if(p==0)
						{
							if (pt.length()>1)	s = sQty;
						}
						else
							s =" ";						
					}*/								
							
					dr.setNodeTextCumm(s);	
					dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
					//dr.vis(xy); // visualize for debugging 
					addDimRequest(dr); // append to shop draw engine collector									
				}
				nFlipDrill*=-1;
			}// next xy
			
			
		}// next e request	
		
		
		
		
		

	
	// loop main dim directions XY
		Vector3d vxArDimline[] = {vxView,vyView};
		for (int xy=0; xy<vxArDimline.length();xy++)
		{	
			Vector3d vxDimline = vxArDimline[xy];
			Vector3d vyDimline = vxDimline.crossProduct(-vzView);				
			
		// get extremes
			Point3d ptExtr[] = bdThis.extremeVertices(vxDimline);	
	
		// get a copy of the drill locations and it's diameters
			Point3d ptArDrillXY[0];
			ptArDrillXY = ptArDrill;
			double dArDrillDiamXY[0];
			dArDrillDiamXY = dArDrillDiam;

		// order drills in negative vyDim direction
			for (int a=0;a<ptArDrillXY .length();a++){
				for (int b=0;b<ptArDrillXY .length()-1;b++){
					if (-vyDimline.dotProduct(ptArDrillXY [b]-ptArDrillXY [b+1])<0)
					{
						ptArDrillXY .swap(b,b+1);
						dArDrillDiamXY .swap(b,b+1);	
					}
				}
			}	

		// debug
			if (0 && v==0 && xy==1){
			for (int a=0;a<ptArDrillXY .length();a++){
				Point3d ptCen =ptArDrillXY [a];
				PLine plCirc;
				plCirc.createCircle(ptCen,vzView,dArDrillDiamXY [a]/2);
				EntPLine epl;
				epl.dbCreate(plCirc);
				epl.setColor(a);		
			}}	


		// drills will be dimensioned on the closest edge, collect array for both sides
			Point3d ptArDimSide1[0],ptArDimSide2[0];	
			double dAr1[0], dAr2[0];
			for (int a=0;a<ptArDrillXY.length();a++)
			{	
				Point3d ptCen = ptArDrillXY[a];
			// flip direction, drill dimlines to be placed to the closest edge
				if (vyDimline.dotProduct(ptCen -lsThis.ptMid())<0)
				{
					ptArDimSide2.append(ptCen);
					dAr2.append(dArDrillDiamXY[a]);
				}
				else
				{
					ptArDimSide1.append(ptCen);
					dAr1.append(dArDrillDiamXY[a]);
				}										
			}

		
		// order and compare to avoid doublettes
			Line lnDim(_Pt0,vxDimline);
			
			//ptArDimSide1=lnDim.orderPoints(lnDim.projectPoints(ptArDimSide1));
			//ptArDimSide2=lnDim.orderPoints(lnDim.projectPoints(ptArDimSide2));

			int bDim2Sides=true;
			if (ptArDimSide1.length()==ptArDimSide2.length())
			{
			// get a copy of both point arrays to compare ordered	
				Point3d ptAr1[0], ptAr2[0];
				ptAr1=lnDim.orderPoints(lnDim.projectPoints(ptArDimSide1));
				ptAr2=lnDim.orderPoints(lnDim.projectPoints(ptArDimSide2));
				
				bDim2Sides=false;
				for (int a=0;a<ptAr1.length();a++)
				{
					if (Vector3d(ptAr1[a]-ptAr2[a]).length()>dEps)
					{
						bDim2Sides=true;
						break;		
					}	
				}	
			}
			else if (ptArDimSide1.length()==0)
			{
				//ptArDimSide1=ptArDimSide2;
				bDim2Sides=false;
			}
			
			if(!bDim2Sides)
			{
				ptArDimSide1.append(ptArDimSide2);
				dAr1.append(dAr2);	
			}
			//reportNotice("\nxy" + xy + " set to false");

		
		// loop two sides if flagged
			Point3d ptArDrillThis[0];
			ptArDrillThis=ptArDimSide1;
			double dArThisDiam[0];
			dArThisDiam = dAr1;
			int nFlipDrill=1;	
			for (int b=0;b<2;b++)	
			{				
			// declare a string which holds the qty and diameter	
				String sQty;
				if (ptArDrillThis.length()>0)
				{
					String sArDiams[0];
					int nArQtys[0];
					for (int a=0;a<dArThisDiam.length();a++)
					{						
						String sDiameter;
						sDiameter.formatUnit(dArThisDiam[a]/U(1,"mm")/U(1,sUnit), 2,3);
						int n = sArDiams.find(sDiameter);
						if (n<0)
						{
							sArDiams.append(sDiameter);
							nArQtys.append(1);	
						}	
						else
							nArQtys[n]+=1;
					}
					
					for (int a=0;a<sArDiams.length();a++)
					{
						sQty = sQty +	nArQtys[a] +"x"+T("|Ø|")+sArDiams[a]+" ";
						
					}
					sQty=sQty.trimRight();
				
				}
				
			// add drill dims		
				for (int a=0;a<ptArDrillThis.length();a++)
				{	
					Point3d ptCen = ptArDrillThis[a];
					if (dArThisDiam.length()<a-1){continue;}
					double dThisDiameter = dArThisDiam[a];			
					ptDim = ptExtr;
					ptDim.append(ptCen);
	
				// format the diameter: use this if the shopdraw unit varies from the dwg unit	
					String sDiameter = dThisDiameter;
					if (nDiameterUnit>0)
						sDiameter.formatUnit(dThisDiameter/U(1,"mm")/U(1,sArDiameterUnit[nDiameterUnit]), 2,3);			
					
					ptDim = Line(_Pt0,vxDimline).orderPoints(ptDim);
					for (int p = 0; p < ptDim.length();p++)
					{
					// snap to outline contour
						Point3d pt = ptDim[p];
						Point3d ptNext[] = plDimSnap.intersectPoints(Plane(pt,vxDimline));
						ptNext = Line(pt,-nFlipDrill*vyDimline).orderPoints(ptNext);
						if (ptNext.length()>0)	pt=ptNext[0];						
	
						
						DimRequestPoint dr(strParentKey + "Drill" , pt, vxDimline, nFlipDrill*vyDimline);	
						dr.setStereotype("Drill");
						if (p==0)dr.setIsChainDimReferencePoint(true);					
						
						// content builder
						String s = " ";

						// 1 = Chain Dimension
						if (nChainContentDrill==1)
						{
							if (p==0)	s = " ";
							else			s = "<>"; 
						}
						else if (p>0 && nChainContentDrill==1)	s = "<>";// + "_0";
						// 2 = Chain Dimension with Diameter
						else if(nChainContentDrill==2)
						{
							if (p!=1)	s = " "; 	
							else			s = "<>"+ " " + T("|Ø|") + sDiameter;//+"_1;					
						}
						// 3 = Diameter only
						else if(nChainContentDrill==3 && xy==0)
						{
							if (p!=1)	s = " "; 	
							else			s = T("|Ø|") + sDiameter; 	
										
						}
						// 4 = Diameter only at Reference Point
						else if(nChainContentDrill==4 || nChainContentDrill==5)
						{
							if(p==0)
							{
								if (pt.length()>1)	s = sQty;
							}
							else
								s =" ";						
						}								
								
						dr.setNodeTextCumm(s);
						dr.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
						//dr.vis(xy); // visualize for debugging 
						addDimRequest(dr); // append to shop draw engine collector
	
					}// next p
				}// next a ad drill dims
				dArThisDiam = dAr2;
				ptArDrillThis=ptArDimSide2;
				nFlipDrill*=-1;
				if (!bDim2Sides)break;
			}// next b



	
		// STRAIGHT SEGMENTS	
			ptDim.setLength(0);
		// get the straight segments of each of the conversion plines if it is not an opening
			for (int r=0;r<plConvRings.length();r++)
			{
				PLine pl = plConvRings[r];
				if (!bConvIsOp[r])
				{
					Point3d pts[]=pl.vertexPoints(false);
					for (int a=0;a<pts.length()-1;a++)
					{
						Point3d pt1,pt2,ptMid;
						pt1 = pts[a];
						pt2 = pts[a+1];
						ptMid = (pt1+pt2)/2;
						double dDistAt1 = pl.getDistAtPoint(pt1);
						double dDistBetween = Vector3d(pt1-pt2).length();
						Point3d ptAt = pl.getPointAtDist(dDistAt1 + .1*dDistBetween);
						LineSeg ls(pt1,pt2);
	
						Vector3d vxSeg = pt2-pt1;
						vxSeg.normalize();
					// get the vector pointing outside
						Vector3d vySeg = vxSeg.crossProduct(vzView);
						if (PlaneProfile(pl).pointInProfile(ls.ptMid()+vySeg*dEps) != _kPointOutsideProfile)
							vySeg*=-1;	
							
					// append to main dim 
						if (Vector3d(ls.closestPointTo(ptAt)-ptAt).length()<dEps && vxSeg.isParallelTo(vxDimline))
						{
							int nFlip=1;
							if (!vySeg.isCodirectionalTo(vyDimline)) nFlip*=-1;
							ptDim = ptExtr;
							ptDim.append(pt1);
							ptDim.append(pt2);	
	
							ptDim = Line(_Pt0,vxDimline).orderPoints(ptDim);
							for (int p = 0; p < ptDim.length();p++)
							{
							// snap to outline contour
								Point3d pt = ptDim[p];
								Point3d ptNext[] = plDimSnap.intersectPoints(Plane(pt,vxDimline));
								ptNext = Line(pt,-vyDimline*nFlip).orderPoints(ptNext);
								if (ptNext.length()>0)	pt=ptNext[0];						
								
								DimRequestPoint drContour(strParentKey , pt, nFlip*vxDimline, nFlip*vyDimline);	
								drContour.setStereotype("Contour");
								if (p==0)
								{
									drContour.setIsChainDimReferencePoint(true);	
									drContour.setNodeTextCumm(" ");
								}
								else	drContour.setNodeTextCumm("<>");
								drContour.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView
								//drContour.vis(xy); // visualize for debugging 
								addDimRequest(drContour); // append to shop draw engine collector
							}// next p											
						}// end if append to main
					
					// add aligned chains
						if (!(vxSeg.isParallelTo(vxDimline) || vxSeg.isParallelTo(vyDimline)))
						{
							ptDim.setLength(0);
							ptDim.append(pt1);
							ptDim.append(pt2);							
							
						// suppress aligned dims if start end end is on any arc
							int bOk=true;
							for (int a=0;a<plAllArcs.length();a++)
							{	
								Point3d ptArc[]=plAllArcs[a].vertexPoints(true);
								int n;	
								for (int b=0;b<ptArc.length();b++)
								{
									if (Vector3d(ptArc[b]-ptDim[0]).length()<dEps)
										n++;
									else if (Vector3d(ptArc[b]-ptDim[1]).length()<dEps)
										n++;
								}
								if (n>1) bOk=false;											
							}	
							if (!bOk){continue};
							
							


							DimRequestChain drChain	(strParentKey, vxSeg, vySeg, _kDimPar,_kDimPar); 
							drChain.setStereotype("Contour");
							drChain.setDeltaOnTop(false);
							drChain.setMinimumOffsetFromDimLine(U(25));	
							drChain.addAllowedView(vzView, true);//bAlsoReverseDirection); //vecView				
													
							for (int p=0; p<ptDim.length();p++)
							{
								Point3d pt = ptDim[p];
								Point3d ptNext[] = plDimSnap.intersectPoints(Plane(pt,vxSeg));
								ptNext = Line(pt,-vySeg).orderPoints(ptNext);
								if (ptNext.length()>0)	pt=ptNext[0];	
							
								drChain.addNode(pt);
							}
							drChain.vis(a);
							addDimRequest(drChain); 

						}
					
								
					}// end if bConvIsOp[r]
				}// end is not an opening
			}// next r converted pline

		}// next XY main dim directions_________________________________________________________________________next XY main dim directions
	


	// debug draw outline	
		if (nDebug>0)
		{		
			DimRequestPLine drpl1(strParentKey, plDimSnap , nArDebugColor[v]); 
			drpl1.addAllowedView(vzView, TRUE); 
			drpl1.vis(nArDebugColor[v]); // visualize for debugging 
			addDimRequest(drpl1); // append to shop draw engine collector	
			PLine plShape(vzView);
			plShape.addVertex(ptOrg);
			plShape.addVertex(ptOrg+vxView*U(50));
			plShape.addVertex(ptOrg+vxView*U(40)+vyView*U(5));
			plShape.addVertex(ptOrg+vxView*U(50));
			plShape.addVertex(ptOrg+vxView*U(40)-vyView*U(5));
			plShape.vis(nArDebugColor[v]);			
			DimRequestPLine drpl(strParentKey, plShape, nArDebugColor[v]); 
			drpl.addAllowedView(vzView, TRUE); 
			drpl.vis(nArDebugColor[v]); // visualize for debugging 
			addDimRequest(drpl); // append to shop draw engine collector	
		}
	}// next v	







#End
#BeginThumbnail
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
7)&H4?I45JU2-DW]W]?Y%TZ<'JOQ/_]G6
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
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End