#Version 8
#BeginDescription
/// Version 2.6   29.03.10   th@hsbCAD.de
///    - wird der Fußbodenaufbau verändert, so werden alle verfügbaren LOP's 
///      der Etagen EG, OG und DG aktualisi






















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL schreibt die Stammdaten für AV Wand
/// existierende Stammdaten aus AV Dach werden übernommen, bzw geändert
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 2.6   29.03.10   th@hsbCAD.de
///    - wird der Fußbodenaufbau verändert, so werden alle verfügbaren LOP's 
///      der Etagen EG, OG und DG aktualisiert
///  Version 2.5   22.03.10   AL
///  Farbpalette erweitert
/// Version 2.4   16.03.09   AL
///  Neue Abfrage "Federschiene an Decke"
/// Version 2.3   25.02.09   AL
///    - showDialog(T("|_Default|")); Vorgabe wurde angepasst!
/// Version 2.2   17.02.09   th@hsbCAD.de
///    - Füllholzbohrungen ergänzt
/// Version 2.1   11.06.08  AL
///    - Farben aktualisiert
/// Version 2.0   21.04.08  AL
///    - AW-Dämmung - BKM hinzu
/// Version 1.9   25.03.08  AL
///    - Abfrage "AW-Dämmung" ergänzt.
/// Version 1.8   08.02.08  AL
///    - Farbpalette erweitert
/// Version 1.7   28.08.07  AL
///    - Kniestock-Typ erweitert "DWD (Klinker)"
/// Version 1.6   20.06.07  AL
///    - Fuspunkt 4 und 6 werden einzelen aufgeführt
/// Version 1.5   29.04.07  AL
///    - Stammdaten erweitert/geä.
/// Version 1.4   21.02.07  AL
///    - Stammdaten erweitert/geä.
/// Version 1.3   12.01.07  AL
///    - Stammdaten erweitert
/// Version 1.2   29.08.2006   th@hsbCAD.de
///    - Stammdaten erweiter (Kniestockdämmung)
/// Version 1.1   14.08.2006   AL
///    - Stammdaten erweitert.
/// Version 1.0   18.05.2006   th@hsbCAD.de
///    - schreibt Stammdaten für AV Wand
///    - existierende Stammdaten aus AV Dach werden übernommen, bzw geändert
///    - Umlaute sind zulässig




// basics and props
	U(1,"mm");
	double dEps = U(.1);
	String sArNY[] = {T("No"), T("Yes") };
	String sArWithOut[] = {"ohne", "mit"};
	String sArFHBohrung[] = {"ohne", "1 x", "2 x"};
	String sArDaem[] = {T("Glaswolle 035 - (ab BB 01.2008)"), T("Glaswolle 040 - (BKM ab BB 01.2008)"), T("Steinwolle 040 - (bis BB 12.2007)"), T("")};
	String sArSani[] = {T("Kunststoff"), T("Kupfer"), T(""), T("")};
	String sArFP[] = {"1 - Kehlbalkendach", "3 - Pfettendach mit Kniestock", "4 - KBD", "6 - Pfettend. o. Kniest.", "7 - Binderdach", "8 - Pfettendach"};
	
	
	PropString sPath (0, "", T("Path"));
	PropString sBV(1, "", "Bauherr");
	PropString sKV(2, 0, "Kaufvertrag");
	PropString sHaustyp(3, "", "Haustyp");	
	PropString sUser1(4, "", "Bearbeiter" + " " + "Wand");
	PropString sUser2(5, "", "Bearbeiter" + " " + "Dach");
	PropString sUser3(6, "", "Bearbeiter" + " " + "Elektro");	
	
	//PropString sEckFasch(7, sArNY, "Eckfaschen");		
	//PropString sFenFasch(8, sArNY, "Fensterfaschen");	
	//PropString sGurtWick(9, sArNY, "Gurtwickler");		
	PropString sAWDaemm(9, sArDaem , "AW-Gefachdämmung (Baubeschreibung)");	
	PropString sDichtband(10, sArNY, "Dichtband oben an AW");	
	PropString sSchweissbahn(11, sArNY, "Schweissbahn EG-IW (Österreich)");		
	PropString sSanitaer(12, sArSani, "Sanitär");	
	PropDouble dFbaEG(0, 0, "FBA" + " EG");
	PropDouble dFbaOG(1, 0, "FBA" + " OG");
	PropDouble dFbaDG(2, 0, "FBA" + " DG");	
	
	PropString sDeckenver(13, sArNY, "      Deckenverschraubung");	
	PropString sFHBohrung(20, sArFHBohrung, "      Füllholz-Verschraubung",0);
	PropDouble dMiWo(3, 0, "      Mineralwolle in Decke");
	PropDouble dAWDe(4, 0, "      AW-Dicke (ohne GKB)");
	PropDouble dDBHoehe(5, 0, "      Deckenbalkenhöhe");
	PropString sFederschieneDecke(21, sArNY, "      Federschiene an Decke");	

	PropString sFP(14, sArFP, "Fußpunkt");	
	PropDouble dDN(6, 0, "Dachneigung");
	PropDouble dSparrenH(7, 0, "Sparrenhöhe");
	PropDouble dTraufe(8, 0, "Traufenüberstand");
	PropDouble dIWHDG(9, 0, "Innenwandhöhe DG");
	PropDouble dTreppenkeil(10, 50, "Paralleler Treppenkeilabstand");
	PropDouble dKnaggenH(11, 0, "      FP1 - Knaggenhöhe");
	PropDouble dKnaggenEin(12, 0, "      FP1 - Knaggenausklinkung im Sparren");
	PropDouble dKnaggenL(13, 0, "      FP1 - Knaggenlänge");
	PropDouble dFPfettenB(14, 0, "FP3/4/6/8 - Fusspfettenbreite");
	PropDouble dBeplankOSB(15, 0, "FP3/6 - Beplankungsstärke OSB");
	PropDouble dOkFPfOkDB(16, 0, "FP3/4/6/8 - Abst. OK-Fußpfette bis OK-DB");
	PropDouble dDeckenSplD(17, 0, "FP3/4/6/8 - Stärke Deckenspanpatten");
	PropDouble dFPRuecksp(18, 0, "FP3/4/6/8 - Fußpfettenrücksprung");
	PropDouble dLWinkelD(19, 0, "      FP4 - Stärke L-Winkel");
	PropDouble dLaschenB(20, 0, "      FP4 - Laschenbreite");
	PropDouble dStrAufl(21, 0, "      FP4 - Strebenauflager");
	PropDouble dAbstStrFP(22, 0, "      FP4 - Abstand Strebe Fußpfette");
	PropDouble dSystemAchsA(23, 0, "      FP4 - Systemachsabstand");
	PropDouble dFPfettenObH(24, 0, "      FP4 - Fußpfettenobholz");

	 	String sArKnTy[] = {"Putz", "Holz waagerecht", "Holz senkrecht", "Holz diagonal", "Boden / Deckel", "Keilspund", "Rautenschalung", "DWD (Klinker)"};
	PropString sKniesTyp(15,sArKnTy,T("Kniestock-Typ"));
		String sArColor[] = {T("Armierungsputz"), "S1", "S2", "S3", "S4", "S weiß", "S grün", "S grau", "S blau", "pastellblau", "RAL x", 
		"LD 01 Buche hell","LD 02 Pappel","LD 03 Birke","LD 04 Walnuss","LD 05 Mahagonibraun","LD 06 weiss","LD 07 moosgrün",
		"LD 08 platingrau","LD 09 lichtgrau","LD 10 graphitgrau","LD 11 zinkgelb","LD 12 braunrot", "LD 13 fernblau", "Lärche natur",
		"LL a transparent", "LL b hellbraun", "LL c dunkelbraun", "LL d hellgrau", "LL e dunkelgrau", "keine"};
	
		int nArColor[] = {255,52,42,30,16,255,82,8,5,150,210,31,32,33,22,21,255,98,253,253,253,52,32,141,32, 32,52,42,8,254, 7};
	PropString sColKniest(16, sArColor, "Farbe Kniestock");
	PropDouble dKnSchUeU(25, 60, "Schalungsüberstand unten");
	PropString sKnDaemm(17, sArWithOut, "Dämmung");

		String sArPfettenKopf[] = {"kein","Nr.1","Nr.2","Nr.3","Nr.4","Nr.5","Nr.6","a","b","c","d","e"};
	PropString sPfettenKopf(18, sArPfettenKopf, "Pfettenkopfprofilierung");	
	PropString sColPlate(19, sArColor, "             Pfetten");	//Pfette

	
	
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
		sUser1.set(map.getString("NAME3"));		//Wand	
		sUser2.set(map.getString("NAME2"));	//Dach
		sUser3.set(map.getString("NAME4"));	//Elektro
		sHaustyp.set(map.getString("HAUSTYP"));	
		//sEckFasch.set(map.getString("ECKFASCHEN"));			
		//sFenFasch.set(map.getString("FENSTERFASCHEN"));							
		//sGurtWick.set(map.getString("GURTWICKKA"));			
		sAWDaemm.set(map.getString("AWDaemm"));	
		sDichtband.set(map.getString("Dichtband"));	
		sSchweissbahn.set(map.getString("SCHWEISSBAHN"));	
		sSanitaer.set(map.getString("SANI"));	
		sFP.set(map.getString("FUSSPUNKT"));							
		sDeckenver.set(map.getString("DECKENVER"));		
		sFHBohrung.set(map.getString("FUELLHOLZBOHR"));				
		
		dFbaEG.set(map.getDouble("FUSSBODENAB"));
		dFbaOG.set(map.getDouble("FUSSBODENAB_OG"));		
		dFbaDG.set(map.getDouble("FUSSBODENAB_DG"));	
		dDN.set(map.getDouble("DACHN"));		
		dMiWo.set(map.getDouble("MINERALWOLLE"));	
		dAWDe.set(map.getDouble("AUSSENW"));	
		dDBHoehe.set(map.getDouble("DECKENBALKENH"));	
		sFederschieneDecke.set(map.getString("FEDERSCHIENE_DECKE"));	
		dSparrenH.set(map.getDouble("SPARRENH"));
		dTraufe.set(map.getDouble("TRAUFE"));
		dIWHDG.set(map.getDouble("IWH_NICHTTR_DG"));
		dTreppenkeil.set(map.getDouble("TREPPENKEILABST"));
		dKnaggenH.set(map.getDouble("KNAGGENH"));
		dKnaggenEin.set(map.getDouble("KNAGGENEIN"));
		dKnaggenL.set(map.getDouble("KNAGGENLAENGE"));
		dFPfettenB.set(map.getDouble("FUSSPFETTENB"));
		dBeplankOSB.set(map.getDouble("BEPLANK_SP_I"));
		dOkFPfOkDB.set(map.getDouble("OK_FUSSPF_OK_DB"));
		dDeckenSplD.set(map.getDouble("UK_KNIEST_OK_DB"));
		dFPRuecksp.set(map.getDouble("RUECKSPRUNG"));
		dLWinkelD.set(map.getDouble("L_EISEN"));
		dLaschenB.set(map.getDouble("LASCHENB_SENK"));
		dStrAufl.set(map.getDouble("STREBENAUFLAGER"));
		dAbstStrFP.set(map.getDouble("L_EISEN_ABST"));
		dSystemAchsA.set(map.getDouble("SYSTEMACHSABS"));
	dFPfettenObH.set(map.getDouble("FUSSPFETTENOBH"));

	
		sKniesTyp.set(map.getString("KniestockTyp"));	
		sColKniest.set(map.getString("KniestockColor"));	
		dKnSchUeU.set(map.getDouble("SCHUERZENUEBER_U"));
		sKnDaemm.set(map.getString("KNIEDAEMM"));	

	sPfettenKopf.set(map.getString("sPfettenKopf"));	
	sColPlate.set(map.getString("sColPlate"));//Pfette	


		showDialog(T("|_Default|"));
	
	// force reclac of LOP's of the floor height has changed
		double dArFbaBefore[] ={map.getDouble("FUSSBODENAB"),map.getDouble("FUSSBODENAB_OG"),map.getDouble("FUSSBODENAB_DG")};
		double dArFbaAfter[] ={dFbaEG,dFbaOG,dFbaDG};
		String sArFloorAbreviation[] = {"EG","OG","DG"};
		
		for (int i=0; i<dArFbaBefore.length(); i++)	
		{
		// compare befotre/after values	
			if (abs(dArFbaBefore[i]-dArFbaAfter[i])>dEps)
			{		
			// get house groups	
				Group grHouses[] = Group().subGroups(FALSE); 
				for (int h=0; h<grHouses.length(); h++)
				{	
				// get floor groups and find elements	
					Group grFloor[]=grHouses[h] .subGroups(true);
					int n;
					for (int f=0; f<grFloor.length(); f++)
					{
						
						if (sArFloorAbreviation[i]==grFloor[f].namePart(1) && grFloor[f].elementLinked().bIsValid())
						{
							Element el = grFloor[f].elementLinked();
							// collect tsl's assigned to it
							TslInst tsl[0];
							tsl = el.tslInst();		
							for (int t=0; t<tsl.length(); t++)
							{
								if (tsl[t].scriptName().makeUpper() == "LOP")
								{
									if (n==0)
										reportMessage("\n*** " + scriptName() + " ***\n"+ "Aktualisiere Fußbodenaufbau " + sArFloorAbreviation[i] + " von " + dArFbaBefore[i] +" in " +  dArFbaAfter[i]);
									reportMessage("\n    "	+ el.number() + " " + tsl[t].propString(0));
									n++;
									tsl[t].transformBy(Vector3d(0,0,0));
								}
							}// next t tsl	
						} 
				 	}// next f floor
				}// next h house	
			}
		}// next i level
	
	
		// set map entries
		map.setString("BAUHERR", sBV);
		map.setString("KAUFVER", sKV);		
		map.setString("NAME3",sUser1);	//Wand		
		map.setString("NAME2",sUser2);	//Dach
		map.setString("NAME4",sUser3);	//Elektro
		map.setString("HAUSTYP",sHaustyp);			
		//map.setString("ECKFASCHEN",sEckFasch);		
		//map.setString("FENSTERFASCHEN",sFenFasch);
		//map.setString("GURTWICKKA",sGurtWick);		
		map.setString("AWDaemm",sAWDaemm);
		map.setString("Dichtband",sDichtband);
		map.setString("SCHWEISSBAHN",sSchweissbahn);
		map.setString("SANI",sSanitaer);
		map.setString("FUSSPUNKT",sFP);		
		map.setString("DECKENVER",sDeckenver);		
		map.setString("FUELLHOLZBOHR",sFHBohrung);	
		
		map.setDouble("FUSSBODENAB", dFbaEG);	
		map.setDouble("FUSSBODENAB_OG", dFbaOG);	
		map.setDouble("FUSSBODENAB_DG", dFbaDG);			
		map.setDouble("DACHN", dDN);			
		map.setDouble("MINERALWOLLE", dMiWo);		
		map.setDouble("AUSSENW", dAWDe);	
		map.setDouble("DECKENBALKENH", dDBHoehe);	
		map.setString("FEDERSCHIENE_DECKE",sFederschieneDecke);	
		map.setDouble("SPARRENH", dSparrenH);	
		map.setDouble("TRAUFE", dTraufe);	
		map.setDouble("IWH_NICHTTR_DG", dIWHDG);	
		map.setDouble("TREPPENKEILABST", dTreppenkeil);	
		map.setDouble("KNAGGENH", dKnaggenH);	
		map.setDouble("KNAGGENEIN", dKnaggenEin);	
		map.setDouble("KNAGGENLAENGE", dKnaggenL);	
		map.setDouble("FUSSPFETTENB", dFPfettenB);	
		map.setDouble("BEPLANK_SP_I", dBeplankOSB);	
		map.setDouble("OK_FUSSPF_OK_DB", dOkFPfOkDB);	
		map.setDouble("UK_KNIEST_OK_DB", dDeckenSplD);	
		map.setDouble("RUECKSPRUNG", dFPRuecksp);	
		map.setDouble("L_EISEN", dLWinkelD);	
		map.setDouble("LASCHENB_SENK", dLaschenB);	
		map.setDouble("STREBENAUFLAGER",dStrAufl);	
		map.setDouble("L_EISEN_ABST",dAbstStrFP);	
		map.setDouble("SYSTEMACHSABS",dSystemAchsA);	
		map.setDouble("FUSSPFETTENOBH",dFPfettenObH);	

		
		map.setString("KniestockTyp",sKniesTyp);	
		map.setString("KniestockColor",sColKniest);	
		map.setDouble("SCHUERZENUEBER_U",dKnSchUeU);	
		map.setString("KNIEDAEMM",sKnDaemm);	
	
		map.setString("sPfettenKopf",sPfettenKopf);	
		map.setString("sColPlate",sColPlate);//Pfette	

	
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
M"`!W`(X#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"Y0`4`%`!0!G4&X`9.!0(=
MM_VE_.D%Q-A],T!<-K>AH"XA!'44P"@84`%`!0!HT&`4`%`!0`4`%`!0`4`9
MU!N.`V\GKV%(EC3]W\:8,04#0O\`*@`WGMTH)%P&&5_$4#3$H*"@`H`T:#`*
M`"@`H`*`"@`H`*`*`X7<.3_*D;#>],`/W?QH$P`P,F@-A"<]:!!F@=P]P>:`
M'<-[-_.D"8E,H*`-&@P"@`H`*`"@`H`*`"@#/4X/L>M!LP9<<CD'H:`3$Z=>
MM`FQ47>3D\TA"G8#@J?SH'<4[%;!4_G0*X'8IPR'\Z!W$^5CM`P?7-`F!Z[7
MX/K0"8T@@\TRC1H,0H`*`"@`H`*`"@`H`SJ#<56QP>0:0F@9<+D<Y/!H)&<B
MF`]T(`(YI`(`SD?SI@.D.>WL*0")QE<8-`!N/?!^HH*L(3FF!HT&(4`%`!0`
M4`%`!0`4`9U!N%``"1T-`A=S>IH"PF3ZT`!)/4T`+N/J:`L&X^IH"PE`PH`T
M:#`*`"@`H`#P,T`,\Z/^^*"N5CP01D<@T$@2`,GH*`(MUO\`['Y4%VD/$<9&
M=B_E03=B,D:C)50/I0";8W=;_P"Q^5!5I#E6)QE54CZ4$NZ%\M/[B_E0%V,)
M@!P0F1[4#M(%,+'`"D_2@&I(?Y:?W%_*@5V(RQ(,LJC\*!J[%61'.%;)H$TT
M.H$%`!0`4`5+B+8VX?=-(UB[BVTN#L/0]*8I*^HMS+GY!^-`1749;Q[VR1\H
MH')V+E!D1W'^H;\/YT%1W*5!J6+1N67\:")EDG:I)[4&:,XG))/>@V)+?_7K
M^/\`*@4MB[09$%W]Q?K07`CM?];^%`Y;%N@S"@`H`*`$=0ZE3T-`T[%!U*,0
M>HH-4[@H+M@<DT@+Z*$4*.U,R;N+0(CN/]0WX?SH*CN5(EW.%]0?Y4C1NPL+
M;95/OB@&KHLW+;8C[\4S..Y55<H[>@'\Z1H.M_\`7K^/\J8I;%V@R(+O[B_6
M@N!':_ZW\*!RV+=!F%`!0`4`!(`R>@H`H2N9'+?E2-DK!&YC<,/QI@U<O@A@
M".0:#'8*`([C_4-^'\Z"H[E:W_UZ_C_*@N6PDR[96'OFD-/0?</O"?3-`DK"
MA=MHQ]>?UIBO[PRW_P!>OX_RH'+8NT&1!=_<7ZT%P([7_6_A0.6Q;H,PH`*`
M"@"M=29.P?C0:1749;Q[VR?NBD.3L+<1[&W#H:`B[CK63!V'H>E,4EU+-!F1
MW'^H;\/YT%1W*UO_`*]?Q_E07+8DNU^96]>*!0V*X&2`*"RY,-ML1Z`4&2UD
M5[?_`%Z_C_*@N6Q=H,B"[^XOUH+@16[!9,L<#%!4E=%KS8_[XH,^5AYL?]\4
M!RL<"",@Y%`A'W;3MZ]J!JU]2K]FD)[?G2-.9%I%"*%':F9MW!U#J5/0T`G8
MJ_9I`>,?G2-.9%I-VT;NO>F9NU]!LREXBHZF@$[,AA@=)0QQ@>]!;DFB:9#)
M'@=>U!,79D,5NZR`MC`I%.2L33*7B*CJ:9"=F0PP.DH8XP/>@MR319H,R*XC
M:10%]:"HNQ!]FD]!^=(OF0?9I/0?G0',@^S2>@_.@.9%J)2L:J>HIF<G=C&D
M8N4C4$CJ30-)6NP$CJX610,]"*0^56NA^_\`>[,=LYIDVTN.H$%`!0`4`%`!
M0`4`%`#%<F9DXP*!VTN/H$([;$+8SB@:5W8%.Y`?49H$Q:`"@`H`B9&WEXF&
M>XI%IZ68@D(8"9`/0T!;L-,8-S@YZ9H'S:!((]Y\UR?0#M0";MH$+?+*H)V@
M<9H!K5"+&&@WDG(!(YZ4`Y:V%\O=#YC,2V,YS0%[.PDA+1Q'/)/6@%HV+)'Y
M;IL9AN."<T`G=:BE!%+'M)^;@T!?F3N`7SI'W$X4X`H%?E6@0KMFD&<X'>@)
M.Z&$1<[W+-[4%:B_?M<L3E3Q0&T@;]W$@!(W\F@%JQI*)AH]^X>O>@+-[DCC
M?<*,D`KSB@E.R&R?Z.XV=".AH&O>6H\H\;LT>&#=10*Z:U`J\Q7<H50<]<YH
M"ZB*X99@ZKN!&.M,%9JPW:\;MA`VXY!S2"Z:!(W!DW#)8=:`;6@Y$86^PCYL
M'BF)O6XJHPM]N/FP1B@&];C#&VR(8Y4\TAW5V/E1F>,@9P<FF).R82(S21D#
M@'F@$[)C2'B=F0!E;J,]*0]&K!&C[W9QC<.U`-KH(@D0;%1<_P![-`VT]02)
MA`R$<YX]Z!-J]PV.\:\;63ISUH"Z3]1<S/QM">IS0'NH?M/GAL<;<9IBOH1W
+,;N5VC.*!Q:0_]F.
`





















#End
