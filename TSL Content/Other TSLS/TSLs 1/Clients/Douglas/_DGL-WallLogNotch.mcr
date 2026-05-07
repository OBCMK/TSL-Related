#Version 7
#BeginDescription
Version 1.6   29.08.2005   th@hsbcad.de
   - new option 'dove end gap' shortens male dove
Version 1.5   22.08.2005   th@hsbcad.de
   - new option 'dove gap' enlarges female dove milling
Version 1.4   17.08.2005   th@hsbcad.de
   - new option ' use half angle' will set some of the properties
     automaticly and restrict some values
   - dove creation controlled by minimal value of ground of housing
   - new option 'create dove' will create faster cuts at the end of the
     log if set to 'no'
Version 1.3   16.08.2005   th@hsbcad.de
   - new option 'Extra Width Base of Dove' extends the base of the dove and
     calculates angle of side millings regarding to it.
   - requieres '_DGL-LogHousedDoveNotch.mcr' version 1.4
Version 1.2   12.08.2005   th@hsbCAD.de
   - Top Milling now consists of two seperate millings which can
     be adjsuted individually
   - latereal offset of dovetail has being introduced
   - requieres '_DGL-LogHousedDoveNotch.mcr' version 1.3
Version 1.1   11.08.2005   th@hsbCAD.de
   - Top Milling now dependent from predefined profile
   - Properties of Top Mill removed
   - Element selection enhanced
Version 1.0   08.08.2005   th@hsbCAD.de
   - creates an alternating log notch between two elements
   - requires tsl '_DGL-LogHousedDoveNotch.mcr' being imported  to the dwg
     for execution
   - the wall outlines must intersect in order to determine a valid connection







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};
	PropDouble dDepthHs(0, U(30), T("Depth House"));
	PropDouble dXWidth(1, U(60), T("Dove Width"));
	PropDouble dGap(12, U(0), T("Dove Gap"));
	PropDouble dGapEnd(15, U(0), T("Dove End Gap"));
	PropDouble dYHeight(2, U(150), T("Dove Height"));
	PropDouble dZDepth(3, U(35), T("Dove Depth"));
	PropDouble dAlfa(4, U(3), T("Angle"));
	PropDouble dOffset(8, U(0), T("Dove Lateral Offset"));	
	PropDouble dExtraWidth(11, U(0), T("Extra Width Base of Dove"));
	PropString sWithDove(3, sArNY, T("Create Dove"),1);
	PropString sHalfAngle(2, sArNY, T("Use half angle"),1);	

		
	PropDouble dWidthTop(5, U(20), T("Width of Top Mill"));
	PropDouble dHeightTop(6, U(20), T("Height  of Top Mill"));						
	PropDouble dOffTop(7, U(32), T("Offset Top Mill to Edge"));
	PropDouble dOffTop1(10, U(0), T("Offset Rotated Mill to Edge"));
	PropDouble dAngleTop(9, 22.823696, T("Angle Top Mill"));
	
	String sArSide[] = {T("Left"), T("Right")};
	String sArIconSide[] = { T("Icon"), T("Opposite Icon")};
	PropString sSide(1, sArIconSide, T("Side of Top Mill"));							
	
	PropDouble dStartHeight(13,U(0), T("Start at Height"));
	PropDouble dEndHeight(14,U(0), T("End at Height") + " " + T("(0 = full height)"));	


	//PropString sFirstLog(2, sArNY, T("No bottom mill first log"));
	//PropString sLastLog(3, sArNY, T("No top mill last log"));

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		String sMsg = T("Select Element(s)")  + ", 2 " + T("more to select");
		while (_Element.length() < 2){
			PrEntity ssE(sMsg , ElementLog());
			if(ssE.go()==_kOk){
				_Element.append(ssE.elementSet());
				sMsg =  T("Select Element(s)") + ", " + (2 - _Element.length()) + " " + T("more to select");
			}
			/*if (_Element.length() >=2)
				break;*/
		}

		if (_Element.length() >= 2){
			if(_Element[0].coordSys().vecX().isParallelTo(_Element[1].coordSys().vecX())){
				reportMessage("\n" + T("Invalid Selection of Elements"));
				eraseInstance();
			}
		}
		else
			eraseInstance();			

		showDialog();


	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards

	if (_Element.length() < 2)
	 return;
	
	Element el[0];
	for (int i = 0; i < _Element.length(); i++)
		el.append(_Element[i]);
	CoordSys cs[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	double dElW[0];
	for (int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		ptOrg.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		dElW.append(el[i].zone(0).dH());
	}
	

	
	_Pt0 = Line(ptOrg[0] - vz[0] * 0.5 * dElW[0], 
	vx[0]).intersect(Plane(ptOrg[1], vz[1]),-0.5 * dElW[1]);
	
// get outlines
	int bIsLeft[el.length()];
	for (int i = 0; i < el.length(); i++){
		Point3d ptOL[]= el[i].plOutlineWall().vertexPoints(TRUE);
		Point3d ptMid;
		ptMid.setToAverage(ptOL);
		if (vx[i].dotProduct(ptMid - _Pt0) < 0)
			bIsLeft[i] = 0;
		else
			bIsLeft[i] = 1;
	}	
	
// find side
	int nSide = sArIconSide.find(sSide,0);
	String sMySide[el.length()];
	for (int i = 0; i < el.length();i++)
		sMySide[i] = sArSide[bIsLeft[i]];
	if (nSide == 1)
		sMySide.swap(0,1);
	
	
// draw symbol
	Display dpPlan(nColor);
	PLine plCirc;
	plCirc.createCircle(_Pt0, _ZW, 0.25 * dElW[0]);
	dpPlan.draw(plCirc);	
	/*
	plPlan.addVertex(_Pt0); 
	plPlan.addVertex(_Pt0 + vz[0] * 0.5 * el[0].zone(0).dH() + vx[0] * 0.5 * dWidthSide); 
plPlan.vis(1);*/

// collect and sort beams
	Beam bmAll0[0], bmAll1[0];
	bmAll0 = el[0].beam();
	bmAll1 = el[1].beam();
	bmAll0 = vy[0].filterBeamsPerpendicularSort(bmAll0);
	bmAll1 = vy[1].filterBeamsPerpendicularSort(bmAll1);
	
	


	
// collect beams on intersection
	Point3d ptC[] = el[0].plOutlineWall().intersectPoints(ptOrg[1], vx[1]);
	ptC.append(el[0].plOutlineWall().intersectPoints(ptOrg[1] - vz[1] * dElW[1], -vx[1]));
	PLine plC(vy[0]);
	for (int i = 0; i < ptC.length(); i++)
		plC.addVertex(ptC[i]);
	Body bdC(plC, vy[0]* U(30000), 0);
	bdC.vis(6);
	
	Beam bm0[0], bm1[0];
	for (int i = 0; i < bmAll0.length(); i++){
		double dMyStartHeight, dMyEndHeight;
		dMyStartHeight = vy[0].dotProduct(bmAll0[i].ptCen() - _Pt0) - 0.5 * bmAll0[i].dD(vy[0]);
		dMyEndHeight = vy[0].dotProduct(bmAll0[i].ptCen() - _Pt0) + 0.5 * bmAll0[i].dD(vy[0]);	
		if (bdC.hasIntersection(bmAll0[i].envelopeBody()) &&
			(dMyStartHeight >= dStartHeight - U(0.01) && (dMyEndHeight <= dEndHeight || dEndHeight == 0)))
			bm0.append(bmAll0[i]);
	}
	for (int i = 0; i < bmAll1.length(); i++){
		double dMyStartHeight, dMyEndHeight;
		dMyStartHeight = vy[0].dotProduct(bmAll1[i].ptCen() - _Pt0) - 0.5 * bmAll1[i].dD(vy[0]);
		dMyEndHeight = vy[0].dotProduct(bmAll1[i].ptCen() - _Pt0) + 0.5 * bmAll1[i].dD(vy[0]);	
		if (bdC.hasIntersection(bmAll1[i].envelopeBody()) &&
			(dMyStartHeight >= dStartHeight - U(0.01) && (dMyEndHeight <= dEndHeight || dEndHeight == 0)))
			bm1.append(bmAll1[i]);	
	}
	
	if (_bOnDebug){
		for (int i = 0; i < bm0.length(); i++)	
			bm0[i].realBody().vis(32);
		for (int i = 0; i < bm1.length(); i++)	
			bm1[i].realBody().vis(34);
	}
// on construction
	if (_bOnElementConstructed || _bOnInsert){

	// declare tsl props
		TslInst tsl;
		String sScriptName = "_DGL-LogHousedDoveNotch"; // name of the script
		Vector3d vecUcsX = vx[0];
		Vector3d vecUcsY = vy[0];
		Vector3d vecUcsZ = vz[0];
		Beam lstBeams[0];
		Entity lstEnts[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		lstPropInt.append(nColor);//				0	color
	
		lstPropDouble.append(dDepthHs);//		0	Depth House
		lstPropDouble.append(dXWidth);//			1	Dove Width
		lstPropDouble.append(dYHeight);//		2	Dove Height	
		lstPropDouble.append(dZDepth);//			3	Dove Depth					
		lstPropDouble.append(dAlfa);//			4	Angle
		
		lstPropDouble.append(dWidthTop);//		5	Depth House
		lstPropDouble.append(dHeightTop);//		6	Dove Width
		lstPropDouble.append(dOffTop);//			7	Dove Height	
		lstPropDouble.append(dOffset);//			8	lateral offset
		lstPropDouble.append(dAngleTop);//		9	Angle		
		lstPropDouble.append(dOffTop1);//		10	Dove Depth	
		lstPropDouble.append(dExtraWidth);//	11	ExtraWidth DoveGround	
		lstPropDouble.append(dGap);//				12	Gap
		lstPropDouble.append(dGapEnd);//			13	Gap End								
			
		lstPropString.append(sDimStyle);//		0	Dimstyle	
		lstPropString.append(sSide);//			1	Side of Top Mill		
		lstPropString.append(sWithDove);//			2	sWithDove
		lstPropString.append(sHalfAngle);//			3	sHalfAngle			

	//collect centerpoints of each beam
		Point3d ptC0[0], ptC1[0];			
		for (int i = 0; i < bm0.length(); i++)	{
			ptC0.append(_Pt0);
			ptC0[i].setZ(bm0[i].ptCen().Z());
		}

		for (int i = 0; i < bm1.length(); i++)	{
			ptC1.append(_Pt0);
			ptC1[i].setZ(bm1[i].ptCen().Z());
		}		
	
		//build alternating connection
		int nFlip = 1;
		for (int i = 0; i < bm0.length(); i++)	{
			for (int k = 0; k < bm1.length(); k++)	{	
				if (abs(vy[0].dotProduct(ptC0[i]-ptC1[k])) < U(0.01)){
					lstBeams.setLength(0);
					lstBeams.append(bm0[i]);
					lstBeams.append(bm1[k]);
				
					lstPropString[1] = sMySide[1];
					if (nFlip==1){
						lstBeams.swap(0,1);
						lstPropString[1] = sMySide[0];
					}

					
					nFlip = -nFlip;
					tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
						lstPropInt, lstPropDouble,lstPropString ); 
					break;
				}
			}//next k
		}// next i
		
	}	//end bOnInsert













#End
#BeginThumbnail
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
@\AQO]XTX[DLKMT7_`'_ZUNC,;:?\?%Q]5_E4,T1__]D`
`





#End
