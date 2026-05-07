#Version 7
#BeginDescription
DE erzeugt eine Element Sägelinie
EN creates an element saw line

Version 1.2   28.02.2007  th@hsbcad.de
   - zur Verbesserung des Fangverhaltens wird unter der Sägelinie eine
     Polylinie gezeichnet.
Version 1.1   12.04.2006  th@hsbcad.de
   - der Ursprung ist nicht mehr auf den Ursprung des Elements fixiert
Version 1.0   13.02.2006  th@hsbcad.de
   - erzeugt eine Sägelinie in  der gewählten Zone eines Elements



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
	int nArZoneIndex[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZoneIndex(0,nArZoneIndex,T("Zone index"));
	PropDouble dDepth(0,U(10),T("Depth"));
	PropInt nToolingIndex(1,0,T("Tooling index"));

	String arSSide[]= {T("Left"),T("Right")};
	int arNSide[]={_kLeft, _kRight};
	PropString strSide(0,arSSide,T("Side"));
	int nSide = arNSide[arSSide.find(strSide,0)];

	String sArTurn[]= {T("Against course"),T("With course")};
	int nArTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString sTurn(1,sArTurn,T("Turning direction"));
	int nTurn = nArTurn[sArTurn.find(sTurn,0)];

	String sArShoot[]= {T("No"),T("Yes")};
	int nArShoot[]={_kNo, _kYes};
	PropString sShoot(2,sArShoot,T("Overshoot"));
	int nShoot = nArShoot[sArShoot.find(sShoot,0)];
	
	PropDouble dAngle(1,30,T("Angle"));

// bOnInsert
	if(_bOnInsert){
		showDialog();		
		_Element.append(getElement());
		_Pt0 = _Element[0].ptOrg();
		_PtG.append(getPoint(T("Select insertion point")));
		_PtG.append(getPoint(T("Select next point")));
		 Point3d ptLast = _PtG[1];
		while (1) 
		{
			PrPoint ssP2("\n" + T("Select next point") + " " + T("(optional)"),ptLast); 
	   	if (ssP2.go()==_kOk) 
			{
	      	ptLast = ssP2.value(); // retrieve the selected point
	      	_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
	   	}
			else
      		break;
  		}// do while

		return;
	}

// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) 
	{
		return;
		eraseInstance();
	}

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// assigning
	assignToElementGroup(el,TRUE, nZoneIndex,'E');
		
// ElemSaw on Element
	/*if (nZoneIndex < 0){
		arNSide.swap(0,1);
		nSide = arNSide[arSSide.find(strSide,0)];	
	}*/
	PLine plSaw(vz);
	for(int i = 0; i < _PtG.length(); i++){
		// relocate grips	
		_PtG[i] = _PtG[i] - vz * vz.dotProduct(_PtG[i] -_Pt0);
		plSaw.addVertex(_PtG[i]);
		
	}
		
	ElemSaw elSaw(nZoneIndex, plSaw,dDepth,nToolingIndex,nSide,nTurn,nShoot);
	elSaw.setAngle(dAngle);
	el.addTool(elSaw);

	plSaw.projectPointsToPlane(Plane(el.zone(nZoneIndex).ptOrg(), vz),vz);
	Display dp(4);
	dp.draw(plSaw);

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
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`+C'6@!*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"<KYD2]-V.*K=&5^63(2,'!J34
M2@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"Q"<Q_0U2,I[B3)D;NXZ
MT,(.VA!4FH4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!-`?O#Z'_`#^=
M-&<^A*1E6'7(-,A;E2I-PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@!ZQLX)4<"G8ER2W&4B@H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`D@/SX]1_]>FB)[%@<$&J,BHPVL0>QQ4&Z=U<2@84`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.5&;H/QH$VEN-H&%`$T,)DY;A
M?YTTKF<Y\NB+84!=H''I5F#;>I5GBP2P^I%2T;0ET(*DU"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`'Q'$J_7%-$RV98IF17F&)6]^:3-8;#*104`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.\MNXV_7BG87,N@80=26^G'^?RH#7^
MOZ_4-^/N@#WZG_/TQ0%NXH8X+,23C`S_`)]/YT"LMEZC*11/#`6(9AA?YTTC
M.<[:(M#@8%68"T"&MC:<T#12E4*Y`Z=JAG3%W0RD4%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`7"<G(Z'FK.<@G'S*?:I9K#8BI%A0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`#T;`QG;GN/\]*9+5QI!!P:10E`!0`Y^,+Z=?K_GC\*8
MEW)H(,X=QQV'K32,YSMHBS5&`4`([A%W-TH&DV[(C+%@#V(SBD6E8AN!RI]L
M?Y_.I9I`AI&@4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!:4Y13[?\`UJHP
M>XR<?(#Z'_/\J&5#<@J34*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'C
MYQSU'?\`I_A_AT9.W]?U_7XM(P<&D4*@^;)Z+R:!/8L0P?Q2#)/8U27<RE/I
M$GJC$*`&R2+&,M^5)NQ48N6Q3DD,C9/3L/2I;N=$8J*)T.8U)]*9F]V,G'[L
M'T/^?Y4,<-R"I-0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"Q$<Q#V)'^?
MSJD92W%E&8F]N?\`/YT,4=RM4FP4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`X#C)Z?SH$V(3G@<`=!0"0H^88_B'3W_P`]O_U4PV+4$.P9;[QJDC"<[[$M
M,S"@!LD@C7)_`>M)NQ48N3*3N7;<W6H.E))60V@98@/[LCT-4C*>XLG^J;_/
M>ABCNBM4FP4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!/`?E8?2FC.>Y(1E
M6'7(-,A;E2I-PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'!>,MT_4_Y]:!7Z
M(0G)_I0"5@`R<"@9;@AV#<WWOY5:1SSG?1$U,S$H`CFE$8]6/04F[%QCS%-B
M6)).2:@Z$K"4#"@":W/WA^/^?SIHSGT)<9!`ZD$4R"I4FX4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0!+`?G(]131$]B<<$&J,BHPVL0>QQ4&Z=U<2@84`%
M`!0`4`%`!0`4`%`!0`4`%`!0`]5^4L>@&<>M,EOH-)).32*!06(`&2:!-V+D
M4(C'JWK5I6.>4W(DID!0!%-,(^!RW\J3=C2,.8J,2Q))R34&Z5A*!A0`4`20
M']YCU!_QIHB>Q.#@@U1D56&UB/0XJ#=.ZN)0,*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@!\1Q*OOQ^=-$RV+%,R*\PQ*WOS29K#892*"@`H`*`"@`H`*`"@`
MH`*`"@`H`<!M&3U[#_/^?PZ@MQ<DHQ/7('\Z8NJ^8B(7;:O6D-M)79<BB$8]
M2>]6E8YY2<A],@*`(IIP@PIRW\J39I"%]65"<G)J#H$H`*`"@`H`=&<2*<XY
MH0I;,LU1B5YAB4_G29K#892*"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`4$@
M@CJ*`W+9X)JSG1!/]Y?I4LUAL14BPH`*`"@`H`*`"@`H`*`"@`H`=@)UY;T]
M/K_A^?I3%N(3DY-(8]$+(%7JQY_#_P#73(;2=W_5_P#ABW'&(UP/Q/K5)6,)
M2<F.IDA0!!//MRB'GN?2I;-80OJRK4FX4`%`!0`4`%`!0!;)SSZ\U9@0SCYE
M/M4LTAL14BPH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"TOW5^@JC![C)Q\
MBGT-#+AN05)H%`!0`4`%`!0`4`%`!0`4`.^Y_O?R_P#K_P`OKT8MQM(8^.,R
M-@=.Y]*:5R9244740(NU>E6<S;;NQ:!!0!7FN.2J?G_A4MFT*?5E:I-@H`*`
M"@`H`*`"@`H`M(<HI]O_`*U48O=C)Q\@/H?\_P`J&.&Y!4FH4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0!9B.8E]N/\_G5(QEN$HS$?;G_/YT,([E:I-@H`
M*`"@`H`*`"@`H`4#)P*`%SL^Z?F[D?T_S_\`78M]QM(9)#$9#Z*.III7(E+E
M+B($7:HXJSG;;=V.H$(>!DT#*T\^X;4/'<^M2V;0A;5E>I-0H`*`"@`H`*`"
M@`H`*`+$)S$/8D52,I;BRC,3>W/^?SH8H[E:I-@H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@">`_(1Z'_/\JI&4]Q[#*,#Z&@E;E6I-PH`*`"@`H`*`"@!0
M"3@4`*2`,+U[F@6^XV@9+%"9#SPOK32N1*:B7%`4``8`JSG;N+0(0\#)H&5)
MYMYVK]W^=0V;PA;5D-(T"@`H`*`"@`H`*`"@`H`*`)H#PP[\&FC.?0D891@?
M0TR%N5:DW"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`)8#\S#VIHB>Q.."*
MHR94(()!ZBH.C<2@`H`*`"@`H`4`L>!F@3=A20!A?Q/K_P#6_P`_0#S8V@9-
M!#O.YON_SII&<YVT1;'`P*LP"@0,0H))P!0-*Y3EF:0D#A?2H;N=$8*)%2+"
M@`H`*`"@`H`*`"@`H`*`"@"6`_.1ZC_Z]-$3V)QP15&3*A!!(/45!T;B4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`^$XE'Y4T3/8L4S(KRC$K>_/YTF:QV
M&4B@H`*`"@`H`<3Q@=/YT"2&T#)X8-PW/T[#UJDC*<[:(M#@8%48A0(1W"+N
M;I0-)MV13FE,A]%'05#=SHC'E(Z184`%`!0`4`%`!0`4`%`!0`4`%`#XCB5?
M<XIHF6Q8IF17E&)6]^?SI,UCL,I%!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`*IVL#Z'-`FKJQ:(P2*LP(9Q\X/J*EFL-B*D6%`!0`4`%`!0!8AMSG=(/H*I
M(RG4Z(LU1@%`".X1=S=*!I-NR*4DAD;)Z=AZ5#=SIC%10RD4%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`*#@Y%`%L]3CI5G.B"<?.#ZC_`.M4LUAL14BPH`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@"WG(!/4@&J,".<?(I]#0RX;D%2:!0`4`%`
M!0!:@@VX=QSV'I5)&$YWT1/5&04`-DD$:Y/7L/6DW8J,7)E)W+MN;K4'2DDK
M(;0,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"TIRBGV_^M5&#W&3CY5/UI,N
M&Y!2-`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"S'_`*I?\]ZI&,MV$HS$
M?;G_`#^=#".Y6J38*`"@`H`*`-&M#C%H`CEE$8]2>U)NQ<8.13=R[;FZU!T)
M)*R&T#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`+,1S$/;C_/YU2,9;B2C
M,1]B#_G\Z&..Y7J34*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`G@/[LCT/
M^?Y52,I[CV&48'T-!*W*M2;A0`4`%`!0!I5H<9%+,(QZMZ4F[%Q@Y%-B6)).
M2:@Z$K"4#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@">`_(P]#5(SGN/
M891A[?\`UZ"%N5:DW"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`)K<\L/;/
M^?SIHSF3#J,]*HS94(P<&H.@2@`H`*`"@"Y/-L&U?O?RJVSGA"^K*A.3DU!T
M"4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!+`?G(]131$]B<#)P>
MAXJC(IU!T!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$D'^L'T/\J:(GL3T
MS,KRC$K>YS29K'892*"@`H`*`%)R<F@!*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`'PG$J^_%-$SV+%,R*\HQ*WUS29K'9#*104`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`#D(#J3T!%`GJBSTJC$AG'S@^H_^M29I#8BI%A0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*IVL".QS0
M)JZL6SP2*LP*\X^?/J/_`*U2S6&Q'2+"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`+><\^O-48;#)UR%Y`/O_G^=#*@R$HV,XR/4<U-C3F0V@84`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%L'*J>N0*HP>Y%./
MNGZC_/YTF7#J0TC0*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`M(<QJ3Z51
MB]V),,Q?3G^?^-#V"'Q%<'!R*DV%\QN_S?49_P#KT[BY4&4/5<?0_P"/^-`6
M8,H`!!Z]B,'_`/50"=QM(84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`%F(YB7VXJD8RW$F&8_H:&.&Y7J34*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@!P1F&0I/T%`FTMR>(?N\$C@^N?Y52,I/4<X!B(]C_C_2@2W*E2;B
M@9.!0`O"^C']!_C_`"^M,6_]?U_F(3DY-(8E`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`3P'*$>A_G_\`JJD93W'N,QL/;_Z]`ENBK4FP
M4`%`!0`4`%`!0`4`%`!0`H!)P!D^U`;"^6W<8^IQ_.G87,@VJ.KY^@_QQ0%W
MV_K\1S;$.`N3WR?\*!*[&[SV`'T']>M%Q\HA8L<DD_6D"26Q+`?O#Z'_`#^=
M-$3Z$R^AZ51FRJ%))XQCJ3VJ#>Z`L`,+^9'-`6[C:!A0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!+;GEAVQFFC.9-C/'KQ3(V*E2;A
M0`4`%`!0`4`.",1G:0/4\"BPN9!L`^\P'TY_EQ^M,+]@^0?WC^G^-`:_UK_D
M&\#[J@?7G^?'Z4!;N!=B,9X]!TI!9#:!CA\HW=ST_P`?\/?Z4Q/70;2&%`!0
M!/"CACE2!CG--(SG)6)0?6J,RO-GS".V<_G4LVAL1TB@H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`)(?]:/Q_E31,]B?I3,BLX`=
M@.@)J39:H0*S?=!/T%`-I;B[#W('U/\`3K3L',&$'5B?H/\`/\J`U_K^OU#<
MHZ)GZG_#%`6??^OQ#S&[''T&/Y47#E0A.3DTAB4`%`!0`4`/2-FYVG'\Z=B7
M)(?Y$C$DX7\:+,GGBAXME[L3]!BG8EU&/6&-?X<_6G9$N;8\`+T`'TH)>H4`
M(P[T#3*TX^<'U'_UJEFT-B*D6%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`#O+;N,?7C^=.PN9#E"HP8MG!Z#G_`.M0)W:L6#@''6J,
M2&9B'X"X(';/\ZEFD%=$19F^\2?J:1:26PE`PH`*`"@!0I8X`)^E`FTMQZP2
M-VQ]:=F2YI#Q;'NP'T%.Q+J>1(((QV)^IHLB7.0]45>B@8[XIDMMCJ8A*0!0
M`4`%`"TP&&5%ZN/PYI7&HM]"O.ZN1MSQWJ6S:$6MR*D6%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`."\<LH_'/\LT"N'R#^\?T_QIAK_7](-P'W
M5'U//_UOTH"W=_U^?XAYC]FQ]./Y47#E0!CC!Y'I_AZ4@L&W=]SGV[__`%Z8
M7MN6<Y`/J,TS$BN!RI]L?Y_.DRX$-(T'B&0_PG\>*=F2YQ74>+9N[`46)=1$
M@MT'4DT[$NHQXB0=$'X\T[$.3?4?3$)2`*`%I@%(`H`:65>K`8]Z!I-C#/&.
MY/T%*Z*4)$9N3V4#ZFBY2I^8QIY#WQ]*5V4H)#"Q8Y))^M(I)+82@84`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%N%A(H
M#'YAUJEJ833B]!VQ6Z@''2F3=H<!MZ#'TH%>X4`%`!0`4`+BF`A(7EB!]:0+
M788T\8S\V?84712A(8UR/X5)^M*Y2I]R,W#GI@?04KEJFAC.S?>8FD4DEL-H
M&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`#D8HV5H$TFK,MQL'7</RJT<\DUH/IB#/&30`PRQCJP_#FE=
M#49,8;E!T4GZTKEJF^HQKES]T`4KE*FNI&99#_&?PXHNRE&/892*"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@!\<C1G*_E33L3**EN*9I#_`!8^E%V)0BAA))R3D^](
MO82@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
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
/"@`H`*`"@`H`*`"@`/_9
`



#End
