#Version 8
#BeginDescription
Rafter is Beam0, Hip or Valley rafters is Beam1.

#Versions
Version 1.4 10.02.2023 HSB-17903 property bugfix , Author Thorsten Huck
Version 1.3 13.05.2022 HSB-15110 new properties to set a tolerance in width and height to reflect potential shrinkage , Author Thorsten Huck
v1.2: 09-04-18: No side cut added if planar to main surface.(AV)
v1.1: 02-05-06: Housing property and display added.(DR)


.


#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
//region <History>
// #Versions
// 1.4 10.02.2023 HSB-17903 property bugfix , Author Thorsten Huck
// 1.3 13.05.2022 HSB-15110 new properties to set a tolerance in width and height to reflect potential shrinkage , Author Thorsten Huck
//v1.2: 09-04-18: No side cut added if planar to main surface.(AV)
//v1.1: 02-05-06: Housing property and display added.(DR)
/// <insert Lang=en>
/// Select entities male and female beam
/// </insert>

// <summary Lang=en>
// This tsl creates  jack rafter housing tool
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "_TSL_JackRafterHousing")) TSLCONTENT

//endregion

//region Constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	String sDefault =T("|_Default|");
	String sLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
//end Constants//endregion

//region Properties
	String sDepthName=T("|Housing Depth|");	
	PropDouble dDepth(nDoubleIndex++, U(25, 1), sDepthName);	
	dDepth.setDescription(T("|Defines the Depth|"));
	dDepth.setCategory(category);
	
	String sTypeName=T("|Housing|");	
	String sTypes []= {T("|Normal|"),T("|Maximized|")};
	PropString sType(nStringIndex++, sTypes, sTypeName);	
	sType.setDescription(T("|Defines the Type|"));
	sType.setCategory(category);

category = T("|Tolerances|");
	String sTolXName=T("|Width|");	
	PropDouble dTolX(nDoubleIndex++, U(0), sTolXName);	
	dTolX.setDescription(T("|Defines the toelance in X-Direction of the tool|"));
	dTolX.setCategory(category);
	
	String sTolYName=T("|Height|");	
	PropDouble dTolY(nDoubleIndex++, U(0), sTolYName);	
	dTolY.setDescription(T("|Defines the toelance in Y-Direction of the tool|"));
	dTolY.setCategory(category);	
	
//endregion 

if (_bOnInsert) {
	showDialogOnce();
	_Beam.append(getBeam(T("Select male beam")));
	_Beam.append(getBeam(T("Select female beam")));
	return;
}


Vector3d vecX1 = _Pt3- _Pt2;
double dLen = vecX1.length();
vecX1.normalize();
Vector3d vecY1 =_Pt2-_Pt1;
double dW = vecY1.length();
vecY1.normalize();


Vector3d vecChX = vecX1;
Vector3d vecChY = vecY1;
double dChX = dLen;
double dChY = dW;

if (abs(vecY1.dotProduct(_X1)) > abs(vecX1.dotProduct(_X1))) {
	vecChX = vecY1;
	vecChY = vecX1;
	dChX = dW;
	dChY = dLen;
}
if (vecChX .dotProduct(_X0) <0)
	vecChX = -vecChX ;
Vector3d vecComp = vecChX.crossProduct(_Z1);  // points 'up'
if (vecChY .dotProduct(_X0) <0)
	vecChY = -vecChY ;

vecChX.vis(_Pt0,1);
vecChY.vis(_Pt0,3);

// make mortise
Vector3d vecNormal;
if(sType==sTypes [0])
	vecNormal=_X0;
else
	vecNormal=_Z1;

ChamferedLap bc3 (_Pt0-vecChX*.5*dTolX-vecChY*.5*dTolY,vecChX,  vecChY, _Z1, dChX-dTolX, dChY-dTolY, dDepth, 0,0,1,vecNormal);
_Beam1.addTool(bc3, FALSE);

Point3d ptEnd = _Pt0 + _Z1 * dDepth; ptEnd.vis(2);
Cut cutEnd(_Pt0+_Z1*dDepth, _Z1);
cutEnd.setAutoDimInfo(TRUE);
_Beam0.addTool(cutEnd, TRUE);

// trim off housing edges
Vector3d vec = vecChY.crossProduct(_Z1);
if (vec.dotProduct(vecChX) < 0)
	vec = -vec;

//vec.vis(_Pt0+vecChX*(dChX*0.5-dTolX), 2);
Cut cut2(_Pt0+vecChX*(dChX*0.5-dTolX), vec);
cut2.setAutoDimInfo(TRUE);
_Beam0.addTool(cut2, FALSE);

vec = -vecChX.crossProduct(_Z1);
if (vec.dotProduct(vecChY) < 0)
	vec = -vec;

if (!vec.isParallelTo(_Y0)&&!vec.isParallelTo(_Z0)){
	vec.vis(_Pt0+vecChY*(dChY*0.5-dTolY), 150);
	Cut cut3(_Pt0+vecChY*(dChY*0.5-dTolY), vec);
	cut3.setAutoDimInfo(TRUE);
	_Beam0.addTool(cut3, FALSE);
}


//Adding display
PLine pl1(_X1);
pl1.addVertex(_Pt0-_Y1*U(15));
pl1.addVertex(_Pt0+_Y1*U(15));
PLine pl2(_X1);
pl2.addVertex(_Pt0-_Z1*U(15));
pl2.addVertex(_Pt0+_Z1*U(15));
Display dsp (-1);
dsp.draw(pl1);
dsp.draw(pl2);









#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`%;`6D#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#WZBBB@!,5
MGZC_`*^#_=?^:UHUGZC_`*Z#_=?_`-EH`J449II-,15U,_Z&/^NT7_HQ:VLU
MA:D?]$'_`%VB_P#1BUN9I`&:,TE)0,7-)FBDH`*2C-&:`"L^;_CXD^H_D*OU
M0F_X^)/J/Y"@0RD-&:2@!;3_`)#5M_URD_\`9:W\5@V?_(:MO^N4G_LM;^*!
MC<4F*?BDQ0`S%&*=BC%`#,4F*?BDQ0`S%)BI,5R7C'Q.-*A-A9O_`*;(OSL#
M_J5(_P#0CV].OI6->O"C!SGL;X;#3Q-14Z:U9F^-/$^/,TFQ?K\MQ*I_\<']
M?R]:X*@DDY/)HKY#$XB>(FYR/O\`!X2GA:2IP^?FQ:***YSK"K>GV$FH3E%8
M1Q(-\LK?=C7U/\@.YXJ.SM)KZZ2W@7=(_J<`#N2>P'K6K=30P6XT^R;-NIW2
M2XP9W_O>P'8?CU-:TX)^]+;\S"K4:?)#?\O/_(;>W22B.WMD,=G#D1(>I]6;
MU8]_P':JE%%5*3D[LB,5%604444B@HHHH`****`"BBB@`HHHH`]WI,4M%?;G
MYL)6;J9Q-!_NO_[+6G67JO$T'^Z__LM`%,FFEJ:6II:F(K:B<VJ_]=HO_1BU
MOUSNH'_1E_Z[1?\`HQ:Z'-(`S1FDS29H&+FDS249H`*3-&:2@050F_X^)/J/
MY"K]4)O]?)]1_(4`,HHHI@.LO^0W;?\`7*3_`-EKH<5S]C_R&[;_`*Y2?^RU
MT-(8W%&*7%%`#<4F*=BC%`#<4F*=BLK7]<M]`TYKF;#2-\L46>7;_`=S4SG&
M$7*3LD73IRJ34(*[92\5>)(]`LML95[V4'RD/\/^T?;^?YUY'+-)<3/-,Y>1
MV+,S'DD]ZDO[^XU.]DN[J0O+(<D]A[#T`JN.U?)8W%RQ,[]%LC[O+L!'"4[;
MR>[_`*Z#J***X3TD+3XHI)Y4BB1GD<A551DDGH*96_'%_8EO_P!1*9?F/_/N
MA[#_`&R.OH..I.+IPYG=[(SJU.166[V_KL))LTNU>Q@97GD&+J93D'_IFI_N
MCN>Y]A5"BBM92OZ&,(\OJ]PHHHJ2PHHHH`****`"BBB@`HHHH`****`/=Z**
M*^W/S8*RM8.);?\`W7_]EK5K(UHXDM_H_P#[+0!G$TTFD)II-,17OS_HZ_\`
M7:+_`-&+719KFKX_N$_Z[1?^AK724@#-%%)0`44E%`PHS29I*!"YJC+_`*^3
MZC^0JYFJ4I_?R?4?R%`#:,TE%,"2P_Y#=O\`]<I/_9:Z*N=L/^0Y;_\`7*3_
M`-EKHZ0Q,4E+BB@!*3%.J&YN(;.VDN+B18X8UW.[=`*3:2NQI-NR*^IZE;:1
M82WEV^V-!^+'L![FO%M;UJYUW47N[@X'2.,'B->P'^-6O%/B67Q%J&X;DLXB
M1#&?_0C[FL/M7S.88UUY<D/A7XGVF4Y:L-'VE3XW^'E_F.[4H[4G:E':O+9[
M(ZBBM?3+***#^TKU`T(.((3_`,MW'K_LCO\`E]'"#F[(F=105V36,"Z7;QZA
M.H-W)\UK$P^X/^>C#_T$?CVYILS.[.[%F8Y))Y)I]Q/+=3O-,Y:1SDG_`#VJ
M.M9-6Y8[&,8N_-+=_P!6"BBBI+"BBB@`HHHH`****`"BBB@`HHJ:UM9KVZCM
MK="\LAPH%-)MV0FTE=[$^EZ9/JU\EM`.O+N1PB]R:[#_`(0;3?\`G\NOR6MC
M1]'AT:Q$$>&E;F63'WS_`(#M6ABOH<+EM.,/WJNW^!\EC<XJSJ6H.T5^/F:5
M%%%>J>(%8VN'$EM]'_\`9:V:Q=>.)+;Z/_[+0!E$TTFFDTTM3$0WI_<I_P!=
MHO\`T-:Z?-<K=G]TG_7:+_T-:ZBD`N:2DS29H`7-)124`+2$TF:*`"J4O^OD
M^H_D*NU2D_U\GU'\A0`VBDS24P)M/_Y#EO\`]<I/_9:Z.N;T[_D.6_\`URD_
M]EKI:0T)12T8H`:Q"J68@`#))[5Y!XU\6G6[DV5FY&GQ-U'_`"V8?Q?3T'X_
M32\>^+_M#2:-ITF8@<7,JG[Q_N#V]?7I]?/Q7@9EC>:]&F].I]3D^6\EJ]5:
M]%V\Q1TI_:F#I3^U>*SZ1#NU*.U)VJ]IFGM?SD%Q%!&-\TQZ(O\`4GH!W-)1
M<G9!*2BN9DVEZ>EQONKHE+*$C>1U=NR+[GU[#FIKN[>\GWL`BJ`L<:_=11T4
M>U/O;I9_+A@3RK6$;8H^X'=CZL>I/]`*JUL[17+'_ASGBG)\\ODNW_![A111
M4&@4444`%%%%`!1110`4444`%%%%`#D1Y)%1%+.QPJJ,DFO3/#F@+HUKOE`:
M]E'[QNNP?W1_4U3\)^&_L$:ZA>)BZ<?NT(_U8/<_[1_05U.*^@R[`\B]K46O
M3R/E,WS+VC="D_=ZOO\`\`9BDQ3\48KUSP2[1110`5A^(3A[;Z/_`.RUN5A>
M(SAK7Z/_`.RT`8I-(332::33$171_=Q_]=HO_0UKJLUR5R?DC_Z[1?\`H:UU
MF:0!29HS24`+FDHHS0`4F:,TF:`%S5*4_OI/J/Y"K=4Y?]=)]1_(4P&T444`
M2Z=_R'+?_KE)_P"RUTM<WIO_`"'+?_KE)_[+72TAB5P?CWQA_9T;Z3I\F+QQ
M^^D4\Q*>P_VC^@K2\:^+4\.V7D6S*VHS+^[7KY8_OG^@[_A7B[R/+(TDCL[N
MQ9F8Y))[FO)S'&\B]E3WZ^1[V4Y=[1JM56BV7?\`X`"GBF"GBOGF?5H4=*?V
MI@Z5-!!+<S)##&TDKD*JJ,DFIM<NZ2NR>RLYK^Z2W@`+-R23@*!R23V`'-;%
MU/#%`MA9$_98SEG(P9G_`+Y]O0=A[DTLOE:;:-I]LZO(V/M4ZG(<C^!3_=![
M]SSTQ5&M7[BY5OU_R.=-U'S/9;?Y_P"7]6****@U"BBB@`HHHH`****`"BBB
M@`HHHH`*[3P?X;\TIJEZG[L<P1L/O'^\?;T_.J/A3PV=5G%W=*191GH?^6I]
M![>OY5Z4%``````P`!TKV,MP/,U6J+3H?/YOF7(G0I/7J^WD--)BGXI,5[Y\
ML,Q1BG8HQ0!9HHHH`*P/$IPUK]'_`/9:WZY[Q.<&T^C_`/LM`&$332:0FFDT
MQ$=P?EC_`.NT7_H:UUM<A.>(A_TVC_\`0UKKZ0!124F:`%I,TF:*`"BC-)0`
M9JI)_KI/J/Y"K559/]<_U'\A0`VBBDI@3Z;_`,ARW_ZY2?\`LM6/%/B6V\-:
M89WVO<OE8(<\L?4^P[UC7&LVNA7*7]XV$2&0*HZNWRX4>YKRK6];N]?U.2^N
MV^9N$0'Y8U[**X,=BU1CRQ^)GJ9;@'B9<T_A7X^1#>WUQJ5[+>7<ADGE;<S'
M_/2HA3!3Q7S,FV[L^R@DE9#Q3Q3!3Q4,T0Y03@`9)[5TL<(T.V:+_F)2KB5O
M^>"G^`?[1[^@X]:BT^V&CVZ7TP_TZ5=UM&?^62GI(??^Z/Q]*KDEB2223R2>
M]:)>S7G^7_!_KTR;]J[?97X_\#\_3=****S-0HHHH`****`"BBB@`HHHH`**
M**`"MGP[H$NN7N#E+6,@RR#^0]S571])N-9OTMH!@=7<CA%]37K>GZ?;Z991
MVELNV-!U/5CW)]Z]'`8)UY<\_A7XGD9IF*PT?9P^-_AY_P"1)!!%;0)!#&$B
MC&U5'0"I,4M%?2I)*R/CFVW=C:,4N**8AN*,4N**`)J***`"N=\4GFT_X'_[
M+715S?BLX-I_P/\`]EH`Y\M3":0FFDTQ#9C_`*K_`*[1_P#H8KL<UQ<IYB_Z
M[1_^ABNRH`7-)124@%I*,TE`!FBBC-`!520_OG^H_D*M54?_`%TGU'\A3`2D
M)"@D]*4G%599-YP/NBDW8:5SDO'SE[2T/;S#@?A7"CI7;^.O^/*T_P"NA_E7
M$#I7SN9?Q_D?6Y/_`+M\V2"GBF"GBO-9["'BM[2;".W@75+V,.F?]&@;I*P[
MD?W!^IX]:KZ/IB7`:]O-RV,+`,!P96ZA%_J>P_"KMW=27DYEDVC@*J*,*BCH
MH'8"J2Y%S/?I_F3)N;Y%MU_R_P`_ZLR>:2YG>:9R\CG+,>YJ.BBLF[ZLU225
MD%%%%`PHHHH`****`"BBB@`HHHH`*L65E/J%Y':VR%Y9#@#T]S[5%%$\TJ11
M(7D<A551DDUZKX8\.IHEGOE`:\E'[QA_"/[H_P`\UUX/"2Q$[=%N<&88Z.$I
MWWD]D6M#T6#1+!;>+#2-@RR8Y=O\/05I8I<45]5"$8148K1'Q%2I*I)SF[MB
M44M%40-Q12T4`)1BEHQ0`^BBB@`KFO%O_+G_`,#_`/9:Z6N8\7G'V/\`X'_[
M+0!S1-(332::33$)(<M%_P!=H_\`T,5VF:XES\\/_7:/_P!#%=K0`M)112`*
M*2B@`HS24F:8"U4?_72?4?R%6JSKF8":1`>3S^@I,:5QLLN3M7IWJ*DHJ2TK
M'*>.O^/*T_ZZ'^5<0.E=OXZ_X\K3_KH?Y5Q`Z5\_F7\;Y'U>3_[M\V2"M/2-
M,.HSL7?RK6'YIYL9VKGH/5CT`JMINGS:G>+;08!.6=V.%11U8GL!717$L,4"
M6-ED6D1SDC#2OW=O?T'8<>M<"22YI?\`#GIN3;Y([_E_702[NA.8XXD\JVA7
M9#$#]T>_J2>2>YJM1164I.3NS:,5%604444B@HHHH`****`"BBB@`HHHH`*.
MM%=UX,\,;BFJWT?'6WC8=?\`:/\`3\_2M\/0E7FH1.;%XJ&&INI/_AS0\(>&
M?[.B%_>)_I;CY$/_`"R4_P!3_GO764M)BOJZ-&-&"A`^&Q&(GB*CJ3W84445
MJ8!BDI:*`$HI:,4`)BDQ2T4`.HHHH`*Y?QB<"R_X'_[+745RWC(\67_`_P#V
M6@#EB::32%J:33$#',D/_7:/_P!#%=Q7"$_O8?\`KM'_`.ABNZH`,T4F:*`"
MC-)1F@`I**AN+@0)GJQZ"@:5QEU<^2NU?OG]*S&^;KUZYI68NQ9CDGK25DW<
MVC&R%5\':W7L?6GU&0",'D4@8IPQROKZ4)@XG,^.O^/*T_ZZ'^5<=:6LU[<Q
MVUO&TDTC;55>YKLO&ZL]I9JH+,TI``&23BJL%HN@VC6X(;49EQ<..?)4_P#+
M-3Z_WC^'KGP\P2]M=[61]+E,G]7Y8[ML<R0Z99G3K1U<D@W-PO\`RU8?PC_8
M';U//IBK117E3DY.Y[<(*"L%%%%26%%%%`!1110`4444`%%%%`!116YX:\/2
M:Y>Y?*VD1_>N._\`LCW_`)5=.G*I)0BM69UJL*,'4F[)%[PCX9.J3"]O$_T.
M,_*I'^M;T^GK^5>F@`#`Z4R&&.WA2&%`D:#:JJ.`*?7U>%PT</#E6_4^&QV,
MGBJG.]NB[!11172<848HHH`2BEHH`2BEQ24`%%%%`"T444`%<IXU.%LO^!_^
MRUU=<GXV^[8_5_\`V6@#DR::332:0FF(7/[V#_KM'_Z&*[NN!!_?0?\`7:/_
M`-#%=[0`44E%`!1FDIKR+&A9C@"@!)I5AC+M^`]:R))6E<NW4_I2SSM/)N/`
M'0>E19K.3N;1C8<*,TE%24.HI*CO+V/2K47#@-._^HB/?_:;V'ZG\:BI.-.+
ME+9&M*G.K-0@KME36)X=.$)`#7X!:('_`)8`C[W^\1T].O7%<N22<GDT^662
M>9Y97+R.2S,3R2:97S&)Q$J\^9[=#[+!X2.&I\BWZL****YSK"BBB@`HHHH`
M****`"BBB@`HHJS86%QJ=[':VR;I'/X`=R?:FDY.R)E)13E)V2+.B:-<:W?K
M;PC:@YDD(X1?7Z^@KURPL8--LH[2V3;%&,#U)[D^]5]%T>WT73UMH1ECS)(1
MR[>M:-?3X'!K#QO+XG_5CXO,LP>*GRQ^!;?YA1117>>8%%%%`!1110`4444`
M%%%%`!1BBB@!,TM-S2YH`6N1\<'"6/U?_P!EKK:Y'QT?DL?K)_[+0!QY--)I
M"::33$/0_OX/^NT?_H8KOJ\^0_Z1!_UVC_\`0Q7H%`!1FDS24@#-4KU6D(53
M]WG;ZU=JE='$WX5,W9%P5V9]%6659>N%?^]Z_6H&5D;:PP:C<UV$I:2G#RXX
M9+BX?9;Q#+MW/H!ZDTFTE=CC%R:2W$EFALK5KNY&8P<)&#@RMZ#V]37(7EY-
M?W3W$[9=O3H!V`'8"IM3U&34KKS7&R-1MBC'1%]/_K]ZI5\WC<6Z\K+X5_5S
MZ_+L"L-"\OB>_P#D%%%%<1Z04444`%%%%`!1110`4444`%%%*`20`"2>@%`#
MX89+B=(84+R.0JJ.I->K^&O#T>AV7S8:[E`,KCM_LCV'ZU2\(^&1I4(O;M!]
MMD7A3_RR4]OKZ_E74U]%EV"]FO:U/B_(^2S;,O;/V-)^ZM_/_@!1117JGAA1
M110`4444`%%%%`!1110`4444`%%%%`$>:7-,S2YH`?FN0\='Y+'ZR?\`LM=;
MFN/\=GY+#ZO_`.RT`<<332:3-(33$/C/^DV__7:/_P!"%>@5Y[$?])M_^NT?
M_H0KT*D`444F:`%JC=?Z[\*N52N?]<?H*B>QI2^(AI<AAM?D=CW%-S162.AZ
MB"`[B6=5B4%FE/W54=2:YC6-5_M"58H04M(L^6IZL>[-[G].E;FM,1H$X!(!
MFC!]_O5R%>/F>(E?V2V/?R;"PY77>KV7D%%%%>0>^%%%%`!1110`4444`%%%
M%`!1110`5WW@SPQL":K?)\QY@C8=/]H_T_/TK/\`!_AC^T)5U"]3_1$/R(P_
MUK#^@_7\Z])KVLMP-[5JB]/\SYS-\RM?#TGZO]/\PHHHKW3YD****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`*^:,TS-+F@!^:Y#QV?W=C]7_\`9:ZW-<?X
M\/[NP^K_`/LM`''%O2FDTA--)IB)(C_I5O\`]=H__0A7H=>=0G_2[?\`Z[1_
M^A"O1:`"BBC-(`JC=?ZX_2KU4+K_`%Q^E3/8TI?$14E%)6)T%36O^0#-_P!=
MH_Y-7(UUNM?\@&;_`*[1_P`FKDJ\#,OXWR/J<G_W?YL****\\]4****`"BBB
M@`HHHH`****`"M_POX<?6[OS)05LHC^\;^\?[HJIH6B3ZY?B"+*Q+S+)CA%_
MQ]!7KEE9P:?:1VMLFR*,8`_J?>O3R_!>V?//X5^)XV:YC]7C[*F_??X?\$EC
MC2&)8HT5$0855&`!3J**^D/CV[A1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`4,T[-1`TH-`$N:Y#QV?W=C]7_\`9:ZS-<AX[/[NQ^K_`/LM`'&Y
MI"::6I*8B6`_Z7;?]=H__0A7HV:\V@/^F6W_`%VC_P#0A7I&:`%S29I**`%S
M5*Z_UQ^@JY5*Y_UWX5%38TI?$0T445@=!3UK_D`S?]=H_P"35R5=;K)_XD,W
M_7:/^35R5>#F7\;Y'U.3_P"[?-A1117GGJA1110`4444`%%%%`!5O3=.N-5O
MH[2V7+OU)Z*.Y/M4-O;RW=Q';P(7ED;:JCN:]9\.:!%H5CMX>YD`,L@[GT'L
M*[<%A'B)Z_"MSSLQQ\<)3T^)[+]2UI&DV^C6"6MN,XY=R.7;U-7Z**^HC%0B
MHQV1\3.<IR<I.[844451(4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`&2&IV:A#4X-0!+FN1\=G,=C]7_P#9:ZH&N2\=',=C]7_]EH`XXFFDTA--
M)IB)K<_Z;;?]=H__`$(5Z37FEJ?]-MO^NT?_`*$*]*H`6DHS29H`6J=S_KOP
MJY5*Z_UWX5%38TI?$0YI***Q.@J:S_R`9_\`KM'_`":N3KK-9_Y`,_\`UVC_
M`)-7)UX&9?Q_D?4Y/_NWS84445YYZH4444`%%%%`!2JI=@J@EB<``<DTE>@^
M#?#/V=4U2^3]ZPS!&P^Z/[Q]_3TKHPV'E7GR1.7&8N&%IN<ODNYH>$_#0TBW
M^U7*@WLHY_Z9KZ#W]:Z:DHS7U=&E&E!0ALCX:O7G7J.I-ZL6BBBM#$****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`P0:<&J`-3@U`$P:N2\
M<G,5C]7_`*5U(-<GXX.8[+ZO_2@1Q^:2D)Q2$YI@36I_TZV_Z[)_Z$*]+S7F
M5H?].M?^NR?^A"O2Z`'4F:2B@!:IW7^N_"K=5+G_`%OX5%38TI?$0T445B=!
M4UG_`)`,_P#UVC_DU<G76:S_`,@&?_KM'_)JY.O`S+^/\CZG)_\`=OFPHHHK
MSSU0HHHH`***Z'POX=;6+GSYP191-\Q_OG^Z/ZUI2I2JS4(;LRKUH4*;J3>B
M+_@_PS]KD74KV/\`T=3F*-O^6A]3[#]:]$S4:*L:*B*%11A5`P`/04[-?5X;
M#1P\.6/S/AL9BYXJISRVZ+L/S1FFYHS70<@^BFYI<T`.S13<TM`"T4E+F@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`Y@-2AJA#4X-0!,&KE?&[9BLO
MJ_\`2NF#5ROC9OW5E]7_`*4".2)Q32:2DS3`GL_^/^V_Z[)_Z$*],S7F-G_Q
M_P!M_P!=D_\`0A7IM`#LTE)1F@!:J7'^M_`5:J.2(2#/1O6IDKHN#2>I4HS0
MX9&P1@TVL#H*VL'.@S_]=H_Y-7)UU>K_`/(!G_Z[1_R:N4KP,R_C_(^JR?\`
MW;YL****\\]4***N:9IMQJU\EK;CD\LQZ(O<FG&+DU&.Y,YQA%RD[)%G0=$F
MUN]\M<I`G,LF/NCT'N:]4MH(;2VCM[=`D48PJCM573K"WTNR2UMEPB\ECU<]
MR:N9KZG!8-8>&OQ/?_(^*S''RQ=33X5M_F29I<U'FES7:>:/S2YIF:7-`#\T
MN:9FES0`_-&:;FC-`#\TN:9FES0`ZC--S2YH`=129HH`6BDS2T`%%%%`!111
M0`4444`%%%%`''!J<&J`-3@U`$X:N6\:-^ZL_J_]*Z0-7,>,F_=6?U?^E`CE
M*0FD)I,XI@3V9SJ%K_UV3_T(5Z=FO+[(_P#$PM?^NR?^A"O3\T`+FDS1FDS0
M`[-&:3-%`",JN,,/_K54DB,9]1V-6\T<$8(XJ913+C-Q,?5_^0#/_P!=H_Y-
M7*5W%_ITEYI<T%NT>]I4;#N%X&[/7ZUD)X3GQF6]MD]EW,?Y8_6O`Q^%K5*U
MX1OH?499C</2P]JDTM6<]1751^%K)?\`67L\GLD07]23_*K,>@Z1'_RPGD/_
M`$TF_P#B0*QCE>)>ZM\SIGG>$CLV_1?YV.2M;6:]N8[>W0O+(<*HKT[1=)AT
M:R$$9#RMS++C[Q_P%9NG1VUGJD4=I:0PB2)]S+DMP5XR23WK?!KU,%@%A_>G
MK+\CP\RS1XI*%/2/YDH-+FH@:<#7I'D$N:7-19I<T`2YI<U'FES0!)FES4>:
M7-`$F:7-1YI<T`29I<U'FES0!)FC-,S2YH`?FES3,TN:`'9I:9FES0`ZES3<
MT9H`=1244`+11FB@`HHHH`X,-3@U5PU/#4")PU<UXP;,5I]7_I6^&KG/%QS'
M:?5OZ4`<P6]*;2$XI":H19LC_P`3&U_Z[)_Z$*]-S7E]C_R$;7_KLG_H0KU"
MDQA2TE%(!:3-%%`"T4E%,!<T9I**0"T4E%,`MSC6;;_KE)_[+6X&K!@.-8MO
M^N4G_LM;0-("4-3@:A#4X-0!*&IP-0AJ<&H`ES2YJ(&G!J!DN:7-1`TH-`$N
M:7-1@TH-`$F:=FHLTN:`)<TN:CS2YH`DS1FF9I<T`/S2YIF:7-`#\TN:9FES
M0`[-+FF9I<T`/S13<T9H`=FES3<TN:`/.`U.#57#>].#4`60]<[XL;,5K]6_
MI6X&KG_%+9CM?JW]*8CFZ,TF:2@"Q8G_`(F-K_UV3_T(5ZAFO+;$_P#$RM?^
MNR?^A"O4,T`.HI,T9H`=FDIN:7-`"TN:;FEH`6BFYHS0`[-%)10`R,XU>V_Z
MYR?^RUKAJQE.-5MO^N<G_LM:@:D,G#4X-4`:G!J`)LTX-4(:E#4`3!J<&J$&
MG!J!$H-.!J$-3@U`$N:7-1!J<&H&2@TH-1`TN:`)0:=FH@:7-`$N:7-19IV:
M`),TN:CS2YH`DS2YJ/-+F@"3-+FH\TN:`),TN:CS2YH`?FES3,TN:`/,`U.#
M>]5@WO3PU`%D-6#XG.8[;ZM_2M<-[UB>)3F.W^K?TH$8!--SFBD)JA%FP_Y"
M5K_UV3_T(5ZA7ENGG.IVO_79/YBO4<TABT4E&:`%HS1FDH`=FDI,TM`!FEI*
M*!"YI<TVB@9'G&J6W_7.3_V6M(-643C4[;_KG)_[+6@&I`3!J<&J`-3@U`R<
M-3@U0!J<&H`F#4X-4(:E#4`3AJ<#4`:G!J`)@U.#5"&I0U`B8-3@U0@TH:@"
M8&E!J(-2AJ`)@:4&H@U*#0,ES3LU$#2@T`2YI<U%FG`T`29I<U&#2YH`ES2Y
MJ+-.S0!)FC-,S1F@#RD/3@_O4`/-.!YH`L!JQO$+9CM_JW]*T\XK)\0?ZNW^
MI_I0)F&324450BSI_P#R$K7_`*[)_,5ZA7EVG_\`(2M?^NR?S%>H4ABT9I**
M`%HI*6@!<T4E%`"T9I**`%HI*6@"O(<:E;?[DG_LM7`U49O^0C;?[DG_`++5
MG-(9.&IP:H13A0!,&IP:H0:=0!,&IP:H0:=0!*&IP:H13A0!,&I0U1"G"@"4
M-3@U1"E%`$P:ES40-.!H`E#4H:HZ44")0U*#48I10!*&I0:C%**!DF:=FHQ2
2B@"0&ES4=.%`$F:,TREH`__9
`





#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-17903 property bugfix" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="4" />
      <str nm="DATE" vl="2/10/2023 8:40:11 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-15110 new properties to set a tolerance in width and height to reflect potential shrinkage" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="3" />
      <str nm="DATE" vl="5/13/2022 9:59:04 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End