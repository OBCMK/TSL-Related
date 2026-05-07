#Version 7
#BeginDescription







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
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 050415
* Change:  First revision
*
*
* Revised: Mick Kelly 050421
* Change: Second Revision
* Addition of hsbIDs
*/

Unit(1,"mm");

double dBaseH = U(38);
double dMaxH = U(152);

if(_bOnInsert){
	_Element.append(getElement("Select an element"));
	return;
}

if(_Element.length() == 0)return;

Element el = _Element[0];

_Pt0 = el.ptOrg();

//--------------------------------------------------------------------------------------------------------------------
//                                                             collect packer and transom
Beam arBm[] = el.beam();
Beam arBmPacker[0];
Beam arBmTransom[0];
String sModule;
for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	if(bm.hsbId().atoi() == 781){
		arBmPacker.append(bm);
		sModule = bm.module();
	}
	if(bm.type() == _kSFTransom){
		arBmTransom.append(bm);
	}
}

//--------------------------------------------------------------------------------------------------------------------
//                                                collect all openings and calculatepacker height
double dElVecZ = el.zone(0).dH();
Opening arOp[] = el.opening();
for(int i=0;i<arOp.length();i++){
	Opening op = arOp[i];
	Body bdOp(op.plShape(), el.vecZ() * dElVecZ, 0);
	Point3d ptOpCen = bdOp.ptCen();
	ptOpCen.vis(5);
	bdOp.vis(3);

	double dOpW = op.width();
	
	OpeningSF opSF = (OpeningSF)op;
	double dGapT = opSF.dGapTop();
	double dTransom;
	for(int j=0;j<arBmTransom.length();j++){
		Beam bm = arBmTransom[j];
		if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW ){
			dTransom = bm.dD(el.vecY());
			
			j = arBmTransom.length();
		}
	}
	
	double dPackerH;
	double dPackerL;
	for(int j=0;j<arBmPacker.length();j++){
		Beam bm = arBmPacker[j];
		if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW ){
			dPackerH = bm.dD(el.vecY());
			dPackerL = bm.dL();
			j = arBmPacker.length();
		}
	}
	
	Point3d ptTopOp = ptOpCen + el.vecY() * (0.5 * op.height() + dGapT + dTransom) + el.vecZ() * el.vecZ().dotProduct(el.ptOrg() - ptOpCen);;
	ptTopOp.vis(4);
	if(dPackerH > dMaxH)return;

	//--------------------------------------------------------------------------------------------------------------
	//                                                          remove packer
	for(int j=0;j<arBmPacker.length();j++){
		Beam bm = arBmPacker[j];
		if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW ){
			bm.dbErase();
		}
	}
	
	//--------------------------------------------------------------------------------------------------------------
	//                                                       create new packers
	int bFirstPacker = TRUE;
	while( int(dPackerH/dBaseH) > 0 ){
		dPackerH = dPackerH - dBaseH;
		
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, dBaseH, dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		ptTopOp = ptTopOp + el.vecY() * dBaseH;
		bmNew.setColor(2); 
		bmNew.setHsbId(86);
		bmNew.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
		if(bFirstPacker){
			bmNew.setBeamCode("Packer;;0;;;;;;;;Packer;Packer;");
			bFirstPacker = FALSE;
		}
	}
	
	if(dPackerH < U(9)){

	}
	else if(dPackerH < U(12)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(9), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		bmNew.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
	}
	else if(dPackerH < U(15)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(12), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		bmNew.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
	}
	else if(dPackerH < U(18)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(15), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		bmNew.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
	}
	else if(dPackerH < U(22)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(18), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		bmNew.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
	}
	else if(dPackerH < U(25)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(12), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		bmNew.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
		ptTopOp = ptTopOp + el.vecY() * U(12);
		Beam bmNew2;
		bmNew2.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(10), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew2.setColor(6); 
		bmNew2.setHsbId(57000);
		bmNew2.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
	}
	else if(dPackerH < U(30)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(15), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		bmNew.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
		ptTopOp = ptTopOp + el.vecY() * U(15);
		Beam bmNew2;
		bmNew2.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(10), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew2.setColor(6); 
		bmNew2.setHsbId(57000);
		bmNew2.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");

	}
	else if(dPackerH < U(33)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(15), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		bmNew.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
		ptTopOp = ptTopOp + el.vecY() * U(15);
		Beam bmNew2;
		bmNew2.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(15), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew2.setColor(6); 
		bmNew2.setHsbId(57000);
		bmNew2.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
	}
	else if(dPackerH < U(36)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(18), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		bmNew.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
		ptTopOp = ptTopOp + el.vecY() * U(18);
		Beam bmNew2;
		bmNew2.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(15), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew2.setColor(6); 
		bmNew2.setHsbId(57000);
		bmNew2.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
	}
	else if(dPackerH < U(38)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(18), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		bmNew.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
		ptTopOp = ptTopOp + el.vecY() * U(18);
		Beam bmNew2;
		bmNew2.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(18), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew2.setColor(6); 
		bmNew2.setHsbId(57000);
		bmNew2.setBeamCode("Packer;;0;;;;;;NO;;Packer;Packer;");
	}
	else{
		reportWarning(T("\n"+scriptName()+"\nInvalid packer height!\nContact hsbSOFT N.V: as@hsb-cad.com."));
	}
}







#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$L`9`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`***3<-VW(SUQ0`M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%4I9G=B%;:O;'6K,T@C3_:/`JEVH`<LDB$88_CS5R-Q(@;\ZI5);R!)
M-IZ-_.@"Y1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!2$@#).!534M4L='L9+W4+J*VMXU):21@!_]<UYN^I:W\5)I
M+/2UFTOPD#MGO7&V>\]5C'\*^]`'3W'BV75-2GTCPS!]KN(<">];BV@S_M?Q
M,/05<TZTT[0)2;_5DFU&;F2:YF56;/HN>![5%J=E:>%/`%_!HZ_88K2T=HR@
MR5('4GN?>LC4/AUX=\<VNG:OJZ2R7C6T9\ZWG*ALJ#F@#M8;^SG7,-U!(.F4
MD!J<,I&0P(]C7G`^!_@T#"IJ*C_9O'%2Q_!GPO%&8XYM612<G;?.*`/0Z*QM
M!\,V7AV-DLY;N0,H4_:)VDZ?6MF@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`ILCB-"QH=Q&N6JC)(96R>G8>E``7,C%F[]J*0#%'TZT#%I*4AE8JPP110!<
MAD\R,$]1P:DJE#)Y<@!/#<5=H$%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!534[QM/TNZO%MY+AH8V<0Q#+2$#H/<U.LT3#*RH1
M[,*DH`\"\*?:?C'XIN+SQ+?)%INGR[HM$5L,3_M#T'<U[O:VL%C;1VUM$L4$
M:[411P!7`>-_AS+J-_'XB\+3IIGB&W.\2+PL_P#LMCUJ;P3\0FU:\;P[XCM6
MTSQ);C#PR#"SC^\A]_3\J`-GXB$K\.?$)7K]@E_]!-1_#:Y^U?#?0)"02+-$
MX_V1C^E1_$^7R_AEX@;/6S8?G4'PSN[:#X<Z#%-<VR/]E4A?,`/_`.N@#-O_
M`(EZI%K%SIFF^"M6NGAD*"5L(C'US6QH6N>+[V_5-6\)QV%LW_+9;U7*CW`K
MIAJ-B>EY;G_MJO\`C3A>6S?=N83]'%`$]%-21)1NC=7'JIS3J`"BBB@`HHHH
M`****`"BBB@`HHHH`*9)(L:Y;\!ZTDLJQ#G[QZ"J3[G;<QR:`%=S(Q8_A28%
M`&**`"K4$.SYF^]_*B"';AW'S=AZ5/0!#/'O3(^\*J9%:-4[B/8VX?=/;T-`
M$+5=@DWQC)RPX-4OO4^%_*D&3P3@T`7Z***`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`/G4RW,3,H\U`"<J-PJ9-;U*(ADU"[4]/EN&&
M/UKTDQ\G-LGX/36MXF7#68(^H->-SL]OV://X_%&M1C"ZM>X/<W!/\ZJ:I?S
MZU+!+J+FXFM_]5*ZKYB?1@,_K7HCZ?9R'+:>"?HIJ"31-+(&[3B![(*I5)$N
ME$Y*^\4:IJFDS:7?W)N;*=-CQRH"2/\`>&#^M<FOAS1Q@?9I,#[J^?*`OL/G
MKU)]`T<MG['*,^BG%0GPSH[*0$G'OAN*KVTEU8O80[(X"VTK0K?[VDPR@?WI
MYO\`XJMVQO/#UDN$\+6))/S$W$O/TR36^WA726((FG3VYJ!_"-@,@:@X/;('
M^%-8B?<EX:'9%W2O'FFZ3O%IX?2!6&#Y=P3G\Q6LGQ3LRHWZ9.K=PLBFN8/@
MVW(^34U]\@5&W@MSG9?PD=OE_GS5+$S[DO"P[':)\3M'9L-:WJC'7:I_]FJS
M'\1O#[IN:2YC.<8:`G^617GS>"[W^&YMF]LD5$W@[5%SM,#>G[P_X4_K4NY+
MPD>QZ<GCWPXY`^WLN>[0N!_*K$?C+P[(,C5;=?\`?)4_J*\D;PKK*XQ`I^D@
MJ)O#NM*3_H<F!Z,IS^M5];EY$O!Q\SVF/Q+H<C!4U>R)/;SE_P`:LQ:II\P)
MBOK9P.I693C]:\';1]709:PN<>@3/\JA;3[]3M>QGSZ&$X_E5+%OR)>#7F?0
MJSQ/C;*ASTPP.:DKYQ*7$>&,$BX[F(C'Z4Y+ZZ@8[)I8BPYP[*336*\A/">9
M]&5%-,(AZMV%?/Z:_J48`34KI=O3%RW'ZU83Q3K2'<NJ7))ZYEW?SS5?65V)
M^JON>VDESN;K17C:>--?0!1J$A'^TB']2N:G3QYKR$DW*M[-$O\`0"J^LQ["
M^K2[GKM6((<`.XY[#TKR*/XC:S'@E+1R#U:(_P!&%7D^*>J!OGL[-AZ!6'ZY
M-/ZQ`EX:9ZO17F"?%:<+B32X6;/59BH_D:LI\5HB1OTHA>Y6?)_]!I^WI]R?
MJ]3L>C4UU#H5/0UPD?Q3TX@^987*GL%93G]15F/XFZ(Q`:&\3/4E%./R:G[:
M'<7L:G8Z/:4<JW4<4$5S[^/_``].,^?-&P_O0GD?AFG)XS\/MC%^!GL8W&/T
MJO:P[B]E/L=3;R;X\'JO'UJ:N:M_%>B;\C4[<`<'<VW^=::>(-&D"E=6LCNZ
M?OU_QI\\>Y/)+L:5%5H]1LI25CO+=R.2%E4_UJ=9$<;E=6'J#FFFF)IH=111
M3$%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'`M`G.TS#Z2'_`!I!#QQ/
M<#ZD&N@E\/E49Q<1G:"<>41_)JYP2SA$)C@9CDG!=>!^=>+.E.G\2/<IU85/
MA)!"^.+F;'NH_P`*!'*"?]*/T,>:XC5?BEI^DZM=:=/I-T\EO(8V>.88/N,U
MK^%/&VG>+]7.F:=97J3B)I<RLH7`(![^]"I3M>PO:T[V;.A(FZ?:4_&(_P"-
M(1<9XGBQ]"*U/[(O1TMI/PD0_P`S6#K6O:3X<D2/5[Y+.1^B.ZEOR!)H]G47
M1C56D_M(ME+O_GI"?Q_^M2%;S/2(_P#`JP5^(/A!P2-?MAC^\"*T[77-(OG6
M.TU:UG=N55""3^`-)J?5#4H/9E@BZP?W,3?B/\:0^>/^71#],?XU8;:F`\D:
MYZ;T(I/,MP/]=;_BV*EMHI)/8KY?'-E^0--,I'!LW&/3/^%6_D(XDA_!C2['
M'0J???BCF"QG_:HP<FVE7_@1I_VR`C'[T?\``ZO;9L\]/:2EVOCG=_WT#3NP
M*`NH3P)9A]&S3EN4(XN)OQ&?Z5:\D$8\O/U4&FFV0\F%3_VR%"86(A<J?^7I
MO^^:7SDR/])3/^TM.^QQG_EEC_@)IILXO[C#V^:CF"Q&T<,F0?L;`]FC!S43
MZ=9N<O:Z<Q[9B%3FSAZG/^?PIOV*'L2`?3'^%',@LRLV@Z<X/_$ML3GT!'\J
MA?PUIK?\PR'_`(!,P_K5[[(HZ2_G338Y;(E/^?QIW0K,SF\)Z8Q/^@S+GNMR
M>/IDU&W@[3SC$=ZOTE!_G6K]BF`^64_7)H^S72_=E;_OLT[KN%O(Q6\&663M
MN+Y?3Y5./TJ%O!D'\.H7`/\`M6^:Z#9>KP'8_P#`J=OO1_?/X*?ZTN;S#E78
MYAO!>,[=40#_`&H#_C4+>#KG&4U&T8^A5A77"XO!C*L?7Y/\*<;JX`.47\48
M?THY_,.1=CBV\(:B#A;BR88_YZ$?TJ,^%-8`R(X'_P!V<9KMOMCDX>&(CZ'_
M``H%U&3@P0Y]G%/G?<7(CA3X9UM<`61;W652/YU$VAZRF2=.N,#K@9KT'SH#
MR;<'Z.*<&A/2"8?[I_\`KT^=B]FCS=M-U)#\]A=C/3]V:A,5W&#F"X7'7,9&
M*]0W1C/_`!]*/H:598P,>?./]Y3_`(4<[#V9YDNHWT+;EN;J,GC(9A4R>(]7
MC&U=5O5'H)G']:]'+QL!FZ'_``)`:C:&!\Y>U;/7=".:?M&)TT<-'XRUZ,Y7
M5[C/3YFS^AJPGC[Q#&N!JA.><M&A_F*ZXZ=92`9MM/;'_3,"F-H6FN<G3K,Y
M]"13]K)$NC$Y^/XD>(%(S<6[@>L0Y_*K$?Q/UQ0=T=DY]XSQ^1K2;PSI;<'3
M%'NLQ_QJ(^$=(8_\>,RY[++5>WEW9/U>/9#(_BGJ65WV%HP[[2PS^M6(_BK-
MSYFDH?\`=F(_I55O!6E%<!;Q??(/]*A;P1IY.1<W2#W0&J^L2[D_5H=C93XK
M0$#S-)E'J5F!_I5B/XIZ6<^98W:^F-IS^HKF&\$6^#LU)P?]J$_XU$W@@Y_=
MZK'C_:4BG]:EW)>%AV.U3XFZ$P&Z.\0GJ#$#C]:LQ_$3PX[8-S*ONT+?TKSQ
MO!-X`=E_:MC_`&R/Z5$W@O51]R2W?Z2#_"J6*D2\)$]03QUX;=<_VF@]FC8'
M^56D\5Z`YPNKV?XR@5Y`WA#6@#B%&`_NNIS].:A?PQK:8)LI#GT`/\C5+%/R
M)^J1/;$U_1Y%RFJ69'_7=?\`&K27EM(1LN(6SR,.#7@;:%JZ$YT^?(Z_NR:A
M_LV^C92UG,H)ZF-A_2FL6)X3S/H6?_CWD_W3_*N#'1/HW\A7>3_\>\G^Z?Y5
MPA'^J]PW\A4XW>)6!VD?/?C7_D=M8_Z^3_(5UWP)_P"2AR?]>4O_`*$E<CXT
M_P"1VUC_`*^3_(5UWP)_Y*')_P!>4O\`Z$E;T_AC\C"I\4OF>W^/_$O_``B?
M@V^U4$"95"0Y_OMP*\&^&WPVG^(]S<>(_$%[*UF9CD!LM,^<D9["O4/CXV/A
MA/[W4/\`,UG?!+Q!HVF_#:WAO=3M+>7[3)E))55AD^F:Z#F.J3X1>!%3:?#U
MNQQC<S-G^=>1?%?X7Q>#+>W\1^'&>&WBD'G#=\T3$_*RGT[5[M_PFGAG_H.V
M'_?Y:X7XP^)-$U'X8ZE!9:E:7,K/$%2.52V=X/3.:`.H^&?B>7Q;X&L=2N65
MKH`Q3E>[KQG\>*G\21H^HVVY5(VC.1GN:X_]GS/_``KV0$\"[?`]*[+Q'_R$
M(/\`=7_T(USXK^&SIPG\5'-BVM9)HEEC3;SSL!]:G-A89+`@,>I"#)HC7==1
MKNVX+<_G5SR.>)Q^5>59'K7*0LK+9M6=U`.>&(_D:<+:+<2+V4'']\X_+-7/
M(8=)E_%:/(8_\M(S_P``HLNP7\RA]C4#"ZA(.<YX)IWV5]X87W']TQBKH@?H
M6BQ_NT>00?\`EE_WR*7*',4_(G"8^W1D^IB/]"*<$N`PQ<0%>XVN#_Z%5G[.
M>RQ?E2?9SW6&BS'<A!O`I!DMR>WSN/Z&G>9=9'$+#N?/(_\`9:?]G/\`<B_.
ME^SMG_5Q?]]4[,6A'YMSM;,*DCH!,IS^8%)YLP*YMWYZXV''ZU+]G;_GDGX/
M1Y#]H@/^VE%F%T0F9AN)MY?E_P"F0.?I@T>>/EW1L-W3]RW'UXJ;R'_YYG\'
MI?)D!_U3?]]T6871!]KC!8;P".N588H%[`0";B#!Z98C/ZUIZ?I=K+IMK(XF
MWO$K,1.XR2.>]3-HMLP.);I3_P!=B<?GFNOZG/NCC^NPZIF.)X6;B:$XZXDZ
M4X.K=,'T(DK1;0+8`L;F<#N6$9_FM5H]"L[A3]GO$<(>T,9"GWP!_2D\'4\B
MEC:7F19([''LPHW#T?\`,5+_`,(T58LMW'N/!S!C^34A\.W`3:EU%@=/]8/_
M`&8U'U6KV+6+H]R'"$\JQ/NH--,4/>/_`,A"HT@999DE>421N8V\MBRG'<9'
MO3O)VC`FN`<]2BD_RK!IIV9NI*2NA?(@[1@?\`(I1#'V8CZ%Q_6DVMG(G?&.
MAC%("^T_OU)SP3$?Z&D.Y)Y8'_+1O^^VI/)!_P"6GYM_B*;N;=_K(\>F&']:
M-[`'F,GM\Y']*8@,'^VGX[?\*/*<?Q1_D/\`&E,G/W5Q[2#_`.)H\X#.4/M@
MKS0,9Y3]EAY^H_\`9J402=D4X])&_P#KT[[0G'RR?]\@_P!:3SXB#G?]/*/]
M#1<6@NR?'^KD'TF/^%(/M"GI<?@P(_E2>=!_ST`_WHW%*)HNHN(A]2PHOY@+
MYDR_\_'_`'PII/M#@?,TGXP_X&G"X0CBYA)]I:<)L])5/TE!HN%D1_:E/5U_
M&%A2&X0]&@_X$I']*L*[D]?R<&G8D/J?Q%%V!6$T1Z_9L^TF*>LJGA0AQ_=G
M%3$/C!CS^`J,H#]ZW!'O&*8@!)&1')S_`'9`?ZTX>8".;@?D:B,,;'_CU3\8
MJ011`_\`'NH^BL*+A8[B?_CWD_W3_*N%(_U7T./R%=U/_P`>\G^Z?Y5PG.(_
MJ?Y"N[&;Q.'`[2/GSQK_`,CQK'_7R?Y"NM^!/_)0Y/\`KRE_]"2N1\:'_BN-
M8_Z^3_(5UWP(_P"2A2?]>4O_`*$E:T_AC\C"I\4OF>K?&'0K_P`1^`)[33(3
M/<+,D@C7DL%/.*\P\-_L^W&K:'!>ZIJ,EA=2'<UN8,E1Z'FOHZHKBXAM86FG
MECBB7EGD8*!^)KI.8\*_X9J@))/B.0<\`6PZ?G6/XJ^`R>'/#5YJL.N^:;9?
M,*R1!,CT!SUKTGQ+\;?">A+)':W#:G=)_P`L[;[OXL>/RS7C7C'XK^)O&NBW
MD*6*VNC;E63RU+8.<@,QH`]?^`UE):?#:&21D(N)WE7:<D#IS[\5U'B/_D(0
M_P"XO_H5<?\`L^R;OATR;L[+I^/3.*Z_Q+Q?1'TB!_\`'JY\5_#9TX3^*C&A
M53J"!^F7Z5I>5#Z'\ZR9V\F_B4*Q)9@,?0FIC,V.4DQ]*\JYZW+<O^3#[_G0
M((.^?SK/WGLK_P#?-'F'_;_[Y-`<GF:'D0>K?G2&V@)^\X^AJB)3G&9/^^32
M^:PYW2?]\FCY!RON7/LL/]^0?C0+2+_GK)5(RYYW,3]#3?.]V'X4?(?*^Y?^
MRQ@_ZU_R%(;5.T[_`(BJ/G@?Q&E$Y/0,:7R#E?<O?95Q_P`?#?\`?-`M3_S\
M?^.U1^T'_:I?M?/0_E3NNP<K[ET6Q'_+9#]5I?LSY&)4_(U2^UX['\J47@XS
MG]:+H7*^YO:9QI%IDCB!.?PK/U#Q-9V<GD0@W-R>%CCYYJC+IFH:A8V9%XT=
MB+:,F.(?.QQT]*M:=H9@3"(+2,]=O,K?[S?X5ZM2K.+4*<;O[DO5_HKL\*W<
MRYQJ6JRA;ZX-NAZ6EN-TA'OV6GOI%QI[)-IS26TX'^JD?(?\?7VK;@C`N9(+
M?$$,6-[K]YF/;-33!Q&H1Q/&7`;=S@=Z\]5*U1*JIZ]+6M:]K\N[CYWOU5BK
M):6*&F^(XYI/LU^GV:Z'!W#"G_"M[WK'U#1H+R,@J)5'3GYT^A_H:QHKO4="
M?8I:]M0,[,?.@^G:NZEBGS*G57+)[=4_1_H[,EQZHTMDYN[TIC;]H;^+'84X
M)<_Y:J8O?])NF&4W3EMK+R,@=:=]O/\`ST'Y&N"J_P!Y+U/8HQ?LX^A;VW'O
M_P!]"D*W'N/Q%5?MY[,I_`THOV]5_6L[HTY66"MQZ?H*"+C'*@_\!%0#4#W*
M_F:?]O;T'YT<R#E?8?B?_GDA_P"`BDVR@_ZA/^^*:;[/\(S]:/MOKM_.BZ'9
M]A2)L_\`'M&?PI,28YM$I?MWT_[ZI?MH]1_WT*+H+/L1X/\`SY+^"TF`#S9'
M\JF%Z/;\Q2_;/;CZT?,->Q78)C_CR/X@TSRXFZV'_CIJW]L'H?SI?MGL?SHL
M@U[&;]FMGG93:JJ_*"C+UZUP_P`3+NYTO1K:;3[B6UE-UL+PN5)783CZ9`KT
M%Y1+=9_W!_Z%7G'Q:_Y%ZV_Z_A_Z`:TI).2,ZK:@SSO_`(3?Q/`J[-;N_EZ;
MB&_/(YKZCT?2+2\T'3KF82&:6VC>1MY^9BH)/Y^E?'LOW?PK[1\.?\BQI/\`
MUYP_^@"O25*#>R/+E5FEHV1'PY:9XDG4>@(_PI/^$>A7[EQ.#[D?T`K9HJO8
M4^PO;U?YB.?_`(]Y/]T_RK@QSL[<'^0KO)_^/>3_`'3_`"K@OX`3[_R%<V,W
MB=6!^T?/OC4_\5QK'_7R?Y"NM^!'_)0Y/^O*7_T)*Y+QI_R.^L?]?!_D*ZSX
M$$#XB2#ULI<?]])6U/X8_(PJ?%+YGLOQ.\47OA#P9-JNGHC3B5(QOZ#)ZU\W
MPZGXH^)FKK8:GXCAC5CRMU*(HA]`.#7NGQY!?X8W&U<XN8ST]S7F'A+X++XP
M\!VNL6]\]EJ$CL`D@W1NH/!]0370<Q8\8_!W3/!_P[O-7.HO>7JM'L=1A!DX
M('^-=+\(/#EGXI^$.HZ9?#;%=W+`O']\%<8/X5YUXF\)?$/PSHMSI%XMU=Z,
MS*Y:)C(F1R#ZBF^'?B4WASX<ZEX<M(IH+^:;='<1G!4'&[/H>*`/ICP=X3LO
M!?A^/2+%WDC1B[2./F9CU)JMXF_X_8_^N/\`[-7/_!'6K[6_A^DNH7#W$\4[
MQAW.25[9-=!XF_X_D_ZX'_T*N?%?PV=.$_BHP;L[=2MSG'SMR?\`<-6!(2.&
M'YU3U1=]W;KSRY/'^X:C$#+TW_G7E7/76QH^8?[PHWMZUG>7(.STH24'@/\`
MD:+CMYFCO;UH,L@]ZS\R?]-/R-&^0=Y!_P`!HOY"LS0\Z3T_6CSW_N_EBJ0G
M;');\13O//\`>-%T%F6OM)[QG\A1]JP/N'\A587'JP_&E^T#^\OYT7069-]N
M4=4;_OFC[=%G[N/^`U$)U[E?SI_F)_LT70]>P[[;$>H'_?-*+R'(X7\C_A3-
MZ'T_.G@1MBBZ%9]C>THYT>R/_3!/Y5<[54TKC2++_K@G\JM\5[JV/`>YG0,(
MKBZ5B`6(8`_D:2QDC3380V-TA)`[]:MW,<+1F2102O0XY%5+'R5L/.8`/R&8
M@^OO7D*C*@W2B]%%V?E?;U_X>Q=[ZDVE@#3T([EB?S-6MB[]^T;L8SCFJ>D,
M&TZ/!S@G^9J]7HX:WL86[+\B);G+32P)J%\'`W?:&_D*3[1;_P!S]:9<V@FU
M*^?)YN&_D*B^P8Z%J\ZJOWDO4]JB_P!W'T+'G6Q/W#^?_P!>E:X@'\-5_L'^
MVWY#_"D-@?[YQ]!65C6Z+(GMO[OZ4">V]/TJF;!NQ_2C["P[_I3LQ71<\ZU]
MJ7S;7'!%4?LDHZ$4GV:;T%*S"\2^);8^GYT"2VSV/XU0-M-Z4GV>7THM(+Q-
M$R6W]U:0-:_W!6=Y,HZ"FF.8'[I_*CED.\>YJ%[7NB_E06M#V7\JR]DHZJ?R
MII\T=4'_`'S1RL+Q[FF/+\\F/A?DS]?FKS[XN?\`(O6W_7Z/_0&KM[$L?-R`
M#N3C&/6N&^+9SX>MO^O[_P!D:M*/QHRK?`['CDOW?PK[1\.?\BQI/_7G#_Z`
M*^+I>F/:OM'PY_R+&D_]></_`*`*]2.YY$]C3HHHK0S(Y_\`CWD_W3_*N#+8
MB![9/\A7>3_\>\G^Z?Y5PDH`B4XZ\_\`CHKAQF\3T,#]H^?/&RE?'.L`_P#/
MP<?D*Z'X)?\`)3K7_KWF_P#0:Q/'X"^/=6V]/,4_^.+6W\$O^2G6O_7O-_Z#
M6M+X8_(PJ_%+YGTGJRZ<^FS#51`;+&9/.QMQ^-9FF^)O"B)'8Z=JNFHJ?(D,
M<JKCV`KFOC?=6MM\-;Q;@N'E=8XMG]XGO[8S7CGPQ^$4_C"WCUFZO#:6"R?)
ML&7<J?T^M=)S'U1@$<X(->1_%7P=X/O;,6ZOI^F^(+D?Z(21'YISR&QV/3)K
MUBWA6WMHH%)*QH$!8Y)`&.:\@^/G@Z/4M"C\2Q2,L^G+LD3/#QENWN":`.N^
M%?A.\\'>"H=.U!HS=M*TKB,Y"YZ#/>KWB7_C^C'_`$P/\ZY_X)>(;C7O`$2W
M3M)-92&W,C-DL!R/T-;WB4L=23^[]G;CWS7/BOX;.G"?Q48EVJM?VF[IN/\`
MZ`:G\F+U'_?58WBDRQV4$L4Y@99%&\,5X*GC(KFEU+5`V5U,$^A<$?JM>3>S
M/7.^\A#T8C\:/LOI(?SKAEU;6EX6[CDSZA#C]*>=<UQ2,1PMCJ-B\_DPHYD.
MS.V-JW9S^E'V5^SG\JXM/$.LKD/9P-W_`-6W]&-2'Q7>Q[1+IZ>Y!D']#3NA
M6?;\#L/LLO\`?_2D^RR?W_TKDT\9[21)9LH[;96_JM2KXVLP1N216[_OA_6B
MX69T_P!EDQ]\?D:8;-O]C_OFL6/QCITAX>XYZ893G]:G7Q3IY4$S7(]M@/\`
M6BXMC1^R-Z)^5(;-O1?PJH/$NGEB/MD@&,Y:%L?RIP\1Z81G^TXA_O(1_,4[
MH+D_V0^@_.@6K9XX_&A=;L'("ZE9,3T&\"IDU""3E;NS;Z2+_C2T[#OYG1:3
MQH]D/^F"?R%8E]+XB>X<1V0\I2=I1QEA4UEK$EO9P0&T20QQA-T=RN&P.O.*
MMKK3$C.G3A>[+)&W]:]64J%6/).S7F>*Z-5.]F8?VSQ"@&[3YS[#::/[8UA.
M'T^XQW_<Y'Z5T']LQ#[UK>#Z1AOY&@:U;$@&*\7W-NV!6*PF$Z)+T=OR8FJB
MW3.>_P"$DO(U^:TGC'KY#5U&G7RZC9K<)')&"2-L@P>*C_M>Q_BF9/\`?B<?
MS%']LZ8#M^W0@^A.*Z*-*G334'^+?YMD-2ZHP+BZEBU._54)7[0V#^`IG]H2
M=T-6?-CEN;QXU\U&N&(=,$'@=#1NC[PL/^`UYE5+VDO4]JBW[./H5QJ+`\QG
M'TJ3^TE[J?RIY>WSS$W_`'Q2%K8CE/\`QPU%D::C1J*=U_2G"^C/?%&VU(^Z
MO_?-)Y5IZ)^(I:=P'?;(CWIRW,1[C\JC\BU;_GG^5'V6V](Z/F!-YL9]/RH$
MD1/)%0BUA/0K^='V.,G@C\#3`L9C]:,1^M5S9*>C$?1J/L)_OO\`]]4`6-J>
MM&Q/6JXLY`,"5_SH^RS`\2O0()`JRN!_L?S->>_%SC0;90./M@/YHU=\$:.6
M0.Q8_(>?J:X+XNC&@6I];P?^@-6E+XT9UO@9XU+R/PK[1\.?\BQI/_7G#_Z`
M*^+I>@K[0\-D-X7TD@Y!LX?_`$`5ZD=SR);&I1116AF1S_\`'O)_NG^5<&[!
MX(V'*LN1_P!\BN_;[I^E>?#_`(](\>G_`++7#C-XGH8'[1X+X^.?'FJG_;3_
M`-`6MOX)?\E.M?\`KVF_]!K%\?\`_(^:K_OI_P"@+6U\$O\`DIUK_P!>TW_H
M-:T_AC\C&K\4OF>B_M"P22^`8)$R4CNU+X[9!%;7P5U&VO?AIIT4#)YEMNCE
M53R&R3S]:[#7M$M/$6BW6E7R!H+A"IX^Z>Q'TKYLG\/>//@]K,EYI<<EQ8,<
M&6%3)'(O8.O8UTG*?4M<)\8K^"Q^&6K+*Z!YXQ%&K'EB2.E>6?\`#0OB908W
MT"U#XZ[7R/PK&.F^._C'K%L^H0/#90G:9&0QQQJ3DD`]30!Z-^SK;20^"+Z9
MPP6:\)3(Z@*!Q7=^)0/MT![F)A6GX>T.U\-Z#::199\BV0("W5O4FL[Q)_Q^
M6_\`US:L,3_#9T87^*CB_%,$UWI*0P1/+(SQX5`">A]:X:73+ZW@-Q-93QQ*
M,M(\`"CW)KU!N9K;/<#'_?+55\5<>!=5_P"O23_T$UY:/5DE:[/,!=6L@RLT
M)QUVD?T:ITR,.@E"GNN3^NXBO+\#<>.U?2?P)16^'L@901]NEZCV6NOZI?2Y
MQ?68K7E_'_@'`[I1_%<@#^Z0:%GF1B?.NP/1HZ^AY+*TEQYEK"^.FZ,'%9,N
MCZ7)*['3K0DM_P`\5_PH^I/N'UR'9GB"7=P`<7,C9/1X?\*22ZE;EUB<^C0'
M^=>U/X?TA\9TZW'^ZFW^51KX2T6:;!L\`CD+(P_D:CZE/I;^OD6L73MK?^OF
M>)_:$8_/;6SGMB,C'Z4-/;8^;3T([8R*]ND\":$XPL$J'U69C_/-5G^'>D,V
M5FNT'H&4_P`US2>$J>7WC6+A_,SQ<263<_9&7Z.106L5Y)N$SV#;J]??X:V3
M)A-0N%/J8T/]*JR?#$9_<ZMM!'.ZU4G]"*7U6KV_$?UF/\_YGE8_L\C(NIE[
M9*9Q21V%I,-T=]G/`RG_`->O2W^&-^!\FK6C'/\`':'_`.*J%_AMK*-B*\TQ
ME/7,3KS^&:7L*JZ%*O![M'GPT_'W;N#CU&,4JV-\O^JO>.VV7BNWD^'OB(9*
MC2W(]6;G\Q4+^!O%$>`+.R8'KLE_QQ4.C57V1JK"^Z_`Y1%UJ,C9=R<=,./\
M:M+J6MQ`#==,W][)Y_6ML^$O%"9!TJ,X_NL"/_0J@?0/$T(7=H[8]`C-_(FI
M=.?6/X&BG'O^)2'B#5T.#+-@=,[O\*F3Q;>KPUTP/<$C'\J=]AUZ/(?2I4(Z
M_NI./QQ4$DNH0INEMT5>@W[QG]*AQEV-$[]/S+B>*[H#_CY&?P-2KXKNF(VS
MQ?0H?Z&L5]05'Q+'8J3V9N?Y5`UW;$G_`$:P(]I10DP;2Z'3#Q1?8Z6['ZLO
M]#3_`/A*KL$9M8F'M.,_J!7*!K8G(M+4?[MU@_SI`N&W+&?HM]_C1KW)YEV_
MK[CKT\6RC_6:?+_P!T?^5//C"V7'F6ETF>_D@_UKCOG!P6.?^NZ_X4$W&TX9
M2>PRIHU'S1.S'C'2GXDWI_OPX_K4T?B7293A98\^FTUP>Z[9@&CMV]<,/\::
M\*R)\UM$Y'0!\?UIV%SK^E_P3T5=9TUNDD7XY%/_`+3TXC=YD('O)BO-HK4"
M4?Z&Z`_Q1W`_K5H6K+]QKL>_FH<4GH-23/0EO;%SM#PEO03"I5DMV&0NX>JR
M9KS=X9\<238])(E8?SJ)HI/NE;?'IY6#^AH077?\SU#"#I'-_P!]4OR#H)Q^
M->7QK(C$Y*^ACDD4_P`ZF6>Y086[NT!_NW+50N8]&4@S3XW_`'$^^?<UP'Q?
M/_$AM1_T^#_T!JZ#PK<7$Z7PN+B68KY>TR')`R>*POBZF?#\+#^&Z0G\585=
M+XEZD5O@9XQ)SBOLOPE()?!VB2*"`UA`1G_<%?&C]J^QO!?_`"(^@_\`8/@_
M]`%>K'<\B6QNT445H9B-]T_2N`4?Z+%_GL*[]ONGZ5Y^AS;0@=,?^RUPXS[/
M]=COP/VCP3Q]_P`CWJGKO3_T!:V_@E_R4ZT_Z]IO_0:Q/B`<^/-5/^VO_H"U
MM_!+_DIUI_U[3?\`H-:T_@C\C&K\4OF?4-07EU;V-G+<W4JQ01*6=V.`!4]>
M.?M#ZU-8>$[/3H7=!?3G>58C*J,X^G-=)S'/^(OCK:+?RV_ASP]:SE6PMQ<1
M[M_N`.:E\._M"S+?QVWB32([>!L+YMLK`I[E3VKK_@[X&TK1_"-EJS01S7]_
M$LS22*&*`]`OI2_&CPGIVI^!;W41;Q1WEBOFI*J`$C(R"?2@#T:RO;;4;.*[
MLYDFMY5#(Z'((K#\1C_3+?\`W#_.N&_9YU&>[\#75M+S':W16-CU((!KNO$?
M_'Y;?[I_G7/B?X3.C"_Q48+?\?%F/I_)JJ>*N?`VI_\`7K)_Z`:N.?\`2+,]
M.3_)JI>*O^1#U(C_`)]9/_037F1W/5EL?-/\7X5]*_`?_DGTG_7]+_):^:OX
M_P`*^E?@/_R3Z3_K^E_DM>NMSQY;'IK':I/H*SA5VX_U##UXJF!@5H9"U-:C
M+,WH,5`1D$5:M5Q$3W8YH&3T444""BBB@`HHH)Q0`4444`%%%%`!3)?]4_T-
M/IDO^J?Z&@"@45CDJ#]15=]/L7&U[.W8=P8@?Z5:IC=:5D4I26S(D\.:)-&K
MR:18LWJ;=?7Z5"_@OPW("#H]KS_=7'\JVH!B!/IFI*3A%]"O:U/YG]YS+_#_
M`,+R$'^RT7']V1Q_6JTGPT\-/NQ;2IGIME/'YUU]%3[*'9#]M4[G$2?"S0&`
MVR7B8]'4_P#LM9[?"[3/-:/[7,N20I9%;'IV&:]'J"YBWIN`^8>GI4^PI]A_
M6*G?\$>=R?".(@>7JH'KNM<_R:J[_"2Y#'R]4M2.VZU(S_X]7I\,GF1@YR1P
M:DI?5J?8?UFH>0R?"G6`H*7.F,<]"'']*C?X8Z\APD>F-G^(2L/_`&6O8J*3
MPM-E+%371'B3?#WQ''EETP$^B7B_U-9\_AW5K:=X9+.Y61#A@'1L?CG%>^UP
MVJ_\AN[_`.NB_P`A7-B*$::31TX>LZLFI(Y;PM:7%G)?QW,<T;%8R!*H!ZGG
MBLGXMC'AD'UNHOY/7:XW:K<#L+>/_P!":N+^+G_(KI_U]1_R:N>E\:]3JK?P
MWZ'B;]J^QO!?_(C:#_V#X/\`T`5\=-VK[%\%?\B-H/\`V#X/_0!7JQW/'EL;
MM%%%:&8C?=/TKSZ(9MXA[_T%>@GH?I7!*G^CH0<;%)^O`KAQGV?G^AWX'[7R
M_4\`\?<^.M5_WU_]`6MWX)?\E-M/^O:;_P!!K"\>?\CSJW_70?\`H`K=^"?_
M`"4ZT_Z]IO\`T&M:?PQ^1C5^*7S/H/6O&/A_PY<Q6^KZI!:22KN02'J*\B^,
M_B+PEXN\*1/IVMV\][9R%HT4GY@>"*/CMX8U;6?%&A7&GZ?)<QO'Y!VKD!MV
M>?P-:</[.?ATPQ&74M0$FT;PI7[W?MTKI.8ROA7\9-+L-!@T3Q%,+;[*FR"?
M:2&7L#CTIWQ5^+^BZEX6GT3P_,;M[P;)9MI"QKGD<]2:V%_9U\-[R9-4U%U/
M;*C^E87C+X$:?H_A>\OM$GU&ZNX\%8#M8%<\\`9-`'5_`&Q@MOAY]HBF$DES
M<,T@'\!&!C\J['Q'_P`?5N?1?ZUS/P0T:^T7X?I%?VS6\LL[R!'!#8.,9%=/
MXC_U\7^Y_P"S"N?$_P`)G1A?XJ,"7_6V?^\?ZU2\4Y'@+4_^O:7/_?)J[-_K
M+;_?;^1JGXJ&?`FIX_Y]I/\`T$UYD=SU9;'S21\_X5]*?`?_`))])_U_2_R6
MOFL_>_"OI3X#_P#)/9/^OZ7^2UZZW/'EL>CW1^51ZG-5ZFNC^\4>@J&M#,0]
M.>*O1KMC4>U4@NY@/4UH4""BBB@`HHHH`9+((T+=^U426=LMR:GNS\RC\:AH
M`?#)Y3@?PGBKM9I^\H[DUI4`%%%%`!3)?]4_T-/I&Y0_2@"A2&E'2D-`R_'Q
M$OT%.I!]T?2EH$%%%%`!1110!6`\B<#HC_H:LTV1!(A4]Z;"Y9,-]]>&H`DH
MHHH`*X75.==O?^NB_P`A7=5PVK?\AJ[_`.NJ_P`A7)C/@7J=F"^-^A5R1JMT
M?^G9#^1:N+^+H_XIB(_]/*?R:NR8_P#$TN0/^?9,_F:X[XN\^$X3_P!/2?\`
MH+5PTOC7J=]7^&_0\3;H*^Q?!7_(C:#_`-@^#_T`5\=-VK[%\%?\B-H/_8/@
M_P#0!7JQW/(EL;M%%%:&8AZ&N$'"8`XV$_\`CE=V>AKA!_![J/U2N'&?9.[!
M?:/G[Q]QXYU;_KHO_H"UN_!/_DIMI_U[3_\`H-87CW_D>-5_WU_]`6MWX)_\
ME-M/^O>?_P!!K6G\,?D95?BE\SZ?(Z=*X_XD>,YO`OAE=4@M%N7:58@KM@#/
M>NQKP[]I&YG30]&MU)$,D[L_H2!Q72<QJ^"OC'-K>D:OJ>M::EI:6$/F">,G
M;(W9!GN:\\NOCMXQN+YM1M+>*/3(I,>48LK@]`S>M:WC7R-&_9Y\/65KMC^W
MF*1\#ER1N.?\]JU=(T:W@_9FNF*1B2:%[@NR]6W_`"_H`*`/5/!?BB#QAX7M
M-8A01F5<21@YV..HIOB/_7Q_]<__`&85YW^SC-))X-U.)ON1WOR?B@)KT3Q%
M_P`?"#_IB?\`T(5SXK^$SHPO\5&%)S):_P#75A^AJCXI_P"1%U3_`*]9?_03
M5]N9H._[UO\`T$U0\4_\B+J9/_/K+_Z`:\N.YZLMCYI/WA7TG\!FSX!E7:1B
M^D()[\+7S8?O"OI/X$?\B$__`%]R?SKUUNCQY;'H<YS<'VIE+(<SO]<4E:F8
M^`9F'/3)J[56T7EV_"K5`@HHHH`****`*=V?WJCT%1T^Y&9C[`"F4`*@S,@]
MQ5^J4`S.I],U=H`****`"D;[I^E+2'[I^E`&?1WH%*O^L7ZC^=`S0HHHH$%%
M%%`!1110`5&XVN)!TZ-]*DHH`**11@;?3I2T`%<1J_.K70[^<O\`(5V]<3J_
M&K7)_P"FJ_R%<F,^!>IV8+XWZ%`C.J7/_7NG\S7'_%S_`)%"#_KZC_\`06KL
M!SJMSC_GW4?JU<A\7!CP=`.XNH__`$%JX:7QKU.^K\#]#Q$]*^Q?!7_(C:#_
M`-@^#_T`5\='I7V+X*_Y$70?^P?!_P"@"O5CN>1+8W:***T,Q#T-<(HYB]T7
M_P!!-=V>AKA8SGR3VV)_A7%C/L_,[L%]H^?/'O\`R/&J_P"^O_H"UO?!+_DI
MEI_U[S_^@UA>/O\`D>=6_P!]?_0%K=^"7_)3+3_KWG_]!K2G\,?D95?BE\SZ
M@K@_BQX*E\:^$S;VA`O;5_.A!_BXY7ZFN\HKI.8^1T\)_$'Q%_9GA>\TZ]2T
ML6(C,T9"PANY/I7:?%_6KKPSX=T[P)IUM(MF+1!-/L.'`..#]17T#O12?F4>
MO-8OBG6-)T'0KG6-3ACGBMTZ;`S'V&:`.-^`^G_8OAS'*]O)#+<3N[;UQO`P
M`1[<5UOB+_CY3_K@W_H0I_@WQ18>+O#L.J:;$T4!)3RV7&TCJ*C\0_\`'Y&/
M^G=_YBN?%?PF=&%_BHQ&P)H>?^6Q_P#0#5#Q3_R(VI_]>LO_`*":MS?ZVU)_
MY^1_Z+:JOB=BO@K42.UM)C_ODUYBW/5EL?-#?>KZ3^!'_(A/_P!?<E?-AZU]
M)?`=@?`<H!!*W<@(]#P?Y$5ZRW/'EL>@G[Y/?-%-`YS2DX%:F1;MAB+/J2:F
MIJ#;&H]!3J`"BBB@`HHHH`I3',S4RB1LRN?>B@":V&92?08JU5>U'WC5B@`H
MHHH`*0_=/TI:0_=/TH`SQTI8QF=!VS0.@IT(S<+^=`R]1110(****`"BBB@`
MHHHH`****`"N*U@9U*Y[_O1Q^`KM:XC5O^0S/[3#^0KDQGP+U.S!?Q'Z%%#G
M6+D>L"_S:N2^+O\`R)L)_P"GN/\`]!:NLA;.N7"^D*Y_-O\`"N1^+'_(D0?]
M?<?_`*"U<5)>^O4[ZWP/T/$C]VOL3P5_R(V@_P#8/@_]`%?'9^[7V)X*_P"1
M&T'_`+!\'_H`KU([GD2V-VBBBM#,0]#7!0']W;G_`&!_.N]/0UP4>%AB]HQ_
M,5PXS[/S._!?:^1\_P#CP8\<:K_UT7_T%:WO@E_R4RT_Z]Y__0:PO'PQXZU<
M?]-1_P"@BMSX(_\`)3+3_KWG_P#0:UI?!'Y&-7XI?,^H:\]^+_C2Y\'>$?,L
M95CO[N3RH&QDJ,98UV]UJ=A8R+'=7D$#N,JLL@7(_&O&/C\EAK'A:RU"TU&T
MEDLYL-''*&+!A['M72<QQ.A?##QSXQTV/7/[2$45X3(#-.P9N>N!ZTSQ)\(?
M%_A[P[>:G=:BD\$&"\4<K,6&>N/:O6_A+X_T;4_!MAIL]W#;7MC"(7CD8*"%
MX!&?:NC\6>.-&T/PU>7PN+.^9$PML)5;S">,8H`YGX`P21?#A7=&027,A7/<
M<<UV'B+_`(_HO^O=_P"8JO\`#OQ3:>+O"<.HVEFEDJNT;6Z8PA![8[58\0?\
MA&W'K!(/U%88G^&SHPO\5'/S?ZRU_P"NZ_\`H#5%X@19/"-^CC(-M+_Z`:DF
M^_:^\RG_`,<:FZY_R*E\/^G:7_T!J\I;GK2V/F+.0*^B_@%_R).H?]?[_P#H
MM*^=.WY5]%_`+_D2-0_Z_P!O_1:5ZZW/&EL>CCH*51ND5?4T@Z5);@&8>PS6
MID7:***`"BBB@`HHHH`SI1B5Q[TM272A9`W][K3(D$L@7MU-`%JW0I$,]3S4
MM%%`!1110`4A^Z?I2TA^Z?I0!0'05);Y-P/0*:B!!%36W^M/^[0,MT444""B
MBB@`HHHH`****`"BBB@`KBM3(.KW6#G$P'_CHKM:XK5E`UJYV@?ZY3_XXM<F
M,^!>IV8+^(_0S8>-=NB>\"8_-ZY+XL_\B3!_U]Q_^@M79JJC4]X'S,FTGZ$_
MXFN*^*V?^$'@SU^UI_)JXJ7QH[JW\-GBA^Z:^Q/!7_(C:#_V#X/_`$`5\=G[
MIK[$\%_\B-H/_8/@_P#0!7J1W/)EL;M%%%:&8AZ&O/\`.;2,@_PG^E>@'H:\
M_4`V2#MAA^E<.-^S_78[\#]K^NYX+\0/^1\UC_KJO_H*UL?!-B/B;9#U@G'_
M`(Y6/\0>?'NK?]=$_P#0%K3^#3E/BAI@7'SK,I^GEL?Z5M2^&/R,:OQ2^9T'
M[0NGWT_B?1G@MIFBEA\I73)!?=T_*B/]F^_>%"WB&)2P!*&$G!].M?0DD$4Q
M0RQ(Y1MR[E!VGU'H:DKH.8^>1^S=?@Y'B2$'V@(_K65XE^`VIZ!X?NM3BU5;
M]H`&\B.)@6&>U?3=(>:`/,O@1IUSI_P\7[5`T+RW,C!74J<>O-=7X@'_`!,K
M4_\`3-ZZ(#`KG]?_`./^U_W37/B?X;.C"_Q4<S<'$EGCO,O_`*"U&M_\BI?>
M]M+_`.@-2SC]Y8G_`*:C_P!!:C6_^15O?^O:7_T!J\M;GK2V/F+^'\J^B_@%
M_P`B3J'_`%_M_P"BTKYT_A_*OHOX!?\`(DZA_P!A!O\`T6E>NMSQI;'HV<"K
M-H,[V_"JV1C%7+9<0CWYK4R)J***`"BBB@`HHHH`AN4WQ].0<TRU&"Y^@JS3
M%C5&)48)ZT`/HHHH`****`"D/0TM%`&:HP?PJQ:_?;Z"H.YJQ:C[Y^E`RS11
M10(****`"BBB@`HHHH`****`"N*U7_D/W'_74?\`HL5VM<7J?_(?NO\`KHO_
M`*`M<F,^!>IV8+^(_0J*H-YN/4'].:XKXL_\B3">WVQ/Y/7;8Q=$GKV_6N)^
M+0QX*@][F(_H]<5+XT=U;X&>)'[IK[$\%_\`(C:#_P!@^#_T`5\=G[IK[!\#
M?\B%H'_8/@_]`%>K'<\F>QT%%%%69B'H:X%1FTC';'\UKOCT-<&A/V=![+_Z
M#7#C/L_,[\#]KY'@OQ'0)X\U''\0B;\T6KOP=_Y*CI/TF_\`1354^)//CJ^/
M_3.'_P!%K5OX._\`)4=)^DW_`**:M:7P(RJ_'(^JJ***Z3E"BBB@`KG?$!Q?
MVBX/*DY[<$?XUT58/B#_`(^+/_@7\UK#$_PF;X;^*CF+C/F6('/[[_V5J37/
M^15OC_T[S?\`H#5,1\T`_P"FI_K4&M#/A6^_Z]IC_P".-7E+<]>6Q\Q_P_@*
M^C/@#_R)5_\`]A!O_0$KYS_A/TKZ,^`/_(E7_P#V$&_]`2O76YXTMCT0C#$^
MC5HQKMC4>@JC(/W[`]WK0K4R"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@#/=0LK#'>K%J/E<^]170Q-GU%36G^J/^]0!/1110`4444`%%%%`!1110`44
M44`%<7J?_(PW&/[P_P#0%KM*X_4O^0[<?[P_]!6N7%_`O4[,%\;]"@Q!N`>V
M#_[-7%_%L8\%0#_IXB_]!>NR!_>'V4_S-<;\76'_``AT2]UN8?\`T%JX:7QH
M[JWP,\1/W37V#X&_Y$+P_P#]@^#_`-`%?'Q^Z:^P?`W_`"(6@?\`8/A_]`%>
MK$\B9T%%%%60(>AK@X\&W3_=0_IBN\/0UPD?^HC_`.N<?\S7#C.GS._!?:^1
MX-\2?^1ZO_\`<B_]%K5OX._\E1TGZ3?^BFJG\2.?'-_G^Y%_Z`*N?!W_`)*E
MI/\`NS?^BFK2E\",JOQR/JJBBBNHY0HHHH`*P/$9Q):MZ!C^JUOU@>)>L'^Z
MW_H2UAB?X3-\-_%1S\G^MB'I,P_G4.M_\BM?`?\`/I-_Z+:IY>9H_:9OY&JV
MM'_BEKS_`*]9O_1;5Y2/7EL?,@^[^%?1?P!_Y$J__P"P@W_H"5\Z#[OX5]%_
M`'_D2K__`+"#?^@)7L+<\9['I<HQ>+GN15RJ\Z_OXF]\58K0R"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@"O=KE%([&EM1B(_P"]4DR[HF'?&13+;_4_
MB:`)J***`"BBB@`HHHH`****`"BBB@`KD=2_Y#5QC^\/_0%KKJY/4?\`D,7/
M^^/_`$!:Y<7\"]3KP?QOT,@$"5E[^3N'TW&N-^+:G_A%<]A=18_[Y:NO.1>;
M3P3;X_\`'ZY?XKX_X0R?U%S%_.N"E\2]3T*J]Q^AX8?NFOKSX>_\D\T#_KRC
M_E7R&>AKZ\^'O_)/-`_Z\H_Y5ZL=SR);'2T445H9B'H:X11BWB([PK_.N\/0
MUPZJ/LT(_P"F(_F*XL9T^?Z'=@NOR/`?B1_R/6H?[L?_`*`*N_![_DJ6D_[L
MO_HIJB^(T"MXXU%B3G$?_H`JY\(H%3XGZ4P)SME_]%M6E+X$9U?CD?45%%%=
M)RA1110`5@^(QGRO^N;G]5K>K#\0#/E_]<W_`)K6&(_ALWPW\5'/2C]]&1_S
MWQ_XZ:JZUC_A%[P#_GUG_P#0&JY*O[].3_KQ_P"@FJNLJ#X:O`>]M/\`^@-7
ME+<]:6Q\Q#[OX5]%_`#_`)$J^_Z_V_\`0$KY^%LFWJW2OH3X#((_!E\!G_C_
M`&Z_[B5ZZW/'EL>I.NY?<'(IP^F***U,@HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`*C@7;'CT)_G4E(*`%HHHH`****`"BBB@`HHHH`****`"N4U$XU
M6Z_WQ_Z`M=77*ZDH_M*[/^V/_0%KFQ7P+U.K!_&_0Q7&;\>\`Q^+FN3^*O\`
MR)]T>WVF+^==@$`OT//^H3_T(UROQ1C#^"Y@2?\`CYC_`)FO/I+WEZGHU?@?
MH>$'I7UY\/?^2>:!_P!>4?\`*ODTVR8ZM7UG\/QM^'^@@=K*/^5>K'<\B6QT
(E%%%:&9__]D`
`




#End
