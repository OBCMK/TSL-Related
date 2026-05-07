#Version 7
#BeginDescription
Version 1.1    22.11.2004   th@hsb-systems.de
   - Parameter Tiefe ergänzt, Vorgabe = 0 entspricht Plattenstärke
   - Werkzeugwahl Säge / Fräse ergänzt

Version 1.0    22.11.2004   th@hsb-systems.de
   - erzeugt Plattenausschnitte an der Schwelle und
     entsprechende Fräslinien

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

//props
	String sArTool[] = {T("Saw"), T("Mill")};

	PropDouble dWidth1(0, U(0), T("Width") + " " + T("Zone") + " 1/-1");
	PropDouble dHeight1(1, U(0), T("Height") + " " + T("Zone") + " 1/-1");
	PropDouble dDepth1(2, U(0), T("Depth") + " " + T("Zone") + " 1/-1");
	PropString sTool1(0,sArTool,T("Tool")  + " " + T("Zone") + " 1/-1");
	PropInt nToolindex1(0,1,T("Toolindex") + " " + T("Zone") + " 1/-1");

	PropDouble dWidth2(3, U(170), T("Width") + " " + T("Zone") + " 2/-2");
	PropDouble dHeight2(4, U(290), T("Height") + " " + T("Zone") + " 2/-2");
	PropDouble dDepth2(5, U(0), T("Depth") + " " + T("Zone") + " 2/-2");
	PropString sTool2(1,sArTool,T("Tool")  + " " + T("Zone") + " 2/-2");
	PropInt nToolindex2(1,1,T("Toolindex") + " " + T("Zone") + " 2/-2");

	PropDouble dWidth3(6, U(210), T("Width") + " " + T("Zone") + " 3/-3");
	PropDouble dHeight3(7, U(300), T("Height") + " " + T("Zone") + " 3/-3");
	PropDouble dDepth3(8, U(0), T("Depth") + " " + T("Zone") + " 3/-3");
	PropString sTool3(2,sArTool,T("Tool")  + " " + T("Zone") + " 3/-3");
	PropInt nToolindex3(2,1,T("Toolindex") + " " + T("Zone") + " 3/-3");

	PropDouble dWidth4(9, U(0), T("Width") + " " + T("Zone") + " 4/-4");
	PropDouble dHeight4(10, U(0), T("Height") + " " + T("Zone") + " 4/-4");
	PropDouble dDepth4(11, U(0), T("Depth") + " " + T("Zone") + " 4/-4");
	PropString sTool4(3,sArTool,T("Tool")  + " " + T("Zone") + " 4/-4");
	PropInt nToolindex4(3,1,T("Toolindex") + " " + T("Zone") + " 4/-4");

	PropDouble dWidth5(12, U(0), T("Width") + " " + T("Zone") + " 5/-5");
	PropDouble dHeight5(13, U(0), T("Height") + " " + T("Zone") + " 5/-5");
	PropDouble dDepth5(14, U(0), T("Depth") + " " + T("Zone") + " 5/-5");
	PropString sTool5(4,sArTool,T("Tool")  + " " + T("Zone") + " 5/-5");
	PropInt nToolindex5(4,1,T("Toolindex") + " " + T("Zone") + " 5/-5");

	double dAllWidth[] = {dWidth1, dWidth2, dWidth3, dWidth4, dWidth5};
	double dAllHeight[] = {dHeight1, dHeight2, dHeight3, dHeight4, dHeight5};
	double dAllDepth[] = {dDepth1, dDepth2, dDepth3, dDepth4, dDepth5};
	String sAllTool[] = {sTool1,sTool2,sTool3,sTool4,sTool5};
	int nAllToolindex[] = {nToolindex1, nToolindex2, nToolindex3, nToolindex4, nToolindex5};


// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint(T("Select insertion point"));
		showDialog();
		return;
	}	


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();


// reposition to wall outline
	_Pt0 = el.plOutlineWall().closestPointTo(_Pt0);

// check icon side
	int nSide = 1; // assuming iconside
	if (cs.vecZ().dotProduct(_Pt0 - cs.ptOrg()) < 0) 
		nSide = -1;
	Vector3d vzE = nSide * vz;
	vzE.vis(_Pt0,2);


// defining plines
	for (int i = 0; i < 6; i++){
		int nZn = nSide * (i+1);
		if (el.zone(nZn).dH() > 0 && dAllWidth[i] > 0 && dAllHeight[i] > 0){
			Point3d ptPl[0];
			ptPl.append(_Pt0 - vx * 0.5 * dAllWidth[i]);
			ptPl.append(_Pt0 - vx * 0.5 * dAllWidth[i] + vy * dAllHeight[i]);
			ptPl.append(_Pt0 + vx * 0.5 * dAllWidth[i] + vy * dAllHeight[i]);
			ptPl.append(_Pt0 + vx * 0.5 * dAllWidth[i]);	

			PLine pl(vz);
			for (int j = 0; j < 4; j++)
				pl.addVertex(ptPl[j]);
			pl.close();
			pl.vis(i);

			// no nail areas
			ElemNoNail elemNN(nZn,pl);
			el.addTool(elemNN);

			// sheet modification
			Sheet sh[0];
			sh = el.sheet(nZn);

			// tool
			double dDistToOutline;
			BeamCut bc(_Pt0, vz, vx, vy, U(1000), dAllWidth[i], dAllHeight[i], 0,0,1);
			Body bd(_Pt0, vz, vx, vy, U(1000), dAllWidth[i], dAllHeight[i], 0,0,1);
			for (int j = 0; j <sh.length(); j++){
				if (bd.hasIntersection(sh[j].envelopeBody())){
					sh[j].addTool(bc);
					sh[j].ptCen().vis(j);
					dDistToOutline = sh[j].ptCen().Z() - 0.5 * sh[j].dL() - pt0.Z();
				}

			}// next j
			
			// define mill
			PLine plMill(vz);
			plMill.addVertex(ptPl[0] + vy * dDistToOutline);
			plMill.addVertex(ptPl[1] );
			plMill.addVertex(ptPl[2] );
			plMill.addVertex(ptPl[3] + vy * dDistToOutline);


			// set depth of mill/saw
			double dCNCDepth = el.zone(nZn).dH();
			if (dAllDepth[i] > 0)
				dCNCDepth = dAllDepth[i];

			// cnc type
			if (sAllTool[i] == sArTool[0]){
				ElemSaw elemSaw0(nZn, plMill,dCNCDepth , nAllToolindex[i],_kRight, _kTurnWithCourse, _kNoOverShoot);
				el.addTool(elemSaw0);
			}
			else{
				ElemMill elemMill0(nZn, plMill,dCNCDepth , nAllToolindex[i],_kRight, _kTurnWithCourse, _kNoOverShoot);
				el.addTool(elemMill0);
			}

		}
	}//next i


// assigning
	assignToElementGroup(el,TRUE,0,'E');


/*on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Display dpDebug(32);
		Beam bmDebug[0];
		bmDebug = el.beam();
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bmDebug.length(); i++)
			dpDebug.draw(bmDebug[i].realBody());

		Sheet shDebug[0];
		shDebug = el.sheet(1);
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
	}
*/
	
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"&@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@!PX1C]!_G\J3W7]?UN`/R=WK_/O0NP#:8!0`4`%`!0`4
M`%`!0`4`!(I#)HEXWL,>Y-9RET06%,J$E0-W!//3IFIY6AC8[C$>TJ.!VXJN
M36X$C%G@.5QQT)YZTE92N#*U;$A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`O7I0`K+M8CK23NK@-I@./"`>IS_`)_6EU_K
M^NP`.4(].?\`/Z4=?Z_KN`W&:8!0`4`!&:5AW"F(*`$Q2L.Y(B%NW%)R2$2F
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
94`%`!0`4`%`!0`4`%`!0`4`%`!0`4`#_V0%`
`

#End
