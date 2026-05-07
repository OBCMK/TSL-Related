#Version 8
#BeginDescription
/// Version 1.0   th@hsbCAD.de   19.07.2010
/// initial
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a horizontal dove tool connection between touching sub beams
/// THe beams must be assigned to an element.
/// </summary>

/// <insert Lang=de>
/// Select a set of beams and input the desired options
/// </insert>

/// History
/// Version 1.0   th@hsbCAD.de   19.07.2010
/// initial


// basics and props
	U(1,"mm");
	double dEps = U(.1);

	double dDoveA = 0;
	PropDouble dDoveD(0, U(14),T("|Dovetail Depth|"));
	PropDouble dDoveW(1, U(8.7),T("|Dovetail Width|"));
	PropInt nColor(0, 167,T("|Color|"));

	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();	

		PrEntity ssE(T("|Select Beams|"), Beam());
		if (ssE.go())
			_Beam = ssE.beamSet(); 		

		_Pt0 = getPoint(T("|Select Insertion Point|"));
		return;
	}	
//end on insert________________________________________________________________________________

// validate element
	Element el;
	for (int b = 0; b< _Beam.length(); b++)
	{
		Element elBm = _Beam[b].element();
		if (elBm.bIsValid())
		{
			el = elBm;
			break;	
		}	
		
	}
	
// standards
	if (_Beam.length()<1 || !el.bIsValid())
	{
		eraseInstance();
		return;				
	}	
	Vector3d vx,vy,vz;
	vx = el.vecX();
	vy = el.vecY();
	vz = el.vecZ();
	
	Beam bm[0];
	bm = _Beam;
	
// find start and end
	bm = vx.filterBeamsPerpendicularSort(bm);	
	int n;
	Point3d ptStart = bm[n].ptCenSolid()-vx*.5*bm[n].dD(vx);
	n=bm.length()-1;
	Point3d ptEnd = bm[n].ptCenSolid()+vx*.5*bm[n].dD(vx);
	ptStart.vis(0); ptEnd.vis(1);
	double dYHeight = vx.dotProduct(ptEnd-ptStart);
	
// reposition _Pt0 to the surface of the first layer of beams
	bm = (-vz).filterBeamsPerpendicularSort(bm);
	if (bm.length()<1)
	{
		eraseInstance();
		return;				
	}	
	_Pt0 = _Pt0 -vz*(vz.dotProduct(_Pt0 - bm[0].ptCenSolid())+.5*bm[0].dD(vz)) - vx*vx.dotProduct(_Pt0-ptStart);
	bm[3].realBody().vis(2);
	
// toolings	
	Dove dv0 (_Pt0, vy, -vx, vz, dDoveW, dYHeight*2, dDoveD, dDoveA, _kFemaleSide);		
	Dove dv1 (_Pt0, vy, -vx, -vz, dDoveW, dYHeight*2, dDoveD, dDoveA, _kFemaleSide);	
	for (int b = 0; b< bm.length(); b++)
	{
		if (vz.dotProduct(_Pt0-bm[b].ptCenSolid())>dEps)
			bm[b].addTool(dv1);	
		else
			bm[b].addTool(dv0);				
	}
	

// tool display	
	// a male dove body cannot be created straight away as a _kMaleSide is not avalailable and limited to YHeight of 750
	double dL = dYHeight;
	int x;
	if (dL>U(750))
	{
		x = dYHeight/U(750);	
		dL = U(750);
	}
	Body bd(_Pt0, vx,vy,vz,dL,dDoveW*2, dDoveD*2,1,0,0);
	Dove dvBd0 (_Pt0, vy, -vx, vz, dDoveW, dYHeight, dDoveD, dDoveA, _kMaleEnd);		
	Dove dvBd1 (_Pt0, vy, -vx, -vz, dDoveW, dYHeight, dDoveD, dDoveA, _kMaleEnd);
		bd.addTool(dvBd0);	
		bd.addTool(dvBd1);

	Body bdCopy = bd;
	for (int i=0;i<x;i++)
	{
		bdCopy.transformBy(vx*dL);
		bd.addPart(bdCopy);
	}
	if (x>0)
		bd.addTool(Cut(ptEnd,vx),0);
		
// collect openings
	Opening op[] = el.opening();
	for (int o=0;o<op.length();o++)
	{
		bd.subPart(Body(op[o].plShape(),vz*U(1000),0));
	}	

// Display
	Display dp(nColor);	
	dp.draw(bd);
	
// assignment
	assignToElementGroup(el,true,0,'T');	
			
	
	
	
	
		

#End
#BeginThumbnail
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
F`****`"BBB@`HHHH`*N:G_Q])_U[P?\`HI:**?074IT444AG_]FB
`

#End
