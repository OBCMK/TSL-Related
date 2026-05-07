#Version 7
#BeginDescription
Version 1.0   12.12.2006    th@hsbCAD.de

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  hsbPlateConnector
// Description	: 	creates nail plate connectors
// Author		: th@hsbCAD.de
// Date			: 12.12.2006
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
//
//
// #########################################################################
// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	String sArType[] = { T("|Mitre|"), T("Length connection"), T("|T-Connection|")};	
	String sArFace[] = { T("|Top|"), T("Bottom"), T("|Both|")};	
	PropString sType (0, sArType, T("|Connection type|"));
	PropString sFace (1, sArFace, T("|Face|"));
	sType.setDescription("|The connection type can only be seleceted on insert of the tool|");
	
	PropDouble dDiamDr(16, U(10), T("diameter drills"));	

	PropDouble dWidth0(0, U(80),T("|Width|"));
	PropDouble dThick0(1, U(10),"   " + T("|Thickness|"));
	PropDouble dLength0(2, U(200),"   " + T("|Length|"));
	PropDouble dYOff0(12, U(0),"   " + T("Offset from axis"));	
	PropInt nQtyDr0X(0,1,"   " + T("|Qty drills X|"));
	PropInt nQtyDr0Y(1,3,"   " + T("|Qty drills Y|"));
	PropDouble dDrOff0(17, U(0),"   " + T("Offset along axis") + "   ");
			
	PropDouble dWidth1(3, U(0),T("|Width|" + " 2"));
	PropDouble dThick1(4, U(0),"   " + T("|Thickness|" + " "));	
	PropDouble dLength1(5, U(0),"   " + T("|Length|" + " "));	
	PropDouble dYOff1(13, U(0),"   " + T("Offset from axis") + " ");
	PropInt nQtyDr1X(2,1,"   " + T("|Qty drills X|") + " ");
	PropInt nQtyDr1Y(3,3,"   " + T("|Qty drills Y|") + " ");
	PropDouble dDrOff1(18, U(0),"   " + T("Offset along axis") + " ");
		
	PropDouble dWidth2(6, U(0),T("|Width|" + " 3"));
	PropDouble dThick2(7, U(0),"   " + T("|Thickness|" + "  "));	
	PropDouble dLength2(8, U(0),"   " + T("|Length|" + "  "));	
	PropDouble dYOff2(14, U(0),"   " + T("Offset from axis") + "  ");
	PropInt nQtyDr2X(4,1,"   " + T("|Qty drills X|") + "  ");
	PropInt nQtyDr2Y(5,3,"   " + T("|Qty drills Y|") + "  ");
	PropDouble dDrOff2(19, U(0),"   " + T("Offset along axis") + "  ");
	
	PropDouble dWidth3(9, U(0),T("|Width|" + " 4"));	
	PropDouble dThick3(10, U(0),"   " + T("|Thickness|" + "   "));	
	PropDouble dLength3(11, U(0),"   " + T("|Length|" + "   "));	
	PropDouble dYOff3(15, U(0),"   " + T("Offset from axis") + "   ");		
	PropInt nQtyDr3X(6,1,"   " + T("|Qty drills X|") + "   ");
	PropInt nQtyDr3Y(7,3,"   " + T("|Qty drills Y|") + "   ");	
	PropDouble dDrOff3(20, U(0),"   " + T("Offset along axis") + "   ");	

	double dAllWidth[0];
	dAllWidth.append(dWidth0);
	dAllWidth.append(dWidth1);
	dAllWidth.append(dWidth2);
	dAllWidth.append(dWidth3);	

	double dAllThick[0];
	dAllThick.append(dThick0);
	dAllThick.append(dThick1);
	dAllThick.append(dThick2);
	dAllThick.append(dThick3);
	
	double dAllLength[0];
	dAllLength.append(dLength0);
	dAllLength.append(dLength1);
	dAllLength.append(dLength2);
	dAllLength.append(dLength3);	

	double dAllYOff[0];
	dAllYOff.append(dYOff0);
	dAllYOff.append(dYOff1);
	dAllYOff.append(dYOff2);	
	dAllYOff.append(dYOff3);	
	
	int nAllQtyX[0],nAllQtyY[0];
	nAllQtyX.append(nQtyDr0X);
	nAllQtyX.append(nQtyDr1X);
	nAllQtyX.append(nQtyDr2X);
	nAllQtyX.append(nQtyDr3X);		

	nAllQtyY.append(nQtyDr0Y);
	nAllQtyY.append(nQtyDr1Y);
	nAllQtyY.append(nQtyDr2Y);
	nAllQtyY.append(nQtyDr3Y);	

	double dAllDrOff[0];
	dAllDrOff.append(dDrOff0);
	dAllDrOff.append(dDrOff1);
	dAllDrOff.append(dDrOff2);
	dAllDrOff.append(dDrOff3);	
				
// on insert
	if (_bOnInsert)
	{
		// set properties from catalog
		setPropValuesFromCatalog(_kExecuteKey);
		
		showDialogOnce();
		int nType  = sArType.find(sType);
		Beam bmMale[0];
		Beam bmFemale;

		// set TSL Props
		TslInst tsl;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam lstBeams[2];
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];	

		
		lstPropString.append(sType);		

		lstPropDouble.append(dWidth0);		//0
		lstPropDouble.append(dThick0);		//1
		lstPropDouble.append(dLength0);		//2
		lstPropDouble.append(dWidth1);		//3
		lstPropDouble.append(dThick1);		//4
		lstPropDouble.append(dLength1);		//5
		lstPropDouble.append(dWidth2);		//6
		lstPropDouble.append(dThick2);		//7
		lstPropDouble.append(dLength2);		//8
		lstPropDouble.append(dWidth3);		//9
		lstPropDouble.append(dThick3);		//10
		lstPropDouble.append(dLength3);		//11				
		lstPropDouble.append(dYOff0);			//12
		lstPropDouble.append(dYOff1);			//13
		lstPropDouble.append(dYOff2);			//14
		lstPropDouble.append(dYOff3);			//15
		lstPropDouble.append(dDiamDr);		//16
		lstPropDouble.append(dDrOff0);		//17
		lstPropDouble.append(dDrOff1);		//18
		lstPropDouble.append(dDrOff2);		//19
		lstPropDouble.append(dDrOff3);		//20

		lstPropInt.append(nQtyDr0X);		//0	
		lstPropInt.append(nQtyDr0Y);		//1
		lstPropInt.append(nQtyDr1X);		//2	
		lstPropInt.append(nQtyDr1Y);		//3	
		lstPropInt.append(nQtyDr2X);		//4	
		lstPropInt.append(nQtyDr2Y);		//5	
		lstPropInt.append(nQtyDr3X);		//6						
		lstPropInt.append(nQtyDr3Y);		//7	
		
	// select as mitre or length connection
		if (nType == 0 || nType == 1)
		{
			PrEntity ssE(T("Select 2 beams"), Beam());
			Beam ssBeams[0];
			while (ssBeams.length() < 2)
			{
				if (ssE.go()) {
					ssBeams= ssE.beamSet();
				}
				else
					break;
			}
			if (ssBeams.length() < 2){
				eraseInstance();
				return;
			}
			else
			{
				bmMale.append(ssBeams[0]);
				bmFemale = ssBeams[1];				
			}	
		// insertion point length connection
			if (nType == 1)
				lstPoints.append(getPoint("Select insertion point"));	
		}// end if mitre/length
		
	// select as multiple T
		else
		{
			PrEntity ssE(T("Select male beams"), Beam());
			if (ssE.go())
					bmMale= ssE.beamSet();
			if (bmMale.length() < 1){
				eraseInstance();
				return;
			}
			else
				bmFemale = getBeam(T("Select female beam"));				
		}// end if t-connection

		
						
		
			
		lstBeams[1] = bmFemale;
		for(int i = 0; i < bmMale.length(); i++)
		{
			lstBeams[0] = bmMale[i];
			tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstElements, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString ); // create new instance		
		}
		eraseInstance();
		return;
	}// end boninsert _______________________________________________________________________________________

// set readonly
	sType.setReadOnly(TRUE);

		
// stop
	if (_Beam.length() < 2)
	{
		reportNotice("\n" + T("Tool will be deleted"));
		eraseInstance();
		return;	
	}


		
		
	
// standards
	Beam bm[0];
	bm.append(_Beam[0]);
	bm.append(_Beam[1]);

	Vector3d vx[1], vy[1], vz[1], vxC0, vxC1;

// add triggers
	String sTrigger[] = {T("Add Beam")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: add beam
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		_Beam.append(getBeam(T("|Select beam|")));
	}
		
// 		
	
// limitations mitre, set to length
	if (bm[0].vecX().isParallelTo(bm[1].vecX()) && sArType.find(sType) != 1)
	{
		reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("Incorrect beam orientation.") + "\n" + 
		T("Connection type will be set to:") + " " + T(sArType[1]) +
		"*****************************************************************");
		sType.set(sArType[1]);	
	}
		
// ints
	int nType  = sArType.find(sType);
	int nFace  = sArFace.find(sFace);
				
// vectors for mitre
	if (nType == 0)
	{
		_Pt0 = Line(bm[0].ptCen(), bm[0].vecX()).intersect(Plane(bm[1].ptCen(),bm[1].vecD(bm[0].vecX())),0);
		vxC0 = _Pt0 - bm[0].ptCen();
		vxC1 = _Pt0 - bm[1].ptCen();
		vxC0.normalize();
		vxC1.normalize();	
		vxC0.vis(_Pt0,2);
		vxC1.vis(_Pt0,2);					
		vy[0] = vxC0 + vxC1;
		
		vz[0] = vxC0.crossProduct(vy[0]);
		vx[0] = vy[0].crossProduct(vz[0]);
		vx[0].normalize();
		vy[0].normalize();
		vz[0].normalize();
	}	
	else if (nType == 1)// length
	{
		_Pt0 = Line(bm[0].ptCen(), bm[0].vecX()).closestPointTo(_Pt0);
		vx[0] = _Pt0 - bm[0].ptCen();
		vx[0].normalize();	
		if (vx[0].isParallelTo(_ZU))
			vz[0] = bm[0].vecZ();
		else
			vz[0] = bm[0].vecD(_ZU);				
		vy[0] = vz[0].crossProduct(vx[0]);	

		vy[0].normalize();
		vz[0].normalize();			
	}
	else if (nType == 2)
	{
		_Pt0 = Line(bm[0].ptCen(), bm[0].vecX()).intersect(Plane(bm[1].ptCen(),bm[1].vecD(bm[0].vecX())),0);
		vx[0] = _Pt0 - bm[0].ptCen();
		vx[0] = bm[1].vecD(vx[0]);
		vx[0].normalize();		
		//_Pt0.transformBy(-vx[0] * 0.5 * bm[1])
		_Pt0 = Line(bm[0].ptCen(), bm[0].vecX()).intersect(Plane(bm[1].ptCen(),vx[0] ),-0.5 * bm[1].dD(vx[0]) );
		
		if (vx[0].isParallelTo(_ZU))
			vz[0] = bm[1].vecX().crossProduct(vx[0]);
		else
			vz[0] = bm[1].vecD(_ZU);
		vy[0] = vz[0].crossProduct(vx[0]);	
		
		vx[0].normalize();			
		vy[0].normalize();
		vz[0].normalize();	
	}
	else
	{
		reportNotice("\n**invalidtype**");
		eraseInstance();
		return;			
	}
	
	
	vx[0].vis(_Pt0, 1);
	vy[0].vis(_Pt0, 3);
	vz[0].vis(_Pt0, 150);


// map the drills for shopdrawing
	Map mapShop;
	int nDrillIndex = -1;



	


// add cuts
	Cut ct0, ct1;
	if (nType == 0 || nType == 1)
	{
		ct0 = Cut(_Pt0, vx[0]);
		bm[0].addTool(ct0,1);	
		ct1 = Cut(_Pt0, -vx[0]);
		bm[1].addTool(ct1,1);	
	}
	else if (nType == 2)
	{
		ct0 = Cut(_Pt0, vx[0]);
		bm[0].addTool(ct0,1);	
	}

				
// reference point
	Point3d ptRef = _Pt0;

// Body
	Body bd(_Pt0, vx[0], vy[0], vz[0], dLength0, dWidth0, dThick0, 0,0,0);
	BeamCut bc(_Pt0, vx[0], vy[0], vz[0], dLength0, dWidth0, dThick0, 0,0,0);


	
// Transformations on main body
	int nDir = 1;// top
	if (nFace == 1)// bottom
	nDir = -1;
	
	bd.transformBy(nDir * vz[0] * 0.5 * (bm[0].dD(vz[0]) + dThick0) + vy[0] * dYOff0);
	bc.transformBy(nDir * vz[0] * 0.5 * (bm[0].dD(vz[0]) + dThick0) + vy[0] * dYOff0);
	ptRef.transformBy(nDir * vz[0] * 0.5 * (bm[0].dD(vz[0]) + dThick0) + vy[0] * dYOff0);
	ptRef.vis(2);

// add tools
	bm[1].addTool(bc);

// declare Points to dim
	Point3d  ptDimTop[0], ptDimSide[0], ptDimFront[0];
	ptDimTop.append(ptRef - 0.5 *(vx[0] * dAllLength[0] + vy[0] * dAllWidth[0] + vz[0] * dAllThick[0]));		
	ptDimTop.append(ptRef + 0.5 *(vx[0] * dAllLength[0] + vy[0] * dAllWidth[0] + vz[0] * dAllThick[0]));


	ptDimSide.append(ptRef - 0.5 *(vx[0] * dAllLength[0] + vy[0] * dAllWidth[0] + vz[0] * dAllThick[0]));	
	ptDimSide.append(ptRef + 0.5 *(vx[0] * dAllLength[0] + vy[0] * dAllWidth[0] + vz[0] * dAllThick[0]));
	
	
	ptDimFront.append(ptRef - 0.5 *(vx[0] * dAllLength[0] + vy[0] * dAllWidth[0] + vz[0] * dAllThick[0]));	
	ptDimFront.append(ptRef + 0.5 *(vx[0] * dAllLength[0] + vy[0] * dAllWidth[0] + vz[0] * dAllThick[0]));
			
	
// append vectors of additional beams
	for (int i = 2; i < _Beam.length(); i++)
	{
		bm.append(_Beam[i]);
		// preset dimensions
		if (dAllLength[i-1] <= 0) dAllLength[i-1] = dAllLength[0];
		if (dAllWidth[i-1] <= 0) dAllWidth[i-1] = dAllWidth[0];
		if (dAllThick[i-1] <= 0) dAllThick[i-1] = dAllThick[0];	
		
		Plane pn;
		Point3d ptX0;
		int bBmInSamePn = FALSE;
		double dPnOffset = 0.5 * dAllThick[i-1];
		// beam in same plane
		if (bm[i].vecX().isPerpendicularTo(vz[0]))
			bBmInSamePn = true;
			 	
		// beam in same plane
		if (bBmInSamePn)
		{
			pn = Plane(ptRef, bm[0].vecD(bm[i].vecX()));
			ptX0= Line(bm[i].ptCen(), bm[i].vecX()).intersect(pn,0);
			dPnOffset = 0.5 * dAllWidth[0];
				
		}
		else
		{
			pn = Plane(ptRef, -vz[0]);
			ptX0= Line(bm[i].ptCen(), bm[i].vecX()).intersect(pn,0);
			dPnOffset = 0.5 * dAllThick[i-1];
		}

		 
		ptX0.vis(i);
		vx.append(ptX0 - bm[i].ptCen());
		
		if (vy[0].dotProduct(bm[i].ptCen() - ptRef) < 0)
			pn = Plane(ptRef, -vy[0]);
		else
			pn = Plane(ptRef, vy[0]);
			
		vx[vx.length()-1].normalize();
		vy.append(bm[i].vecY());
		vz.append(bm[i].vecZ());
			
		PLine pl(vz[i-1]);
		Point3d ptPlRef =  Line(bm[i].ptCen(), bm[i].vecX()).intersect(pn,dPnOffset );
		ptPlRef.vis(4);
		Point3d ptPl;

		ptPl = Line(bm[i].ptCen() + vy[i-1] * 0.5 * dAllWidth[i-1] , bm[i].vecX()).intersect(pn,dPnOffset );
		pl.addVertex(ptPl);

		ptPl = ptPlRef - vx[i-1] * dAllLength[i-1] + vy[i-1] * 0.5 * dAllWidth[i-1];
		pl.addVertex(ptPl);
		if (bm[i].vecX().isPerpendicularTo(vz[0]))
			ptDimTop.append(ptPl);
			
		ptPl = ptPl - vy[i-1] * dAllWidth[i-1];
		pl.addVertex(ptPl);	

		if (bm[i].vecX().isPerpendicularTo(vz[0]))
			ptDimTop.append(ptPl);

		ptPl = Line(bm[i].ptCen() - vy[i-1] * 0.5 * dAllWidth[i-1] , bm[i].vecX()).intersect(pn,dPnOffset );
		pl.addVertex(ptPl);
		pl.close();	
		pl.vis(2);
		if (dAllLength[i-1] > 0 && dAllWidth[i-1] > 0 && dAllThick[i-1] > 0)
		{
			Body bdNew (pl,vz[i-1]* dAllThick[i-1],0);
			if (bm[i].vecX().isPerpendicularTo(vz[0]))
				bdNew.transformBy(vz[0] * vz[0].dotProduct(ptRef -ptX0));
				
			bdNew.transformBy(vy[vy.length()-1] * dAllYOff[i-1]);	
			bd.addPart(bdNew);		
		}		
		
		vx[i-1].vis(bm[i].ptCen(),1);
		vy[i-1].vis(bm[i].ptCen(),3);
		vz[i-1].vis(bm[i].ptCen(),150);				
	}

// drill main body
	Point3d ptDr = ptRef - vx[0] * 0.5 * (nQtyDr0X-1) * dLength0/nQtyDr0X;
	ptDr = ptDr - vy[0] * 0.5 * (nQtyDr0Y-1) * dWidth0/nQtyDr0Y;
	for (int i = 0; i < nQtyDr0Y; i++)
	{
		ptDr.vis(1);
		
		for (int j = 0; j < nQtyDr0X; j++)
		{
			Point3d ptDr1, ptDr2;
			ptDr1 = ptDr + vz[0] * 0.5 * dThick0;
			ptDr2 = ptDr - vz[0] * 0.5 * dThick0;
			Drill dr(ptDr1,ptDr2 , dDiamDr);
			
			// sho dwg settings
			nDrillIndex++;
			Map mapDrill;
			mapDrill.setPoint3d("ptStart", ptDr1);
			mapDrill.setPoint3d("ptEnd", ptDr2);
			mapDrill.setDouble("dDiamDrills",dDiamDr);		
			mapShop.setMap("drill"+	nDrillIndex, mapDrill);
		
			
			bd.addTool(dr);	
			ptDr.transformBy(vx[0] * dLength0/nQtyDr0X);			
		}
		ptDr = ptDr - vx[0] * dLength0;
		ptDr = ptDr + vy[0] * dWidth0/nQtyDr0Y;		
	}
	

// drill additional wings
	for (int b = 2; b < bm.length(); b++)
	{
		// preset dimensions
		double dDrL;
		if (dAllLength[b-1] <= 0) dAllLength[b-1] = dAllLength[0];
		if (dAllWidth[b-1] <= 0) dAllWidth[b-1] = dAllWidth[0];
		if (dAllThick[b-1] <= 0) dAllThick[b-1] = dAllThick[0];	
		
		Point3d ptDr;
		Plane pn;
		// beam in same plane
		if (bm[b].vecX().isPerpendicularTo(vz[0]))
		{
			if (vy[0].dotProduct(bm[b].ptCen() - ptRef) < 0)
				pn = Plane(ptRef, -vy[0]);
			else
				pn = Plane(ptRef, vy[0]);
//			pn = Plane(ptRef, bm[0].vecD(bm[b].vecX()));
			ptDr = Line(bm[b].ptCen(), bm[b].vecX()).intersect(pn,-0.5 * dWidth0);	
		}
		else
		{
			pn = Plane(ptRef, -vz[0]);
			ptDr = Line(bm[b].ptCen(), bm[b].vecX()).intersect(pn,0);
		}
		
		
			
		ptDr = ptDr - vy[b-1] * 0.5 * (nAllQtyY[b-1]-1)* dAllWidth[b-1]/nAllQtyY[b-1];
		ptDr = ptDr - vz[0] * vz[0].dotProduct(ptDr-ptRef);
		ptDr = ptDr + vy[b-1] * dAllYOff[b-1];


		// calc offseted drill distribution
		dDrL = dAllLength[b-1] - dWidth0;
		ptDr = ptDr - vx[b-1] * (dWidth0 + dAllDrOff[b-1]);
		
		
		for (int i = 0; i < nAllQtyY[b-1]; i++)
		{
			for (int j = 0; j < nAllQtyX[b-1]; j++)
			{
				ptDr.vis(j);
				Point3d ptDr1, ptDr2;
				ptDr1 = ptDr + vz[b-1] * 0.5 * dAllThick[b-1];
				ptDr2 = ptDr - vz[b-1] * 0.5 * dAllThick[b-1];

				Drill dr(ptDr1,ptDr2 , dDiamDr);
				bd.addTool(dr);	
				ptDr.transformBy(-vx[b-1] * dDrL /nAllQtyX[b-1]);
			}// next j
			ptDr = ptDr + vx[b-1] * dDrL ;
			ptDr = ptDr + vy[b-1] * dAllWidth[b-1]/nAllQtyY[b-1];
		}//next i
	}// next b
			
// display
	Display dp(254);
	dp.draw(bd);
	
//	dp.draw(scriptName(), ptRef, _XW, _YW,setToAverage

// shop ref point
	
	PlaneProfile ppBd= bd.shadowProfile(Plane(ptRef, vz[0]));
	LineSeg lsBd = ppBd.extentInDir(vx[0]);
	Point3d ptRefShop = lsBd.ptMid();

// write to map
	//Map mapShop;
	mapShop.setVector3d("vx", vx[0]);
	mapShop.setVector3d("vy", vy[0]);
	mapShop.setVector3d("vz", vz[0]);	
	mapShop.setPoint3d("ptOrg", ptRefShop + 0.5 *  + vz[0] * dThick0);	
	mapShop.setString("desc0", T("|Metal plate|") + ": " + dLength0 + "/" + dWidth0 + "/" +  dThick0);			
	//mapShop.setString("desc1", sInfo);
	mapShop.setPoint3dArray("ptSide", ptDimSide);
	mapShop.setPoint3dArray("ptFront", ptDimFront);
	mapShop.setPoint3dArray("ptTop", ptDimTop);	
	_Map.setMap("TslShop", mapShop);	
	

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
$0`#_V04`
`

#End
