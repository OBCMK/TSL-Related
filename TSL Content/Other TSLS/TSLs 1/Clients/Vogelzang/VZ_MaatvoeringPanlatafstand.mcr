#Version 7
#BeginDescription
Deze TSL plaatst een maatlijn op een bepaalde afstand van het element. Voor de tussenmaat van de panlatten








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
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
* Revised: Anno Sportel 050704 (v.1.00)
* Change:  First revision
*
*/

Unit(1,"mm"); // script uses mm
double dEps = U(0.1);

PropDouble dDimOff(0,U(300),T("Distance dimensionline"));
PropDouble dTextOff(1,U(0),T("Distance text"));

PropString sText(0, "Panlatafstand", T("Description"));

PropInt nStartDim(0,1,T("Start dimensioning at tile nr."));
PropInt nNrOfTiles(1,3,T("Number of tiles"));

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String sArSide[]={T("Left"),T("Center"),T("Right")};
int nArSide[]={_kLeft, _kCenter, _kRight};
PropString sSide(1,sArSide,T("Dimensioning side"));
int nSide = nArSide[sArSide.find(sSide,0)];

PropString sDimStyle(2, _DimStyles,T("Dimension style"));

if (_bOnInsert) {
	Viewport vp = getViewport("Select a viewport."); 
	_Viewport.append(vp);

	showDialog();
	return;
}

Display dp(1); // use color red
dp.dimStyle(sDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
int nZoneIndex = vp.activeZoneIndex();

Sheet arSh[] = el.sheet();
Sheet arShToDim[0];
for(int i=0;i<arSh.length();i++){
	if( arSh[i].myZoneIndex() != 5 )continue;
	
	arShToDim.append(arSh[i]);
}

DimLine lnMs(el.ptOrg(), el.vecY(), el.vecZ());
Point3d arPtSh[] = lnMs.collectDimPoints(arShToDim, nSide);

Line lnY(el.ptOrg(),el.vecY());
arPtSh = lnY.orderPoints(arPtSh);

int nStartIndex = nStartDim - 1;
int nEndIndex = nStartIndex + nNrOfTiles;
if( arPtSh.length() < nStartDim )return;
if( arPtSh.length() < nEndIndex ){
	nEndIndex = arPtSh.length();
}

Point3d arPtToDim[0];
for(int i=nStartIndex;i<nEndIndex;i++){
	arPtToDim.append(arPtSh[i] + el.vecZ() * dDimOff);
}
if(arPtToDim.length()==0)return;

DimLine dimLn( arPtToDim[0], el.vecY(), el.vecZ() );
Dim dim( dimLn, arPtToDim, "<>", "<>", _kDimDelta );
dim.transformBy(ms2ps);
dp.draw(dim);

Point3d ptText = arPtToDim[0] - el.vecY() * dTextOff;
ptText.transformBy(ms2ps);
dp.draw(sText,ptText,_YW, -_XW,-1,0);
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
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"J4L
MSNQ"MM7MCK5F:01I_M'@52[4`.621",,?QYJY&XD0-^=4JDMY`DFT]&_G0!<
MHHHH`****`"BBB@`K.UW_D"W/T'_`*$*T:P_$-Z([66T\LDNJG=GI\W_`-:J
MA.,)Q<NZ*IU(TZD93=E=?F9ND$_83S_RT;^=7LU0TC_CQ/\`UT;^=7Z^:QG^
M\5/\3_,]6I\;]0S69KY/]C3<]U_F*TZS-?\`^0--_O+_`#%8T_C1>'_C1]4=
M78_\@^V_ZY+_`"%6*@L?^0?;?]<E_D*GKZA;'CS^)A1113)"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`*;(XC0L:'<1KEJHR2&5LGIV'I0`%S(Q9N_:BD`Q1].M`Q:2E(96*L,$44`
M6//D\M62%I3G#;2!C\S59]4\N^ALVM9!<3(\B)O7E5*ACU[;U_.I(9/+D`)X
M;BN`\0>(C:_'GPMI0/R/83J__;3)'ZPK2L-22Z?F>BQ2RN^'MGC&/O%E/\C4
M]%%,3=^@4444""L#Q'9R/%)=`IL5%4@DY^]_]>M^L[7?^0+<_0?^A"G&G&I.
M,9=T.-*-6I&,NZ_,P=(_X\3_`-=&_G5^J&D?\>)_ZZ-_.K]?-XS_`'BI_B?Y
MGK5/C?J%9FO_`/(&F_WE_F*TZS-?_P"0--_O+_,5C3^->I>'_C1]4=98_P#(
M/MO^N2_R%3U!8_\`(/MO^N2_R%3U]0MCQY_$PHHKF[_Q/YUTVFZ!&FH:@/OL
MK?NH!ZNW3/\`L]:9)TE%5;"*ZAM56\G$\QY9E7:/H!5J@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`IDDBQKEOP'
MK22RK$.?O'H*I/N=MS')H`5W,C%C^%)@4`8HH`*M00[/F;[W\J((=N'<?-V'
MI4]`$,\>],C[PJA-*8XBR@,V0`"<#DXK5JA>Q*HW,2$)!X]0<TF5&W,KE?SU
MSLD4QL>`&Z'Z'O7CGB;POXPU'XWV.OV>F-+8VTUOLE$\8S$FWS#@L#U9N.]>
MOFX652C02$_Q1E02`>YYZ4Z*14U2U96&PPR`$=,93%"8YQMK8V:***9`4444
M`%9VN_\`(%N?H/\`T(5HUG:[_P`@6Y^@_P#0A6E'^)'U1KA_XL?5?F8.D?\`
M'B?^NC?SJ_5#2/\`CQ/_`%T;^=7Z^8QG^\5/\3_,]*I\;]0K,U__`)`TW^\O
M\Q6G69K_`/R!IO\`>7^8K&G\:]2\/_&CZHZRQ_Y!]M_UR7^0HN[NWL;62YNI
MXX((QN>21L!16!X@\7Z5X,\+PZCJDVT>4HBB'WY6VCY5%<!I&BZ_\6+I-:\3
M"2P\.JP:TTS/$X_O-WQ]:^H6QX\_B9L'7-8^)5\;;P[+-IWAF-BESJ3)M>[]
M5A]![UTRBS\)2Z-H.E6*0VMVTD89>JL%R&/J2>I-=%;6T%I;1VUM$D4$2A41
M!@*!V`KS_P"(>H2:?XT\!M&[()-0DC?'=64`C]:9)1N/"?Q2-].UOXTM!;NY
M,8>$Y09X'2K"Z)\6D''BC16^MH?\*]$N[N"QM);FZG2""-=SR2'"J/>N5N?B
MIX)M<[M?MG/I$&?^0H`J0V7Q/26/S=7\/O&``_\`H[@FNSL!>+91B_>)[G!W
MM""%//;/M5'0?$VD^);9KC2;L7$:]3L9<?F!6O0`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%133"(>K=A233B/Y1RWIZ55))8D
MG)/K0`$ESN;K112$XH&+5B"'`#N.>P]*2&#D.XP>PJS0(****`"HKB$7$#1D
MXS@@^X.14M0W*,\#*G)XX]1GD?B,TF..Z*&`I)RF\X7.>#^/?O5<1"&\M(EY
M"0.HS[%*O7%E%\\Z1Y)4?N\<?EZ]/R%>9ZG\4+/1O'=KX9N--NYKM3';><C+
MM=I?+(;DYQZT(N5K:,]5MY-\>#U7CZU-5".3RW#=NAJ_3,PHHHH`*SM=_P"0
M+<_0?^A"M&L[7?\`D"W/T'_H0K2C_$CZHUP_\6/JOS,'2/\`CQ/_`%T;^=7Z
MH:1_QXG_`*Z-_.K]?,8S_>*G^)_F>E4^-^H5F:__`,@:;_>7^8K3K,U__D#3
M?[R_S%8T_C7J7A_XT?5%W7O"&D^,O#5O8:K"6`B5HI5.'B;`Y!K@-*\3:S\+
M-230/%@EN]!9PEGJP4XC']UO8<5Z[8_\@^V_ZY+_`"%-U'3K+5;&6SU"VBN+
M:12'CE7((KZA;'CS^)DMM<P7EO'<6TJ2P2*&21&RK#U!KRSXN,&\6^!(CN_Y
M"#-\GWOX>E3VV@>(?AI/-)H*OK'AGF5]/=P)K?U,9/WOIWJAXKM+WXF?V!XB
M\$7]N9-.E)*W!VM"_'#+U!&*9)ZO?6%KJEC+9WL"SVTR[9(W'#"LS2_!WAS1
M>=.T6SMSZK$"?S-<.GA_XNLV7\4Z4@8Y(6$G;[#BM&W\-_$8G]_XSM5_W;$-
M_6@#OXX8H01%&B`]=J@9J2N6@T'Q.B*)O%ID8=2+!!G]:Z.UCFBMD2XG\^4#
MYI-@7=^`H`FHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`J
M":X$?RKRW\J)I]OR(?F]?2JHXSF@`(R<GD]:6DR,TY8FE(`!`'4^E`QHW,^U
M02?:KD4(3!;EOY4Z.-8QA1]3ZT^@04444`%%%%`!1110`5XEXN\/B3]HGPU<
M!,Q36WGMS_%%O/K_`+E>TR.Z`;8FDSUVD#'YFN<U"V2?QGI5V\3+<165TD<9
M9<L"T.6'/;`_[ZI7*46S6QFK=N^Y-IZK5%9',A1X60CJ21_0U*C%)0W;H:8F
MK%^B@<C-%`@K$\0WJQVDMKL)9U4[L\#YO_K5MU@>([.5XI+I2GEJB@@GG[WT
M]ZEN:E'V>]T2W44H.EO=?F9^D?\`'B?^NC?SJ_5#2/\`CQ/_`%T;^=7Z^>QG
M^\5/\3_,]FI\;]0K,U__`)`TW^\O\Q6G69K_`/R!IO\`>7^8K&G\:]2\/_&C
MZHZRQ_Y!]M_UR7^0J<C(P:@L?^0?;?\`7)?Y"IZ^H6QX\_B8A!QA<#\*YZ7P
M;IZ:XFL:<TFG79<-<&V.U;D>CKT/UKHJ*9(@'3DTM%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!5:>XQ\B'GNWI23SDML0X'=JK@<=
M!0`H'0T&CJ<#J>E6(;;&&DQG^[Z4`1Q6[.=S#:OZFK@`4``8`I:*`"BBB@`H
MHHH`****`"BBHKB5H82ZJ&;(`!.!R0.OXT#2N[(EKS37_$1M?CQX7TH$;9-/
MG5_^VF2/UA6O1$N5W!)08I#T#=#]#T->'^+?"_C"]^.MEKUGI4LEA;36_ERB
M5!F)-OF'!;/5FX[T`TUN>WW,>1Y@ZCK5:M&J,L?E-C^$]*!$UK)N383R.GTJ
MQ6>CE'##M5\$$`CH:`%K.UW_`)`MS]!_Z$*T:SM=_P"0+<_0?^A"M*/\2/JC
M7#_Q8^J_,P=(_P"/$_\`71OYU?JAI'_'B?\`KHW\ZOU\QC/]XJ?XG^9Z53XW
MZA69K_\`R!IO]Y?YBM.LS7_^0--_O+_,5C3^->I>'_C1]4=98_\`(/MO^N2_
MR%3U!8_\@^V_ZY+_`"%3U]0MCQY_$PHHKSSXL?$)_`^AHMD%;4[K*P[AD(.[
M$=Z9)V]_JNGZ6H:_OK:V#?=\Z54S],GFL^V\9>&[R3RX-<L&?LOGJ#^IKY\\
M/_#'Q=\2G.N:_J,EO;3?,DD^69O]U>PK=N_V;98K4O9>(?,N!T5X-@_,$T`?
M0".LB*Z,&5AD,#D$4ZOFGP+XTUSX>>-3X4\123RV)E$&V0D^43]UT_V37TL.
ME`!1110`4444`%%%%`!1110`4444`%%%%`!1110`56N)NL:=>Y]*=/-L^5?O
M']*J`9'/ZT`*!3E5G;"C-$432G(X7/6KJ(L:X44`1*D=NNYC\Q[TW[7D\)^9
MJ*X8M,?]G@5&HH`MQW2L=K?*?KQ4_45G8%`++]TD?2@#1HJDMS*O4!A[\5,M
MTI^\I7]:`)Z*:KJW1@:=0`4444`%1SB,Q'S3A`0?R.14E1SQ^;$4!P<@@^X.
M1_*DQQW1"US'(K1O!(Q_CC*@X'J?4?3^E,)4ZE:%""A@DVD=,92IRZ;?,5HM
M[X4-NX)YXSW[U66(07UE$"2$MY%!/L8Z$5*UB_3)8Q(F._8T^BF09QR#@C!J
MS;29RA[<BDN(N?,`_P!ZH%8JP9>H-`&A6=KO_(%N?H/_`$(5H*P901T-9^N_
M\@6Y^@_]"%:4?XD?5&N'_BQ]5^9@Z1_QXG_KHW\ZOU0TC_CQ/_71OYU?KYC&
M?[Q4_P`3_,]*I\;]0K,U_P#Y`TW^\O\`,5IUF:__`,@:;_>7^8K&G\:]2\/_
M`!H^J.LL?^0?;?\`7)?Y"IZ@L?\`D'VW_7)?Y"IZ^H6QX\_B85\U?M`$O\1=
M(B))0VL?RY]9&KZ5KYH_:`M[F?XA:<L,3L[VJ)#M'5MQZ?G3)/I"RC6*PMXT
M4*JQ*`!V&*GKYI;1_C88P1<:B4\M=N)4Y'84W^P_C?\`\]]0_P#`A*`)_P!H
M=$C\;:)+'A93;98KP>)#BOH;2W,ND6;MG<T"$Y_W17R%XTT_QI#JE@WBU;F2
M=@L=N\N"<;LX!'O7UYI2E=(LE8$$0("#U^Z*`+E%%%`!1110`4444`%%%%`!
M1110`4444`%132B,8'WCTITL@B3)Z]A5(DR-GJQ]*`&_Q$DYS5B*W+'<_P!W
MT]:?#!L^9^6_E4]````,#I1110!2N`//./QIE*QW.6]324#"BG0KOF`/(ZFK
M?DQ_W!0!2HJW]GC_`+OZTAMHS_>'T-`%3`/6GK*Z]&./SJ<VJXX9A[TAM1V<
MT"&K=$<,H/TJ5;B-N-V#[U$;0_\`/0?E2&T?LX/U%`%L$$9!S4-RC26[*O))
M&1ZC/(_$9J'[-*O*L,^QQ3U^U(.0&^IH&G9W$-K;@O+Y(8%`-FWCOT'8G/Z"
MO.=4^*=IH?C^S\+7.F7DUZOEVOG*Z[':7RR&Y.<>M>F+(Q^]$P_(UX]XIT$7
M/[1WA:Z\O,4MJ9G_`-Z(.<_^@4K#<VU9GLM%%%,D0@$$'H:HRKY3[<<=C5^H
MIX_,3C[PY%`$5K)R8R?<5!KO_(%N?H/_`$(4`E6ROW@>*I:_?@64EN(\^8BM
MNST^;_ZU5"I&$XN7=%4ZD:=2,INRNOS,[2/^/$_]=&_G5^J&D?\`'B?^NC?S
MJ_7S6,_WBI_B?YGJU/C?J%9FO_\`(&F_WE_F*TZS/$!`T:8DXY7_`-"%8T_C
M1>'_`(T?5'66/_(/MO\`KDO\A4]06/\`R#[;_KDO\A4]?4+8\>?Q,0C(Q5.\
MTC3M0GAGO+*">6$YC>1`2I]JNUY[\0?BOI_@.YCLGLY+R]DC\Q8U?8`"<<G!
M]*9)Z#[8KG/$7CSPWX60G5-4A24#(A0[I#^`_K7@=YXX^)'Q)NFM=$MKBUM3
M_!:`JN/]J0UQGC#P=JOA'4;"#7)!)/=1"4@/N*\XQF@#I_B5\38O&>NZ3)I4
M<L-O92;D\W&6?=UQ],5]26$S7&G6T[?>DB5S]2`:\*\3_!:35+7PY<^&H((H
MQ;QB[W-M8G`)?GJ?:O=K.W%I906RDD11J@)[X&*`)Z***`"BBB@`HHHH`***
M*`"BBB@`IKNL:EF/%.JK,#+<"/.`!F@"/$EP^??\%%6HH5B'')/4GJ:<NU`%
M&![4Z@`HHHH`*9,VR%CWQ3ZKW9_=@>IS0!6'2BE'2DH&6+4?>;\*LU%`NV$>
M_-2T""BBB@`HHHH`****`"BBB@".1I%`V1[_`%^;&*R+C3);CQ+8:P80&M+:
M>#;OZ^8T9S^'EG\ZVZ0D`$GH*12:70C224MB2'8/7>#4@8-T(/TK/DD,IR>G
M84BY&""<BF)NYI45'#)YD8)Z]#4E`BI<QA6\P<9X-86LV[/!),&4*J@8/7[W
M_P!>NG(#`@]#6%K2&/3YE/8#!_$4XTXU)QC+NAPI1JU(QEM=?F9VD?\`'B?^
MNC?SJ_5#2/\`CQ/_`%T;^=7Z^;QG^\5/\3_,]:I\;]0H4!IH00"/-7@_6BE3
M_7P?]=5_G6='^)'U1G+9F_THHHKZ<\P*^9_VA$,WC_3HMVW?:*F2.!EC7TN0
M",&N,\4_#72/%GB&PUB]DF6:TP-JXPX!R`:`/#;>#XH?"[BWBE>PP'/EKYT)
M'7Z@US?COQU-X\U?3KZXMDM9;:`1N%/!.[.:^R-HV[2,KTP?2N+\3?"GPIXG
MC8SZ>EK<GI<6PV,/PZ?I0!QOB3XSP^'K;P];Z/\`9[]9K>-KEF)W*,`8P.AK
MV2WF%Q;13*,+(@<?B,U\F>.?A7J/@_7K"WM/-U"UNY,0ND9)!W?=..^,5]7:
M?"UOIUK`WWHXE0_4`"@"S1110`4444`%%%%`!1110`4444`%,:)'.64$^M/H
MH`:J*@PJ@4ZBB@`HHHH`*IW7S2@>@JY5"0[I7/O0`@Z4FW<0/7BEI\*[IE]!
MS0,N@8`%%%%`@HHHH`****`"BBB@`HHHH`0GCI5&XORD3!K.YR5/`"D_7K5^
MJ=T)(C))&(FWK@B1RN,>G!]:3+IVO9H@C?S(P^TKGL<9_2G&F0KMCQN!R2>.
MG/I3S0A2W=BS:?ZIO]ZK%0VPQ#^)J:F2%9FOH&T>=NXQ_,5IUG:[_P`@6Y^@
M_P#0A6E'^)'U1KA_XL?5?F8.D?\`'B?^NC?SJ_5#2/\`CQ/_`%T;^=7Z^8QG
M^\5/\3_,]*I\;]0I4_U\'_75?YTE*G^O@_ZZK_.LZ/\`$CZHSE\+-^BBBOIS
MS`KPGX\>)]>T+5--M]+U62VBEB9BD38;.<<U[M7S)\752Y^-EE!=G%N1;J3_
M`+.>:`.L^$!^(UYJ<=_K-U<2:(Z$$7;<D]MHZU[>>E,BC2*)(XQA%`"@>E/H
M`^;=6\4>*_AW\6KE]2NY)]/O+C>(Y6+(\#-P5ST*CCCTKZ.@GCN;>.>)MT<B
MAT;U!&17S]^TF(_MVA$?Z_RW_P"^<_XU[?X7WGPGHYD^_P#8H=WUV"@#6HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`$8[5)]!6<*NW'^H8>O%4P
M,"@!:FM1EF;T&*@(R"*M6JXB)[L<T#)Z***!!1110`444$XH`****`"BBB@`
MJA=%(YF,D3R!DQD1%MGZ=ZOU5G>9S)%$R)L7)+H6SGTY%)ET]RM&5*`HI5>P
M*X_2G$C-1P,6B&XY()!/J<]O:G-UH0I*S:+UO_J1^-2U'`,0)],U)3)"L[7?
M^0+<_0?^A"M&L[7?^0+<_0?^A"M*/\2/JC7#_P`6/JOS,'2/^/$_]=&_G5^J
M&D?\>)_ZZ-_.KS,J*68@*!DD]J^8QG^\5/\`$_S/2J?&_46E3_7P?]=5_G4'
MVNW_`.>R?G3H;B&2YMU6568RKP#[UG1_B1]49R^%G24445].>8'6O$_CIX$O
M-42W\3:3%)+<VJA)TC&6VCD,/I7ME%`'@W@GX^6=OIJ6'BB*87$"[1<Q+G?C
MU7L:Z:]^/W@ZWM3+;-=W,G:,1;?U-;?BCX<^!]1$NI:MIMK;%1F2Y1C%Q[X(
M'Z5Y-*WP0TC4$7R[^_`ZLI9X_P`>10!DV::W\:?B,EU/&PTN"3)!&%AA!^[G
MN37U'##';P1PQ+MCC4(JCL`,"N7\#:[X1U72Q%X6>W2*(8,"J$=1[CJ?K764
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!7NC\JCU.:KU-=']X
MH]!4-`Q#TYXJ]&NV-1[52"[F`]36A0(****`"BBB@!DL@C0MW[51)9VRW)J>
M[/S*/QJ&@!\,GE.!_">*NUFG[RCN36E0`4444`!Z5FS75I<F9)$5_+'REHR<
M9&?2M*J[/%&9V).>-WY<8I,T@TKE2(EHU)7;[4XTB,'4,#Q2FFB7N7X^(E^@
MIU(/NCZ4M!(5A>(KTQVTMH(P=Z*V_=T^;TQ[5NUR6M&YO)Y'185C5O*^9CGA
MR,]*PK5_8\LD[:H5JW-%TMTU]PW2/^/$_P#71OYU9N@3:2@==IJKHQW:<&]7
M8_K5R;_42?[IKQ,59XF?^)_F>Q4^-^I.\-TC`-`PW'`^=?\`&I([2Z,\1:$J
MJNK$EQP`?K6O(@D0J>]-A<LF&^^O#5ZL<!2C)25]#SW7DU8DHHHKM,`HHI,@
M]^E`'SK\:_$6I:_XSM?!FFR_N@41T4GYY6['V%=AH'P"\,6NDQIJ\<]U?,O[
MUQ,553_L@5YY\0U?PA\<K?7KE?,M6N([D;?08R*^CM*UBPUK38;^PN4EMY1E
M6S_/TH`^9/&OAVY^$7CBRO\`1;F9+67]Y$6;)`!^93ZU]0Z9>IJ6E6E]'G9<
M0I*N?1@#_6OGKX_:Y9:WXATG1+"19[BV+"78>%9B`%^M>_Z#:26/A[3;24`2
M06T<;`=B%`-`&A1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`4ISF
MX/M3*60YG?ZXI*!CX!F8<],FKM5;1>7;\*M4""BBB@`HHHH`IW9_>J/05'3[
MD9F/L`*90`J#,R#W%7ZI0#,ZGTS5V@`HHHH`*K26^^1G#_(2&8=\KT_S[5.Z
MED90Q7(QD=15+_3(Y8HT@C,2QL"1(0.V.,<=Z3-()]&1QIL#<YRQ/YT[O2(6
M*#>`&[@'(IR_ZQ?J/YTR'OJ:%%%%`@KF+G[DW_7PW_HVNGKF+K_5S?\`7PW_
M`*-KS\PVAZG5A/C*NB?\@Q?]XU=F_P!1)_NFJNDQ>38!-Q;#'DCUP:M3?ZB3
M_=->54FIUG);-_J=DW>39TE1N-KB0=.C?2I**^E/)"BD48&WTZ4M`"'ZU\F3
M)XM\2_$75M"TK5KQ;@W,A5&N&1-JD]?3BOK2LNU\/:39ZS<ZM;6$,=_<#][.
M%Y:@#YSO?@K\1-2</?S079C&$\V\R?UHM_@C\0;>W:.&YA@3_GFEX0&_*O</
M$_Q,\,^$=0%AJEU(MR5#&..,L0#T)J:^^(?AVQ\(Q^)7O0UA-D0[?O2,#@J!
MZ\&@#Y8\4>#=;\&:Q8PZMY8N9R)%>*7S"3N]?6OL?32[:5:-(2TAA0L3U)VC
M->2:9\4/`_CWQ#:V>K:1Y4Z2XLIKD!AN[<CI7LH&!B@`HHHH`****`"BBB@`
MHHHH`**QO$VNIH&C276`T[?)`G]YS_0=3]*\P'Q#\0J6S<EE7J3!'U_`5Z&$
MRROBH.<+6\SAQ68T,-)0GOY'M%%>-I\2/$"A5+1,QY):WZ#\*F'Q0UL*28K0
M@<`FW?+'_OJNAY'BO+[_`/@'.LZPKZO[CUZBO)A\4M5WJ#;6/JW[J08_\>J1
M?BM>XW-96C`G``++G\<FI>2XOM^):S?"/[7X/_(]5HKS%/BO)O(?3K=@!R1<
M%<?^.FM70_B!/KE_':0:."S99BMSG:@ZDC;_`))`K*>58NG%RE'1>:_S-:>9
M86I)1C+5^3_R.I/WR>^:*CC82*LBD%6&0:>3@5YQW%NV&(L^I)J:FH-L:CT%
M.H`****`"BBB@"E,<S-3*)&S*Y]Z*`)K89E)]!BK55[4?>-6*`"BBB@`JK,\
MSRM'%(D6T9)=-V[/IR*LDU0>[M;AY$DB+^7C&Z!CU'TI,TIIMW2(K=BT()))
MY&?7WJ6,9G0=LTR)BT2DJ5..E2PC-POYT(F6[+U%%%,D*Y_5[*6VL+FX29"`
M_F!3&>[YQG/O705F^(/^0%=?[H_F*2HPJSBIJ^J-\-)JK%+JT8VG\V@^O]!4
M\W^HD_W34&G?\>@^O]!4\W^HD_W37RT?B1W2.DHHHKZH\H****`"BBB@#Y=^
M(\(\6_':+1S\B&6*U+>V.?ZT[XPVL-OXKT3PAIL;1:?:1(JQ!N-SMRWUQ5GX
MK6E]X.^+EKXJBMC);-)'<(V/E++P5)]>*H:)-<_%'XUPZNEJT=HLJ2R`\B..
M,#@GWQ^M`$_QC\&Z;X'FT"XT:%H"4VLX;[SI@[OK7T=H%XVH>'-,O6)+7%K%
M*2>Y90:^;_C5XPM/%GB6STFP?=;V4AB>3/!<G!(]J^DM#M/L&@:=9[MWD6T<
M>X=\*!0!?HHHH`***0D*"2<`=2:`,W7-<MM`TXW=R&;+!$C7&YR>P_#)_"N:
M7XGZ20=]E?+C[Q`0@?\`CU<1XU\1C7M8/DR1-:0YCMU;OZO^./R`KF@L?0>0
M53DG/4U]3A,EI.BG73YG^!\UB\XJQK.-&W*O+<]C7XDZ(3@PWJG&>8U_HU2I
M\1?#S*"TLZ<X.82<?EFO%#(/FPB[CTP^./Z?C2B5,C$3;1PH60\FNAY#AGW^
M\Q6=8I;I?=_P3H_&'B)_$&L.\:/]FA^2W4[AA<\L1CJ2,_0`=JYT%1M^1]HY
M'S-R?RI(W$SO"H<R#!EPYXSVJ3YOOA9?1!N'->K2I1HP5.*LD>76JRJ5'.IN
M_P"O^&\AF_@_?#-U.\_*/QI0Z[@!YF%X50XR3[4_#?<S-CJY^7FN^CT2QT;P
M9)=ZU!/(URH>0QQAGMT/W#C(Q\V"?R/2N?&8VEA(<]38Z<!@*N.J^RI+7^K+
MYG`[7^Y^^RW+GY?\^U&]OOYEQT0;1S4:%)E!CV$/R3O(P/3':G\_?"9'W4`E
M/-=,)QG%3B[IG)5I3I3E3J*TD[-/HT'S'Y"[X'+DQ]:]?\':%)H^E"0JHU&[
M42R%E_U<?\*GW/?\?2O,=`NK2S\1627=I<W;LX*01,&\R0GY<Y/3//X>E>]0
M1LD3-)CS7^9\=,^@]A7S><9C"3>'IN]M_P#+_/Y'TV4Y74I4XXNK&RG?E].K
M_P`C*MY`'``(27)4'^%OXE_F?SJXHW2*OJ:KO;!]Y#%=^#TZ,.C?R_*K=N,S
M#/89KYZ33U1[9=HHHJ0"BJ&M:I'HNC7>I2H72WC+[`<;O09]S53POK__``DN
MBIJ8M&MD=V549]V0#C.<#OG\JGGCS<O4V6'J.BZ]O=3M?S[&U1115&)G2C$K
MCWI:DNE"R!O[W6F1()9`O;J:`+5NA2(9ZGFI:**`"BBB@`J"1X+=F>214+_W
MFQG%3U7D29)'DB5'W@`AV*XQZ<&DRH[E6-@\:LO0C@^M36^3<#T"FJT("QX#
M`G))QTSFK5M_K3_NT()6OH6Z***9(5F^(/\`D!77^Z/YBM*LWQ!_R`KK_='\
MQ6E'^)'U1MA_XL?5?F8VG?\`'H/K_05/,"87`Y)&`/4U7L&"609C@`_T%6;:
M=HY%NBJL!G"'L/\`XK_]5?)P2<U=V1W3OK8Z.BD5MRAL$9&<$<TM?4'EA111
M0`4444`5-0TNPU:W^SZA9P74.<[)HPX!]<&JVD>'='T*!HM+TZWM5<?.8HPI
M?ZGO7GWQ5^*[^#98])TN`2ZI-&'#L,B+/3CN:\Z'Q4^*LJ;X[%MH[BP_^M0!
MZ;?_``L^'FGZU#?WZB">>X+QQ27&U'<G.-OI7IBA54!0`H&`!TQ7QOXQ\3^*
M/$&IZ:_B6$P3Q8\DF'R^-W7%?7VELSZ39L_WC`A/UVB@"W1110`5Q/Q#\0_V
M?IPTRW<BXNE_>%1G9'W_`#Z?3-=7J6H0:7IT][<'$<2[B!U)[`>Y.!^->"ZM
MJ-QK&ISW=P9?,F;<X&,*.@4>V`!]!7LY/@O;U?:2^&/YGDYMC/84N2+]Z7X+
MN4FF8*TOF$G!V@QGI6U>>"]>M4LFFA@;[5*L4)24$;F!(Z]^#S6([,8W8&4E
ME*H-HYX^E>H:GXMT2[M=$$5X^;2]ADF!@D&U51LGE?<5]'BZU>DX>QC>][Z7
MZ:;'B9;A\/5YO;.UK6UL<+_PAGB#^T6T\6&ZY$7G;//3E,[<DYYY[5R>NSWN
MF:G+I!@:*^1@DNY@2"0"`,$CN*]OC\6:&_C7[;]O40-IXA#-&Z_/YF<<CT->
M7^(TMKKQ]K.KQSQ20M*!"P&0?D4$_P`Q^=/+L96J56L1"R4;[-:WV/1JX?!8
M:#K+WFME>]WT,^SLEM+5+<"-W/S2/OY)[]OPJQM'WQ$,#A`'ZTF0?E+0;GY8
MXZ#_`#Q4]E:2:A>Q6]M%!))(PCC13U)[_3^F:[)RWE)GSTG.I.[U;_4Z7P/X
M?&H:B;R[C;['9XDDRQ82/V7'?Z>F!WKTYG:XMIXKJQ\U;A2LBL'P5(QM^YZ4
MFAZ/!I5A#80`&*WYD8#'F2GJ?P_P]*VJ^(S#&+$56VKKIZ?\$^TR_"_5:22^
M+=OS_P"`?.&KZ3/X;UZ?39DVP2G="\BGE#T/('T/N*B>2-$:9E@*H,*`>M>R
M_$/PL/$>@,\$>;^T!D@P.7'\2?B!Q[@5Y!X:TBY\7:U::;@I#&-]Q(!]U!U/
MUZ`>YK+!YS+`T)X>UW]CY]/EOZ'NXO(J6=UJ>8.2BEI6Z;+22\Y)<OK\S7\-
ME?#&BR^,;V!9+J9C!IL+#`W'.YS[``C\_4&MJYL?B#)H$GB&;7&A*QF?[(IV
MD)C/0#&<<X/\ZO?%?2)X]'TB6PMLV5@S(T:+D(,+MR/3Y2/QJIJ_Q#F\5Z0=
M%T'2;HWEXOERD@$(I^\!CMVR<8%>!-VE*-23OOZM[O[SZFBY5Z=+$8>G&S=G
M>S4(1T4==E;5V+^G>.G3X?G6KY%DNXY#;A1\HE?M].#D_0UFQ?\`"=PZ0_BM
M]414C3SC8MPICZ_=QCH<^OOFJOB[PW<:/\/]+M8E,OV:8R7109&Y@>?H#Q^5
M2^(OB'%J?@R6STRQN4,H6.YF=0$C!_A!!Y)QCZ9HG-K2HVFE][(H8:$VJF#I
MQE&<VFVDTHIZ+7:^_?9%WPYXMO='^'MYKVJ7,U[<2W)AM4F<D$@<?AG<3]*S
M;F^\3MH1\02>,K9+G:)1812KD*>VT<9P>F#2^)]$N[?X9^&FB@>2&W_?7"*.
MGF#<"<=N2,^])%=>%-7D@M_#W@J:]NG(\Q9)&1(_JP8_F<"H;EI!OHN^[]-S
MHITZ'O8BG"]YROI%I1B[)/F:44UK<O\`BCQ3+J_PCM+F?"W-[,(9`O`8HQ)(
M]CM'YUOP>&M5E\#Z'9:;K#:4T,(EF=`<L6&[&01T)-<QX]L(AJ'ACPO:6Z01
MYW-%$254R.`<$\GD-U]:/B'XTEEO9/#=EYEM9Q,([J9!EG'&54<<#Z\_3K;F
MHN3J:V27ZG-##SK0HT\(E%2E.>J325^5::WTV7_#E/2F\3:MXJ_LW3/$U[?6
MD#`W%X'9(P,\XY.?0>OTYKJ_$$GB?4?$,MJ-2C\/Z-$OR7+R(&F/'/7/KCH,
M#UJ'PAXIT.*PDT?P]IE\)HK>2?=-&O[QE7JQ#$DDX%<7X9U#1+V:]N=?L+W6
M-;ED)AB"E@PQ['CG.<\`=*E.,8I<V_F[>G<UE3JU:LZCI)*FDDN6+D[_`&K7
M45MUT2Z'4>"=:U2Y\5:AH\NKG5[&WC,BW)&>05&0>N.3W/3BL_PU=>*O%.MZ
MR=-UEK:T#%?,DRXC5F)4(OK@=>PSZU%X"F6R\.>+-;V)'*(ML:(,;"0Q``[#
M)7\JZ+X4VRZ;X,N]2F!'FRO(3_L(,?S#55*\^2+>FK^1&.5/#?6*L(+F7)%7
M2^*UV[;7^17\!ZSK8\8ZGH6H:BVH6]JCYE?G:RL!D$\XY/%,.K>)?'NKW:>'
M[[^S=)M&V"?)!E/KD<\]<=AC-5?AK97&H6/B?4@"+F[5HHV/]Y@S']2M5?`G
MC*'PQI=SHMUIE[)J/V@M'%%'R[$`;3GD'(]*4)^[%3;2=_\`@(*^'2KUZF'I
MQE4@H*UE;5>]*VWEY%OPUJ?B6^^(L>E:GJ,I73T99TB8A)=N0&([Y++7K5>6
M_"LSZKKNOZ]=`"69@G'0%B6('L,+7J5=6%NZ?-?=GAY_RQQ:I**7+%)VVO:[
M_,0BJ,D"[V2%'8J/F+7#KC/YU?JM/%)YRRQSQQ<8(9,[OKR/\_6NAGD4W9[_
M`-?(J1`JH!55('13D"K5K]]OH*JQ-N0$L&]P,`U;M1]\_2FB9;EFBBB@D@O(
M7N+5XHWV,V,'\:Q;G0KR>W>,7"9(_B9L5T-%92I1E-3>Z,94(2FJCW1RMO;-
M;;DG928FP`O0'`Y]S6Q8:>D8\Z5,2,Q?!/3T)'K3X;`B\EGE((\PM&H[>Y]_
M\_2_7)AL&H3<Y?([JM9R5D%%%%>@<X4444`%(3C'7GT%+7RU?>._B#J'C34M
M(T+4KF>1;F010Q*,X4\X![4`2^-%6S_:#M[C7`39-=0N"XX,?`'X9KZ>1D=%
M=&5D(R"O(-?)&O>$_B;XFO([O5]&U&YGC38KE`"!6OI\?QFTJP2RL[754@3[
MH*@D?C0![!\1M-\$7^HZ.?%5U]GN5D_T;#$;^>A]LUZ`@41J$QM`&,>E?&WC
M)_&4FIV)\7BZ6XX\@3+@XSSBOL#2@PTBR#EBP@3.[KG:.M`%NBBB@#C_`!IH
M6M>(/*M[3[,+.([]K2LK._3)XQ@<]^Y]JXI_AMKRH!Y43EC\VVX_QQ]*]EHK
MT\/FM?#P5."5E_7<\_$990KS=2=[^IXL_P`/O$:L2MF6.,+BY3'ZM41\!>(U
M(3^SYBHY)\Z/D_\`?5>W45T+/L3V7X_YG.\CPSZO[_\`@'A;>#_$:JS_`-G7
M0;H.%.!^%02^&M;@`+V%ZL:],PDY/Y5[W15K/ZW6"(>0X?I)_A_D?/4NEZE%
MA9+>Y5GY)-NW`_*N\\`:,+96U"7;]LDS%;(4P8UZ,Y!_$?0>]>DT5GB<YG7I
M.GRVOY_\`UPV44J%55$[V]!D4:Q1JB]!Z]Z?117BGK!69I>@:?H]U?7-E"$D
MO9?-E/OZ#T&<GZDUIT4FDW=EQJ3C%QB]'OYAUIB11QY$:*N>NT8I]%,BYP?B
MO2/$5S>P7NA:D8O*XDM7<JCD$G..AST(-59?"/B3Q1):Q>(Y[*TTRW8/]EL@
M<R'W]..^>YXKMI!^_8'N]:%8RH1DVW?7IT/2HYK6HPC&"C>.TK+F7S_7<:B+
M'&J(H"*,`#H!0D:1C"(JCT48IU%;'G78F!G.!FDV+_='Y4ZB@0@4#H`*CCMH
M(I&DC@C1W^\RH`6^I[U+10.[$VKC&!CZ48&,8XI:*!&9KVGW>HZ+<6NGWKV-
MTP!CG0D8(.<''8]*XJ#2?B*;!M-EN=-&X%&OW8M-M/49_P#K9KTBBLITE-WN
MSNPV/G0AR*,6KWU5[/\`KIL8?A7PU;^%M&6P@<RN6,DLI&-['OCL,`#%;E%%
M:1BHJRV.6M6G6J.I4=Y/5A52>-O.+FV%P",`?+\OY^M3SEEMY&3[P4E>.^*H
M175K%/'LD`5T8N<'EN,$^_6DVATXRW0B1&'*D`<G@=`.H%7+4?*Y]Z@F97<2
M1ME6'!]:L6G^J/\`O52,W>^I/1110(****`"BBB@`HHHH`****`"N;T_P+H.
MF>*[KQ):VFS4;E2K-GY1GJ0.Q/>NDHH`****`,37?">B>))K:75M/CN7MCNB
M9B1M/X5M`!5"@8`X`%+10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`%.48O%SW(JY5>=?W\3>^*L4`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`%>[7**1V-+:C$1_WJDF7=$P[XR*9;?ZG\30!-1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`UUW+[@Y%.'TQ110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%1P+MCQZ$_SJ2D%`"T444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
&1110!__9
`
#End
