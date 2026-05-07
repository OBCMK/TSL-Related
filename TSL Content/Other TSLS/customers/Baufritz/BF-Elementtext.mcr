#Version 7
#BeginDescription
Version 1.0    14.09.2004   th@hsb-systems.de
   - erzeugt einen Text parallel zur XY-Ebene des Elements und zeigt diesen in
     einer freien Zonenauswahl an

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

String sArNY[] = { T("No"), T("Yes")};
PropString sShow0(0,sArNY,T("show in Zone") + " 0");
PropString sShow1(1,sArNY,T("show in Zone") + " 1");
PropString sShow2(2,sArNY,T("show in Zone") + " 2");
PropString sShow3(3,sArNY,T("show in Zone") + " 3");
PropString sShow4(4,sArNY,T("show in Zone") + " 4");
PropString sShow5(5,sArNY,T("show in Zone") + " 5");
PropString sShow6(6,sArNY,T("show in Zone") + " -1");
PropString sShow7(7,sArNY,T("show in Zone") + " -2");
PropString sShow8(8,sArNY,T("show in Zone") + " -3");
PropString sShow9(9,sArNY,T("show in Zone") + " -4");
PropString sShow10(10,sArNY,T("show in Zone") + " -5");
String sAllShows[] = {sShow0,sShow1,sShow2,sShow3,sShow4,sShow5,sShow6,sShow7,sShow8,sShow9,sShow10};

PropString sTXT1(11, "", T("Text") + " 1");
PropString sTXT2(12, "", T("Text") + " 2");

String sArAlign[] = {T("Left"), T("Middle"), T("Right")};
PropString sAlign(13, sArAlign, T("Alignment"));

PropInt nColor(0, 0, T("Color"));

setExecutionLoops(2);

// bOnInsert
	if(_bOnInsert){
		showDialog();
		_Element.append(getElement());
		_Pt0 = getPoint();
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

	assignToElementGroup(el,TRUE,0, 'E');

//set valid color
	if (nColor < 0 || nColor > 255) nColor.set(0);

// turn at least one on
	int bAllOff = TRUE;
	for(int i = 0; i < sAllShows.length(); i++)
		if(sAllShows[i] == sArNY[1])
			bAllOff = FALSE;
	if (bAllOff)
		sShow0.set(sArNY[1]);

// reposition _Pt0 to elements org
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - pt0);

// get alignment as int
	int nAlign;
	if (sAlign == sArAlign[0])
		nAlign = 1;
	else if (sAlign == sArAlign[2])
		nAlign = -1;
	else
		nAlign = 0;

Display dp(nColor);
dp.dimStyle("JÄGER");
// set Displays
	if (sShow0 == sArNY[1]){
		dp.elemZone(el,0,'I');
		dp.draw(sTXT1, _Pt0, vx, vy, nAlign, 1.2);
		dp.draw(sTXT2, _Pt0, vx, vy, nAlign, -1.2);
	}
	if (sShow1 == sArNY[1]){
		dp.elemZone(el,1,'I');
		dp.draw(sTXT1, _Pt0, vx, vy, nAlign, 1.2);
		dp.draw(sTXT2, _Pt0, vx, vy, nAlign, -1.2);
	}
	if (sShow2 == sArNY[1]){
		dp.elemZone(el,2,'I');
		dp.draw(sTXT1, _Pt0, vx, vy, nAlign, 1.2);
		dp.draw(sTXT2, _Pt0, vx, vy, nAlign, -1.2);
	}
	if (sShow3 == sArNY[1]){
		dp.elemZone(el,3,'I');
		dp.draw(sTXT1, _Pt0, vx, vy, nAlign, 1.2);
		dp.draw(sTXT2, _Pt0, vx, vy, nAlign, -1.2);
	}
	if (sShow4 == sArNY[1]){
		dp.elemZone(el,4,'I');
		dp.draw(sTXT1, _Pt0, vx, vy, nAlign, 1.2);
		dp.draw(sTXT2, _Pt0, vx, vy, nAlign, -1.2);
	}
	if (sShow5 == sArNY[1]){
		dp.elemZone(el,5,'I');
		dp.draw(sTXT1, _Pt0, vx, vy, nAlign, 1.2);
		dp.draw(sTXT2, _Pt0, vx, vy, nAlign, -1.2);
	}
	if (sShow6 == sArNY[1]){
		dp.elemZone(el,-1,'I');
		dp.draw(sTXT1, _Pt0, vx, vy, nAlign, 1.2);
		dp.draw(sTXT2, _Pt0, vx, vy, nAlign, -1.2);
	}
	if (sShow7 == sArNY[1]){
		dp.elemZone(el,-2,'I');
		dp.draw(sTXT1, _Pt0, vx, vy, nAlign, 1.2);
		dp.draw(sTXT2, _Pt0, vx, vy, nAlign, -1.2);
	}
	if (sShow8 == sArNY[1]){
		dp.elemZone(el,-3,'I');
		dp.draw(sTXT1, _Pt0, vx, vy, nAlign, 1.2);
		dp.draw(sTXT2, _Pt0, vx, vy, nAlign, -1.2);
	}
	if (sShow9 == sArNY[1]){
		dp.elemZone(el,-4,'I');
		dp.draw(sTXT1, _Pt0, vx, vy, nAlign, 1.2);
		dp.draw(sTXT2, _Pt0, vx, vy, nAlign, -1.2);
	}
	if (sShow10 == sArNY[1]){
		dp.elemZone(el,-5,'I');
		dp.draw(sTXT1, _Pt0, vx, vy, nAlign, 1.2);
		dp.draw(sTXT2, _Pt0, vx, vy, nAlign, -1.2);
	}

	if(_bOnDebug){
		Display dpDebug(-1);
		
		Beam bm[0];
		bm = el.beam();
		Sheet sh[0];
		sh = el.sheet(-1);
		dpDebug.color(32);
		for (int i = 0; i < bm.length(); i++)	
			dpDebug.draw(bm[i].realBody());
		dpDebug.color(40);
		for (int i = 0; i < sh.length(); i++)	
			dpDebug.draw(sh[i].realBody());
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"2@`H`*`"@`H`*`"@`H`*`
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
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`#(]:`#(]:`#(]:`#(]:`#
M(]:`#(]:`#(]:`#(]:`#(]:`#(]:`#(H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`(JR-`H`*
M`"@`H`*`"@`H`*`"@`'4?6FMP9+6AF%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`15D:!0`4`%`!0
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
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`?7,:!0`4`%`#)ON4X@5JT`*`'CI2`6@`H`*8$M:&84`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`^N8T"@`H`*`(YON4X[@5ZT`*`'CI2`6@`H`*8$M:&84`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`^N8T"@`H`*`&3?ZLTX[@5JT`*`'CI2`6@`H`*8$M:&84`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`^N8T"@`H`*`&3?ZLTX[@5JT`*`'CI2`6@`H`*8$M:&84`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`^N8T"@`H`*`&3?ZLTX[@5JT`*`'CI2`6@`H`*8$M:&84`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`^N8T"@`H`*`&3?ZLTX[@5JT`*`'CI2`6@`H`*8$M:&84`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`^N8T"@`H`*`&3?ZLTX[@5JT`*`'CI2`6@`H`*8$M:&84`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`^N8T"@`H`*`&3?ZLTX[@5JT`*`'CI2`6@`H`*8$M:&84`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`^N8T"@`H`*`&3?ZLTX[@5JT`*`'CI2`6@`H`*8$M:&84`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`^N8T"@`H`*`&3?ZLTUN!6K0`H`>.E(!:`"@`I@2UH9A0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`#ZYC0*`"@`H`9+]PTUN!6K0`H`>.E(!:`"@`I@2UH9A0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`#ZYC0*`"@`H`9+]PTUN!6K0`H`>.E(!:`"@`I@2UH9A0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`#ZYC0*`"@`H`9+]PTUN!6K0`H`>.E(!:`"@`I@2UH9A0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`#ZYC0*`"@`H`9+]PTUN!6K0`H`>.E(!:`"@`I@2UH9A0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M#ZYC0*`"@`H`9+]PTUN!6K0`H`>.E(!:`"@`I@2UH9A0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#
MZYC0*`"@`H`9+]PTUN!6K0`H`>.E(!:`"@`H`EK4S"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'U
MS&@4`%`!0`R7[AIK<"M6@!0`\=*0"T`%`!0!+6IF%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/KF
M-`H`*`"@!DOW#36X%:M`"@!XZ4@%H`*`"@"6M3,*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`?7,:
M!0`4`%`#)?N&FMP*U:`%`#QTI`+0`4`%`$M:F84`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`^N8T"
M@`H`*`&2_<--;@5JT`*`'CI2`6@`H`*`):U,PH`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!]<QH%`
M!0`4`,E^X::W`K5H`4`/'2D`M`!0`4`2UJ9A0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#ZYC0*`"
M@`H`9+]PTUN!6K0`H`>.E(!:`"@`H`EK4S"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'US&@4`%`
M!0`R7[AIK<"M6@!0`\=!2`6@`H`*`):U,PH`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!]<QH%`!0`
M4`,E^X::W`K5H`4`/'04@%H`*`"@"6M3,*`"@`H`*`"@`H`*`"@`H`*`"@`H
H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`#_V0*`
`

#End
