#Version 7
#BeginDescription
Version 1.27   23.08.2006   th@hsbCAD.de
   - bugFix vertikale Bemassung
Version 1.26   04.07.2005   th@hsbCAD.de
   - bugFix Innenwände
Version 1.25   21.06.2005   th@hsbCAD.de
   - vertikale Stützen werden beidseitig vermaßt
   - Bemassungspunkte werden nach ptExtraDim-Syntax publiziert
Version 1.24   21.06.2005   th@hsbCAD.de
   - Bemassungspunkte werden unabhängig von der Endbearbeitung der betroffenen
     Bauteile ermittelt
   - Bemassungspunkte werden nach pLayoutDimX-Syntax publiziert
Version 1.23   11.04.2005   th@hsbCAD.de
   - bugFix: runde Fenster
Version 1.22   12.01.2005   th@hsb-systems.de
   - Brüstungshöhe für Etagenhöhen ungleich 0 korrigiert
Version 1.21   12.01.2005   th@hsb-systems.de
   - Brüstungshöhe ergänzt
Version 1.2   11.01.2005   th@hsb-systems.de
   - seitliche Stützen werden über die optionale (horizontale)
     LayoutBemassung links und rechts vermaßt
Version 1.1   11.01.2005   th@hsb-systems.de
  - fügt beim Einfügen in die Zeichnung zusätzlich eine vertikale
    Bemassung ein (Satellit: BF-TSL Bemassung)
Version 1.0   15.12.2004   th@hsb-systems.de
   - fügt eine Beschriftung einer Öffnung ein
   - Satelliten TSL von 'BF-Öffnung nummerieren'
   - horizontale Bemassung über LayoutBemassung
     -> Option 'tslFilter' möglich







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 27
#KeyWords 
#BeginContents
U(1,"mm");


//props
	PropString sPosNum(0,"",T("Posnum text"));
	PropString sDimStyle(1,_DimStyles,T("Dimstyle"),8);

// bOnInsert
	if(_bOnInsert){
		_Opening.append(getOpening());
		_Pt0 = getPoint();
	}	


// declare standards
	Opening op;
	if (_Opening.length() > 0)
		op = _Opening[0];
	else{	
		for (int i = 0; i < _Entity.length();i++){
			Entity ent = _Entity[i];
			if (ent.bIsKindOf(Opening()))
				op = (Opening)ent;
		}
	}

	if (!op.bIsValid()) return;
	Element el;
	el = op.element();
	_Element.append(el);
	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz, vxOp;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	vxOp = op.coordSys().vecX();

// find beams around opening
	Beam bm[0], bmHor[0], bmVer[0];
	bm = el.beam();

	Point3d ptOp[] = op.plShape().vertexPoints(TRUE);
	Point3d ptMid;
	ptMid.setToAverage(ptOp);
	ptMid.vis(1);	


	// find horizontals ____________________________________________________________________________________
	for (int i = 0; i < ptOp.length(); i++){
		Body bdV(ptOp[i], vy, vx, vz, U(20000), U(10), U(1000),0,0,0);
		//bdV.vis(2);
		for (int j=0; j<bm.length();j++){
			if (bdV.hasIntersection(bm[j].envelopeBody()) && !bm[j].vecX().isParallelTo(vy) &&
				bmHor.find(bm[j])<0)
				bmHor.append(bm[j]);
		}
	}

	Beam bmUpper, bmLower;
	for (int i=0; i<bmHor.length(); i++) {
		
		// beam exclusion: excludebeams with code U and A
		if (bmHor[i].name("beamcode").token(0) != "A" && bmHor[i].name("beamcode").token(0) != "U" ) {
		bmHor[i].realBody().vis(i);
			double dDistToUpperEdge = vy.dotProduct(bmHor[i].ptCen()- ptMid) - 0.5 * op.height();
			// assign upper beam
			if (dDistToUpperEdge > 0)
				// reassign if next beam is closer to edge of opening
				if (bmUpper.bIsValid()){
					double dDistToUpper = vy.dotProduct(bmUpper.ptCen()- ptMid) - 0.5 * op.height();
					if (dDistToUpper > dDistToUpperEdge )
						bmUpper= bmHor[i];
				}
				else
					bmUpper= bmHor[i];

			double dDistToLowerEdge = vy.dotProduct(bmHor[i].ptCen()- ptMid) + 0.5 * op.height();
			// assign upper beam
			if (dDistToLowerEdge < 0)
				// reassign if next beam is closer to edge of opening
				if (bmLower.bIsValid()){
					double dDistToLower = vy.dotProduct(bmLower.ptCen()- ptMid) + 0.5 * op.height();
					if (dDistToLower < dDistToLowerEdge )
						bmLower= bmHor[i];
				}
				else
					bmLower= bmHor[i];
		}//end hor beam exclusion
	}



	// end horizontals ____________________________________________________________________________________



	// find verticals |||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||	
	bmVer = vx.filterBeamsPerpendicularSort(bm);

	// find left and right most beam
	Beam bmLeft, bmRight;
	for (int i=0; i<bmVer.length(); i++) {
		double dDistToLeftEdge = vxOp.dotProduct(bmVer[i].ptCen()- ptOp[0]);
		// assign left beam
		if (dDistToLeftEdge < 0)
			// reassign if next beam is closer to edge of opening
			if (bmLeft.bIsValid()){
				double dDistToLeft = vxOp.dotProduct(bmLeft.ptCen()- ptOp[0]);
				if (dDistToLeft  < dDistToLeftEdge )
					bmLeft = bmVer[i];
			}
			else
				bmLeft = bmVer[i];

		double dDistToRightEdge = vxOp.dotProduct(bmVer[i].ptCen()- ptOp[1]);
		if (dDistToRightEdge > 0)
		// assign right beam
			if (bmRight.bIsValid()){
			// reassign if next beam is closer to edge of opening
				double dDistToRight = vxOp.dotProduct(bmRight.ptCen()- ptOp[1]);
				if (dDistToRight > dDistToRightEdge )
					bmRight = bmVer[i];
			}
			else
				bmRight = bmVer[i];
	}




	// end verticals ||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||


	// COLLECT dim points
	DimLine dlVer(ptMid,vy,vx);	
	DimLine dlHor(ptMid,vx,vy);	
	Point3d ptDimVer[0];
	Point3d ptDimHor[0];

	// collect horizontal dimpoints
	if (bmUpper.bIsValid()){
		ptDimVer.append(bmUpper.dimPoints(dlVer,_kLeftAndRight));
	}
	if (bmLower.bIsValid()){
		ptDimVer.append(bmLower.dimPoints(dlVer,_kLeftAndRight));
	}



	// collect vertical dimpoints
	if (bmLeft.bIsValid()){
		Point3d ptDim[] = bmLeft.dimPoints(dlHor,_kLeftAndRight);
		for(int i = 0; i < ptDim.length(); i++){
			_Map.setPoint3d("ptExtraDim" + i ,ptDim[i]);
			ptDimHor.append(ptDim[i]);
		}
		// collect upper and bottom frame beams
		Beam bmFrame[0];
		bmFrame = bmLeft.filterBeamsTConnection(bmHor, U(2), TRUE);
		ptDim.setLength(0);
		for (int i = 0; i < bmFrame.length(); i++){
			ptDim.append(bmFrame[i].dimPoints(dlVer,_kLeftAndRight));
		}
		ptDim = Line(bmLeft.ptCen(), vy).orderPoints(ptDim);
		// get only frame interior points
		if (ptDim.length() > 3){
			ptDimVer.append(ptDim[1]);
			ptDimVer.append(ptDim[ptDim.length()-2]);			
		}
		
		
		
	}
	if (bmRight.bIsValid()){
		Point3d ptDim[] = bmRight.dimPoints(dlHor,_kLeftAndRight);
		int nPtCnt = ptDimHor.length();
		for(int i = 0; i < ptDim.length(); i++){
			_Map.setPoint3d("ptExtraDim" + (i + nPtCnt) ,ptDim[i]);
			ptDimHor.append(ptDim[i]);
		}
		//if (ptDim.length() > 0){
		//	_Map.setPoint3d("pLayoutDimR",ptDim[0]);
		//	ptDimHor.append(ptDim[0]);
		//}
		// collect upper and bottom frame beams
		Beam bmFrame[0];
		bmFrame = bmRight.filterBeamsTConnection(bmHor, U(2), TRUE);
		ptDim.setLength(0);
		for (int i = 0; i < bmFrame.length(); i++){
			ptDim.append(bmFrame[i].dimPoints(dlVer,_kLeftAndRight));
		}
		ptDim = Line(bmRight.ptCen(), vy).orderPoints(ptDim);
		// get only frame interior points
		if (ptDim.length() > 3){
			ptDimVer.append(ptDim[1]);
			ptDimVer.append(ptDim[ptDim.length()-2]);			
		}		

	}


	for (int i = 0; i < ptDimVer.length(); i++)
			ptDimVer[i].vis(2);
			
// Display
	Display dp(3);//nColor);
	dp.dimStyle(sDimStyle);
	dp.draw(sPosNum,_Pt0,vx,vy,0,1.5);
	dp.draw(op.width() + "x" + op.height(),_Pt0,vx,vy,0,-1.5);
	dp.draw(T("BRH") + ":" + (op.sillHeight() - pt0.Z()) ,_Pt0,vx,vy,0,-4.5);

// assigning
	assignToElementGroup(el,TRUE,0,'I');

// send vertical dim	
//_Map = Map();
	if (!_Map.hasInt("bDimCreated")){

		// set tsl props and posnums
		String sScriptName= "BF-TSL Bemassung";
		Vector3d vecUcsX =vx;
		Vector3d vecUcsY = vy;
		Vector3d vecUcsZ = vz;
		Beam lstBeams[0];
		Entity lstEntities[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];

		lstEntities.append(el);
		lstPoints.append(pt0);
		lstPoints.append(ptMid - vx * U(200));
		for (int i = 0; i < ptDimVer.length(); i++)
			lstPoints.append(ptDimVer[i]);			
		lstPropString.append(T("vertical"));
		lstPropString.append("JÄGER");
		lstPropInt.append(3);
		TslInst tsl;
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities,lstPoints,
				lstPropInt, lstPropDouble,lstPropString ); // create new instance
		_Map.setInt("bDimCreated", TRUE);
	}
/*	if (_bOnDebug){
		for (int k = 0; k < 2; k++){
			Display dpDebug(-1);
			Beam bmDebug[0];
			bmDebug = el.beam();
			Sheet shDebug[0];
			shDebug = el.sheet(-1);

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"'%06&#2`=Y;4P%\KU-(+B
M^6/6@5Q1&H[4!<4*!VIA<C-(H2@`H`*`&TQ"CJ*0$],04`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`N#0`8]Q^=`"./E/.:0(AH*"@`H`#T-`#:8
MA\?WZ0$M,04`%`!0!!0,5/O"D!-3$%`!0`4`%`$-(H*`"@`H`;3$*HRPI`3T
MQ!0`4`%`!0`4`%`!0`4`%`!0`O7I0`;3Z8^M`!CU(_.@`P/7\J`#CWH`,CTH
M`,_3\J`#<?4T`)N'K2"PF\4!8:S@C%`[#*!A0`4`!Z4`-IB'Q#YJ0$M,04`%
M`!0!7H&.3[PI`34Q!0`4`%`!0!">M(H*`"@`H`;3$.3[PI`34Q!0`4`%`"@$
M]*`#:?3'UH`,>XH`,#U_2@`X]Z`#(]!0`9H`"QQR:0";AZBF`F\4@L)O'I0.
MPF\^E`6$WGUH"PFX^M`PH`*`"@`H`2@`H`*``]*!#:8$D74T@9)3$%`!0`4`
M5Z!CX_OT@):8@H`*`"@`/0T`0TB@H`*`"@!M,0Y/OBD!/QZG\J8@X]#^=`!G
MV%`!N/\`D4`!)[F@!NX>M(+!O%`6$W^U`[";SZ4!83>:`L)D^M`PH`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`2@`/2@0VF!)%U-(&24Q!0`4`%`%>@8^/[]("6F
M(7!/0&@`VG_)H`,>XH`#C!Y/Y4@(*"@H`*`"@!M,0Y>&%("3?[4!83>:`L)N
M/K0%A,GU-`PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`3-`!D
M4`!.10(;3`DBZFD#)*8@H`*`"@"O0,?%]^D!-N/8XIB#KUH`2@`H`#T-`$-(
MH*`"@`H`;3$*.M(!U`PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$H`,B@`R*
M`#/M0(3-`!DT`%,!*`"@`H`7M2`2F!)%U-(&24Q!0`4`%`%>@8^/[]("6F(*
M`"@`H`#T-("&@H*`"@`/0T`-IB%%(!U`PH`*`"@`H`*`"@`H`2@`R/6@`R*`
M$S0(,T`&30`4P$H`*`"@`H`*`"@`H`7%`!BD`8H`#P*`$I@2Q=#2$Q],`H`*
M`"@"O0,DBZFD!)3$%`!0`4`(WW32!$5!04`%``>AH`;3$**0#J!B4`&10`9H
M$&?:@!,T`&30`4P$H`*`"@`H`*`"@`H`7!]*`'")R,A&_*@!XMI<]`/QHLQ7
M0\6C9Y88]J=F%QPM%SRQ/THL*XC0(IQ@GZU+'<9*H4#:,4#1%0,0=3]:!"T#
M`T"&TP)8NAI"9)M/H:8!CW'YT`&!ZT`''N:`*U`R2+J:0,DIB"@`H`*`$?[I
MI`B*@H*`"@`/0T`-IB%'>D`E,`H`*`"@`H`*`"@`H`7!)P`:`'B&0G[C?E0`
MX6TA/(`]\T68KH>+1L_,PQ[4[!<>MHO\3$_2BPKCA;1@=,_4T[!<>(D`P$'Y
M46078[H,"F(6@`H`*`"@")_OU#W&B"?^&D4B&@8B]/Q-#$A:!@:!#:8$L70T
MA,?3`*`"@`H`KT#)(NII`R2F(*`"@`H`1_NFD"(J"@H`*``]#0`VF(4=#2`2
MF`H4DX`)-`#Q#(3]P_C0`\6LA/.!^-%F*Z'+:'^)@/I3L%QXM$QRQ-%A7'BW
MB`QMS]33L@N.$:`8V+^5%D%V/IB"@`H`*`"@`H`*`"@`H`*`"@`H`BD^]4/<
M:*\_\/TI%(BH&(O3\30Q(6@8&@0VF!+%T-(3'TP"@`H`*`*]`R2+J:0,DIB"
M@`H`*`$?[II`B*@H*`"@`/2@0VF!-;(KN0PR,4T)LN;$!R%7\J=D3<=3`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`A?[QK-E$$_P##]*!HBH&(
MO3\30Q(6@8AH$)3`FC^[2$QU,`H`*`"@"O0,EB[TA,?3`*`"@`H`1_NT@1%0
M4%`!0`'I0(;3`L6?^L;Z4UN)[%RJ)"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@"%_O&LV403]10-$5`Q%Z?B:&)"T#$-`A*8$T?W:0F.I@%`!
M0`4`5Z!DL70TA,?3`*`"@!=I]#0`V084]/SI`B*@H*`"@`/2@0VF!8L_]8WT
MIK<3V+E42%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$+_`'C6
M;*()_O?A0-$5`Q%Z?7FAB0M`Q#0(2F!-']VD)CJ8!0`4`%`%>@9+#C!S2$R3
M(]/SI@&?I0`;CZT`%`#7^[2!$5!04`%``>E`AM,"Q9_ZP_2FMQ/8N51(4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`0O\`>-9LHKS_`'_PH&B.
M@8B_='TH8D+0,0T"$I@31_=I"8ZF`4`%`!0!7H&2Q=#2$Q],`H`*`"@!'^[2
M!$5!04`%``>E`AM,"U9='_"FA,M51(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`0,<L:S*()_O_A0-$=`Q%^Z/I0Q(6@8AZT"$I@3I]P4A,6F
M`4`%`!0!7H&2Q#Y:0F/I@%`!0`4`-D^[2!$=!04`%``:!#:8%JRZ/^%-"9:J
MB0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`@/4UF403??-`T1
MT#$7[H^E#$A:!B'K0(2F!.GW!2$Q:8"@$]!F@`VGTQ]:`#'N*`*U`R:/[M(3
M'4P"@`H`*`&R=!2!$=!04`%``:!#:8%JRZ/^%-"9:JB0H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`@/6LRB";[YH&B.@8B_='TH8D+0,0]:!"
M4P)T/R"D)CLGZ?2F`$D]3F@!*`"@"O0,FC^[2$QU,`H`*`"@!LG04@1'04%`
M!0`&@0VF!:LNC_A30F6JHD*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`(#UK,HKR_ZQJ!D;?=/TH0,6@84`(>M`A*8$Z?<%(3%I@%`!0`4`5Z!
MDT?W:0F.I@%`!0`4`-DZ"D"(Z"@H`*`$-`A*8%VT'[HGWIHED]4(*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`2@"$]:S**\O^L;ZT#(V^Z?I0@8
MM`PH`0]:!"4P+"\**0F%,`H`*`"@"O0,FC&$I"8ZF`4`%`!0`R3M2&AE`PH`
M*`$-`A*8%VT_U1^M4B63TQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`"'I2>P$(ZU!16DY<T#0QONGZ4(&+0,*`$/4T"$I@6!T%(04P"@`H`*`*
M]`R=/N"D)BTP"@`H`*`&2=J0T,H&%`!0`AH$)3`NVG^J/UJD2R>F(*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`0]*3V`A'45!16?[U`T,;[I^E"
M!BT#"@!#U-`A*8%@=!2$%,`H`*``]#0!7H&6$'R#D4A,7CUI@''H?SH`,^PH
M`-Q_R*`&2DG&232&B.@84`%`"&@0E,"[:?ZH_6J1+)Z8@H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@!#TI/8"$=14%%5OO&@8UONFA`Q:!A0`AZF
M@0E,"P.@I""F`4`%``>AH`KT#)T^X*0F+3`*`"@`H`9)U%(:&4#"@`H`0]:!
M"4P+]L`(5QWJEL2R6F(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`0G`-)[`0CJ*@HJM]XT#&MT_$4(&+0,*`$/6F(*`)QTH$%`!0`4`#<`T@17I
MC)UX44A,6F`4`%`!0`R3K2&AE`PH`*`$/6@0E,"_;_ZA:I;$O<EIB"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&O]TTGL-$-0,K-]XT#&MT_$4(
M&+0,*`&TQ"CJ*0$],04`%`!0`.#M/%($5Z8RP.@I""F`4`%`!0!')]ZD-#:!
MA0`4`(>M`A*8%^W_`-0M4MB7N2TQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`#7^Z:3V&B'U^E0,K-]XT#&MT_$4(&+0,*`&TQ"CJ*0%CCW-,09
M'I0`9]A^5`!N/K0`U_NFD"(*8RP.@I""F`4`%`!0!')]ZD-#:!A0`4`(>M`A
M*8%^W_U"U2V)>Y+3$%`!0`4`%`!0`4`(6`ZD"E="ND`.>E,8M`!0`4`-<D#Y
M1DFE)OH3)M;$8)64#=NSUJ+M2[D7:E:]R:M#4*`"@`H`*`&O]TTGL-$7K]*@
M95)R304-;I^(H0F+0,*`&TQ"CJ*0$],04`%`!0`C?=-($04QE@=!2$%,`H`*
M`"@".3[U(:&T#"@`H`0]:!"4P-&$;8E'M5+8E[CZ8@H`*`"@`H`*`"@""-4*
MY;U]:RBE;4QBHVU'1D!FP?D%..[ML..C=M@+O@/QCTH;EN#E*UQ)&R1G.TC/
M%$G]P2=]]A8<9.#QZ&B`0\AY8+C)QFK;2-&TMR/;LD4*3[U%K/0RMRR5B:M#
M8*`"@`H`*`&O]TTGL-$/8_2H&5:"A#V'O0(6@84`-IB%')%(">F(*`"@`H`1
M_NFD"(*8RP.@I""F`4`%`!0!&_WJ0T-H&%`!0`AZF@0E,#2C_P!6OT%4MB7N
M.IB"@`H`*`"@`H`:WW3]*3V$]B.*,%<L*B,4UJ9PBFKLD9<H0!5M:6+:NK$?
MSE0F/QJ/>:L1[S7**R,/NG(QT--I]!N+Z`L9P23@GT[4*+!08_8"H#<U5M+,
MKETLP5%7H.?6A12!12'4R@H`*`"@`H`9)]VID-$1Z&I&5:"A#U'UH$+0,*`&
MTQ#D^\*0$U,04`%`!0`U_NT@1$.HH&3TQ!0`4`%`!0!$WWC2&)0,*`"@!#U-
M`A*8&E'_`*M?H*I;$O<=3$%`!0`4`%`!0`A&1@T````P.E"5A)6`D#J<4#O8
M*`#I0`UI,'`!)J7*VA#E9V0>8-F[]*.96N'.K7&EG7#-C![4KM:L3<EJQ6R[
M[<D`=:'J[#?O.PD>0Y3L*(Z.PH73L2U9H%`!0`R3[M3(:(C]TU(RK04(>H^M
M`A:!A0`VF(<GWA2`FIB"@`H`*`&O]VD"(AU%`RQM/H?RIB#'TH`,#UH`./<T
M`&1Z?G0!$_WC2&-H&%`!0`AZF@0E,#2C_P!6OT%4MB7N.IB"@`H`*`"@",R,
M<[1P.]0Y/H9N3Z"[_D#$')[4^;2X^;2XD9)9MU*+;;N*#;;N(H$C%CT'`I)<
MSNQ)<SNQJEU5@#]VDKI,2;2=N@X.7(`X]:I2YM"E+FT^\`2C,-N<GCWI7<6*
M[BVABG$9XR":E:(E.T09"@!SSZ4VK:@X\NH\$)(P/?G-4G9NY:?+)W"/YF9_
MPHCJVPAJVR6K-`H`*`&2?=J9#1$WW34C*M!0AZCZT"%H&%`#:8AR?>%(":F(
M*`"@`H`:_P!VD"(AU%`R>F(*`"@`H`*`(F^\:0Q*!A0`4`(>M,04`:*C:@![
M#%6B!U`!0`4`%`"'@''6AB>Q"$)3=G&.E9)-JYBHMJY)&=R`GJ*N+NC6+NA(
M_OO]:4=V3#=C0PC+*1WXI)\MT)2Y;H!E8\_Q-TH6B]1+2/FQ55D<8Y!'--)I
ME*+BQ2L@)`/!]>U%I=`:ET%\L;-M/E5K%<JM8!&,Y))/;-"CU8E#6[%95;J*
M;2>Y3BGN*!CI3&+0`4`%`#)/NU,AHA;[C?2I&5J"A#U'UH$+0,*`&TQ#D^\*
M0$U,04`%`!0`U_NT@1$.HH&3TQ!0`4`%`!0!$WWC2&)0,*`"@!M,0HZBD!IU
MH0%`!0`4`%`!0!'Y1Z;CM]*CE\S/DZ7T'@`#`Z5>QHE80*`21WI)6$DD*0#U
M%,=A:`"@`H`*`"@`H`*`"@`H`*`(Y>@J9#1$_P!PU(RM04)_$*!"T##M0`VF
M(?']^D!+3$%`!0`4`-DZ"D-$:?>%`$U,04`%`!0`4`1'J:10E`!0`4`-IB%'
M44@-.M"`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`CEZ"ID-$
M3_<-2,K4%"?Q#Z4"%H&!Z&@!M,0^/[](";'N*8@X]3^5`!QZ'\Z`#/L*`&2=
MJ0T1I]X4`34Q!0`4`%`!0!$>II%"4`%`!0`VF(4=12`TZT("@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@".3H*F0T1/]P\U(RM04)_$/I0(6@8
M'H:`&TQ#X_OT@):8@H`*`"@!LG04AHC3[PH`FIB"@`H`*`"@"(]:10E`!0`4
M`-IB%`R0!0!IU9`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`1
MR]!4R&B&3_5FI&BO04)_$/I0(6@8'H:`&TQ#X_OT@):8@H`*`"@!LG:D-$:?
M>%`$U,04`%`!0`4`1'K2*$H`*`"@!M,0^'_6I]10!HU9`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`1R]142W&B&7_5FD-%>@H3^+\*!"T#`]
M*`&TQ$D74T@)*8@H`*`"@!DG44AH9&,N*`)J8@H`*`"@`H`AI%!0`4`%`#:8
MA\/^M3ZB@#1JR`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`CE
MZBHEN-$,OW*0T5Z"A/XC]*!"T#`]*!#:8$D74T@9)3$%`!0`4`,DZBD-#8_O
MT`2TQ"@$]*`#!_\`UT`&/4B@`.,'G-(""@H*`"@`H`;3$/A_UJ?44`:-60%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$<O45$MQHAE^Y2&BO0
M4)_$?I0(6@8'I0(;3`DBZFD#)*8@H`*`"@!DG44AH;%]^@";)]ORIB`DGK0`
ME`!0`'I0!#2*"@`H`*`&TQ#X?]:GU%`&C5D!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0!'+U%1+<:()ON"D4B"@8G\1^E`A:!@>E`AM,"2+J:
M0,DIB"@`H`*`&2=12&AL?WZ`):8@H`*`"@`/0T`0TB@H`*`#M0`VF(FMO]>O
MXT+<3V+U62%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$4GWJA
M[C1#-]P?6D4B"@8G\1^E`A:!@>E`AM,"6+O2$Q],`H`*`"@"-_O4AH2(?-0!
M+3$%`!0`4`(WW32!$5!04`%``>AH`;3$36W^O7\:%N)[%ZK)"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"*3[U0]QH@FZ"D4B&@8@ZG\J!"T#
M`T"&TP)8NAI"9)M/H:8!CW'YT`&!ZT`''N:`(G^\:0T$74T`R2F(*`"@`H`1
MONFD"(J"@H`*``]#0`VF(FMO]>OXT+<3V+U62%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`$4GWJA[C1#./E%(I$%`Q!U/UH$+0,#0(;3`EBZ&
MD)CZ8!0`4`%`$;_>I#01=30#)*8@H`*`"@!&^Z:0(BH*"@`H`#T-`#:8B:V_
MUZ_C0MQ/8O59(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`12?
M>J'N-$$_04BD0T#$'4_6@0M`P-`AM,"6+H:0F/I@%`!0`4`1O]ZD-!%U-`,D
MIB"@`H`*`$;[II`B*@H*`"@`/2@!M,18M`#*?84UN)[%RJ)"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"%_O&LWN403_P_2@:(J!B#J?K0(6@
M8AH$)3`EB'RTA,?3`*`"@`H`C?[QI#"+N:`9)3$%`!0`4`(_W32!$5!04`%`
M`>E`AM,"Q9_ZQOI36XGL7*HD*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`(7^\:S91!/U%`T14#$'4_6@0M`Q#0(2F!-']VD)CJ8!0`4`%`$3?
M>-(8Z+H:!,?3`*`"@!=I]#0`V087M2!$5!04`%``>E`AM,"Q9_ZQOI36XGL7
M*HD*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`3(]:5P$W+ZT70[";Q2Y@L)
MYGM1S!88W)S4C(9^HH&B*@8B]/Q-#$A:!B&@0E,":/[M(3'4P"@`H`*`(F^\
M:0QT.,'-`F29'I^=,`S]*`#<?6@`H`8_W:0(CH*"@`H`#TH$-I@6+/\`UC?2
MFMQ/8N51(4`%`!0`4`%`!0`4`%`"9'K2N@$WKZT70["&04N8+">9Z"CF"PA<
MTKL+";F]:5V,.3ZT`)^(H`3(]:`#</>@!-_M^M`";SZ"@".4DX)H&B.@8B]/
MQ-#$A:!B&@0E,":/[M(3'4P"@`H`*`(F^\:0QT70T"8^F`4`%`!0`U_NT@1'
M04%`!0`'I0(;3`M68Y9N_2FA,M51(4`)D>HI70";U]:.9#L)Y@I<P6$,GH*7
M,%A-YHNPL)N/K2NQAS[T`(2!W%`";AZT`&\>]`";_04`)O/L*`$W'U-,`H`2
M@`H`0LH."P!^M`@WCW_(T`&X_P!P_I0`QRV1D#\Z"D,P?7]*0"@8%`!0,0T"
M$I@31C"4A,=3`*`"@`H`B;J:10Z+H:"6/I@%`!0`4`-D^[2!$=!04`%``:!#
M:8%BV8@-BE>PF3;CZT7`.>]`"9'J*`$W#UH`3>/2@`W^U`";S["@`W'U-`"4
MP$H`*`$WK_>'YT6$&\>C?D:`#<>R'\30`?.?[H_7_"@`PQZM^0__`%T`&WU+
M'\<?RH`-B]QGZ\T7`4``8`P*`"@84`,DZBD-#*!A0`4`(>M`A*8$Z?<%(3%I
M@*`3T&:`#!__`%T`&/<4`0GK2*'Q_=H)8ZF`4`%`!0`V3H*0T1T#"@`H`#0(
M;3`FA)`.*0F/W'U-,!*`"@`)`&2<"@0F]>S`_3FBP!N]`Q_#'\Z`#+'HOYG_
M`/70`?.?[H_7_"@`VGNY_`4`&P=RQ_&@`V+_`'1^5%P%H&%`!0`4`%`!0`4`
M%`!0`4`,DZBD-#*!A0`4`(>M`A*8%A#\@X%(3%W'Z?2F`$D]3F@!*`"@"&D4
M21_=H)8ZF`4`%`!0`V3M2&B.@84`%``:!#:8$L70TA,?3`K/*X=@&X!]*JPB
MQL'O^9J0`*H.0H!^E`"T#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`<H!/-(
J!S`!<@=Z`().HH&AE`PH`*`$/6@0E,"=/N"D)BTP"@`H`*`(CUI%`/_9
`







#End
