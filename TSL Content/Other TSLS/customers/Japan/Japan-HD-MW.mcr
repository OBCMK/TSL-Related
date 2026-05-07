#Version 8
#BeginDescription
Version 1.1   17.05.2008   th@hsbCAD.de
- new option to house the MW connector
- new display 'hsbLayout added' to display symbol texts alligned with element plan view
Version 1.0   15.05.2008   th@hsbCAD.de
- creates a wall/wall connection with HD/MW metalparts between walls of different floors
- requires also the TSL Japan-HD-Bolt
- the tsl is only visible in plan view if the display 'Japanese Symbols' is added to the object 'hsbCAD Tsl O-instance'
  in the selected configuration

How to use:
1) HD-HD Connector
   - select a main stud of the (upper) element
   - select bottom and top plates as well as the corresponding stud 
      in the element below and an optional floor element (cross-selection supported)
   - select a point on the side where you want to place the connector
2) HW/MW Connector
   - select a main stud of the (upper) element
   - select bottom and top plates. Do not select a corresponding stud !
     Select an optional floor element (cross-selection supported)
   - select a point on the side where you want to place the connector

The direction can be swapped by dragging the grip of the (upper) HD-Connector. Properties of the
connector and the bolt are individually accessible

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	//For HD-N series
	String sArTypeHD[]={"HD-N5", "HD-N10", "HD-N15", "HD-N20","HD-N25"};
	PropString sTypeHD(1, sArTypeHD, T("|Type|" )+" HD",0);	
	
	double dArLengthHD[]={U(310),U(410),U(560),U(660),U(585)};
	double dArLengthHDBolt[]={U(300),U(400),U(500),U(600),U(800),U(1000),U(1100)};
	double dWidthHD=U(80);
	double dHeightHD=U(80);
 	double dThicknessHD=U(3.2);
	double dDiameterHD=U(30);
	double dArTriangleHD[]={U(100),U(120),U(200),U(250),U(230)};

	//For M16W 
	String sArTypeMW[]={T("|None|"),"M16W-150","M16W-180","M16W-240","M16W-300","M16W-390","M16W-450","M16W-510","M16W-540"};
	PropString sTypeMW(2,sArTypeMW,T("|Type|")+" MW");
	double dArLengthMW[]={U(150),U(180),U(240),U(300),U(390),U(450),U(510),U(540)};
	double dWidthMW=U(80);
	double dHeightMW=U(80);
	double dThicknessMW=U(9);
	double dDiameterMW=U(16);
		
 	double dArOffsetHD[]={U(10),U(20),U(30)};	
	PropDouble dOffsetHD(0, dArOffsetHD, T("|Offset|")); 
	PropString sMillIn(3, sArNY, T("|Housed Connection|") + " MW");	
	
	PropInt nColor(0,253, T("|Color|"));
	PropString sDimStyle(0, _DimStyles, T("Dimstyle"));	
	
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		_Beam.append(getBeam(T("|Select Main Beam|")));
		PrEntity ssE(T("|Select other beams and (optional) intersecting Floor Element|"), Beam());
		ssE.addAllowedClass(ElementRoof());
		Beam bmOther[0];
		Entity ents[0];
		if (ssE.go())
			ents = ssE.set();
		
		for (int i = 0; i < ents.length(); i++)
			if(ents[i].bIsKindOf(Beam()))
				bmOther.append((Beam)ents[i]);
			else if(ents[i].bIsKindOf(ElementRoof()))	
				_Element.append((ElementRoof)ents[i]);	
						
		_Pt0 = getPoint(T("|Insertion Point|"));
		
		for (int i = 0; i < bmOther.length();i++)
			if (_Beam.find(bmOther[i])<0)
				_Map.appendEntity("bm",bmOther[i]);
		showDialog();		
		return;
	}	
//end on insert________________________________________________________________________________


// add triggers
	String sTrigger[] = { T("|Add Beam|"),"------------------", T("|Add Floor Element|"),T("|Add Bolt|")};//, T("|Remove Beam|")
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
		
// check validity
	if (_Beam.length()<1)
	{
		eraseInstance();
		return;	
	}

// trigger0: Add Beam
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		Beam bmAdd = getBeam();
		if (_Beam.find(bmAdd )<0)
			_Map.appendEntity("bm",bmAdd);
	}
// trigger1: Remove Beam
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		; //not implemented yet
		//Beam bmRemove = getBeam();
		//int nFind = _Beam.findbmRemove);
		//if (nFind>0)// don't allow removing the main beam
		//	_Beam.removeAt(nFind);
	}	
// trigger2: Add Floor Element
	if (_bOnRecalc && _kExecuteKey==sTrigger[2]) 
	{
		PrEntity ssE(T("|Select a set of floor elements|"), ElementRoof());
		if (ssE.go()) 
			_Element.append(ssE.elementSet());

	}
	
// sort beams by orientation	
	Vector3d  vx, vy, vz;
	Beam bm0[0], bm1[0];
	GenBeam gbDrill[0];
	bm0.append(_Beam[0]);
	vx = bm0[0].vecX();
	
	for (int i = 0; i < _Map.length(); i++)
	{
		if(_Map.hasEntity(i))
		{
			Entity ent = _Map.getEntity(i);
			if (ent.bIsKindOf(Beam()))
			{
				Beam bm = (Beam)ent;
				if (bm.vecX().isParallelTo(vx))
					bm0.append(bm);
				else if (bm.vecX().isPerpendicularTo(vx))
				{
					bm1.append(bm);	
					gbDrill.append(bm);	
				}
			}
		}		
	}
	
// get type
	int nType=-1; // 0 = HD/HD, 1 = HD/M16W
	int bSlave = _Map.getInt("isSlave");
	if (bm0.length()>1 && bm1.length() > 0)
	{
		nType = 0;

		sTypeMW.set(sArTypeMW[0]);
	}
	else if (bm1.length()>0)
	{
		nType = 1;	

	}

	if (bSlave && nType == 1)
	{
		sTypeMW.setReadOnly(FALSE);	
		sTypeHD.setReadOnly(TRUE);	
	}		
	else
	{
		sTypeMW.setReadOnly(TRUE);	
		sTypeHD.setReadOnly(FALSE);	
	}
	// invalid type	
	if (nType == -1)
	if (_Beam.length()<1)
	{
		eraseInstance();
		return;	
	}	
	
	

// get elements
	Element el[0];
	el = _Element;
	for (int e = 0; e < el.length(); e++)
		gbDrill.append(el[e].genBeam());
			
// define coordinate system	
	Plane pn(bm1[0].ptCen(), vx);
	Point3d ptDir = Line(bm0[0].ptCen(),vx).intersect(pn,0);
	ptDir.vis(2);
	bm0[0].ptCen().vis(3);;
	vx = ptDir - bm0[0].ptCen();	vx.normalize();
		
// order horizontal beams
	bm1 = vx.filterBeamsPerpendicularSort(bm1);

// define base plane
	Plane pn0 (bm1[0].ptCen() - vx *.5*	bm1[0].dD(vx),vx);
	pn0.vis(2);	
		
// define opposite plane
	Plane pn1 (bm1[bm1.length()-1].ptCen() + vx *.5*	bm1[bm1.length()-1].dD(vx),vx);
	pn1.vis(2);	

// define mirr plane
	Plane pnMirr ((pn0.ptOrg()+pn1.ptOrg())/2,vx);

		
// continue coordinate system	
	vy = bm1[0].vecX();
	vz = vx.crossProduct(vy);
	
	// relocate _Pt0 to closest y plane 
	Point3d ptCen,pt1, pt2;
	ptCen = bm0[0].ptCen();
	_Pt0 = _Pt0 - vz*vz.dotProduct(_Pt0-ptCen) - vx * vx.dotProduct(_Pt0 - pn0.ptOrg());	
	pt1 = ptCen+vy*.5*bm0[0].dD(vy);
	pt2 = ptCen-vy*.5*bm0[0].dD(vy);	
	double d1, d2;
	d1 = abs(vy.dotProduct(_Pt0-pt1));
	d2 = abs(vy.dotProduct(_Pt0-pt2));
	if (d2<d1)
	{
		_Pt0.transformBy(vy*vy.dotProduct(pt2-_Pt0));
		vy*=-1;
	}
	else
		_Pt0.transformBy(vy*vy.dotProduct(pt1-_Pt0));	

// set dependent location/orientation for slave
	if (_Map.getInt("isSlave") && _Map.getEntity("Master").bIsValid())
	{
		Entity ent = _Map.getEntity("Master");
		_Entity.append(ent);
		setDependencyOnEntity(_Entity[_Entity.length()-1]);
		TslInst tsl = (TslInst)ent;
		_Pt0 = _Pt0 - vy*vy.dotProduct(_Pt0-tsl.ptOrg());
		setExecutionLoops(2);
	}	
		
// redefine vz	
	vz = vx.crossProduct(vy);	
	vx.vis(_Pt0,1);			
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);
	
// get selected types
	int nTypeHD = sArTypeHD.find(sTypeHD,0);
	int nTypeMW = sArTypeMW.find(sTypeMW,0);
	int nOffsetHD = dArOffsetHD.find(dOffsetHD,0);
	int nMillIn = sArNY.find(sMillIn);
		
// reference points
	Point3d ptRef = _Pt0 - vx * dOffsetHD;
	ptRef.vis(4);
	Point3d ptDr = ptRef+vy*.5*dHeightHD;
	Point3d ptDr2= Line(ptDr,vx).intersect(pn1,0);
	CoordSys csMirr;
	csMirr.setToMirroring(pnMirr);
	Point3d pt0 = _Pt0;
	pt0.transformBy(csMirr);
	
// create metal body
	Body bd;

// MW Type Body
	if (nType == 1  && _Map.getInt("isSlave"))
	{			
		// calc offset
		double dMinLength = U(50) + vx.dotProduct(ptDr2-ptDr);
		
		// detect length		
		for (int i = 0; i <dArLengthMW.length();i++ )
			if (dMinLength <= dArLengthMW[i])
			{
				dMinLength =	dArLengthMW[i];
				break;
			}
			
	// beamcut
		if (nMillIn)
		{
			bm1[bm1.length()-1].realBody().vis(2);
			BeamCut bc (ptDr2, vz, vy, vx, U(1000),dWidthMW, dThicknessMW*2,0,0,0 );
			bc.addMeToGenBeamsIntersect(gbDrill);
			ptDr2.transformBy(-vx*dThicknessMW);
		}			
			
		bd = Body(ptDr2,vx,vy,vz,dThicknessMW,dHeightMW,dWidthMW,1,0,0);
		bd.addPart(Body(ptDr2, ptDr2-vx*dMinLength,dDiameterMW/2 ));	
			

		
	// drill all intersecting beams
		Drill dr(ptDr2, ptDr2-vx*dMinLength,dDiameterMW/2);
		dr.addMeToGenBeamsIntersect(gbDrill);	
		

			
	}		
// HD Type Body
	else
	{	
		bd = Body(ptRef,vx,vy,vz,dThicknessHD,dWidthHD,dHeightHD,-1,1,0);
		bd.addPart(Body(ptRef,vx,vy,vz,dArLengthHD[nTypeHD],dThicknessHD,dWidthHD,-1,1,0));
		PLine plTriangle(vz);
		plTriangle.addVertex(ptRef);
		plTriangle.addVertex(ptRef+vy*dHeightHD);
		plTriangle.addVertex(ptRef-vx*dArTriangleHD[nTypeHD]);
		plTriangle.close();
		plTriangle.transformBy(-vx*dThicknessHD);
		Body bdTriangle(plTriangle, vz*dThicknessHD,0);
		bdTriangle.transformBy(-vz*.5*(dWidthHD-dThicknessHD));	
		bd.addPart(bdTriangle);
		bdTriangle.transformBy(vz *(dWidthHD-dThicknessHD));	
		bd.addPart(bdTriangle);
		
	// drill metalpart	
		Drill dr(ptDr , ptDr2, dDiameterHD/2);
		bd.addTool(dr);
		//bd.vis(3);
		_Map.setPoint3d("ptBolt", ptDr);
	
	// relocate bolt and slave
		if (_kNameLastChangedProp == "_Pt0" && !_Map.getInt("isSlave"))
		{
			Entity ent = _Map.getEntity("connectedBolt");
			TslInst tsl =(TslInst)ent;
			if (tsl.bIsValid())
				tsl.setPtOrg(ptDr);
			ent = _Map.getEntity("connectedTsl");
			tsl =(TslInst)ent;
			if (tsl.bIsValid())
				tsl.setPtOrg(pt0);
		}
	}

// assigning
	// get element from beams
	Element elSF;
	if (nType==1 && _Map.getInt("isSlave"))
	{
		elSF=bm1[bm1.length()-1].element();	
		elSF.plEnvelope().vis(1);
	}
	else
		elSF=bm0[0].element();
	if (elSF.bIsValid())	assignToElementGroup(elSF, true,0,'Z');	
	
// clone
	if (_bOnDbCreated && !_Map.getInt("isSlave"))
	{
		// order beams
		for (int i = 0; i < bm0.length();i++)
			for (int j= 0; j< bm0.length()-1;j++)	
			{
				double d1,d2;
				d1 = vx.dotProduct(_Pt0-bm0[j].ptCen());
				d2 = vx.dotProduct(_Pt0-bm0[j+1].ptCen());					
				if (d2>d1)
				{
					Beam bm=bm0[j];
					bm0[j] = bm0[j+1];
					bm0[j+1]=bm;		
				}
			}
		
		// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = -vx;
		Vector3d vUcsY = vy;
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		mapTsl.setInt("isSlave",true);
		mapTsl.setEntity("Master",_ThisInst);
		sArProps.append(sDimStyle);
		sArProps.append(sTypeHD);
		sArProps.append(sTypeMW);	
		sArProps.append(sMillIn);
					
		dArProps.append(dOffsetHD);
		nArProps.append(nColor);
		ptAr.append(pt0);

		// append inverted	
		if (nType == 0)	
		{
			for (int i = 0; i <bm0.length() ;i++)	
				if (i==bm0.length()-1)
					bmAr.append(bm0[i]);	
				else
					mapTsl.appendEntity("bm",bm0[i]);	
		}
		// append only one vertical beam for MW type
		else
			bmAr.append(bm0[bm0.length()-1]);	
		
		//append list of bm1		
		for (int i = 0; i <bm1.length() ;i++)
			mapTsl.appendEntity("bm",bm1[i]);		
		
	// create tsl cncline
		tslNew.dbCreate(scriptName(), vUcsX,vUcsY,bmAr, entAr, ptAr, 
      		nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
		_Map.setEntity("connectedTsl", tslNew);
							
	}
// end clone

// trigger3 and dbCreated: Add Bolt
	if(nType != 1 && 
		((_bOnDbCreated && !_Map.getInt("isSlave")) ||
		(_bOnRecalc && _kExecuteKey==sTrigger[3])))
	{
		// calc offset
		double dMinLength = U(100)+vx.dotProduct(pn1.ptOrg()-pn0.ptOrg())+ 2*(dThicknessHD+dOffsetHD);		
		// detect length
		for (int i = 0; i <dArLengthHDBolt.length();i++ )
			if (dMinLength <= dArLengthHDBolt[i])
			{
				dMinLength =	dArLengthHDBolt[i];
				break;
			}			
		
		// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = vx;
		Vector3d vUcsY = vy;
		GenBeam gbAr[0];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		
		ptAr.append(ptDr);
		entAr.append(_ThisInst);
		if (elSF.bIsValid())
			entAr.append(elSF);
		for (int e = 0; e < el.length(); e++)
			entAr.append(el[e]);				
		mapTsl.setInt("isSlave", true);
		gbAr.append(gbDrill);
		sArProps.append(sDimStyle);			
		dArProps.append(dMinLength);
		dArProps.append(U(50)+dThicknessHD);// offset
		dArProps.append(U(16));	// diameter	

		nArProps.append(nColor);
	// create tsl cncline
		tslNew.dbCreate("Japan-HD-Bolt", vUcsX,vUcsY,gbAr, entAr, ptAr, 
      		nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
		// make sure it will be executed twice
		tslNew.setPtOrg(ptDr);
		_Map.setEntity("connectedBolt", tslNew);		
	}	
// END create bolt
	
	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.addHideDirection(-vx);
	dp.addHideDirection(vx);
	dp.draw(bd);	
	
// buidl read direction vectors
	Vector3d vxRead, vyRead;
	vxRead = vy;
	if (vxRead.isParallelTo(_YW) && !vxRead.isCodirectionalTo(_YW))
		vxRead = _YW;
	else if (vxRead.isParallelTo(_XW) && !vxRead.isCodirectionalTo(_XW))
		vxRead = _XW;
	else if (vxRead.dotProduct(_XW)<0)
		vxRead *=-1;
	vxRead.vis(_Pt0,1);	
	vyRead = vxRead.crossProduct(-_ZW);		

// plan display
	Display dpPlan(nColor);
	dpPlan.dimStyle(sDimStyle);
	dpPlan.showInDispRep("Japanese Symbols");	
	dpPlan.addViewDirection(-vx);
	
// plan layout display
	Display dpPlanLayout(nColor);
	dpPlanLayout.dimStyle(sDimStyle);
	dpPlanLayout.showInDispRep("hsbLayout");	
	dpPlan.addViewDirection(vx);	
	
// Size	
	double dSize= dpPlan.textHeightForStyle("O", sDimStyle);	
	if (_PtG.length()<1)
		_PtG.append(_Pt0 + vz * (.6*bm0[0].dD(vz) + .5 * dSize));

// text orientation
	int nFlip = 1;
	if (!vyRead.isCodirectionalTo(vz) && vz.dotProduct(_Pt0-_PtG[0])<0)
		nFlip *=-1;
				
// displayed types
	Element elDisplayLayout;
	if (nType == 1 && _Map.getInt("isSlave"))
	{
		dpPlan.draw(sTypeMW,_PtG[0], vxRead, vyRead, 0,nFlip*6);
		// detect the element
		elDisplayLayout = bm1[bm1.length()-1].element();
		if (elDisplayLayout.bIsValid())
			dpPlanLayout.draw(sTypeMW,_PtG[0], elDisplayLayout.vecX(), -elDisplayLayout.vecZ(), 0,-nFlip*3);
	}	
	else
	{
		dpPlan.draw(sTypeHD,_PtG[0], vxRead, vyRead, 0,nFlip*3);
		//	if (nType==0)		
 		dSize *=.7;

		// detect the element
		if(_Map.getInt("isSlave"))
			elDisplayLayout = bm1[bm1.length()-1].element();
		else
			elDisplayLayout = bm0[0].element();
		if (elDisplayLayout.bIsValid())		
			dpPlanLayout.draw(sTypeHD,_PtG[0], elDisplayLayout.vecX(), -elDisplayLayout.vecZ(), 0,-nFlip*3);		
	}
// symbol
	PLine plCirc(vx);
	plCirc.createCircle(_PtG[0],vx,dSize/2 );
	PlaneProfile pp(plCirc);
	dpPlan.draw(pp,_kDrawFilled);	
	dpPlanLayout.draw(pp,_kDrawFilled);
	
	if (nType==0 || !_Map.getInt("isSlave"))
	{
		PlaneProfile pp2 = pp;
		pp2.shrink(-dSize*.2);
		pp.shrink(-dSize*.3);	
		pp.subtractProfile(pp2);	
		dpPlan.draw(pp,_kDrawFilled);	
		dpPlanLayout.draw(pp,_kDrawFilled);	
	}	
	
// bom
	Map mapPart;
	String sCompare;
	mapPart.setInt("Qty",1);
	if (nType==0 || !_Map.getInt("isSlave"))
	{
		mapPart.setDouble("Length",dArLengthHD[nTypeHD]);
		mapPart.setDouble("Width",dWidthHD);
		mapPart.setDouble("Height",dHeightHD);
		mapPart.setString("Mat","");
		mapPart.setString("Name", sTypeHD);
		mapPart.setString("Quality","");
		sCompare = dArLengthHD[nTypeHD] + String(dWidthHD) + String (dHeightHD) + sTypeHD;		
	}
	else
	{
		mapPart.setDouble("Length",dArLengthMW[nTypeMW]);
		mapPart.setDouble("Width",dWidthMW);
		mapPart.setDouble("Height",dHeightMW);
		mapPart.setString("Mat","");
		mapPart.setString("Name", sTypeMW);
		mapPart.setString("Quality","");	
		sCompare = dArLengthHD[nTypeMW] + String(dWidthMW) + String (dHeightMW) + sTypeMW;				
	}	
	_Map.setMap("TslBOM",mapPart);
					
// setCompare key
	setCompareKey(sCompare);
		
		


#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`:P!K``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$``("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("
M`@("`@,#`@(#`@("`P0#`P,#!`0$`@,$!`0$!`,$!`,!`@("`@("`@("`@,"
M`@(#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#
M`P,#`P,#`__$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`2P!D`,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`/W\H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`\*UO\`:*^&OAGX
M@7WPZ\1W>I:%JEA<Z1:2:OJ%G$OAQI=9TVTU.U9M2M[N5[.WCCOK2.:XO8+6
M&)Y2S/Y$<DT8![;9WEI?VEK?V%U;WMA>V\%Y97MG/%<VEW:7,2S6UU:W$+-'
M/;RPNDB21LRLKJRD@@T`6*`"@`H`*`"@`H`*`"@#\6_VT?\`DOGB#_L#>&?_
M`$S6U?S3XR_\E/@/^Q70_P#4O&G]!^$__).XW_L8UO\`U&P9\I5^2'Z<?N?^
MRO\`\D"^'G_7IK?_`*D^MU_<65?\BO+?^P7#_P#IJ!_'>9?\C''_`/837_\`
M3LCZ"KO.(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/$OVC?^2+>./\`
MKUTG_P!2#2:`/P;K^#C^T3VG]G;_`)+7\./^QKT7_P!.-M7ZWX-?\E/C_P#L
M5UO_`%+P1^8^*_\`R3N"_P"QC1_]1L8?O17]+'\^!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0!^//[4?_)>?'W^_X8_]0KPW0!YCX4^(/CCP+>VU_P"$
MO$^JZ+/:1W$,$,4RW6F^3=B3[1%/HU\LUA=1M)(TP6:V<+,L<ZXEB1U-@V/T
MN^`/[1LGQ<U&X\+ZQX<32/$>GZ)<:W<7VFW+2:)>V]I>Z982F&VNB;K3YC-J
ML6V!I;Q=L+L9\L$!^@?H?4U`!0`4`%`!0`4`%`'XM_MH_P#)?/$'_8&\,_\`
MIFMJ_FGQE_Y*?`?]BNA_ZEXT_H/PG_Y)W&_]C&M_ZC8,^4J_)#]./U:_9,^+
M<.GZ%X?^&_B"4I!=E4\(WGDVD%O:SW1O[V]TK4;MKF)B;J^:/[#^YGDDN;Z6
MW:0!K6(?W%E7_(KRW_L%P_\`Z:@?QWF7_(QQ_P#V$U__`$[(^]Z[SB"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#XC_:E^+5G+HVH?#?P[/Y]R+NT'BV
M]58GM;:.VEAN8M!@:2-C+?&Z-G-<30LJVXMOLV]II)TM`#\BJ_@X_M$]I_9V
M_P"2U_#C_L:]%_\`3C;5^M^#7_)3X_\`[%=;_P!2\$?F/BO_`,D[@O\`L8T?
M_4;&'[T5_2Q_/@4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`?CS^U'_R7
MGQ]_O^%__4*\-T`>`T`?7_[%'_)6-=_[)YK'_J2>$*`/U%H`*`"@`H`*`"@`
MH`_%O]M'_DOGB#_L#>&?_3-;5_-/C+_R4^`_[%=#_P!2\:?T'X3_`/).XW_L
M8UO_`%&P9\I5^2'Z<?3GAL9\/Z6.1FS0?*Q5AG(X92"I]P01VK^XLJ_Y%>6_
M]@N'_P#34#^.\R_Y&./_`.PFO_Z=D?0'C7]J+XD_V5X)LM#U5M"UR#^WX/%&
MH0:3H%[9Z_%%%I3:%>I%J>G7/]G7ZA=2^TPV\<,#/*LD1V.MO9=YQ'U=^S)X
MY\5?$'X=76N^+]5_M?58O%.KZ:EW]ATW3\6=K;Z<\$/D:79VT)VM/*=YCW'?
MRQ`&`#Z'H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/!?CE\77^&^F6FF:(MM/
MXMUV.=[+SVCDAT;3X72*;6+JT#%YI&DD,5I%(JQ2RPSLS,EI)%*`?FIK<T]Q
M:WUS=3SW5U<3?:;JZNI7GNKJYN+M9KBZNIY6+SW,TSO))*[%G=V9B2Q-`'RG
M7\'']HGM/[.W_):_AQ_V->B_^G&VK];\&O\`DI\?_P!BNM_ZEX(_,?%?_DG<
M%_V,:/\`ZC8P_>BOZ6/Y\"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#\
M>?VH_P#DO/C[_?\`"_\`ZA7AN@#P&@#Z_P#V*/\`DK&N_P#9/-8_]23PA0!^
MHM`!0`4`%`!0`4`%`'XM_MH_\E\\0?\`8&\,_P#IFMJ_FGQE_P"2GP'_`&*Z
M'_J7C3^@_"?_`))W&_\`8QK?^HV#/E*OR0_3CZ=\,_\`(`TK_KTC_K7]Q95_
MR*\M_P"P7#_^FH'\=YE_R,<?_P!A-?\`].R-*\M(KV!H)<@9#(Z\/%(GW70]
MB.01T9693E6(/><1]X?L<J+3X9:MIDLUN;^S\9:K-=6\4RN\,-[8Z6]I.8^'
M6"813>6[*NXPR+]Z-PIL&Q]94`%`!0`4`%`!0`4`%`!0`4`%`!0`4`>0?'3Q
ME?\`@?X<:OJFB:I'I/B2YGL--\-SR6T%WYFJ3W*7$L"P7=I<P$_V3::G(3-$
MRJD#L/F"T`?FKJFKZSK^H76L>(-4N=9UB^=9+W4;L0I),Z*$18X+:.."TMHT
M54CMX(XXHU4*JCG)L&QS^K?\@^X_[9?^CHZ`/E>OX./[1/:?V=O^2U_#C_L:
M]%_].-M7ZWX-?\E/C_\`L5UO_4O!'YCXK_\`).X+_L8T?_4;&'[T5_2Q_/@4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`?CS^U'_R7GQ]_O\`A?\`]0KP
MW0!X#0!]?_L4?\E8UW_LGFL?^I)X0H`_46@`H`*`"@`H`*`"@#\6_P!M'_DO
MGB#_`+`WAG_TS6U?S3XR_P#)3X#_`+%=#_U+QI_0?A/_`,D[C?\`L8UO_4;!
MGRE7Y(?IQ].^&?\`D`:5_P!>D?\`6O[BRK_D5Y;_`-@N'_\`34#^.\R_Y&./
M_P"PFO\`^G9&Y7><1VWP]\=ZM\.?$MMXBTI5G01-9:MIDNQ8=7TJ5XY)K%I6
M1FM)UEBAF@NH\-%+"FX2V\EQ;W)L&Q^HGACQ'I?BW0=,\1Z+))+INJ0&:W,T
M303H8Y9+>>">)ON3PW,,T+@%EW1,49E(9@#>H`*`"@`H`*`"@`H`*`"@`H`*
M`,O6];TGPUI-_KNN7T&F:3I=N]U>WMP6$<,28`PJ*SS3.[)''#&KR2R2)'&C
M2.JD`_+_`.)?Q(UCXF:\FK:C#'865A!)8Z-I%O/<RP6=HUU/<&XG\Z9HY-7N
M$>WCN;B"*W21+&U3R\6ZLP!YW0!G:M_R#[C_`+9?^CHZ`/E>OX./[1/:?V=O
M^2U_#C_L:]%_].-M7ZWX-?\`)3X__L5UO_4O!'YCXK_\D[@O^QC1_P#4;&'[
MT5_2Q_/@4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`?CS^U'_`,EY\??[
M_A?_`-0KPW0!X#0!]?\`[%'_`"5C7?\`LGFL?^I)X0H`_46@`H`*`"@`H`*`
M"@#\6_VT?^2^>(/^P-X9_P#3-;5_-/C+_P`E/@/^Q70_]2\:?T'X3_\`).XW
M_L8UO_4;!GRE7Y(?IQ]<^&O!/Q,E\/:+/I_PS\9ZC87.EV5W97]KI,[6UY:W
M=O'<V]S;.J,)+>2*5&1P?F5E;C.!_<65?\BO+?\`L%P__IJ!_'>9?\C''_\`
M837_`/3LBGXBB\5>$7L(O%'@KQ#X??5/M7]G+JUN;'[9]A6!KO[.;A5$GDBY
MM]^#QYR?WA7><1<\/Z7XW\4V+:GX:^'_`(HUW3TN9;-KW2[)[RV6ZMPAF@,L
M*,HE021DKG.'4]",@'U%^SG+\7O#/C.U\/:MX&\6:/X+UT7[ZI)K6GW4>F:3
M>VFF7MY::C:2,H6SNKJYM[>SE'W)A/%N!DBC90#[VH`*`"@`H`*`"@`H`*`"
M@`H`*`/B?]I2^^,&LZW%X1\.>"/$VH^"8+2SOY+GP_;_`&V#Q#>R$2#^U98(
MV>WCT^YA*Q:>Q0&1!>2B;=9&S-@V/DK5/#?Q$T*PN-4UCX:^+M+TVT"-=7]]
MI\EK:6ZR2I!&9IY45(PTTD:`DC+.HZF@#!\/2^(?%ES+9>&/"&N:[=P6BWTU
MMI40O9X;-W6);B2.`,R1>8Z+N(&"Z@\D9`-_5?!'Q/BTZ\EO/A?XTL;2V@>Z
MNKR?29T@M;:U'VB>>9V152)(HF9F+`*`2>!0!\=5_!Q_:)[3^SM_R6OX<?\`
M8UZ+_P"G&VK];\&O^2GQ_P#V*ZW_`*EX(_,?%?\`Y)W!?]C&C_ZC8P_>BOZ6
M/Y\"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#\>?VH_^2\^/O]_PO_ZA
M7AN@#P&@#Z__`&*/^2L:[_V3S6/_`%)/"%`'ZBT`%`!0`4`?&7[77B7Q+X<_
MX5[_`,(]XCU_P_\`:_\`A+/MG]AZUJ>C_:_L_P#PC7V?[5_9UU#]H\KSY]GF
M;MGG2;<;VS]7PQ@L+C/KWUFA&M[+V/+S?9O[6]K-;\J^XX<94G2]ER2<;\U[
M>7+;\SXQ_P"%E_$G_HHWC_\`\+3Q-_\`+2OJ_P"Q<J_Z`:?W/_,X?K%?_GY(
M/^%E_$G_`**-X_\`_"T\3?\`RTH_L7*O^@&G]S_S#ZQ7_P"?DCB]::3Q)?R:
MKXBN+K7M4E2*.74M:N[G5+^2.!!'#')>7TLLSI'&H55+D*H`&`*\S&<%\)9C
M5C7S#AO+L?6A!4XU,1A*-><8)RDH*=6,I*"E*4E%.R<I.UVST,)G^>8"FZ.!
MSC&8*C*3FZ=#$UJ,'-I1<W&G.,7)QC%.35[12O9(R?[#T?\`Z!MI_P!^5_PK
MD_XAWP'_`-$=D_\`X;L+_P#*CJ_ULXI_Z*/,_P#PNQ/_`,M/0;/Q]X^TZSM=
M/T_QWXVL+"PMH+.QL;/Q;XAM;.SL[6)8+:UM;:#45CM[:&%$C2*-55%154``
M"O<AD644X1IT\OHPA!*,8QC:,8I648I-)))626B6B/'EBL3.4ISK3E.3<I2D
M[MMN[;;U;;U;>K9PWCGQ3XHUZYT/^WO$OB+7?LG]I_9#K6N:IJQM//CM//\`
MLIU"ZE-MYODP[_+V[_)3=G8N.#,,JRZE['V>$IPOS7LGTY;=>ES2C7JOFO-Z
M6M^)J>"?&?C+0]&>ST3Q?XJT6S:_NYVL](\1ZSI=J9W*(\[6UC>Q1F9ECC#.
M5W$(H).!C?!91EM2@I3P=.3YFKM/IMU)J5ZT9651I)+0Z[_A9?Q)_P"BC>/_
M`/PM/$W_`,M*ZO[%RK_H!I_<_P#,S^L5_P#GY(/^%E_$G_HHWC__`,+3Q-_\
MM*/[%RK_`*`:?W/_`##ZQ7_Y^2#_`(67\2?^BC>/_P#PM/$W_P`M*/[%RK_H
M!I_<_P#,/K%?_GY(/^%E_$G_`**-X_\`_"T\3?\`RTH_L7*O^@&G]S_S#ZQ7
M_P"?D@_X67\2?^BC>/\`_P`+3Q-_\M*/[%RK_H!I_<_\P^L5_P#GY(/^%E_$
MG_HHWC__`,+3Q-_\M*/[%RK_`*`:?W/_`##ZQ7_Y^2#_`(67\2?^BC>/_P#P
MM/$W_P`M*/[%RK_H!I_<_P#,/K%?_GY(/^%E_$G_`**-X_\`_"T\3?\`RTH_
ML7*O^@&G]S_S#ZQ7_P"?D@_X67\2?^BC>/\`_P`+3Q-_\M*/[%RK_H!I_<_\
MP^L5_P#GY(/^%E_$G_HHWC__`,+3Q-_\M*/[%RK_`*`:?W/_`##ZQ7_Y^2#_
M`(67\2?^BC>/_P#PM/$W_P`M*/[%RK_H!I_<_P#,/K%?_GY(/^%E_$G_`**-
MX_\`_"T\3?\`RTH_L7*O^@&G]S_S#ZQ7_P"?D@_X67\2?^BC>/\`_P`+3Q-_
M\M*/[%RK_H!I_<_\P^L5_P#GY(QO$/COQUJ>C7MAJ?C?QEJ5C.L2W%CJ'BK7
MKZSG"7$4J">UNM0>*8+(B.`Z'#(K#D`C'$9/ED*%24<%3BXK1V?^94,16YHK
MVCMV.*\#>(O$.@W\]SH6OZYH=S+I5O!+<:-J^H:5/)`95D,$DUA<Q.\'F1HW
MELQ7**<9`KBP&5Y?4G44\)"2C%633[^IK5K58I6FXZGI%Q\0OB#>6\]I=^/O
M'-U:74,MM<VMQXO\13V]Q;SHT4T$\,NI,DT,D;,C(ZE65B""#7I_V+E7_0#3
M^Y_YF'UBO_S\D>=_V'H__0-M/^_*_P"%>#_Q#O@/_HCLG_\`#=A?_E1[7^MG
M%/\`T4>9_P#A=B?_`):7=.M8-'O;;4M(5M+U&RE2>SO].DEL;VTGB8/'-;75
MLZ2P2HZJRNC*00"#D5UX+@OA++:LJ^7<-Y=@*TH.G*IA\)1H3<&XR<'.E&,G
M!RC&3BW9N,7:Z1RXO/\`/,=3C1QV<8S&48R4XTZ^)K58*:3BIJ-2<HJ2C*24
MDKI2:O9L[W_A9?Q)_P"BC>/_`/PM/$W_`,M*]/\`L7*O^@&G]S_S//\`K%?_
M`)^2#_A9?Q)_Z*-X_P#_``M/$W_RTH_L7*O^@&G]S_S#ZQ7_`.?D@_X67\2?
M^BC>/_\`PM/$W_RTH_L7*O\`H!I_<_\`,/K%?_GY(/\`A9?Q)_Z*-X__`/"T
M\3?_`"TH_L7*O^@&G]S_`,P^L5_^?DC]FZ_*3W`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@#\>?VH_P#DO/C[_?\`"_\`ZA7AN@#P&@#Z_P#V*/\`DK&N_P#9/-8_
M]23PA0!^HM`!0`4`%`'PQ^VBI/\`PK7`)Q_PF/0$X_Y%7'2OH^'\YR?*/K?]
MJYK@\K]O[+V7UO%4,-[3V?M.?V?MIPY^3GAS\M^7FC>W,K\N)PN*Q/)]6PU6
MO[._-[*G.?+>W+S<B?+>SM>U[.VQ\,;'_NM_WR?\*^B_USX/_P"BKR?_`,.>
M"_\`EYS?V5FG_0MQ7_A/5_\`D`V/_=;_`+Y/^%'^N?!__15Y/_X<\%_\O#^R
MLT_Z%N*_\)ZO_P`@&Q_[K?\`?)_PH_USX/\`^BKR?_PYX+_Y>']E9I_T+<5_
MX3U?_D`V/_=;_OD_X4?ZY\'_`/15Y/\`^'/!?_+P_LK-/^A;BO\`PGJ__(!L
M?^ZW_?)_PH_USX/_`.BKR?\`\.>"_P#EX?V5FG_0MQ7_`(3U?_D#FM?M;J:?
M33#;3RB/[;O,4,CA-T<(3<54[<D'&<9P<=*\W,>+^$I^QY.*,HER\]^7,L&[
M?#;:MIL;4<KS*/-?+L3';_EQ57?^X6]!M[B"Q*2P30O]IG;9)$\;;2WRG:R@
MX(Z&M\#QCPC"@HRXIRB+4I:/,L$G]SK$U<KS/FTR[%6LO^8>K_\`(&UL?^ZW
M_?)_PKK_`-<^#_\`HJ\G_P##G@O_`)>9_P!E9I_T+<5_X3U?_D`V/_=;_OD_
MX4?ZY\'_`/15Y/\`^'/!?_+P_LK-/^A;BO\`PGJ__(!L?^ZW_?)_PH_USX/_
M`.BKR?\`\.>"_P#EX?V5FG_0MQ7_`(3U?_D`V/\`W6_[Y/\`A1_KGP?_`-%7
MD_\`X<\%_P#+P_LK-/\`H6XK_P`)ZO\`\@&Q_P"ZW_?)_P`*/]<^#_\`HJ\G
M_P##G@O_`)>']E9I_P!"W%?^$]7_`.0#8_\`=;_OD_X4?ZY\'_\`15Y/_P"'
M/!?_`"\/[*S3_H6XK_PGJ_\`R`;'_NM_WR?\*/\`7/@__HJ\G_\`#G@O_EX?
MV5FG_0MQ7_A/5_\`D`V/_=;_`+Y/^%'^N?!__15Y/_X<\%_\O#^RLT_Z%N*_
M\)ZO_P`@&Q_[K?\`?)_PH_USX/\`^BKR?_PYX+_Y>']E9I_T+<5_X3U?_D`V
M/_=;_OD_X4?ZY\'_`/15Y/\`^'/!?_+P_LK-/^A;BO\`PGJ__(!L?^ZW_?)_
MPH_USX/_`.BKR?\`\.>"_P#EX?V5FG_0MQ7_`(3U?_D`V/\`W6_[Y/\`A1_K
MGP?_`-%7D_\`X<\%_P#+P_LK-/\`H6XK_P`)ZO\`\@&Q_P"ZW_?)_P`*/]<^
M#_\`HJ\G_P##G@O_`)>']E9I_P!"W%?^$]7_`.0*6H0RO9S(D4C,0FU51F8X
MD0G"@9Z"L<3QCP@Z%2,>*LG;:T2S/!7^Y5RH97F:E'_A.Q22_P"H>K_\@8/A
M^TNX)W,UK<0C[#`@,L,D8WJW*Y91\P].M<&7\7\)TYU.?BC*8+E5N;,L&NOG
M61K5RS,FE;+\2[/I0J__`"!U>Q_[K?\`?)_PKU?]<^#_`/HJ\G_\.>"_^7F'
M]E9I_P!"W%?^$]7_`.0#8_\`=;_OD_X4?ZY\'_\`15Y/_P"'/!?_`"\/[*S3
M_H6XK_PGJ_\`R`;'_NM_WR?\*/\`7/@__HJ\G_\`#G@O_EX?V5FG_0MQ7_A/
M5_\`D`V/_=;_`+Y/^%'^N?!__15Y/_X<\%_\O#^RLT_Z%N*_\)ZO_P`@&Q_[
MK?\`?)_PH_USX/\`^BKR?_PYX+_Y>']E9I_T+<5_X3U?_D`V/_=;_OD_X4?Z
MY\'_`/15Y/\`^'/!?_+P_LK-/^A;BO\`PGJ__(!L?^ZW_?)_PH_USX/_`.BK
MR?\`\.>"_P#EX?V5FG_0MQ7_`(3U?_D#]SJ_.CTPH`*`"@`H`*`"@`H`*`"@
M`H`*`,3Q+K]CX4\.Z[XGU)9FT_P]I&HZS>1VPA:ZFM],M);N6"T2XFACDNY%
MA,<2/+&K2.BEUSD`'X>^-?&NH?$+QAXE\8:G)#)=ZOJC-_HRA;:*VM+>WL+&
MVM<VEL[6UO8VMM;QO-"LSI`KSL\S.[@',4`?7_[%'_)6-=_[)YK'_J2>$*`/
MU%H`*`"@`H`^)/VQM>UG0_\`A7/]C^#?$/BW[3_PEWVC^P;6>Y_L_P`C_A&/
M*^U>3;R[//\`-EV9VY^S28S@X_*/$_PB?BI_8=N(Z7#_`/8/US^)A8XCV_UW
MZKMS8S"<GLOJFMO:<WM%\'+[WU?#'$LN'/KO+ETL?];]C\-1T_9^R]KO:C5O
MS>TT^&W+UOI\2?\`">>,_P#HC?Q!_P#!5>__`"OK\H_XE&E_T<7#?^&RG_\`
M/<^J_P"(E5/^B=J_^%$__F,/^$\\9_\`1&_B#_X*KW_Y7T?\2C2_Z.+AO_#9
M3_\`GN'_`!$JI_T3M7_PHG_\QA_PGGC/_HC?Q!_\%5[_`/*^C_B4:7_1Q<-_
MX;*?_P`]P_XB54_Z)VK_`.%$_P#YC#_A//&?_1&_B#_X*KW_`.5]'_$HTO\`
MHXN&_P##93_^>X?\1*J?]$[5_P#"B?\`\QA_PGGC/_HC?Q!_\%5[_P#*^C_B
M4:7_`$<7#?\`ALI__/</^(E5/^B=J_\`A1/_`.8R&3XEZS9O%'J_P^\0^'S/
MO^R_VZ)M,%UY2AIOLWG:?^^\H-%OV_=\Z//WA6M+Z(%:K?V?B%0ERVORY3S[
MWM?DS65MNMK]+V9G/Q0]E;GR"<;WM?%..UK_`!857M?H-M_B5KU\)7TCX:>*
M]<MX)3;R7FBPSZA:)<*B2-`T\%@0LRQRQ,4."%E0XPPS-3Z(56E+DGXAX>+7
M2651B_NEFT7^!4/$V4XJ4.'ZDH]&L3)K33=81HL?\)YXS_Z(W\0?_!5>_P#R
MOJ/^)1I?]'%PW_ALI_\`SW*_XB54_P"B=J_^%$__`)C#_A//&?\`T1OX@_\`
M@JO?_E?1_P`2C2_Z.+AO_#93_P#GN'_$2JG_`$3M7_PHG_\`,8?\)YXS_P"B
M-_$'_P`%5[_\KZ/^)1I?]'%PW_ALI_\`SW#_`(B54_Z)VK_X43_^8P_X3SQG
M_P!$;^(/_@JO?_E?1_Q*-+_HXN&_\-E/_P">X?\`$2JG_1.U?_"B?_S&'_">
M>,_^B-_$'_P57O\`\KZ/^)1I?]'%PW_ALI__`#W#_B)53_HG:O\`X43_`/F,
M/^$\\9_]$;^(/_@JO?\`Y7T?\2C2_P"CBX;_`,-E/_Y[A_Q$JI_T3M7_`,*)
M_P#S&'_">>,_^B-_$'_P57O_`,KZ/^)1I?\`1Q<-_P"&RG_\]P_XB54_Z)VK
M_P"%$_\`YC#_`(3SQG_T1OX@_P#@JO?_`)7T?\2C2_Z.+AO_``V4_P#Y[A_Q
M$JI_T3M7_P`*)_\`S&'_``GGC/\`Z(W\0?\`P57O_P`KZ/\`B4:7_1Q<-_X;
M*?\`\]P_XB54_P"B=J_^%$__`)C#_A//&?\`T1OX@_\`@JO?_E?1_P`2C2_Z
M.+AO_#93_P#GN'_$2JG_`$3M7_PHG_\`,8?\)YXS_P"B-_$'_P`%5[_\KZ/^
M)1I?]'%PW_ALI_\`SW#_`(B54_Z)VK_X43_^8P_X3SQG_P!$;^(/_@JO?_E?
M1_Q*-+_HXN&_\-E/_P">X?\`$2JG_1.U?_"B?_S&'_">>,_^B-_$'_P57O\`
M\KZ/^)1I?]'%PW_ALI__`#W#_B)53_HG:O\`X43_`/F,BE^(OB:S03:C\+/&
M6E6:R11RZAJ=I<V5A;F>5((C<7,NGA8E::2.,9ZM(J@$L`:A]$.I*2A'Q$PS
M;T265Q;^Z.;MOY)BEXF3A%R?#U2*BKMO$2227F\(DB*/XHZE=RI;:3X&UO7;
MEH#=-:Z)))J-S#;*T:-/+#%8;DA626)"^"H:1!G+#-U/H?UZ*3GXA4(IZ+FR
MGD_&>:Q3^1%/Q0]I=4\@G+EWMBF[=OAPKL6O^$\\9_\`1&_B#_X*KW_Y7UE_
MQ*-+_HXN&_\`#93_`/GN:?\`$2JG_1.U?_"B?_S&'_">>,_^B-_$'_P57O\`
M\KZ/^)1I?]'%PW_ALI__`#W#_B)53_HG:O\`X43_`/F,/^$\\9_]$;^(/_@J
MO?\`Y7T?\2C2_P"CBX;_`,-E/_Y[A_Q$JI_T3M7_`,*)_P#S&'_">>,_^B-_
M$'_P57O_`,KZ/^)1I?\`1Q<-_P"&RG_\]P_XB54_Z)VK_P"%$_\`YC#_`(3S
MQG_T1OX@_P#@JO?_`)7T?\2C2_Z.+AO_``V4_P#Y[A_Q$JI_T3M7_P`*)_\`
MS&'_``GGC/\`Z(W\0?\`P57O_P`KZ/\`B4:7_1Q<-_X;*?\`\]P_XB54_P"B
M=J_^%$__`)C#_A//&?\`T1OX@_\`@JO?_E?1_P`2C2_Z.+AO_#93_P#GN'_$
M2JG_`$3M7_PHG_\`,9^VU?U<?E04`%`!0`4`8VC^(_#WB'[9_8&O:-KG]FW!
ML]0_L?5+'4_L%VN<VMY]BGD^RW`VM^[DVM\IXXH`V:`"@`H`*`"@`H`^&_VW
M/BI+X7\'6?PZTQ83?>.())]6NC/=17>FZ+IM_8RP1VL<`16?4;N*>)I9)718
M-/NH6@<WD<MN?H'Z'YCZ'_QY?]MI/Y+0!L4`?77[$\L;?%S78XW9BOPXUGSE
M**HBF7Q1X2`1&61C*IA,+[F6,@N5VD*'D`/U*H`*`"@`H`\%^-__`#+'_<:_
M]Q-!Z&`_Y>_]N_\`MQX)3/0"@`H`*`"@#YG_`&AO^/GP1_W,W_HO1:]_(O\`
MF*_[A_\`N0\7-_\`F'_[B?\`MAO_`+/7_(H:W_V-U_\`^F?0JY,X_P!]E_@C
M^IUY;_NE/UE_Z4SWFO+.\*`"@`H`*`"@`H`*`"@`H`*`"@`H`\P^,G_).=>_
MZ^/#_P#ZDNCUV9?_`+[AO\:_)G/B_P#=J_\`@E^1X7\`O^1XNO\`L2[O_P!.
MV@UZ^=_PJ'^-_D>7E'Q5_2/ZGV'7SA[@4`%`!0`4`%`!0!]ZTCY\*`"@`H`*
M`/P'\/ZQJOAW4-/US0M1O='UC3I))++4=/N)+6[MV=9890DL3`F.2"66*2-M
MR21S21NK)(RL;?(-OD?7_P`//VRO&NC7T5O\1;6'Q=HCJZS7^F65AI7B6TD:
M572>**V^RZ;J$"0^;%]E,-F[%HG^U#RG6X-@V/O3P1\6?AU\19;FV\&>*;'6
M+RTA-S<:?Y5[IVI1VJRI`UV--U6UM;I[19I(8VG2)HU:>$,P,J;@#T6@`H`*
M`*6I:C9:1IU_JVI7,=GIVEV5UJ-_=S$B*ULK*![FZN92H)$<4$4CM@'A3Q0!
M^!WQ<^).L?%CQUJOBS5#(HN9!;:3IOVJ2\@T?28686.DV;M'&ICB5F:1XH85
MGN);BZ,:O<N*/T#]##T=&AM%CD&QVD=U4X!*\+D#ZJWY4`7KJ=;6!Y2=NT<<
M9Y/``!(Y[#/?%`'U3^P<[2?%CQ)(V-S>`-<8XX`_XJ/P5P!Z#I0!^L=`!0`4
M`%`'@OQO_P"98_[C7_N)H/0P'_+W_MW_`-N/!*9Z`4`%`!0`4`?,_P"T-_Q\
M^"/^YF_]%Z+7OY%_S%?]P_\`W(>+F_\`S#_]Q/\`VPW_`-GK_D4-;_[&Z_\`
M_3/H5<F<?[[+_!']3KRW_=*?K+_TIGO->6=X4`%`!0`4`%`!0`4`%`!0`4`%
M`!0!YA\9/^2<Z]_U\>'_`/U)='KLR_\`WW#?XU^3.?%_[M7_`,$OR/"_@%_R
M/%U_V)=W_P"G;0:]?._X5#_&_P`CR\H^*OZ1_4^PZ^</<"@`H`*`"@`H`*`/
MO6D?/A0`4`%`!0!_/K;_`.I3_@7_`*$U`$U`'UY^Q/\`\E<U_P#[)SJO_J3>
M%*`/U(H`*`"@#X7_`&V/B[=^$O#5A\.=$G:VU+QE:3W6MW5O>-;W=OX<CF-J
MMBL,2B0P:I<I=132&1$:#3KFU9)4O7,)^@?H?E#;_P#'Q!_UVB_]#6@#K[?_
M`%R^Q/X?)0!D:U=[Y/LJ](CE_EQ@X!`!/YG`_NX/6@#[(_8*_P"2J>(?^R?Z
MW_ZD?@J@#]9J`"@`H`*`/!?C?_S+'_<:_P#<30>A@/\`E[_V[_[<>"4ST`H`
M*`"@`H`^9_VAO^/GP1_W,W_HO1:]_(O^8K_N'_[D/%S?_F'_`.XG_MAO_L]?
M\BAK?_8W7_\`Z9]"KDSC_?9?X(_J=>6_[I3]9?\`I3/>:\L[PH`*`"@`H`*`
M"@`H`*`"@`H`*`"@#S#XR?\`).=>_P"OCP__`.I+H]=F7_[[AO\`&OR9SXO_
M`':O_@E^1X7\`O\`D>+K_L2[O_T[:#7KYW_"H?XW^1Y>4?%7](_J?8=?.'N!
M0`4`%`!0`4`%`'WK2/GPH`*`"@`H`_GUM_\`4I_P+_T)J`)J`/KS]B?_`)*Y
MK_\`V3G5?_4F\*4`?J10`4`%`'X4_%77/$7Q5^(7B+Q-K5]=K`-3O+'2;&_;
M-QHNAVU]<BPT6*S6*$6/V6W;:R&&)I9_/N)@9[B5Y#]`_0YI='T_3K.=HX0T
MHA<>:XW,&*;0$SG:N_!`R2..3M&#8-CGO-6V6261<HL<N`5SG=$T:LH)`R'Z
M'/!7VHV#8Y*1S([.V`68L<<`9[#/8=*`/NK]@NUN%^)WB2?R9/(B\!:K#+*$
M8QPS7'B'PD\$$S@8BFD2UN&5&(9EA<@84X`/U?H`*`"@`H`\%^-__,L?]QK_
M`-Q-!Z&`_P"7O_;O_MQX)3/0"@`H`*`"@#YG_:&_X^?!'_<S?^B]%KW\B_YB
MO^X?_N0\7-_^8?\`[B?^V&_^SU_R*&M_]C=?_P#IGT*N3./]]E_@C^IUY;_N
ME/UE_P"E,]YKRSO"@`H`*`"@`H`*`"@`H`*`"@`H`*`/,/C)_P`DYU[_`*^/
M#_\`ZDNCUV9?_ON&_P`:_)G/B_\`=J_^"7Y'A?P"_P"1XNO^Q+N__3MH->OG
M?\*A_C?Y'EY1\5?TC^I]AU\X>X%`!0`4`%`!0`4`?>M(^?"@`H`*`"@#^?6W
M_P!2G_`O_0FH`FH`^O/V)_\`DKFO_P#9.=5_]2;PI0!^I%`!0`4`>3^._@A\
M,_B))=WGB+PU;+K=U"8_^$DTIWTK7XYELC86MV]]:%1J$UK`(A%'J$=Y!BWA
M1X7CC"4?H'Z'Q%\3OV4?$O@C2->\3>'-?LO%'AS1;._UFZLM37^R/$=AI-E(
MT\BQ21))8ZU+9Z6CW,UQOTN24VLOV>U:22*`FP;'R#X<\&ZQ\3?%^B>"O"D$
M$=]K$Q@A-[.EI:QQVL,U_>W-S,6D9(+:R@NKEQ%%-(RVVV&.6=EBD`/O_P"&
MG[#'A;1&AU'XDZU+XINQ$A.@:(]WHVA02M#>0W$=SJT4D6J:M'NELYXI(3H^
MR6T821RQ2^4IL&Q]I^&?"?AGP7I@T;PGH6E^'M+$S7#66DV<-G%+<O'%"]U<
M>4H-Q=-#!!&TTI>0K!&I;:B@&WD&WD=#0`4`%`!0!X+\;_\`F6/^XU_[B:#T
M,!_R]_[=_P#;CP2F>@%`!0`4`%`'S/\`M#?\?/@C_N9O_1>BU[^1?\Q7_</_
M`-R'BYO_`,P__<3_`-L-_P#9Z_Y%#6_^QNO_`/TSZ%7)G'^^R_P1_4Z\M_W2
MGZR_]*9[S7EG>%`!0`4`%`!0`4`%`!0`4`%`!0`4`>8?&3_DG.O?]?'A_P#]
M271Z[,O_`-]PW^-?DSGQ?^[5_P#!+\CPOX!?\CQ=?]B7=_\`IVT&O7SO^%0_
MQO\`(\O*/BK^D?U/L.OG#W`H`*`"@`H`*`"@#[UI'SX4`%`!0`4`?SZV_P#J
M4_X%_P"A-0!-0!]>?L3_`/)7-?\`^R<ZK_ZDWA2@#]2*`"@`H`*`/._B[_R2
M?XG_`/9//&O_`*C6IT`?E;^RC_R7WP)]?%'_`*A7B&@#]EJ`"@`H`*`"@`H`
M\%^-_P#S+'_<:_\`<30>A@/^7O\`V[_[<>"4ST`H`*`"@`H`^9_VAO\`CY\$
M?]S-_P"B]%KW\B_YBO\`N'_[D/%S?_F'_P"XG_MAO_L]?\BAK?\`V-U__P"F
M?0JY,X_WV7^"/ZG7EO\`NE/UE_Z4SWFO+.\*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`\P^,G_).=>_Z^/#__`*DNCUV9?_ON&_QK\F<^+_W:O_@E^1X7\`O^1XNO
M^Q+N_P#T[:#7KYW_``J'^-_D>7E'Q5_2/ZGV'7SA[@4`%`!0`4`%`!0!]ZTC
MY\*`"@`H`*`/Y];?_4I_P+_T)J`)J`/KS]B?_DKFO_\`9.=5_P#4F\*4`?J1
M0`4`%`!0!YW\7?\`DD_Q/_[)YXU_]1K4Z`/RM_91_P"2^^!/KXH_]0KQ#0!^
MRU`!0`4`%`!0`4`>"_&__F6/^XU_[B:#T,!_R]_[=_\`;CP2F>@%`!0`4`%`
M'S/^T-_Q\^"/^YF_]%Z+7OY%_P`Q7_</_P!R'BYO_P`P_P#W$_\`;#?_`&>O
M^10UO_L;K_\`],^A5R9Q_OLO\$?U.O+?]TI^LO\`TIGO->6=X4`%`!0`4`%`
M!0`4`%`!0`4`%`!0!YA\9/\`DG.O?]?'A_\`]271Z[,O_P!]PW^-?DSGQ?\`
MNU?_``2_(\+^`7_(\77_`&)=W_Z=M!KU\[_A4/\`&_R/+RCXJ_I']3[#KYP]
MP*`"@`H`*`"@`H`^]:1\^%`!0`4`%`'\^MO_`*E/^!?^A-0!-0!]>?L3_P#)
M7-?_`.R<ZK_ZDWA2@#]2*`"@`H`*`/._B[_R2?XG_P#9//&O_J-:G0!^5O[*
M/_)??`GU\4?^H5XAH`_9:@`H`*`"@`H`*`/!?C?_`,RQ_P!QK_W$T'H8#_E[
M_P!N_P#MQX)3/0"@`H`*`"@#YG_:&_X^?!'_`',W_HO1:]_(O^8K_N'_`.Y#
MQ<W_`.8?_N)_[8;_`.SU_P`BAK?_`&-U_P#^F?0JY,X_WV7^"/ZG7EO^Z4_6
M7_I3/>:\L[PH`*`"@`H`*`"@`H`*`"@`H`*`"@#S#XR?\DYU[_KX\/\`_J2Z
M/79E_P#ON&_QK\F<^+_W:O\`X)?D>%_`+_D>+K_L2[O_`-.V@UZ^=_PJ'^-_
MD>7E'Q5_2/ZGV'7SA[@4`%`!0`4`%`!0!]ZTCY\*`"@`H`*`/Y]8.(PO]W'/
MKN4/T]MV/P_(`FH`^O/V)_\`DKFO_P#9.=5_]2;PI0!^I%`!0`4`%`'G?Q=_
MY)/\3_\`LGGC7_U&M3H`_*W]E'_DOO@3Z^*/_4*\0T`?LM0`4`%`!0`4`%`'
M@OQO_P"98_[C7_N)H/0P'_+W_MW_`-N/!*9Z`4`%`!0`4`?,_P"T-_Q\^"/^
MYF_]%Z+7OY%_S%?]P_\`W(>+F_\`S#_]Q/\`VPW_`-GK_D4-;_[&Z_\`_3/H
M5<F<?[[+_!']3KRW_=*?K+_TIGO->6=X4`%`!0`4`%`!0`4`%`!0`4`%`!0!
MYA\9/^2<Z]_U\>'_`/U)='KLR_\`WW#?XU^3.?%_[M7_`,$OR/"_@%_R/%U_
MV)=W_P"G;0:]?._X5#_&_P`CR\H^*OZ1_4^PZ^</<"@`H`*`"@`H`*`/O6D?
M/A0`4`%`!0!_/K!]T_\``/\`T3'0!-0![)^SMXEO?#GQM\#QV>I_V9'KUZGA
M_40S0+%J&GW\L>=-D^T*58S7T5B8U7#^;'$8R'`H`_:"@`H`*`"@#SOXN_\`
M))_B?_V3SQK_`.HUJ=`'Y6_LH_\`)??`GU\4?^H5XAH`_9:@`H`*`"@`H`*`
M/!?C?_S+'_<:_P#<30>A@/\`E[_V[_[<>"4ST`H`*`"@`H`^9_VAO^/GP1_W
M,W_HO1:]_(O^8K_N'_[D/%S?_F'_`.XG_MAO_L]?\BAK?_8W7_\`Z9]"KDSC
M_?9?X(_J=>6_[I3]9?\`I3/>:\L[PH`*`"@`H`*`"@`H`*`"@`H`*`"@#S#X
MR?\`).=>_P"OCP__`.I+H]=F7_[[AO\`&OR9SXO_`':O_@E^1X7\`O\`D>+K
M_L2[O_T[:#7KYW_"H?XW^1Y>4?%7](_J?8=?.'N!0`4`%`!0`4`%`'WK2/GP
MH`*`"@`H`_GU@^Z?^`?^B8Z`)J`.:UYF2:U92595D*D<$$,M`'ZC?LH?M)1>
M.K32?ACXNDU.?QQ8:??O9^(M0O(;U?%,%G-/=B*5RL=S%J]MI3`'S%NO/BTN
M>XEN1,_EN?H'Z'W'0`4`%`'G?Q=_Y)/\3_\`LGGC7_U&M3H`_*W]E'_DOO@3
MZ^*/_4*\0T`?LM0`4`%`!0`4`%`'YU?M]^(]>\/?\*G_`+#UK5-'^U_\)W]J
M_LV^FLOM'V?_`(0WR/.\F1/,\OSI=N<[?-;'WC7;@XT7[3VM_=Y;6=!?S7_C
M->7P_/H=V"IRG[3E5^7E_P"?_P#>_P"?'I]K_MWJ?G5_PL;Q[_T.GBC_`,'E
M[_\`)%=OL\'_`'O_``+!?YG=["?\GXX__,/^%C>/?^AT\4?^#R]_^2*/9X/^
M]_X%@O\`,/83_D_''_YA_P`+&\>_]#IXH_\`!Y>__)%'L\'_`'O_``+!?YA[
M"?\`)^./_P`P_P"%C>/?^AT\4?\`@\O?_DBCV>#_`+W_`(%@O\P]A/\`D_''
M_P"8?\+&\>_]#IXH_P#!Y>__`"11[/!_WO\`P+!?YA["?\GXX_\`S'0^(]?U
M^XA&N:UJFK_9/,^R_P!I7TU[]F\^,^=Y!FD;R?,\B'=MQN\I<YVBO1P%*A^]
M]DY*W+?WZ2_FM_N\O7X_^W?M'D9K"5/V%XJ-^?\`Y_O;D_Y_WM_VY_V]T(4\
M6^)M">>ST;Q!K&D6K3M</;:=J$]E"\[*D33O%#*@:8QPQ*7()*Q(,X48QQE/
M#*N^=RYDE]O#_+^-+G_3L=.74YSPT6HW2E)?\Q2V?:C:'W:]R3_A8WCW_H=/
M%'_@\O?_`)(KD]G@_P"]_P"!8+_,[O83_D_''_YA_P`+&\>_]#IXH_\`!Y>_
M_)%'L\'_`'O_``+!?YA["?\`)^./_P`P_P"%C>/?^AT\4?\`@\O?_DBCV>#_
M`+W_`(%@O\P]A/\`D_''_P"8?\+&\>_]#IXH_P#!Y>__`"11[/!_WO\`P+!?
MYA["?\GXX_\`S#_A8WCW_H=/%'_@\O?_`)(H]G@_[W_@6"_S#V$_Y/QQ_P#F
M`^(WCW_H=?$ZX]=<OOZ3FKA0P,KWJ^RY=N:6%U].12V\[>5R94JL+<M"4_\`
M"\9IZ\TX_A?;H+_PL7QY_P!#MXG_`/!Y??\`Q^K^K8#_`*"8??A__E9')6_Z
M!9_^!8K_`.6A_P`+%\>?]#MXG_\`!Y??_'Z/JV`_Z"8??A__`)6')6_Z!9_^
M!8K_`.6A_P`+%\>?]#MXG_\`!Y??_'Z/JV`_Z"8??A__`)6')6_Z!9_^!8K_
M`.6A_P`+%\>?]#MXG_\`!Y??_'Z/JV`_Z"8??A__`)6')6_Z!9_^!8K_`.6A
M_P`+%\>?]#MXG_\`!Y??_'Z/JV`_Z"8??A__`)6')6_Z!9_^!8K_`.6A_P`+
M%\>?]#MXG_\`!Y??_'Z/JV`_Z"8??A__`)6')6_Z!9_^!8K_`.6A_P`+%\>?
M]#MXG_\`!Y??_'Z/JV`_Z"8??A__`)6')6_Z!9_^!8K_`.6B?\)IXMU5HM/U
M/Q1KNHV,\]N)[*]U2ZNK:;RYXYH_,@EE97*2QQNI(^5HU88*@C:AA\%&M3Y,
M1&4T]$I44[^7)!2^YIG/BHU8X>K?#S@E%W;>(LO53J./WIH1];U?09;>ZT;5
M+[2+J2S6WDN=/N9+2=X',<CP-+"RMY)DBB8IG:3$AQE1CJQE##N,%5J^S2;M
MS33Z=/:\R^ZS.#+.=SJJ%)U+)74?:*VNC?LI0?WW0[_A8OCS_H=O$_\`X/+[
M_P"/UY_U;`?]!,/OP_\`\K/7Y*W_`$"S_P#`L5_\M#_A8OCS_H=O$_\`X/+[
M_P"/T?5L!_T$P^_#_P#RL.2M_P!`L_\`P+%?_+0_X6+X\_Z';Q/_`.#R^_\`
MC]'U;`?]!,/OP_\`\K#DK?\`0+/_`,"Q7_RT/^%B^//^AV\3_P#@\OO_`(_1
M]6P'_03#[\/_`/*PY*W_`$"S_P#`L5_\M#_A8OCS_H=O$_\`X/+[_P"/T?5L
M!_T$P^_#_P#RL.2M_P!`L_\`P+%?_+0_X6+X\_Z';Q/_`.#R^_\`C]'U;`?]
M!,/OP_\`\K#DK?\`0+/_`,"Q7_RT/^%B^//^AV\3_P#@\OO_`(_1]6P'_03#
M[\/_`/*PY*W_`$"S_P#`L5_\M/Z*:^?/("@`H`*`"@#^?6#[I]MGX?NHZ`)J
M`.8\0?ZRV_W)/_0EH`Q;:YN+*XANK2>6VN;:6.:WG@D:*:&:)@\<D4B$,CJZ
M@@@@@@4;>5@V\K'[)_LO_M`Z7\4?#MAX2U:6>V\=>&=&T^VO6U"]%T_B>&TA
M:T?6;2YN+A[J[OREM'/?+,N1)>"1))5,GD'Z!^A]94`%`'G?Q=_Y)/\`$_\`
M[)YXU_\`4:U.@#\K?V4?^2^^!/KXH_\`4*\0T`?LM0`4`%`!0`4`%`'Y\_MV
MZ7INH?\`"J_[0NWM?(_X3CR=ES%;[_,_X1#S,^:IW[?+3ITW<]:^JX96%_VW
MZS7="WL>6V(J8>_\6_\`#J4^:VF]^6^EN9WY<15JTN3V5.$KWOS4:=6UK6M[
M2$^7=WM:_6]E;\^?^$8\-?\`06G_`/!E:?\`QJOJN7+/^@Z7_AQQ'_S0<WUG
M%?\`/BE_X1X?_P"4A_PC'AK_`*"T_P#X,K3_`.-4<N6?]!TO_#CB/_F@/K.*
M_P"?%+_PCP__`,I#_A&/#7_06G_\&5I_\:HY<L_Z#I?^''$?_-`?6<5_SXI?
M^$>'_P#E(?\`",>&O^@M/_X,K3_XU1RY9_T'2_\`#CB/_F@/K.*_Y\4O_"/#
M_P#RD/\`A&/#7_06G_\`!E:?_&J.7+/^@Z7_`(<<1_\`-`?6<5_SXI?^$>'_
M`/E)2GTO3=-N+3^SKN2Z$OVCSM]S%<"/RXQY>/*5=F[>_7KMXZ5QXN6#I^S]
MCBO:7YK\V)G7M:UK>TJSY;ZWM:]M;V5A5*U7^)3C'EVY*-.EOO?V<(<UK*U[
MVUM:[NZST31KZ)KB]OY;:<RR+Y:WD$"[%;Y&$<B$\COGFM,-]0G23JXMTYW?
MNQQE6DK=/<A6A%>O+=A[;$4O=A2A**ZRP]&H_P#P*=.4OE>RZ%O_`(1CPU_T
M%I__``96G_QJNCERS_H.E_X<<1_\T!]9Q7_/BE_X1X?_`.4A_P`(QX:_Z"T_
M_@RM/_C5'+EG_0=+_P`..(_^:`^LXK_GQ2_\(\/_`/*0_P"$8\-?]!:?_P`&
M5I_\:HY<L_Z#I?\`AQQ'_P`T!]9Q7_/BE_X1X?\`^4A_PC'AK_H+3_\`@RM/
M_C5'+EG_`$'2_P##CB/_`)H#ZSBO^?%+_P`(\/\`_*0_X1CPU_T%I_\`P96G
M_P`:HY<L_P"@Z7_AQQ'_`,T!]9Q7_/BE_P"$>'_^4A_PC'AK_H+3_P#@RM/_
M`(U1RY9_T'2_\..(_P#F@/K.*_Y\4O\`PCP__P`I#_A&/#7_`$%I_P#P96G_
M`,:HY<L_Z#I?^''$?_-`?6<5_P`^*7_A'A__`)2'_",>&O\`H+3_`/@RM/\`
MXU1RY9_T'2_\..(_^:`^LXK_`)\4O_"/#_\`RD/^$8\-?]!:?_P96G_QJCER
MS_H.E_X<<1_\T!]9Q7_/BE_X1X?_`.4A_P`(QX:_Z"T__@RM/_C5'+EG_0=+
M_P`..(_^:`^LXK_GQ2_\(\/_`/*0_P"$8\-?]!:?_P`&5I_\:HY<L_Z#I?\`
MAQQ'_P`T!]9Q7_/BE_X1X?\`^4A_PC'AK_H+3_\`@RM/_C5'+EG_`$'2_P##
MCB/_`)H#ZSBO^?%+_P`(\/\`_*0_X1CPU_T%I_\`P96G_P`:HY<L_P"@Z7_A
MQQ'_`,T!]9Q7_/BE_P"$>'_^4D<GA_0;1?M%MJ4TL\+1O%&U_;2!F#KP8TC!
M88SP#VK*JLNA2FZ>-<IQ6D7CJTU?SA*O*,O1Q:#V^)E[DJ-.,7NXX6A!KTE&
ME&4?5-,J6NFZ?J#HFH7+VJ0VD)C9+B.WW.?E92TJD-@=AS7-A)82<I*MB?9*
M*5G'$SH:W[TZD'+T;:0<]6C_``Z<9-[J=&%7[E4A-+U5B_\`\(QX:_Z"T_\`
MX,K3_P"-5W<N6?\`0=+_`,..(_\`F@/K.*_Y\4O_``CP_P#\I#_A&/#7_06G
M_P#!E:?_`!JCERS_`*#I?^''$?\`S0'UG%?\^*7_`(1X?_Y2'_",>&O^@M/_
M`.#*T_\`C5'+EG_0=+_PXXC_`.:`^LXK_GQ2_P#"/#__`"D/^$8\-?\`06G_
M`/!E:?\`QJCERS_H.E_X<<1_\T!]9Q7_`#XI?^$>'_\`E(?\(QX:_P"@M/\`
M^#*T_P#C5'+EG_0=+_PXXC_YH#ZSBO\`GQ2_\(\/_P#*0_X1CPU_T%I__!E:
M?_&J.7+/^@Z7_AQQ'_S0'UG%?\^*7_A'A_\`Y2'_``C'AK_H+3_^#*T_^-4<
MN6?]!TO_``XXC_YH#ZSBO^?%+_PCP_\`\I/Z#*_*STPH`*`"@`H`^0?'_P"Q
MQX`\3WTNI^$K^X^']U<>;)=6=A9C5=">YEO'N9+F#2;B]MVT_,4TL"VMK<PV
MD21V_D6\/E2"X/T#]#X/^(WP4^(OPMN67Q'HK7>E!8VB\2Z$MUJ/AZ4O"LK1
MF]:UBDLYHV\V,Q7L%K(QMI7B26`+,P!X)KBM+):^6-WR/[`9*XW%L!?QQ0![
MY\+/V4?B=\1Y(+RXTY_"'AKSE6?7/$L%Q92S1QS6/VA=(T)U2_U-S:7<DL,K
MK9V<SV<\#7L,J4`?HI\'_P!EKP%\)=0L?$4=WJWB3Q;8Q,MOJ]].]A8:?+/9
MZAI]\^DZ)8RB.**ZLM1DBD34)]393#&\<B2;V<V^0;?(^F:`"@#SOXN_\DG^
M)_\`V3SQK_ZC6IT`?E;^RC_R7WP)]?%'_J%>(:`/V6H`*`"@`H`*`"@#X7_;
M2_YIK_W./_NJU]KP?_S,?^Y?_P!S'G8__EU_V]_[:?"]?:GG!0`4`%`!0!RG
MB/\`X^=*_P"W[_T7!7E9G_RX_P"W_P#VPWH?:^7ZEWPY_P`@\_\`7U<?^AUT
M8#_=U_BD15^/Y(WJ[3,*`"@`H`*`"@`H`*`"@`H`*`"@`H`H:G_QXS_1/_1J
M5SXK_=ZO^$JG\<?4YWPW_P`?#_\`8/M__0S7GY9\=7_"OS-JVR]?T.QKV#G"
M@`H`*`"@`H`*`/W0K\5/H@H`*`"@`H`*`"@#\2/V>O\`DM7PY]O$4'X?N+B@
M#]MZ`"@`H`*`/._B[_R2?XG_`/9//&O_`*C6IT`?E;^RC_R7WP)]?%'_`*A7
MB&@#]EJ`"@`H`*`"@`H`^3_VG_AKXX^(7_"#_P#"&:(FL?V/_P`)+_:6_5-+
MTS[-_:'_``C_`-CQ_:5W!YWF?8KK_5[MOE?-C<N??R/-J65?6O:4I5/;^SMR
MM*WL_:7Z/?G7W'+B:$JW)RM1Y;[^=O\`(^3_`/AFOXX_]"3#_P"%1X7_`/EK
M7O?ZVX7_`*!9_P#@2_R.7ZA/^=?<'_#-?QQ_Z$F'_P`*CPO_`/+6C_6W"_\`
M0+/_`,"7^0?4)_SK[CPOQW%JWPV\17'A3Q9I$UAK=I;VMS/:P7EA?)'%>PK<
M6Y^T6EQ)$Q:%E;"NV-V#@@@?#<3>-O#O"F/HY=F&5YC7K5L/#$1EAHX:<%"=
M2K22;JXBC)34J,FTHM6<;2;;2^RX>\.<XXEP57'8'%X.C1HUY4'&O.O"?/"G
M3J-I4Z%6/+RU8I-R3NGHDDWQW_";V'_/G=_^0?\`XY7SG_$R?!__`$)<X_\`
M!>"_^;3W?^(,\2_]##+/_!N*_P#F,[ZUL;R[M;:ZB6V6.Y@AN(U>>575)HUD
M0.%M2`P5@"`2,]":_5</QIA,30H8BG@JT85Z<*D5*4%)1G%22:3:32>MFU?9
ML_-J^5U</6K4)U(.="<Z<G&]KPDXNUTG:ZTND[=$9VJ>%M3OI;.1)+",6WVC
M<&GN#N\Y8U&,6G&-A_.L<7Q+0Q'L^7#5(\G-O*/6W;M85/!RIW]]:VZ/I<GT
MOPYJ6GVQMW>Q<^=+)N6>=1AVR!@VG45IAN*,/0I*F\+4DTV[J4>I,\%*4KJ:
M7R9TVA^#?$WB;6+#0-!L+;4=7U-[B.RLTU"&U,IM+*ZU&XS<7ZP01A+2SN'^
M>5<[`JY9@#T+B[#?]`E1?]O1_1$_4)K[:T\F>E_\,U_''_H28?\`PJ/"_P#\
MM:?^MN%_Z!9_^!+_`"%]0G_.ON#_`(9K^./_`$),/_A4>%__`):T?ZVX7_H%
MG_X$O\@^H3_G7W!_PS7\<?\`H28?_"H\+_\`RUH_UMPO_0+/_P`"7^0?4)_S
MK[@_X9K^./\`T),/_A4>%_\`Y:T?ZVX7_H%G_P"!+_(/J$_YU]Q(G[-'QO;.
M[P=:Q;<8W^)_#ASG/3R]1?ICOCKQ[)\6X9?\PE1_]O1_5(/J$_YTK>3)/^&9
M?C;_`-"G9?\`A3:!_P#)M'^MV&_Z`ZG_`(%$?U"?_/R/W,/^&9?C;_T*=E_X
M4V@?_)M'^MV&_P"@.I_X%$/J$_\`GY'[F'_#,OQM_P"A3LO_``IM`_\`DVC_
M`%NPW_0'4_\``HA]0G_S\C]S#_AF7XV_]"G9?^%-H'_R;1_K=AO^@.I_X%$/
MJ$_^?D?N8?\`#,OQM_Z%.R_\*;0/_DVC_6[#?]`=3_P*(?4)_P#/R/W,/^&9
M?C;_`-"G9?\`A3:!_P#)M'^MV&_Z`ZG_`(%$/J$_^?D?N8?\,R_&W_H4[+_P
MIM`_^3:/];L-_P!`=3_P*(?4)_\`/R/W,YCQC\!/BMX7\-:IKNN^';2RTG3H
M[=[NY37M'NFB66[M[:+$%M<O)(6GFB7Y5.-V3@`D95N*\/4I3IK"5(N2LGS1
M''`SC)/G7N^3/-?A;\./&'CO5KS3?"FG0:E>VFBP7\\,NH6>GA+,7$4`F$M[
M)&C'S9HEV!MWS9Q@$CFPG$E##2DWAIRYDE92CT9<\'*224TK>3/8]3_9V^,6
MCZ;J&K7_`(7LX;'2[&[U&]E7Q'HDIBM+&"2YN)!%%=L\A6&)SM12QQ@`DXKN
M_P!;L-_T!U/_``*)G]0G_P`_(_<SY@_X3>P_Y\[O_P`@_P#QROR3_B9/@_\`
MZ$N<?^"\%_\`-I^G?\09XE_Z&&6?^#<5_P#,9T'A749O&.OZ7X9T.PEEU;6+
MN&QL(9Y[:VBENKB1(88FGDDV1;I'4;G*J.I(%?1<,^-O#W%./JY=EV59C0K4
M,/+$2EB(X:$.2%2E2:3I8BK+FYJL6DXI64O>323\+B'PYSCAK!4L=CL9@ZM&
MK7C0C&A.O*:G*G4J)M5*%**BHTI)M2;NUI:[7T;_`,,R_&W_`*%.R_\`"FT#
M_P"3:^Y_UNPW_0'4_P#`HGQWU"?_`#\C]S#_`(9E^-O_`$*=E_X4V@?_`";1
M_K=AO^@.I_X%$/J$_P#GY'[F'_#,OQM_Z%.R_P#"FT#_`.3:/];L-_T!U/\`
MP*(?4)_\_(_<P_X9E^-O_0IV7_A3:!_\FT?ZW8;_`*`ZG_@40^H3_P"?D?N9
M^K%?!GIA0`4`%`!0`4`%`'XD?L]?\EJ^'/\`V,4'_HBXH`_;>@`H`*`"@#SO
MXN_\DG^)_P#V3SQK_P"HUJ=`'Y6_LH_\E]\"?7Q1_P"H5XAH`_9:@`H`*`"@
M`H`*`"@`H`*`/Q;_`&T?^2^>(/\`L#>&?_3-;5_-/C+_`,E/@/\`L5T/_4O&
MG]!^$_\`R3N-_P"QC6_]1L&?*5?DA^G'[G_"CX6_#*_^%OPVO[_X<^!+V^O?
M`/@Z\O;V\\(^'[F[N[NY\.Z=-<75U<3:>TD]Q+,[R/)(S,S.S,2237]Q95_R
M*\M_[!</_P"FH'\=YE_R,<?_`-A-?_T[([[_`(5#\)_^B8?#S_PBO#7_`,K*
M[SB#_A4/PG_Z)A\//_"*\-?_`"LH`T=)^'/P]T#4+?5="\!^#-%U2T\W[+J6
MD^%]$T[4+;SX9+:;[/>6=C'-#YEO--$^QQN25T.58@FWD&WD=G0`4`%`!0`4
M`%`!0`4`%`!0`4`?(/[27PA74K>^^)>B2WIO]/MK<^)=+2XO7CN],M$2V&K6
M$<,F+:YLK81M<QG;"]K:O,OESP.+X`^&Y+.&5&CE,\D;##))=W3H0#G#*TQ!
M&0.HH`A@TJPM"6M8#;,RA&:":>$E5Y528Y1E0>@Z4;>0;>1%J4?DV4[I+<A@
M$7YKNZ<8>1$8%7F*D%6(P0>M`'RW7\'']HGM/[.W_):_AQ_V->B_^G&VK];\
M&O\`DI\?_P!BNM_ZEX(_,?%?_DG<%_V,:/\`ZC8P_>BOZ6/Y\"@`H`*`"@`H
M`*`"@`H`*`"@#\2/V>O^2U?#G_L8H/\`T1<4`?MO0`4`%`!0!YW\7?\`DD_Q
M/_[)YXU_]1K4Z`/RM_91_P"2^^!/KXH_]0KQ#0!^RU`!0`4`%`!0`4`%`!0`
M4`?'7QR_9'L_C)XV7QI:^-/^$3GET>PT[4;/_A')==^W7=@]RD>H>?)XDLEM
M<V#V=MY$4`7_`$+S"Q>9Z_..,_#VGQ=C\+CUFG]G5,/A_J\E]6>(]I%5)U(?
M\Q-%1Y74GM%M\VLK))??<)<<SX7P6)P+R[Z_3KU_;Q?UA4.23IPIR_YAZKES
M*G#>22Y=%JV_&_\`AWE_U5[_`,L#_P##6OCO^()?]5-_YCO_`+^/J_\`B+__
M`%3W_E__`/>1]\?#[PQ>>"?!/ACPC?:U_P`)#/X:T>TT5=7_`+.BTG[5::<G
MV:P']GPW$ZP>381VT&3-*S^1YCNSNQ/[;E^&G@L!@L'5K?6:F$P]&C.MR*G[
M65*G&$JGLTY*'.XN7(I-1ORIM*Y^08[$0Q>-Q>*IT?J]/$UZM6-+F<_91J5)
M3C3YVDY\B:CS-)RM=I7L=C76<H4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`9FLZ
M-IGB#2K_`$36;.*_TO4[:2TO;.;<$FAD&#AXV5X958*Z2Q.DD;HDD;*Z*P`/
MS$^*7PWU+X9^(VTRX;[5I&H"ZOO#VHKYKF?3DO9H8[.^F:SMXCK=K`+5KI+9
M6B`O;>12HN!'&`>:T`9VK?\`(/N/^V7_`*.CH`^@/^'>7_57O_+`_P#PUK\'
M_P"()?\`53?^8[_[^/VG_B+_`/U3W_E__P#>1VOPZ_8B_P"$`\:^&_&'_"SO
M[6_X1[5;+4_[._X0O[!]K^QW$<_D?:_^$LN/L^_R]N_R9,9SM.,'ZW@WP[_U
M1S2OF7]L?7_;X6>&]G]4]AR\]6A5Y^?ZS6O;V/+R\JOS7YE:S^7XLX[_`-9\
MNHX#^ROJ/L,3#$>T^L^VOR4JU/DY?J]*U_:WYN9VY;<KO=?>E?I9^?!0`4`%
M`!0`4`%`!0`4`'3VQ^&*`"@#\2/V>O\`DM7PY_[&*#_T1<4`?MO0`4`%`!0!
MYW\7?^23_$__`+)YXU_]1K4Z`/RM_91_Y+[X$^OBC_U"O$-`'[+4`'3V_2@`
M_P`_E0'Z!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`'@_[2EE:W'P?\2WDT"37.BRZ3JFEN[2J+:_&IVNG>=B)UW@V6H7D)5MP
MVW#<;@I`!^:.GW\.H6T=S""NY5+1-C?&S*&"G'!X(((Z^Q!``&:M_P`@^X_[
M9?\`HZ.@#]J>GX?THV^0;?(YG6?&G@[PWJ6CZ-X@\6>&M"U?Q#,UOH&DZSKN
MEZ7J6N3H55X-'L;VZBFU*92R`I;)(PW#(YK2%*K.,I4Z<I1A\3C%M17FTK)>
MIG.M2I2A"I5A3G/2$9247)]HIM-_(Z;^G]*S_0T_0*`"@`H`*`"@`H`*`/D/
MXN?MS_LW_!;5]7\,^*O&=W?>+]"F^SZCX3\.:#J^JZK;W'E)-Y$MTUK!I=O-
MY<D1VSZC$<2`],X]'#93C<5&-2G24:<MIRDDK>EW+[HGE8K.LOP4Y4JM9NK#
M1PA&3DGVO917SD?&S_\`!6?P]K_C3PIX8\%?"758])UWQ7H.CWWB#Q=K]I:7
M=GI>HZO:65W<PZ!HUM=QO=K:3RR)NU78CHNY9%)KTUP[.%*I.KB%S0A*2C"+
MM=)M+F;5E?\`N_<>1_K33G6I4J.%DH2G&+E.2347))M1BGK9_P`^_<_80#'Z
M?H*^;_0^LV/Q)_9Z_P"2U?#G_L8H/_1%Q0!^V]`!0`4`%`'G?Q=_Y)/\3_\`
MLGGC7_U&M3H`_*W]E'_DOO@3Z^*/_4*\0T`?K%\0/B'X,^%?A;4/&OC_`%ZU
M\,^%]*-NM_J]Y'=2PV[W=Q':6L8ALK>>>:6:YEBB1(HG9F=0`2:UHT:N(J1I
M48.=25[15NBN][+1(QKUZ.%I2K5YJE2C:\G?2[LM%=ZO161^>?C_`/X*N?L^
M>&TEA\$:+XU^(UZH8P2V^G)X5T)RN0!+?Z^RZC#N.,;=&E&,YP1@^S1X?QD[
M>UE"@NU^>7W1]W_R9'@U^*,!2THPJ5VMK+DC]\O>7_@#/<_V-?VJ[S]JKP]X
M[\0W?A"R\%CPMXDLM(L]*M=8GUR5[*]TQ+R.XO-0FL+)99S.MRG[NUA7;&."
M<FN3,LO67SHP51U>>+;;CRZIVT5W;[V=N49F\RIUJCI*A[*:BHJ7-HU?5VCK
MOLD?9M>8>N%`!0`4`%`!0!YGXS^,_P`(_AS(8/'?Q-\">$;H+N6Q\0>*M%TO
M47'4>3IUU>)<S<<_NXFXYK>EA<36_A4*E1+K&$FOO2L<];%X7#:5L32HM=)3
MBG]S=W\D<!I_[77[,.I3BUM?CQ\+TE8[5^W>+M*TN$G@`"XU*>"+G(Q\_/:M
MGEN/BO\`=*NG:#?Y)G/'-<M;LL=15N\XK\79'NFB:_H7B6PBU7PYK6DZ_I<^
M1!J6B:C9ZKI\VT`GRKRQFEADP"/NN>HKDE"=-\LXN$ENI)I_<]3NA.%2*E3G
M&<>CBTU]ZNC7J2@H`*`(O/A4X,L:E>"#(@((X((SU%%K?(-OD)Y\`_Y;1?\`
M?Q.,?C1;\`NNY,*-OD&WR"@`H`*`"@`H`*`"@`H`*`,/Q)X;T;Q;HE_X=\0V
M9O\`1M22*.]LQ<W=H9D@N(KJ("YL9X9XBL\$39CE0_)@D@D$`^:/''[+'@Y=
M"EF^&6F?V!XBM`CI:W.LZS?6&M6\773YWUC4+O[#<JAD-O/&8T$CE)\QR>9`
M;!L?!.K`K87*LI5E:-61L!D=+B-71@"<,K`@CL0:`/UD^*_Q1\)?!KP%XB^(
M?C74(K#1/#UA/<^4TL4=WJM\(I&L-$TJ.5U%SJU]<(L$$((RS[G*QH[IMA\/
M4Q-:G0I1O.3MY)=9/LHK5LY\5B:6#H5,16ERPIJ]M+M](Q3WD]DC^3_X]?'/
MQ5\??BIK7Q3\1+'I=_?M96^C:7IUQ<M:^'=(TJ-8=*T^QGF?S#)&%:XEG41>
M;=7-S.L<7F[$_0L'A*>"P\,/#WE&]V[>])[MK\$NB25W8_+\=C:N-Q,\347*
MW91C%NT(QTBD_+=O2\FW97/Z'?\`@GW^T!>?';X$V2^)-0^W^//AY>)X0\4S
MSS"6_P!3M8[=)_#GB*[!)<O?:;OMI9I"6GO-&OY3][%?&9Q@U@\6_9KEHUES
MP5M$[VE%>CU26R:1]]D..>-P4?:2YJ^'?LYMO5JWN3?^):-O>49,^Z*\K;RL
M>T%`!0`4`%`!0`4`?RX?\%&M,73/VP?BJ8UVQZC%X)U-!@#YI_`7AF.<C'7=
M=03MGU;VK[W))7RW#_W>=?=4E;[M#\TX@CR9MBNG-[-_^4H7_%,^.?#4_P!D
M\1Z!<YV_9M;TJ?(XQY-]!)G/;&VO3FOW<U_=:_`\FD^6I3?\LHO[FC^U0<>V
M/PZ5^7['[#M\C\2?V>O^2U?#G_L8H/\`T1<4`?MO0`4`%`!0!YW\7?\`DD_Q
M/_[)YXU_]1K4Z`/RM_91_P"2^^!/KXH_]0KQ#0!]G_\`!0&PCU']D#XSP2`$
M0:5X<OTX!*R:9XU\-:@A&>AW6P&1V)KT\G?)F6%]9+[X27ZGDY[%/*<8NT8/
M_P`!J0?Z'\J]?H!^8G[L_P#!'IR?"?QQB[)XB\$N/J^F>(%/Z1"ODN)-*F$\
MHS_.)]MPE_"QJ[3I_E+_`"/V6KYD^N"@`H`*`.1\=^._"?PS\)ZUXW\<:U9^
M'O#'A^T:\U/4[QB$B0%8XH((HU:6[O9YWC@@MH$DFGEECBB1G=5.E&C4KU(4
MJ4'*I)V27]:)+5MZ):O0RK5J6&I3K5IJG3IJ[;_!)=6]DEJWHM3^?+]I[_@I
M1\1?BY%JO@WX60W?PR^']Q++;RZE;W;IXZ\1V"2@H+W4[1U7P[:3JBF2QTYV
MD*O)#->SPR/&WV.`R.AAN6KB&J]9;)K]W%^2?Q-?S2]5%,^#S+B+$8I2HX5/
M#4-KI_O)KS:^!/K&.O1R:;1^9KN\CO)([/([,[N[%G=V)9G=F)+,S$DDDDDY
M->\ERZ+2Q\X-H`]`^''Q4^(GPC\06_B?X<>+M:\):O;R12/)I=V\=K?I"VY;
M75M-?=::Q8DYW6M[!/"V>4-8UL/1Q$'3K4XSB^C6J]'O%^::9OA\5B,)-5,/
M5E1E'^5V3MTDMI+R::/Z?_V,_C?X[_:`^"FE_$#Q_P"%+3PUJDFJ:AI%K?:>
M\B:;XMM=*,-O+XDT[3YR\FFP/J'VRR>$S3*9]-N'B98W6./X+,\)2P6*E1HU
M'.*2=GO!N_NMKXFE9WTT:O<_2<HQM?'8.->O25*5W%-;34;)S2^RKW5KO5.V
MFA]85YYZAE:[K.G^&]$UCQ#JTPMM*T+2]0UG4[EL;;?3]+M)KZ]G.2!B.V@E
M;J/NU4(N<HTXJ\I-12\V[+\29SC2A.I)\L*<7)OLHJ[^Y(_C.\<^*KWQUXU\
M7^-M2&W4/%_B?7O$]ZFXL$NM>U2ZU2>-6/54DNF4>RBOTVC35"E3I1VI1C%>
MD4E^A^15ZKK5JM:6DJLY3?K)M_J<M_3^E:?H9+0_K6_8^^+,'QF_9X^&WC#E
M=4MM$A\+>(XG<22)XA\*JNBZC<,1G:E]]DAU&-"2RQ:E$K$L":_.LRPSPF-K
MTOL\W-'_``S]Y+_MV_*_-'ZGE.*6,R_#5=I1BH37]^'NM_.W,NR9],UPGHGY
MH_\`!5>XN+3]F?2I;:>:WD_X6KX67?!(\3[3H7BTE=\;`[25'&>P]*]SA])X
MZ2M>U*7_`*5`^=XG;CEL;.UJT-O\,S^<_P#MC5_^@IJ/_@=<_P#QVOM>6/\`
M*ON/S[GE_,_O8]-<UN(YCUC5(R.Z:A=H>/=9A1R1_E6GD-3FMIR5O-FS9^/_
M`!YII4Z?XV\76!4@J;/Q)K-J5(Z%3!>+@^XJ'1HO>E!^L8_Y%QKUX?#6J1MV
MG)?DSZE^$/[?O[2_PDFMH$\<7/C[P_#(IF\._$5KCQ-&\6X[H[;7+B==9T_:
MC,(UAU`0H=I:!U4*>#$9/@<0G^Z5&?25*T+>L4N5_-7\ST\)GN8X1I>V=>FO
ML5;S^Z3?/'RM*R[,_=']EO\`;8^&'[3<+:-IT5SX/^(MA8+>:GX(UF>"5KF%
M`!=WOAC5(MBZ]IT#%?,S!:W,0.Z6V6(K(_R>/RNO@/>=JE"3LIQOIV4U]EOI
MJUV=]#[7+,XPV8KDBG1Q$5=TY-;=7!_:2ZZ)KK%+4^S!_GVQ7F;>5CU]OD%`
M!0`4`?GM^VEHWP]\`:)#\1[_`%[2?"MYKNJBQU+3KVZ@MTUR2"RN=0N=5TJR
M&;BZU>**QB6>WM(Y3<^?&RQ_:W_TWHP^%KXJ?LZ%-SDK7[13:5Y/HM?S['-B
ML7A\%3]IB*BIQUY5UDTF[175V7WVUU/QB_:"^/\`\5/VU_BYI&CZ'I&JMI<V
MI'1?AE\---E:X^S_`&AW']H7ZJZV]QK]S"IEO;]]D5O!#L#I;6I<_<8/!X?*
ML-*4I+F2YJM5^71=5%;1CNWYL_/,?CL3F^*A"$'RWY:-)=/-]')_:ELEY(_6
MSX7_`/!-;X;>&O@)XK\"^,A::]\4?B!H-N=6\;&W'_%'ZW;1Q:AI.G>$F.^2
M'2--UJ*(W-P/+FU98G-PD4#PVEI\Y7SRO/&4ZM*\*%"7NT[_`!QV;GTYI1V6
MJATNTY/ZG#<.X>E@:M"K:>)KQ7-4M_#DM8JG_=C*UWHYV=TE:*_,W]EGQ[XH
M_8K_`&K9_!WQ0)\,Z/>7;>!?B5;W+O)I]O9782[T#Q3!)$K+-:6UW)I]]%>H
MC;M/OKL)@7)Q[N/HT\SR]5</[\DO:4NCNM)0\FU=-:6DEV/G,LKU<FS-TL3^
MZ@W[*LGLD]8S]$[-/^5NVY_31#+%/%%-!+'-#-&DL,L3K)%+%(H>.2*1"5>-
MD965E)!!!!P:^%M;3:W0_1DU96VZ$E`!0`4`%`!0`4`?S(_\%-U"_M;^+R/X
MO#/@=C]1X<LT'Z(*^ZR+_D74NEI3_P#2F?G'$>F:U?*%/_TA'P3I_%_9=L7=
MM[8Q,E>Q+X7Z,\..DH]+-']LG3VQ^'2ORW;R/V,_$C]GK_DM7PY_[&*#_P!$
M7%`'[;T`%`!0`4`>=_%W_DD_Q/\`^R>>-?\`U&M3H`_*W]E'_DOO@3Z^*/\`
MU"O$-`'W3^W'&)/V3?C@IXV^$`X]C%J^F2#]4%>AE6F883I[_P"C/+SE?\)>
M,Z6I_E)'\GM?H9^7G[K?\$>?^17^.G_8?\"_^F[Q+7R7$O\`$PG^&I^<#[7A
M+^%C?\5/\IG[,U\R?7A0`4`'3VQ^&,4;?(-OD?S0?\%`_P!K*^^.OQ!N_A]X
M7O8Q\*/AYK5U;:4UJ21XK\0VB/I^H>)KJ4.4GLHY#>6^FJHV_9W>X)+7I6+[
MG)LN6#H*M-6Q%:*;O]B.Z@O.UG+SLNB/SK/<TEC:[P])VPN'DU&WVYK1S?=;
MJ'E=]3\[P"2%4$DD!5`R23P``._M7M;?(\#]#]0_V??^"7OQ1^)FF6OB?XI:
MR?A)X?NTCGT_1IM,_M7QKJ%NZ*ZS7&EO=6T'AR%U<;?MLLMT"C>98HI1V\#&
M9]A\/)T\/'ZQ..CE>T%T^*S<OEI_>9]+@.&L3B(JKBI?5*;U4;7J-?X;I0^;
M;_NH^I-<_P""/_@&73F3PU\8O&&G:JJG9<:YH&BZSI[..@:SL)M+F13TR+IR
MO7#8P>"'$E9/W\-"45TC*47][YOR/3GPG0Y?W6+J1FNLHQDON7*U]Y\1ZE_P
M35_:$TCXN>&?AS-86.I>%_$5[(P^)^C&>X\+Z9HMF?.U&ZU=)XH[C2M7BL>8
MM/N$7[5.RPVD\ZK)+'ZD<\P3PTZR;C4IK^%+XW+HENFK[R7PK621XTN'<?#%
MTL/92I3?\:.L(Q6[ELXR2VB_B>D6]6?T>^"O"6B>`?"/AGP3X;MOLF@^$]#T
MSP_I%N=ID2PTJTBLX&F=5437+I"))92H,DCN[?,Q-?$U:DJU2=6;O.I)R?JW
M?Y)=%T1^@T:4,/2IT::Y848QA%>459?/35]7J=/4&A\3_P#!0GXB)\._V5?B
M*8YA%J/C:*Q^'FEH6V^<_B>9HM8B!!!)'A:UU^0`9R8@#P21ZF34?;9A0T]V
MC>H_^W/A_P#)W%'CY]B/J^5XC6TJUJ45_C^+_P`D4C^6BOOS\S"@#]U?^"0?
MQ!2X\,_%KX67$H672=;TGQYI43-EYK?6[)-`ULQJ3E8K>;0M#)`P-VI9ZDY^
M2XDHVJ8:NE\494W_`-NOFC]_-+[C[7A.NO98K"]82C5BO*2Y9?=RQ^\_9JOF
M3Z\_,S_@J]_R;'I/_95_"O\`Z8?%U>[P]_O\O^O,_P#TJ!\YQ1_R+8_]?X?^
MDS/YPZ^VV^1^?;>5C[1_9F_8B\?_`+4/A;Q!XK\(>+/!WAZS\.Z^/#UU;>(V
MUI;F>Y.G6FI":`:9I5TGD>5=HOSNK;E;Y<8)\O'9K1P%2%*I3G)RCS)QY;6N
MUU:['KY;DU?,:4ZM*K3IJG+D:GS7O9/3EB]-3W#Q)_P2<_:*TC3Y[W0_$GPP
M\53P1,ZZ19:WKFEZG=NHRL-FVL^';>PWMTS<W]LO3+<\<E/B'!-J,H5::?5Q
MBTO7EDW]T6=M3A;,(1;IU*-5Q^RI24GZ<T%'[Y(_.#Q9X2\3>`_$6J^$?&.A
MZCX<\2:'<FTU31M5MWMKRSF"JZ;D;AX9(7CEBFC+QRQ2QRQ.\<BLWN4ZE.K"
M-2E)3IR5XR6W]+9K=/1GS]6C4P]25*K!TZD':49*S7_`[-:-:K0G\$>,_$/P
M[\7^&_'/A.^?3?$?A36++6](NURR)=V,RRK%<1!@+BRF0/!/;L=DT,TL3@I(
MP*JTH5J4Z-1<T)IQ:\GV[-;I]'J.A6J8:K3K4I<M2E)2B_-?H]FNJNC^L3]F
M;]H+PW^TE\+-*^(.@PMIU_',^B^*]!E97ET'Q/96]M-?V2.KMY]A)'=6]U:3
MG#26UU"9%CF66*+\\QV#G@<1*A-\R^*$OYHO9^JM9KHT]U9GZAEN/IYAA8UZ
M:Y6GRS@]X325UZ:IQ?5-7L[H^@JXSO"@#YZ_:5_:/\$?LR?#NX\;>+%EU34[
MR633/!WA"QF$&I^+/$!@>:*R2X:*5-*TF"-?/O\`59HI([6``1Q75[<6=C?=
MN!P-7&UE2I^[&.LYO:$=KVTNWM&*W?514I+@S#,*.74'5J^])Z4Z:T<Y=KZ\
ML5O*37NK9.3C&7\Z/B#7?CS^WU\<0MO:OJ>LW<5ZN@Z'`;Y?"7@/PY;++<16
MTES%;S)I=F\J0PRZE=*GVF\N8C-(N]%B^TA#!Y/A-^6,;<TM.>I+:]KJ[72*
MV2T\_@ISQN=XS1<TVGRQU4*4%K:]GRKHY/>35V?N?^R9^P]\/?V;;&#7]0M[
M'Q?\6)&N//\`&MW#'<QZ'%)#<Z>UKX+BN+.*308+G3;B=;F4![N47]S;274M
MJ$2OD\QS6MC6X1;I896M36E]G>=F^:S6G163LF?9Y7DU#+XJ<DJN*UO4>O+N
MK4TTN6Z>KUD[M-N.A]R5Y1[)^3W_``5#_9L7QQX#M/CGX3TMY_%WP]A6T\7)
M:(#+JG@!FGE?4)HE4O<W.A7\J3;AC;8WVH22L4LX@GT.08[V%9X2I*U.MK"_
M2IT7I):?XE%):L^7XDR[VU!8VE&]7#JT[;NEKKYN#U_PN5]D>E_\$U/CNWQ8
M^!</@W7-06Z\8?"26W\,7"RR%KR[\(R0[_".HRAC\ZQ6T-WI.5R<:'&\AWS@
MOAGF$^K8MU(*U+$>\NRG]M??:7_;SML=/#N.^M8)49RO6PEH/NZ?_+M_))Q_
M[=UW/T6KQ3WPH`*`"@`H`*`/YD_^"G'_`"=MXL_[%CP1_P"H]:U]UD/_`"+J
M?^.?_I3/SCB3_D:U?\%/_P!(1\%:7&TNI:=$@R\E]:1H.F6>XC51^9%>Q+2+
MZ63_`"/#@O>BEW5OO/ZJ?VA/VU?@A^SFSZ3XGUFX\1>-#")8O`WA)+?4=;@5
MQF*369I;B&ST&!LHV+RX2X>-O,@MYU!K\^P65XK&VE3BJ=)?\O)W4?EUE\E:
M^C:/T['YQ@LO]RI-U*RVIPLY?]O.Z4?FT[:I,_"GPC^V+!X#\4Z1XHT7X?S:
MGJ'A_53?Z?)JGB9+2SN84B$<45YI=IH4LD4FYIF9H]28$,@`&PF3VX<-02_>
M8IM_W8))??)W]=/0^?GQ9._[K!1C%?S5&W^$4EZ:^I^C/PB_X*T?#[Q)J=KH
M_P`7/`NH?#I+AUA7Q1HFHR^+-!A=B/WNJ:>FF6NI:=;=1NM8]58'!954LR<V
M)X=K4XN6&JJMR_8DN27R=W%OUY3KPG%.'J24,50>'3^W%\\?FK*27IS'ZP:'
MKFC^)M'TSQ!X>U.RUC1-8L;;4M)U73KB.ZL-0L+N)9K:ZM;B%F2:&2)E8,I[
M^M?/2A*G)PG%QG%V<6K--:--'U$)PJ0C.G)2A))Q:=TT]4TSD_B3\5?AY\'_
M``Y/XK^)'BS2/"6B0;UCN-3N-MQ?W"(9#9:1IT(>[UC4#&K,MI903S%5+!-J
MDC2AAZV)FJ5"G*I/LEHO-O:*\VTC+$8K#X.FZN(JQHP6S;U?E%+63\HIOR/R
ML\??\%?/"MA>W-G\-/A'J_B*TB9HX-<\6^(;?PTLQ0E3-'H>FZ=JDKV[XRGF
MWUM)M(+QHV4'T%'ANHTG7Q*@^L81YO\`R9N.W^%GS%?BNE%N.&PDII;2G-0_
M\E2D[?\`;R?D>+:M_P`%9O%_B31=<\.:_P#!KPW)H_B#2-4T._\`['\6:GIF
MI1V6K6,]A<-9WE[H^HP0W2PW#E'DM)D#!2T;`%3N^&Z5O=Q4XM=XI_@FOS.:
M/%E9/WL'!I=%.2?WM2_(R?V6OVI/@;X=^)?AGQ/X_P!=\4>";C3#J*CS_"D>
MM>&GDU31=0T7R[G7-(UR34;,1OJ`E$G_``C\L9$)$CP@[EX:_#V+I)NC.-=1
MZ+W)?)2;C_Y,>EAN*,%5:C7ISPK?7XX+U<4I+UY+=['ZA_M9>-/"'CW]C;XT
M^(?!/B?0O%FA7/@Z18=6\.ZK9:O8&1=0TQG@:XL9I$BN4#J'A<K)&3M=5/%<
M>74JE#,\+3JTY4IJ?PR33V?1]//8[LTK4J^48RI1J1JP=-VE"2DMUU3>JZKH
M?RP5^@'YD?JU_P`$_?VD?AC^S1\+/C+XG^(FHW9GUKQ1X3LO#GAG1((;[Q)X
M@N=.TK69;[^S[.>YMXHK2V2^M3/=W<]O;Q^?$GF&::**3Y[.,#7QN(PU.A%)
M0A-RE+2,;N-KM)ZNVB2;=GI9-GU&0YAALMPN+JXB3O*=-0A%7G)I2O9-I)*Z
MNVTE=*]VD_3=>_X+":J=0D7PM\$-/32HW989=?\`&=Q+J%Q$#\LLL&G:#'#9
M2,O6-9KH*?\`EHU80X:BHKVF*?,MU&"2^]R;?X'1/BR7-^ZP245MS5'?[E&R
M]+OU/4OAC_P5N^&VNWEMIWQ3^'FO^`1/+%!_;V@:C%XRT6#>P#W>I6AL=-U*
MRM4&25L[?59>!A#GY>>OPY7IIO#UHUK?9DN27HG>46_5Q.K#<58:;4<3AY4+
MZ<T7[2*\VK1DEZ*3/U9\->)O#_C'0M+\3^%=9T_Q!X>UJUCO=)UC2KJ*]L+Z
MUDR%D@N(F*MM971E.&1XW1PKHRCY^=.=&<J=2+A.#LXM6::\CZ>E4IUH1J4I
MJ=.2O&47=->37](^>OVR_BY+\%?V=/B+XOL+C[-X@NM,7PMX7=3MECU_Q1(-
M)MKRW)X\_3[6>\U,`\$:600>A[,LPRQ6-H4FKPB^:2_NPU:?D[*/S.#-\5]2
MR_$58OEFX\D/\4_=37^%7E_VZ?R9=/P_3%?HFWR/RW]#[Y_X)S?`^Q^,7[05
MAJ6OV@N_"GPPL%\;ZG;2J6MK_6+:\@MO"VF3C!#(VJN;]HW!26+1)H7RLA!\
M?.L6\+@W&#M4KOV:?96O)_=IY.29[G#V"6+Q\935Z6%7M&NCDFE"/_@7O>:B
MUU/Z=AQ[5\)M\C](V^0?T_I1L'Z!C'M^E&WR#8.GX?TH#]`Z?A_2C;Y!M\C\
M#/\`@K?\3YM4^(/P]^$=E>,=.\)>'Y?%VLVL;8B;7_$EQ-9:='=)U-S9Z+IA
MEC/18_$#XSO./K^',.HT:V(:LZDN2+_NQ5W;M>3^^/D?#\58GFKT,+%^[1CS
MR7]Z>BNN\8JZ_P`7F?E3X)\,W?C7QEX2\&V&[[=XL\3:#X:L]@W,+K7=4M=+
M@*KW(ENDXKZ"K-4:52J]J<92?I%-O\CY>A2=:M2HQT=6<8+UDU%?F=1\:O`Z
M_#3XO?$SP#%&\5IX1\<^)M#TX2,S.^DV.KW46D3%G^9O.TP6DH+<D2`GFL\)
M5]MAJ%5[U*<9/U:5U\G<UQE#ZMB\302LJ-2<8_X5)\OWQL?4W_!-KXACP#^U
M/X3L;B80:=\0M)UKP#>LQPHFU"&+6-$7:>#)+XAT/2;93U'VML<$@\&=T/:Y
M?4:6M!QJ)>GNR^Z,F_D>GP[B/89G2BW:->,J3^?O1^^48KYG]/0Z?Y[5\'M\
MC](V^1^9O_!5[_DV/2?^RK^%?_3#XNKW>'O]_E_UYG_Z5`^<XH_Y%L?^O\/_
M`$F9_.'7VQ^?']`G_!(;_DC?Q0_[*:G_`*BNB5\=Q'_O5#_KU_[=(^[X4_W/
M$_\`7[_VR)^M?]/Z5\[M\CZG;Y'Y2_\`!4/]G?1?%GPNE^.FB:9'!XW^'TFF
M6_B&\MU83:YX(N[P:<T-W$AVS7&E:C?VEU%.1NCM3?*Q91&(?H,AQLZ6(^J2
ME^ZK7Y5_+-*^GE))IKO;8^8XER^%7#?781Y:U#E4FOM4V[6?G!M-/I'F\K?S
MU?I^F*^SV^1\%M\C]7_^"3?Q5F\.?%[Q5\*+R=AI7Q%\.R:OI<#,"$\3^$%E
MNP(4;&SS_#MSK3RLO+?V7;`@A`4^>XAP_/AJ>(2]ZA+E?^"=E^$E&WJSZCA;
M%.EBJN%;]RO#FBO[]/7\8.5_1']"%?&_H?>;?(\`_:+_`&BO`?[-_@&^\8>+
MKV&?5)(IH/"?A*"YB36O%6L*H$5I90,=\=A"[Q/>7Q0Q6L1R=TTD,,_9@L%5
MQM94J2:BOCG;W8+S?=[175]E=KAQ^84,OH.K5E>6T()^].71)=E]J6R7FTG_
M`#A:S:?$O]HS7M1_:`^//B6^\+?#:?5[;2]0^(.I:9?R:1"AFN#:^!?A?H,"
M,VNZI#!!?>5I]C^YM_)N+S5;J`//<R?:Q=#!0C@\'!3KQ3:IIKFZ7J59/X5M
M[SU>D8Q>B7Y]-8G'SECL;4=+#<RBZKB^7=VIT8KXFK.T8Z+64VM6?M-^RA\>
MOV%O#OAR/P9\'O$7A_X>7&ZT@OX/'JP^%?%'B>\AB\N#4-3U[6'2#Q!>R.\V
MR*&]<1-,\<%O!'(B'YC,,'FTY^UQ4)5DKV=/WX175*,=8I=VEMJV?897CLEI
MTU1PE2-!JR:J^Y.;2T;E+23?9-VV22T/T.M;NUO;>*ZLKB"[M9T62"YM9HY[
M>:-AE9(9HF9)$(Z,I(/:O&:<79IQ:Z/1_<>\FFDT[I[-;?@6*0QDD:2(T<B*
M\;JR.CJ&1T8%61E8$,I4D$$8P:-MM+!;IT/P1^(FG:G_`,$]?VS=.^(NA:7+
M#\#OBA)=B6PL5<64/A_4[FT?Q9X=AA4874/#^JM:ZK86XP&MC80A]LDZI]=1
ME'.<K=&<O]JP]K-[\R3Y)>DTG&3[W?1'P]>,L@S>.(IQM@L1>\5MR.W/#R=.
M5IQ7;E75G[RZ=?V6JZ?8ZIIEU!?:=J5G;7^GWMK(LMM>65Y"EQ:75O*A*RP2
MP21R(ZDAE<$<&ODG%P;C)<LHNS3W36C7R/MXRC*,91:E&2336S3U37R+E(84
M`%`!0`4`?S)_\%./^3MO%G_8L>"/_4>M:^ZR'_D74_\`'/\`]*9^<<2?\C6K
M_@I_^D(^`;>>:TG@N;=S%/;31SP2+@F.:%UDC<!@1E753R".*]AI--='I8\)
M-Q::T<=5\MB?4=0OM6U"^U75+RYU#4]3O+K4-1O[R:2XO+V^O9WN;R\NKB5B
M\US-<2R2/(Y+,SLQ))-$8Q@HQBE&,4DDM$DM$DEVM\ARE*4G*3<I2;;;U;;U
M;;ZMO=E/I[?ITI[>5A?H'^?RHV\K!M\C^@;_`().?%B^\1?";QW\--9O#)%\
M+=:L=3T26X<*+/PWXQ75;R2Q1V('V:UUO1]9NB3]S^U]N=@0+\=Q#AU3Q%&O
M!<OMXM2_Q0LD_5QE%?\`;I]WPMBG/"UL--Z862<;](5+NWHI1D_^WC\I?VP?
MVD=:_:1^+.J:\UU,O@7PY<W^B_#G1CNCAL]!2X5&U:6$@8U;6&MH;RY=LLH^
MSVVXQV<6/H,MP,<#AXPM^]DE*I+O*VWI&]E\WU9\QFV8SQ^*E.]J--N-*/:-
M_B:_FE9-]M%M%'RH`20J@DD@`#)))X``'>O1V\K'EGOA_96_:371TUW_`(49
M\43ICVWVQ9D\&ZV\WV7R_-$[6*6ANDC\KY\M"/EYZ5Q_VA@>;D^MTE).UN>.
M_K>WXG=_9>8J"G]2K<MKI^SEMOM:_P"!X++%+;RR031R0302/%+#*C1RPRQL
M4DCDC<!HY%=2I4@$$$$9%=:MIVZ'#9IVM9KI_78_7/X#?!_4/!?_``3M_:2^
M)NL"\M[OXJZ)"VC6,LDR0+X6\+ZE'96&IBT9@JW%]JEYK!$A0EK:ULWC?9,<
M_.8O$QJ9U@</"UL/+5K^::NU?^ZE'YW['U>!PDJ&09CB)WB\3'W5_<@[)V[R
M;E\DNY^1-?2'R@=/P_2@-O*P=/;]*/T#]`_I_2C;RL&Q^G'_``3H_:UUKX5^
M/="^"GBF\2Z^&/C_`%]+'36NM[3^$?%VL,EKIUU83>8%CT?4M1-K;7EO(I2.
M2X2\C:(I<K>>#G670KT9XJFN6O0C=V^W".K3\XK6+[*VNEOI.'\TGA:]/!U7
M?#5Y6C?_`)=U):1:?\LG926R;YE;6_U?_P`%?O&#67@'X/\`@.*7`\0>+->\
M5742DAMGA32(-*M3(!_RS9_%]P0#PS0$CF/CS^&Z5ZV)J[<D(P7_`&^[O_TA
M'I\5U>6AA*%[<\Y3:_Z]QY5_Z<?W'X,5]<?$'[Q_\$?O#45MX&^,OB_RQY^K
M>+/#?AL2$<K%X<T>[U0HI_A#/XI4MCKM3/W1CY'B2?[W"TME"$I6_P`32_\`
M;3[?A.DHT,75ZRG"'_@$6_\`V\_8SI^']*^:/K0H`*`"@`Z>V/PQBC;Y!M\C
M^1O]K;XB_P#"U/VC_BYXPBE\ZPG\6WFBZ-(#\CZ'X52+PQH\\:]$6>PTB"X*
MC^*X<G)))_1<MH?5L%AJ6TE!2DO[T_>?W-V^1^5YKB/K.88JK>\>=QC_`(:?
MN1^]13^9Z!_P3^\%_P#":_M8_"FWDCW67AN_U+QI>MC/D_\`"+:3>:EIDF/?
M7H])3V\W/;!QSBK['+L1;1S2@O\`MYI/_P`EN;Y#1]KFF%5M*3=1_P#;D6X_
M^3<J/2/^"GGPX_X0C]IO4/$=NVZP^)WAO1?%R*!A+74K.-_#&K6@.,LS2Z%!
M?L>1G5L`_+@8Y#7]K@(T]GAY2A\G[Z?_`)-;Y'1Q)A_89C*HOAQ,(S]&O<DO
M_)4_^WCX3\$>*K_P)XS\(^-=+_Y"7@_Q-H7B>P&=H-YH&IVNJ6ZL<'Y6EM44
M\'@G@]*]:K356E4I2^&I&47Z--/\SQ*%65"M2K0^*C.,UZQDFOR/[(_!GBS1
MO'GA'PQXU\.S/<:%XMT'2O$>D32)Y4SZ=K%E#?VGGQ$DPW"PSHLD9.4=64\J
M:_-*M.5&I.E-<LZ4G%KSB[/\C]<HU85Z5*M2=Z=6,9Q?E))JZZ/75=#\\?\`
M@J]_R;'I/_95_"O_`*8?%U>SP]_O\O\`KS/_`-*@>!Q1_P`BV/\`U_A_Z3,_
MG#K[8_/C^@3_`()#?\D;^*'_`&4U/_45T2OCN(_]ZH?]>O\`VZ1]WPI_N>)_
MZ_?^V1/UKKYT^I/*OCKX:A\8_!;XL>%IT#+KOPY\9:='D9,=S/X?OULYT'_/
M2&[\B5?]J):Z,)-TL5AYK3DJ0?R4E?\`#0Y<;357!XJD_MTJB^?([?<]3^.7
MI^']*_2]OD?DNWR/I+]CWQ/)X0_:A^!FL1NT?F_$30?#\KJ<;;7Q=.?"=X6_
MV/LFMS;O]G-<.94U4P&+C_+3E)>L/?7_`*2>AE%7V.98*2T_>QA\I_NW^$C^
MH_XN?%WP)\$/!&J>._B#K5MI&D:=%(+6V,L1U37=2$3R6NAZ!8O(KZEJ]R4(
M2&/A562:9HH(998_@<-AJV*JQHT8N4GN^D5UE)]$O^`KNR/TO%8NA@J,J]>:
MC".R^U)VTC%=9/LMMW9)L_+;X;_LH?$[]KGXI?\`#1G[545YH7@:[F>;P7\)
M+F6[M-7?PS!-)+H.D7D$7DOX<\.JD@EF!\O4-1D:>>18!=K<2^_7S"AEV'^H
MY?[U6/QUM&N?:4E_-+HOLQ5DKVL?-8?*\3FF)_M#,TX4'_#H.ZER+6$6E;DA
MU?VI.[:5[EO_`(*Q:CX6\+?!SX.?"_1M,TS2B_C";6-#TO3+>&RM='T#PGX=
MO-'>VM+&U1(K2S>;Q+9)&@1%/V1@G^K?"X>C4GB<37E)RM!1DWJW*<E)7;U;
M7*_O\Q\42I4L'@\+"*C^\YHQ2LHQIP<;)+1+WU;T/SZ_9B_89\>_M/\`@WQ%
MXS\.>*O#WA;3]"U\>'+=?$%IJDB:I?1Z?;:A>&&?3X9?)CMXKZQ5LQN2;CH-
MO/LX[-J.`JPI3IRFY1YO=MHKM+1VO>S[;'A9;DM?,:-2K3JQI1A+D7,GJ[*3
MLTG:UUTZGU9X3_X)T_MJ_"JX:_\`AE\</!OAV97$AA\.^.O'^B)=LA4A;VQ'
MA!;.[C/EH#'<>:C!0&!`KSJF=97B%RU\).:_O4Z<K>CYVU\K'ITN'\XPKYL-
MC:=-KI&I5C]ZY+/;J?6GP\?_`(*:^`KNW7QKI?PH^,VA0LJW5G-XAT?PQXAE
MMD55":=KNGZ1IUM#<?)GSM0T^^+%VW`D@IY]99%57[J57"SZ/E<XW\XMM_*,
MD>KA_P#6/#M>VC0Q<%NN90E;RDHQ2?G*+/MKP)XZ\=^()HK/QI\%_%OP[NF5
MR]]<^)OAUXH\.JR0O*(XK[P[XLEU0LQ38&FT2W3<Z98;CM\JK1HTU>EBH5TN
MBC4A+[I04?NFSV*%:O-I5<'/#M=7.E./WPFY>6L$<Y^T;\"/"W[1?PLUWX>^
M(4CBNW274?"FMC)F\-^++.VN8M)U52BLSVRR3/!=VXP9K6YN(@4=DDCO!8NI
M@L1"M3V6DX_S0;5UZ]4^C2>Q&88&EC\-/#U%9[PE_)-)J+].DEUBVM'9KY?_
M`."=OQ)UU_!'BK]G;XB_:+'XF_`#6[GP]<:9?N&N9/"$ES(ND2VTAP;RTL;Q
M+JR26/?$MFVD,CF.YCKOSFA!5:>,H:T,7%236W.E[WHY*SMOS<W9GF9!B)^Q
MJY?B+QQ.`DX<KW]G?W;=U%IK33EY.C1^C5>*?0!0`4`%`!0!_,G_`,%./^3M
MO%G_`&+'@C_U'K6ONLA_Y%U/_'/_`-*9^<<2?\C6K_@I_P#I"/@"&)II8H4P
M'ED2)-W"AG8(N2`>,D=C7L[+T/"2U2/Z4_V;?^"<7P@^#MG::U\0[+3/BU\0
M&6.6:[UW3DG\(:)+@.;?0O#=[YD-X\4F`-1U))IF,2RP0V6YHZ^&QV=XG$MP
MHMX:BME%^^_\4EM_AC9=&Y;GZ)EW#^$P45.NEBJZZR7[N/E&#NG;^:5WU2CL
M?1/Q\_9U^'7Q9^$?B_P3+X0\,V5])X?U)_"FJ6FA:=:W?ASQ#:VDL^BZAIT]
MK;QRVJ)?1P+-%"\8FMWF@?,<S`\6#QM?"XFE55232DN=.3]Z-[23O=;;7V=F
MM4>AC<OP^*PM6A[*$9.+]FU%)PFE>+35K:[I6NKK8_D?Z?A_2OT;;RL?E>WR
M/T1_8:\3ZCX4^'?[9^IZ69%N[7]GW4[NU:(E6M[U!JEC:7P(Z&U;4I)^W$9Y
M'6O%S6G&I6RR,MGB(I^FC:^=K'OY)4E2P^;RCHXX5M>OO)/_`+=O<_.X?RKV
MMCP-OD?=G_!.#1_!6M?M5^#;;QI!8W?V72?$6I>%+/4HXY;2X\7Z?IYN=-/D
MS`QRW5M8IJE[;[@2EQ9021_O8TKR,[E5AE]7V3<;N*FUHU!NS^3=D_)M;-GM
M\/0HSS.BJJ3Y8R<$]O:15XZ/2Z5VO-)K4_J"P![?I7P?Z'Z3^A\^?&;]EOX'
M_'>PN;;Q_P"!=+GU:96,'B[1H(-%\86,I7:LT.OV<(FNE4X(MKX7=JQ`,D#X
M&.S"X_%8-KV-5J,?L2UA_P"`MV7JK/LS@Q>6X+&Q:KT(N3VG%<M1?]O)7=NT
MKKR."_:_T/2_#'[&?Q8\-Z'9Q:?HOA_X<V6BZ180#;#9Z;I=QI-E8VL0_N16
MT$2#V6MLME*>9X:<W>4JEV_-W;?WF&;0C2RC%4X+EA3HJ,5V4>5)?)(_E1K]
M!/S$_3'_`()L_LQ_#_X\>+O''BKXD6YUS0OAFGAH6GA"0,FFZYJOB7^W6M[G
M698Y%>?3K&/093]A7:MQ+=1&9S##)!=>%GF.K8.E2IT'R3K\UY]8QCRW4?.7
M-OT2TU::^CX=RVAC:M:KB%SPPW):GTE*?-;F\H\NW6ZOHFG^^&I_!7X0:QX;
M'@_4OA?X`N_#"P?9HM"?PEH2Z;:Q!#&ALK:*Q5;&6,8,<MOY4D;`-&RLH(^0
MCBL3"?M(UZBJ?S<\K_-WU\[W1]Q+!X25/V4L-2=-*RCR1Y5TT5M+=+6MTL?R
M[?M>?!&U_9^^//C'X?:0T[^&5:R\0>$FN9&EN$\.Z[;B\M+.:9\O/)87/VS3
MC,Y+2_V=YK?-(0/O<MQ3QF$I5I64U>,[:>]%V;2Z7TE;I>W0_-<UP2P&.K8>
M'\-6E"^_+)72_P"W7>-^MK]3YNM;FXLKFWO+.>6UN[2>&ZM;B!VCFM[BWD66
M">&12#'+'*BLK`@@J".17<TFFFKIZ->1YZ;BTT^5Q=TUHTUMZ'Z!?\%!_BK=
M?%C7/V=O$4D@\K5_V<_!WBVY@3`BM_$/B;6?$2>(XHT4!0([O1H8,@#/V88`
M`%>/DV'6&AC8)6Y,3."?]V$8<OX._P`SW<^Q+Q4\OJ=)82G-KM*<I\WXQ2^1
M^>U>R>"?T3?\$D;80_LY>,KC(+77QE\0=.JI!X,\`QJK?[6[S#]&%?%\1/\`
MVVDNU&/_`*74_P`C[_A56R^KYXB7X4Z1^I->`?2A0`4`%`'CO[07Q$'PG^"?
MQ/\`B&L@BNO#/@[6+O26.`#K]Q;G3_#L3$]%DUR[T^,G!P'S@]#TX.C]8Q6'
MH=)SBG_A3O+_`,E3.3'5_JF#Q.(V=*G)Q_Q6M!?.32/X\V9F9G=F9V8LSL2S
M,S'+,S'DL22237Z5:WE8_)C]B/\`@D/\/9KWQO\`%+XHW%JWV/0/#>G^"M,N
M77,3ZAXBU"+6-3%N3G_2+:RT"Q5R,%4U=1TD-?,\1UN6EA\.G9RDYM>44XKY
M-R?_`("?6\*8>];$XEK2G!4XOSF^9V]%%?>>H_\`!7WP1]I\(?!_XC0P[3HO
MB+7O!=_,H&YT\1Z=#K>E+(>H2)O#&K;>@S=L#RPK#ANKRU<30_FC&:7^!\K^
M_G7W'3Q91O1PF(2MR3E3?_;Z4H_=R2^\_"7I^']*^M_"Q\3M\C^FG_@F9\0V
M\;_LN:!H]Q,9=0^&^OZ[X)N2YS*UFDT7B'1FP?\`EA%I>O6]E&1QC32.JFOA
M<]H^QQ\Y+15XQFO7X7^,6_F?HW#E?VV64X-WEAY2IOT7O1^Z,DEZ')?\%7O^
M38])_P"RK^%?_3#XNK3A[_?Y?]>9_P#I4#+BC_D6Q_Z_P_\`29G\X=?;'Y\?
MT"?\$AO^2-_%#_LIJ?\`J*Z)7QW$?^]4/^O7_MTC[OA3_<\3_P!?O_;(GZUU
M\Z?4E6]MH[VSNK*50T5W;3VLJ'HT<\3Q.I]BK$4T^5IK3E=U\A-)IQZ-6/XF
MR"I((P5."/0C@BOU+;Y'XYM\CO\`X37;Z?\`%/X:7T3%)+'X@>#;N-QP4>V\
M1Z;,C#W#(#^%8XA7P]>/>G-?^2M&^$?+B<,UIRU:;7RFC^J;XT?`JZ^*_BOX
M:^*[+Q'H6A7GPYA\6"P_MWP/#XV>WU'Q+<>$;BT\2>'X+_7[+3M+\3Z2/"\J
M6EWJ.G:Y;J-7G+6A*C=^?X7%K#4Z]-PE)5N2_+/V>D%-.,K1<G&7-[RC*#T6
MI^FXS`O%5<-5C4C!X?GMS4U4LYN#4XIR48SAR>ZY1FO>?NGO>FVDNGZ=86-Q
MJ%YJL]E96MI-JNHBR74=2EMH$ADU"_&G6=I:"]N'0S2BUM;:'?(WE0Q)M1>-
MN[;244W=)7LO)7;=ELKMOS.^*<8QBY.3BDG)VN[*UW9)7>[LDNR6Q_-1_P`%
M.?&__"6?M3Z[H\,[36?P_P##/AGPG"`X:%+F2R/B;4?*`^ZZW?B!X),\[[0C
MH!7W&0TO98"$K6=64I_<^1?A&Y^=\25O:YG.%[K#PA!=KVYW]SE9^A^XG[%_
M@%/AQ^S#\'=!-M';WMYX2L_%6J@1".=]2\8-)XFF%X?+1GNH(M4@M"9`65;)
M(\E8UKY7,ZWML?B9WTC-P7I#W5;R=K_.Y]GD]#ZMEN$IVY6X*<NFM3W]?-<R
M7RL?4/\`G\JX-O*QZ6WD%`;>5CY#_;Q\3^(?!W[)_P`7->\+:M?:%K4%CX:L
M8-4TV>2TO[6VUKQKX;T741:W43+);2S:;?W<'FQLKJ)V*,K`,OI913A4S##0
MJ14HWDVFKJ\82:NGO9I/Y'E9W4J4<KQ<Z4G3G%02DG9I2J0B[-;:-H_,[_@D
M7K_BF?XG_%/0Y-8U"?PL_@:/6[W2Y[J>:S/B4>(=(M+'4Q#([(EZ=.EU6)Y0
M`\BE`Y(C7;[G$<*:P^'ERI5%4Y4[:\O*VUZ72:['SG"DZOUG$PYVZ7L^9QN[
M<_/%)V[VYE_PQ]B?M>_#KQ5\+_BGX'_;2^&%A/=R^`(X-.^-_A_29?LM[XE^
M'4$B176JM$KHNI/::2\]M/YHE,4=II=UL\G2Y&B\W+:U.OAZN5UWRJMK0D]H
M5.BO]F[U5K7]Y;R/6S7#U<+B:.<8:+;H6CB(1T<Z2T<NE^6-T^R49;19^B/A
M[7](\4Z#HOB;0+Z'4]#\0:78:UH^H6Y+07NF:G:Q7EC=1$X.R2VFC<`@$;L$
M`@BO%G"5*<J<URS@W%KLT[-?)H]^G.%2$*E-\T)I2BULTU=/[C8J2PH`*`"@
M#^9/_@IQ_P`G;>+/^Q8\$?\`J/6M?=9#_P`BZG_CG_Z4S\XXD_Y&M7_!3_\`
M2$?`]A_Q_67_`%]VW_HY*]B7POT9X<?BCZH_MDK\M/V,KW?%I<^UO-^D;4UH
MUY!T/XF*_4C\;/U(_P""9'A&#Q_>_M*^!;ETB@\9?!6\\+2RR*62!=>N+C2_
M/(7G,1NA(".04!'(%>!GM1T(X&JMZ-=22_PI/]#Z7ANDJTLQH/15<.X-]N9N
M/ZGYD:OI.H:!JVJ:%JUM)9:KHNHWNDZE9S*4EM-0TZYEL[RVE4@%9(KB&1&!
M'!0BO=C*,XQE%WC))Q?DU=?@?.3A*G.4)+EE!N+79IV:^31'INI:CHVH66JZ
M/?WNE:IIMS#>Z=J6FW4]C?V%Y;.LMO=V=Y:R)+:W,4BJZ21NK*R@@@BFXQDG
M&24HM6::3379IZ-"C*5.2E"3C*+O%IV::V::U37='Z`_#;_@IQ^TUX$2SLM?
MU/P]\2]*M0L1B\8Z0(]7-NN.$U[09;"XFNACBXOEOV^8[P_&/&KY#@:MW",J
M$O[CT_\``9727DN4][#<29CA[*I*.(C'I4C[W_@4>5M^<N8_1'X._P#!5?X1
M^.-5TWP_\2/"VK_"R_U&:VLXM;?4;?Q'X/ANIW6%6U+4X[:QO-(M6E9/WTEA
M-!"I9KBXCCC,A\7$\/XFC%SH5%74=>6SC.R[*[3?E=-]$]CW\)Q/A*THT\12
MEA7*R4KJ=.^VLK1<5YN+2ZM)7/J#]M:X@N_V2/C5=6LT-S;7'@<3V]Q;R)-!
M/!-J&FR0S0RQDI+$\;*RNI(8,"#@UP96G',<*FK-5-O1-'I9PT\JQC3NG3T:
MVM=6L?R@5^AGY>?N%_P1S_X\OVA/^OKX6_\`HGX@U\KQ+O@_2K_[C/L^$OAQ
M_K1_]RG[6U\L?8G\[_\`P5OLXH/VA?`]W&@22[^#VBK.0`/,>V\8^-T1VP.7
M$3QID_PQJ.U?9\./_8JJ_EK2M_X!3/@>*DECZ+M:]"/X5*GZ'Y85]!M\CYG;
MRL>X_%J:\O?!'[..HW(=D_X4WJ>CQSL<JQT+XU_%^UC@4]O)TZ3301_MBN3#
M)1JXV*TM63MZT*+?XW.W%-NCE\NV'<?_``'$5TON5CPZNLXC^AW_`()&W*O^
MSUX[L]V7M_C)K4Y7KMCNO!7@-$^@+VDO'J#7Q?$2MC*+_P"G,5]TZG^9]]PJ
M_P#8*R_EKR_&G2_R/U2KP#Z8*`"@`Z>V/PQB@#\A_P#@K?\`$^]T+X=?#SX5
M:;>26X\>:WJ&O^(HH'V_:-%\(+8_V?87BY^:UGUS5;:[5<<RZ`AS\F#]'PY0
M4JU;$-?P8J,?*4[W:\U%6])'RG%.)=/#X?"Q?+[>3E)+^6G:R?DY23]8+L?@
M17V!\,?TB?\`!/;7OA'\*_V8O"%EK'Q*^'6C^)/%6HZYXR\0Z??^,_#5C?VM
MWJ5\=/TV&\MKK4HYH9U\.Z5HP:.5%96W#&!D_$9Q#$XC'U'"A4E3IJ,(M0DU
M9*[LTK?$Y'Z%D,\+A<MHJ>(I0J5'*I-.I!--NT;INZ]R,36_;S\1_"+XH_LO
M_$31])^)OPYU3Q!H4>E^+_#]E8^-?#-[>SW_`(>U&"XO(+.SM]3>6YNY]"DU
MBVCCB4N6N5`!Z&<HAB</CZ$I4*D82O"3<)))232NVM$I<K^1>=U,+B<MKPAB
M:4IT^6I!*I!N\&F[).[;CS+3N?S2]/;'X8Q7W.WR/SH_8C_@D-\07L?'/Q4^
M%]Q*?L_B#PUIOC338W;"17WAG4$T?44A7/,]S:>([-V')*:0#P$.?FN(Z-Z6
M'KI6=.3@_22NON<7]Y];PI7Y:V)PM])P52*\X/E=O-J:^43ZT_X*O?\`)L>D
M_P#95_"O_IA\75YW#W^_R_Z\S_\`2H'J<4:9;'I:O#_TF9_.'7VQ^?']`G_!
M(;_DC?Q0_P"RFI_ZBNB5\=Q'_O5#_KU_[=(^[X4_W/$_]?O_`&R)^M=?.GU)
M%/*MO!+,_"01/*W;"QJ7;GMPIII:I(-EZ'\2[L7=G.`69F..`"Q).!V&37ZD
MM/D?C9Z%\(;%]2^+'POTV,9>_P#B)X*L4'7+W7B73(%&/JXK'$ODP]=_RTYO
M[HMF^$CS8K#17VJM-+YS2/[*_P#/I7YEL?KHAX'^1THV^0;?(_D3^*<]Y\9?
MVH?&ZZ<[SW'Q"^-.K:5HV2;@BWUKQ?)I.BQ*8N98XK.2SC79U6,8K]&PZ6%R
M^E?3V%!-_P#;L+R_&Y^58IO&9G6Y=Z^(E&/7XI\L=NRL?UQ:?96VF6-EIME$
ML%GI]K;V5K"O"PVUI"D$$:CT6*-%'TK\Z;;;EU;N_4_5(Q4(J,591227DE9?
M=8^>/VF/VGO`?[+WA'3/$OC"WU+5[_7M0ETSPYX:T7[,-2U6>UB2>_N3+=RQ
MQ6FG6<,D'G3L7*O=VZ+&[3#'9@<!6QU1TZ345!7E*5[+HEI=MM[+R;Z'!F.9
M4,MI1J54Y2F^6$(VO)K=W>RC=7?FM-3J/@#\=O!?[17P[L_B+X'74+?3Y+ZZ
MT?4M+U:&&#4]%UO3X[>6\TV\6VGFAD807EI<1RQ2LLD-W"Y",S1I&+PE7!5G
M1JVNDI)K9Q=TFMNS7DTS3`XVCC\/'$4+J-W%QEO&2M=.S:V::\FO0\3_`."B
M0S^QQ\9/:'P,?ICXE^#/Z5U9+IF>%_[?_P#34SCS_P#Y%&+\E3_]/4S\_?\`
M@CUILDGBKXXZN!B*T\/^"M.)])-1U'Q!<J/;Y=+;_(KV.))6IX2.S<IO[E%?
MJ>%PE']YC9=(QIQ^]R?_`+:?NA=6MM>VUQ97EO!=VEW!+:W5K<Q)/;W-M/&T
M4]O<02J4F@DB9D='!5E8@@@XKY1-Q::=G'5/S7^1]HTFFFKIJS3VMM:Q\A?L
M^%?@EXL\0_LO:[<SK965SK7CKX$WUWYSPZY\,=4OFO=2\*P7;AHVUSPAK=W<
MVTULTJ2R6%[874,(@20Q>CC/]JIPQT%JU&G72^S52LIVZ1J15T]N923=]_*P
M'^Q5:F63;2BY5,,W]JBW=P3_`)J,FTU>_(XR2M>WV+7FGK!0`4`%`'\R?_!3
MC_D[;Q9_V+'@C_U'K6ONLA_Y%U/_`!S_`/2F?G'$G_(UJ_X*?_I"/@>P_P"/
MZR_Z^[;_`-')7L2^%^C/#C\4?5']LE?EI^QE>[_X]+G_`*]YO_1;4UN@/XF*
M_4C\;/U[_P""0(_XN=\7>V/`>D?IX@CKYOB3_=\/Y5'_`.DGU?">F)Q7E2C_
M`.E'UU^UQ_P3F\._'/7=2^)'PUUNQ\"_$745>?7;#4;::7PIXNOTC"QWUTUF
M&N-`U>7:HN+VWM[V.X*"22U%P\MQ+YN6YU/!PC0KP=6C'2+7QP797TE%=$VK
M;)VT7K9IP_3QLY8C#35#$2^)->Y-]W;6,GU:33W:O=O\4OB5^R=^T/\`">^N
M;3Q=\*?%OV2V4R?V_H&EW/B?PS+`"=LRZ_H,=U9P;E&[R;F2"=`?WD2'('U%
M#,<%B$G2Q$+_`,LFH3_\!E9OU5UYL^-Q&58_"-JKA9VC]J,7.'_@4;I>CL_(
M^>61XV:.161XV*.CJ5='0[65E;E6!!!!Y!%=R.#;3:PVC;RL&WR/O'X#_M#Z
M\G[.O[0W[/'B34)[_0;_`.'&I>)?`/VN=I9-$U/2]3TJ76]!L_,)9=-O-.>;
M4%A4A()M+N&1-U]*P\C%X*'UW!8RFE&<:BC4MU33Y9.W6+]V_5-7>A[F!Q\U
ME^/P%23<)4G.E?[+37-%=DU[R6R<7I[S/@ZO7/#/W"_X(Y_\>7[0G_7U\+?_
M`$3\0:^5XEWP?I5_]QGV?"7PX_UH_P#N4_:VOEC[$_GI_P""NDJGX]_#V$$;
MH_A#ILI'&0LOC/QFBGZ$P/\`D:^RX<5L'6_Z_-?="'^9\%Q5ICL.NU!?^G*G
M^1^4U?0[?(^8/N[XQ>`##^PQ^R-\1%M_+EC\1_%[PS?3X.Z2'7/&>O:KHD4G
M8!%\-ZQ*F,9%VYYXV^1AJW_"MF-"_P!FC)+_``PC&7_I27R/;Q="V295B+6M
M.O!O_%4E*/W<DK>I\(UZYXA^Z/\`P1[\2Q2^'?C9X/9@LUAK7A#Q+`A/,L6K
M6.L:7=,B^D3Z)9AC_P!/$?X?)\20:GA:O1QG'_P%IK_TI_<?:\)U%[/&4MG&
M5.:7JI1?W<J^]'[/5\P?7A0`4`'3VQ^&,4;?(-OD?S(_\%+_`(AOXW_:C\0Z
M/%*7TSX;Z'H7@FR"MF(W*6S>(-9D"`X$RZKKMS:.QY(TZ,'A%Q]UD5#V.`A+
M:5:4IOTORQ_"*:]3\XXCQ'MLSJ03]W#QC37K;GE\^:37R/S^KV3P@H`*`"@#
MZ?\`V,OB3'\*?VE_A1XHN[I;32+CQ$GA?7997\NVCT?Q;!-X<N;F[8D`6UG)
MJ,%^Q/W38*W.W%<&9T/K&!Q%-*\HQYHKSA[R2];6^9Z63XCZKF.%J-\L'/DD
M^G+/W&WY1NI?(_9S_@J[_P`FQ:3[?%?PK^F@^+J^8X>_WZ7E1G_Z5`^OXHTR
MV/E7A_Z3,_G$K[8_/C^@3_@D-_R1OXH?]E-3_P!171*^.XC_`-ZH?]>O_;I'
MW?"G^YXG_K]_[9$_6NOG3ZD\M^.'B:/P7\&OBKXKED\K_A'OAWXQU6(A@K-=
M6?A^_ELX8R2!YLMVL,:#N\BCO71A*?M<3AZ?\]2"^3DK_<CFQE3V&#Q57;V=
M*I)>JB[?C9'\<5?I>WR/R0^JOV(?"3>-/VK/@GI03='I_C"'Q9,2I*)'X)LK
MSQ>ID.,*&ET2*,$\%Y$7JP!\_-:GL<OQ4MKPY%_V^U#_`-N/3R6C[;,\'#I&
MHI_^"TY_^VV]3^L0<#_/%?GFWE8_4=C#\3ZM_P`(_P"&O$.NX#?V+H>K:MM.
M`I_LZPGO,$GL?)P:NG'GG"'\TDOO=B*DO9TZD_Y(RE_X"F_T/Y</V#_",GCK
M]K7X2P/$7@T?7[WQK>N59TM_^$3TV^U^SED(Y7=J]IIT2L?^6DZ9ZU][FU3V
M&78CIS15-?\`;[47^#?W'YID=+VV:856TA)U'Y<D7)?^3)(_JK''MC\*_/\`
M]#]./PU_X+#ZJDFL_`;1`,/9:9\0-59NGR:E=>$K2,?GI4O^37U?#4;1Q<NC
M=-?^`J;_`%/B^+)>_@8?RJK+[W!?^VGV%_P3"\/-H?[)_AV^>+RCXJ\6^,?$
M(.0?.2/4U\.1RG'3*>'E7Z1CZ#S<]GS9A-7_`(<(1_#F_P#;CUN&Z?L\KINU
MO:SJ2_\`)N3_`-L.X_X*&+N_8Z^,R^EIX,;Z;/B+X0?_`-EK+)M,RPODY_\`
MIN9MGR_X2,9Y*G_Z=IGQG_P1XTQX?#GQVUC_`)9WVM^`M,3V?2;'Q3=2?IK,
M7Z5Z7$DO?PD/Y8U'][@O_;3R.$HVIXV?\TJ4?_`5-_\`MQ^SM?,GUYY?\4_!
M%SXLTG2M4T);6+QSX#UNU\9>!+RZQ%$-;TZ*:"YT.\NU1I+31M?T:YU'0[Z2
M(,R6VK23(CRV\8&^'JJE*49W]C6CR5$OY7M)+K*#2E'S5MF<V)HNK"$H65:A
M)5*;>W,KIQ;W4:D6X2MLI7W2/4*P.D*`"@`H`_F3_P""G'_)VWBS_L6/!'_J
M/6M?=9#_`,BZG_CG_P"E,_..)/\`D:U?\%/_`-(1\#V'_']9?]?=M_Z.2O8E
M\+]&>''XH^J/[9*_+3]C*]W_`,>ES_U[S?\`HMJ:W0'\3%?J1^-GZ]_\$@N/
MB=\7?^Q#TC]/$$=?-\2:8?#_`/7Q_P#I)]7PG_O.*\J4?_2C]YM/U/3M5MS=
M:7?V6I6JW%U:-<Z?=P7MNMU87,MG>VQFMW=!<6]W!-!+'NW1R0NC@,A`^1<9
M0=I1<79.S5M&KK?NM5Y'V\91DKQDI)-JZ::NG9K3JFFGV:L7OZ?TI;>5BMOD
M>#?&K]FSX1?'?P[JNC>./"&C2ZG?6DL5AXOM--M+;Q;H=Z8F2TU#3];BB2Y)
M@E\N0VLTDEM.(Q'/%)&2M=>%QN(P<XRI5)*,7K!MN#75..VO=:KI9G%C,OPF
M-IRA6I1<FM*B2YXOHU+?3LW9[--'\C6L:9+HFKZKHT[I)/I&I7VF321Y\MY;
M"ZEM9'CSSL+Q,1[8K]&@^:,9;*237I8_*IQ=.<H=8-Q?R=BQH,]U;7L[69=9
M6T;Q%!)LR";6XT#4X+T-M_@^R239SQ@'-*:5E?92B_FI*WXV'3;BWR_RR7RY
M6G^!C59!^W__``1S=!:_M!Q;E\PW'PO<)N&\HL?Q`4L%SG:&91G&,D#O7RO$
MNCP?9*K_`.XS[/A+18];:T?_`'*?MAT_SZ5\MM\C[$_F3_X*:^-;;Q=^U7X@
ML+2:.>#P'X6\+^"O-B=9(_M,,%SXEOX0R])+?4/$UU;2*>5EMI%/*X'W614G
M2R^FVN5UIRG;_P`E7X13]#\YXCK*KF=2*=U0A"G\U>;^YS:?FF?GYT]L?AC%
M>SM\CP3^D/Q_^SI-X@_X)QZ!\,XK"1O%7@_X7>'/'^F6:PL]U%XPTJP_X2S6
M]/MH`-SWEVE_XATM%P"6U'IGBOB*.-]GG4J][4ZE65-N^G(WR1;?96C+Y'Z%
M7R]SX?IX91_>T:,*L5U]I%<\DEW=Y1^9_-YT_#^E?;_A8_/=OD?8_P"PM\>8
M/@%\??#^L:U=):>"_%\)\$>,IYY/+MM.TS5KNUDLM=E9LK$FF:O;6-S-)M+"
MT%ZB\RUYF;8-XO!SC!7JTO?@N[2=X_\`;T6TEWL>ODF-6!QU.4WRT:J]G4>R
M2;5I?]NR2;_NW[G]4<,T4\<<T$B30RQI+#+$ZR12Q2*&CDC="5=&4A@RD@@@
MCK7Y_9K2UK=#]-5K*VW0EH`S=4UG2-"MTN]:U33M'LY+NSL(KK5+ZVT^V>^U
M"YCL]/LDGNY(T:[N;R:&"&$,7EDE2-`SL`7&,I.T(N32;LDWHE=NRZ)*[[$R
MG"FKSDH*Z2<FDKMV2N[*[>B75Z!K&K66@Z/JNN:G,MOINC:;?:K?SL0%@LM.
MM9;N[F8L0`J00R,22!\M.$7.4816LFDEYMV03DJ<)3D^6,$Y-]DE=_<D?QF>
M.?%FH>//&OB[QOJQ)U/Q=XEUOQ+?C<7"76MZE<ZC-$C$#]W&]P44``!44```
M`?IM&G&C2ITH_#2C&*](I+]#\BKU95JU6M+XJLY3?K)M_A<]1_9H^!5[^T9\
M7=!^%MKKI\,0ZI9:WJ6H^(QI!UT:/9:-I-U?+,VE#4;#[4)[Z.RLAF\@"-?J
M^6V;'Y\=BU@<-*NX<_*XI1YN6[;2WM*UE=[/;YG3EV!>/Q5/"J?LE)2;GR\W
M*HQ;^&\;W=H[JUS]/?\`ASB/^CBS_P"&C'_SSJ\'_67_`*@O_*W_`-R/I/\`
M5'_J8?\`E#_[L'_#G$?]'%G_`,-&/_GG4?ZR_P#4%_Y6_P#N0?ZH_P#4P_\`
M*'_W8_.G]K/]F>\_9:^(VE^!)_%!\9VFK^%+#Q18>(!H!\.)*MUJ.JZ9<6)L
M/[8U,":VGTMBS"[)*W,1*)N&[V\NQRQU!U53]DXS<''FYMDFG?ECO?MT/G\T
MRUY9B(T/:^V4H*:ER\G646K<TMN7OU1\N]/;'X=*[]OD>:M/*Q^Y?[8_C]_B
MA_P3F^!_CJ><7-]K?B'X>+J\X??YNO:5X;\7Z-X@?=Z_VWIU_D')4Y4DD$U\
MGEE'ZOG6*HVLH1J<J_NN4''_`,E:/M,WK_6>'\%6OK*=+F?]Z,)QE_Y,F?AI
M7UA\6?T"?\$AO^2-_%#_`+*:G_J*Z)7QW$?^]4/^O7_MTC[OA3_<\3_U^_\`
M;(GZUU\Z?4GY%?\`!4/]I;0M"\`R?L^^%=8M;WQ?XMN["?QW!8S^9+X:\+Z?
M-;:M::=?O&-MOJ6KWT=@PM_,,@LK6X,T:QWUNTWT>08&<JWUNI%QI4D_9M_:
MF[Q;2[15];6YFK.\7;Y7B7,84Z'U"E-2JU6O:)?8@K22?9R=M+WY4[JTE?\`
M`7I^']*^PV^1\+M\C]D_^"1OPG>^\4?$7XT:A:R"T\/Z=!X#\-321DP3:MK+
M0ZKXBF@D(XNK+3+32(3@G]WXA<'J*^9XCQ'+3H86+UD_:276T=(_)N[]8GUW
M"F%O4Q&,:TII4H/IS/WIV\XI17_;Q^[E?)'VQY'\?[I['X#_`!KO8B5DL_A)
M\1[J-AP5>W\':S*A'N&0&NG!J^+PJ[UJ2_\`)XG+CGRX'&-:<M"J_NIR/Q7_
M`."1?@U]1^+OQ(\=20EK7PKX$M]!AD*96+4O%FLVUQ"ZR9^60:?X:U*/&.5N
M&Y&.?I^(ZO+AZ%'9U*G-\H1:V]9(^/X4H\V*Q%:VE&FHKR<Y)_E!G]`G3\/Z
M5\?M\C[K;Y'X,_\`!7'0M?O?BI\%);6SN+NSUGPCJ>A:)!;P22S7>O0>(HVO
M+.!4!\ZX>+5]$58E!;,HX^85];PY*$</BM5%PFI2OTCRZ-_^`R^X^(XJA-XK
M!\J;4H.,4MW)3U2\_>B?L+^S]\.W^$_P4^&/P[GBBAO_``MX.T:QUA()!+"-
M?EMEO?$+PRJ`)8GUNZOW5_X@P/>OF\96^L8JO66TYR<>_*G:/_DJ1]9@,/\`
M5,'AL/:SI4XJ5MN:UY?^3-GC/_!0%-_['_QH7^[I?AE_IY?CGPO)_P"R5U9/
MIF6%]9?^FY(X\]7_``DXSRC#\*D#YC_X)$Z8T'P1^(^L'I?_`!1EL%]O[*\*
M>')C^.=5_EZUW<1R_P!JH1VY:5_OG)?H>=PI&V"Q$_YJUO\`P&$'_P"W'ZQU
M\\?4!^GZ8Q1M\@V^04`%`!0`4`?S)_\`!3C_`).V\6?]BQX(_P#4>M:^ZR'_
M`)%U/_'/_P!*9^<<2?\`(UJ_X*?_`*0CX'L/^/ZR_P"ONV_]')7L2^%^C/#C
M\4?5']LE?EI^QE>[_P"/2Y_Z]YO_`$6U-;H#^)BOU(_&S[H_8V^.<7[/7AO]
MHGQ_"L<_B!_`&A>'/!MI)(D8N/%6N:^UOITQ616$T5A#'>:I+"!F6'29HP5+
M[E\G,\)]<G@J.T%4<IOM",=?2^D;]&T>WE&-67T\PKK6?LHPIK^_*5E_X#K)
MKJHM:'@WPG_:/^-7P2U6YU7X=>/M9T?^T;[^T=9TNYE75="UR[+[IKC5M&U-
M9[6YNI5+(UT$2Y"N=DR'!'7B,#A<5%1K48RY5:+6DHKHE)6:2[;>1PX7,<9@
MIN6'KRAS.\HO6,GWE%W5WWW\S]4/AS_P5[LA:6MK\6OA->+>QA5O-;^'NJP2
MP7!``9X/#7B*6%K0C!.UM<F!SP5`KY^MPW)-_5L0K+:-1;?]O1O?_P``7S/I
ML/Q7'E2Q6%::WE2EI_X!.UO_``-_(Z#XN_\`!6CP*_A'5-/^#'@WQD_C'4+&
M2UT_6_&EGHFE:/X?GN863^T5L].UO4YM7O;4MN2V=;:!I`K-+)&ICEC#<.U5
M4B\55@J47=Q@Y-RMTNXQ23[ZOY[:8KBF@J4HX.C4=62LI5%%1A?K92DY-=$[
M*_5K1_A'+++/+)//(\TTTCRRRR,SR2RR,7DDD=B2[LY)+$DDDDU]:DHZ+1+9
M'Q#;;\^Y].?`;X577B7X>_M$?%*ZM95T3X9?"Z]MK*\:)A#)XJ\7WMIH5K:Q
MRL`KM'X?FU^60*2R&6VW`"92>'%XA4ZV"PZ?O5ZJ;7]R"<G_`.3<J^_L>G@<
M*YX?'XEKW,-1:3Z<\VHI7\H.=_EW/F"N\\P]!^&?Q4^(/P<\46WC+X:^*-1\
M*>(;6-[?[98F&6"[M)"C2V.IZ=>0S6>JV#O'$YMKR">+?%')MWQHRXU\/1Q-
M-TJU-3AV?1]TU9Q?FFF;X;%5\'557#U72J1TNNJ[-.ZDO)IJZ3W1]L:E_P`%
M2?VI[_0CH\%UX!TB],!A;Q+IGA)SKI)389Q'J.JW>E1S9.[*:8J@XPHQBO*C
MD&7QGS6J22^PY^[^$5+_`,F/9EQ-F;AR)THNUN=0][\9./\`Y*?GIJ>IZCK6
MI:AK.KWUUJ>K:K>W6I:GJ5]/)<WM_J%].]S>7EW<2LSSW,UQ+)(\CL69G)))
M->S&,81C"*48Q2225DDM$DNB73L>!*4IRE.<G*4FVVW=MO5MM[MO<^H?V,/@
M-=_'SXZ^$O#]UIUS<>"O#]];^)O'EZ+666PAT+2G-W'I%Y.%\N%]:O+>+3$5
MG#E;N>5%86SXX,SQ:P6$J332JR7+35]>9Z77^%/F^5NIZ>3X%XW&TJ;BW1IM
M3JNVG+'7E;Z<[2BO5OH?U?!0HV@`!1@`#```P`![`5^>['ZAM\C^:G_@H'^R
M1?\`P,\>WGQ%\(::S?"7QYJT]U:_9(CY/@WQ+>F2[O?#5RL:!+;39Y?M%QIC
M?*ODB2TQNL@\_P!QDV8K%450J2_VBBK._P!N*T4EYI64O/7KI^=Y[E4L%7=>
ME'_9:TKJW_+N;U<';9/5P\O=^SK^=%>V?/[>5C[3_9__`&\_CO\`L_Z?#X;T
MS4K#QMX*M\+:^%?&JWM_#I$0`4Q>']5MKN"^TF'"KMM?-GLT.YDM0\CLWEXS
M*,)C'SRBZ55[SA97_P`2LT_6REYZ'L8'/,=@8JG&2K48[0J7?+T]V2:E'TNX
MK^4^LM1_X+`?$&2P:+2?@UX.LM3VX2\U'Q'K>J6"MZMIMM::?*R^POE/O7G1
MX;HI^]BIN*Z**3^]M_D>I+BRORVA@Z<9+JYR:^Y*+_\`)C\^?CC^T[\9/VA=
M7MM2^(OBB2:QTR<W.B>&-&C;2/#&A3$$"?3]+BE<R7H5F47MY-=7>T[//V`*
M/8PF`PV"BXT*=FU:4I:REZNVWDDH^1X6-S+%XZ:EB*GNQ=XPC[L(ONHKK_>;
M<O,_2K7_`-N8>-/^"??B6TUK4TD^,%W/9?!'6D6X4WVJ6VM6$UQ-XQN85_>)
M;ZEX-T_7+::485M3@N``D<B+7B0RGV.<T^2/^S1O7CV7*[*'_;LW%I?RM=F?
M13SKVV0U%*7^UNV'EKJU)-^T:_O4U)-_SI]T?BMT_#^E?4;'QQ^X'_!(;X96
M7V+XI_&&[M"^H?;;'X=:#=N"$M;6.WM/$7B:.+/RO)/)<>%\MU1;0@'$K"OE
M.(Z[OA\,G:*3J27GK&'W6G]_D?9\*8:*CB<6U[R:I1?9)*<_OO#TMYG[7U\N
M?8A0!^.?_!7KP&EYX'^$_P`2H(3Y^@>)M6\&W\L:$E[3Q-IO]KV!N&'2*"Y\
M,W:H3@!M28=745]+PW6Y:N(H=)04TO.#Y7^$E?T/DN*Z%Z&%Q"6M.<J;?E-<
MROZ.#MZGX.=/P_I7UVWR/B-OD?<]MX_?7_\`@GGK/@&YG$ES\/?VC/#,]E%O
MR;?0O&'A?Q=J-K'Y>255M<L/$D@;@,9B,94D^2Z/L\YC52LJV&DG_BA*"_\`
M27%'MJOSY!.@WKA\7"R[1G";7_DRFSX8KUCQ#WCX3_M-_'/X&Z1J6@?"OQY<
M^$M(UC4AJ^HV<&B>&=36YU$6L-D+DRZYHM[+&?LUO"FR-T3Y,[=Q)/'B,!A,
M5*,\115245RIWDK+?[,EU.["YEC<%"5/"UW1A)\S7+!ZV2O[T9=%T.^UG]NW
M]K?7;&;3K[XV>)(+>>-HI'T?3_#?AV]"L"#Y.I>']$LKNW?!^_%.C#L>*RCE
M&70::PL;QVYG*2_\!E)I_<;SSO-9Q<98R:7]U0@__`HQBU\F?*-W=W=_=7-]
M?W5Q>WUY/+=7EY>3R7-W=7,[M+/<7-Q,S23SR2,SO([,S,Q)))KT$E%*,4HJ
M.B2T22V272QY3;;;;;;=VWO?JV^YZ5\%_A'XJ^./Q(\,_#;PA;22:CKM_#'>
M7XMY)[3P_HT<L?\`:WB'5/+(\O3["U9IGRRF1A'!&3-/&CX8K$T\'0G6J.R@
MM%LY2Z17F]O+5O1'3@\)5QN(IX>DO>FU=VTC'K)^45_DM6C^M'X0_"?P?\$O
MA_X?^'/@:P%CH>@VVPRR'?>ZKJ,V'U+6M4G/,^I7MUOFD881=RQ0K'!%'&GY
MWB,15Q5:=:J[SETZ172*[)+3\];L_4\)A:."H4\/0CRPIKYM]9-]7)ZO[E9)
M)>F5@=!Y5\=M/EU7X'_&32X!NGU+X5?$/3X5'4RWGA'5[:,`>[R`5T81\F*P
MLND:M-_=-,Y<;%RP6+@MY4:J7SIR2/B'_@E5X'MO#G[.%WXM-JJ:E\0/&VMW
M\EX4*2SZ1X>\KP]IMKNS^\@@O[/7)$.!AKZ8<UZO$%5SQRIWTH4XJW9R]YOY
MIQ^X\;ABBJ67.K:TJ]23O_=A[D5Z)J7WL_3.O"/HSPGXT?`?P]\9=1^%6N:E
M?2Z7KGPB^(WA_P"(/AR]CM([^"X.E:E8WNIZ#J%I)-"9-/U*'3[9&>.:-XI;
M:WEQ(L;PS=>%Q<\)'$0BN:&(IRIR5[6NFE)/76-^VMVM-UQ8O`T\9+"SD^6>
M$JQJP=KKW6FXM::2LENK-)Z[/W;I^'Z8KD.T^4/VY-,N]6_9-^-UG8P/<3Q^
M$XM1:*-2S"VT76M*UB]EVJ"<165A<2GVC->AE,E#,<(WHN>WS<7%?>W8\O.8
MN65XQ15VH7^491D_N2;/!?\`@E1IHL/V7KBZ!YUGXF^+-2;M@Q:?X=T<#_OG
M20?QKLX@E?'I?R4H+\92_4X>&(\F6M_S5IO[E"/_`+:?I37AGT04`%`!0`4`
M%`'\]/\`P4-^!/QJ\=_M.>)O$7@KX3_$3Q9H%QX=\'V]OK7ASP?KVL:7-/::
M';0W,,5]86,L,DD4RLCJ')5@00"*^RR;%X6A@*=.KB*=*:E/W93C%_%IHVF?
M!9_@<97S*I4HX6K5IN--*4*<I1NHI/5)K0^*K+]EK]I6.\M';X!_&!42YMV9
MF^'?BH*JK*A)).EX``&<UZCQ^!L_]LH[?\_(?YGCQRS,4U_L-=6:_P"74_\`
M(_KK'\J_.=OD?JOZ$%T";:X502S02JJ@9))C8``#OFFM&NE@V7H?R(_\,K_M
M+?\`1`?C#_X;KQ7_`/*NOT;^T,#_`-!E'_P9#_,_*?[,S%?\P-=6_P"G4_\`
M(^O/V2OV"=>^*NI?$#0/CIX)^*_PPLK7P]I]]X2\07.AZAX<`UU=0>"2+R?$
M&E-::O&+25C);[5E";C'-"6+UYN8YO##1HRPE6E7?,U.*DI>[;^Z[QU6^WD>
MME61SQ,J]/&T:V&48)PERN'O7M:THVEINM^S1YE\:/\`@GE^T9\)]3U%M&\)
M7OQ.\(P2W#Z=XD\#VYU.]GL8V)A?4O"D$DFJZ=>B#:TL<4%W;JV]8KJ8+N.^
M%SG!8B,>:HJ%32\)Z+Y3TBUVO9]TCFQF09AA)2Y*3Q-)7Y9TU=VZ7@KR3MND
MFET;/B+4--U#2+R?3]5L+W2[^U<QW-CJ%K/97EO(O!2>VN8TDA<>C*#7JQE&
M23BU)=&FFOO1XLHR@W&47&4=TU9_<RK'')+(D44;RRR.J111JSR.[$*B(B@E
MG8D```DD\55[>5A)/1+Y(^V_V>OV#?CA\;/$&D/K/A77?AW\/6G@FUGQAXHT
MR;2)6TLMOD'AO2-36&ZUR]FB5UADBA-HC$-/.BX#^5C,WPF$A+DJ1K5EI&$'
M?7IS-744NJW[(]G+\CQN,J1YZ4L/0T<JDX\ON_W(RLY-]&ER]V?L+^TE\#M,
M^%7[%'C;X-_`+X?:]JMQK$GAS3[;2?#NEZIXF\0ZQ>W/B70KOQ!XAUI[&"6X
MN[J32=+N3)<,J0Q;+>")(H$AA3YK`XJ6(S2EB<76C%0YFW)J$8I1DHQC=I))
MM66[U;N[L^MS#!1PN3UL)@</*3ER)1A%SE)\\7*<K)MOEB[O9:)65D?@O_PR
MO^TM_P!$!^,/_ANO%?\`\JZ^N_M#`_\`091_\&0_S/A_[,S'_H!K_P#@J?\`
MD?3&M?\`!.KXS)\!?`GQ.\.^%_$%WX\O#KK^//A?>VZ6OB72M/CU>ZB\.ZCI
M6E7"17$]U)ID,;W>F'?=+]HMWBB8F=(>&&=87ZY5P\ZD8T8\OLZJ^%NRYDVK
MI)/X9;:/7:_I3X?QBP-#$TZ4G7?-[6BU:<5S-0<8NS;Y5[T?BVLM[?!VM^$?
M%?AF_ETGQ'X8\0^']4@D,4VFZWHVHZ5?Q2J<-'):7UM%*C@C!4H#7KPJTYI2
MIU(RCT<9)K[TSPYT:M*7)4I2IRCNI1<7]S29[[\%OV/OCW\<=3L(?#/@/6M*
M\.3W5O'?^-?$ME-H7AO3K2215GO(;G4A`^MM#&=QM=+2[G.5!15;<./%9E@\
M'%\]6,II:4XN\F^BLOAOW=EYG=@\IQV-E'V5"4:=U>I-<L$N]W;FMVC=G]+W
M[/O[/_@7]G+X?V7@3P3;O*3(+_Q%XAO$C&K^)];:)8Y]4U%H\K&@1%BM[6,^
M7;0HL:[F,DLOPV,QE7&UG5JNW2,5M"/1+\V]V_E;]%P&`H9?05"BO.4G\4Y=
MW^BV2\[W]SKDV\K';MY6.<\6>$O#?CKPYJ_A'Q?HMAX@\-Z[9R6&K:1J4(FM
M+RVDP=K+D-%*CJDD4T;)+#+%'+$Z21JRW3J3HSC4I2<)P=XM;K^MFNJTV,ZM
M*G6ISI58*=.:M*+6C7_`Z-:IZIII,_!S]I?_`()>>./!UW/XE_9^^V^/O"TS
MW-Q<^#KVYLH/%_AU`WF1PZ=/<30Q>*;%4+JH017R[(T\FZ9FFKZ[`9]2J)4\
M9:C45DII/DEZI)\K_P#)?-;'Q&8\-5J+=3`7KT]6Z;:4X>2NUSI>5I>4MS\Q
M?%/P^\>^!IVM?&G@GQ;X1N4.TP>)O#FKZ%(#DJ,)J=G"2"0<$9![9KW:=:C5
M5Z56%1?W)1E^39\W5P]>@[5J,Z+72<)0_P#2DCEK>VN+N9+>TMYKF>0[8X+>
M)YIG/HD<:EF/T!K1M16KLD9I-NR5WV7^2/I_X4?L7_M(?&&XA_X1KX:ZUH^C
MR%2_B;QG;S>$O#\4+$*;B&YU>&.?58U)^9=+MKZ0<_)P<<&(S3`X5>_7C*2^
MQ!\\O_);J/\`V\TCTL+D^88MKV>&E"'\]1.G'[Y*[_[=39[O^TU^PQXQ^%EU
M\/?!7PE^'OQ+^*5]%X7FUWQ_X_T/PCK^IZ3?^(]5U"2TAT'3X]-M)K73K+3;
M32#-'`7EN2-;+W$S[XX[?DP&:TJZK5<16I8=<W+3IRG%244K\SNTVY.5K[>[
M9+=ONS'):N$="CA</5Q+4.:K5C"3BYMM**LFDHJ-TM7[VK>B7R[_`,,K_M+#
M_F@/QA&/^J=>*QC'_<+KO_M#`K_F,HZ?]/(?YGF?V9F*_P"8&OI_TZG_`)']
M''["OPOU+X2_LR_#[PYK^CWNA>*-0&L>)O$VF:E:R6.HVNIZYJUW/;P7]G.B
MRVMW!HJ:3;/%*H=3:X8`@@?%9M7CB,=6G"2E3CRPBT[JT4KV?5.5WIW/T'),
M-+"9;AZ<X.G4ES3G%JS4I2=KIZIJ/*K/L?7M>:>J%`'RK^VO\,K[XL?LS_$[
MPKHVE76L^(H-+M/$7AS3]/MWN]3NM7\-:E::PEKIMK$C27-]=6=K>620QJTD
MGVTQH"[K7H9776&QU"I*2C"[C)MV24DXW;Z)-IZZ*USS,XPTL5EV)I0BY5$E
M*"2N^:#4K)+=M)QLM7>RU/YM/^&5_P!I8?\`-`?C#Q_U3KQ7V_[A=?;_`-H8
M%?\`,91T_P"GD/\`,_//[,S'_H!KZ?\`3J?_`,B;]C^SU^U/8>']>\,Q?`7X
MP_V5XANM$O[Z`_#SQ8H-]X??4/[,N0!I>&:*#5M4BP1TO&.>,&'C,O<X3^MT
M>:FI)/VD-I6NM_[J^XN.`S.-.=)8&OR3<6U[*>\+\KVZ*4E\S`_X97_:6_Z(
M#\8?_#=>*_\`Y5U?]H8'_H,H_P#@R'^9']F9C_T`U_\`P5/_`"%'[*_[2Y./
M^%`_&'\?AWXJ`'XG2\"C^T,"O^8RCI_T\A_F']F9C_T`U_\`P5/_`"-2S_8_
M_:BO6"0_`?XF(3C'VSPQ?Z>HSTR]_'"JCZD5+S+`1_YBZ6G:2?Y7*CE.9O;`
MUEZP:_.Q]&?"7_@F-^T7XWUK31X]TJR^%OA-YE?4]5U?5-'U;7!9+S(FF>'M
M&U&XD>_?[J)?RV$:\NSG:$DXL1GN"HP?L9.O46T4I*-_.4DE9>2E^J]#"<-Y
MA6G'V\%A:764G%RM_=A%O7MS.)^Z_P`!?V:?A/\`LY:#)H_PXT$P7]_#;)X@
M\4ZI-]O\3>(Y+4-Y<FI7Y1$A@5W=TL[**UM(V9F2`.[,_P`GB\=B,;-2KSTC
M\,%I&/HNNV[O+S/ML#EV%R^GR8>G9M+FG+6<K;7?1?W4E'R/?>GMC\,5Q[>5
MCNV\K!0!G:OIL&L:3J>CW6?LNJ:?>:;<;>&\B^MI+6;;[^7*V*<9.$HR6\6F
MOD[DRBI1E![233]&K'R]^PYX?F\*?LN_#'PU=1F&^T)O&^F:E`QRT&JVGQ%\
M70ZI;L?[T6H)<QGI_J^G:O0S6:J8^O-;2Y&O3V<+?A8\W):;HY;AJ;7*Z?M(
MM=I*K-27R=SZRKSCU`H`*`,CQ!H>F>)M"UGPUK=JM[HOB'2=1T/5[)V9$N]+
MU:SFL+^U=D(95EM+B6,E2"`_!!JH3E2G"<'RR@U*+[-.Z?R:)G"-2$Z<US0G
M%QDO[K5FOFG8^._V`?!UW\/_`(#7W@N^S]J\+_%?XK^'IV8!2\WA[QCJ&A2N
M0K,!F737/#,/<]:]/.*BJXN-5;3I4I+_`+>@I?J>1D5%X?`NB]Z5>M!_]N5'
M']#[;KRCV0H`*`"@`H`*`#'Z?THV\K!M\@H#;Y!T_P`^E&WD&WR#'Z?THV^0
M;>5@Z?A_2C;Y!MY6#&/P_I1M\@V^08Q_GTHV\@V^1C:MX=\/Z\@BUW0M'UF-
M1M6/5M,LM10*#G`2\@D`&><8ZU49SI_!.4/\+:_*Q$J=.>DX1DE_,D_SN4](
M\%^#O#\HGT'PGX:T2=00LVD:%I>FR@$8($EG:QL`1QUJI5:LU:=24DNCDW^;
M%"C2IO\`=TH0:_EBE^2.DP!^'Z8K/;Y&FPN/T_I1^@;?(*`$P!^'Z4?H&WE8
M7`'X?I1M\@V^0F`/P_3%&P;?(7I_GTH`*`"@`Q^E&WR#8:54@JRAE(P58`@@
M]B#U'M1MY6`AAM+2V+-;VMO`S?>:&&.(M_O%%&>0.OI3N^[=A)*.R2)\`>WZ
M=*6WE8>WR%QCVQ^'2C;Y!L%&WR#;Y!C%&WR#;Y!0`4`']/Z4;?(-OD'3\/Z4
M;>0;>04`%`!0`F!^7]*-OD&WR%QC_/I1M\@V\K!0`4`%`"'I]/Z4(-OD86D>
M&]!T"YU:[T;2;+2Y]=OWU/5WLH%MQ?ZA*6>:\FCCPGVB::6::5U53+-<332;
MI9I'>Y3G)14I.2@K1OT71>BV79)):$0ITZ;DX047-\TK*UWW]7N^[;;U;-ZH
M+"@`H`*-O(-O*QSGAOPSI?A:'5;;2EDCAU?Q#KOB:Z20Q$#5/$6HS:IJ;1"*
M*/$3WMQ-(`V]LR'<[5<ZDI\O-]F,8+T@K+[DC.G3C24E#12E*;_Q2=W^+9T=
&0:!0!__9
`


#End
