#Version 7
#BeginDescription
Version 1.2   20.06.2005   th@hsbCAD.de
   - neue Option 'Tiefe WUP Bohrung'
Version 1.1   06.06.2005   th@hsbCAD.de
   - Zone der Weinmann-Bohrung wählbar (0=alle Zomen)
Version 1.0   30.05.2005   th@hsbCAD.de
   - erzeugt Sparrennagelbohrung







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

PropDouble dDiam(0,U(18), T("Diameter"));
PropDouble dWupDepth(3,U(90), T("Depth WUP Drill"));

int nArZn[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZn(0,nArZn, T("Zone" + " " + T("0=All")),5);
	
	
PropString sHWType(2, T("Nail"), T("HW") + " " + T(" Type"));
PropString sHWDesc(3, T("Sparrennagel"), T("HW") + " " + T("Description"));
PropString sHWModel(4, T(""), T("HW") + " " + T("Model"));
PropString sHWMaterial(5, T("Steel"), T("HW") + " " + T("Material"));
PropString sHWNotes(6, T(""), T("HW") + " " + T("Notes"));
PropDouble dHWLength(1, U(70), T("HW") + " " + T("Length"));
PropDouble dHWDiam(2, dDiam, T("HW") + " " + T("Diameter"));

String sArNY[] = {T("No"), T("Yes")};
PropString sDrillElongated (0, sArNY, T("elongated drill"),1);
PropString sFreeDrill (1, sArNY, T("free drill"),2);


if(_bOnInsert){
	showDialog();
	_Beam.append(getBeam(T("select beam")));
	_Pt0 = getPoint(T("select insertion point"));
	_PtG.append(getPoint(T("select end point")));
}


Display dp(6);

// display for error
	if (_Beam.length() <= 0) {
		PLine pl0(_Pt0,_PtG[0]);
		dp.draw(pl0);
		return;
	}

// vectors
	// find most alligned vector
	 Vector3d vyT, vxT, vzT;
	 vyT = _Beam[0].vecD(_PtG[0] - _Pt0);
	 vyT.normalize();
	 vxT = _Beam[0].vecX();
	 vzT = vxT.crossProduct(vyT);
	 vxT.vis(_PtG[0],2); vyT.vis(_PtG[0],21); vzT.vis(_PtG[0],23);

	// allign _PtG[0]
	if (sFreeDrill == sArNY[0])
		_PtG[0] = _PtG[0] - vzT.dotProduct(_PtG[0] - _Pt0) * vzT;
		_PtG[0] = _PtG[0] - vxT.dotProduct(_PtG[0] - _Pt0) * vxT;

	Vector3d vx,vy,vz;
	vx = _PtG[0] - _Pt0;
	vx.normalize();
	if (_Beam[0].vecX().isParallelTo(vx))
		vy = _Beam[0].vecY().crossProduct(vx);	
	else
		vy = _Beam[0].vecX().crossProduct(vx);

	vz = vx.crossProduct(vy);

	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);

	
// drill
	Drill dr0(_Pt0, _PtG[0], dDiam/2);
	for (int i = 0; i < _Beam.length(); i++){
		_Beam[i].addTool(dr0);
		if (sDrillElongated == sArNY[1]){
			dr0.transformBy(_Beam[i].vecX() * dDiam * 0.5);
			_Beam[i].addTool(dr0);	
			dr0.transformBy(-_Beam[i].vecX() * dDiam);
			_Beam[i].addTool(dr0);	
		}	
	}

// element tools
	Element el;
	el = _Beam[0].element();
	if (el.bIsValid()){
		assignToElementGroup(el,TRUE,0, 'E');
		if (nZn == 0){
			for (int i = 1; i < 6; i++) 
				if (el.zone(i).dH() > 0){
					ElemDrill elDr(i,_Pt0 - vyT * vyT.dotProduct(_Pt0 - el.zone(i).ptOrg()), vyT , el.zone(i).dH(),dDiam, 1);	
					el.addTool(elDr);
				}
			}
		else{
			ElemDrill elDr(nZn,_Pt0 - vyT * vyT.dotProduct(_Pt0 - el.zone(nZn).ptOrg()), vyT , dWupDepth,dDiam, 1);	
			el.addTool(elDr);
		}		
	}


// display
	PLine pl0(vz);
	pl0.addVertex(_Pt0);
	pl0.addVertex(_PtG[0]);
	pl0.addVertex(_PtG[0] - vx * 2 * dDiam - vy * 0.5 * dDiam);
	pl0.addVertex(_PtG[0]);
	pl0.addVertex(_PtG[0] - vx * 2 * dDiam + vy * 0.5 * dDiam);
	if (sDrillElongated == sArNY[1])
		dp.color(20);
	dp.draw(pl0);
	CoordSys cs(_Pt0, vx, vy, vz);
	for (int i = 0; i < 4; i++) {
		cs.setToRotation(45, vx, _Pt0);
		pl0.transformBy(cs);
		dp.draw(pl0);
	}

// Hardware
	String sDiam;
	sDiam.formatUnit(dDiam,2,2);
	sDiam = sDiam + sHWType+ sHWDesc + sHWModel + sHWMaterial + sHWNotes;// 
	setCompareKey(sDiam);
	Hardware( sHWType , sHWDesc, sHWModel, dHWLength, dHWDiam, 1, sHWMaterial, sHWNotes);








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
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`+@^E`7#::!7%VT!<-M,+B[10*X8'I
M0`M`!0`4`)@>E`#*104`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`"XH`,&@5Q=IH"X;?>@+B[13"X8%`KAB@!:`"@`H`*`
M"@`H`*`"@`H`*`"@".D4%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`"X/I0`;30*XNV@+AMH"XNT4Q7#`]*`N+0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0!'2*"@`H`*`"@`H`*`"@`H`*`"@`H`*`%P?2@+AM-
M`KB[?>@+AM%,+B[10*X8'I0`M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0!'2*"@`H`*`"@!<'TH`-IH%<78>/>@+AMH"X
MNT4Q7#`]*`N+0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`U4+$`=3P*0[DPLY2<$8]\TKH>H\6+
M9Y9<4N9!J2+9(/O,3]!C_&CF"PX6D8/\1]B:7,PL2+!$O1!^/-%V%AZJ%&%`
M`]A2&5;T#*'N<TT(K4P"BX@H&%`A*=PL%%PL%%PL&*+A8*+A8*+A8*=Q6"BX
M6"BX6"BX6"BX!0`4P"E<`H`*8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4``.#D=:`-6LBPH`*`"@`H`*`*UX/D5NX.*$(J50!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%%P"BX!0`47$%%V%A*=PL%%PL%*X6"G<+!1<+#TAD<95
M>/7I3N%A'C9#AA@_6BX6&TKA8*=Q6"F`4KA8*+A8*8!0`4`%`!0`4`:<9+1J
M3U(!K)E#J!A0`4`%`!0!!=C,.?0YH0BE5`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4``ZTX[CCN%(04`%`!0`4`%`!0`47`*`
M"BX!1<!*LDT8&W0(?;'Y5F]RD24AA0`4`%`!0!%<`F!L4("A5""@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``<'-"=G<$[,#P<
M4-6=@:LPH`*`"@`H`*`"@`H`*`"@`H`2K)+UH<P`>A(K.6Y2)Z0PH`*`"@`H
M`9(,Q.!UP:`,ZJ$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%``>M.6XY;A2$%`!0`4`%`!0`4`%`!0`4`)5DERR(\MAW!S42
M&BS4E!0`4`%`!0`4`9=4(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*``]OI38V%(04`%`!0`4`%`!0`4`%`!0`E626K$\N._
M%1(:+=24%`!0`4`%`!0!FR_ZU_\`>-,0VF`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`'H*;V0WL@I""@`H`*`"@`H`*`"@`H
M`*`$JR2Q9?ZT_P"[_A4RV&B[4%!0`4`%`!0`4`9]R,3MBFA$=,`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`_A_&GT'T"D(*`
M"@`H`*`"@`H`*`"@`H`2K));7_CX7\?Y4I;`MS0K,L*`"@`H`*`"@"C=C$V?
M49IH1#3`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`/X3]:?3[OU'T_KS"D(*`"@`H`*`"@`H`*`"@`H`2K)'PDB9"/7%)[`C2
MK,L*`"@`H`*`"@"G>CYU;U&*:$5Z8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%``.A^E-=?ZZH:Z_UU"D(*`"@`H`*`"@`H`*`
M"@`H`2K)%4[6##J#F@#2\Q/[P_.L2QOG1^OZ4"&FX7'`.:`&FX..%Y^M`7&F
M=SZ#Z"@!IE<_Q'\*`&.2XY)./6A`158!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%``/Z4U_F-?YA2$%`!0`4`%`!0`4`%`!0`4
M`)5DA0!(AR/I6<E9C0ZI&%`!0`4`%`!0!&XP:I`)3`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`7J*<=QQW"D(*`"@`H`*`"@`H
M`*`"@`H`2K)"@!5.#FDU=`2UD4%`!0`4`%`!0`C#(H0$=6`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`'J:;W&]PI""@`H`*`
M"@`H`*`"@`H`2K)"@`H`DC.1BLY+J-#JD84`%`!0`4`%`#''>F@&U0!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`!ZTY;CEN%(04
M`%`!0`4`%`!0`4`%`"59(4`%``#@YI`3`Y&:R&%`PH`*`"@`H`",C%`$1&#B
MJ`*8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`'M]*
M;_K\AO\`K\@I""@`H`*`"@`H`*`"@`H`2K)"@`H`*`'QGG%1)=1H?4#"@`H`
M*`"@`H`:X[TT`RJ`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*``]!3>R&]D%(04`%`!0`4`%`!0`4`%`"59(4`%`!0`4`2J<C-9-68Q
M:0PH`*`"@`H`*`(B,'%4`4P"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`#^'\:?3^OZZ#Z!2$%`!0`4`%`!0`4`%`!0`E62%`!0`4`%`#
MD.#CUJ9*X(DK,H*`"@`H`*`"@!KC(SZ4T`RJ`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`.QI]!]`I""@`H`*`"@`H`*`"@`H`2K)"@`
MH`*`"@`H`E4Y%9-6&+2&%`!0`4`%`!0!&PP:I`)3`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`'?Z4UU&NH4A!0`4`%`!0`4`%`!0`4`)5
MDA0`4`%`!0`4`*IP?:IDKH"6LR@H`*`"@`H`*`$89%"`CJP"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`!U_"FO\_R&O\_R"D(*`"@`H`*`
M"@`H`*`"@!*LD*`"@`H`*`"@`H`D0Y&/2LY*PT.J1A0`4`%`!0`4`,<8.:I`
M-I@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``OWA]:<=T..Z"
MD(*`"@`H`*`"@`H`*`"@!*LD*`"@`H`*`"@`H`53@YI-70$M9#"@84`%`!0`
M4`!&1B@"*K`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`/4
MTWN-[A2$%`!0`4`%`!0`4`%`"59(4`%`!0`4`%`!0`4`/C/&*SDNHT/J1A0`
M4`%`!0`4`,<<YIH!M4`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M``9II7&E<<1QGVJI1Z_UT*<>O]=!M00*HR:3`2@`I@%`!0`4`%`"59(4`%`!
M0`4`%`!0`4``.#FD!+N'K65AAN7UHLQB;Q[T[`)YGM18!-Y]J=@#<WK19`)D
M^II@)0`4`%`!0`4`%`"T`%`!0`4`%`!0`4`%`!0`4`%`!0`4``ZTUN-;CW^[
M6D_A-9_",K(Q'Q]#4L!''>A`-J@"@`H`*`"@!*LD*`"@`H`*`"@`H`*`"@`H
M`*`"@`I`%%@N%%@N%%@N%%@N%%AW"E8+A18+A18+A18+A18+A2L%PH&%`!0`
M4`%`!0`4`%`!0`4`+R>E`"[2>U*X#B"5`JY3O%%RE>*$V^K"HN0*"H&,TK,`
M+@\<T6`95`%`!0`4`%`"59(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4@"BP!18+A18+A18+BAL=A2<;A<7>:7*.X
MFX^M/E"XF:+!<*+!<*+!<*+!<*0PH`*`"@`H`*LD*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"D`4P"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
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
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`;NI#L&X4PL+N%`K!N%`6#(
MH"P9'K0`9'K0`M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!'2*"@`H`*`"@`H`*`"
M@`H`7)]:`#)]:`#<:!6#<:`L+N-`6#<:`L&[VH"P;O:@+!NH"P;A3"PNX4"L
M&X4!8,CUH"P9'K0`N:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`(Z104`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`+D^M`!D^M`!N-`K!N-`6%W&@+!N-`6#=[4!8-WM0%@W"F%@W"@
M+"[A0*P;A0%@R/6@+!D>M`"T`%`!0`4`%`$=(H*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`7)]:`#)]:`$H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`/_9
`


#End
