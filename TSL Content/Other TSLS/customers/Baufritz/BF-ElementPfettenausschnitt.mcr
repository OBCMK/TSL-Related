#Version 7
#BeginDescription
erzeugt einen Pfettenausschnitt zwischen Pfette und Element
benötigt hsbSägelinie in der Zeichnung
Version 1.0   14.12.2006   th@hsbCAD.,de
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords roof element, birdsmouth
#BeginContents
// // ########################################################################
// Script			:  BF-ElementPfettenausschnitt
// Description	:  creates cut out in sheeting zone 1, requires satellite 'hsbSägelinie'
// Author		: th@hsbCAD.de
// Date			: 14.12.06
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
	String sArNY[] = { T("No"), T("Yes")};
	
	PropDouble dHor(0,U(15),"horizontaler Abstand");
	PropDouble dVer(1,U(15),"vertikaler Abstand");
	PropDouble dLen(2,U(0),"longitudinaler Abstand");	
	
	PropString sHatchPattern(0,_HatchPatterns,T("|Hatch pattern|"));
	PropDouble dHatchScale(1,U(30),T("|Scale|"));	

// on insert
	if (_bOnInsert){
		showDialog();
		
		Beam bm[0];
		PrEntity ssBm(T("Select a set of plates"), Beam());
  		if (ssBm.go())
    		bm = ssBm.beamSet();
	
		// selection of element		
		PrEntity ssEl(T("Select Element"), ElementRoof());
		Element el[0];
  		if (ssEl.go())
    		el = ssEl.elementSet();

		// declare TSL Props
		TslInst tsl;
		Vector3d vUcsX = _XU;
		Vector3d vUcsY = _YU;
		Beam lstBeams[1];			// tool will always be linked to one bm and one el
		Element lstEnts[1];			// tool will always be linked to one bm and one el
		Point3d lstPoints[1];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
					
		lstPropDouble.append(dHor);
		lstPropDouble.append(dVer);					
		lstPropDouble.append(dLen);

		for (int e = 0; e < el.length(); e++)
		{
			for (int b = 0; b < bm.length(); b++)
			{
				// check if beam is inside element contour
				Vector3d vx, vy, vz;
				vx = el[e].vecX();
				vy = el[e].vecY();
				vz = el[e].vecZ();	
				Point3d ptOrg = el[e].ptOrg();							
				
				PlaneProfile ppBm = bm[b].envelopeBody().shadowProfile(Plane(ptOrg, vz));
				PlaneProfile ppEl = PlaneProfile(el[e].plEnvelope());
				LineSeg ls = ppEl.extentInDir(vx);

				ppEl.intersectWith(ppBm);
				
				// create new instance
				if (ppEl.area() > U(10))
				{
					lstEnts[0] = el[e];
					lstBeams[0] = bm[b];
					lstPoints[0] = ls.ptMid();
					tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstEnts, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString ); 
				}
			}//next b		
		}//next e

		eraseInstance();
		return;
	}
	// end on insert______________________________________________________________________________



	
// declare standards
	if (_Element.length() < 1 || _Beam.length() < 1)
	{
		reportNotice("\nerase");
		eraseInstance();
		return;
	}
	
//define beamcut for sheetings
	Beam bm = _Beam[0];

	Element el = _Element[0];
	CoordSys cs;
	Point3d ptOrg;
		
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();	
	_Pt0 = ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);
		
	Vector3d vxN, vyN, vzN;
	vxN = vx;
	vzN = _ZW;
	vyN = vy.crossProduct(vzN).crossProduct(-vzN);
	vxN.vis(bm.ptCen(),11);
	vyN.vis(bm.ptCen(),91);
	vzN.vis(bm.ptCen(),151);
	
		
// plane under zone -1
	Plane pn(el.zone(-1).ptOrg() - vz * el.zone(-1).dH(), -vz);
	Point3d pt1 = Line(bm.ptCen()-  bm.vecD(vyN) * (0.5 * bm.dD(vyN)+dHor), vzN).intersect(pn,0);
	pt1.vis(2);
	Point3d pt2 = Line(bm.ptCen() + bm.vecD(vzN) * (0.5 * bm.dD(vzN)+dVer), vyN).intersect(pn,0);
	pt2.vis(2);
	double dY = vy.dotProduct(pt2-pt1);
	PLine pl(vz);
	pl.createRectangle(LineSeg((pt1+pt2)/2 - vx * (0.5 * bm.dL() + dLen) - vy * 0.5 * dY,
									(pt1+pt2)/2 + vx * (0.5 * bm.dL() + dLen) + vy * 0.5 * dY),  vx,vy);
	pl.vis(2);
	
	PlaneProfile ppEl = PlaneProfile(el.plEnvelope(el.zone(-1).ptOrg() - vz * el.zone(-1).dH()));
	ppEl.intersectWith(PlaneProfile(pl));
	
// generate sawlines
	// declare TSL Props
	TslInst tsl;
	Vector3d vUcsX = vx;
	Vector3d vUcsY = vy;
	Beam lstBeams[0];
	Element lstEnts[1];			// tool will always be linked to one el
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstEnts[0] = el;
	
	lstPropInt.append(-1);// zn
	lstPropInt.append(1);// toolindex
		
	lstPropDouble.append(el.zone(-1).dH());// depth
	lstPropDouble.append(0);// angle
	
	lstPropString.append(T("Right")); //side
	lstPropString.append(T("Against course")); //turn direction	
	lstPropString.append(sArNY[1]); //overshoot
			
	
// start / end of sawlines
	LineSeg ls = ppEl.extentInDir(vx);
	Point3d ptStart[0], ptEnd[0];
	double dXX, dYY;
	dXX = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
	dYY = abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));	
	ptStart.append(ls.ptMid() - 0.5 * (vx * dXX + vy * dYY));
	ptStart.append(ls.ptMid() - 0.5 * (vx * dXX - vy * dYY));
	ptEnd.append(ls.ptMid() + 0.5 * (vx * dXX - vy * dYY));
	ptEnd.append(ls.ptMid() + 0.5 * (vx * dXX + vy * dYY));				

	ptStart[0].vis(3);
	ptStart[1].vis(4);
	ptEnd[0].vis(3);
	ptEnd[1].vis(4);			
	
// create sawlines
	if (_bOnDbCreated)
	{
		//lower
		lstPoints.append((ptStart[0]+ptEnd[0])/2);
		lstPoints.append(ptStart[0]);
		lstPoints.append(ptEnd[0]);
		tsl.dbCreate("hsbSägelinie", vUcsX,vUcsY,lstBeams, lstEnts, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString ); 	

		//upper
		lstPropString[0] = T("Left"); //side	
		lstPoints.setLength(0);
		lstPoints.append((ptStart[1]+ptEnd[1])/2);
		lstPoints.append(ptStart[1]);
		lstPoints.append(ptEnd[1]);
		tsl.dbCreate("hsbSägelinie", vUcsX,vUcsY,lstBeams, lstEnts, lstPoints, 
							lstPropInt, lstPropDouble, lstPropString ); 
	}						
// modify sheets				
	Sheet sh[0];
	sh = el.sheet(-1);
	for(int s = 0; s < sh.length(); s++)
	{
		sh[s].joinRing(pl,_kSubtract);
		sh[s].realBody().vis(1);
	}
	
// display the tool area	
	Display dp(3);
	Hatch hatch(sHatchPattern,dHatchScale);
	dp.draw(ppEl, hatch);	
	
		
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
M"`%R`=H#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P":@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`9)C\:F5K:B<>;096=^QI&"B+0E<MNP`
M$U27;[R)225Y?<!8)[M5Z1]3'WJGDB-B6.34-W-8Q459"4%!UH`>J>M,0^@!
M0/6@8$T`%`#ZLS"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&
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
/`H`*`"@`H`*`"@`H`/_9
`

#End
