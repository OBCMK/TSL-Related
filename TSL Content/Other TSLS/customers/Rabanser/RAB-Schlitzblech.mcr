#Version 7
#BeginDescription
Version 1.3   th@hsbCAD.de   17.10.2008

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
//basics and props
	U(1,"mm");
	String sArNY[] = {T("|No|"), T("|Yes|")};
	
	PropDouble dW0(0, U(100), T("|Width|") + " " + T("|Front Plate|"));
	PropDouble dH0(1, U(100), "   " + T("|Height|") + " " + T("|Front Plate|"));
	PropDouble dT0(2, U(10), "   " + T("|Thickness|") + " " + T("|Front Plate|"));
	PropDouble dGap0(3, U(10), "   " + T("|Gap|") + " " + T("|Front Plate|"));	
	PropDouble dExtraDepth(4, U(10), "   " + T("|Extra Depth|") + " " + T("|Front Plate|"));	
	PropDouble dOffsetY(5, U(0),"   " + T("|Offset Y|"));
	PropDouble dOffsetZ(6, U(0),"   " + T("|Offset Z|"));

	PropDouble dDiameterFront(7,U(16),T("|Diameter Drills|"));
	PropInt nRowDrillFront(1,2,"   " + T("|Rows|"));
	PropInt nColDrillFront(2,3,"   " + T("|Columns|"));
	PropDouble dRowDist(8,U(30),"   " + T("|Rows Offset|"));
	PropDouble dColDist(9,U(30),"   " + T("|Columns Offset|"));	
	PropDouble dRotationFront(15,0,"   " + T("|Rotation|"));	
		
	String sArRelief[] = {T("|not rounded|"),T("|rounded|"),T("|relief|"),T("|rounded with small diameter|"),T("|relief with small diameter|"),T("|rounded|")};
	int nArRelief[] ={_kNotRound, _kRound, _kRelief, _kRoundSmall,_kReliefSmall,_kRounded};
	PropString sRelief(1, sArRelief, "   " + T("|Tooling|")+ " " + T("|Front Plate|"));	
	String sArFrontBeamcut[] = {T("|Normal|"), T("|Open at Top|")};
	PropString sFrontBeamcut(5,sArFrontBeamcut,T("Front Beamcut"));
	String sArConType[] = {T("|Milled in female beam|"), T("|Milled in male beam|"), T("|Visible Gap|")};
	PropString sConType(2,sArConType,T("Connection Type"));

	
	PropDouble dW1(10, U(100), T("|Width|") + " " + T("|Slot Plate|"));
	PropDouble dH1(11, U(100), "   " + T("|Height|") + " " + T("|Slot Plate|"));
	PropDouble dT1(12, U(10), "   " + T("|Thickness|") + " " + T("|Slot Plate|"));
	PropDouble dGap1(13, U(1), "   " + T("|Gap|") + " " + T("|Slot Plate|"));	
	PropDouble dOffsetZ1(14, U(0),"   " + T("|Offset Z|") + " " + T("|Slot Plate|"));
	String sArSlotAlignment[] = {T("|Perpendicular|") + " " + T("|Female|"),T("|Perpendicular|") + " " + T("|Male|")};
	PropString sSlotAlignment(3,sArSlotAlignment,T("Slot Alignment"));						

	PropDouble dDiameterSlot(16,U(16),T("|Diameter Drills Slot|"));
	PropInt nRowDrillSlot(3,2,"   " + T("|Rows|")+" ");
	PropInt nColDrillSlot(4,3,"   " + T("|Columns|")+" ");
	PropDouble dRowDistSlot(17,U(30),"   " + T("|Rows Offset|")+" ");
	PropDouble dColDistSlot(18,U(30),"   " + T("|Columns Offset|")+" ");

	PropString sDrillFemale(4,sArNY,T("|Drill Female Beam|"));
			
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,3,T("|Color|"));	
			
// on insert
	if (_bOnInsert){
		showDialog();
	  	PrEntity ssE(T("Select male beam(s)"), Beam());
		Beam ssBeams[0];
  		if (ssE.go()) {
			ssBeams= ssE.beamSet();
  			reportMessage ("\nNumber of beams selected: " + ssBeams.length());
  		}
		Beam bmFemale = getBeam(T("Select female beam"));	

	// declare the tsl props
		TslInst tslNew;
		Beam bmAr[2];// t-connection
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		String sScriptname = scriptName();
		Map mapTsl;

		sArProps.append(sDimStyle);
		sArProps.append(sRelief);
		sArProps.append(sConType);
		sArProps.append(sSlotAlignment);
		sArProps.append(sDrillFemale);
		sArProps.append(sFrontBeamcut);				

		dArProps.append(dW0);
		dArProps.append(dH0);
		dArProps.append(dT0);
		dArProps.append(dGap0);
		dArProps.append(dExtraDepth);
		dArProps.append(dOffsetY);
		dArProps.append(dOffsetZ);
		dArProps.append(dDiameterFront);
		dArProps.append(dRowDist);
		dArProps.append(dColDist);
		dArProps.append(dW1);
		dArProps.append(dH1);
		dArProps.append(dT1);
		dArProps.append(dGap1);
		dArProps.append(dOffsetZ1);
		dArProps.append(dRotationFront);
		dArProps.append(dDiameterSlot);		
		dArProps.append(dRowDistSlot);	
		dArProps.append(dColDistSlot);	
								
		nArProps.append(nColor);
		nArProps.append(nRowDrillFront);
		nArProps.append(nColDrillFront);
		nArProps.append(nRowDrillSlot);
		nArProps.append(nColDrillSlot);

		
										
		bmAr[1] = bmFemale;
		int nInvalid;
		for(int i = 0; i < ssBeams.length(); i++)
		{
			if (ssBeams[i].vecX().isParallelTo(bmFemale.vecX()))
			{
				nInvalid++;
				continue;	
			}
			bmAr[0] = ssBeams[i];
			// create tsl
			tslNew.dbCreate(sScriptname, _XU,_YU,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance			
		}	
		if (nInvalid == 1)
			reportMessage("\n" + nInvalid + " " + T("|connection is invalid.|") + T("|Selected beams are parallel."));
		else if (nInvalid > 1)	
			reportMessage("\n" + nInvalid + " " + T("|connections are invalid.|") + T("|Selected beams are parallel."));
			
		
		eraseInstance();			
		return;
	}	
// end on insert________________________________
	

// add triggers
	String sTrigger[] = {T("|Add Beam|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger 0: add beam
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
		_Beam.append(getBeam());

// Beams
	Beam bmMale[0],bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];	
	
	bmMale.append(_Beam[0]);
	for (int i = 2; i<_Beam.length(); i++)	
		bmMale.append(_Beam[i]);
				
// Vectors
	Vector3d vxFront, vyFront, vzFront;

// ints
	int nRelief = nArRelief[sArRelief.find(sRelief,0)];
	int nConType = sArConType.find(sConType,0);
	int nSlotAlignment= sArSlotAlignment.find(sSlotAlignment,0);	
	int nDrillFemale= sArNY.find(sDrillFemale,0);	
	int nFrontBeamcut= sArFrontBeamcut.find(sFrontBeamcut,0);	

// Display
	Display dp(nColor);
		
// cut
	Cut ct(_Pt0,_Z1);
	// visible gap
	if(nConType==2)
		ct = Cut(_Pt0-_Z1*dT0,_Z1);	
	bm0.addTool(ct,1);

// slot vecs
	Vector3d vxSlot,vySlot, vzSlot;
	vxSlot = _X0;
	vySlot = _Y0;
	vzSlot = _Z0;
	if (nSlotAlignment==0)
	{
		vxSlot = _X0.crossProduct(_Y1).crossProduct(-_Y1);
		vzSlot = bm1.vecD(_Z0);
		vySlot = vxSlot.crossProduct(-vzSlot);
	}
	vxSlot.vis(_Pt0+_X0*U(50),20);
	vySlot.vis(_Pt0+_X0*U(50),20);
	vzSlot.vis(_Pt0+_X0*U(50),20);
		
// Body
	Body bd, bdFront, bdSlot;
	Vector3d vtBd, vtTool;	
	int nEndType = _kFemaleSide;
	int nSide = 1;
	Beam bmTool = bm0;

	vxFront = _Z1;
	vyFront = _Z0.crossProduct(_Z1);
	vzFront = _Z0;	
// House in female	
	if(nConType==0)
	{

		bmTool = bm1;
		vxFront = _Z1;
		vyFront = _X1;
		vzFront = _Y1;
		
		vtBd = _Z1*(dExtraDepth+dT0);
		vtTool = _Z1*(dExtraDepth);		
		
	}	
	else if(nConType==1)
	{
		vtBd = -_Z1*dExtraDepth;
		vtTool = -_Z1*(dExtraDepth);		
		nEndType = _kFemaleEnd;
		nSide =-1;

	}		
	

	CoordSys csRot;
	csRot.setToRotation(dRotationFront,_Z1,_Pt0);	
	vyFront.transformBy(csRot);		
	vzFront.transformBy(csRot);
	
	vxFront.vis(_Pt0,1);
	vyFront.vis(_Pt0,3);
	vzFront.vis(_Pt0,150);
		
// Front Plate and house
	double dW,dH,dT;
	dW = dW0 + dGap0;
	dH = dH0 + dGap0;
	dT = dT0;		
	_Pt0.vis(1);
	if (dW>0 && dH>0 && dT>0)
	{
		bdFront=Body(_Pt0 , vyFront, vzFront, vxFront, dW0,dH0, dT0, 0,0,-1);
		bdFront.transformBy(vzFront*dOffsetZ+vyFront*dOffsetY);
		// drills
		Drill dr(_Pt0+_Z1*bm1.dD(_Z1),_Pt0-_Z1*dT0, dDiameterFront/2);
		dr.transformBy(-vyFront*((nColDrillFront-1)*dColDist)/2-vzFront*((nRowDrillFront-1)*dRowDist)/2);
		dr.transformBy(vzFront*dOffsetZ+vyFront*dOffsetY);
		for(int i=0;i<nColDrillFront;i++)
		{
			for(int j=0;j<nRowDrillFront;j++)
			{
				//dr.cuttingBody().vis(4);
				bdFront.addTool(dr);
				if (nDrillFemale)
					bm1.addTool(dr);
				dr.transformBy(vzFront*dRowDist);	
			}	
			dr.transformBy(-vzFront*nRowDrillFront*dRowDist);
			dr.transformBy(vyFront*dColDist);
		}
		if (nFrontBeamcut)
			dH += bm0.dD(vzFront);
		if(nConType!=2)
		{
			House hs(_Pt0 , vyFront, vzFront, nSide*vxFront, dW,dH, dT0*2, 0,0,0);//
			hs.setEndType(nEndType);
			hs.setRoundType(nRelief);
			hs.transformBy(vtTool);
			hs.transformBy(vzFront*dOffsetZ+vyFront*dOffsetY);
			if (nFrontBeamcut)
				hs.transformBy(vzFront*.5*bm0.dD(vzFront));
			bmTool.addTool(hs);
		}
	}
		
// Slot plate and Slot
	dW = dW1;
	dH = dH1;
	dT = dT1;
	if (dW>0 && dH>0 && dT>0)
	{
		bdSlot =Body(_Pt0, vySlot, vxSlot, vzSlot, dT,dW*2, dH, 0,0,0);	

		// drills
		Drill dr(_Pt0+.6*vySlot*bm0.dD(vySlot),_Pt0-.6*vySlot*bm0.dD(vySlot), dDiameterSlot/2);
		dr.transformBy(-vxSlot*.5*dW);
		dr.transformBy(-vxSlot*((nColDrillSlot-1)*dColDistSlot)/2-vzSlot*((nRowDrillSlot-1)*dRowDistSlot)/2);
		dr.cuttingBody().vis(5);
		for(int i=0;i<nColDrillSlot;i++)
		{
			for(int j=0;j<nRowDrillSlot;j++)
			{
				//dr.cuttingBody().vis(1);
				if (!dr.cuttingBody().hasIntersection(bdFront))
				{
					bdSlot.addTool(dr);
					bm0.addTool(dr);	
				}
				dr.transformBy(vzSlot*dRowDistSlot);	
			}	
			dr.transformBy(-vzSlot*nRowDrillSlot*dRowDistSlot);
			dr.transformBy(vxSlot*dColDistSlot);
		}
		bdSlot.transformBy(_Y1 *dOffsetZ1);
		bdSlot.addTool(Cut(_Pt0-_Z1*dT0,_Z1),0);
		
		Slot slot(_Pt0, vxSlot , vySlot , vzSlot ,dW*2, dT+dGap1, dH*2, 0,0,0);//
		slot.transformBy(vtBd);
		slot.transformBy(_Y1 *dOffsetZ1+vzSlot*-.5*dH1);
		//slot.cuttingBody().vis(3);
		bm0.addTool(slot);
	}	
	
// draw
	if (bdFront.volume() >U(1)*U(1)*U(1))
		bd.addPart(bdFront);
	if (bdSlot.volume() >U(1)*U(1)*U(1))
		bd.addPart(bdSlot);
	bd.transformBy(vtBd);
	dp.draw(bd);	

	
	

#End
#BeginThumbnail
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
+`****`"BBB@#_]F*
`


#End
