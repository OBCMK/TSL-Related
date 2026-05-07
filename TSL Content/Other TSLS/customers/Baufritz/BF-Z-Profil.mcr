#Version 8
#BeginDescription
/// Version 2.5   01.06.2010    th@hsbCAD.de
/// - untere Ausblattung bei T-Stößen ergänzt
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary>
/// This tsl creates a custom defined metalpart to join to beams as T-connection
/// or as a parallel connection. for a parallel connection perpendicular alignment beams
/// can be selected as well as user defined insertion points
/// </summary>

/// <insert>
/// To insert this tsl select the beams to be connected
/// </insert>

/// <property name="IntelliSelect">
/// allows the cross selection of all relevant beams and filters out beams which do not
/// make a t-connection in the given range
///</ property >

/// <remark>
/// Baufritz design copyright applies
/// </remark>


/// History
/// erzeugt Z-Profil
/// Version 2.5   01.06.2010    th@hsbCAD.de
/// - untere Ausblattung bei T-Stößen ergänzt
/// Version 2.4   10.03.2010    th@hsbCAD.de
/// - es werden andere kollidierende Stäbe eines Elementes (z.B. Füllhölzer) erkannt und bearbeitet
/// - mit dem Befehl 'Werkzeug integrieren' können auch Bauteile, welche keine Elementzuordnung haben
///   eine zusätzliche Bearbeitung durch das Z-Profil erhalten
/// Version 2.3   08.12.2009    th@hsbCAD.de
/// bugfix: bei einer ungültigen Bauteilauswahl wird die Bearbeitung gelöscht
/// Version 2.2   26.01.2008    th@hsbCAD.de
///    - neue Eigenschaft 'Abstand aus Mitte'
/// Version 2.1   26.01.2008    th@hsbCAD.de
///    - bugfix nicht winklerechte T-Verbindungen
/// Version 2.0   08.10.2008    th@hsbCAD.de
///    - TSL-Typänderung: es ist nun möglich das Z-Profil als parallele Verbindung zu definieren
/// Version 1.9   08.10.2008    th@hsbCAD.de
///    - neue Option Rückschnitt verschiebt alle Bearbeitungen entlang der Achse des Nebenträgers
/// 
/// Version 1.8   15.12.2006    th@hsbCAD.de
///    - Schlitz-Bearbeitung verbessert
/// Version 1.7   15.12.2006    th@hsbCAD.de
///    - die 'Fase' im HT wird nun als Schlitz ausgeführt
/// 
/// 
/// Version 1.6   14.12.2006    th@hsbCAD.de
/// Version 1.6   14.12.2006    th@hsbCAD.de
///    - neue Eigenschaft 'Fase NT' in 'Fase' umbenannt
///    - diese Eigenschaft steuert nun die Fase im NT und HT
/// Version 1.5   14.12.2006    th@hsbCAD.de
///    - neue Eigenschaft 'Fase NT'
/// Version 1.4   06.12.2006    th@hsbCAD.de
///    - HH Bearbeitung 'Blatt gedreht' für Abschrägung im HT geändert
/// Version 1.3   30.11.2006    th@hsbCAD.de
///    - Bemassungspunkte Einzelzeichnung verbessert
///    - Z-Profil oben und unten gebogen
///    - zusätzliches geneigtes Blatt oben, wenn Profil eingelassen wird
/// Version 1.2   29.11.2006    th@hsbCAD.de
///    - Nummerierung verbessert
/// Version 1.1   29.11.2006    th@hsbCAD.de
///    - Planausgabe über BF-Einzelzeichnung wird unterstützt
/// Version 1.0   23.11.2006   th@hsbCAD.de

// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	//PropInt nXX(0, 0, T("Int"));
	//PropDouble dXX(0, 0, T("Double"));
	//PropString sXX(0, "hsbCAD", T("String"));	
	PropDouble dWidth(0,U(70), T("|Width|"));
	PropDouble dHeight(5,U(195), T("|Height|"));
	PropDouble dCutBack(10,0, T("|Cut Back|"));
	PropDouble dHouseTop(1,0,T("|Depth Housing on top|"));
	
	PropDouble dLengthTop(2,U(65), T("|Length top|"));	
	PropDouble dXOffTop(3,U(0), "   " + T("|X-Delta|"));
	dXOffTop.setDescription("Verbreitert die Ausblattung oben in Achsrichtung des Hauptträgers");	
	PropDouble dYOffTop(4,U(0), "   " + T("|Y-Delta|"));
	dXOffTop.setDescription("Verbreitert die Ausblattung oben in senkrecht zur Achsrichtung des Hauptträgers");
	
	PropDouble dLengthBot(6,U(65), T("|Length bottom|"));
	PropDouble dYOffBot(7,U(0), "   " + T("|Y-Delta|") + " ");
	dYOffBot.setDescription("Verbreitert die Ausblattung unten in Achsrichtung des Nebenträgers");	
	PropDouble dSnap(8, U(20),T("IntelliSelect"));
	dSnap.setDescription("Beschreibt den Bereich in welchem eine mögliche T-Verbindung liegen muss.");			
	PropDouble dOffsetCut(9, U(9),"Fase");
	PropDouble dOffsetMiddle(11,0, T("|Offset from Mid|"));
	
	PropString sInfo(2, "", T("|Info|"));	
	PropString sShowPlan(0, sArNY, T("Show plan view information"));	
	PropString sDimStyle(1,_DimStyles,T("|Dimstyle|"));

	PropInt nColor (0,3,T("|Color|"));
	
	double dThickness = U(10);	
	double dRadius = U(18);	
// on insert
	if (_bOnInsert)
	{
		showDialog();	
		PrEntity ssE(T("Select beams"), Beam());
		Beam bm[0],bmPerp[0];
		if (ssE.go()) {
			bm= ssE.beamSet();
			reportMessage (bm.length() + " " + T("beams selected"));
		}	
		

		// declare TSL Props
		TslInst tsl;
		Vector3d vUcsX = _XU;
		Vector3d vUcsY = _YU;
		Beam lstBeams[2];			// T-connection will be always made with 2 beams
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		
	// it's a parallel connection
		Point3d ptPerp[0];
		if (bm.length()==2 && bm[0].vecX().isParallelTo(bm[1].vecX()))
		{	
			mapTsl.setInt("isTConnection",false);			
			dCutBack.set(0);	
			
			// allign to beams
			PrEntity ssE2(T("Select perpendicular beams to align"), Beam());
			if (ssE2.go()) {
				bmPerp= ssE2.beamSet();
			for (int i = 0; i < bmPerp.length(); i++)
				if (!bmPerp[i].vecX().isParallelTo(bm[0].vecX()))
					ptPerp.append(bmPerp[i].ptCen());
			}
			
			// allow user point selection
			while (1) 
			{
				PrPoint ssP("\n" + T("|Select point|")); 
				if (ssP.go()==_kOk)// do the actual query
					ptPerp.append(ssP.value());
				else  // no proper selection
					break; // out of infinite while
			}
	
		}
		else
			mapTsl.setInt("isTConnection",true);
			
		//lstPoints.append(ptYourPoint);
		lstPropInt.append(nColor);
		lstPropDouble.append(dWidth);
		lstPropDouble.append(dHouseTop);		
		lstPropDouble.append(dLengthTop);
		lstPropDouble.append(dXOffTop);
		lstPropDouble.append(dYOffTop);
		lstPropDouble.append(dHeight);
		lstPropDouble.append(dLengthBot);
		lstPropDouble.append(dYOffBot);
		lstPropDouble.append(dSnap);
		lstPropDouble.append(dOffsetCut);
		lstPropDouble.append(dCutBack);
		lstPropDouble.append(dOffsetMiddle);


		lstPropString.append(sShowPlan);									
		lstPropString.append(sDimStyle);	
		lstPropString.append(sInfo);
		
		// fire multiple t connections
		if (mapTsl.getInt("isTConnection"))
			for (int i = 0; i < bm.length(); i++)
			{
				Beam bmFemale[0];
				//T connection
				int bOverWriteExisting = TRUE;	//TRUE=&gt;Overwrite,  FALSE=&gt;Not Overwrite
				double dRange = dSnap;		//ExtendDistanceAllowed, use a property to allow user to control the intelliSelect behaviour
				
				// query all possible t-connections
				bmFemale = bm[i].filterBeamsTConnection(bm,dRange,bOverWriteExisting);
				
				//for each beam that makes contact, insert the local instance of this tsl
				lstBeams[0] = bm[i];
				for (int j = 0; j < bmFemale.length();j++)
				{
					if (bmFemale[j] == bm[i])
						continue;
					lstBeams[1] = bmFemale[j];	
					// create new instance	
					tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstElements, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString,_kModelSpace,mapTsl ); 		
				}// next j	
			}// next i
		else
			for (int i = 0; i < ptPerp.length(); i++)
			{
				lstPoints.setLength(0);
				lstPoints.append(ptPerp[i]);
				tsl.dbCreate(scriptName(), vUcsX,vUcsY,bm, lstElements, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString,_kModelSpace,mapTsl );
			}
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________

// start code here
	dSnap.setReadOnly(TRUE);
	if(dLengthTop <= 0) dLengthTop.set(U(65));
	if(dLengthBot <= 0) dLengthBot.set(U(65));
	if(dWidth <= 0) dWidth.set(U(70));	
	if(dHeight <= 0) dHeight .set(U(120));	

// detect type
	int nIsTConnection = _Map.getInt("isTConnection");

// validate T-connection
	if (_Beam.length()<2)
	{
		eraseInstance();
		return;				
	}

// Beams
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];	
		
// Vectors
	Vector3d vx, vy, vz;
	
// reference point
	Point3d ptRef,ptRefBot ;	
	if (nIsTConnection && !bm0.vecX().isParallelTo(bm1.vecX()))
	{
		vx = bm0.vecX();
		Point3d ptInt = Line(bm0.ptCen(), bm0.vecX()).intersect(Plane(bm1.ptCen(), bm1.vecD(bm0.vecX())),0);
		if (vx.dotProduct(ptInt-bm0.ptCen())<0)
			vx *=-1;
		//
		
		if (bm1.vecX().isParallelTo(_ZW))
			vz = bm1.vecY();
		else
			vz = bm1.vecD(_ZW);	
		vy = vx.crossProduct(-vz);
		_Pt0 = Line(bm0.ptCen()+vy*dOffsetMiddle, vx).intersect(Plane(bm1.ptCen(), bm1.vecD(vx)),-.5*bm1.dD(vx));	
		vx.vis(_Pt0,2);
		ptRef = bm1.ptCen()+ vz * 0.5 * bm1.dD(vz);
		ptRef =  _Pt0 + vz * vz.dotProduct(ptRef-_Pt0) - vz * dHouseTop - vx * dCutBack;	
		
		ptRefBot = bm1.ptCen()- vz * 0.5 * bm1.dD(vz);
		ptRefBot =  _Pt0 - vz * vz.dotProduct(_Pt0 - ptRefBot)- vx * dCutBack;
		vx = bm1.vecD(vx);
	}
	else if (!nIsTConnection && bm0.vecX().isParallelTo(bm1.vecX()))
	{
		Point3d pt1,pt2;
		pt1 = bm0.ptCen();
		pt2 = Line(bm1.ptCen(),bm1.vecX()).closestPointTo(pt1);
		vx = bm0.vecD(pt2-pt1);	vx.normalize();
		vz = bm0.vecX().crossProduct(-vx);
		if (vz.isParallelTo(_ZW))
			vz = _ZW;
		_Pt0 = Line(_Pt0, vx).intersect(Plane(bm0.ptCen(), bm0.vecD(vx)),.5*bm0.dD(vx)+dThickness);	
		_Pt0.vis(2);
			
		ptRef = bm1.ptCen()+ vz * 0.5 * bm1.dD(vz);
		ptRef =  _Pt0 + vz * vz.dotProduct(ptRef-_Pt0) - vz * dHouseTop - vx * dCutBack;		
		ptRefBot = bm1.ptCen()- vz * 0.5 * bm1.dD(vz);
		ptRefBot =  _Pt0 - vz * vz.dotProduct(_Pt0 - ptRefBot)- vx * dCutBack;
	}
	else
	{
		eraseInstance();
		return;	
	}

	vy = vz.crossProduct(vx);
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);

// reference point
	ptRef.vis(2);
	ptRefBot.vis(20);
		

	Point3d ptRefCut = ptRef - vz *(dHeight-dRadius)- vx * dThickness;
	Point3d ptRefCutTop = ptRef - vz * dRadius;
	ptRefCut.vis(2);
	ptRefCutTop .vis(2);

// Display
	Display dp(253);

	// Pline
	PLine plBd(vy);
	plBd.addVertex(ptRef - vz *(dHeight-dRadius)- vx * dThickness);		
	plBd.addVertex(ptRef - vz *dHeight - vx * (dThickness+dRadius),0.5);	
	plBd.addVertex(ptRef - vz *dHeight - vx * (dLengthBot + dThickness));
	plBd.addVertex(ptRef - vz *(dHeight+dThickness) - vx * (dLengthBot + dThickness));	
	plBd.addVertex(ptRef - vz *(dHeight+dThickness) - vx * (dThickness+dRadius));				
	plBd.addVertex(ptRef - vz *(dHeight-dRadius),-0.5);

	plBd.addVertex(ptRef - vz * dRadius);	
	plBd.addVertex(ptRef + vx * dRadius,0.5);	
	plBd.addVertex(ptRef + vx * (dLengthTop ));			
	plBd.addVertex(ptRef + vz *(dThickness)+ vx * (dLengthTop ));	
	plBd.addVertex(ptRef + vx * (dRadius) + vz *(dThickness));			
	plBd.addVertex(ptRef + vz *(-dRadius)- vx * (dThickness),-0.5);
	
	plBd.close();
	plBd.vis(6);
	Body bd(plBd,vy*dWidth,0);
	dp.draw(bd);

// collect beams which belong to potential elements
	Beam bmAllOtherMales[0];
	if (bm0.element().bIsValid())
		bmAllOtherMales.append(bm0.element().beam());	
	if (bm1.element().bIsValid())
		bmAllOtherMales.append(bm1.element().beam());	

	for (int i=2;i<_Beam.length();i++)
		bmAllOtherMales.append(_Beam[i]);		
				
// collect other males which intersect with the profile
	Beam bmOtherMales[0];
	for(int i=0;i<bmAllOtherMales.length();i++)
	{
		if (bmAllOtherMales[i].envelopeBody().hasIntersection(bd) && bmAllOtherMales[i]!=bm0)
		{
			//bmAllOtherMales[i].envelopeBody().vis(2);
			bmOtherMales.append(bmAllOtherMales[i]);
		}
	}
	
// the tools on male beam
	// cuts
	Cut ct0, ct1;
	ct0 = Cut(ptRefCut,vx);
	ct1 = Cut(ptRefCut - vz * (dRadius-dOffsetCut),vx-vz);	
	bm0.addTool(ct0,1);
	if (nIsTConnection  && vz.dotProduct(ptRefCut-ptRefBot)>0)
		bm0.addTool(ct1,0);


// declare tools
	BeamCut bc(ptRefCut - vz *dRadius, vy, vx, vz, U(10000), dLengthBot+dYOffBot, bm0.dD(vz),0,-1,-1);
	bc.cuttingBody().vis(5);
	
	BeamCut bcBot(ptRef-vz*dHeight-vx*(dThickness+dRadius), vx+vz, vy, vx-vz, U(300), dWidth, U(2000),0,0,1);
	bcBot.cuttingBody().vis(1);
		
	Point3d pt1,pt2;
	pt1 = ptRef-vz*dHeight-vx*(dLengthBot+dThickness);
	pt2 = bm0.ptCen()-vz*.5*bm0.dD(vz);
	pt1.vis(6);
	double dHouseBot = vz.dotProduct(pt1-pt2);
	House hs(pt1, vx, vy, vz, dLengthBot + dYOffTop, dWidth + dXOffTop,bm0.dD(vz),1,0,-1);
	hs.setEndType(_kFemaleSide);
	hs.setRoundType(_kReliefSmall);
	hs.cuttingBody().vis(3);	

	House hsTop(ptRef, vx, vy, -vz, dLengthTop + dYOffTop, dWidth + dXOffTop,dHouseTop,1,0,-1);
	hsTop.setEndType(_kFemaleSide);
	hsTop.setRoundType(_kReliefSmall);	
	
	Slot slTop(ptRefBot + vz * bm1.dD(vz), vy, vx, -vz,dWidth,dOffsetCut ,dOffsetCut + dThickness,0,1,1);
	slTop.cuttingBody().vis(3);
					
	// beamcut bottom
	if (nIsTConnection)// Version 2.5  && vz.dotProduct(ptRefCut-ptRefBot)>dRadius)
	{
		bm0.addTool(bc);
		bm0.addTool(bcBot);

	}
	// beamcut bottom on parallel
	if (!nIsTConnection)
	{
		bm0.addTool(hs);	
		bm0.addTool(bcBot);		
	}
// the tools on female beam
	if (dHouseTop>0)
	{
		bm1.addTool(hsTop);		
		bm1.addTool(slTop);							
	}
	
// tool others	
	for(int i=0;i<bmOtherMales.length();i++)
	{
	// tool non parallel
		if (bmOtherMales[i].vecX().isParallelTo(vy))
		{
			bmOtherMales[i].addTool(hs);
			bmOtherMales[i].addTool(bcBot);
		}
		else
		{
			bmOtherMales[i].addTool(bc);		
		}		
	}
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(253);	
	int bShowPlan = sArNY.find(sShowPlan);

// format string
	String sDesc, sTmp;
	sDesc = "Z-Profil";
	sTmp.formatUnit(dHeight, 2,0);
	sDesc = sDesc + " " + sTmp;	
	sTmp.formatUnit(dWidth, 2,0);
	sDesc = sDesc + "/" + sTmp;
	sTmp.formatUnit(dThickness, 2,0);	
	sDesc = sDesc + "/" + sTmp;

		
// draw information with a box and a guideline in plan view
	// requires declarations of
	//    String sDimStyle; // the dimstyle
	//    String sDesc; 	// the text to be displayed
	//    int nColor; 		// the text color be displayed	
	//		bShowPlan;			// flag if info to be shown
	// if multiple grip points are in use change index of _PtG[...]
	if (bShowPlan)
	{
		Display dpPlan(nColor);
		dpPlan.dimStyle(sDimStyle);
		dpPlan.addViewDirection(_ZW);
		if (_PtG.length() < 1)
			_PtG.append(_Pt0 + (_YW + _XW) * U(300));
		dpPlan.draw(sDesc,_PtG[0],  _XW, _YW, 1, 0, _kDevice);
		
		PLine plBox;
		double dBoxLength, dBoxHeight;
		dBoxLength = dpPlan.textLengthForStyle(sDesc,sDimStyle) * 1.2;
		dBoxHeight= dpPlan.textHeightForStyle(sDesc,sDimStyle) * 1.2;		
		plBox.createRectangle(LineSeg (_PtG[0] - (_XW * 0.1 * dBoxLength + _YW * dBoxHeight), _PtG[0] + (_XW  * dBoxLength/1.2*1.1 +_YW * dBoxHeight)), _XW, _YW);
		PLine plGuide(_Pt0, plBox.closestPointTo(_Pt0));
		dpPlan.draw(plBox);
		dpPlan.draw(plGuide);		
	}	
	
// collect Points to dim
	Point3d  ptDimTop[0], ptDimSide[0], ptDimFront[0];
	ptDimSide.append(ptRef + vy * 0.5 * dWidth - vz * (dHeight+dThickness)- vx * (dLengthBot+dThickness));	
	ptDimSide.append(ptRef + vy * 0.5 * dWidth + vz * dThickness + vx * dLengthTop);	
	ptDimSide.append(ptRef - vy * 0.5 * dWidth);
	ptDimSide.append(ptRef - vy * 0.5 * dWidth - vx * dThickness);
	ptDimSide.append(ptRef - vy * 0.5 * dWidth - vz * dHeight);

				
	ptDimTop.append(ptRef - vx * (dThickness + dLengthBot));	
	ptDimTop.append(ptRef - vx * (dThickness));	
	ptDimTop.append(ptRef);			
	ptDimTop.append(ptRef + vx * dLengthTop);
	
	ptDimFront.append(ptRef - vz * dHeight);		
	ptDimFront.append(ptRef - vz * (dHeight+dThickness));			
	ptDimFront.append(ptRef);				
	ptDimFront.append(ptRef + vz * dThickness);		
	
	for(int i = 0; i < ptDimSide.length(); i++)
		ptDimSide[i].vis(3);	
// write to map
	Map mapShop;
	mapShop.setVector3d("vx", vx);
	mapShop.setVector3d("vy", vy);
	mapShop.setVector3d("vz", vz);	
	mapShop.setPoint3d("ptOrg", ptRef + vz * dThickness);	
	mapShop.setString("desc0", sDesc);			
	mapShop.setString("desc1", sInfo);
	mapShop.setPoint3dArray("ptSide", ptDimSide);
	mapShop.setPoint3dArray("ptFront", ptDimSide);
	mapShop.setPoint3dArray("ptTop", ptDimSide);	
	_Map.setMap("TslShop", mapShop);
	
// compareKey
	String sCompare = sDesc + sInfo + String(dLengthTop) +"_"+ String(dLengthBot) + "_"+String(dThickness)+"_"+String(dWidth)+"_"+String(dHeight);
	setCompareKey(sCompare);	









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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!:R-0H`*`"@04#"@`H`*`%
MH`,T`%`A&16'(IIM":('MR.5/X5:D2T0E2IP1BF(2@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"_61H%`Q
M*`"@`H`*!!0`4#"@`H`6@`S0`4"`J&'(S33L#5R![<?PG%4I$N)"R,O451(V
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`O\'VK.YI8.118+A2`*!A0`E`!0`4""@`H&%`!0`4`+F@`H$!`/6G<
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
;H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``/_9
`










#End
