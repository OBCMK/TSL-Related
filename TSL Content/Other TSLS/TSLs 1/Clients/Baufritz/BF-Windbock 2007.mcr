#Version 8
#BeginDescription
/// Version 1.3   19.01.2009   th@hsbCAD.de
/// verbinden von Stürzen verschiedener Windböcke über Kontextbefehle möglich
/// neue Eigenschaft 'Höhe' wird beim Einfürgen generiert
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt einen Windbock mit schweren Winkeln
/// </summary>

/// <insert>
/// To insert this tsl pick two studs of an Element
/// </insert>

/// <property Höhe Lang=de>
/// Die Höhe oben wird vom Kopfrahmen abgeleitet. Nachfolgend kann diese Höhe editiert werden, eine
/// Abhängigkeit vom Kopfrahmen ist nicht erforderlich.
/// </property>

/// <command name="Sturz strecken an/aus">
/// Wechselt zwischen einer von den Ständer abhängigen Sturzlänge und frei editierbarer Länge
/// ist diese Option deaktiviert, so können Stürze verschiedener Windböcke miteinander verbunden werden
/// </command>

/// <command name="Sturz verbinden">
/// Diese Option verbindet einen Sturz mit dieser Instanz des Windbockes. Werden zwei Stürze miteinander verbunden,
/// so muß ein Sturz mit dem Windbock verbunden werden.
/// </command>

/// <remark>
/// Baufritz design copyright applies
/// </remark>

/// <version  value=”1.3” date=”19january09”></version>

/// History DE
/// Version 1.3   19.01.2009   th@hsbCAD.de
/// verbinden von Stürzen verschiedener Windböcke über Kontextbefehle möglich
/// neue Eigenschaft 'Höhe' wird beim Einfürgen generiert
/// Version 1.2   31.03.2008   th@hsbCAD.de
///    - Ungenauigkeiten der Ständerpositionen werden toleriert
/// Version 1.1   06.02.2007   th@hsbCAD.de
///    - Sperrfläche nur in Zone 1
/// Version 1.0   05.02.2007   th@hsbCAD.de
/// erzeugt einen Windbock mit schweren Winkeln

// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	//PropInt nXX(0, 0, T("Int"));
	PropDouble dMillDepth(0, U(12), T("|Depth bottom mill|"));
	PropDouble dMillLength(1, U(250), T("|Length bottom mill|"));	
	PropDouble dMillLengthPlate(2, U(120), T("|Length bottom mill plate|"));
	PropDouble dMillLengthHeader(8, U(300), T("|Length bottom mill header|"));
	PropDouble dDrillDepth(3, U(30), T("|Depth drill|"));
	PropDouble dDrillDiam(4, U(40), T("|Diameter drill|"));		
	PropDouble dDrillOff(5, U(40), T("|Offset drill|"));		
	PropDouble dDrillOffPlate(6, U(20), T("|Offset drill plate|"));		
	PropDouble dHeightHeader(7, U(180), T("|Height of header|"));			

	//PropString sXX(0, "hsbCAD", T("String"));	
	
// on insert
	if (_bOnInsert)
	{
		showDialog();	
		Beam ssBm[0];
		PrEntity ssE("Windbockständer wählen", Beam());
  		if (ssE.go())
    		ssBm= ssE.beamSet();
   
  		_Pt0 = (ssBm[0].ptCen() + ssBm[1].ptCen())/2;

		if (ssBm.length() != 2)
		{
			eraseInstance();
			return;
		}
		else
		{
			_Map.setEntity("bm0", ssBm[0]);	
			_Map.setEntity("bm1", ssBm[1]);	
		}
		
		Element el = ssBm[0].element();
		if (!el.bIsValid())
		{
			eraseInstance();
			return;
		}
		_Element.append(el);
		_Map.setInt("autoStretch",2);				
		return;
		
	}	
//end on insert________________________________________________________________________________

	PropDouble dTopHeight(9, 0, T("|Top Height|"));	
	
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element elTmp = _Element[0];
	ElementWallSF el = (ElementWallSF) elTmp;
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();	
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'E');	

// add triggers
	String sTrigger[] = {T("Add beam"), T("stretch header (on/off)"),T("|Link Header|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
		

// trigger1: 
	int bAddStatic = false;
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		int nActiveStretch = _kStretchOnToolChange;
		if (_Map.hasInt("autoStretch"))
			nActiveStretch = _Map.getInt("autoStretch");
		if (nActiveStretch == _kStretchOnToolChange)
		{
			_Map.setInt("autoStretch",_kStretchNot);
			bAddStatic = true;
		}
		else
			_Map.setInt("autoStretch",_kStretchOnToolChange);		
		}
		
// get and order studs
	Entity ent;
	Beam bm[0];	
	if (_Map.hasEntity("bm0") && _Map.hasEntity("bm1"))
	{
		ent = _Map.getEntity("bm0");
		bm.append((Beam)ent);	
		ent = _Map.getEntity("bm1");
		bm.append((Beam)ent);	
	}
	else
	{
		eraseInstance();
		return;
	}
	bm = vx.filterBeamsPerpendicularSort(bm);
	
	Point3d pt1 = bm[0].ptCen(); pt1.vis(0);
	Point3d pt2 = bm[1].ptCen(); pt2.vis(1);

	
// collect beams on dbcreate
	if (_bOnDbCreated)
	{
		Beam bmAll[0];
		bmAll= el.beam();
	
	// find railings
		Beam bmRail1[0],bmRail2[0];
		bmRail1 = bm[0].filterBeamsTConnection(bmAll, U(10), TRUE);
		bmRail1 = vy.filterBeamsPerpendicularSort(bmRail1);
		if (bmRail1.length() > 1)
		{		
			_Map.setEntity("bmBot1", bmRail1[0]);
			_Map.setEntity("bmTop1", bmRail1[1]);
		}		
	
		bmRail2 = bm[1].filterBeamsTConnection(bmAll, U(10), TRUE);	
		bmRail2 = vy.filterBeamsPerpendicularSort(bmRail2);
		if (bmRail2.length() > 1)
		{
			_Map.setEntity("bmBot2", bmRail2[0]);
			_Map.setEntity("bmTop2", bmRail2[1]);		
		}
		
		if (bmRail1.length()>1)
		{
			Point3d ptHead = (pt1+pt2)/2;
			ptHead.setZ(bmRail1[1].ptCen().Z() - 0.5 * bmRail1[1].dD(vy));
			ptHead = ptHead - vz * vz.dotProduct(ptHead -ptOrg);
			dTopHeight.set(ptHead.Z());
			Beam bmHeader;
			bmHeader.dbCreate(ptHead, vx, vy,vz, vx.dotProduct(pt2-pt1) + 0.5 * (bm[0].dD(vx) + bm[1].dD(vx)), dHeightHeader, el.dBeamWidth(), 0,-1,-1);
			bmHeader.assignToElementGroup(el, TRUE, 0, 'Z');
			bmHeader.setColor(32);
			_Map.setEntity("bmHead",bmHeader);
			bm[0].stretchDynamicTo(bmHeader);	
			bm[1].stretchDynamicTo(bmHeader);	
		}
		
		// find all intermediate beams
		bmAll = vx.filterBeamsPerpendicularSort(bmAll);
		for (int b = 0; b <bmAll.length(); b++)
		{
			double dDist1 = vx.dotProduct(bmAll[b].ptCen() - pt1);
			double dDist2 = vx.dotProduct(pt2 - bmAll[b].ptCen());
			if (dDist1 > 0 && dDist2 > 0)
			{
				int nCnt;
				for (int i = 0; i < _Map.length();i++)
				{
					if (_Map.hasEntity("bmInter"+i))
					nCnt++;	
				}
				_Map.setEntity("bmInter"+nCnt, bmAll[b]);
			}		
		}// next i
	}
// end dbcreated___________________________




	Beam bmBot[0], bmTop[0], bmInter[0], bmHead;
	if (_Map.hasEntity("bmBot1"))
	{
		ent = _Map.getEntity("bmBot1");
		bmBot.append((Beam)ent);	
	}
	if (_Map.hasEntity("bmBot2"))
	{
		ent = _Map.getEntity("bmBot2");
		bmBot.append((Beam)ent);	
	}
	if (_Map.hasEntity("bmTop1"))
	{
		ent = _Map.getEntity("bmTop1");
		bmTop.append((Beam)ent);	
	}
	if (_Map.hasEntity("bmTop1"))
	{
		ent = _Map.getEntity("bmTop2");
		bmTop.append((Beam)ent);		
	}	
	

	if (bmBot.length()<2 || bmTop.length() < 2)
	{
		reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("Requires contact between sected studs and the bottom and top plate") + "\n" + 
		T("Tool will be deleted") + "\n" + 
		"*****************************************************************");
		eraseInstance();
		return;
	}

	
	
// declare plane at bottom and top plate	
	Point3d ptX[4];
	ptX[0] = Line(pt1, vy).intersect(Plane(bmBot[0].ptCen(), vy), 0.5 * bmBot[0].dD(vy));
	ptX[1] = Line(pt2, vy).intersect(Plane(bmBot[1].ptCen(), vy), 0.5 * bmBot[1].dD(vy));
	ptX[2] = Line(pt1, vy).intersect(Plane(ptOrg + vy * dTopHeight, vy), 0);
	ptX[3] = Line(pt2, vy).intersect(Plane(ptOrg + vy * dTopHeight, vy), 0);	
	//ptX[2] = Line(pt1, vy).intersect(Plane(bmTop[0].ptCen(), vy), -0.5 * bmTop[0].dD(vy));
	//ptX[3] = Line(pt2, vy).intersect(Plane(bmTop[1].ptCen(), vy), -0.5 * bmTop[1].dD(vy));	
	for (int i = 0; i < ptX.length(); i++)
	{
		ptX[i] = ptX[i] - vz * vz.dotProduct(ptX[i]-ptOrg);
		ptX[i].vis(i);
	
	}
	
// collect intermediate beams from map
	for (int i = 0; i < _Map.length();i++)
	{
		if (_Map.hasEntity("bmInter"+i))
		{
			ent = _Map.getEntity("bmInter"+i);
			Beam bmTmp = (Beam)ent;
			if(bmInter.find(bmTmp) < 0)
				bmInter.append(bmTmp);
		}	
	}

// stretch behaviour
	int nStretch = 2;
	if (_Map.hasInt("autoStretch"))
		nStretch = _Map.getInt("autoStretch");
		
// declare header
	Beam bmHeader;
	
	
// trigger2: link header 
	if (_bOnRecalc && _kExecuteKey==sTrigger[2]) 
	{
		_Map.setEntity("bmHead",getBeam() );	
	}
	
// stretch header		
	if(_Map.hasEntity("bmHead"))
	{
		ent = _Map.getEntity("bmHead");
		bmHeader = (Beam)ent;
		Cut ct1(pt1 - vx * 0.5 * bm[0].dD(vx),-vx);	
		Cut ct2(pt2 + vx * 0.5 * bm[0].dD(vx),vx);
		if(nStretch == 2)
		{	
			bmHeader.addTool(ct1,nStretch );
			bmHeader.addTool(ct2,nStretch );
		}
		else if(bAddStatic)
		{
			bmHeader.addToolStatic(ct1,1);
			bmHeader.addToolStatic(ct2,1);			
		}
		BeamCut bc(ptX[2] - vx * 0.5 * bm[0].dD(vx), vx, vy, vz, dMillLengthHeader, bmHeader.dD(vx)*3, dMillDepth,1,-1,-1);	
		bmHeader.addTool(bc);	
		BeamCut bc2(ptX[3] + vx * 0.5 * bm[0].dD(vx), vx, vy, vz, dMillLengthHeader, bmHeader.dD(vx)*3, dMillDepth,-1,-1,-1);	
		bmHeader.addTool(bc2);		
		
		// stretch potential intermediate beams
		if (_bOnDbCreated)
		{
			for (int i = 0; i < bmInter.length();i++)	
				bmInter[i].stretchDynamicTo(bmHeader);	
		}
			
	}	


// trigger0: add beam
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		Beam bmAdd = getBeam();
		int nCnt;
		for (int i = 0; i < _Map.length();i++)
		{
			if (_Map.hasEntity("bmInter"+i))
				nCnt++;	
		}
		_Map.setEntity("bmInter"+nCnt, bmAdd);
		bmInter.append(bmAdd);
		if (bmHeader.bIsValid())
			bmAdd.stretchDynamicTo(bmHeader);

	}
		
	
// Display
	Display dp(3);
	dp.elemZone(el,0,'I');
	
// dim cross pline
	PLine plCr(vz);
	plCr.addVertex(_Pt0);	
	plCr.addVertex(_Pt0 +  (vx+vy) * U(5));
	plCr.addVertex(_Pt0 - (vx+vy) * U(5));
	plCr.addVertex(_Pt0);
	plCr.addVertex(_Pt0 + (vx-vy) * U(5));			
	plCr.addVertex(_Pt0 - (vx-vy) * U(5));	

// Beamcut bottom
	for (int i = 0; i < bm.length(); i++)
	{
		BeamCut bc(ptX[i], vy, vx, vz, dMillLength*2, bm[i].dD(vx)*2, dMillDepth*2,0,0,0);	
		bm[i].addTool(bc);
	bc.cuttingBody().vis(5);	
		BeamCut bcBot(ptX[i], vx, vy, vz, dMillLengthPlate, bmBot[i].dD(vy)*3, dMillDepth*2,0,-1,0);	
		bmBot[i].addTool(bcBot);
	bcBot.cuttingBody().vis(6);
		Drill dr(ptX[i] + vy * dDrillOff + vz*U(10), ptX[i] + vy * dDrillOff - vz * dDrillDepth, dDrillDiam/2);
		bm[i].addTool(dr);
		plCr.transformBy(ptX[i] + vy * dDrillOff - plCr.coordSys().ptOrg());
		dp.draw(plCr);
		Drill drPlate(ptX[i] - vy * dDrillOffPlate+ vz*U(10), ptX[i] - vy * dDrillOffPlate- vz * dDrillDepth, dDrillDiam/2);
		bmBot[i].addTool(drPlate);
		plCr.transformBy(ptX[i] - vy * dDrillOffPlate - plCr.coordSys().ptOrg());
		dp.draw(plCr);
		bmBot[i].ptCen().vis(i);
		//BeamCut bcTop(ptX[i], vy, vx, vz, dMillLength, bm[i].dD(vx)*2, dMillDepth,1,0,-1);	
		//bm[i].addTool(bcBot);
	}
	
	


// pline display
	Point3d ptTop= ptX[2] - vx * 0.5 * bm[0].dD(vx);
	Point3d ptStrap2= ptX[1] + vy * dDrillOff;		
	Vector3d vxStrap = (ptTop+ vx * U(111) )- ptStrap2;
	vxStrap.normalize();
	Vector3d vyStrap = vz.crossProduct(vxStrap);
	vyStrap.vis(ptStrap2,2);
	Point3d ptStrap1 = ptTop + vx * U(212.4458) - vy * U(223.5884);
	// draw cross
	plCr.transformBy(ptStrap1 - plCr.coordSys().ptOrg());
	dp.draw(plCr);
		
	PLine pl1(vz);
	pl1.addVertex(ptStrap2 - vyStrap * U(25) - vxStrap * U(25));
	pl1.addVertex(ptStrap2 + vyStrap * U(25) - vxStrap * U(25));
	pl1.addVertex(ptStrap1 + vyStrap * U(25) + vxStrap * U(25));	
	pl1.addVertex(ptStrap1 - vyStrap * U(25) + vxStrap * U(25));
	pl1.close();		
	dp.draw(pl1);

// fixing plate
	PLine pl3(vz);
	pl3.addVertex(ptTop);
	pl3.addVertex(ptTop + vx * U(134.1641));
	pl3.addVertex(ptTop + vx * U(277.2971)- vy * U(286.2043));
	pl3.addVertex(ptTop + vx * U(143.1331) - vy * U(286.2043));	

	pl3.close();
	dp.draw(pl3);			


	
	ptTop= ptX[3] + vx * 0.5 * bm[1].dD(vx);
	ptStrap2= ptX[0] + vy * dDrillOff;		
	vxStrap = (ptTop - vx * U(111) )- ptStrap2;
	vxStrap.normalize();
	vyStrap = vz.crossProduct(vxStrap);
	vyStrap.vis(ptStrap2,2);
	ptStrap1 = ptTop - vx * U(212.4458) - vy * U(223.5884);
	// draw cross
	plCr.transformBy(ptStrap1 - plCr.coordSys().ptOrg());
	dp.draw(plCr);

	PLine pl2(vz);
	pl2.addVertex(ptStrap2 - vyStrap * U(25) - vxStrap * U(25));
	pl2.addVertex(ptStrap2 + vyStrap * U(25) - vxStrap * U(25));
	pl2.addVertex(ptStrap1 + vyStrap * U(25) + vxStrap * U(25));	
	pl2.addVertex(ptStrap1 - vyStrap * U(25) + vxStrap * U(25));
	pl2.close();		
	dp.draw(pl2);	
	
	PLine pl4(vz);
	pl4.addVertex(ptTop);
	pl4.addVertex(ptTop - vx * U(134.1641));
	pl4.addVertex(ptTop - vx * U(277.2971)- vy * U(286.2043));
	pl4.addVertex(ptTop - vx * U(143.1331) - vy * U(286.2043));	
	pl4.close();
	dp.draw(pl4);	
	
// nonail
	PlaneProfile pp(pl1);
	pp.unionWith(PlaneProfile(pl2));
	pp.unionWith(PlaneProfile(pl3));
	pp.unionWith(PlaneProfile(pl4));
	pp.shrink(-U(50));
	pp.vis(1);	
	
	PLine plNN[0];
	plNN = pp.allRings();
	int bIsOp[0];
	bIsOp = pp.ringIsOpening();
	
	for (int i = 0; i < plNN.length(); i++)
	{
		if (!bIsOp[i])
		{
			//nonail in zone 1
			ElemNoNail elemNN(1, plNN[i]);
			el.addTool(elemNN);	
			/*remove comment for nonail in every zone
			for (int j = 0; j < 6; j++)	
				if (el.zone(j+1).dH() > 0)
				{
					ElemNoNail elemNN(j+1, plNN[i]);
					el.addTool(elemNN);		
				}*/
		}		
	}	
	
// mill intermediate beams
	for (int i = 0; i < bmInter.length() ; i++)
	{
		
		bmInter[i].ptCen().vis(i);
		PlaneProfile ppShadow = bmInter[i].envelopeBody().shadowProfile(Plane(ptOrg,vz));
		ppShadow.vis(91);
		PlaneProfile ppStrap(pl1);
		
		for (int p = 0; p < 2; p++)
		{
			ppStrap.intersectWith(ppShadow);
			ppStrap.shrink(U(-20));
			PLine plInter[0];
			plInter= ppStrap.allRings();
			int bIsOp[0];
			bIsOp = ppStrap.ringIsOpening();
	
			for (int k = 0; k < plInter.length(); k++)
			{
				if (!bIsOp[k])
				{
					Vector3d vxBm = bmInter[i].vecX();
					Vector3d vyBm = vz.crossProduct(vxBm);
					ppStrap = PlaneProfile(plInter[k]);
					LineSeg ls = ppStrap.extentInDir(vyBm);
					ls.vis(2);
					double dBcL;
					// dynamic length
					//dBcL = abs(vxBm.dotProduct(ls.ptStart() - ls.ptEnd()));
					dBcL = U(500);
					double dBcW = 2 * bmInter[i].dD(vyBm);
					if (dBcL > 0 & dBcW > 0 && dMillDepth > 0)
					{
						BeamCut bcInter(ls.ptMid(), vxBm, vyBm, vz, dBcL, dBcW, dMillDepth*2, 0,0,0);	
						bcInter.cuttingBody().vis(222);
						bmInter[i].addTool(bcInter);
					}
				}
			}// next k

			ppStrap = PlaneProfile (pl2);	
		}// next p
		
	}// next i	
	
	
	
// show txt
	if (bmBot.length() >0 && bmTop.length() >0)
	{
		Point3d ptTxt = _Pt0 - vy * (vy.dotProduct(_Pt0 -bmBot[0].ptCen()) + U(200));
		if (_PtG.length() < 1)
			_PtG.append(ptTxt );
		dp.draw("Windbock mit schweren Winkeln",_PtG[0],vx, vy, 0,1);		
		ptTxt = _Pt0 - vy * (vy.dotProduct(_Pt0 -bmTop[0].ptCen()) - U(200));
		if (_PtG.length() < 2)
			_PtG.append(ptTxt );
		dp.draw("Kopfrahmen + FH verschrauben",_PtG[1],vx, vy, 0,1);			
	}
	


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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`"CDX%`!
M@XSVH`2@`H`4*2,@<4KBNA*8PH`7'&:`$H`*`"@`H`*`"@!0,G`ZF@!2I'I^
M=*XKB8//M3&)0`4`%`!0`4`%`"XXS0`E`!0`4`*!GI0`E`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`Y/OK]12>PGL*V"!CA1U'I20EH.8<-E0%['%"
M$F#`Y8%0%QUQ23!/S&L1L7CGZU2W&MP)"@84'(YS2"S8JC*C@8/4T-B;$SM0
M<`G)ZT;L=KL<=JY^4'FC5BU8`#)P.>.@S]:0-O\`,3*Y8[>G:GJ/4:W(!XR1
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
IH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H``_]D*
`



#End
