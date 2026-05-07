#Version 8
#BeginDescription
/// Version 1.5   19.04.2010   th@hsbCAD.de
/// vertikale Verschiebung bei T-Stößen korrigiert



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Fügt das Baufritz-Einhängesystem ein.
/// </summary>

/// <insert=en>
/// Select one or multiple beams and one additional beam to connect to
/// </insert>

/// <remark>
/// Baufritz design copyright applies
/// </remark>


/// History
/// Version 1.5   19.04.2010   th@hsbCAD.de
/// vertikale Verschiebung bei T-Stößen korrigiert
/// Version 1.4   10.03.2010   th@hsbCAD.de
/// neue Optionen zur Verteilung des Verbinders bei parallelen Bauteilen
/// Version 1.3   31.10.2007   th@hsbCAD.de
///    - neue Eigenschaften Form, Werkzeug, Spalt um optional ein rechteckiges System zu erzeugen
///    - neue Benutzereigenschaften um Form zu wechseln
/// Version 1.2   09.05.2005   th@hsbCAD.de
///    - Mehrfachauswahl möglich
///    - neue Benutzereigenschaften drehen um 0,45,90°
/// Version 1.1   09.05.2005   th@hsbCAD.de
///    - neue Eigenschaft 'Anzahl' erlaubt das Einfügen meherer Verbinder
///    - neuer Kontexteintrag 'Einzelnd' / 'Doppelt' erlaubt das schnelle Wechseln der Eigenschaft
/// Version 1.0   12.04.2005   th@hsbCAD.de
///    - ersetzt das TSL 'Einhängesystem'  Version 1.8 vom 31.03.2005
///    - das Einhängesystem kann nun bei beliebig zueinander orientierten Bauteilen
///      eingesetzt werden
///    - bei parallelen Bauteilen wird zusätzlich der Einfügepunkt abgefragt und der
///      Abstand der Bauteile zueinander geprüft. Sollte der Abstand nicht dem Bau-
///     system entsprechen, so wird die Bearbeitung nach einem Warnhinweis wieder
///     gelöscht.
// basics and props
	U(1,"mm");	


	PropDouble dOffsetV(0,U(0),T("Vertical Offset"));
	PropDouble dOffsetH(1,U(0),T("Horizontal Offset"));
	PropDouble dAngle(2,90,T("Angle"));	
	PropInt nNum(1,1,T("Quantity"));
	PropDouble dOffsetBetween(3,U(115),T("Offset inbetween"));	
	String sArShape[] = {"rund/rund", "rund/eckig","eckig/rund", "eckig/eckig"};
	PropString sShape(1,sArShape,T("Shape"));

	String sArRelief[] = {T("|not rounded|"),T("|rounded|"),T("|relief|"),T("|rounded with small diameter|"),T("|relief with small diameter|"),T("|rounded|")};
	int nArRelief[] ={_kNotRound, _kRound, _kRelief, _kRoundSmall,_kReliefSmall,_kRounded };
	PropString sRelief(2, sArRelief, T("|Tooling|"));	
	PropDouble dGap(4, 0, T("|Gap|"));	
		
	PropInt nColor (0,9,T("Color"));	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	
// bOnInsert
	if(_bOnInsert)
	{	
		String propS[0],propD[0],propN[0];	
		propS.append(T("|Distribution Rule|"));
		String sArDistribution[] = { T("|Fixed Distribution|"), T("|Even Distribution|"), T("|Single Connection|")};
		PropString sDistribution(2, sArDistribution, propS[propS.length()-1]);	

		propD.append("   " + T("|Offset|") + " " + T("|Start|"));
		PropDouble dOffsetStart(5,U(350),propD[propD.length()-1]);	

		propD.append("   " + T("|Offset|") + " " + T("|End|"));
		PropDouble dOffsetEnd(6,U(350),propD[propD.length()-1]);	

		propD.append("   " + T("|Offset|") + " " + T("|Distribution|"));
		PropDouble dOffsetDistribution(7,U(1000),propD[propD.length()-1]);	
			

		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);	
		
		int nDistribution=sArDistribution.find(sDistribution,0);
					
		Beam bmMale[0];
		PrEntity ssM(T("|Select first beam(s)|"), Beam());
  		if (ssM.go()) 
   			bmMale = ssM.beamSet();

		Beam bmFemale = getBeam(T("|Select second beam|"));

	// declare tsl props
		TslInst tsl;

		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Entity lstEnts[0];
		Beam lstBeams[2];
		Point3d lstPoints[1];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
							
		lstBeams[1] = bmFemale;				
		for (int i = 0; i < bmMale.length(); i++)
			// T-Connection
			if (!bmMale[i].vecX().isParallelTo(bmFemale.vecX()))
			{
				lstBeams[0] = bmMale[i];
				tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );
			}
			// parallel connection
			else
			{
				Map map;
			// single mode
				if (nDistribution == 2)
				{
					map.setPoint3d("_Pt0",getPoint(T("Select insertion point")))	;
					lstBeams[0] = bmMale[i];
					tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
								lstPropInt, lstPropDouble,lstPropString,_kModelSpace,map );
				}
			// distribution mode
				else
				{
					Point3d ptStart = getPoint(T("|Start Point|"));
					Point3d ptEnd = getPoint(T("|End Point|"));
					Vector3d vxDistr = bmMale[i].vecX();
					if (vxDistr.dotProduct(ptEnd-ptStart)<0)	vxDistr*=-1;
					double d = abs(Vector3d(ptEnd-ptStart).length())-dOffsetStart-dOffsetEnd;

					if (d<0) continue;
					int n = d/dOffsetDistribution+1;					
					double dMyOffset = dOffsetDistribution;
					if(nDistribution==1)
					{
						if(n<=0)n=1;

						dMyOffset =d/n;
						if(n>1) n++;
					}

					Point3d pt = ptStart+vxDistr*dOffsetStart;
					for (int p= 0;p<n;p++)
					{	
						map.setPoint3d("_Pt0",pt)	;
						lstBeams[0] = bmMale[i];
						tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
									lstPropInt, lstPropDouble,lstPropString,_kModelSpace,map );
						pt.transformBy(vxDistr*dMyOffset);
					}					
					if(nDistribution==0 && abs(vxDistr.dotProduct(pt-(ptEnd-vxDistr*dOffsetEnd)))>0)
					{
						pt = ptEnd-vxDistr*dOffsetEnd;
						map.setPoint3d("_Pt0",pt)	;
						lstBeams[0] = bmMale[i];
						tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
									lstPropInt, lstPropDouble,lstPropString,_kModelSpace,map );
						pt.transformBy(vxDistr*dMyOffset);						
					}
				}	
				break;
				
			}

		eraseInstance();
		return;
	}

// on creation take properties from catalog
	if (_bOnDbCreated) 
	{
		setPropValuesFromCatalog(T("|_LastInserted|"));
	}

// add triggers
	String sTrigger[] = {T("Single"), T("Double"), "0 Grad", "45 Grad", "90 Grad", sArShape[0], sArShape[1] ,sArShape[2],sArShape[3]};//, T("Remove Point")
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
		
// fire trigger
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
		nNum.set(1);
	else if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
		nNum.set(2);

	else if (_bOnRecalc && _kExecuteKey==sTrigger[2]) 
		dAngle.set(0);
	else if (_bOnRecalc && _kExecuteKey==sTrigger[3]) 
		dAngle.set(45);
	else if (_bOnRecalc && _kExecuteKey==sTrigger[4]) 
		dAngle.set(90);				
	else if (_bOnRecalc && _kExecuteKey==sTrigger[5])
		sShape.set(sArShape[0]); 
	else if (_bOnRecalc && _kExecuteKey==sTrigger[6]) 
		sShape.set(sArShape[1]); 	
	else if (_bOnRecalc && _kExecuteKey==sTrigger[7]) 
		sShape.set(sArShape[2]); 
	else if (_bOnRecalc && _kExecuteKey==sTrigger[8]) 	
		sShape.set(sArShape[3]); 						
// standards
	Beam bm0, bm1;
	if (_Beam.length() < 2){
		eraseInstance();
		return;
	}
	bm0 = _Beam[0];
	bm1 = _Beam[1];

// check orientation
	int nType, bIntersect;
	Body bd0(bm0.ptCen(), bm0.vecX(), bm0.vecY(), bm0.vecZ(), bm0.dL() * 10, bm0.dD(bm0.vecY()), bm0.dD(bm0.vecZ()),0,0,0);
	bd0.vis(2);
	bIntersect = bd0.hasIntersection(bm1.envelopeBody());
	if (bIntersect)
		nType = 1;
	else if (bm0.vecX().isParallelTo(bm1.vecX()))
		nType = 0;
	else
		nType = 2;// no intersection

// Vectors of connection
	Vector3d vx,vy,vz, vxN, vyN, vzN;
	Point3d pt0, pt1;
	pt0 = bm0.ptCen();

	// find projected intersection to allign vector
		LineBeamIntersect lbi(pt0, bm0.vecX(), bm1);
		if (lbi.nNumPoints() > 0)
			pt0 = lbi.pt1();

	// parallel
	if (nType == 0){
		pt1 = Line(bm1.ptCen(), bm1.vecX()).closestPointTo(pt0); 
		vx = pt1 - pt0;
		vx = bm0.vecD(vx);
	}

	// as T-connection
	else if (nType == 1){
		vx = pt0 - bm0.ptCen();
		vx.normalize();
	}

	vy = bm1.vecX().crossProduct(vx);
	vz = vx.crossProduct(vy);
	vxN = bm1.vecD(vx);
	vzN = bm1.vecX().crossProduct(vxN);
	vyN = bm1.vecX();


	pt0 = pt0 + bm1.vecX() * dOffsetH;
	//pt0 = pt0 + vy * dOffsetV;


// get insertion point for parrallel connection
	if (nType == 0){	
		if (!_Map.hasPoint3d("_Pt0")){
			_Pt0 = getPoint(T("Select insertion point"));

			_Map.setPoint3d("_Pt0",_Pt0);
		}
		else{
			_Pt0 = _Map.getPoint3d("_Pt0");
			
		}
		// relocate _Pt0
		_Pt0 = Line(bm0.ptCen(), bm0.vecX()).closestPointTo(_Pt0) + vx * (0.5 * bm0.dD(vx) + U(15));
	}
	else if (nType == 2)
	{
		_Pt0 = _L0.closestPointTo(_L1);	
		Point3d ptX = _L1.closestPointTo(_L0);		
		vxN = ptX-_Pt0;
		vxN.normalize();
		_Pt0 = _Pt0 + bm0.vecD(vxN) * (0.5 * bm0.dD(vxN)+U(15));
		vzN = bm0.vecX();
		vyN = vxN.crossProduct(vzN);
	}
	else
		_Pt0 = pt0; 


	vxN.vis(pt0,2);
	vyN.vis(pt0,20);
	vzN.vis(pt0,40);


// toolings
	Point3d ptDr0, ptDr1;
	ptDr0 = _Pt0- vxN * U(15) - vzN * dOffsetV + vyN * dOffsetH;
	ptDr1 = _Pt0 - vzN * dOffsetV + vyN * dOffsetH;
	ptDr0.vis(3);
	

	Cut ct1;
	if (nType == 1){
		ct1 = Cut(pt0 - vxN * U(15),vxN);
		bm0.addTool (ct1,1);
	}
	//check valid distance
	/*else{
		Point3d ptX = _L1.closestPointTo(_L0);	
		ptX.vis(2);
		double dDist = abs(vx.dotProduct(bm0.ptCen() - bm1.ptCen())) - 0.5 * (bm0.dD(vx) + bm1.dD(vx));
		if (dDist < U(14.99) || dDist > U(15.01)){
			reportNotice("\n\nHINWEIS: Abweichung vom Bausystem");
			reportNotice("\n" + scriptName() + " " + bm0.name("type")+ " " + bm0.posnum() +" / " + bm1.name("type")+ " " +  bm1.posnum());
			reportNotice("\nDer lichte Abstand beträgt " + dDist + "mm");
			reportNotice("\nDie Bearbeitung wird wieder gelöscht!\n");
			//eraseInstance();
			return;
		}
	}*/
	
	if (!vxN.isParallelTo(bm0.vecD(vxN)) && nType == 2)
	{
		eraseInstance();
		return;	
	}


// define square shape
	PLine plShape(vxN);
	double dWW=U(130), dHH = U(100), dRadius = U(20);
	plShape.addVertex(_Pt0 - vyN*0.5*dWW);
	plShape.addVertex(_Pt0 - vyN*0.5*dWW + vzN*(0.5*dHH-dRadius));
	plShape.addVertex(_Pt0 - vyN*(0.5*dWW - dRadius)+ vzN*(0.5*dHH),dRadius,_kCCWise);
	plShape.addVertex(_Pt0 + vyN*(0.5*dWW - dRadius)+ vzN*(0.5*dHH));
	plShape.addVertex(_Pt0 + vyN*0.5*dWW + vzN*(0.5*dHH-dRadius),dRadius,_kCCWise);
	plShape.addVertex(_Pt0 + vyN*0.5*dWW);	
	plShape.addVertex(_Pt0 + vyN*0.5*dWW - vzN*(0.5*dHH-dRadius));	
	plShape.addVertex(_Pt0 + vyN*(0.5*dWW - dRadius)- vzN*(0.5*dHH),dRadius,_kCCWise);	
	plShape.addVertex(_Pt0 - vyN*(0.5*dWW - dRadius)- vzN*(0.5*dHH));	
	plShape.addVertex(_Pt0 - vyN*0.5*dWW - vzN*(0.5*dHH-dRadius),dRadius,_kCCWise);	
	plShape.close();	
	plShape.vis(2);	

// shape
	int nShape = sArShape.find(sShape);
	double dWCenter = U(40), dHCenter =U(40);
	if (nShape > 0)
	{
		dWCenter = U(80);
		dHCenter = U(33);	
	}	
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	
// the body	and the tool
	Body bd;
	House hs1,hs0;
	int nRelief = nArRelief[sArRelief.find(sRelief)];
	
	if (nShape == 0)//round/round
	{	
		bd = Body(ptDr0 ,ptDr0 - vxN * U(8),U(51));
		bd.addPart(Body(ptDr1 ,ptDr1 + vxN * U(8),U(51)));
	
	}
	else if (nShape == 1)//round/eckig
	{	
		bd = Body(ptDr0 ,ptDr0 - vxN * U(8),U(51));	
		plShape.transformBy(ptDr1-_Pt0);
		bd.addPart(Body(plShape, vx*U(8),1));	
		
	
	}
	else if (nShape == 2)//eckig/round
	{	
		plShape.transformBy(ptDr0-_Pt0);
		bd = Body(plShape, -vx*U(8),1);
		bd.addPart(Body(ptDr1 ,ptDr1 + vxN * U(8),U(51)));	
	}
	else if (nShape == 3)//eckig/eckig
	{	
		plShape.transformBy(ptDr1-_Pt0);
		bd = Body(plShape, vx*U(8),1);
		plShape.transformBy(ptDr0-ptDr1);
		bd.addPart(Body(plShape, -vx*U(8),1));	
	}
	
// house
	if (nShape == 1 || nShape ==3)
	{
		hs1 = House(ptDr1,vyN,vzN,vxN,dWW + 2*dGap,dHH+ 2*dGap,U(8),0,0,1);
		hs1.setRoundType(nRelief);
		hs1.setEndType(_kFemaleSide);	
	}		
	if (nShape == 2 || nShape ==3)
	{
		hs0 = House(ptDr0,vyN,vzN,-vxN,dWW+ 2*dGap,dHH+ 2*dGap,U(8),0,0,1);
		hs0.setRoundType(nRelief);
		if (nType ==0)// parallel
			hs0.setEndType(_kFemaleSide);	
		else
			hs0.setEndType(_kFemaleEnd);	
	}	
	bd.addPart(Body(ptDr1 ,vxN, vyN,vzN, U(15),dWCenter,dHCenter,-1,0,0));	
	Drill dr0 (ptDr0 ,ptDr0 - vxN * U(8),U(50.5));
	Drill dr1 (ptDr1 ,ptDr1 + vxN * U(8),U(50.5));

	CoordSys csRot;
	csRot.setToRotation(dAngle, vxN, ptDr0);
	Vector3d vT = vzN;
	vT.transformBy(csRot);


	bd.transformBy( vT * dOffsetBetween * (nNum-1)/2);
	dr0.transformBy( vT * dOffsetBetween * (nNum-1)/2);
	dr1.transformBy( vT  * dOffsetBetween * (nNum-1)/2);		
	
	for (int i = 0; i < nNum; i++)
	{
		dp.draw(bd);
		if (nShape == 0)
		{
			bm0.addTool(dr0);
			bm1.addTool(dr1);		
		}
		else if (nShape == 1)
		{
			bm0.addTool(dr0);
			bm1.addTool(hs1);		
		}
		else if (nShape == 2)
		{
			bm0.addTool(hs0);
			bm1.addTool(dr1);		
		}
		else if (nShape == 3)
		{
			bm0.addTool(hs0);
			bm1.addTool(hs1);		
		}
		bd.transformBy(-vT * dOffsetBetween);
		dr0.transformBy(-vT * dOffsetBetween);
		dr1.transformBy(-vT * dOffsetBetween);		
		hs1.transformBy(-vT * dOffsetBetween);
		hs0.transformBy(-vT * dOffsetBetween);	
	}
	



/*

*/

// make round/eckig and eckig/round the same
	String sShapeCompare = sShape;
	if (sShapeCompare == sArShape[2])
		sShapeCompare = sArShape[1];
	setCompareKey(String (nNum) + sShapeCompare );

	//Hardware( T("Schraube"), T("SSK-Schraube"), T("SSK-Schraube"), U(140), U(10), 4, T("Stahl"), T("Werk"));
	Hardware( T("Schraube"), T("Einhängeschraube"), T("Einhängeschraube"), U(40), U(5), 10, T("Stahl"), T("Werk"));
	Hardware( T("Einhängesystem"), T("Einhängesystem Paar") + " " + sShapeCompare , T("Einhängesystem Paar")+ " " + sShapeCompare , U(""), U(""), 1, T("Stahl"), T("Werk"));




//debug vis
	vx.vis(pt0,1);	
	vy.vis(pt0,3);
	vz.vis(pt0,150);

	pt0.vis(0);
	pt1.vis(1);
	ptDr0.vis(5);
	_Pt0.vis(6);






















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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!E9G6%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!/'<$</R/6
MJ3,I4^Q8!#`$'(-48M6%H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`SZS.L*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`<CLARIIW)<4]RU'*L@]#Z52=S"47$DIDA0`4`%`!0`4`%`!0`4`%`!0
M`4`9]9G6%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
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
F!0`4`%`!0`4`%`!0`'I3`;0`4`%`!0`4`%`!0`4`%`!0`4``_]D%
`




#End
