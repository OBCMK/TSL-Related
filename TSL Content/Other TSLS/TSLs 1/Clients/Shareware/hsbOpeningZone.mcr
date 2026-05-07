#Version 8
#BeginDescription
/// Version 1.0   th@hsbCAD.de   14.01.2010
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This Tsl creates a rectangular milling or saw contour. The tsl can be dependent from the location
/// of other tsl's or from a beam
/// </summary>

/// <insert=en>
/// Select one wall element and pick an insertion point
/// </insert>

/// <command "Add Link" Lang=en>
/// You can link a beam, which is not parallel to the X-Axis of the element or a TSL to create a dependency.
/// If a beam is selected the location and the section will be adapted to the projected beam contour (plate cut outs)
/// </remark>

/// History
/// Version 1.0   th@hsbCAD.de   14.01.2010



// basics and prop
	U(1,"mm");
	double dEps=U(.1);
	String sArNY[] = { T("No"), T("Yes")};
	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZone (0, nArZn, T("|Zone|"),5);
	
	PropDouble dWidth(0, U(100), T("|Width|"));
	PropDouble dHeight(1, U(200), T("|Height|"));
	
	String sArCNCTool[] = {T("|Milling|"), T("|Saw|")};	
	PropString sCNCTool(0, sArCNCTool, T("|Tool|"));		
	PropInt nToolingIndex(1, 0, T("|Tooling Index|"));		
	PropString sOverShoot(1, sArNY, T("|Overshoot|"));		


// on insert
	if (_bOnInsert)
	{
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
		_Element.append(getElement());
		_Pt0 = getPoint();
		return;	
	}// end on insert_______________________________________________________________________________________________

// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	Vector3d vx,vy,vz;
	Element el = _Element[0];
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();
	//setExecutionLoops(2);
	
// ints
	int nArOverShoot[] = {_kNoOverShoot,_kOverShoot};
	int nOverShoot = nArOverShoot[sArNY.find(sOverShoot,0)];
	int nTool = sArCNCTool.find(sCNCTool,0);

// add triggers
	String sTrigger[] = {T("|Link to Entity|"),T("|Remove Link|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	


// trigger 0 add link
	if ((_bOnRecalc && _kExecuteKey==sTrigger[0]))
	{
		PrEntity ssE(T("|Select Entity|") + " " + T("|(a beam which is not parallel to the X-Axis of the element or a TSL)|"), Beam());
		ssE.addAllowedClass(TslInst());
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set(); 	
		
		// take the first one
		for (int i = 0; i < ents.length(); i++)
		{
			_Entity.append(ents[i]);
			break;	
		}
	}

// trigger 1 remove link
	else if ((_bOnRecalc && _kExecuteKey==sTrigger[1]))
	{
		Entity ent = getEntity(T("|Select Entity|") + " " + T("|(a beam which is not parallel to the X-Axis of the element or a TSL)|"));
		for (int i=0;i<_Entity.length();i++)
			if (ent == _Entity[i])
				_Entity.removeAt(i);
	}	
	
	
// this zone and default contour
	ElemZone ez = _Element[0].zone(nZone);
	PLine plContour(ez.vecZ());
	plContour.createRectangle(LineSeg(_Pt0-.5*(vx*dWidth+vy*dHeight),_Pt0+.5*(vx*dWidth+vy*dHeight)),vx,vy);		

// query if this instance is linked
	Entity entRef;	
	for (int i = 0; i < _Entity.length(); i++)
	{
		setDependencyOnEntity(_Entity[i]);	
		Entity ent = _Entity[i];
	// a TSL will use it's origin as ref point unless a published point ptMount is found	
		if (ent.bIsKindOf(TslInst()))
		{
			TslInst tsl = (TslInst)ent;
			if (tsl.map().hasPoint3d("ptMount"))
				_Pt0 = tsl.map().getPoint3d("ptMount");
			else
				_Pt0 = tsl.ptOrg();	
			// transform half width	
			if (tsl.map().hasVector3d("vxMount"))	
				_Pt0.transformBy(tsl.map().getVector3d("vxMount")*.5*dWidth);	
			plContour.createRectangle(LineSeg(_Pt0-.5*(vx*dWidth+vy*dHeight),_Pt0+.5*(vx*dWidth+vy*dHeight)),vx,vy);	
			entRef = tsl;	
			break;	
		}
	// a beam will change replace the height / width	
		else if (ent.bIsKindOf(Beam()))
		{
			Beam bm= (Beam)ent;
			if (!bm.vecX().isParallelTo(vx))
			{			
				PLine plBox(bm.vecX());
				Point3d ptCen = bm.ptCenSolid();
				plBox.createRectangle(LineSeg(ptCen-.5*(bm.vecY()*bm.dW()+bm.vecZ()*bm.dH()),
													ptCen+.5*(bm.vecY()*bm.dW()+bm.vecZ()*bm.dH())),bm.vecY(),bm.vecZ());
				Vector3d vxProj = bm.vecX();
				if (vxProj.dotProduct(ez.ptOrg()-ptCen)<0)
					vxProj*=-1;
				plBox.projectPointsToPlane(Plane(ez.ptOrg(),ez.vecZ()), vxProj);
				
				Point3d pt[] = plBox.vertexPoints(true);
				Point3d ptMid;
				ptMid.setToAverage(pt);
				// use this only if the beam intersects the envelope
				if (PlaneProfile(el.plEnvelope()).pointInProfile(ptMid)!=_kPointOutsideProfile)
				{
					_Pt0.setToAverage(pt);
					plContour=plBox;	
					
					dWidth.setReadOnly(true);
					dHeight.setReadOnly(true);
					entRef = bm;	
					break;
				}	
			}	
		}
	}

// kill me on element deleted if ref is invalid
	if (_bOnElementDeleted && !entRef.bIsValid())
	{
		eraseInstance();
		return;
	}	
	
// relocate _Pt0	
	_Pt0 = _Pt0 - ez.vecZ()*ez.vecZ().dotProduct(_Pt0-ez.ptOrg());
	
// tool contour
	PLine plTool=plContour;
	if (nTool==0)
	{
		plTool = PLine(ez.vecZ());
		Point3d pt[] = plContour.vertexPoints(false);
		for(int i=0;i<pt.length();i++)
		{
			Point3d ptThis = pt[i];
			if (i==0)
			{
				Vector3d vxSeg = pt[i+1]-pt[i];
				vxSeg .normalize();	
				ptThis.transformBy(U(10)*vxSeg);
			}
			plTool.addVertex(ptThis);
		}
	}
	plTool.vis();	
	
// add the tool
	//milling
	if (nTool==0)		
	{
	ElemMill tool(nZone, plTool, ez.dH(),  nToolingIndex, _kLeft, _kCCWise, nOverShoot);
		el.addTool(tool);	
	}	
	// saw
	else if (nTool==1)		
	{
		ElemSaw tool(nZone, plTool, ez.dH(),  nToolingIndex, _kLeft, _kCCWise, nOverShoot);
		el.addTool(tool);	
	}	
	
// solid subtract to sheets
	SolidSubtract sosu(Body(plContour,ez.vecZ()*U(1000),-1));
	sosu.transformBy(ez.vecZ()*(ez.dH()+dEps));
	sosu.cuttingBody().vis(6);

// collect sheets to be manipulated
	Sheet sh[] = el.sheet(), shTool[0];
	for(int i=0;i<sh.length();i++)
	{
		int x = sh[i].myZoneIndex();
		if (x<=nZone && x/abs(x)*nZone == nZone)
			shTool.append(sh[i]);
	}
	for(int i=0;i<shTool.length();i++)
		shTool[i].addTool(sosu,_kSubtract);

			
			
#End
#BeginThumbnail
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
@B@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`_]FB
`

#End
