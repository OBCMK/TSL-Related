#Version 8
#BeginDescription







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 9
#KeyWords 
#BeginContents
// basics and prop
	U(1,"mm");
	double dEps = U(0.1);

// properties
	int nZones[] = {-99,-5,-4,-3,-2,-1,0,1,2,3,4,5,-99};
	String sZoneName = T("|Zone|");
	PropInt nZone(0, nZones, sZoneName,6);	
	
	String sTargets[] = {T("|ByZone|"), T("|Beam|"), T("|Sheet|")};//, T("|Panel|")};	
	String sTargetName = T("|Target Object|");
	PropString sTarget(0, sTargets, sTargetName);

	// length properties
	PropString sDummyX(50, "", T("|Length|") + " " + T("|Properties|"));
	sDummyX.setReadOnly(true);
		
	String sEntryName = "   " +T("|Catalog Entry|");			
	String sTools[] = {T("|Unchanged|"), T("|Stretch|"), T("|Split|"),T("|Remove on Intersection|")};	

// declare displaying bodies
	double dSize = U(30);
	Body bdX, bodies[0];
	// Unchanged
	bdX=Body(_PtW-_XW*.01*dSize,_PtW+_XW*.01*dSize,.15*dSize);
	bdX.subPart(Body(_PtW-_XW*.01*dSize,_PtW+_XW*.01*dSize, .1*dSize));
	bodies.append(bdX);	
	// Stretch
	bdX=Body(_PtW,_PtW+_XW*.5*dSize, .05*dSize);
	bdX.addPart(Body(_XW*.5*dSize,_XW*dSize, .15*dSize,dEps));
	bodies.append(bdX);	
	bodies.append(bdX);	
	bodies.append(bdX);	

	String sToolTexts[] = {"O", "<-", "||","X"};	
	String sTool1Name = "   " +T("|Tool|") + " 1";
	PropString sTool1(1, sTools, sTool1Name);	
	String sTsl1Name ="   " + T("|TSL|");
	PropString sTsl1(2, "", sTsl1Name );	
	PropString sEntry1(3, "", sEntryName);	
	
	sEntryName+=" ";
	String sTool2Name = "   " +T("|Tool|") + " 2";
	PropString sTool2(4, sTools, sTool2Name);	
	String sTsl2Name = "   " +T("|TSL|") +" ";
	PropString sTsl2(5, "", sTsl2Name );	
	PropString sEntry2(6, "", sEntryName);	
	
	// width properties
	PropString sDummyY(51, "", T("|Cross Section|")+ " " + "(Y)");
	sDummyY.setReadOnly(true);
	String sFactorYName="   " + T("|Factor|");
	PropDouble dYFactor(0, 0, sFactorYName);
	dYFactor.setDescription(T("|Defines the Y-dimension in relation to the zone.|") + " " + T("|0 = unchanged, y>0 = y * dY of Zone Definition|"));
	String sWidthDeltaName="   " + T("|Delta|");
	PropDouble dYFactorDelta(1, 0, sWidthDeltaName);
	dYFactorDelta.setDescription(T("|Defines an additional width.|"));


	// Height properties
	PropString sDummyZ(52, "",  T("|Cross Section|")+ " " + "(Z)");
	sDummyZ.setReadOnly(true);
	String sFactorZName="   " +T("|Factor|")+" ";
	PropDouble dZFactor(2, 0, sFactorZName);
	dZFactor.setDescription(T("|Defines the Z-dimension in relation to the zone.|") + " " + T("|0 = unchanged, z>0 z * dZ of Zone Definition|"));
	String sHeightDeltaName="   " + T("|Delta|")+ "  ";
	PropDouble dZFactorDelta(3, 0, sHeightDeltaName);
	dZFactorDelta.setDescription(T("|Defines an additional Height.|"));

	PropString sDummyAlignment(53, "", T("|Alignment|") + " " + T("|Properties|"));
	sDummyAlignment.setReadOnly(true);
	
	String sAlignments[] = {T("|Reference Side|"), T("|Axis|"), T("|Outer Side|")};
	String sHeightAlignmentName = "   " +T("|Alignment|") + " ";
	PropString sHeightAlignment(7, sAlignments, sHeightAlignmentName);	
		
	String sHeightOffsetName="   " + T("|Offset|" );
	PropDouble dZOffset(4, 0, sHeightOffsetName);
	dZOffset.setDescription(T("|Defines an additional offset in Height.|"));	
	
	String sModeKey = 	"isReplicatorDefinition";
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
				
		PrEntity ssE(T("|Select beam(s)|"), Beam());
		if (ssE.go())
			_Beam= ssE.beamSet();
		_Pt0 = getPoint();
		// flag this to be a ruleDefinition
		_Map.setInt(sModeKey,true);
		return;
	}

// validate
	if (_Beam.length()<1)
	{
		eraseInstance();
		return;	
	}

// standards
	Beam bm = _Beam[0];
	assignToGroups(bm);
	Vector3d vx = bm.vecX();
	Vector3d vy = bm.vecY();
	Vector3d vz = bm.vecZ();
	
// mode
	int bIsReplicatorDefinition = _Map.getInt(sModeKey);		
	
// ints
	int nTool1 = sTools.find(sTool1);
	int nTool2 = sTools.find(sTool2);
	int nHeightAlignment= sAlignments.find(sHeightAlignment)-1;
	
// get dimensions
	double dY = bm.dD(vy);
	double dZ = bm.dD(vz);
	if (dYFactor==0) dY +=dYFactorDelta;
	if (dZFactor==0) dZ +=dZFactorDelta;
	

	CoordSys csA;	
// on rep def
	if (bIsReplicatorDefinition)
	{
	// write relation data
		Map mapRelation;
		mapRelation.setDouble("YFactor",dYFactor);
		mapRelation.setDouble("ZFactor",dZFactor);
		mapRelation.setDouble("YFactorDelta",dYFactorDelta);
		mapRelation.setDouble("ZFactorDelta",dZFactorDelta);
		mapRelation.setInt("Zone",nZone);
		mapRelation.setDouble("ZFlag",nHeightAlignment);
		mapRelation.setDouble("ZOffset",dZOffset);						
		
	// points
		Point3d ptCen, pt1,pt2;
		
		Display dp(1);
		double dTxtH = U(40);
		dp.textHeight(dTxtH);
		
	// dX
		String sTxtX1 = sToolTexts[nTool1],sTxtX2=sToolTexts[nTool2];
		Vector3d vec = vx*2.5*dTxtH;
		if (nTool2 == 1) sTxtX2="->";
		
		for (int i=_Beam.length()-1;i>=0;i--)
		{
		// store relation data	
			_Beam[i].setSubMap("RepRelation", mapRelation);
			
			ptCen = _Beam[i].ptCen();
			double dL = _Beam[i].solidLength();
			pt1	=ptCen-vx*.5*dL;
			pt2	=ptCen+vx*.5*dL;	
			
			dp.color(1);
			csA.setToAlignCoordSys(_PtW,_XW,_YW,_ZW,pt1,-vx, vy, -vz);
			Body bd=bodies[nTool1];
			bd.transformBy(csA);
			dp.draw(bd);

			csA.setToAlignCoordSys(_PtW,_XW,_YW,_ZW,pt2,vx, vy, vz);
			bd=bodies[nTool2];
			bd.transformBy(csA);
			dp.draw(bd);	
			
			dp.draw(PLine(ptCen,ptCen+vx*dSize));
			dp.color(3);
			dp.draw(PLine(ptCen,ptCen+vy*dSize));	
			dp.color(150);
			dp.draw(PLine(ptCen,ptCen+vz*dSize));								
			//dp.draw(sTxtX1, pt1, vx,vy,-1.5,0);
			//dp.draw(sTxtX2, pt2, vx,vy,1.5,0);
		}
		ptCen=_Pt0;
		
		if (sTsl1.length()>0)dp.draw(sTsl1, pt1-vec, vx,vy,-1,1.2,_kDevice);
		if (sEntry1.length()>0)dp.draw(sEntry1, pt1-vec, vx,vy,-1,-1.2,_kDevice);
				
		if (sTsl2.length()>0)dp.draw(sTsl2, pt2+vec, vx,vy,1,1.2,_kDevice);		
		if (sEntry2.length()>0)dp.draw(sEntry2, pt2+vec, vx,vy,1,-1.2,_kDevice);
				
	// dY
		dp.color(3);

		String sTxtY = T("|Width|") +" = " + dY;
		if (dYFactor >0) 
		{
			sTxtY = T("|Width|") + " = " + T("|Width|") +" x " + dYFactor;
			if (dYFactorDelta >0) sTxtY += " + " + dYFactorDelta;
			else if (dYFactorDelta <0) sTxtY += " " + dYFactorDelta;
		}
		dp.draw(sTxtY, ptCen, vx,vy,0,3,_kDevice);	

	// dZ
		dp.color(150);

		String sTxtZ = bm.dD(vz);
		if (dZFactor >0)
		{
			sTxtZ = T("|Height|") +" = " +T("|Height|") + " " + sZoneName+" x " + dZFactor;		
			if (dZFactorDelta >0) sTxtZ += " + " + dZFactorDelta;
			else if (dZFactorDelta <0) sTxtZ += " " + dZFactorDelta;
		}
		dp.draw(sTxtZ, ptCen, vx,vy,0,-3,_kDevice);			
		
	// Zone		
		dp.color(2);	
		dp.draw(sZoneName+ " " + nZone, ptCen, vx,vy,1,0,_kDevice);
		double dXLine = 3*dTxtH;			
		PLine pl(ptCen, ptCen-vx*dXLine);
		pl.transformBy(vx*-dTxtH - vy*.5*dTxtH);
		PLine plCirc;
		double dRadius = .25*dTxtH;
		plCirc.createCircle(ptCen,vz, dRadius);
		plCirc.transformBy(-vx*(.5*dXLine+dTxtH));
		plCirc.transformBy(nHeightAlignment*vy* dRadius+vy*dZOffset);//.5*(dZFactor*dTxtH+dTxtH));
		dp.draw(pl);	
		dp.draw(plCirc);
		
		// arrow
		if (abs(dZOffset)>dEps)
		{
			Point3d pt = ptCen-vx*(.5*dXLine+dTxtH)+nHeightAlignment*vy* .5*dTxtH;
			PLine plArrow;
			plArrow.addVertex(pt);
			plArrow.addVertex(plCirc.closestPointTo(pt));
			
			dp.draw(plArrow);
		}
		
		pl.transformBy(vy*dTxtH);
		dp.color(4);
		dp.draw(pl);
			
		
	}









#End
#BeginThumbnail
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
2^E*M5J023>_8JE"$GHMNY__9
`


#End
