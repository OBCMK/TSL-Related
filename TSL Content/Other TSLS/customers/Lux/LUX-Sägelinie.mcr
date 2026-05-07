#Version 8
#BeginDescription
/// Version 1.5   07.05.2009   th@hsb-systems.de
///    - sehr kurze Sägelininen löschen ssich selbst




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a tsl driven saw line of an element
/// </summary>

/// <insert Lang=en>
/// Select at least two insertion points
/// </insert>

/// Version 1.5   07.05.2009   th@hsb-systems.de
///    - sehr kurze Sägelininen löschen ssich selbst
/// Version 1.4   19.12.2005   AL
///    - Die Sägelinie wird der entsprechenden Zone (nZn) zugeordnet!  Z.123
/// Version 1.3   19.12.2005   AL
///    - Sägetiefen-Zuschlag von 4 auf 2 mm geä. 
/// Version 1.2   11.03.2005   th@hsb-systems.de
///    - neue Option 'Platten schneiden' schneidet Platten entlang der Sägelinie
///      Hinweis: komplexe Sägelinien können unter Umständen nur zu begrenzten
///      Ergebnissen führen
/// Version 1.1   04.03.2005   th@hsb-systems.de
///    - neue Eigenschaft Tiefe
///    - Griffe der Sägelinie bleiben immer in gültiger Ebene
/// Version 1.0   12.11.2004   th@hsb-systems.de
///    - erzeugt Sägelinie als Slave-TSL

// standards
	U(1,"mm");
	double dEps = U(0.01);

// props

	int nArZn[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
	PropInt nZn(0,nArZn,T("Zone"));
	PropDouble dDepth(0,U(10),T("Depth"));	



	PropInt nToolingIndex(1,1, T("Tooling index"));
	PropInt nSideRight(2,_kRight, T("Side"));
	PropInt nOverShoot(3,_kOverShoot, T("Overshoot"));

	String sArNY[] = {T("No"), T("Yes")};
	PropString sCutSheet(0,sArNY,T("cut sheets"),1);

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint(T("select insertion point"));
		_PtG.append(getPoint(T("select second point")));

		return;
	}	

	// delete me on delete
		if (_bOnElementDeleted){
			eraseInstance();	
			return;
		}




	// declare standards
		Element el = _Element[0];
		if (!el.bIsValid()) return;
	
		CoordSys cs;
		Point3d p0;
		Vector3d vx,vy,vz;
	
		cs = el.coordSys();
		p0 = cs.ptOrg();
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();
	
	//relocate grips
	for (int i = 0; i < _PtG.length(); i++)
		_PtG[i] = _PtG[i] - vz * vz.dotProduct(_PtG[i] - _Pt0);


	//initialize sawing depth
	if (!_Map.hasInt("bOnVBInsert")){
		dDepth.set(el.zone(nZn).dH() + U(2));
		_Map.setInt("bOnVBInsert",FALSE);
	}


	// create poly and sawline
		Point3d ptSaw[0];
		PLine pl(vz);
		ptSaw.append(_Pt0);
		pl.addVertex(_Pt0);
		for (int i = 0; i < _PtG.length(); i++){
			pl.addVertex(_PtG[i]);
			ptSaw.append(_PtG[i]);
		}
		
	// erase invalids	
		if(nZn == 0 || _PtG.length() <1 || pl.length()<dEps)
		{
			eraseInstance();
			return;
		}
	// create saw	
		else
		{
			ElemSaw elemSaw(nZn, pl, dDepth, nToolingIndex, nSideRight, _kTurnAgainstCourse, nOverShoot);
			el.addTool(elemSaw);
		}

		
		
	if (sCutSheet == sArNY[1]){	
		//collect start and end vector of sawline
		Vector3d vxPP[0],vyPP[0];
		vxPP.append(ptSaw[1] - ptSaw[0]);
		vxPP[0].normalize();
		vxPP.append(ptSaw[ptSaw.length()-1] - ptSaw[ptSaw.length()-2]);
		vxPP[1].normalize();	
		vyPP.append(vz.crossProduct(-vxPP[0] * nSideRight));
		vyPP.append(vz.crossProduct(-vxPP[1] * nSideRight));
					
		for (int i = 0; i < vxPP.length(); i++){
			vxPP[i].vis(ptSaw[i],i);
			vyPP[i].vis(ptSaw[i],i);			
		}

		//plZone
		PLine plZn = el.plEnvelope(el.zone(nZn).ptOrg());
		
		// create a closed polyline 
		double dMaxL = Vector3d(ptSaw[0] - ptSaw[ptSaw.length()-1]).length();
		PLine plPP(vz);
		plPP.addVertex(ptSaw[0] + (vyPP[0]) * dMaxL);
		for (int i = 0; i < ptSaw.length(); i++)
			plPP.addVertex(ptSaw[i]);					

		plPP.addVertex(ptSaw[ptSaw.length()-1] + (vyPP[1]) * dMaxL );
		plPP.close();
		
		PlaneProfile pp(plPP);
		PLine plSubtract[] = pp.allRings();
		Sheet sh[] = el.sheet(nZn);
		//for (int s = 0; s<sh.length(); s++)
		for (int i = 0; i<plSubtract.length(); i++){
			Body bd(plSubtract[i],vz * U(1000), 0);		
			SolidSubtract sosu(bd,_kSubtract);
			sosu.addMeToGenBeamsIntersect(sh);
		}
	}// end cut sheet
	
	
	// assigning
		assignToElementGroup(el,TRUE,nZn,'E');



//on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Beam bm[0];
		bm = el.beam();
		Display dpDebug(32);
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bm.length(); i++)
			dpDebug.draw(bm[i].realBody());

		Sheet shDebug[0];
		shDebug = el.sheet(1);
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			;//dpDebug.draw(shDebug[i].realBody());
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!E42%`!0`4`+4R5T-;A6)H
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*Z[6(KH,AM`!0`4`%`"UC)69HG<*D
M84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"5T&04`%`!0`4`+4374J+"LBPH`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`$KH,@H`*`"@`H`*&K@+6!H%(84`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`)709!0`4`%`!0`4`+6<UK<N(5F4%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`"5T&04`%`!0`4`%`"TI*Z&GJ%8&@4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M)709!0`4`%`!0`4`%`"UC)69HGH%2,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`2N@R"@
M`H`*`"@`H`*`%J)K2Y40K(L*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`0$'H:Z#(*`"@`
MH`*`"@`H`*`%K`T"D,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@""MS(4,1WH`4.:+@.\P>A
MIW`4.I[T`*#GI0`4`%`"UG-:W+B%9E!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`05N9!0`4
M`%`!0`4`*&([T`*'-%P'"0=Q2:NAIV'*P8X'6L^5E<R%I#"D,*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`AQ6O,1RB8IW0K,*8@H`*`"@`H`4#/I^)H$!5AU!'U%`73%/RC;W[_X
M4!OJ('8=S]*`LAPD/?\`,4K(-5L*7(QW'K4N"*4@$@[BER#YAP=3WI<K*NA>
MM2`4#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@"*K`*`"@`HN*PF*=V+E08I\PN43%.Z%9A0(4$CH2/I3%N+O/?!
M^H_R:`L&5[K^1_\`UT!J&%[-^8__`%T!=@`1T*D'MGK_`%H$V@9".<''OUH!
M,15W$C..*!MV`@J>>*`3`.P[U/*BKL<)#W%+D'S"B0=Q2Y&/F'`@]*EIH::8
MM(84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!%
MBK`*`"@`H`*`"@`H`*`$Q3NQ608HN+E#%/F%RB8IW%8*8A0S#H2/H:!-)BA\
M')`/X8H$X@!@E>J]:`\QIQGCI0-!0,FC@SR_`]*:1G*?8G=<I@=NE*2N*$K.
MY#6!U!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`%:M21=Q]:5@N+O]118=Q=P]Q18+BY'J*0PQ0`4`%`!0`4`%`!0`4`&*=Q60
MF*+BY4*<D`9X':GS$\FMQ`I)P.].X-6+4403D\M5I&$I7)*"`I:E:$###$5C
M)69TP?,KB5)84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`%:M20H`*`"@`H`.G2@!=Q]:5AW%W^HHL%Q=P]Q18+BY'J*0PQ0`4`%`
M!0`4`%`!0!<5@R@CH:V3N<35G9BTQ!2&,E'&?2LYK2YK2>MB*LCH"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`K5J2%`!0`4`%`!
M0`4`%`!0`4`*"1TH`7<:5AW#?ZBBP7%W"E8+B\>HH&&*`"@">W;@K^(K2#Z&
M%5=2:K,`I-70T[`>1BBRM8+N]RN1@XKG>AV)W5PI#"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"M6I(4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`"C.>,Y]J`)E1@N2<GTJ&R["*VU@0.E--HF24E8MCWK8XWY!0(*+
M(=V12C!SZUE-:W-Z3TL,K,V"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@"M6I(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*JEC@"DW8+%
MA(PGU]:ANY:5A](9`XPV*I$LLQ,&3CC'&*VB[HY)QLQ].Q-PH$-<94TI*Z+A
M*TB&N<ZPH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`K
M5J2%`!0`4`%`!0`4`%`!0`4`%`!0`4`/2,M["DW8:5RPJA1@"H+%I`%`$<@R
M,^E-"80MM?'8UI%V9C4C=7[%FM3F"D`4P(7&&-<\E9G7!WB-J2PH`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!C6TJ_P`&?IS6I)$589R"
M,4`)0`4`%`!0`4`%`!0`4`%`!0!-'%W;\JER[%)$U04%`!0`4`(1D8H`A^ZW
MTJT0T6U;<H([ULG<XY*SL+3$%`#)!QGTK.HM+FU)ZV(JQ.@*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`OUL0(0",$9%`#&@B8Y*"E8=R
M)K*,CY2118+D363C.U@?2C4")K:53C83]*`(R".H-`"4`%`!0`J@L<"C8">.
M,*,GDUFW<M*Q)2&%`!0`4`%`!0!%(.<U2$Q]NW5?QK2#Z'/574GJS$*+A80C
M(H?8%IJ0$8.*YVK:'8G=7"D,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@"]M';BM[F?*@P?7\Z`L^_]?@&3Z?D:`N^W]?@&?7(HL',`(/0T
M@33V%H&(0&&"`?K0!&UO$V<H,GTI6'<B:R0_=8C]:+!<B>T9.=V1FD]!K455
M"C`J&[ECJ0!0`4`%`!0`4`%`#6&5Q30$2':X/I5IV9G)75BYUK8XPI`%%QV(
MI1@Y]:RFNIO2?0969L%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0!?K8@*`"@`H`0@'J*!-)[ACTR*=PY0P?7\Q0%GW_`*_`,GT_(T!=]OZ_
M`,COQ18.;O\`U^@C`.I&>M)H:?8J].#UK$U"@`H`*`"@`H`*`"@`H`A<8;BJ
M1+)X6R@!(R.*UB]#FJ0:=T259D%(!'&Y<=ZF2NBX2LT05@=84`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%^MB`H`*`"@`H`*`"@`H`*`$(!
MZ@4":3W*\J[7Z<'FHD5%>;_KUN,XJ="K2[_U_7D''K19!=]ON?\`G8,468<R
MZ_U\]@HM8::>P4AA0`A.!DT`)C/7IZ4P$D&5SZ4(3&PMM<#L>*TB[,RJ*\2U
M6IRA0`A8*,DX`I-(:;V16:1=QQG%8N/8ZHO344,I[U-F5="T@"@84`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%^MB`H`*`"@`H`*`"@`H`*`"@".9<
MIGN.:F2T&GJ5ZS-`H`*`#-.[0G%/<,^U%Q<O9O\`/\[AD=.]/0/>\OZ_KL``
MSG-&@7?;[O\`@V#!I68<Z_X?3\P-!2=]B`@JWTJD2T6D;<H/YULG='')6=@=
MU09/Y4`E?8KO(9$8=.<_A2O<T44F14BPI`'2@!P=AWI<J'=BB0]Q2Y!\PHD%
M+E8^9#@RGO4V8[H6D,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`+];$!0`4`%`!
M0`4`%`!0`4`%`!0!49=K%?2LFK,T6HE(84`%`#<D]/SI@+BD`M`!0`9-.[)<
M4^@R3UP#5)B<>S?Y_G<$E"`C%6I)&4Z;>I&WS')?/U_SBGN%FN@*IW=,@\''
M/\J!-H81@D'J*"@H`*`"@`H`*`"@`!QTI`.#L.]+E0^9BB3U%+D'S#A(M3RL
M?,A0P/>E9CNA:0PH`*`"@`H`*`"@`H`*`+];$!0`4`%`!0`4`%`!0`4`%`!0
M!!<#HWX5$D5$BJ"Q"<#)H`3!/7IZ4P'4@"@`H`*`"@!&&1B@""K)"@!5.TY%
M-,EQ30_<>AP1CCCVJKLSY5NN_P"HS/JH/Z?RI<Q7)V8F%]Q^O^%.Z%RR\@VC
MLP_'_/\`6GH+5;H-C=AGZ<T!=#:!A0`4`%`!0`4`%``"1T-(!RLV0!S2Y4Q\
MS0\./44N0.9]AP.>G/TI<C'SH3(SC/-39E70M(84`%`!0!?K8@*`"@`H`*`"
M@`H`*`"@`H`*`&NNY"/6D]1HJ$]@.?2LS0`.<GDT`+2`*`"@`H`*`"@`H`AD
M&&SZU2$QM,04`.0C<`>!G.::(FG9V[#:184`%`!3N*R%W-W.?KS3YF3R1#(/
M51_+_P"M1S"Y.S$PON/U_P`*=T+ED&WT8?R_^M3%JMT&QNPS].:+!S(;0,*`
M'?(?[P_7_"@6HH`P<,"3^''XT"OW&E6`R0<>M`[H2@8N<\-^!H%:VP'*\9_(
MTK#3%#M2Y4/F'"3U%3R#YA0ZTN5CYD:-:""@`H`*`"@`H`*`"@`H`*`"@`H`
MK3+M?/9N:SDM2XL94E!0`4`%`!0`4`%`#6<(.::5P;L0-(S'TJTB+B;C[&BP
M7%W#THL%PR/6D`OTYH&%`!0`4`%`!0`4`%`!1<5A=S=SGZ\U7,R>2(<'JH_#
M_/\`2CF%R>8F%_VA^O\`A3NA6D&WT8']/YTQ7MN@VN.0#QW%`KIAO;N<_49H
M'9!E>Z_D?_UT!9]Q04Z$G'H>WX__`%J!:_U_7ZB;/1@1]<?SH"XK@9Z;21_G
MZ4Q)_,81@X-(M&M2*"@`H`*`"@`H`*`"@`H`*`"@`H`CF7*9[CFIDM!IZE>L
MS0*`"@`H`*`"@"-Y0O`Y-4E<39`22<DU9`E`!0`4`%`!0`NX^M*P7%WGT%%A
MW%W#T-%@N&0>](!<>G-`PH`*`"@`H`*`"@`H`*+BLA=S=SGZ\U7,R>1!D'JH
M_#C_`#^5',+D?1B84^H_7_/Y4[H5I!L]&!_''\Z8K]Q=I*\\8[GI_G_Z],5]
M=!I;(`'04AI=35I%A0`4`%`!0`4`%`!0`4`%`!0`4`%`%1UVN1^59-69HG="
M4AA0`4`(3CK0!"\I/"\"K426R*J)"@`H`*`"@`H`*`"@`H`*`"@`H`7<?6E8
M+B[_`%`HL.XNX>XHL%PR/6D`N*!A0`4`%`!0`4`%`!0`#@Y'!IW%9,7<>YS]
M1FGS,GD1I;1VXJKBY4&#Z_G0%GW_`*_`.?2@-?Z_K]0SZ@T!?^O^&`$'H:0)
MI["T#"@`H`*`"@`H`*`"@"&=>`WIP:F2ZE19#6984`-9P@YII7!NQ7=R_7I5
MI6(;N-IB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`7<?6E8+B[_44
M6'<7</>BP7%R/44AA0`4`%`!0`4`:E60%`!0`4`(0#U%`FD]PQZ9%.X<H8/K
M^8H"S[_U^`9/I^1H"[[?U^`9]<BBP<P`@]#2!-/86@84`%`",`RD'O0!4Z<'
MK6)J1O*%X')JDKB;("23DFK($H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`#ITH`7<?6E8=Q=_J*+!<7</<46"XN1ZBD,U*L@*`"@
M`H`*`"@`H`*`"@!"`>HH$TGN&/3(IW#E#GUH#7^OZ_0,GT_*@+OM_7X!N'?B
MBP<R(9H3)DH^#4N.I2EH5FLY0>,'\:`(FBD499"/PHN`R@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#8IB"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@!"`>H%`FD]PQZ$TPM_7_#ASZT!K_7]?H,:-6!
MW1@Y]*5D%W_7_!L1M;0DYP5_2BP<R_K0C-EQ\KY^M*S*NF1-:2C.`"!Z&@"-
MHW7[RD9]J+@,H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`-BF(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`3`/:@5D&/
M0FF%OZ_X<.?4&@-?Z_K]!C1HWWHP>_%*R"[[?U\R)K6$YZK18.9?UH1FRZ;'
M!^M*S*NF1M:RKGY<@>E`$31NIPRD?A1<!M`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`;%,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`"8'I0*R#'H33"WG_`%\PY]C0&O\`7],8T2,,-&/PI60<S(6M
M8CG!*FBP<RZ_Y#&LCGY7&/>EJ5=$36LJC.W/TH`C9&4X*D8HN`V@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@#8IB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!,#THN+E08]":86\_Z^8G.,'!I:!K_6
MG^8QHHV^]&./2BR#F?7_`#(GM(CT8J?>BS#F77_(C:R89VL#Z9I:E$;6TJ_P
M9^G-`$15AG((Q0`E`!0`4`%`!0`4`%`!0!L4Q!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`";1Z8^
ME.XN5!CT)H"WF(02,$`BEH'O+^K?YC&AC8Y:,?A19!S/K_F1-9QG&UB/K2LQ
M\R(VLG&=K`^E&HR)K:53C83]*`(R".H-`"4`%`!0!L4Q!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`)M'T^E.XN5!@]C0%GW$(R,$*WUI:![R_JW^9&T$39)CQGN*
M+!S=_P"ON(VLXSC:Q'UI68^9$364@'!!HU&7Z8@H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`3:/I]*=Q<J%I#"@`H`*`"@`H`*`"@`H`*`"@`H`*`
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
.`*`"@`H`*`"@`H``_]D*
`




#End
