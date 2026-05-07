#Version 8
#BeginDescription
/// This TSL defines beam tools in dependency of MassElements. The start point of a drill will be projected to the closest edge
/// of the selected beam. Once inserted one can add slots and/or beamcuts.
Supported Mass Element types and it's tool equations:
    Cylinder = Drill
    Box = BeamCut, Slot

Version 0.1   th@hsbCAD.de    03.05.2011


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
/// <summary Lang=en>
/// This TSL defines beam tools in dependency of MassElements. The start point of a drill will be projected to the closest edge
/// of the selected beam. Once inserted one can add slots and/or beamcuts.
/// Supported Mass Element types and it's tool equations:
///    Cylinder = Drill
///    Box = BeamCut, Slot
/// </summary>

/// <insert Lang=en>
/// Select a main beam and select (optional) MassElements as Drill locators. Slots and Beamcuts can be applied via the context menu
/// </insert>

/// <remark Lang=en>
/// Applying a MassGroup to the MassElements enables the MetalPart behaviour
/// </remark>

/// History
///<version  value="1.0" date="10may13" author="th@hsbCAD.de"> bugfix slot at beam end </version>
/// Version 0.2   th@hsbCAD.de    05.05.2011
/// Version 0.1   th@hsbCAD.de    03.05.2011
/// initial


// standards
	U(1,"mm");
	double dEps = U(.1);

	// the connection type specifies the general behaviour of the tsl	
	String sArConnectionType[] = {T("|E-Type|"),T("|T-Type|"),T("|O-Type|")};

	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		PropString sConnectionType(0,sArConnectionType, T("|Connection Type|"),2);
		showDialog();
		int nConnectionType=sArConnectionType.find(sConnectionType);
		
	// E-Tpye			
		if (nConnectionType== 0)
		{
			PrEntity ssBm(T("|Select Beam(s)|"), Beam());
			if (ssBm.go())
				_Beam.append(ssBm.beamSet());
		}
	// T-Tpye	
		else if (nConnectionType==1)	
		{
			_Beam.append(getBeam(T("|Select Male Beam|")));
			PrEntity ssBm(T("|Select female Beam(s)|"), Beam());
			if (ssBm.go())
				_Beam.append(ssBm.beamSet());
			_Pt0=getPoint(T("|Select point on stretching plane|"))	;
		}			
		if ((nConnectionType==0 && _Beam.length()<1) || (nConnectionType==1 && _Beam.length()<2))
		{
			reportNotice("\n" + scriptName() + ": " + T("|invalid selection set.|") + "\n" + T("|Tool will be deleted|"));
			eraseInstance();
			return;	
		}			
	
	// select masselements and it's corresponding beams					
		PrEntity ssEnts(T("|Select MassElements|"), MassElement());
		Map mapRelations;
		MassElement meMain;
		String sToolType = "Drill";	
		while (ssEnts.go() && (ssEnts.set().length()>0)) 
		{ 
			Beam bm = getBeam();
			Map mapRelation;
			mapRelation.setEntity("Beam", bm);
			Entity ents[] = ssEnts.set();
			int nCnt;
			for (int e=0;e<ents.length();e++)
			{
				MassElement me = (MassElement)ents[e];
			// collect the main ME
				if (!meMain.bIsValid())
					meMain = me;
				if (me.bIsValid() && me.shapeType()== _kMSTCylinder)
				{
					mapRelation.appendEntity("MassElement", ents[e]);
					nCnt++;
				}
			}// next e

		//Getting and casting drill depth
	      String sD=getString("\n" + T("|Depth <0> (0=complete through)|"));
	      double dD=sD.atof();
			mapRelation.setDouble("Depth", dD);
			mapRelation.setString("ToolType", sToolType);
			reportMessage("\n"+T("|Depth|") + " " + dD + ", " +ents.length() + " " + T("|Tools collected for beam|")+ + " " + bm.posnum());
			if (nCnt>0)
				mapRelations.appendMap("Relation",mapRelation);
		}// do while
		
		_Map.setMap("Relation[]",mapRelations);
		_Map.setInt("connectionType", nConnectionType);
		if (meMain.bIsValid())
		{
		// set _Pt0 for non T-connections
			if (nConnectionType != 1)	
				_Pt0 = meMain.realBody().ptCen();						
		}
		else
			eraseInstance();// no tooling ME in sset
		return;		
	}
// end on insert	

// the ints
	int nConnectionType=_Map.getInt("connectionType");//

// validate the _Beam's and set the setanderase
	if (nConnectionType==0)
	{
		setEraseAndCopyWithBeams(_kBeam0);

	}
	else if (nConnectionType==1) setEraseAndCopyWithBeams(_kBeam01);
	if ((nConnectionType==0 && _Beam.length()<1) || (nConnectionType==1 && _Beam.length()<2))
	{
		reportNotice("\n" + scriptName() + ": " + T("|invalid selection set.|") + "\n" + T("|Tool will be deleted|"));
		eraseInstance();
		return;	
	}
	// assigning	
	else if (_Beam.length()>0)
		assignToGroups(_Beam[0]);			
		
	
// add cut if applicable
	if (_Beam.length()>1 && nConnectionType==1 && !_Beam[0].vecX().isParallelTo(_Beam[1].vecX()))
	{
		//_Pt0 = Line(_Pt0,_Beam[0].vecX()).intersect(Plane(_Pt0,vz),U(0));//_L0.closestPointTo(_Pt0);		
		Vector3d vx,vy,vz;
		vz = _Beam[1].vecD(_Beam[0].vecX());
		if (vz.dotProduct(_Pt0-_Beam[0].ptCen())<0) vz*=-1;

		Cut ct(_Pt0,vz);
		_Beam[0].addTool(ct,1);				
	}	
		

// Display
	Display dp(3);

// trigger
	String sTrigger[] = {T("|Add/Remove|") + " " +T("|Drill(s)|"),
								T("|Add/Remove|") + " " +T("|Beamcut|"),
								T("|Add/Remove|") + " " +T("|Slot|"), 
								"----------------", 
								T("|Add/Remove|") + " " +T("|Alignment Dependency|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);


// declare and get the relations map
	Map mapRelations = _Map.getMap("Relation[]");
	//if (_bOnDebug)	
	//_Map.removeAt("AlignmentDependency[]",true);	
	Map mapAlignDependencies = _Map.getMap("AlignmentDependency[]");


// control location alignment dependencies
	Map mapTmp; // caches the dependencies
	for (int m=0;m<mapAlignDependencies .length();m++)	
	{
		Map mapDependency= mapAlignDependencies .getMap(m);	
		Entity ent =mapDependency.getEntity("Beam");
		Beam bm = (Beam)ent;	
		Point3d ptOrg[2];
		Point3d ptBase[2]; // this is the rotation base point
		Vector3d vx[2], vy[2], vz[2], vBase;
		vBase = 	mapDependency.getPoint3d("ptBase")	-mapDependency.getPoint3d("ptOrg");
		ptBase[1]= _Pt0+vBase;
		ptOrg[1] = _Pt0;
		vx[1] = bm.vecX();
		vy[1] = bm.vecY();
		vz[1] = bm.vecZ();
		vx[1].vis(ptOrg[1],2);

	// get stored points and vecs. since the map gets transformed by the t- or e-type behaviour we need to
	// recompose the vecs from absolute points
		ptBase[0]= mapDependency.getPoint3d("ptBase");		
		ptOrg[0] = mapDependency.getPoint3d("ptOrg");
		vx[0] = mapDependency.getPoint3d("ptX")-ptOrg[0];		vx[0].normalize();
		vy[0] = mapDependency.getPoint3d("ptY")-ptOrg[0];		vy[0].normalize();
		vz[0] = mapDependency.getPoint3d("ptZ")-ptOrg[0];		vz[0].normalize();
		vx[0].vis(ptOrg[0]+vx[0]*U(100),1);
				
	// transform if one of the vecs or the origin has changed
		if (Vector3d(ptOrg[0]-ptOrg[1]).length()>dEps ||
			!vx[0].isCodirectionalTo(vx[1]) ||
			!vy[0].isCodirectionalTo(vy[1]) ||
			!vz[0].isCodirectionalTo(vz[1]))
		{
			CoordSys cs;
			cs.setToAlignCoordSys(ptBase[0], vx[0],vy[0],vz[0],ptBase[1], vx[1],vy[1],vz[1]);
			for (int e=0;e<mapDependency.length();e++)
			{				
				ent = mapDependency.getEntity(e);
				MassElement me =(MassElement)ent;
				if (me.bIsValid())	me.transformBy(cs);
			}
			mapDependency.setPoint3d("ptOrg",ptOrg[1],_kAbsolute);
			mapDependency.setPoint3d("ptBase",ptBase[1],_kAbsolute);			
			mapDependency.setPoint3d("ptX",_Pt0+bm.vecX()*U(1),_kAbsolute);	
			mapDependency.setPoint3d("ptY",_Pt0+bm.vecY()*U(1),_kAbsolute);
			mapDependency.setPoint3d("ptZ",_Pt0+bm.vecZ()*U(1),_kAbsolute);
		// add to cache
			mapTmp.appendMap("Dependency",mapDependency);				
		}
	// show relations
		else
		{
			for (int e=0;e<mapDependency.length();e++)
			{				
				ent = mapDependency.getEntity(e);
				MassElement me =(MassElement)ent;
				if (me.bIsValid())
				{
					dp.color(m*10);
					Point3d pt = me.coordSys().ptOrg();
					if (me.hasHeight()) 	pt.transformBy(me.coordSys().vecZ()*me.height()*.5);
					PLine pl(pt-vx[1]*U(20),pt+vx[1]*U(20));
					dp.draw(pl);
				}
			}
		}				
	}
	dp.color(3);
	
	// rewrite from cache
	if (mapTmp.length()>0)
	{
		mapAlignDependencies = mapTmp;
		//reportNotice("\nset align now");
		_Map.setMap("AlignmentDependency[]",mapAlignDependencies);	
	}


// trigger 0: Add/Remove Drills
	if (_bOnRecalc && _kExecuteKey==sTrigger[0])
	{	
		String sToolType = "Drill";				
		Map mapRelation;
		Beam bm = getBeam();
		double dD;
		int bDepthSet;

		PrEntity ssEnts(T("|Select MassElements|"), MassElement());
		Entity ents[0];
		if (ssEnts.go())
			ents = ssEnts.set();
		

		for (int i=0;i<ents.length();i++)
		{	
			Entity ent = ents[i];
			MassElement me =(MassElement)ent;
			int bRemoved;
			if (me.bIsValid() && me.shapeType()== _kMSTCylinder)
			{
			// check if it can be removed
				for (int m=0;m<mapRelations.length();m++)	
				{
					Map mapRelation = mapRelations.getMap(m);
					ent = mapRelation.getEntity("Beam");
					Beam bmX = (Beam)ent;
					if (bmX==bm)
					{
						for (int e=0;e<mapRelation.length();e++)
						{
							ent = mapRelation.getEntity(e);
							if (ent.bIsKindOf(MassElement()) && ent==me)
							{
								//if (mapRelation.getString("ToolType")==sToolType)
									bRemoved=true;							
								mapRelations.removeAt(m,true);
								break;	
							}			
						}// next e
					}		
				}// next m						
			}
								
		// add to relation	
			if (!bRemoved)
			{
			// prompt only once
				if (!bDepthSet)
				{
				//Getting and casting drill depth
			      String sD=getString("\n" + T("|Depth <0> (0=complete through)|"));
			      dD=sD.atof();
					bDepthSet=true;	
				}			
				mapRelation.setEntity("Beam", bm);
				mapRelation.setEntity("MassElement", me);
				mapRelation.setString("ToolType", sToolType);	
				mapRelation.setDouble("Depth", dD);
				mapRelations.appendMap("Relation",mapRelation);							
			}
			bRemoved=false;
		}// next i	
		
		_Map.setMap("Relation[]",mapRelations);	
	}
	
	
// trigger 1: Add/Remove Beamcut
	if (_bOnRecalc && _kExecuteKey==sTrigger[1])
	{	
		String sToolType = "BeamCut";				
		Map mapRelation;
		Beam bm = getBeam();

		MassElement me = getMassElement();
		if (me.shapeType()== _kMSTBox)
		{
		// check if it can be removed
			int bRemoved;
			for (int m=0;m<mapRelations.length();m++)	
			{
				Map mapRelation = mapRelations.getMap(m);
				Entity ent = mapRelation.getEntity("Beam");
				Beam bmX = (Beam)ent;
				if (bmX==bm)
				{
					for (int e=0;e<mapRelation.length();e++)
					{
						Entity ent = mapRelation.getEntity(e);
						if (ent.bIsKindOf(MassElement()) && ent==me)
						{
							if (mapRelation.getString("ToolType")==sToolType)
								bRemoved=true;							
							mapRelations.removeAt(m,true);
							break;	
						}			
					}// next e
				}		
			}// next m			
			
		// add to relation	
			if (!bRemoved)
			{
				mapRelation.setEntity("Beam", bm);
				mapRelation.setEntity("MassElement", me);
				mapRelation.setString("ToolType", sToolType );	
				mapRelations.appendMap("Relation",mapRelation);							
			}
		}	
		_Map.setMap("Relation[]",mapRelations);
	}
// END trigger 1: Add/Remove Beamcut	

// trigger 2: Add/Remove Slot
	if (_bOnRecalc && _kExecuteKey==sTrigger[2])
	{	
		String sToolType = "Slot";	
		Map mapRelation;
		Beam bm = getBeam();

		MassElement me = getMassElement();
		if (me.shapeType()== _kMSTBox)
		{
		// check if it can be removed
			int bRemoved;
			for (int m=0;m<mapRelations.length();m++)	
			{
				Map mapRelation = mapRelations.getMap(m);
				Entity ent = mapRelation.getEntity("Beam");
				Beam bmX = (Beam)ent;
				if (bmX==bm)
				{
					for (int e=0;e<mapRelation.length();e++)
					{
						Entity ent = mapRelation.getEntity(e);
						if (ent.bIsKindOf(MassElement()) && ent==me)
						{
							if (mapRelation.getString("ToolType")==sToolType)
								bRemoved=true;							
							mapRelations.removeAt(m,true);
							break;	
						}		
					}// next e
				}		
			}// next m			
			
		// add to relation	
			if (!bRemoved)
			{
		      //Getting and casting drill depth
				double dD = me.height();
		      String strPrompt; strPrompt.Format(T("\n|Depth <%g> (0=complete through)|"), dD);
		      String sD=getString(strPrompt);
		      if(sD.length()>0) dD=sD.atof();
				mapRelation.setDouble("Depth", dD);
				mapRelation.setEntity("Beam", bm);
				mapRelation.setEntity("MassElement", me);
				mapRelation.setString("ToolType", sToolType );	
				mapRelations.appendMap("Relation",mapRelation);			
			}
		}	
		_Map.setMap("Relation[]",mapRelations);
	}
// END trigger 2: Add/Remove Slot	


// trigger 3: Add/Remove AlignmentDependency
	if (_bOnRecalc && _kExecuteKey==sTrigger[4])
	{	
		Point3d ptBase= getPoint(T("|Select base point|"));
		Beam bm = getBeam();		
		PrEntity ssEnts(T("|Select MassElements|"), MassElement());
		Entity ents[0];
		if (ssEnts.go())
			ents = ssEnts.set();
			
		Map mapDependency;
		mapDependency.setEntity("Beam",bm);	
		mapDependency.setPoint3d("ptOrg",_Pt0,_kAbsolute);			
		mapDependency.setPoint3d("ptBase",ptBase,_kAbsolute);
		mapDependency.setPoint3d("ptX",_Pt0+bm.vecX()*U(1),_kAbsolute);	
		mapDependency.setPoint3d("ptY",_Pt0+bm.vecY()*U(1),_kAbsolute);
		mapDependency.setPoint3d("ptZ",_Pt0+bm.vecZ()*U(1),_kAbsolute);
		
		for (int e=0;e<ents.length();e++)
			mapDependency.appendEntity("MassElement", ents[e]); 
		mapAlignDependencies.appendMap("Dependency",mapDependency);
		_Map.setMap("AlignmentDependency[]",mapAlignDependencies);			
	}
// END trigger 4: Add/Remove Alignment Dependency


	
// collect entities from map
	for (int m=0;m<mapRelations.length();m++)
	{
		Map mapRelation = mapRelations.getMap(m);
		Entity ent = mapRelation.getEntity("Beam");
		Beam bm = (Beam)ent;
		bm.realBody().vis(3);
		bm.vecX().vis(bm.ptCen(),m);
		for (int e=0;e<mapRelation.length();e++)
		{
			Entity ent = mapRelation.getEntity(e);
			if (ent.bIsKindOf(MassElement()))
			{
				MassElement me = (MassElement)ent;
				CoordSys cs = me.coordSys();	
				
			// Drill by Cylinder	
				if (me.shapeType()==_kMSTCylinder)
				{	
					Quader qdr = bm.quader();				
					Vector3d vzDrill = qdr.vecD(cs.vecZ());
							
					if (vzDrill.dotProduct(bm.ptCen()-cs.ptOrg())<0) vzDrill*=-1;
					vzDrill.vis(cs.ptOrg(),150);		
					
					if (!vzDrill.isParallelTo(cs.vecZ())) continue;							
						
				// set myDepth
					double dMyDepth = mapRelation.getDouble("Depth");	
					if (dMyDepth <=0)
							dMyDepth = bm.dD(vzDrill);
			
					Plane pn(bm.ptCenSolid(), vzDrill);
					Point3d pt = Line(cs.ptOrg(),cs.vecZ()).intersect(pn,-.5*qdr.dD(vzDrill));
					double dRadius = me.radius();
					Drill dr(pt, pt+vzDrill*dMyDepth,dRadius);
					bm.addTool(dr);
						
				// draw a little circle
					PLine plCirc(vzDrill);
					plCirc.createCircle(pt,vzDrill,dRadius);
					dp.draw(plCirc);
					dp.draw(PLine(pt,pt+vzDrill*dMyDepth));
					
				// set dependency
					int n = _Entity.find(me);
					if (n<0)
					{
						_Entity.append(me);
						setDependencyOnEntity(_Entity[_Entity.length()-1]);
					}	
					else
						setDependencyOnEntity(_Entity[n]);						
				}// END Drill by Cylinder	
		
			// Beamcut or Slot by Box	
				if (me.shapeType()==_kMSTBox)				
				{
					double dX = me.width();
					double dY = me.depth();
					double dZ = me.height();				
					if (dX>dEps && dY>dEps && dZ>dEps)
					{
						if (mapRelation.getString("ToolType")=="BeamCut")
						{
							BeamCut bc(cs.ptOrg(),cs.vecX(),cs.vecY(),cs.vecZ(),dX,dY,dZ,0,0,1);
							bm.addTool(bc);
							Point3d ptExtr[] = bc.cuttingBody().extremeVertices(cs.vecZ());
							if (ptExtr.length()>1)
								dp.draw(PLine(ptExtr[0],ptExtr[ptExtr.length()-1]));
						}
						else if (mapRelation.getString("ToolType")=="Slot")
						{
							double dMyDepth = mapRelation.getDouble("Depth");
							if (dMyDepth<=0) dMyDepth = bm.quader().dD(cs.vecZ());
							Slot sl(cs.ptOrg(),cs.vecX(),cs.vecY(),-cs.vecZ(),dX,dY,dMyDepth*2 ,0,0,0);
							bm.addTool(sl);
							Body bdQdr = bm.envelopeBody();
							bdQdr.intersectWith(sl.cuttingBody());
							Point3d ptExtr[] = bdQdr.extremeVertices(cs.vecZ());
							if (ptExtr.length()>1)
								dp.draw(PLine(ptExtr[0],ptExtr[ptExtr.length()-1]));							
						}
					}
					
				}
				
			}// end if is MassElement
		}// next e entry mapRelation
	}//next m entry mapRelations


	
	if (_Entity.length()<1)
	{
		eraseInstance();
		return;			
	}






#End
#BeginThumbnail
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
=ST;P5_R*]M_UTF_]&O70445TK8XWN%%%%,1__]EP
`



#End
