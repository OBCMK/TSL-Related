#Version 8
#BeginDescription
Version 1.2   20.05.2008   th@hsbCAD.de
Version 1.1   19.05.2008   th@hsbCAD.de
EN  symbol structure redefined
   - new options to store a text and hatch patterns with the symbol
DE   Datenstruktur geändert
   - neue Optionen um Text und Schraffurmuster mit dem Symbol zu speichern
Version 1.0   31.05.2006   th@hsbCAD.de
EN  records plines and saves it to <company>hsbSymbolRecords.xml
   - recorded plines can be used from any tsl to display the symbol
   - symbols can be categorized to group symbols for the executing tsl
   - for existing symbols (like from ADT content) use command _AecCreateHLR
     to create a block from any entity,  explode this block and convert all lines
     into plines, then use TSL to record these plines
DE  zeichnet Polylinien auf und speichert diese mit Namen und Farbe
     in einer extrenen XML-Datei
   - aufgezeichnete Polylinien können von beliebigen TSL's verwendet werden um diese
     Symbole anzuzeigen.
   - Symbole können durch die Vergabe einer Kategorie gruppiert werden, so dass
     das ausführende TSL nur Symbole der gewählten Kategorie anzeigt.
   - um existierende Symbole (ADT Symbole) aufzuzeichnen verwenden Sie den
     Befehl  _AecCreateHLR um einen 2D-Block zu erzeugen. Lösen Sie diesen Block
     auf und konvertieren Sie alle Linien in Polylinien (PEDIT). Anschließend verwenden
     Sie das TSL um die Polylinien aufzuzeichnen
   - die Farbe des Symbols kann vom 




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
// basics and props
	PropString sCat(1, "", T("|Category|") + " " + T("|<empty> = none|"));
	PropString sSymbolName(0, "", T("|Name|"));
	PropInt nColor(0,-2, T("|Color|") + T("|-2 = by Entity|"));
	// hatch pattern
	String sArHatch[0];
	sArHatch.append(T("|None|"));
	sArHatch.append(_HatchPatterns);		
	PropString sHatch(2,sArHatch,T("|Hatch pattern|"));	
	PropDouble dHatchScale(0,U(1),"   " + T("|Hatch scale|"));	
	PropDouble dHatchAngle(1,0,"   " + T("|Hatch Angle|"));
	dHatchAngle.setFormat(_kAngle);	
	
	PropString sTxt(3, "", T("|Text to be displayed with Symbol|"));

	String sPath = _kPathHsbCompany+ "\\TSL\\hsbSymbolRecords.xml";

// _bOnInsert
	if(_bOnInsert){
		showDialog();

		// select a tsl instance to predefine a category
		if (sCat == "")
		{
			;
			
			
		}
		_Pt0 = getPoint(T("|Select insertion point of symbol|"));		
		
		if (sTxt != "")
			_PtG.append(getPoint(T("|Select insertion point for text|")));

		Map mapXml;
		mapXml.readFromXmlFile(sPath);

		if (sSymbolName != "")
		{
			Entity ents[0];
			// Maps
			Map mapCategory, mapSymbol, mapPline, mapTxt;
			
			// get the map of selected category
			String sCatName;
			if (sCat != "")
				sCatName = sCat;
			else
				sCatName = "Undefined";
				
			mapCategory = mapXml.getMap(sCatName);	
			
			// the pline map
			mapSymbol.setString("Name", sSymbolName);				
			mapSymbol.setVector3d("vx", _XU);
			mapSymbol.setVector3d("vy", _YU);		
			mapSymbol.setVector3d("vz", _ZU);
			mapSymbol.setPoint3d("ptOrg", _Pt0);
			
			mapSymbol.setDouble("hatchScale", dHatchScale);
			mapSymbol.setDouble("hatchAngle", dHatchAngle);
						
			// pline counter
			int nCnt;
			
			// select plines not to be hatched
			PrEntity ssE(T("|Select a set of polylines|") + " " + T("|no hatching|"), EntPLine());
  			if (ssE.go())
  	  			ents = ssE.set(); 					
			for (int i = 0; i < ents.length(); i++)
			{
				EntPLine epl;
				epl = (EntPLine)ents[i];
				if (nColor == -2)
					mapPline.setInt("Color", epl.color());	 
				mapPline.setString("Hatch",sArHatch[0]);// hatch pattern set to none	
				mapPline.setPLine("pl"+i, epl.getPLine());
				mapSymbol.setMap("PLine"+nCnt,mapPline);
				nCnt++;
			}
			
			// select a set which will be be hatched
			PrEntity ssE2(T("|Select a set of polylines|") + " " + T("|Polylines will be closed and hatched|"), EntPLine());
  			if (ssE2.go())
  	  			ents= ssE2.set(); 					
			for (int i = 0; i < ents.length(); i++)
			{
				EntPLine epl;
				epl = (EntPLine)ents[i];
				if (nColor == -2)
					mapPline.setInt("Color", epl.color());	 
				mapPline.setString("Hatch",sHatch);// hatch pattern	
				PLine plSymbol = epl.getPLine();
				plSymbol.close();			
				mapPline.setPLine("pl"+i, plSymbol );
				mapSymbol.setMap("PLine"+nCnt,mapPline);				
				nCnt++;
			}  		
							


			// the text map to the symbol map
			if (sTxt != "")
			{
				mapTxt.setPoint3d("ptOrg", _PtG[0]);
				mapTxt.setString("Text",sTxt);	
				mapSymbol.setMap("Text", mapTxt);
			}



			// write symbol to category
			mapCategory.setMap(sSymbolName, mapSymbol);

			mapXml.setMap(sCatName , mapCategory);
			mapXml.writeToXmlFile(sPath);
		}	
		else
			reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("Incorrect user input.") + "\n" + 
			T("You must enter a valid name for the symbol") + "\n" + 
			"*****************************************************************");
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
M"`#2`3P#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"Y0`4`%`!0`CMM'3))P!_G
M_.*`&B,CD-\W<GH?P_EWZ<T`/&<<]:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@")V#'D'8IY(]?\``?S';%`#TR/X@RXX/?\`^O\`YZT`.H`*`"@`H`*`&3?=
MJ9%1W(%!8UFM35Z#V`V_*>1UILE>9'DU)89-`!DT`&30`9-`!DT`&30`9-`!
MDT`2)]VJ1#W)ZU,@H`*``D`9)P!0`U06;>1CLOT_^O\`X=#F@!U`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`UR?NK]X_H/\]/?VS0`Y0%4`=`,"@```Z#%`!0
M`4`%`!0`4`,EZ5,BHD?&STJ>A?4:.#QS4C8C#!H8T)2&%`!0`4`%`!0`4`%`
M$B?=JD0]R>M3(*`$=MHX&2>`/6@!C%C@.`%S@X.<_H._^<9H`DH`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`&;W8G8@('&2V,_H:`"/^(G[V<'^GZ?YSF@!]`!
M0`4`%`!0`4`%`$<WW:F1<-R,_=`J"UO<!@-Q1U%T&&I*"@84`%`!0`4`%`!0
M`4`2)]VJ1#W)ZU,@H`1U)P1U4Y&:`&'<Y"["HR"22.QSVS0!)0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`,&Z/("E@23QCC/UQ_G]0!8P0"S#!8YQZ<`?TH`=
M0`4`%`!0`4`%`!0!'-]VID7#<A)S61H`-,!*0PH`<J%N@II-DN21((0/O&KY
M2',,1#O3L@NPQ$>]%D*[#RE/W32Y4/F8QHV7WJ7$I23&5)9(GW:M$/<F#`N5
M[@?Y_P`^XK0R%H`*`$9@HR?4#\^*`%H`0."Y7N/_`*W^-`"T`(7`)'/`R<#-
M`"!P0AYPXX_G0`Z@`H`*`"@`H`*`$9@JDGM0`H((R#D&@`H`*`$#`EA_=./Z
MT`#,%&3Z@?GQ0`JD,H(Z$9%``Q"J2>@&30`TR8(RK`<#/H3_`)[<4`*K!AD4
M`+0`4`1S?=J9%PW(*R-0H`*`)4CQ\S5HH]S.4NPCS@<(*;=A*-R(EFZFH<BU
M$,4KCL&*+A8!D=":=Q6)4F(X;FJ4B7$<R+(,KUIM7)3:&KD#!J4K%-W'*C@J
MQQG.2,<\]LYYQ].PK0S&A'PJE.%3;UZ]/\._7H<4`."'*'9T]^G^'X9'8\8-
M`#1&=@79@\;FSC=R,G^?)Y_.@`:,\KM^3=D``>@]>/7WH`18I,9/WMI`.>AV
MCG]#0`J1$,ORD`-G!QZ'G`X]/?\`*@"0?Z]O=1C\S0`T`A8%/4=1^!H`EH`*
M`"@`H`*`"@!DBLQ4+@`'.3S^GZ_A0`U5=".-V,@8XZX/X`=.]`#4C8;<KR$Q
MG=[>HY_#IW'-``(R`N8\J,_+Q[<XZ>O3USW-`"^6<EL?-N7!SGCC/]?<T`-$
M;[\[2,D%N@!.0>W/KUYH`3R6PHP>%`&,<'N>>F?4<_C0!(4(@D&.3N/'?.:`
M%)+./E)3C!!&#[]?\]?3``L7W/JQ/ZF@!]`!0!'-]VID7#<@K(U"@"6).-S5
MI%=3.4N@R60N<#I0V$8C`*BY8M(84`%`!0`4`*C%#QTJD[$N-R8D-R*TW,]B
M2F2%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0!'-]VID7#<@K(U%1=S`4TKLENR))VVKL%:-V,XJY"!69J2I$3R>*I1)<Q
M)4"8]Z'&P1E<94%CUB+>U4HMDN21((1WJN0CG8AA':CD#G(F4J<&H:L:)W')
M]VJ6Q+W+%:&04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`$<WW:F1<-R"LC4E@')-:01G-D3G<Y-*3'%$\:*!NZTXHF4GL
M/#!NAS5D$-S_``_6ID7$C!P0:S-"?SE"9/7TK5,R<7<C^T,3P.*7,/E)HVWK
MFFG<EJPRX^Z#2DAQ8R/[M2BV6*T,@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`(YONU,BX;D%9&I-%Q$36L=C*6Y!W-9L
MT0'.,9XIW%8GM_NU<3.0VY_A^M$AQ(ZR-1",TQ#E4L<"A*X-V+*+M7%:I6,6
M[LKW#[B%':DV5%"Q_<J44RQ6AD%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0!'-]VID7#<@K(U)H>8R*UCL92W(.YK-FB%
M`)I!<F@!"\UK$RD)<`G;CUHD$2+VK(U)4ASR:M1(<^Q)P@J[6(W(9)'?A00*
M3922(PA')%0[EJQ*GW::$]R>M#(*`$;=CY<`^IH`:N4;:22#R"?Y?U_/H!0`
M^@!@W/\`,K8'0=P??\>W_P!<B@!XSCGK0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`5[F;9@#<`&&6'YX_+G]/7`!.NX'#<CLW^/\`G\NE`"T`%`!0`4`%`$<W
MW:F1<-R"LC4D@/)%:19G-#)!M<BID5%Z#X649R13B3,E\Q/[PJR+,/,3U%`6
M978@R\=*A[FBV+`D3`^859G8/,3U%`68;T]10%F1SNNS"D<T,:&Q?<J$6RQ6
MAD%`!0`C*&&#0!'O,BHK#`?J>QX[=^??''O0!+0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`([$8"_>/3_`!_#_P"MWH`:8E*JIS\I!!]_\]:`'T`%`!0`4`%`
M!0`V12PXJ9*Y478A\IO\BHY6:<R%5&5@?Z4TFB6TQTB[\'!S5-7%%V&>43ZU
M%F5S(3R3[T[,+H/)/O19A=!Y)HLPYD'DGWHLPN@\D^]%F%T'DGWHLPN@\D^]
M%F%T2(A"XII";):LS"@`H`1F"C)H`CV&-49CD)U'8<=N_'OGCWH`EH`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`89/F(5&;'<8Q^I%`!'SN8_>)P1Z>@_P`^OIB@
M!]`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"-NQ\N"?
M0T`-7+MN((`X`/\`/^GY]0:`'T`,&Y/E5<CJ.P'M^';_`.L30`\9QSUH`*`"
M@`H`*`"@`H`*`"@`H`*`"@!@/EY#`D9)!`)ZG/;_`#_0`(\G<Q!&XY`/7H!0
M`^@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`0L`<$XXS0`H.
M1F@`H`*`"@`!!)`['!H`"0HR?7%``"",@Y!H`*`"@`H`*`"@!"ZAMN>?IQ^?
M2@!6(523T`R:`"@!-PW;<\^G^?H:`%H`*``D#K0`C.%."&_!2?Y4`"L&&1T^
ME`"T`%``""2!V.#0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!'(I:5"/X
M03ST[=?\]>>U`#7WL6*[A\H]?4Y_3TY]#0`(64@G<R\@<'VQU)/KR?Y8H`1,
MG;GS`P7WY./?C\^_Z@`,X7=OV\],YSQC_:]>O^%`"A6!9OFSN7C\L]./Z#M0
M`SYR_1N2"1@\'<.YX]>F!0`!7"H`6&%`'!//?N!Z=>/3B@">,':<YR6/7Z_X
M4`.H`*`"@`H`C;(D^7=DD9&.#[Y^GN.G3U`&."5D&'+D-ZXQSCV].G/ZT`*X
M9=RC<5('/)]<].?3@=*`&(K%U9@W!'."/[P'OZ?UH`%$A'+-DXW8!'<9YS]?
MN\?I0!),&SE=W"L1CUXQ_P#JH`8ZMN*_,4!]3TRI^OKCOZ4`2R-AMOS`8R2`
M3^''^?3U``QV(5]BM@IA0`1@\_EV^O:@!"2''+[BQZ9QC!Q_L^G]>]``,X7=
MOV\],YSQC_:]>O\`A0`H5@6;YL[EX_+/3C^@[4`(`X5.7)*@MGV(_IGZ^YH`
M<FYIB2&"\XS]%_\`K_\`ZZ`):`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!`BABP4`GJ0*`%H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*``$$9!R#0`4`&0,<]:`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`#(SC/-`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(P8_=('U&
M?ZB@!N)?[Z?]\G_&@`0MO96(.`#P,>ON?2@!]`!0`4`%`!0`4`(RANN<>GK_
M`)_*@!H^1L?PD\>Q_P#K]O?CT%`#R0!DG`%`#`N\EF''11TP/\<_EQT.:`'@
M8&,D_6@`H`*`"@`H`*`"@`H`*`"@`H`*`*ZN^X.2OS*F1CU)]Z`)W<)C.>3C
M@4`(9`&Q@X!P3V!_GW%`"JP8D#L?\_X?4&@!:`"@`H`*`"@`H`*`"@`H`*`"
M@!&=4^\P7/J<4`-\Z+_GHG_?0H`:)8_.8^8N-H[_`%H`=YT7_/1/^^A0`\$,
M,J01ZB@`H`*`"@`H`*`$8`J=W2@"(,Q6,2#`8XY/)X[CMGZGTH`FH`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`JH?NKM;.U!]T]CS0!9=2R@#U!_(YH`848L>FTL
M&SW&,?X>M``D;*P;=R?O#MSSQ^/3/;-`$E`!0`4`%`!0`4`%`!0`4`%`!0`C
M,%&30`WR]W,G)],\?EW_`!H`<RJPPR@CW%`#<%.02R]P>2/IW/\`G'H0!X((
MR#D&@`H`*`"@`H`*`"@!BQ!2I!;"]!G@?Y]Z`'T`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`)M&XMW(`_G_C0`M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`U@3*G
M'`!/X\?T)H`=0`4`%`#8@0F",8)`^F>/TH`=0`4`(652`6`)Z9/6@!:`#(SC
M/-`!0`4`&1G&>:`"@`!!&0<@T`%`!0`4`%`!0`4`%`!0`4`)O4YPP^7KSTH`
M4D`9)P!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`A95(!8`GID]:`%H`*``$'H<
MT`&1G&>:`"@`H`,CU'!Q0`9!SSTH`BE(5B<C)7&TC[W7@?Y/;B@!&=_.QN`&
M0`">H^F,_CG''L:`&>9)M7YNJJ23@8SGV^@Z?K0`[?)M8[A\J;N!UZ_X?X8H
M`4NP+_-T/IT&?TXYYR#U'&10`#+2+MDR,-\P'T_#]/;KS0`WSF)0Y`SMRI/7
M..@QGOZ]J`&QLRQ<'&=O4XP-HYZ'J1C_`.O0!+$S,WS-G"CIT/)YZ>WTH`EH
M`*`"@`H`*`"@`H`*`(-VU&"D-M0X..5QV/\`D=.E`!(V4D!?G##9CH.?Q_$\
M?F*`!W=25W#L2QXQG/L?3OGK0`!WZEN@7ITQDY/3T'7IWH`4.TDI57PO/('L
MO^/^>*`&B5B%)?:25PO'(.,^_<_E0!8H`*`"@`H`*`"@`H`*`(I2%8G(R5QM
M(^]UX'^3VXH`:[,K/@XRPZG&!CKT/4C'_P!>@`#MQND"\<8_BY/MSVZ8Z\=1
M0`*S*KX]6VCU.3_G'\^P`F\"0XER"`"_''WOP_\`UT`.#L2F6ZGTZ\]??CTZ
M=3QT`"%W9OF8'C)`/0_D,?0DG]:`$(!C!(&1)P?3YJ`*]_\`Z]?]W^IH`OT`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`5"S'4-A8E?3
M/'2@"W0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#(_O2#L&_H*`$"*[R;U#
)8;`R,]A0`/_9
`




#End
