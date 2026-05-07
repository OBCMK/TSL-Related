#Version 7
#BeginDescription
Version 1.1   01.06.2005   th@hsbCAD.de
   - new Option 'Split' enables the user to split all logs of an element or
     a selectionset of one or more selected logs
   - die neue Option 'Teilen' ermöglicht die Auswahl alle Bohlen einer
     Wand zu teilen oder einzelne Bohlen einer Wand zu teilen
Version 1.0   24.05.2005   th@hsbCAD.de
   - splits logs at selected point with minmal overlapping to avoid tool cleanup in notch

   - teilt Blockbohlen am Auswahlpunkt mit einer minimalen Überlappung um die Werkzeug-
     bereinigung der Blockvekämmung zu vermeiden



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
// basics and props
	U(1,"mm");
String sArType[] = {T("Logs of Element"), T("single Logs")};
PropString sType(0,sArType,T("Split"));
	

// bOnInsert
	if(_bOnInsert){
		showDialog();
		if (sType == sArType[0])
			_Element.append(getElement());
		else{
			PrEntity ssE("select a set of beams", Beam());
  			if (ssE.go())
    			_Beam = ssE.beamSet();
			if (_Beam.length() <= 0){
				eraseInstance();
				return;
			}
		}
		_Pt0 = getPoint();
	
	// declare standards
		Element el;
		if (sType == sArType[0])
			el = _Element[0];
		else
			el = _Beam[0].element();
				
		if (!el.bIsValid()) return;

		CoordSys cs;
		Point3d ptOrg;
		Vector3d vx,vy,vz;

		cs = el.coordSys();
		ptOrg = cs.ptOrg();
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();
	
	// get all beams
  	 Beam bm[0];
	if (sType == sArType[0])
		bm = el.beam();
	else
		bm = _Beam;	
	bm = vy.filterBeamsPerpendicularSort(bm);	
	
	//Display
		//Display dp(32);
		//dp.draw(scriptName(),_Pt0, _XW,_YW,1,1,_kDeviceX);
	
	// split
		for (int i = 0; i < bm.length(); i++){
			if (abs(vx.dotProduct(_Pt0 - bm[i].ptCen())) <= 0.5 * bm[i].dL()){
				Beam bmSplit;
				bmSplit = bm[i].dbSplit(_Pt0 - bm[i].vecX() * U(0.01), _Pt0 + bm[i].vecX() * U(0.01));
				//dp.color(i+30);
				//dp.draw(bm[i].realBody());
			}
		}

		eraseInstance();
		return;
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
M!0!8B_U8J6-#J!AB@!*`"@!AZFF(`">U`"X]Q0`<>YH`,^PH`/F/7/XT`&/>
M@`&,B@!Y`J;#$(Q2&)0,*`"@`H`0]#0(;3$%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0!%5DA0`4`%`!0`4`%`!0`4`%`%F,8C%2RAU`!0`F*`#I0`PGG@4Q!
M@GK^M`!@>M`!QZ4`&:`"@`H`!U%`$E(84`)C-*P[C3QU-(!-PHL%Q-QIV"XO
M530`V@04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$562%`!0`4`%`!0`4`%`!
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
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
A@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/_9
`


#End
