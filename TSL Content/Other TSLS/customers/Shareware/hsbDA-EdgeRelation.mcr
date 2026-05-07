#Version 8
#BeginDescription
/// Version 1.7   th@hsbCAD.de   21.08.2010
/// Display of Opening-genbeam relations now show the genBeam color
/// bugfix edge mode (for trapezoid and triangle shapes)



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// The EdgeRelation supports two modes. It can set the relation of an opening
/// edge to a set of genbeams or it can set the relation between a genbeam and
/// a another genbeam.
/// On an opening EdgeRelation two different approaches are possible.
/// It could set a relation to an edge of the shape (i.e. for triangle shaped
/// openings) or to the boundary direction (left, right, bottom or top).
/// </summary>

/// <insert Lang=de>
/// Select an opening or a genbeam
/// </insert>


/// History
/// Version 1.7   th@hsbCAD.de   21.08.2010
/// bugfix
/// Version 1.6   th@hsbCAD.de   17.08.2010
/// Display of Opening-genbeam relations now show the genBeam color
/// bugfix edge mode (for trapezoid and triangle shapes)
/// Version 1.5   th@hsbCAD.de   16.08.2010
/// it is now possible to append sheets as linked genBeams. 
///    - a sheet will be stretched in relation to the segment length
/// 		of the opening (i.e. a sheet at the header with an offset left and right will be stretched to the opening width)
///    - if a sheet is appended one should alos append this sheet to the corresponding zone of
///      hsbDA-ConstructionDirectives to prevent sheets being generated with the command element construction
/// Version 1.4   th@hsbCAD.de   10.08.2010
/// Version 1.3   th@hsbCAD.de   10.08.2010
/// TSL renamed, all TSL's of this group abbreviate DynamciAssembly by DA
/// Version 1.2   th@hsbCAD   09.08.2010
/// New behaviour in genbeam/genbeam mode to set a relation between a genbeam of the generate
/// construction set to a beam of the dynamic assembly. i.e. a header under the top plate
///   - if the referenced entity has been deleted the tsl remains in a searching mode
///     until it has found another genbeam of the current element which matches the type
///     of the originaly selected one
///   - if the search was succesful the genbeam will be mapped to be the reference and the linked
///     genbeam will be transformed
/// Version 1.1   th@hsbCAD   04.08.2010
/// Display property added
/// Version 1.0   21.07.2010   th@hsbCAD.de
/// initial

// basics and props
	U(1,"mm");
	double dEps = U(.1);
	String sArRelation[] = {T("|Edge|"), T("|Left|"),T("|Bottom|"), T("|Right|"),T("|Top|")};
	String sArDisplay[] = {T("|Definition Visibility|"),T("|Hidden|")};
	PropString sDisplay(0,sArDisplay,T("|Display|"),0); 

// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }


	// prompt for reference selection
		PrEntity ssRef(T("|Select Reference Entity (Opening or Genbeam)|"), GenBeam());
		ssRef.addAllowedClass(Opening());
		Entity entsRef[0];
		while (entsRef.length()<1)
		{
			if (ssRef.go())
				entsRef = ssRef.set(); 
			else
			{
				eraseInstance();
				return;
			}	
		}

	// distiguish relation reference entity		
		Opening op;
		GenBeam gb;
		// start opening________________________________________________
		if (entsRef[0].bIsKindOf(Opening()))
		{
			
		// opening dependent dialog	
			PropString sRelation(1, sArRelation, T("|Type of Relation|"));
			showDialog();	
		
		// relation
			int nRelation = sArRelation.find(sRelation);

			op = (Opening)entsRef[0];
			_Opening.append(op);
			
		// the collection of segment vectors
			Point3d ptArFrom[0];
			Point3d ptArTo[0];	
			Point3d pts[] = op.plShape().vertexPoints(false);
			for (int p=0;p<pts.length()-1;p++)
			{
				ptArFrom.append(pts[p]);
				ptArTo.append(pts[p+1]);
			}					
			
		// the edge selection prompt via points
			if (nRelation ==0)
			{	
				Point3d ptEdge[0];
				PrPoint ssP(TN("|Select two points on one edge of the opening|")); 
				Vector3d vz = op.coordSys().vecZ();
				while (ptEdge.length()<2)
				{
					if (ssP.go()==_kOk)
					{
					// query the point and project to opening definition plane
						Point3d pt = ssP.value();
						pt = pt-vz*vz.dotProduct(pt-op.coordSys().ptOrg());
						
						int bExit=false;		
						
						// this validation only if there is already one point given, it must be parallel to one of the edges
						if (ptEdge.length()>0)
						{
							Vector3d vxSeg= pt-ptEdge[0];
							vxSeg.normalize();	
							for (int i=0;i<ptArFrom.length();i++)
							{	
								Vector3d vxThis = ptArTo[i]-ptArFrom[i];
								Vector3d vyThis = vxThis.crossProduct(vz);
								LineSeg ls (ptArFrom[i],ptArTo[i]);
							// store the points in map and exit query
								if (vxThis.isParallelTo(vxSeg) &&
									abs(vyThis.dotProduct(pt-ptArFrom[i]))<dEps && 
									abs(vyThis.dotProduct(pt-ptArTo[i]))<dEps)
								{
									EntPLine epl;
								// store the vertex indices in map
									int n=i+1;
									_Map.setInt("Vertex0",i);
									if (i==ptArFrom.length()-1)
										n=0;
									_Map.setInt("Vertex1",n);	
									bExit=true;						
									break;	
								}
							}					
						}				
						if (bExit)break;	
									
						// validate this point. it may not be far away from the edge
						if (ptEdge.length()<1 && Vector3d(pt-op.plShape().closestPointTo(pt)).length()<dEps)
						{
							ptEdge.append(pt);
						// the prompt for the second point
							ssP=PrPoint(TN("|Select next point on one edge of the opening|"), ptEdge[0]); 	
							continue;	
						}
					}
					else
						break;		
				}
			}// end relation edge via points			
		}
		// END opening________________________________________________
		
		
		// START genbeam______________________________________________
		else if (entsRef[0].bIsKindOf(GenBeam()))
		{
			gb = (GenBeam )entsRef[0];
			_GenBeam.append(gb);
		}
		// END genbeam________________________________________________
		

		
		//PrEntity ssE(T("|Select Genbeams to link|"), GenBeam());
		//if (ssE.go())
		//	_Entity = ssE.set();		
		return;
	}	
//end on insert____________________________________________________________________________________________________________________________________________
// ________________________________________________________________________________________________________________________________________________________


// validate
	if (_Opening.length()<1 && !(_GenBeam.length()>0 || _Entity.length()>0))
	{
		//reportNotice("\n\n******** "+scriptName() + ": " + T("|Opening or GenBeam relation not found|")+" ********");
		//reportNotice("\n"+T("|This tool requires either an opening or a GenBeam.|") + " " + T("|Tool will be deleted.|"));	
		//reportNotice("\n**********************************************************************************************");
		eraseInstance();
		return;				
	}
	_Pt0.vis(1);

// mode
	// two base modes are available
	// opening : <default> will relate to an edge of an opening
	// genbeam : will relate to an genbeam. if no valid genbeam is in _GenBeam the instance will fall back to searching
	//    which means it looks for a similar instance as during setup
	int bOpeningMode=true;
	if (_Opening.length()<1 && (_GenBeam.length()>0 || _Entity.length()>0))
		bOpeningMode=false;	

// add triggers
	String sTrigger[] =  {T("|Add/Remove Entity|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	
		
		
// standards
	Vector3d vx,vy,vz;

// edge coordSys
	Vector3d vxEdge, vyEdge;
	LineSeg ls;
	CoordSys csEdge;
	int nColor;
	Element el;
		
// two mode are supported
	// mode 0	opening
	// mode 1	genbeam	
	//reportNotice("\nexecuting...");

	int nDisplay = sArDisplay.find(sDisplay);
	if (nDisplay <0)
	{
		sDisplay.set(sArDisplay[0]);
		nDisplay =0;		
	}
	
// START opening mode___________________________________________________________________________________________START opening mode	
if (bOpeningMode)
{
	PropString sRelation(1, sArRelation, T("|Type of Relation|"));
	Opening op = _Opening[0];	
	_Pt0 = op.coordSys().ptOrg();

// add opening to _Entity
	int nThis=_Entity.find(op);
	if (nThis<0)
		_Entity.append(op);
	nThis=_Entity.find(op);	

	
// relation
	int nRelation = sArRelation.find(sRelation);

// valdiate element
	el = op.element();
	if (!el.bIsValid())
	{
		reportNotice("\n\n******** "+scriptName() + ": " + T("|Associated Element not found|")+" ********");
		reportNotice("\n"+T("|This tool requires that the selected opening is assigned to an element.|") + "\n" + 
						T("|Tool will be deleted.|"));	
		reportNotice("\n**********************************************************************************************");
		eraseInstance();
		return;				
	}			
	_Entity.append(el);
	
	vx = op.coordSys().vecX();
	vy = op.coordSys().vecY();
	vz = op.coordSys().vecZ();

	vx.vis(op.coordSys().ptOrg(),1);
	vy.vis(op.coordSys().ptOrg(),3);
	vz.vis(op.coordSys().ptOrg(),150);

// erase on elemenet deleted
	if (0)//_bOnElementDeleted && _GenBeam.length()<1)
	{
		reportMessage("\n" + T("|Clean up|") + " " + scriptName());
		eraseInstance();
		return;	
	}	

// dependency
	for (int i=0;i<_Entity.length();i++)
		setDependencyOnEntity(_Entity[i]);

// display points
	PLine plOp = op.plShape();
	Point3d pts[] = plOp.vertexPoints(true);

	for (int p=0;p<pts.length();p++)
	{
		pts[p].vis(p);
	}		


// edge coordSys
	vxEdge = ls.ptEnd()-ls.ptStart();
	vxEdge.normalize();
	//vxEdge.vis(ls.ptMid(),4);
	vyEdge = vxEdge.crossProduct(vz);
	// test dir
	if (PlaneProfile(plOp).pointInProfile(ls.ptMid()+vyEdge *dEps)==_kPointInProfile)
		vyEdge *=-1;	
	//vxEdge = vyEdge.crossProduct(-vz);
	csEdge = CoordSys(ls.ptMid(),vxEdge,vyEdge,vz);		
	
	

// two relation types are possible: by edge or by boundary
	// EDGE
	if (nRelation==0)
	{
	// collect selected opening vertex indices from map
		int nArIndex[2];
		if (_Map.hasInt("Vertex0"))
			nArIndex[0]=_Map.getInt("Vertex0");
		if (_Map.hasInt("Vertex1"))
			nArIndex[1]=_Map.getInt("Vertex1");
		if (nArIndex[0]>nArIndex[1])	
			nArIndex.swap(0,1);		
		
		ls = LineSeg(pts[nArIndex[0]],pts[nArIndex[1]]);
		vxEdge = ls.ptEnd()-ls.ptStart();
		vxEdge.normalize();
		//vxEdge.vis(ls.ptMid(),4);
		vyEdge = vxEdge.crossProduct(vz);
		// test dir
		if (PlaneProfile(plOp).pointInProfile(ls.ptMid()+vyEdge *dEps)==_kPointInProfile)
			vyEdge *=-1;	
		//vxEdge = vyEdge.crossProduct(-vz);
		csEdge = CoordSys(ls.ptMid(),vxEdge,vyEdge,vz);		
		
		nColor = nArIndex[1]+nArIndex[0];
		
		if (_bOnElementDeleted)
		{
			_Map = Map();
			_Map.setInt("Vertex0",nArIndex[0]);
			_Map.setInt("Vertex1",nArIndex[1]);
		}
		
	}
	else if (nRelation>0)
	{
	// get the boundary of the opening
		PlaneProfile ppBoundary(op.plShape());
		LineSeg lsBounds = ppBoundary.extentInDir(vx);
		PLine plRec(vz);
		plRec.createRectangle(lsBounds,vx,vy);
		Vector3d vyArEdge[] = {-op.coordSys().vecX(),-op.coordSys().vecY(),op.coordSys().vecX(),op.coordSys().vecY()};	
		vyEdge = vyArEdge[nRelation-1];
		vxEdge = vyEdge.crossProduct(-el.vecZ());
		if (!el.vecX().isCodirectionalTo(vx))
			vxEdge*=-1;
		vxEdge.vis(lsBounds.ptMid(),1);
		vyEdge.vis(lsBounds.ptMid(),3);
		
		double dX = abs(vxEdge.dotProduct(lsBounds.ptStart()-lsBounds.ptEnd()));
		double dY = abs(vyEdge.dotProduct(lsBounds.ptStart()-lsBounds.ptEnd()));
		
		ls = LineSeg(lsBounds.ptMid()-vxEdge*.5*dX,lsBounds.ptMid()+vxEdge*.5*dX);
		ls.transformBy(vyEdge*.5*dY);
		nColor = (nRelation-1)*20+33;
		
		csEdge = CoordSys(ls.ptMid(),vxEdge,vyEdge,vxEdge.crossProduct(vyEdge));		
	}
	//csEdge.vis(3);	



// the map of the linked entities
	Map mapEnts = _Map.getMap("Entity[]");

// trigger 0: add/remove
	if (_bOnRecalc && _kExecuteKey==sTrigger[0])
	{
		Entity ents[0];
		// selection new/remove entities	
		PrEntity ssE(T("Select GenBeams to add(remove)"), GenBeam());
  		if (ssE.go())
	    	ents=ssE.set();
	
		for (int e=0;e<ents.length();e++)
		{
			int n = _Entity.find(ents[e]);
			if (n<0)
			{
				GenBeam gb = (GenBeam)ents[e];
				double dEdgeOffset = csEdge.vecY().dotProduct(gb.ptCenSolid()-ls.ptMid());
				Map mapEnt;
				mapEnt.setDouble("YOffset",dEdgeOffset);
				mapEnt.setDouble("Angle", vx.angleTo(csEdge.vecX(),vx));
				
			// add data for sips and sheets 
				if(gb.bIsKindOf(Sheet()) || gb.bIsKindOf(Sip()))	
				{
					PlaneProfile ppShape = gb.realBody().shadowProfile(Plane(_Pt0,vz));
					Point3d ptCur[] = ppShape.getGripEdgeMidPoints();
					ptCur= Line(_Pt0,vxEdge).orderPoints(ptCur);
					if (ptCur.length()>1)
					{
					
					// the offsets of the most extreme mid grip in relation to the vertices of the edge	
						mapEnt.setDouble("-XOffset",vxEdge .dotProduct(ptCur[0]-ls.ptStart()));	
						mapEnt.setDouble("+XOffset",vxEdge .dotProduct(ptCur[ptCur.length()-1]-ls.ptEnd()));						
					}
				}
				
				mapEnt.setEntity("Entity", ents[e]); 
				mapEnts.appendMap("Entity", mapEnt);
				_Entity.append(ents[e]);
				
			}
			else
			{
				_Entity.removeAt(n);		
			// validate the map entries, remove those which do not match the _Entity array			
				mapEnts = _Map.getMap("Entity[]");
				Map mapNewEnts;
				for (int i=0;i<mapEnts.length();i++)
				{
					Map mapEnt = mapEnts.getMap(i);
					Entity ent = mapEnt.getEntity("Entity");
					if (ent.bIsValid() && ent==ents[e]) continue;
					mapNewEnts.appendMap("Entity", mapEnt);
				}
				mapEnts = mapNewEnts ;
			}
		}
		_Map.setMap("Entity[]",mapEnts);				
	}// end trigger add/remove
	
	
	
// transform entities to location
	Map mapEntsCopy = mapEnts;
	mapEnts = Map();
	for(int m=0; m<mapEntsCopy.length();m++)
	{
		Map mapEnt = mapEntsCopy.getMap(m);
		Entity ent = mapEnt.getEntity("Entity");
		//ent.realBody().vis(1);
		if (ent.bIsValid() && _Entity.find(ent)>-1)
		{
			GenBeam gb = (GenBeam)ent;
			double dOffset =mapEnt.getDouble("YOffset");
			double dAngle =mapEnt.getDouble("Angle");
					
		// get the current offset and angle
			double dEdgeOffset = csEdge.vecY().dotProduct(gb.ptCenSolid()-ls.ptMid());
			double dAngleEdge = vx.angleTo(csEdge.vecX(),vx);
	
		// transform angle
			double dAngleDelta = dAngleEdge-dAngle;
			if (mapEnt.hasDouble("Angle") &&
					abs(dAngleDelta)>dEps &&  
					!csEdge.vecX().isParallelTo(vx) && 
					!csEdge.vecX().isParallelTo(vy))
			{
				mapEnt.setDouble("Angle",dAngleEdge);	
				CoordSys csRot;
				csRot.setToRotation(-dAngleDelta,vz,gb.ptCenSolid());
				gb.transformBy(csRot);					
			}
						
		// transform offset
			double dMove = dOffset-dEdgeOffset;
			if (abs(dEdgeOffset-dOffset)>dEps)
				gb.transformBy(csEdge.vecY()*dMove);
				
				
		// stretch sheets or sips
			if(gb.bIsKindOf(Sheet()) || gb.bIsKindOf(Sip()))		
			{
				vxEdge.vis(ls.ptMid(),2);
				// add stretch here
				PlaneProfile ppShape = gb.realBody().shadowProfile(Plane(_Pt0,vz));
				LineSeg lsShape = ppShape.extentInDir(vxEdge);
				double dY = abs(vyEdge.dotProduct(lsShape.ptEnd()-lsShape.ptStart()));
				
				
				
				Point3d ptCur[] = ppShape.getGripEdgeMidPoints();
				Point3d ptCurRel[] = Line(_Pt0,vxEdge ).orderPoints(ptCur);
				ptCurRel[0].vis(0);
				ptCurRel[ptCurRel.length()-1].vis(1);
				if (ptCurRel.length()>2)
				{
					ptCurRel[1] = ptCurRel[ptCurRel.length()-1];
					ptCurRel.setLength(2);		
				}
				
				Point3d ptTarget[0];
				ptTarget.append(ls.ptStart()+vxEdge *mapEnt.getDouble("-XOffset"));
				ptTarget.append(ls.ptEnd()+vxEdge *mapEnt.getDouble("+XOffset"));
				ptTarget[0].vis(0);
				ptTarget[1].vis(1);	
				
				double dArMove[0];
				dArMove.append(vxEdge.dotProduct(ptCurRel[0]-ptTarget[0]));
				dArMove.append(vxEdge.dotProduct(ptCurRel[1]-ptTarget[1]));				 			
				
			// flag if the shape has to change	
				int bChanged;
				
			// loop start and end of segment	
				for (int i=0;i<2;i++)
				{
				// determine which point is closest to _PtG[0]
					int nInd = -1;
					double dDistMin = 0;
					for (int p=0; p<ptCur.length(); p++) 
					{
						Point3d pt = ptCur[p];
						double dDist = Vector3d(ptCurRel[i]-pt).length();
						if (p==0 || dDist<dDistMin) 
						{
							dDistMin = dDist;
							nInd = p;
						}
					}
				// stretch if difference is significant		
					if (abs(dArMove[i])>dEps)
					{
						ppShape.moveGripEdgeMidPointAt(nInd, -vxEdge*dArMove[i]);
						bChanged=true;
					}
				}// next i
				
				// the shape has changed
				if(bChanged)
				{

				// extract the shape as being the biggest ring of the planeprofile
					PLine plRings[] = ppShape.allRings();
					int bIsOp[] = ppShape.ringIsOpening();
					PLine plNewEnvelope;
					for (int r=0;r<plRings.length();r++)
						if(!bIsOp[r] && plRings[r].area()>plNewEnvelope.area())
							plNewEnvelope= plRings[r];	
					//ppShape.vis(4);					
					//plNewEnvelope.vis(4);
					
				// create a polyline which is the mirrored shape of the source sheet
					PLine plDummy, plThis;	
				// sheet					
					if (gb.bIsKindOf(Sheet()))
					{	
						Sheet sh = (Sheet)gb;
						plThis= sh.plEnvelope();
						plDummy =plThis;
						CoordSys csMirr;
						csMirr.setToMirroring(Line(lsShape.ptMid()-vyEdge*.5*dY,vxEdge));
						plDummy.transformBy(csMirr);
						//plDummy.vis(4);
						
					// add the dummy pline, subtract the current contour, add the new contour, subtract the dummy
					// this is to be done to avoid the recreation of the sheet, replace when function Sheet.setShape(PLine) is available	
						sh.joinRing(plDummy,_kAdd);
						sh.joinRing(plThis,_kSubtract);
						sh.joinRing(plNewEnvelope,_kAdd);
						sh.joinRing(plDummy,_kSubtract);	
					}
				// SIP
					// not implemeneted
					else
					{
						continue;	
					}
				
						

				}
				
			}	
				
		}
	// rewrite map entry
		mapEnts.appendMap("Entity",mapEnt);		
		
	}
	_Map.setMap("Entity[]",mapEnts);


}
// END opening mode___________________________________________________________________________________________END opening mode









// START genbeam mode_________________________________________________________________________________________START genbeam mode	
else
{	
// the map of the linked entities
	Map mapEnts = _Map.getMap("Entity[]");	

// if no valid genBeam found get the edge coordSys from map but ensure that one of the linked entities is of type genBeam
	if (_GenBeam.length()<1)
	{
		int bOk=false;
		for (int e=0;e<_Entity.length();e++)
			if (_Entity[e].bIsKindOf(GenBeam()))
				bOk=true;
		if (!bOk)
		{
			reportMessage("\n" + T("|Clean up|") + " " + scriptName());
			eraseInstance();
			return;	
		}				

	// get definition vectors and element 		
		Map mapDefinition = _Map.getMap("Definition");
		vxEdge = mapDefinition.getVector3d("vxEdge");
		vyEdge = mapDefinition.getVector3d("vyEdge");	
		vxEdge.vis(_Pt0,1);
		vyEdge.vis(_Pt0,3);	
		vz =  mapDefinition.getVector3d("vzEdge");
		ls = LineSeg(_Pt0-.5*vxEdge*U(100),_Pt0+.5*vxEdge*U(100));	

		Entity entEl = mapDefinition.getEntity("element");
		el = (Element)entEl;
		GenBeam gbAll[0];
		if (el.bIsValid())
		{
			gbAll = el.genBeam();
			_Entity.append(el);
		}
		
		String sd = el.number();
		
	// find new genBeam to link to. take the one closest in segment y-direction
		double dOffset=U(20000);
		Body bdTest(_Pt0,_Pt0+vyEdge*dOffset, .5*el.dBeamWidth());
		bdTest.vis(4);
		GenBeam gbThis;
		for (int e=0;e<gbAll.length();e++)
		{
			Body bdInt = gbAll[e].realBody();
			bdInt.vis(1);
			bdInt.intersectWith(bdTest);
			double dThisOffset = vyEdge.dotProduct(bdInt.ptCen()-_Pt0);
			if (bdInt.volume()>pow(dEps,3) && gbAll[e].type()==mapDefinition.getInt("beamtype") && dThisOffset<dOffset)
			{
				dOffset = dThisOffset;
				gbThis = gbAll[e];	
				gbAll[e].realBody().vis(2);
			}
		}
		if (gbThis.bIsValid())
			_GenBeam.append(gbThis);
	}	


// validate the genbeam	
	if (_GenBeam.length()>0)
	{
		GenBeam gbThis = _GenBeam[0];
		_Pt0 = gbThis.ptCenSolid();

	// valdiate element
		//Element el;
		el = gbThis.element();
		if (!el.bIsValid())
		{
			reportNotice("\n\n******** "+scriptName() + ": " + T("|Associated Element not found|")+" ********");
			reportNotice("\n"+T("|This tool requires that the selected genbeam is assigned to an element.|") + " " + T("|Tool will be deleted.|"));	
			reportNotice("\n**********************************************************************************************");
			eraseInstance();
			return;				
		}			
		
		vx = el.vecX();
		vy = el.vecY();
		vz = el.vecZ();
	
		vx.vis(el.ptOrg(),1);
		vy.vis(el.ptOrg(),3);
		vz.vis(el.ptOrg(),150);	
		
		gbThis.ptCen().vis(2);			

	// get the coordSys of this genbeam in realtion to the element
		vxEdge = gbThis.vecX();		
		vyEdge = vxEdge.crossProduct(-vz);	
		ls = LineSeg(gbThis.ptCenSolid()-.5*vxEdge*gbThis.solidLength(),gbThis.ptCenSolid()+.5*vxEdge*gbThis.solidLength());
		vxEdge = vyEdge.crossProduct(vz);
		csEdge = CoordSys(ls.ptMid(),vxEdge,vyEdge,vz);		
		csEdge.vis(3);			

	// store the coordSys in map
		Map mapDefinition = _Map.getMap("Definition");
		mapDefinition.setVector3d("vxEdge",vxEdge);
		mapDefinition.setVector3d("vyEdge",vyEdge);
		mapDefinition.setVector3d("vzEdge",vz);
		mapDefinition.setInt("beamType",gbThis.type());
		mapDefinition.setEntity("element",el);		
		_Map.setMap("Definition",mapDefinition);


	// trigger 0: add/remove
		if (_bOnRecalc && _kExecuteKey==sTrigger[0])
		{
			Entity ents[0];
			// selection new/remove entities	
			PrEntity ssE(T("Select GenBeams to add(remove)"), GenBeam());
	  		if (ssE.go())
		    	ents=ssE.set();
		
			for (int e=0;e<ents.length();e++)
			{		
				int n = _Entity.find(ents[e]);
				if (n<0)
				{
					GenBeam gb = (GenBeam)ents[e];
				// continue for non parallel beams
					if (!gb.vecX().isParallelTo(vxEdge) && gb.bIsKindOf(Beam())){continue;}
					double dEdgeOffset = csEdge.vecY().dotProduct(gb.ptCenSolid()-ls.ptMid()) - .5*(gb.dD(vyEdge)+gbThis.dD(vyEdge));
					Map mapEnt;
					mapEnt.setDouble("YOffset",dEdgeOffset);
					mapEnt.setEntity("Entity", ents[e]); 				
					mapEnts.appendMap("Entity", mapEnt);
					_Entity.append(ents[e]);
				}
				else
				{
					_Entity.removeAt(n);
					// todo: remove map entry from MapEnts
				}
			}
			_Map.setMap("Entity[]",mapEnts);				
		}// end trigger add/remove	
		
	// transform entities to location
		Map mapEntsCopy = mapEnts;
		mapEnts = Map();
		for(int m=0; m<mapEntsCopy.length();m++)
		{
			Map mapEnt = mapEntsCopy.getMap(m);
			Entity ent = mapEnt.getEntity("Entity");
			if (ent.bIsValid() && _Entity.find(ent)>-1)
			{
				GenBeam gb = (GenBeam)ent;
				double dOffset =mapEnt.getDouble("YOffset");
						
			// get the current offset and angle
				double dEdgeOffset = csEdge.vecY().dotProduct(gb.ptCenSolid()-ls.ptMid()) - .5*(gb.dD(vyEdge)+gbThis.dD(vyEdge));
	
			// transform offset
				double dMove = dEdgeOffset-dOffset;
				if (abs(dMove)>dEps)
					gb.transformBy(-csEdge.vecY()*dMove);
			}
		// rewrite map entry
			mapEnts.appendMap("Entity",mapEnt);		
			
		}
		_Map.setMap("Entity[]",mapEnts);	
	}// end if valid genbeam
}
// END genbeam mode____________________________________________________________________________________________END genbeam mode



// Display
	PLine plEdge(vz);
	plEdge.createRectangle(LineSeg(ls.ptStart(),ls.ptEnd()+vyEdge*U(10)),vxEdge,vyEdge);	
	Display dp(nColor);
	assignToElementGroup(el,true,0,'E');


// draw
	if (nDisplay ==0)
	{
		if (_Opening.length()>0 || _Entity.length()<1)
			dp.draw(PlaneProfile(plEdge),_kDrawFilled);
		
		//draw line to linked entities
		int numLinked;
		for (int i=0; i<_Entity.length();i++)
		{
			if (_Entity[i].bIsKindOf(GenBeam()))
			{	
				numLinked++;	
				Entity ent = _Entity[i];
				GenBeam gb	=(GenBeam)ent;
				Point3d pt[] = {gb.ptCenSolid(),ls.closestPointTo(gb.ptCenSolid())};
	
			// color setter
				int nColorThis=nColor, nColorOther=nColor;
				int bSearchLink=false;
				
				
				
				if (_GenBeam.length()>0)
				{
					nColorThis=_GenBeam[0].color();
					nColorOther=gb.color();
					pt[1] = _GenBeam [0].ptCenSolid();
				}	
			// in genBeam mode set the display if searching for a base
				else if (bOpeningMode==false)
				{
					nColorThis=1;
					nColorOther=1;	
					pt[1] = _Pt0;
					bSearchLink=true;
				}
				else
					nColorThis=gb.color();
						
				for (int p=0; p<pt.length();p++)
				{
					pt[p] = pt[p]- vz*vz.dotProduct(pt[p]-_Pt0);
					//pt[p].vis(p);
				}
										
				Vector3d vec =pt[1]-pt[0];

				PLine plCirc0(vz),plCirc1(vz), plLine(vz);
			
			// draw the circle of linked entity	
				plCirc0.createCircle(pt[0],vz,U(5));
				dp.color(nColorThis);

				PlaneProfile ppCirc0(plCirc0);
				ppCirc0.shrink(U(1));
				PlaneProfile ppCirc00(plCirc0);
				ppCirc00.subtractProfile(ppCirc0);
				dp.draw(ppCirc00,_kDrawFilled);				

			// draw the circle of base entity
				plCirc1=plCirc0;			
				plCirc1.transformBy(pt[1]-pt[0]);	
				dp.color(nColorOther);
				if (bSearchLink)
				{
					dp.draw("?",pt[1],vxEdge,vyEdge,0,0,_kDevice);		
				}
				else
				{				
					dp.draw(PlaneProfile(plCirc1), _kDrawFilled);	
				}																			
				if (!vec.isParallelTo(csEdge.vecY()))
				{
					pt.append(pt[1]-csEdge.vecY()*csEdge.vecY().dotProduct(vec));
					pt[0] = plCirc0.closestPointTo(pt[2]);
					plLine= PLine(pt[0],pt[2],pt[1]);
					
				}
				else
				{
					plLine= PLine(pt[0],pt[1]);	
				}	
				dp.draw(plLine);

			}	
		}
		
	// if no entities are linked draw info text
		if (numLinked<1)
		{
			dp.color(1);	
			dp.textHeight(U(10));
			dp.draw(T("|Link beams to edge by context menu|"),ls.ptMid(),vxEdge,vxEdge.crossProduct(-el.vecZ()),0,-3.5);
			
		}	
	}	











	


#End
#BeginThumbnail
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
M,J%.3NT%SS<_"2P$Z%+R7R@!N4CDGZ_E74:3X,T32$7R;*-W7D/*H8Y_&N@H
MHC0IQ=T@$``&`.*6BBM@"BBB@`HHHH`****`"BBB@`K/U/1;#5[=H;NW1P>A
MQ@C\:T**32:LP/*=<^%1CB$FD3%FW\QOV'L?RKFE^'?B(L%^R,!GJ3Q7O=%<
MDL%2D[[#N>))\*M;:-#YEN-S8*DD;1ZUR_B_X$ZI:(UYI+BY?&YXU`5<]\9.
M?TKZ5HK6EAX4G>(7/AF[\*:]8NJ7&E7,99BJY3[Q]J[7PG\&/$&L/#<ZA&ME
M:,XRLI*R$9Y(&/ZU]6R013;?-B1]IR-R@XIZJ%&``!Z"MQ%/2=-@T?2K>PME
MVPP(%45=HHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
&****`/_9
`


#End
