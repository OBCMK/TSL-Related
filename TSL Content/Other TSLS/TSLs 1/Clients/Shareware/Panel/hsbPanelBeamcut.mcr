#Version 8
#BeginDescription
Version 1.1   th@hsbCAD.de   28.05.2010

This Tsl creates a beamcut connection between a panel and a beam.
The Beamcut is either grip based openings on through beamcuts or a regular beamcut on not through connections 
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This Tsl creates a beamcut connection between a panel and a beam.
/// The Beamcut is either grip based openings on through beamcuts or a regular beamcut on not through connections
/// </summary>

/// <insert=en>
/// Select a panel and a beam
/// </insert>

/// <remark Lang=en>
/// The location of the connection can be moved at any time as long as the type of the connection will not change.
/// This means one can well move the beam or panel as long as a full opening remains as full opening or a edge beamcut
/// remains as edge beamcut or a non through remains as non through beamcut.
/// If these conditions apply one can also alter the angle of the connection by rotation
/// NOTE: any connection where the X-Axis of the beam is perpendicular to the Z-Axis of the panel is not supported.
/// </remark>

/// <property name="Gap" Lang=en>
/// The gap properties allow to specify a gap in the given direction.
/// </remark>

/// History
/// Version 1.1   th@hsbCAD.de   28.05.2010


// basics and props
	U(1,"mm");	
	double dEps = U(.1);
	
	PropDouble dGapY(0, U(0), T("|Gap|") + " Y");
	PropDouble dGapZ(1, U(0), T("|Gap|") + " Z");
	PropDouble dGap_Y(2, U(0), T("|Gap|") + " -Y");
	PropDouble dGap_Z(3, U(0), T("|Gap|") + " -Z");
	
	
// bOnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);
		
		// use the entity ref as the tsl might be created by ther tsl's	
		_Sip.append(getSip());
		_Beam.append(getBeam());
		//_Pt0 = getPoint();				
		return;
	}	

// validate
	if (_Sip.length()<1 || _Beam.length()<1|| _Beam[0].vecX().isPerpendicularTo(_Sip[0].vecZ()))
	{
		eraseInstance();
		return;
	}
	
// declare the sip
	Sip sip=_Sip[0];
	Vector3d vx,vy,vz;
	vx=sip .vecX();
	vy=sip .vecY();
	vz=sip .vecZ();	
	
	Beam bm = _Beam[0];
	
	Point3d ptOrg = sip .ptCen();
	
// the ref plane
	Plane pn(sip .ptCen() - vz*.5*sip.dD(vz),vz);	
	_Pt0 = Line(bm.ptCen(),bm.vecX()).intersect(pn,0);
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);	
	
// the section of the beam
	PLine plBm(bm.vecX());
	LineSeg lsBm(_Pt0-bm.vecY()*(dGap_Y+.5*bm.dD(bm.vecY()))-bm.vecZ()*(dGap_Z+.5*bm.dD(bm.vecZ())),
					_Pt0+bm.vecY()*(dGapY+.5*bm.dD(bm.vecY()))+bm.vecZ()*(dGapZ+.5*bm.dD(bm.vecZ())));
	plBm.createRectangle(lsBm,bm.vecY(),bm.vecZ());
	plBm.projectPointsToPlane(pn,bm.vecX());
	plBm.vis(3);
			
// get the hull
	PlaneProfile ppEnvelope = sip.plEnvelope();
	PlaneProfile ppThis = ppEnvelope;
	PlaneProfile ppBm(plBm);
	ppThis.intersectWith(ppBm);


// extract the biggest ring
	PLine plMax;
	PLine plRings[]=ppThis.allRings();
	int bIsOp[] = ppThis.ringIsOpening();
	for(int r=0;r<plRings.length();r++)
		if (!bIsOp[r] && plMax.area()<plRings[r].area())
			plMax=plRings[r];
	plMax.vis(0);	
	
	
// points
	Point3d ptEnvelope[] = sip.plEnvelope().vertexPoints(false);		
	Point3d ptTool[] = plBm.vertexPoints(false);	
		
// test if fully inside
	int bInside=true;
	for(int p=0;p<ptTool.length()-1;p++)
		if (ppEnvelope.pointInProfile(ptTool[p])!= _kPointInProfile)			
			bInside=false;

// test if intersection is complete through
	Body bdInter = sip.envelopeBody();
	Body bdInterLong = sip.envelopeBody();
	Body bdBmLong = bm.envelopeBody();
	bdInter.intersectWith(bdBmLong);
	CoordSys csStretch;
	csStretch.setToAlignCoordSys(bm.ptCen(),bm.vecX(),bm.vecY(),bm.vecZ(),bm.ptCen(),bm.vecX()*10,bm.vecY(),bm.vecZ());
	bdBmLong.transformBy(csStretch);
	bdInterLong.intersectWith(bdBmLong);
	
	bdInter.transformBy(vx*U(200));
	bdInterLong.vis(4);
	bdInter.vis(40);
	
	
	Point3d ptIntExtr[] = bdInter.extremeVertices(vz);
	int bIsThrough=true;
	if (ptIntExtr.length()>1 && (abs(abs(vz.dotProduct(ptIntExtr[0]-ptIntExtr[1]))-sip.dD(vz))>dEps || abs(bdInter.volume()-bdInterLong.volume())>dEps))
		bIsThrough=false;

// override the type as defined on creation	
	if (_Map.hasInt("isThrough"))
		bIsThrough = _Map.getInt("isThrough");
	else
		_Map.setInt("isThrough",bIsThrough);	


// *****************
// if the connection is through manipulate the sip by adding an opening and stretching grips
	if(bIsThrough)
	{			
	// append a perp opening first
		if (plMax.area()>pow(dEps,2) && _bOnDbCreated)
			sip.addOpening(plMax,false);
			
	// compare outline of tool and envelope segments
		if (bInside)
		{
			for(int q=0;q<ptTool.length()-1;q++)	
			{
				ptTool[q].vis(q);
				Vector3d vxSegTool,vySegTool;
				LineSeg lsTool(ptTool[q],ptTool[q+1]);
				vxSegTool = ptTool[q+1]-ptTool[q];
				vxSegTool.normalize();	
				vySegTool = vxSegTool.crossProduct(vz);
				if (ppBm.pointInProfile(lsTool.ptMid()+vySegTool*U(1))==_kPointOutsideProfile)
					vySegTool*=-1;	
	
				Point3d ptStretch = lsTool.ptMid();
				if (_Map.hasVector3d("vq"+q))
					ptStretch =_PtW+_Map.getVector3d("vq"+q);
				sip.stretchEdgeTo(ptStretch,Plane(lsTool.ptMid(),bm.vecD(vySegTool)));
				
				// store the ptStretch as absolute vec
				_Map.setVector3d("vq"+q,lsTool.ptMid()-_PtW);
				
			}// next q		
		}
		else
		{
			for(int q=0;q<ptTool.length()-1;q++)	
			{
				Vector3d vxSegTool,vySegTool;
				LineSeg lsTool(ptTool[q],ptTool[q+1]);
				vxSegTool = ptTool[q+1]-ptTool[q];
				vxSegTool.normalize();	
				vySegTool = vxSegTool.crossProduct(vz);
				if (ppBm.pointInProfile(lsTool.ptMid()+vySegTool*U(1))==_kPointOutsideProfile)
					vySegTool*=-1;	
							
				Point3d ptStretch = lsTool.ptMid();
				if (_Map.hasVector3d("vp"+q))
				{
					ptStretch =_PtW+_Map.getVector3d("vp"+q);
					sip.stretchEdgeTo(ptStretch ,Plane(lsTool.ptMid(),bm.vecD(vySegTool)));
					_Map.setVector3d("vp"+q,lsTool.ptMid()-_PtW);					
				}
				else
				{				
					for(int p=0;p<ptEnvelope.length()-1;p++)
					{
						Vector3d vxSeg,vySeg;
						LineSeg ls(ptEnvelope[p],ptEnvelope[p+1]);
						vxSeg = ptEnvelope[p+1]-ptEnvelope[p];
						vxSeg.normalize();	
						vySeg = vxSeg.crossProduct(vz);
						if (!ppEnvelope.pointInProfile(ls.ptMid()+vySeg*U(1))==_kPointOutsideProfile)
							vySeg*=-1;	
						vySeg.vis(ls.ptMid(),p);	
		
						// compare with envelope segment
						if (vxSeg.isParallelTo(vxSegTool) && 
							 vySeg.isCodirectionalTo(vySegTool) &&
							 abs(vySeg.dotProduct(ls.ptMid()-lsTool.ptMid()))<U(1))		
						{
						
							sip.stretchEdgeTo(ptStretch ,Plane(lsTool.ptMid(),bm.vecD(vySegTool)));
							_Map.setVector3d("vp"+q,lsTool.ptMid()-_PtW);					
						}
					}// next p
				}
			}// next q
		}
	// Display
		Display dp(5);
		dp.draw(plBm);		
	}	
// END if the connection is through manipulate the sip by adding an opening and stretching grips

// beamcut like
	else
	{
		BeamCut bc(bm.ptCen(),bm.vecX(),bm.vecY(),bm.vecZ(), bm.solidLength(),bm.dD(bm.vecY())+dGapY+dGap_Y,bm.dD(bm.vecZ())+dGapZ+dGap_Z,0,0,0);
		bc.transformBy(bm.vecY()*.5*(dGapY-dGap_Y)+bm.vecZ()*.5*(dGapZ-dGap_Z));
		bc.cuttingBody().vis(3);
		sip.addTool(bc);
		//bdInter.vis(4);
		
		Vector3d vxBc = bm.vecX();
		if (vxBc.dotProduct(ptIntExtr[0]-bm.ptCen())<0)
			vxBc*=-1;
		vxBc.vis(bm.ptCen(),2);
		
		Plane pnBc = pn;
		if (vz.dotProduct(vxBc)<0)
			pnBc.transformBy(vz*sip.dD(vz));
		Body bdBc =bc.cuttingBody();
		bdBc.intersectWith(sip.envelopeBody());
		PlaneProfile ppBc = bdBc.extractContactFaceInPlane(pnBc,dEps);
		ppBc.vis(4);	

	// Display
		Display dp(3);
		dp.draw(ppBc);	
		
	}					
		
			
			
			
					
		
#End
#BeginThumbnail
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
:HHHH`****`"BBB@`HHHH`****`"BBB@#_]F*
`

#End
