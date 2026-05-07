#Version 7
#BeginDescription
Version 1.1   31.08.2005   th@hsbCAD.de
   - im 'Slave' Modus sind nun auch Markierungen von Bauteilen möglich, welche
    in ihrer Projektion keine Schnittmenge mit dem zu markierenden Bauteil ergeben.
    Die Visualisierung solcher Bauteile erfolgt als Diagonale des markierenden Bauteils
Version 1.0   31.08.2005   th@hsbCAD.de
   - markiert Bauteile der Plattenzonen auf dem Ständerwerk
   - Modus 'Master' errechnet alle gültigen Markierungen
   - Modus 'Slave' wird vom Master-TSL oder vom Benutzer positioniert
     und erzeugt die Markierung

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

	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZone(1,nArZn,T("Zone"),5);

	String sArMode[] = {T("Slave"), T("Master")};
	PropString sMode(1,sArMode,T("Mode"));	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		showDialog();		
		if (sMode == sArMode[0]){
			_Beam.append(getBeam());
			_Sheet.append(getSheet());
			Element el;
			el = _Beam[0].element();
			if (el.bIsValid())
				_Element.append(el);
			else
				eraseInstance();
		}
		else
			_Element.append(getElement());
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// sMode
	sMode.setReadOnly(TRUE);
	nZone.setReadOnly(TRUE);
	
		
// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();


// define contact plane
	Plane pn(ptOrg, vz);
	Vector3d vN = vz;
	if (nZone < 0){
		pn = Plane(ptOrg - vz * el.zone(0).dH(), -vz);
		vN = -vz;
	}

// tolerance
	double dToleranceDistance = abs(vz.dotProduct(_Pt0 - ptOrg));
	
// master mode
	if (sMode == sArMode[1]){
	// _relocate _Pt0
		_Pt0 = el.zone(nZone).ptOrg();
	
	// collect entities of zone
		_Sheet = el.sheet(nZone);
		Sheet sh[0];
		sh = _Sheet;
	
	
	// collect bot and top plate
		Beam bm[0];
		bm = el.beam();
		for (int i = 0; i < bm.length(); i++)
			if (bm[i].name("hsbId")	 == "4" ||
				 bm[i].name("hsbId")	 == "32"){
				_Beam.append(bm[i]);	
			}	

	// declare tsl props
		TslInst tsl;
		String sScriptName = _ThisInst.scriptName();
		Vector3d vecUcsX = vx;
		Vector3d vecUcsY = vy;
		Vector3d vecUcsZ = vz;
		GenBeam lstGenBeams[0];
		Entity lstEnts[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		lstPropInt.append(nColor);//	0 Color
		lstPropInt.append(nZone);//	1 Zone		

		lstPropString.append(sDimStyle);//		0 Dimstyle
		lstPropString.append(sArMode[0]);//		1 Mode	
		
		lstEnts.append(el);
		
	// extract contactfaces		
		for (int b = 0; b < _Beam.length(); b++){
			PlaneProfile ppBm = _Beam[b].envelopeBody().extractContactFaceInPlane(pn, U(0.1));
			//ppBm.vis(3);
			for (int i = 0; i < sh.length(); i++){
				if (!sh[i].vecX().isParallelTo(vx)){
					Body bd = sh[i].envelopeBody();
					PlaneProfile pp = bd.extractContactFaceInPlane(pn, dToleranceDistance);
					PlaneProfile ppA = pp;
					pp.intersectWith(ppBm);	
					if (ppA.area() != pp.area()){	
						lstGenBeams.setLength(0);
						lstGenBeams.append(_Beam[b]);
						lstGenBeams.append(sh[i]);			
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstGenBeams, lstEnts,lstPoints,
							lstPropInt, lstPropDouble,lstPropString );
					}// end area
				}//end parallel
			}// next i
		}//next b
		eraseInstance();
		return;
	}// end master mode_______________________________
	else{
		int bKillMe = FALSE;
		if (_Beam.length()>0 && _Sheet.length()>0){
			PlaneProfile ppBm = _Beam[0].realBody().extractContactFaceInPlane(pn, U(0.1));
			PlaneProfile pp =  _Sheet[0].realBody().extractContactFaceInPlane(pn, dToleranceDistance);
			PlaneProfile ppA = pp;
			pp.intersectWith(ppBm);
			pp.vis(3);
			LineSeg ls = pp.extentInDir(vy);
			//ls.vis(3);
			_Beam[0].addTool(Mark(ls.ptStart(), ls.ptEnd(), vN));
			_Pt0 = ls.ptMid();
				
			Display dp(nColor);
			dp.draw(PLine(ls.ptStart(), ls.ptEnd()));
			assignToElementGroup(el, TRUE, 0, 'T');
			
		}
		else
			bKillMe = TRUE;
			
	// erase if not valid	
		if (bKillMe ){
			eraseInstance();
			return;
		}
		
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`A.!DT`0N^X^U6E8ANXRF`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%JLRPH`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@"!WW'VJTK$MC*8@H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"U6984`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`$,C[N!TJDB6R.J$%`!0`4`%`!0`4`%`!0`4`%`!0`4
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
.`*`"@`H`*`"@`H``_]G&
`

#End
