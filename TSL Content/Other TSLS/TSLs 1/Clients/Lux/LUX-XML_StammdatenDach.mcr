#Version 7
#BeginDescription
Version 1.3   27.03.2007   AL
   - Stammdaten erweitert
Version 1.2   22.08.2006   AL
   - Stammdaten erweitert
Version 1.1   14.08.2006   AL
   - Stammdaten erweitert
Version 1.0   18.05.2006   th@hsbCAD.de
   - schreibt Stammdaten für AV Dach
   - existierende Stammdaten aus AV Wand werden übernommen, bzw geändert
   - Umlaute sind zulässig






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};
	String sArFP[] = {"1 - Kehlbalkendach", "3 - Pfettendach mit Kniestock", "4 - KBD", "6 - Pfettend. o. Kniest.", "7 - Binderdach", "8 - Pfettendach"};
	String sArColor[] = {T("Armierungsputz"), "S1", "S2", "S3", "S4", "S weiß", "S grün", "S grau", "S blau", "pastellblau", "RAL x", 
		"LD 01 Buche hell","LD 02 Pappel","LD 03 Birke","LD 04 Walnuss","LD 05 Mahagonibraun","LD 06 weiss","LD 07 moosgrün","LD 08 platingrau","Lärche unbehandelt"};
	int nArColor[] = {255,52,42,30,16,255,82,8,5,150,210,31,32,33,22,21,255,94,253,42};

	
	String sArPfettenKopf[] = {"kein","Nr.1","Nr.2","Nr.3","Nr.4","Nr.5","Nr.6","a","b","c","d","e"};
		
	PropString sPath (0, "", T("Path"));
	PropString sBV(1, "", "Bauherr");
	PropString sKV(2, 0, "Kaufvertrag");
	PropString sUser1(3, "", "Bearbeiter" + " " + "Wand");
	PropString sUser2(4, "", "Bearbeiter" + " " + "Dach");
	PropString sUser3(5, "", "Bearbeiter" + " " + "Elektro");	

	PropString sColRafter(6, sArColor, "Holzanstrich Sparren");	
	PropString sColPlate(7, sArColor, "             Pfetten");	
	PropString sColGable(8, sArColor, "             Giebelschalung");	
	PropString sColOverhang(9, sArColor, "             Dachüberstände");	
	PropString sPfettenKopf(10, sArPfettenKopf, "Pfettenkopfprofilierung");	
	PropString sFP(11, sArFP, "Fußpunkt");	
		
	PropDouble dDN(0, 0, "Dachneigung");
	
	String sArKnTy[] = {T("Putz"), T("Holz waagerecht"), T("Holz senkrecht"), T("Holz diagonal"), T("Boden / Deckel"), T("Keilspund"), T("Rautenschalung")};
	PropString sKniesTyp(12,sArKnTy,T("Kniestock-Typ"));
	PropString sColKniest(13, sArColor, "Farbe Kniestock");
	PropString sHaustyp(14, "", "Haustyp");	


	
	
// _bOnInsert
	if(_bOnInsert){

		String sCurPath = dwgFullName();
		String sDwgName = dwgName();
		sCurPath = sCurPath.left(sCurPath.length() - sDwgName.length()-5);
		String sParPath;
		
		// only if parent folder possible
		if (sCurPath.length() > 6)
		{
		// find parent
			int n;
			for (int i = 0; i < sCurPath.length(); i++)
			{
				n = sCurPath.find("\\",i);
				if (n == -1)
					break;
				sParPath = sCurPath.left(n);
			}
			sPath.set(sParPath);
		}
		
		// Map
		Map map;		
		map.readFromXmlFile(sPath + "\\Stammdat.xml");
		sBV.set(map.getString("BAUHERR"));
		sKV.set(map.getString("KAUFVER"));
		sUser1.set(map.getString("NAME3"));		
		sUser2.set(map.getString("NAME2"));	
		sUser3.set(map.getString("NAME4"));	


		sColRafter.set(map.getString("sColRafter"));	
		sColPlate.set(map.getString("sColPlate"));	
		sColGable.set(map.getString("sColGable"));	
		sColOverhang.set(map.getString("sColOverhang"));							
		sPfettenKopf.set(map.getString("sPfettenKopf"));	
		
		sFP.set(map.getString("FUSSPUNKT"));	
					
		dDN.set(map.getDouble("DACHN"));
		
		sKniesTyp.set(map.getString("KniestockTyp"));	
		sColKniest.set(map.getString("KniestockColor"));	
		sHaustyp.set(map.getString("Haustyp"));	

		
		
		showDialog(T("|_Default|"));

		
		// set map entries
		map.setString("BAUHERR", sBV);
		map.setString("KAUFVER", sKV);		
		map.setString("NAME3",sUser1);		//Wand
		map.setString("NAME2",sUser2);		//Dach
		map.setString("NAME4",sUser3);		//Elektro
		map.setString("sColRafter",sColRafter);	
		map.setString("sColPlate",sColPlate);	
		map.setString("sColGable",sColGable);	
		map.setString("sColOverhang",sColOverhang);	
		map.setString("sPfettenKopf",sPfettenKopf);	
		map.setString("FUSSPUNKT",sFP);	
					
		map.setDouble("DACHN", dDN);	
		
		map.setString("KniestockTyp",sKniesTyp);	
		map.setString("KniestockColor",sColKniest);	
		map.setString("Haustyp",sHaustyp);		


		
		map.writeToXmlFile(sPath + "\\Stammdat.xml");
	
	// erase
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
M"`!W`(X#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0!3K$@!S3`7'N
M*+`&#18`P?2BP!@T`)2`*`"@`H`N5L6%`!0`4`%`!0`4`%`%.L2!>G)ZU6P#
M6^[^-"`%Z4F`OUH`3<QZ=*H8H(;IU]*30@J0"@`H`N5L6%`!0`4`%`!0`4`%
M`%4<#(ZUD0-H`1N1CWIH`&%'-&X#2<GFF,4-[4K`+P>0>:`%!W<'@T6$%(`I
M`7*V+"@`H`*`"@`H`*`"@"H#BLD0!&/I0T`A./K32`1!O8Y-,8XE0<$4K`!*
MJ<%:=@`E5ZK2L`AVL<`<^M,`S@[7_.AH`Z5(BY6I84`%`!0`4`%`!0`4`4ZQ
M(%!Q]*:8#77`XIC&\BF`YE.`>M`"89R!^M`#I#[4`(G!((P:`'9]>?K4W$%`
M%NM2PH`*`"@`H`*`"@`H`IUB0%`"Y(I@&3ZT7`,F@`R:`#)]:+@&3ZT7`2D`
M4`7*V+"@`H`*`"@!GF)_>%+F0KH<#D9%,8'@4`,S%_L_E4WB*Z';5_NC\J=D
M`%4`R5&/I1H`W,7^S^5*\0NA0$89`4_A35F&@NQ?[H_*BR&-)C!P0OY4M!70
MH\LG`"Y^E&@:"[%_NC\J=D,0A%Z@#\*'9"T%#JQP#FBZ87'4QA0`4`%`%>5-
MIR.AK.2L2]!87P=I_"G%]`3%F?\`A'XT2?0&-B3<V3T%**N"18K0H9+_`*LT
MI;"96K(DF@/4?C5Q&B4G`S5E%4G))K(@=%_K!3CN-%FM"B*?[H^M3(3&0??_
M``J8[B18K0H*`"@`H`1@&&#2:N#*K`JV#6>Q``%FQW-`%I5"@`5HE8M"TP&2
M_P"K-*6PF0(-S8]:S6I(1G#BA;@3RG"'WJY;%,@4?*Q]*@D6+_6"G'<:+-:%
M$4_W1]:F0F,@^_\`A4QW$BQ6A04`%`!0`A.!DT`5G;>V:R;N0"-M;-"=@+(.
M1D5J6+0`R7_5FE+83(8O]8*B.XD)(-KFD]Q#I6W!?IFFW<!0,0$^M/[(^@V+
M_6"E'<$6:T*(I_NCZU,A,9!]_P#"ICN)%BM"@H`*`"@"&9_X1^-1)]"6QL2;
MFR>@I)7!*X3)M.1T-$E8'H+"_P#"?PIQ?0$R>K*&2_ZLTI;"9#%_K!41W$AT
MXY!IR!D8Y.*D1/(,1$>E6]BNA%%_K!4QW$BS6A1%/]T?6ID)C(2`_)QQ4QW$
MB;>O]X5=T.X;U_O"BZ"XH.1D4Q@V<<=:3$R#R7]JCE8K,G50J@"K2L4@8!A@
MTVK@0>2V>U9\K)LR=<X&>M6AH20%D('6AZH&1QQLK@G&*E)IB2'R+N7`ZU35
MT-C$B8."<8%2HNXK$D@+(0.M4]4-D<<;*X)QBI2:8DB:K*&2J64`>M3)7$R+
MR7]JGE8K,/)?VHY6%F'DO[4<K"S)D&%`-6M$-"%SNVJ,D>M)O6R"X@=@P#@#
M/0BB[ZBN.W?/M]LT[ZV'<=3&%`!0`4`%`!0`4`%`#`Q+LO84KZV%?4?3&(QV
MJ3Z4F[";L"G*@^HIH8M`!0`4`1E3N+(1GN*FVMT3Z!O.0'7'H:+]POW$*@S=
M^F:5M0MJ#[-QWM^%#M?4.HD9X<#.!TH6S$MA%7,6XDYQQ0EI<=A=N8]Q)SBB
MUU<+:`Q)1.>30]D#!EV%=I/)P:&K,+:BE=CKMSSUHM9A:P8\QFSG`XQ1:[#=
MA&,2,,T+<%N-(3^)B6]J6@M!?O09/:GN@Z`?EC4`GYNM#T0/03*KRF[/\Z6B
MV"Z',-TH&2!BF]6-ZL1OW3?+T-#]W85K;#BK*Q*X(/:G9K8=F@(9R-PP!1JP
MU8,")`P&>,4/>XWN)AE8X4')ZTM4+8%5@6SW%"3U"S%52(MN.<&FEH/H*%/E
M;>^*$M`6PTJVU!CH>:+/05ASJ25QV-#6HWN#J2Z$=!UH:!B$,C$J,@]J-4+8
M$5MS%N,T),$F(H=1M"CZTE=:!J"H?+*GKVIV=K!;0-K,@XP5Z4K-H-Q<R-QC
;;ZG-/5AJ+@^;GMC%.VH^HV9&8C`S2DFP:/_9
`






#End
