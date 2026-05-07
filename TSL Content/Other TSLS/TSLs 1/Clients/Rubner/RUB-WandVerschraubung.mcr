#Version 8
#BeginDescription
/// Version 1.3   th@hsbCAD.de   15.01.2010
/// marking at first drill from bottom added to indicate direction on site


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This Tsl creates connecting drills on wall corners and T_connections. It also inserts a potential mounting hole
/// </summary>

/// <insert=en>
/// Select one or multiple elements to insert the connecting drills
/// </insert>

/// <remark=en>
/// This TSL requires the following tsl's to be present : mapIO_ElementConnection, hsbOpeningZone
/// </remark>

/// <remark=en>
/// You can alter the orientation by the base grip and modify the location in the XY connecting plane
/// </remark>

/// <remark Lang=en>
/// Supports hsbBOM
/// </remark>

/// History
/// Version 1.3   th@hsbCAD.de   15.01.2010
/// marking at first drill from bottom added to indicate direction on site
/// Version 1.2   th@hsbCAD.de   15.01.2010
/// user alert added if no contact area could be detected
/// Version 1.1   th@hsbCAD.de   15.01.2010
/// unexpected parameters catch ln489
/// Version 1.0   th@hsbCAD.de   15.01.2010


// basics and prop
	U(1,"mm");
	double dEps = U(0.1);
	int myDebug = 0; // 1=debug in mode 0, 2=debug in mode 1	

	String propS[0],propD[0],propN[0];
	String sArNY[] = { T("No"), T("Yes")};
	
	propD.append(T("|Diameter|"));
	PropDouble dDiameter(0,U(12),propD[propD.length()-1]);	

	propN.append(T("|Color|"));		
	PropInt nColor(0, 252, propN[propN.length()-1]);	
	
// declare arrays for tsl cloning
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	Beam bmAr[0];
	Entity entAr[0];
	Point3d ptAr[0];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	Map mapTsl;
	String sScriptname = scriptName();
	
// on insert
	// the user may select one or multiple elements or the entire project to process all wall elements
	if (_bOnInsert)
	{
		propS.append(T("|Distribution Rule|"));
		String sArDistribution[] = { T("|Fixed Distribution|"), T("|Even Distribution|")};
		PropString sDistribution(0, sArDistribution, propS[propS.length()-1]);	
		propS.append(T("|Direction|"));
		String sArDirection[] = { T("|Male Element|"), T("|Female Element|")};
		PropString sDirection(1, sArDirection, propS[propS.length()-1]);	
		propD.append(T("|Offset|") + " " + T("|Bottom|"));
		PropDouble dOffsetBottom(1,U(350),propD[propD.length()-1]);	
		propD.append(T("|Offset|") + " " + T("|Top|"));
		PropDouble dOffsetTop(2,U(350),propD[propD.length()-1]);	
		propD.append(T("|Offset|") + " " + T("|Between|"));
		PropDouble dOffsetBetween(3,U(1000),propD[propD.length()-1]);		
		
		
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);			
		
		
	

		
		// prop arrays
		int nArProperties[]={nColor};
		double dArProperties[]={dDiameter,dOffsetBottom,dOffsetTop,dOffsetBetween};
		String sArProperties[]={sDistribution,sDirection};
		
		PrEntity ssE(T("|Select elements|") + ", " + T("|<Enter> to select all Elements|"), ElementWallSF());
		Element el[0];
		if (ssE.go())
			_Element = ssE.elementSet(); 
		
		// collect elements from current group
		if (_Element.length()<1)
		{
			Group grEl[0];
			grEl=Group().allExistingGroups();
			for (int e=0;e<grEl.length();e++)
			{
				Element el = grEl[e].elementLinked();
				if (el.bIsValid())
					_Element.append(el);					
			}
		}
		
		if(_Element.length()<1)
		{
			reportNotice(TN("|No valid elements found.|"));	
			eraseInstance();
			return;
		}	
		
	// declare the tsl props
		entAr.setLength(1);
		ptAr.setLength(1);

		nArProps.append(nArProperties);
		dArProps.append(dArProperties);
		sArProps.append(sArProperties);
		
		for (int e = 0;e<_Element.length();e++)
		{
			entAr[0] =_Element[e];
			ptAr[0] = _Element[e].ptOrg();
		// create tsl

				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
		}	
		

		eraseInstance();
		return;	
	}
// end on insert_______________________________________________________________________________________________
	
	
// this script has various modes
	// Mode = 0	insert mode, collects all possible connections and creates instances for each of them
	// Mode = 1  connector mode, holds all elements of a connection
	int nMode = _Map.getInt("Mode");	
		
// Mode 0
	// test all possible connections, flag elements if they are connected on one side
	if (nMode ==0)
	{
	// declare standards
		if (_Element.length() < 1)
		{
			eraseInstance();
			return;
		}

		propS.append(T("|Distribution Rule|"));
		String sArDistribution[] = { T("|Fixed Distribution|"), T("|Even Distribution|")};
		PropString sDistribution(0, sArDistribution, propS[propS.length()-1]);	
		propS.append(T("|Direction|"));
		String sArDirection[] = { T("|Male Element|"), T("|Female Element|")};
		PropString sDirection(1, sArDirection, propS[propS.length()-1]);	
		propD.append(T("|Offset|") + " " + T("|Bottom|"));
		PropDouble dOffsetBottom(1,U(350),propD[propD.length()-1]);	
		propD.append(T("|Offset|") + " " + T("|Top|"));
		PropDouble dOffsetTop(2,U(350),propD[propD.length()-1]);	
		propD.append(T("|Offset|") + " " + T("|Between|"));
		PropDouble dOffsetBetween(3,U(1000),propD[propD.length()-1]);	

	// ints
		int nDistribution=sArDistribution.find(sDistribution,0);
		int nDirection=sArDirection.find(sDirection,0);	
			
		// prop arrays to pass
		int nArProperties[]={nColor};
		double dArProperties[]={dDiameter,dOffsetBottom,dOffsetTop,dOffsetBetween};
		String sArProperties[]={sDistribution,sDirection};
		
		
		ElementWall el = (ElementWall)_Element[0];
		if(!el.bIsValid())
		{
			eraseInstance();
			return;
		}	
			
		Point3d ptOrg;
		Vector3d vx,vy,vz;
		ptOrg = el.ptOrg();	
		vx=el.vecX();
		vy=el.vecY();
		vz=el.vecZ();
		
		vx.vis(ptOrg, 1);
		vy.vis(ptOrg, 3);
		vz.vis(ptOrg, 150);		

		LineSeg ls = el.segmentMinMax();

	// the main contour
		PLine plThis = el.plOutlineWall();
		Point3d ptThis[]=plThis.vertexPoints(true);

		
	// collect elements which have a prime connection
		Element elConnected[0];
		elConnected = el.getConnectedElements();
		for (int e= 0;e<elConnected.length();e++)
			elConnected[e].plOutlineWall().vis(e);

		
	// divert connected elements into T- and left/right Corner Connections
		Element elL[0], elR[0], elT[0];
		for (int e= 0;e<elConnected.length();e++)	
		{
			Map mapIO;
 			mapIO.setEntity("thisElement",el);
 			mapIO.setEntity("otherElement",elConnected[e]);
			mapIO.setInt("reportDebug", false);
	 		TslInst().callMapIO("mapIO_ElementConnection", mapIO);

		// declare connection type
			// -1	unknown
			// 0	corner male
			// 1	corner female
			// 2	T male
			// 3	T female
			// 4	mitre
			// 5	parallel
			Map mapThis = mapIO.getMap("thisElement");
			int nSide=mapThis.getInt("Side");
			int nType=mapThis.getInt("Type");	
			Point3d ptLoc = mapThis.getPoint3d("ptLoc");		
			//Map mapOther = mapIO.getMap("otherElement");
			//int nSideOther=mapThis.getInt("SideOther");
			
		// divert conditions	
			if (nSide==-1 && nType!=-1 && nType!=2 && nType!=3)
				elL.append(elConnected[e]);
			else if (nSide==1 && nType!=-1 && nType!=2 && nType!=3)
				elR.append(elConnected[e]);
			else if (nType==2 ||  nType==3)
				elT.append(elConnected[e]);
			else
				reportNotice("\nunknown connection. type: " + nType + " side: " + nSide + " element: " + elConnected[e].number());
				
				
		// clone creation conditions
			// the clone will be always attached to the female element (T, corner)
			// the clone will be always attached to element with the smaller handle name for parallel and mitre connections
			if (nType == 1 || nType == 3 || nType == 4 || nType == 5)
			{
				ptLoc.vis(3);	
				ptAr.setLength(0);
				entAr.setLength(0);
				ptAr.append(ptLoc);
				entAr.append(el);				
				entAr.append(elConnected[e]);
				
				nArProps=nArProperties;
				dArProps=dArProperties;
				sArProps=sArProperties;
				
				mapTsl.setInt("Mode",1);
			
				if (myDebug!=1)	
					tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
			}	
		}// next e connected
	// do not erase this instance in myDebug = 1	
		if (myDebug!=1)
			eraseInstance();
		return;	
	}
// end MODE 0		
	
// Mode 1______________________________________________________________________________________________________________ Mode 1
	//connector mode, holds all elements of a connection
	else if (nMode ==1)
	{
	// declare standards
		if (_Element.length() < 2)
		{
			eraseInstance();
			return;
		}	
		setOPMKey("Plan");
		
		propS.append(T("|Distribution Rule|"));
		String sArDistribution[] = { T("|Fixed Distribution|"), T("|Even Distribution|")};
		PropString sDistribution(0, sArDistribution, propS[propS.length()-1]);	
		propS.append(T("|Direction|"));
		String sArDirection[] = { T("|Male Element|"), T("|Female Element|")};
		PropString sDirection(1, sArDirection, propS[propS.length()-1]);	
		propD.append(T("|Offset|") + " " + T("|Bottom|"));
		PropDouble dOffsetBottom(1,U(350),propD[propD.length()-1]);	
		propD.append(T("|Offset|") + " " + T("|Top|"));
		PropDouble dOffsetTop(2,U(350),propD[propD.length()-1]);	
		propD.append(T("|Offset|") + " " + T("|Between|"));
		PropDouble dOffsetBetween(3,U(1000),propD[propD.length()-1]);			
		
		// prop arrays to pass
		int nArProperties[]={nColor};
		double dArProperties[]={dDiameter};
		String sArProperties[0];//={sDistribution,sDirection};

	// ints
		int nDistribution=sArDistribution.find(sDistribution,0);
		int nDirection=sArDirection.find(sDirection,0);	
	
		ElementWall el[0]; 
		Point3d ptOrg[0];
		Vector3d vx[0],vy[0],vz[0];		
		LineSeg lsMinMax[0];
		for (int e= 0;e<_Element.length();e++)
		{
			if (!_Element[e].bIsKindOf(ElementWall())) continue;
			el.append((ElementWall)_Element[e]);
		}
		
	// compute type and side of connection, divert into T- and left/right Corner Connections
		Map mapIO;
 		mapIO.setEntity("thisElement",el[0]);
 		mapIO.setEntity("otherElement",el[1]);
		mapIO.setInt("reportDebug", false);
 		TslInst().callMapIO("mapIO_ElementConnection", mapIO);

	// declare connection type
		// -1	unknown
		// 0	corner male
		// 1	corner female
		// 2	T male
		// 3	T female
		// 4	mitre
		// 5	parallel
		Map mapThis = mapIO.getMap("thisElement");
		int nSide=mapThis.getInt("Side");
		int nType=mapThis.getInt("Type");	
		Point3d ptLoc = mapThis.getPoint3d("ptLoc");
	
	// swap element array if required
		// the first element will always be the female element (T, corner), others sorted by handle
		if (nType==0 || nType==2)
		{
			el.swap(0,1);										
		}
		else if (nType==4 || nType==5)// mitre or parallel		
		{
			for (int e= 0;e<el.length();e++)	
				for (int f= 0;f<el.length()-1;f++)
					if (el[f].handle()>el[f+1].handle())
						el.swap(f,f+1);						
		}	

	// get standards
		Body bdElement[0];
		double dThicknessElement[0];
		for (int e= 0;e<el.length();e++)
		{
			ptOrg.append(el[e].ptOrg());	
			vx.append(el[e].vecX());
			vy.append(el[e].vecY());
			vz.append(el[e].vecZ());
			
			lsMinMax.append(el[e].segmentMinMax());
			
			vx[vx.length()-1].vis(ptOrg[ptOrg.length()-1], 1);
			vy[vy.length()-1].vis(ptOrg[ptOrg.length()-1], 3);
			vy[vy.length()-1].vis(ptOrg[ptOrg.length()-1], 150);	

		// get boxed realbody of element (no bevels). the realbody() on element only works if model is shown
			Body bd(el[e].plOutlineWall(),vy[e]*U(20000),1);
			bd.intersectWith(Body(el[e].plEnvelope(),vz[e]*U(5000),0));
			bdElement.append(bd);	
			
			Point3d pt[]= el[e].plOutlineWall().vertexPoints(true);
			pt = Line(ptOrg[e],vz[e]).orderPoints(pt);
			if (pt.length()>1)
				dThicknessElement.append(Vector3d(pt[0]-pt[pt.length()-1]).length());
			else // err trap
				dThicknessElement.append(U(99.9));
						
		}
			
	// get connection vector
		Vector3d vxC = vx[1];
		if (vxC.dotProduct(ptLoc-lsMinMax[1].ptMid())<0) vxC*=-1;
		Vector3d vyC = vxC.crossProduct(-vy[0]);
		Vector3d vxDrill = vxC;
		vxC.vis(ptLoc,2);		
		vyC.vis(ptLoc,2);	
				
	// relocate _Pt0
		Point3d ptMid =ptOrg[1]-vz[1]*.5*el[1].dBeamWidth();
		ptMid = lsMinMax[1].ptMid()-vz[1]*vz[1].dotProduct(ptMid-lsMinMax[1].ptMid());
		ptMid.vis(6);
		Point3d ptInt[] = el[0].plOutlineWall().intersectPoints(Plane(ptMid,vz[1]));
		ptInt = Line(ptLoc,vxC).orderPoints(ptInt);
		if (ptInt.length()>0 && nDirection==0)// male direction
			_Pt0 = ptInt[0];
		else if (ptInt.length()>1 && nDirection==1)// female direction
		{	
			_Pt0 = ptInt[1];
			vxDrill *=-1;	
		}
		else	// err catch	
			_Pt0 = el[1].plOutlineWall().closestPointTo(ptLoc);		
		vxDrill.vis(_Pt0,1);	

	// wait until the frame is constructed for both elements
		Beam bm0[0], bm1[0];
		bm0 = el[0].beam();
		bm1 = el[1].beam();
		if (bm0.length()<1 || bm1.length()<1)
		{
			// connector display
			Display dp(4);
			double dL = U(30);
			PLine pl(_Pt0 -vxC*dL,_Pt0 +vxC*dL);
			dp.draw(pl);
			pl.createCircle(_Pt0-vxC*dL,vy[0],U(5));
			dp.draw(PlaneProfile(pl),_kDrawFilled);
			pl.createCircle(_Pt0+vxC*dL,vy[0],U(5));			
			dp.draw(PlaneProfile(pl),_kDrawFilled);
			
			return;
		}

	// filter relevant beams
		Beam bmV0[0],bmV1[0];
		bmV0 = vx[0].filterBeamsPerpendicularSort(bm0);
		bmV1 = vx[1].filterBeamsPerpendicularSort(bm1);
		
		PLine pl(vy[0]);		
		pl.createRectangle(LineSeg(_Pt0+.5*vyC*(el[1].dBeamWidth()),
								_Pt0+vxC*(2*el[1].dBeamHeight()+dThicknessElement[0])-.5*vyC*el[1].dBeamWidth()),vxC,vyC);
		Body bdTest(pl,vy[0]*U(20000),1);
		bdTest.transformBy(-vxC*2*el[1].dBeamHeight());
		//bdTest.vis(5);
		bmV0 = bdTest.filterGenBeamsIntersect(bmV0);
		bmV1 = bdTest.filterGenBeamsIntersect(bmV1);
		
		//for (int b= 0;b<bmV1.length();b++)	bmV1[b].realBody().vis(b);		
		
	// compute common area
		PlaneProfile ppCommon;
		for (int b= 0;b<bmV0.length();b++)
		{
			//bmV0[b].realBody().vis(b);			
			PlaneProfile pp = bmV0[b].realBody().shadowProfile(Plane(_Pt0,vxDrill));
			if (ppCommon.area()<pow(dEps,2))
				ppCommon = pp;
			else
				ppCommon.unionWith(pp);
				
		}
		//ppCommon.vis(1);
		
		PlaneProfile ppMale;		
		for (int b= 0;b<bmV1.length();b++)
		{
			//bmV1[b].realBody().vis(b);			
			PlaneProfile pp = bmV1[b].envelopeBody().shadowProfile(Plane(_Pt0,vx[1]));
			if (ppMale.area()<pow(dEps,2))
				ppMale= pp;
			else
				ppMale.unionWith(pp);
		}
		ppCommon.intersectWith(ppMale);
		ppCommon.vis(40);
		if (ppCommon.area()<pow(dEps,2))
		{
			reportMessage("\n"+scriptName() + "************************************************");
			reportMessage("\n" +T("|Connection|") + " " + el[0].number()+"/"+el[1].number());
			reportMessage(TN("|No valid connection area could be detected.|")+" " +T("|Tool will be deleted.|"));
			eraseInstance();
			return;			
		}
		//bdElement[0].shadowProfile(Plane(ptOrg[1],vx[0]));

		
	// compute insertion points
		Point3d ptDrills[0];
		Line lnY(_Pt0,vy[0]);
		LineSeg lsCommon = ppCommon.extentInDir(vy[0]);
		Point3d ptMinMax[] = {lsCommon.ptStart(),lsCommon.ptEnd()};
		ptMinMax = lnY.orderPoints(ptMinMax);
		ptMinMax = lnY.projectPoints(ptMinMax);		
		if (ptMinMax.length()<2)// err trap
		{
			ptMinMax.append(_Pt0);
			ptMinMax.append(_Pt0+vy[0]*U(3000));
		}
		double d = abs(vy[0].dotProduct(_Pt0-ptMinMax[1]))-dOffsetBottom-dOffsetTop;
		int n = d/dOffsetBetween+1;
		double dMyOffset = dOffsetBetween;
		if(nDistribution==1)
		{
			if(n<=0)n=1;
			dMyOffset =d/n;
		}
		Point3d ptDrill = _Pt0 + vy[0]*dOffsetBottom;
		for (int p= 0;p<n;p++)
		{	
			ptDrill.vis(1);
			ptDrills.append(ptDrill);
			ptDrill.transformBy(vy[0]*dMyOffset);
		}
		
	// create single connector instances
		if (_bOnDbCreated || _bOnElementConstructed)
		{

			entAr.setLength(0);			
			for (int e= 0;e<el.length();e++)
				entAr.append(el[e]);
			
			nArProps=nArProperties;
			dArProps=dArProperties;
			sArProps=sArProperties;
			
			bmAr.append(bmV0);
			bmAr.append(bmV1);
					
			for (int p= 0;p<ptDrills.length();p++)	
			{
				mapTsl = Map();
				mapTsl.setInt("Mode",2);
				mapTsl.setVector3d("vxC",vxC);
				mapTsl.setVector3d("vxDrill",vxDrill);
				mapTsl.setInt("Type",nType);				
				if (p==0) mapTsl.setPoint3d("ptMark",ptDrills[p]);	
				ptAr.setLength(0);				
				ptAr.append(ptDrills[p]);
			
				if (myDebug!=2)	
					tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance					
			}		
		}
		
		{
			// connector display
			//Display dp(4);
			/*double dL = U(30);
			PLine pl(_Pt0 -vxC*dL,_Pt0 +vxC*dL);
			dp.draw(pl);
			pl.createCircle(_Pt0-vxC*dL,vy[0],U(5));
			dp.draw(PlaneProfile(pl),_kDrawFilled);
			pl.createCircle(_Pt0+vxC*dL,vy[0],U(5));			
			dp.draw(PlaneProfile(pl),_kDrawFilled);	*/
		}
		eraseInstance();
		return;
	}// end mode 1, connector mode	
// END Mode 1______________________________________________________________________________________________________________ END Mode 1	
	
// Mode 2__________________________________________________________________________________________________________________ Mode 2
	//single connector mode, holds all beams and the elements of a connection
	else if (nMode ==2)
	{
		ElementWall el[0];
		Point3d ptOrg[0];
		Vector3d vx[0],vy[0],vz[0];	
		LineSeg lsMinMax[0];
		for (int e= 0;e<_Element.length();e++)
		{
			if (!_Element[e].bIsKindOf(ElementWall())) continue;
			el.append((ElementWall)_Element[e]);
		}
		
		if (el.length()<2 || _Beam.length()<2)
		{
			eraseInstance();
			return;
		}
		for (int e= 0;e<el.length();e++)
		{
			assignToElementGroup(el[e],false,0,'J');
			
			ptOrg.append(el[e].ptOrg());	
			vx.append(el[e].vecX());
			vy.append(el[e].vecY());
			vz.append(el[e].vecZ());
			
			vx[vx.length()-1].vis(ptOrg[ptOrg.length()-1], 1);
			vy[vy.length()-1].vis(ptOrg[ptOrg.length()-1], 3);
			vy[vy.length()-1].vis(ptOrg[ptOrg.length()-1], 150);
			
			lsMinMax.append(el[e].segmentMinMax());	
		}		


	// get map entries				
		Vector3d vxC = _Map.getVector3d("vxC");
		Vector3d vyC = vxC.crossProduct(-vy[0]);
		int nType = _Map.getInt("Type");
		vxC.vis(_Pt0,1);

	// sort beams
		Beam bmV0[0], bmV1[0], bmAll[0];
		bmAll = _Beam;
		bmAll = vy[0].filterBeamsParallel(bmAll);
		for (int b= 0;b<_Beam.length();b++)
		{
			Element elThis = _Beam[b].element();
			if (elThis.bIsValid() && elThis==el[0])
				bmV0.append(_Beam[b]);
			else if (elThis.bIsValid() && elThis==el[1])
				bmV1.append(_Beam[b]);		
		}		
				
	// compute common area
		PlaneProfile ppCommon;
		for (int b= 0;b<bmV0.length();b++)
		{
			//bmV0[b].realBody().vis(b);			
			PlaneProfile pp = bmV0[b].envelopeBody().shadowProfile(Plane(_Pt0,vxC));
			if (ppCommon.area()<pow(dEps,2))
				ppCommon = pp;
			else
				ppCommon.unionWith(pp);
		}
		PlaneProfile ppMale;		
		for (int b= 0;b<bmV1.length();b++)
		{
			//bmV0[b].realBody().vis(b);			
			PlaneProfile pp = bmV1[b].envelopeBody().shadowProfile(Plane(_Pt0,vx[1]));
			if (ppMale.area()<pow(dEps,2))
				ppMale= pp;
			else
				ppMale.unionWith(pp);
		}
		ppCommon.intersectWith(ppMale);
		
	// validate contact area	
		if (ppCommon.area()<pow(dEps,2))
		{
			reportMessage("\n"+scriptName() + "************************************************");
			reportMessage("\n" +T("|Connection|") + " " + el[0].number()+"/"+el[1].number());
			reportMessage(TN("|No valid connection area could be detected.|")+" " +T("|Tool will be deleted.|"));
			eraseInstance();
			return;			
		}		
		
		ppCommon.vis(1);	
	
	// define a line where _Pt0 may snap to (connection XY plane)
		ppCommon.shrink(dDiameter/2);
		// make sure the grip is not dragged outside of the common area
		if (ppCommon.pointInProfile(_Pt0)==_kPointOutsideProfile)
			_Pt0 = ppCommon.closestPointTo(_Pt0);
		LineSeg lsCommon = ppCommon.extentInDir(vy[0]);
		PLine plCommon(vxC);
		plCommon.createRectangle(lsCommon,vy[0],vyC);
		plCommon.projectPointsToPlane(Plane(_Pt0,vy[0]),vy[0]);
		plCommon.vis(5);
		_Pt0= plCommon.closestPointTo(_Pt0);
		Line lnX(_Pt0,vxC);
	
	// allow side swapping by dragging _Pt0
		Vector3d vxDrill = vxC;
		Point3d ptInt[] = el[0].plOutlineWall().intersectPoints(Plane(_Pt0,vyC));
		ptInt = lnX.orderPoints(ptInt);
		Point3d ptMid = lsMinMax[0].ptMid();
		if (vx[0].isPerpendicularTo(vyC))
			ptMid = Line(ptMid,vx[0]).intersect(Plane(_Pt0,vxC),0);			
		else
			ptMid = Line(ptMid,vx[0]).intersect(Plane(_Pt0,vyC),0);
		double dSide = vxC.dotProduct(ptMid-_Pt0);
		double dMove;
		if (dSide>=0 && ptInt.length()>0)	
			dMove = vxC.dotProduct(ptInt[0]-_Pt0);
		else if (dSide<0 && ptInt.length()>1)
		{
			dMove = vxC.dotProduct(ptInt[1]-_Pt0);
			vxDrill*=-1;	
		}
		if(abs(dMove)>dEps)	
			_Pt0.transformBy(vxC*dMove);
		vxDrill.vis(_Pt0,1);

	// connector with sleeve or without
		int bHasSleeve;
		if (vxDrill.isCodirectionalTo(vxC)) bHasSleeve=true;

	// get start / end point drill and screw
		Point3d ptStart, ptEnd;
		Point3d ptTmp[0],ptTmpDrill[0];
		Point3d ptLbi = _Pt0+vxC*U(20000);
		for (int c= 0;c<2;c++)
		{
			for (int b= 0;b<bmAll.length();b++)
			{
				LineBeamIntersect lbi(ptLbi,vxC,bmAll[b]);
				if (lbi.nNumPoints()>1)
				{
					ptTmp.append(lbi.pt1());
					ptTmp.append(lbi.pt2());					
				}	
				else if (lbi.nNumPoints()>0)
					ptTmp.append(lbi.pt1());
			}	
			ptLbi = _Pt0-vxC*U(20000);	
		}
		ptTmp= Line(_Pt0,vxDrill).projectPoints(ptTmp);
		ptTmp= Line(_Pt0,vxDrill).orderPoints(ptTmp);
		for (int p= 0;p<ptTmp.length();p++)
		{
			
			ptTmp[p].vis(p);
		}

	// declare drill and add to beams
		if (ptTmp.length()>1)
		{
			Point3d ptStart, ptEnd;
			ptStart=ptTmp[0];
			ptEnd=ptTmp[ptTmp.length()-1];	
		
		//	declare washer geometry ( not used for non sleeve connections)
			double dWasherHeight=U(80), dWasherWidth=U(80), dWasherThickness=U(4);
			if (!bHasSleeve)dWasherThickness=0;
			
		// calculate the length of the screw  iterate steps
			double dScrewLength = abs(vxC.dotProduct(ptStart-ptEnd));
			dScrewLength +=dWasherThickness;
			// allow screw length in full 20mm steps
			int n = dScrewLength/U(20);	
			if (n*U(20)<dScrewLength)
				dScrewLength = (n)*U(20);
			String sScrewLengthMM;
			sScrewLengthMM.formatUnit(dScrewLength /U(1,"mm"),2,0);
			
		// show the bold of the screw
			Display dp(nColor);
			Body bd(ptStart,ptStart+vxDrill*dScrewLength, dDiameter/2);
			bd.transformBy(-vxC*dWasherThickness);
			
		// washer
			if (bHasSleeve)
			{
				Body bdWasher(ptStart,vyC,vy[1],vxC,dWasherWidth,dWasherHeight,dWasherThickness,0,0,-1);
				dp.draw(bdWasher);
			}

		// screwhead
			PLine plHex(vxDrill);
			Point3d ptHex = ptStart+vyC*dDiameter-vxC*dWasherThickness;
			CoordSys csHex;
			csHex.setToRotation(60,vxDrill,ptStart);
			plHex.addVertex(ptHex);
			for (int i=0;i<6;i++)
			{
				ptHex.transformBy(csHex);
				plHex.addVertex(ptHex);
			}
			plHex.close();
			bd.addPart(Body(plHex,vxDrill*dDiameter/1.5,-1));				

		// the drill and the sleeve
			Body bdSleeve;
			double dLSleeve = U(40), dDiamSleeveOuter = U(70),dDiamSleeve = U(40), dDepthSink = U(8);
			if (bHasSleeve)	
			{		
				Drill dr(ptStart,ptEnd, U(40)/2);
				dr.addMeToGenBeamsIntersect(bmAll);
							
			// the sinkhole and the parameters for the threaded sleeve				
				Drill drSink(ptEnd,ptEnd-vxDrill*dDepthSink , dDiamSleeveOuter /2);				
				drSink.addMeToGenBeamsIntersect(bmAll);
				bdSleeve.addPart(Body(ptEnd,ptEnd-vxDrill*dLSleeve , dDiamSleeve/2));
				bdSleeve.addPart(Body(ptEnd,ptEnd-vxDrill*dDepthSink , dDiamSleeveOuter /2));			
			}
			else
			{		
				Drill dr(ptStart,ptEnd, U(22)/2);
				dr.addMeToGenBeamsIntersect(bmV0);
			}
	
		// elemtools
			int nElemZones[] = {-1,1};
			for (int i=0;i<nElemZones.length();i++)
			{
				ElemZone ez = el[0].zone(nElemZones[i]);
				if (bHasSleeve && ez.vecZ().isCodirectionalTo(vxDrill)) continue;
				Point3d ptDr = _Pt0-ez.vecZ()*(ez.vecZ().dotProduct(_Pt0-ez.ptOrg()) -ez.dH());
				ptDr.vis(40);
				ElemDrill elDrill(1, ptDr, -ez.vecZ(), ez.dH(),U(40), 0);
				el[0].addTool(elDrill);
			}	
			
		// mounting hole
			TslInst tslMount;
			if (_Map.hasEntity("tslMount"))
			{
				Entity ent = _Map.getEntity("tslMount");
				tslMount =(TslInst)ent;
			}
		
		// publish ref point for mounting hole
			_Map.setPoint3d("ptMount",ptStart);	
			_Map.setVector3d("vxMount",-vxDrill);	
		
		
		// create/delete
			if (bHasSleeve && !tslMount.bIsValid() && (_bOnDbCreated ||  _kNameLastChangedProp == "_Pt0"))	
			{
				sScriptname = "hsbOpeningZone";
				
				// prop arrays
				int nArProperties[]={1,0};
				double dArProperties[]={U(100),U(200)};
				String sArProperties[]={T("|Milling|"),sArNY[0]};
						
				nArProps=nArProperties;
				dArProps=dArProperties;
				sArProps=sArProperties;
				bmAr.setLength(0);
				
				entAr.setLength(0);
				entAr.append(el[1]);
				entAr.append(_ThisInst);
				

				ptAr.setLength(0);
				ptAr.append(ptStart-vxDrill*.5*dArProperties[0]);
								
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
						nArProps, dArProps, sArProps); // create new instance		
				tslNew.transformBy(Vector3d(0,0,0));
				_Map.setEntity("tslMount",tslNew);		
			}
			else if (!bHasSleeve && tslMount.bIsValid())	
			{
				tslMount.dbErase();	
			}
		// draw	
			dp.draw(bd);					
			dp.draw(bdSleeve);
			
		// output screw, sleeve, washer
			String sDiameterMM;
			sDiameterMM.formatUnit(dDiameter/U(1,"mm"),2,0);
			String sDiamMM ;
			sDiamMM .formatUnit(dDiamSleeveOuter /U(1,"mm"),2,0);		
			String sLMM ;
			sLMM .formatUnit(dLSleeve /U(1,"mm"),2,0);		
				
		
		
			String sCompKey = scriptName()+"_"+sScrewLengthMM+"_"+bHasSleeve+"_"+dDiameter;
			setCompareKey(sCompKey);

		// TslBom
			Map mapBOM;
			mapBOM.setString("Name", T("|Screw Connection|") );
			mapBOM.setInt("Qty", 1);
			//mapBOM.setDouble("Width", dXMain/U(1,"mm"));
			//mapBOM.setDouble("Length", dYMain/U(1,"mm"));				
			//mapBOM.setString("Mat", T("|Steel, zincated|"));	
			_Map.setMap("TSLBOM", mapBOM);

		// Sub parts
			Map mapShop,mapParts,mapPart;
			// connecting screw
			String sScrewType = T("|Metric Screw|");
			if (!bHasSleeve) sScrewType = T("|Wood Screw|");
			mapPart.setString("Name", sScrewType);		
			mapPart.setInt("Qty", 1);
			mapPart.setDouble("Length", dScrewLength/U(1,"mm"));		
			mapPart.setDouble("Height", dDiameter/U(1,"mm"));	
			mapPart.setString("Mat", T("|Steel, zincated|"));						
			mapParts.appendMap("part",mapPart);
			mapShop.setMap("parts",mapParts);
			if (bHasSleeve)
				Hardware( sScrewType , sScrewType , sScrewType  + " M" + sDiameterMM+" x "+sScrewLengthMM, dScrewLength,dDiameter, 1,  T("|Steel, zincated|"), "");
			else
				Hardware( sScrewType , sScrewType , sScrewType  + " " + sDiameterMM+" x "+sScrewLengthMM, dScrewLength,dDiameter, 1,  T("|Steel, zincated|"), "");

			// sleeve and washer
			if (bHasSleeve)
			{
			mapPart.setString("Name", T("|Threaded Sleeve|"));		
			mapPart.setInt("Qty", 1);
			mapPart.setDouble("Length", dLSleeve /U(1,"mm"));		
			mapPart.setDouble("Height", dDiamSleeveOuter /U(1,"mm"));	
			mapPart.setString("Mat", T("|Steel, zincated|"));						
			mapParts.appendMap("part",mapPart);
			mapShop.setMap("parts",mapParts);
			Hardware( T("|Screw|"), T("|Screw|"), T("|Screw|") + "M" + sDiamMM +" x "+sLMM , dLSleeve , dDiamSleeveOuter , 1,  T("|Steel, zincated|"), "");
			

			
			mapPart.setString("Name", T("|Washer|"));		
			mapPart.setInt("Qty", 1);
			mapPart.setDouble("Width", dWasherWidth /U(1,"mm"));		
			mapPart.setDouble("Length", dWasherHeight /U(1,"mm"));	
			mapPart.setDouble("Height", dWasherThickness /U(1,"mm"));	
			mapPart.setString("Mat", T("|Steel, zincated|"));						
			mapParts.appendMap("part",mapPart);
			mapShop.setMap("parts",mapParts);
			
			sDiamMM.formatUnit(dWasherWidth /U(1,"mm"),2,0);		
			sLMM.formatUnit(dWasherHeight /U(1,"mm"),2,0);					
			Hardware( T("|Washer|"), T("|Washer|"), T("|Washer|") + " " + sDiamMM +" / " +sLMM + " / " +  (dWasherThickness /U(1,"mm")) , dLSleeve , dDiamSleeveOuter , 1,  T("|Steel, zincated|"), "");
			
			}		
			_Map.setMap("TslShop",mapShop);	
			
			if (_Map.hasPoint3d("ptMark"))
			{
				Point3d ptMark = _Map.getPoint3d("ptMark");
				Mark mrk(ptMark,-vxDrill);
				for (int b= 0;b<bmV0.length();b++)
					if (bmV0[b].envelopeBody().hasIntersection(bd))
						bmV0[b].addTool(mrk);
				//ptMark.vis(1);	
				
			}			
				
		}
		

		
	}// end mode 2, connector mode		
	_Pt0.vis(5);
	
	
	
	
	
	
	
	


#End
#BeginThumbnail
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
4Z[BN'\<?\?D'_7O)_P"A1T`?_]E1
`



#End
