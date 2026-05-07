#Version 8
#BeginDescription
/// Version 1.1   th@hsbCAD.de   20.01.2010
/// documentation added, demo status
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This Tsl creates beams between two beams with a distribution along a polyline. the polyline may be curved.
/// The normal of this polyline represents the axis of the new beams while they are aligned to the tangent of the polyline.
/// The tsl will wait for a user command to generate the beams (right click -> custom command) and will meanwhile show 
/// a preview of the construction. If a single beam creation is requested it will generate the beam immediatly.
/// </summary>

/// <insert=en>
/// Select 2 beams and a polyline. For plate liek rafters one would typically draw the polyline on the upper face of a curved timber
/// </insert>

/// <<command name="Generate Beams" Lang=en>
/// This command generate the beams. After Generation the tsl instance will be deleted.
/// </command>


/// History
/// Version 1.1   th@hsbCAD.de   20.01.2010
/// documentation added, demo status
/// Version 1.0   th@hsbCAD.de   20.01.2010
/// initial demo

// basics and prop
	U(1,"mm");
	double dEps = U(0.1);

	PropDouble dWidth(0,U(160),T("|Width|"));	
	PropDouble dHeight(1,U(160),T("|Height|"));

	PropDouble dDistribution(2,U(625),T("|Distribution|"));	
	PropDouble dOffsetBetween(3,U(1000),T("|Offset|") + " " + T("|Between|"));		
	
	String sArDistribution[] = { T("|Single Beam|"), T("|Fixed Distribution|"), T("|Even Distribution|")};
	PropString sDistribution(1, sArDistribution, T("|Distribution Mode|"));	
	
// on insert
	if (_bOnInsert)
	{	
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);	
		
		
		PrEntity ssE(T("|Select curved beams|"), Beam());
		if (ssE.go())
			_Beam = ssE.beamSet(); 

		PLine plCurve;
		_Entity.append(getEntPLine(T("|Select a Polyline which follows the upper contour of the curved timber|")));
		EntPLine epl = (EntPLine)_Entity[0];
		plCurve=epl.getPLine();	
			
		int nDistribution=sArDistribution.find(sDistribution,0);
		if(nDistribution==0)
		{
			_Pt0 = getPoint();
			_Pt0 =plCurve.closestPointTo(_Pt0);
		}	
		else
			_Pt0 = plCurve.ptStart();	
					
		return;		
	}// end on insert_______________________________________________________________________________________________

// declare standards
	if (_Beam.length() < 1 || _Entity.length()<0)
	{
		eraseInstance();
		return;
	}	
	
// standards
	PLine plCurve;
	for (int i=0;i<_Entity.length();i++)
	{
		if (_Entity[i].bIsKindOf(EntPLine()))
		{
			Entity ent = _Entity[i];
			EntPLine epl = (EntPLine)ent;
			plCurve=epl.getPLine();	
			setDependencyOnEntity(_Entity[i]);
		}
	}	

	
	
// ints
	int nDistribution=sArDistribution.find(sDistribution,0);
	if(nDistribution==0)	
		_Pt0 =plCurve.closestPointTo(_Pt0);
	else
		_Pt0 =plCurve.closestPointTo(plCurve.ptStart());
// vecs
	Vector3d vx,vy,vz;
	Vector3d vxStartEnd = plCurve.ptEnd()-plCurve.ptStart(); vxStartEnd.normalize();
	vx = plCurve.coordSys().vecZ();
	
	// get to points very closed to the insertion point
	Point3d pt1,pt2,ptOrg = _Pt0;
	pt1 = ptOrg -vxStartEnd*dEps;		
	pt2 = ptOrg +vxStartEnd*dEps;
	pt1 =plCurve.closestPointTo(pt1);
	pt2 =plCurve.closestPointTo(pt2);	
	vy = pt2-pt1; vy.normalize();
	vz = vx.crossProduct(vy);

	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);
		
	plCurve.vis(1);		
			
// add triggers
	String sTrigger[] = {T("|Generate Beams|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// trigger 0 generate beams
	int bCreate;
	if ((_bOnRecalc && _kExecuteKey==sTrigger[0]))
	{
		bCreate=true;	
	}	

// distribution	
	double d = plCurve.length();
	int n = d/dOffsetBetween+1;
	double dMyOffset = dOffsetBetween;
	double dDist;	
	if(nDistribution==2)
	{
		if(n<=0)n=1;
		dMyOffset =d/n;
		dDist=dMyOffset;
	}	
	else if(nDistribution==0)
	{
		n=1;	
		bCreate = true;
	}
// distribute
	Display dp(5);
	for(int i=0;i<n;i++)	
	{
		Point3d pt = plCurve.getPointAtDist(dDist);
		pt.vis();
		dDist+=dMyOffset;
		if(nDistribution==0)
			pt=_Pt0;

		pt1 = pt -vxStartEnd*dEps;		
		pt2 = pt +vxStartEnd*dEps;
		pt1 =plCurve.closestPointTo(pt1);
		pt2 =plCurve.closestPointTo(pt2);	
		vy = pt2-pt1; vy.normalize();
		vz = vx.crossProduct(vy);

		
		Point3d ptBm0,ptBm1,ptBm;
		ptBm0 = Line(pt,vx).intersect(Plane(_Beam[0].ptCen(),vx),0);
		ptBm1 = Line(pt,vx).intersect(Plane(_Beam[1].ptCen(),vx),0);		
		ptBm = (ptBm0+ptBm1)/2;
		double dL = Vector3d(ptBm0-ptBm1).length() + 0.5*_Beam[0].dD(vx)+ 0.5*_Beam[1].dD(vx);
		Body bd(ptBm,vx,vy,vz,dL,dWidth,dHeight,0,0,1);
		if (bCreate)
		{
			Beam bm;
			bm.dbCreate(ptBm,vx,vy,vz,dL,dWidth,dHeight,0,0,1);
			bm.setColor(32);
		}
		else
			dp.draw(bd);
	}
	if (bCreate)
		eraseInstance();
	
		
			
			
#End
#BeginThumbnail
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
IHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`_]FB
`

#End
