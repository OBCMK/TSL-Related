#Version 7
#BeginDescription
Version 1.2   20.06.2005   th@hsbCAD.de
   - neue Option 'Tiefe WUP Bohrung'
Version 1.1   20.06.2005   th@hsbCAD.de
   - Zone der Weinmann-Bohrung wählbar (0=alle Zonen)
Version 1.0   30.05.2005   th@hsbCAD.de
   - erzeugt eine Verteilung an Sparrennagelbohrungen über einen
     Auswahlsatz an Sparren entlang einer Pfette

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
//basics and props
	U(1,"mm");
	int nArZn[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
	PropInt nZn(0,nArZn, T("Zone" + " " + T("0=All")),5);	
	
	PropDouble dOff(0, U(0), T("Offset to birdsmouth"));
	PropDouble dDiam(1, U(10), T("Diameter"));
	PropDouble dWupDepth(4,U(90), T("Depth WUP Drill"));

	PropString sHWType(2, T("Nail"), T("HW") + " " + T(" Type"));
	PropString sHWDesc(3, T("Sparrennagel"), T("HW") + " " + T("Description"));
	PropString sHWModel(4, T(""), T("HW") + " " + T("Model"));
	PropString sHWMaterial(5, T("Steel"), T("HW") + " " + T("Material"));
	PropString sHWNotes(6, T(""), T("HW") + " " + T("Notes"));
	PropDouble dHWLength(2, U(70), T("HW") + " " + T("Length"));
	PropDouble dHWDiam(3, dDiam, T("HW") + " " + T("Diameter"));

	String sArNY[] = {T("No"), T("Yes")};
	PropString sDrillElongated (0, sArNY, T("elongated drill"),0);
	PropString sFreeDrill (1, sArNY, T("free drill"),0);


//on insert
	if(_bOnInsert){
		_Beam.append(getBeam(T("Select plate")));
		
		Beam ssBeams[0];
		PrEntity ssE(T("select a set rafters"), Beam());
  		if (ssE.go())
    		ssBeams = ssE.beamSet();
		showDialogOnce();
		for (int i = 0; i < ssBeams.length(); i++)
			_Map.setEntity("bm" + i, ssBeams[i]);

	}
	
	
// Beam bm0
	if (_Beam.length() <= 0){
		reportMessage("\n" + T("No plate found, toolwill be deleted")); 
		eraseInstance();
		return;
	}
	Beam bm0 = _Beam[0];
	
// get beams from map
	Beam bm[0];
	for (int i = 0; i < _Map.length(); i++){
		Entity ent;
		if (_Map.hasEntity("bm" + i)){
			Beam bmTmp;
			ent = _Map.getEntity("bm" + i);	
			bmTmp = (Beam)ent;
			if (!bmTmp.vecX().isParallelTo(bm0.vecX()))
				bm.append(bmTmp);			
		}
	}
	
	
// declare tsl
	TslInst tsl;
	// set TSL Props
	Vector3d vecUcsX;
	Vector3d vecUcsY;
	
	Element lstEntities[0];
	
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPropInt.append(nZn);
	
	lstPropDouble.append(dDiam);
	lstPropDouble.append(dHWLength);
	lstPropDouble.append(dHWDiam);	
	lstPropDouble.append(dWupDepth);
		
	lstPropString.append(sDrillElongated);	
	lstPropString.append(sFreeDrill);
	lstPropString.append(sHWType);
	lstPropString.append(sHWDesc);
	lstPropString.append(sHWModel);
	lstPropString.append(sHWMaterial);
	lstPropString.append(sHWNotes);

		
// do for all rafters
	for (int i = 0; i < bm.length(); i++){	
		Vector3d vx, vy, vz, vxN;
		vx = bm[i].vecX();
		Point3d ptTmp = bm[i].ptCen() + vx * U(10);
		if (_ZW.dotProduct((bm[i].ptCen() + vx * U(10)) - bm[i].ptCen()) < 0)
			vx = -vx;

		vz = bm[i].vecD(_ZW);
		vy = vz.crossProduct(vx);

		vxN = vy.crossProduct(_ZW);
		vx.vis(bm[i].ptCen(), 1);
		vxN.vis(bm[i].ptCen(), 2);		
		vy.vis(bm[i].ptCen(), 3);						
		//bm[i].envelopeBody().vis(1);
		Plane pn(bm[i].ptCen(), vy);
		Line ln(bm0.ptCen() - 0.5 * bm0.vecD(vxN) * bm0.dD(vxN) + 0.5 * bm0.vecD(_ZW) * bm0.dD(_ZW), bm0.vecX());	
		Point3d ptRef = ln.intersect(pn, 0) + dOff * vx;
		ptRef = ptRef + vz * (vz.dotProduct(bm[i].ptCen() - ptRef) + 0.5 * bm[i].dD(vz));

		Point3d lstPoints[0];
		Beam lstBeams[0];
		lstBeams.append(bm[i]);
		lstPoints.append(ptRef);
		lstPoints.append(ptRef - vz * bm[i].dD(vz));
		
		tsl.dbCreate("BF-Sparrennagelbohrung", vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, 
			lstPropInt, lstPropDouble, lstPropString ); // create new instance	
			
	}
	
	eraseInstance();
	
/* on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Display dpDebug(32);
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bm.length(); i++)
			dpDebug.draw(bm[i].realBody());

		dpDebug.color(1);
		dpDebug.draw(bm0.realBody());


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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"Q"_F1@]^AK(H?0(*`"@"M
M>Q;H]X'*]?I_G^M5%@4*L04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`3`Y&:@L*`"@"_"_F1@]
M^AJ1#Z!%.V?;)@]&XIL;+E(04`%``0",'D&@#+FB,4A4].H^E:)W$1TP"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`'H<''K28T/J2@H`E@?9(,]#P:3$7:0C-JBB]`^^,9ZC@U+$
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
0`"@`H`*`"@`H`*`"@`#_V1,L
`


#End
