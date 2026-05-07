#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 1
#KeyWords 
#BeginContents

// basics and prop
	U(1,"mm");
	double dEps = U(0.1);
// on insert
	if (_bOnInsert)
	{

		
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		//showDialog();

		Vector3d vz=_ZU;
		int nToolColor = 5;


	// get defining intersecting beam
		_Beam.append(getBeam(T("|Select intersecting beam|")));
		
		
		Point3d ptLast;
		EntPLine epl;	
		while (1) 
		{
			PrPoint ssP2;
			if (_PtG.length()<1)
				ssP2=PrPoint ("\n" + T("|Pick start point|") + " " + T("|<Enter> to select defining entity|")); 			
			else
				ssP2=PrPoint ("\n" + T("|Select next point|"),ptLast); 
			if (ssP2.go()==_kOk) 
			{
			// delete a poential jig	
				if (epl.bIsValid())epl.dbErase(); 
			// do the actual query
				ptLast = ssP2.value(); // retrieve the selected point
				_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
				
				PLine pl(vz);
				for (int i=0;i<_PtG.length();i++)
					pl.addVertex(_PtG[i]);
				epl.dbCreate(pl);
				epl.setColor(nToolColor);
			}
			// no proper selection
			else 
			{ 
			// delete a poential jig	
				if (epl.bIsValid())epl.dbErase();			
				break; // out of infinite while
			}
		}
		
	// if no points have been picked allow certain entities to define the contour
		if (_PtG.length()<2)
		{
			PrEntity ssE(T("|Select polyline|") , EntPLine());
			Entity ents[0];
			if (ssE.go())
				ents = ssE.set();
			if (ents.length()>0)
				_Entity.append(ents[0]);
			else
			{
				reportMessage("\n" +  T("|Polyline|") + " " + T("|not found.|") + " " + T("|Tool will be deleted.|"));
				eraseInstance();
				return;
			}
		}
		else
		{
			_Pt0.setToAverage(_PtG);
			
		// store absolute vecs in map	
			for (int i=0;i<_PtG.length();i++)
				_Map.setVector3d("vec"+i, _PtG[i]-_PtW);
		}

				
		PrEntity ssE(T("|Select beam(s)|"), Beam());
		Beam beams[0];
		if (ssE.go())
			beams= ssE.beamSet();
		
	// store beams in a relation map		
		Map mapBeams;
		for (int e=0;e<beams.length();e++)
			mapBeams.appendEntity("Beam", beams[e]);
		_Map.setMap("Beam[]", mapBeams);

		_Map.setInt("BlockDefMode", true);
		return;
	}
// end onInsert


// mode
	// 0 = model line
	// 1 = replicator defining line
	int bBlockDefMode= _Map.getInt("BlockDefMode");

// declare standards
	Vector3d vx,vy,vz;
	CoordSys cs;
	Point3d ptCen=_Pt0;

// get relations map
	Map mapRelations;
	
// BLOCK DEF MODE
	if (bBlockDefMode)
	{
	// 
		Beam bm = _Beam[0];	
		
	// in block def mode the coordSys is aligned with the defining intersecting beam
		vz = bm.vecX();
		vy = bm.vecY();
		vx = vy.crossProduct(vz);
		ptCen = bm.ptCen();
		
		vx.vis(ptCen, 1);
		vy.vis(ptCen, 3);
		vz.vis(ptCen, 150);
		
	// repos grips when _Pt0 is moved
		if (_kNameLastChangedProp=="_Pt0")
		{
			for (int i=0;i<_PtG.length();i++)
				if (_Map.hasVector3d("vec"+i))
					_PtG[i] = _PtW+_Map.getVector3d("vec"+i);
		}	
		
		
	// get defining pline from grips or pline entity
		PLine plDef;
		if (_PtG.length()>1)
		{
		// add trigger
			String sTriggerAdd= T("|Add points|");
			addRecalcTrigger(_kContext, sTriggerAdd);
			if (_bOnRecalc && _kExecuteKey==sTriggerAdd) 
			{
				int nStartGrip = _PtG.length();
				while (1) 
				{
					PrPoint ssP("\n" + T("|Pick new point|")); 
					if (ssP.go()==_kOk) // do the actual query
						_PtG.append(ssP.value()); // retrieve the selected point	
					else // no proper selection
						break; // out of infinite while
				}
			// store all grips in map
				for (int i = nStartGrip; i < _PtG.length(); i++)
					_Map.setVector3d("vec" + i, _PtG[i] - _PtW);	
			}
		
		
		// remove trigger
			String sTriggerRemove= T("|Delete points|");
			addRecalcTrigger(_kContext, sTriggerRemove);
			if (_bOnRecalc && _kExecuteKey==sTriggerRemove) 
			{
				Point3d ptDelete[0];
				while (1) {
					PrPoint ssP("\n" + T("|Select point to be deleted|"));  	
					if (ssP.go()==_kOk) // do the actual query
					{
						Point3d ptRef = ssP.value();
						int n;
						double dDist = U(100000);
						for (int i = 0; i < _PtG.length(); i++)
						{
							ptRef.transformBy(vz*vz.dotProduct(_PtG[i]-ptRef));
							double d = (_PtG[i]-ptRef ).length();
							if (d< dDist )
							{
								n=i;
								dDist = d;
							}
						}	
						if (dDist < U(1000))
						{
							_Map.removeAt("vec"+n, TRUE);
							_PtG.removeAt(n);
						}
					}
					else
						break;
				}
			}			
			
			
			
			for (int i=0;i<_PtG.length();i++)
			{
				Point3d pt = _PtG[i]-_ZE*_ZE.dotProduct(_Pt0-_PtG[i]);
				plDef.addVertex(pt);	
			}
		}
		
		if (_PtG.length()<2)
		{
			for (int i=0;i<_Entity.length();i++)
			{
				Entity ent = _Entity[i];
				if (ent.bIsKindOf(EntPLine()))
				{
					setDependencyOnEntity(ent);
					EntPLine epl = (EntPLine)ent;
					plDef = epl.getPLine();	
					break;
				}	
			}	
		}
		plDef.projectPointsToPlane(Plane(ptCen,vz),vz);
		//plDef.vis(1);
		
		
	// get alignment beams from relations map
		Map mapBeams = _Map.getMap("Beam[]");
		Beam beams[0];
		for (int i=0;i<mapBeams.length();i++)
		{
			Entity ent = mapBeams.getEntity(i);
			if (ent.bIsValid())
			{
				beams.append((Beam)ent);	
				//beams[beams.length()-1].envelopeBody().vis(i);
			}	
		}



	// collect relations by segment
		Point3d pts[] = plDef.vertexPoints(true);
		for (int p=0;p<pts.length()-1;p++)
		{
			Point3d pt1 = pts[p];
			Point3d pt2 = pts[p+1];
			LineSeg seg(pt1,pt2);
			Vector3d vxSeg = pt2-pt1;
			vxSeg.normalize();	
			Vector3d vySeg = vxSeg.crossProduct(vz);
			if(vySeg.dotProduct(seg.ptMid()-ptCen)<0)
				vySeg*=-1;
			vySeg.vis(seg.ptMid(),p);
			
			Beam beamsPerp[] = vySeg.filterBeamsPerpendicularSort(beams);
		// remove all beams from opposite side	
			for (int b=beamsPerp.length()-1;b>=0;b--)
				if (vySeg.dotProduct(beamsPerp[b].ptCen()-ptCen)<0)
					beamsPerp.removeAt(b);
			
		// collect center offset and halfwidth	
			for (int b=0;b<beamsPerp.length();b++)
			{
			// get a potenztial submap of this beam
				Beam beam = beamsPerp[b];
				Map mapRelation = beam.subMap("RepRelation");
				mapRelation.setVector3d("vySeg", vySeg);
				mapRelation.setDouble("CenterOffsetThis", vySeg.dotProduct(beam.ptCen()-seg.ptMid()));
				mapRelation.setDouble("dDThis", beam.dD(vySeg));
				mapRelation.setDouble("CenterOffsetPlate", vySeg.dotProduct(seg.ptMid()-ptCen));
				mapRelation.setDouble("dDPlate", bm.dD(vySeg));
				beam.setSubMap("RepRelation", mapRelation);
			}
		}

	// flag this instance not to be replicated
		_Map.setInt("noRep", true);
		
	// Display
		Display dp(5);	
		dp.draw(plDef);
	}// END BLOCK DEF MODE

	
	
#End
#BeginThumbnail

#End
