#Version 8
#BeginDescription
Version 1.2   26.05.2010   th@hsbCAD.de
   - bugfix
   - TSL verbleibt nicht mehr in der Zeichung
Version 1.1   05.07.2005   th@hsbCAD.de
   - neue Option 'Seite' definiert die zu kürzende Seite
     diese Option kann mit dem Releasewechsel auf R12 wieder
     entfernt werden
Version 1.0   20.06.2005   th@hsbCAD.de
   - verkürzt Bauteile der gewählten Zone senkrecht durch einen Punkt
   - die Visualisierung wird auf dem J-layer des Elements gezeichnet. Für
     die Planausgabe empfiehlt es sich diesen Layer auszublenden oder
     die Farbe des Objektes (Vorgabe 250) nicht zu drucken.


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
// Automatically saved contents for tsl
// Date & time: Mittwoch, 26. Mai 2010 08:25:50

// basics and props
	U(1,"mm");
	PropInt nZn(0, 0, T("Zone"));
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	String sArLR[] = {T("Left"), T("Right")};
	PropString sLR(1,sArLR,T("Side"));
	PropInt nColor (1,250,T("Color"));
		
// bOnInsert
	if(_bOnInsert){	
		_GenBeam.append(getGenBeam(T("Select one Object of zone to cut")));
		GenBeam gb = _GenBeam[0];
		_Pt0 = getPoint(T("Select Point")); 

		
		Element el;
		
		el = gb.element();
		_Element.append(el);
		
		if (el.bIsValid()){
			nZn.set(gb.myZoneIndex());
		}
		showDialog();
	}


	
	
// declare standards
	Element el;
	el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d ptOrg;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	Point3d ptMid;
	ptMid.setToAverage(el.plEnvelope().vertexPoints(TRUE));
	ptMid.vis(2);
	int nLeft = 1;
	if (sLR == sArLR[0])
		nLeft = -1;
	//if (vx.dotProduct(_Pt0 -ptMid) < 0)
	//	nLeft = -1;
	
// create one big subtraction rectangle	
	PLine plRec(vz);
	plRec.createRectangle(LineSeg(_Pt0-vy*U(10000),_Pt0+vy*U(10000)+vx*nLeft*U(1000)),vx,vy);
	plRec.vis(3);

	Sheet sh[0];
	if (nZn != 0)
		sh = el.sheet(nZn);
		for (int i = 0; i < sh.length() ; i++)
			sh[i].joinRing(plRec,_kSubtract);	
	
	
	eraseInstance();
	return;
	
	//Display dp(nColor);
	//dp.draw(PLine(_Pt0, _Pt0 + vy * U(20)));		
	//dp.textHeight(U(5));
	//dp.draw(nZn,_Pt0, _XW, _YW, 0, -1, _kDeviceX);	
		
	//assignToElementGroup(el,TRUE, 0, 'J');


	

	/*if (_bOnDebug){
		Display dpDebug(-1);
		Beam bmDebug[0];
		bmDebug = _Element[0].beam();
		Sheet shDebug[0];
		shDebug = _Element[0].sheet(1);

		dpDebug.color(40);
		for (int i = 0; i < shDebug .length(); i++){
			Body bdDebug = shDebug [i].realBody();
			dpDebug.draw(bdDebug);
		}

		dpDebug.color(32);	
		for (int i = 0; i < bmDebug.length(); i++) {
			Body bdDebug = bmDebug[i].realBody();
			dpDebug.draw(bdDebug);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P![KW%<Z9H,IB"@`H`*`"@`
MH`*`"@`H`:7YPH+'T%4HMBN/$$C`EV"`>_\`G_/:JY;"N1J@%2V4/`Q4@!.*
M"7)(3-.QFZCZ"4&89]J"U)+9!F@EMO<*!!GVH+4DN@%@.IHL/FOW_KY$9D)X
M455NXE$<B'J^#]:3?8TC&Q)4EC&"CGFJ5P&4P'HW:DT`^I`*`"@!"P'&>?2G
M8`Y/M0`@0#D\GWHN%AU(`H`"0.^*`(F91ZDU:3"X*[M]T#ZFAI(5R49QSC/M
M4#$W#.,\T[`+2`*`"@`H`D1PZY_,5+5F,CRI/RG-5J(*`"@`H`*`"@`)`&2:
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
BH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`#_V0H`
`



#End
