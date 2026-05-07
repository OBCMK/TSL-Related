#Version 7
#BeginDescription
Version 2.3   01.08.2005   th@hsbCAD.de
   - Sperrflächen für Öffnungen können auch unterdrückt werden
Version 2.2   01.08.2005   th@hsbCAD.de
   - neue Option 'Modus' läßt die automatische oder benutzerdefinierte
     Auswahl der Schwalbenschwanzstiele zu
   - neue Option 'Sperrflächen erzeugen' unterdrückt optional die 
     Erzeugung der Sperrflächen
Version 2.1   23.05.2005   th@hsbCAD.de
   - Stiele unter Öffnungen werden erkannt
Version 2.0   23.05.2005   th@hsbCAD.de
   - Dialoganzeige
   - Schwalbenschwanzverbindung wird über das Satelitten-TSL 
     'BF-CNC Schwalbenschwanz' erzeugt
Version 1.01   21.02.2005   th@hsb-systems.de
   - bugFix
Version 1.0   20.01.2005   th@hsb-systems.de
   - erzeugt Sperrflächen an Öffnungen und an der ersten und
     letzten Stütze des Elements




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 2
#MinorVersion 3
#KeyWords 
#BeginContents
// standards
	U(1,"mm");

// props
	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn(1,nArZn, T("Zone"),4);
	String sArNY[] = {T("No"), T("Yes")};	
	PropString sIncludeCornerBeams(1,sArNY,T("Include corner beams"));
	String sArMode[] = {T("Automatic"), T("User")};
	PropString sMode(3,sArMode,T("Selection Mode"),1);
	int nMode;
	PropString sCreateNoNail(2,sArNY,T("Create NoNail Areas"),1);
	
	PropInt nToolingIndex(2,1, T("Tooling index"));	
		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));		
// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		showDialog();
		nMode = sArMode.find(sMode);
		if (nMode== 1){
			PrEntity ssE(T("Select a set of beams"), Beam());
			if (ssE.go())
    			_Beam = ssE.beamSet();
		}
	}	


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	_Pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// some doubles
	double dOff = U(40);


// collect openings and send slave hsbSperrfläche to left and right side
	Opening op[0];
	op = el.opening();
		
	TslInst tsl;

	Beam lstBeams[0];
	Element lstElements[0];
	int lstPropInt[0];
	String lstPropString[0];
	Point3d lstPoints[0];
	double lstPropDouble[0];

	lstElements.append(el);
	lstPropInt.append(nColor);	
	lstPropInt.append(nZn);
	lstPropInt.append(nToolingIndex);
	
	for (int i = 0; i < op.length(); i++){
		Vector3d vxOp, vyOp, vzOp;
		CoordSys csOp = op[i].coordSys();
		vxOp = csOp.vecX();
		vyOp = csOp.vecY();
		vzOp = csOp.vecZ();
		Point3d ptOp[0];
		ptOp = op[i].plShape().vertexPoints(TRUE);

		lstPoints.setLength(0);
		lstPoints.append(ptOp[0] - dOff * vxOp);
		lstPoints.append(ptOp[ptOp.length()-1] - dOff * vxOp);
		lstPoints.append(ptOp[ptOp.length()-1] - 2 * dOff * vxOp);
		lstPoints.append(ptOp[0] - 2 * dOff * vxOp);

		if(_bOnInsert && sCreateNoNail == sArNY[1])
			tsl.dbCreate("hsbSperrfläche", vx,vy,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString );

		lstPoints.setLength(0);
		lstPoints.append(ptOp[1] + dOff * vxOp);
		lstPoints.append(ptOp[2] + dOff * vxOp);
		lstPoints.append(ptOp[2] + 2 * dOff * vxOp);
		lstPoints.append(ptOp[1] + 2 * dOff * vxOp);
		if(_bOnInsert && sCreateNoNail == sArNY[1])
			tsl.dbCreate("hsbSperrfläche", vx,vy,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString );

	}//next i

// collect beams, find first and last and send slave hsbSperrfläche to them
	Beam bm[0];
	bm = el.beam();
	bm = vx.filterBeamsPerpendicularSort(bm);
	int nBmIndex = 0;
	int nFlip = -1;
	for (int i = 0; i < 2; i++){
		lstPoints.setLength(0);
		lstPoints.append(bm[nBmIndex ].ptCen() - vy * 0.5 * bm[nBmIndex ].dL());
		lstPoints.append(bm[nBmIndex ].ptCen() + vy * 0.5 * bm[nBmIndex ].dL());
		lstPoints.append(bm[nBmIndex ].ptCen() - nFlip * vx * dOff + vy * 0.5 * bm[nBmIndex ].dL());
		lstPoints.append(bm[nBmIndex ].ptCen() - nFlip * vx * dOff - vy * 0.5 * bm[nBmIndex ].dL());
		if(_bOnInsert && sCreateNoNail == sArNY[1])	
			tsl.dbCreate("hsbSperrfläche", vx,vy,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString );
	
		nBmIndex = bm.length()-1;
		nFlip = 1;
	}

//collect dove beams
	Beam bmDove[0];
	if (nMode == 0){
		for (int i = 0; i < bm.length(); i++){
			if (bm[i].name("hsbId") == "114" || bm[i].name("hsbId") == "99")// distribution studs and below opening
				bmDove.append(bm[i]);
			else if (sIncludeCornerBeams == sArNY[1])
				if(bm[i].name("hsbId") == "24" || bm[i].name("hsbId") == "18")
					bmDove.append(bm[i]);
		}
	}
	else
		bmDove = _Beam;
		

// send toolfor dove beams
	lstPoints.setLength(0);
	for (int i = 0; i < bmDove.length(); i++){
		//bmDove[i].envelopeBody().vis(1);
		if(_bOnInsert){
			lstBeams.setLength(0);
			lstBeams.append(bmDove[i]);
			tsl.dbCreate("BF-CNC Schwalbenschwanz", vx,vy,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString );
		}
	}
		
// kill me
	eraseInstance();
	//Display dpDebug(-1);
	//dpDebug.draw(scriptName(),_Pt0, vx,vy,0,0,_kDeviceX);


/*	if (_bOnDebug){
		for (int k = 0; k < 2; k++){
			Display dpDebug(-1);
			Beam bmDebug[0];
			bmDebug = el.beam();
			Sheet shDebug[0];
			shDebug = el.sheet(1);

			dpDebug.color(40+k);
			for (int i = 0; i < shDebug .length(); i++){
				Body bdDebug = shDebug [i].realBody();
				dpDebug.draw(bdDebug);
			}
			dpDebug.color(32);
			for (int i = 0; i < bmDebug .length(); i++) {
				Body bdDebug = bmDebug [i].realBody();
				dpDebug.draw(bdDebug);
			}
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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``/_9
`




#End
