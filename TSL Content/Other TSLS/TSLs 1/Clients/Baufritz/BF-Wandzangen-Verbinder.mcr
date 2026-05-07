#Version 8
#BeginDescription
/// Version 1.4   th@hsbCAD.de   20.04.2010
/// wird eine gültige Wand im Wandmodus erkannt, so wird die Hauptbohrung als Weinmannbohrung erzeugt
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses Tsl erzeugt Wandzangen-Verbinder. Es stehen drei verschiedene Modi zur Verfügung. Bei den Modi
/// Stab oder Wand liegt es in der Verantwortung des Zeichners die Lage zwischen Wandgurt und Wandzange korrekt zu bestimmen
/// </summary>

/// History
/// Version 1.4   th@hsbCAD.de   20.04.2010
/// wird eine gültige Wand im Wandmodus erkannt, so wird die Hauptbohrung als Weinmannbohrung erzeugt
/// Version 1.3   th@hsbCAD.de   23.03.2010
/// bugfix Verteilung
/// Version 1.2   th@hsbCAD.de   25.01.2010
/// 18er Bohrung bohrt nicht vollständig durch
/// Version 1.1   th@hsbCAD.de   22.01.2010
/// diverse Parameter angepaßt
/// Version 1.0   th@hsbCAD.de   20.01.2010
/// initial

// basics and prop
	U(1,"mm");
	double dEps = U(0.01);
	String sArNY[] = {T("No"), T("Yes") };

	PropDouble dOffsetOK(0,U(0),"OK Zange");	
	PropDouble dRotation(1,0,T("|Rotation|"),_kAngle);
	PropDouble dDepthHouse(2,U(0),T("|House Depth|"));	
	PropDouble dGap(3,U(2),T("|Gap around House|"));	
			
	PropInt nColor(0,3,T("|Color|") );		
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));
	
// metal part dimensions
	double dXMain = U(120), dYMain=U(220), dZMain=U(8);	
	double dZCyl = U(106), dDiamCyl=U(60), dOffsetZCyl=U(40), dOffsetYCyl=U(30);	
	double dDiamSpax=U(6), dOffsetYSpax[]={U(90),U(20)},dOffsetXSpax[]={U(40),U(-40)};
	double dDiamWup=U(20), dOffsetYWup[]={U(-90),U(-90)},dOffsetXWup[]={U(-40),U(40)};
	double dDiamScrew=U(18), dOffsetYScrew=U(50);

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
	if (_bOnInsert)
	{	
		if (insertCycleCount()>1) { eraseInstance(); return; }
		String sArInsertMode[] = {T("|Beam|"), T("|Wall|"), T("|Beam + Wall|")};
		PropString sInsertMode(2, sArInsertMode, T("|Insertion Mode|"));

		String sArDistribution[] = { T("|Fixed Distribution|"), T("|Even Distribution|")};
		PropString sDistribution(1, sArDistribution, T("|Distribution Mode|"));
		PropDouble dDistribution(4,U(1250),T("|Distribution Offset|"));
		
		PropDouble dOffsetOK(0,U(0),"OK Zange");	
		PropDouble dRotation(1,0,T("|Rotation|"),_kAngle);
		PropDouble dDepthHouse(2,U(0),T("|House Depth|"));	
		PropDouble dGap(3,U(2),T("|Gap around House|"));
			
		PropInt nColor(0,3,T("|Color|") );		
		PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));


		showDialog();
		
		int nInsertMode = sArInsertMode.find(sInsertMode);
		
		
		String sMsg[] ={"Wandzange wählen", "Obergurt Wand wählen","Wandzange wählen"};
		_Beam.append(getBeam(sMsg[nInsertMode]));
		
		if (nInsertMode==2)
			_Beam.append(getBeam(sMsg[1]));	
		
		// either single beam mode selected or invalid beam picked (_Beam[0] == _Beam[1])
		if (_Beam.length()<2)
			_Pt0 = getPoint(T("Pick insertion point on side"));
		
		for(int i=0;i<_Beam.length();i++)
		{	
			if (!_Beam[i].vecX().isPerpendicularTo(_ZW))
			{	
				reportNotice("\neBauteil(e) muß horizontal ausgerichtet sein." + " " + T("|Tool will be deleted|"));
				eraseInstance();
				return;
			}		
		}	


		// get grips if required
		if(dDistribution>0)
		{
			_PtG.append(getPoint(T("|Pick start point|")));
			_PtG.append(getPoint(T("|Pick end point|")));
		}
		
		int nProps[]={nColor};
		double dProps[]={dOffsetOK,dRotation,dDepthHouse};
		String sProps[]={sDimStyle,sDistribution};
		nArProps=nProps;
		dArProps=dProps;
		sArProps=sProps;

		bmAr.append(_Beam);
	
		
		ptAr.append(_Pt0);
		ptAr.append(_PtG);	
		mapTsl.setInt("insertMode",nInsertMode );	
			
		tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
			nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance

		eraseInstance();
		return;		
	}// end on insert_______________________________________________________________________________________________

// this script has various modes
	// Mode = 0	insert mode, collects all possible connections and creates instances for each of them
	// Mode = 1  connector mode, holds all elements of a connection
	int nMode = _Map.getInt("Mode");	
	
// validate
	int bErase;
	if (_Beam.length()<1)
		bErase=true;	
	for(int i=0;i<_Beam.length();i++)
		if (!_Beam[i].vecX().isPerpendicularTo(_ZW))
			bErase=true;
	if (bErase)		
	{	
		reportNotice("\nBauteil(e) muß horizontal ausgerichtet sein." + " " + T("|Tool will be deleted|"));
		eraseInstance();
		return;
	}		

// the beams
	Beam bm[0];
	bm = _Beam;
	
// ints	
	int nInsertMode = _Map.getInt("insertMode");
	int bFlip =  _Map.getInt("flipSide");
	
// repos _Pt0
	_Pt0 = _Pt0-_ZW*(_ZW.dotProduct(_Pt0-_PtW)-dOffsetOK+.5*dYMain);

// add triggers
	String sTrigger[] = {T("|Flip XY-Axis|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		if (bFlip)bFlip=false;
		else bFlip=true;
		_Map.setInt("flipSide",bFlip);
	}
	
// standards
	Vector3d vx,vy,vz;
	vx = bm[0].vecX();
	vz = vx.crossProduct(_ZW);
	// flip vz for mode 1 and 2 if grip is on other side
	if (bm.length()<2 && vz.dotProduct(_Pt0-bm[0].ptCen())<0)
		vz*=-1;
	
	// flip vz for mode 3 if grip is on other side
	else if (bm.length()>1 && bm[0].vecX().isParallelTo(bm[1].vecX()) && vz.dotProduct(bm[1].ptCen()-bm[0].ptCen())<0)
		vz*=-1;

	// flip for mode 1
	if (nInsertMode==1)
		vz*=-1;		

	// make sure vy is always aligned with _ZW
	if (!_ZW.isParallelTo(vx) && _ZW.dotProduct(vx.crossProduct(-vz))<0)
		vx*=-1;
	
	vy = vx.crossProduct(-vz);


// MOE 0
	if (nMode==0)
	{
				
		String sArDistribution[] = { T("|Fixed Distribution|"), T("|Even Distribution|")};
		PropString sDistribution(1, sArDistribution, T("|Distribution Mode|"));
		PropDouble dDistribution(4,U(1250),T("|Distribution Offset|"));
		
		PropDouble dOffsetOK(0,U(0),"OK Zange");	
		PropDouble dRotation(1,0,T("|Rotation|"),_kAngle);
		PropDouble dDepthHouse(2,U(0),T("|House Depth|"));	
		PropDouble dGap(3,U(2),T("|Gap around House|"));
			
		PropInt nColor(0,3,T("|Color|") );		
		PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));		
		
		// on creation take properties from catalog
		if (_bOnDbCreated) 
		{
			setPropValuesFromCatalog(T("|_LastInserted|"));
		}
		
		int nDistribution=sArDistribution.find(sDistribution,0);

		
		int n;
		double dMyOffset;
		Vector3d vxDistribute = vx;
		Point3d ptIns=_Pt0;
		if (_PtG.length()>1 && dDistribution>0)
		{
			double d = abs(vx.dotProduct(_PtG[0]-_PtG[1]));
			n = d/dDistribution+1;
			dMyOffset = dDistribution;
			if(nDistribution==1)
			{
				if(n<=0)n=1;
				dMyOffset =d/n;
				n++;
			}
			
			if (vxDistribute.dotProduct(_PtG[1]-_PtG[0])<0)
				vxDistribute*=-1;
			ptIns = _PtG[0]-vz*vz.dotProduct(_PtG[0]-_Pt0);		
		}
		else
			n=1;
			

		int nProps[]={nColor};
		double dProps[]={dOffsetOK,dRotation,dDepthHouse};
		String sProps[]={sDimStyle};
		nArProps=nProps;
		dArProps=dProps;
		sArProps=sProps;

		bmAr.append(_Beam);

		mapTsl.setInt("insertMode",_Map.getInt("insertMode") );	
		mapTsl.setInt("Mode",1 );	
	
		for(int i=0;i<n;i++)
		{
			ptAr.setLength(0);
			ptAr.append(ptIns);
			//ptIns.vis(i);
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
			ptIns.transformBy(vxDistribute*dMyOffset);		
		}		
		eraseInstance();
		return;
	}



//MODE 1	
	else if (nMode==1)
	{
	//floor and wall beam
		Beam bmWall, bmFloor;
		if (nInsertMode!=1)
			bmFloor=bm[0];
		if (nInsertMode==1)
			bmWall=bm[0];	
		if (nInsertMode==2)
			bmWall=bm[1];	
					
	// rotate
		CoordSys cs;
		cs.setToRotation(dRotation,vz,_Pt0);
		vx.transformBy(cs);
		vy.transformBy(cs);
		
	// repos _Pt0
		Point3d ptOnBeam, ptOnWall;
		double dOffsetToWallFrame=U(24);
		if (nInsertMode==0 || nInsertMode==2)
			ptOnBeam= _Pt0 - vz * (vz.dotProduct(_Pt0-bm[0].ptCen())-.5*bm[0].dD(vz));
		else
			ptOnBeam= _Pt0 - vz * (vz.dotProduct(_Pt0-bm[0].ptCen())+.5*bm[0].dD(vz)+dOffsetToWallFrame);		
		ptOnBeam.vis(1);
		if (bm.length()>1)
			ptOnWall= _Pt0 - vz * (vz.dotProduct(_Pt0-bm[1].ptCen())+.5*bm[1].dD(vz));
		else
			ptOnWall=ptOnBeam+vz*dOffsetToWallFrame;
		
	// wall mode
		// find thicknesss at loaction
		double dThicknessWallZone;
		if (nInsertMode>0 && bmWall.element().bIsValid())
		{
			Element el = bmWall.element();
			int nZoneIndex = 1;
			if (el.vecZ().dotProduct(_Pt0-el.ptOrg())<0)
				nZoneIndex*=-1;
				
			Sheet sh[] = el.sheet(nZoneIndex);
			Body bd;
			for(int i=0;i<sh.length();i++)	
				bd.addPart(sh[i].realBody());
			
			Body bdTest(_Pt0,vx,vy,vz, dXMain, dYMain, U(20000),0,0,0);
			bdTest.intersectWith(bd);	
			
			Point3d ptBd[] = bdTest.extremeVertices(vz);
			ptBd = Line(_Pt0,vz).orderPoints(ptBd);
			if(ptBd.length()>0)
				_Pt0 = _Pt0-vz*vz.dotProduct(_Pt0-ptBd[0]);
			else
				_Pt0 = _Pt0-vz*vz.dotProduct(_Pt0-el.zone(nZoneIndex).ptOrg());			
			//bdTest.vis(4);
			
			
			// wall tooling
			for(int i=0;i<dOffsetXWup.length();i++)
			{
				Point3d pt = _Pt0;
				pt.transformBy(vx*dOffsetXWup[i]+vy*dOffsetYWup[i]);
				pt.vis(1);

				ElemDrill drill(nZoneIndex, pt, vz, U(2), dDiamWup, 0);
				el.addTool(drill);

				PLine plRec(vz);
				plRec.createRectangle(LineSeg(pt-(vx+vy)*dDiamWup/2*1.1,pt+(vx+vy)*dDiamWup/2*1.1),vx,vy);
				ElemNoNail elNN(nZoneIndex,plRec);
				el.addTool(elNN);

				//bdMain.addTool(drill);			
			}
			
		} 	
		else	
			_Pt0 = ptOnBeam;		
		//ptOnWall.vis(6);
	
		vx.vis(_Pt0,1);
		vy.vis(_Pt0,3);
		vz.vis(_Pt0,150);
		Point3d ptRef = _Pt0;//-vz*dDepthHouse	
	
	// draw main part
		Drill drill;
		Body bdMain(ptRef-vz*dDepthHouse,vx,vy,vz, dXMain, dYMain, dZMain,0,0,1);
		for(int i=0;i<dOffsetXSpax.length();i++)
		{
			Point3d pt = ptRef;
			pt.transformBy(vx*dOffsetXSpax[i]+vy*dOffsetYSpax[i]);
			drill = Drill (pt,pt+vz*dZMain,dDiamSpax/2);
			bdMain.addTool(drill);			
		}
		drill = Drill (ptRef+vy*dOffsetYScrew+vz*dZMain,ptRef+vy*dOffsetYScrew-vz*bm[0].dD(vz),dDiamScrew/2);
		bdMain.addTool(drill);	
		//bdMain.vis(5);
	
		Point3d ptCyl = ptRef-vz*dDepthHouse;
		ptCyl.transformBy(-vz*dOffsetZCyl-vy*dOffsetYCyl);	//ptCyl.vis(3);
		Body bdCyl(ptCyl ,ptCyl +vz*dZCyl, dDiamCyl/2);
		//bdCyl.vis(6);
	
	// tooling 
		if (bmFloor.bIsValid())
		{	
			drill.transformBy(-vz*(U(1)+dZMain));
			bmFloor.addTool(drill);	
			drill.cuttingBody().vis(4);
			Point3d pt =ptRef -vy*dOffsetYCyl-vz*dDepthHouse;
		// drill for welding
			drill = Drill (pt,pt-vz*U(10),U(70)/2);	
			bmFloor.addTool(drill);		
		// drill for cylinder
			drill = Drill (pt,pt-vz*U(50),dDiamCyl/2);	
			bmFloor.addTool(drill);
			
			// house
			if (dDepthHouse>0)
			{	
				BeamCut bc(ptRef,vx,vy,-vz, dXMain+dGap*2, dYMain*4, dDepthHouse*2,0,0,0);
				//hs.cuttingBody().vis(3);	
				bmFloor.addTool(bc);					
				//House hs(ptRef,vx,vy,-vz, dXMain+dGap*2, dYMain+dGap*2, dDepthHouse*2,0,0,0);
				//hs.setEndType(_kFemaleSide);
				//hs.setRoundType(_kReliefSmall);
				//hs.cuttingBody().vis(3);	
				//bmFloor.addTool(hs);	
			}
		}		
		if (bmWall.bIsValid())
		{	
			Point3d pt =ptRef -vy*dOffsetYCyl-vz*dDepthHouse;
			
	
			// drill with weinmann
			if (bmWall.element().bIsValid())
			{
				Element el = bmWall.element();
				Point3d pt1,pt2;
				pt1 = pt+vz*(dZCyl-dOffsetZCyl+U(10));
				pt2 = pt1+vz * (vz.dotProduct(el.zone(-1).ptOrg()-pt1) - el.zone(-1).dH());
				pt1.vis(6);
				pt2.vis(5);
				ElemDrill drill(-1, pt2, -el.zone(-1).vecZ(), abs(vz.dotProduct(pt1-pt2)), dDiamCyl, 0);
				el.addTool(drill);
				
				PLine plRec(vz);
				plRec.createRectangle(LineSeg(pt-(vx+vy)*dDiamCyl/2*1.1,pt+(vx+vy)*dDiamCyl/2*1.1),vx,vy);
				ElemNoNail elNN(-1,plRec);
				el.addTool(elNN);	
			}
			else
			{
				// drill for cylinder
				drill = Drill (pt+vz*(dZCyl-dOffsetZCyl+U(10)),pt-vz*U(50),dDiamCyl/2);	
				bmWall.addTool(drill);	
			}			
		/*	
			el.addTool(drill);

		
		
			*/
			
		}		
	// Display
		Display dp(nColor);
		dp.draw(bdMain);
		dp.draw(bdCyl);
		
	// compareKey
		String sCompare = scriptName();
		setCompareKey(sCompare);	
		
		model(scriptName());//Artikelnummer
		//dxaout("HSBDESC2","Schiebestüzenfuß");//Bezeichnung
		material("Stahl, verzinkt");		
	
	// hardware
		double dDiamSpax=U(6), dOffsetYSpax[]={U(90),U(20)},dOffsetXSpax[]={U(40),U(-40)};
		for (int i=0; i< dOffsetYSpax.length();i++)
			Hardware("Spax", "Spax", "Spax 5x60", U(60), U(5), 2, "Stahl, verzinkt", "");		
		Hardware("Schlüsselschraube", "Schlüsselschraube", "Schlüsselschraube M18x260", U(260), dDiamScrew, 1, "Stahl, verzinkt", "");


	}		





#End
#BeginThumbnail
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
0RGM^`HK1.YFU8****8'_V>Q_
`




#End
