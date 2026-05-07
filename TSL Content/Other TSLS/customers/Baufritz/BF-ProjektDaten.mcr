#Version 8
#BeginDescription
/// Version 1.5   th@hsbCAD.de   22.06.2010
/// Feld Maßstab deaktiviert und in neues Feld Infornummer
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a plan header
/// </summary>

/// <insert Lang=de>
///  Wählen Sie die gewünschten Eigenschaften und einen Einfügepunkt
/// </insert>

/// <remark>
/// Erfordert _kPathHsbInstall + "\\Custom\\BfProjectData.dll
/// </remark>

/// Version 1.5   th@hsbCAD.de   22.06.2010
/// Feld Maßstab deaktiviert und in neues Feld Infornummer
/// Version 1.4   th@hsbCAD.de   27.05.2010
/// neue Felder: Maßstab, Artder Bestellung, Bestelldatum, Lieferdatum
/// Version 1.3   th@hsbCAD.de   26.05.2010
/// bugfix Sichtbarkeit Änderungen
/// Version 1.3   th@hsbCAD.de   25.05.2010
/// Infor-Nummer ergänzt
/// Version 1.2   th@hsbCAD.de   14.05.2010
/// Sichtbarkeit der einzelnen Felder wird je Instanz gespeichert
/// Vorschlagswerte bei neuen Änderungen
/// Version 1.1   th@hsbCAD.de   12.05.2010
/// neue Eigenschaften Handy2, Telefax und Email ergänzt
/// Version 1.0   th@hsbCAD.de   12.05.2010
/// initial

/// History

/// <remark>
/// Baufritz design copyright applies
/// </remark>
/// History


// basics and props
	U(1,"mm");
	double dEps = U(0.1);

	String strAssemblyPath = _kPathHsbInstall + "\\Custom\\BfProjectData.dll";
	String strType = "hsbSoft.Tsl.Baufritz.ProjectData";
	String strFunction = "RunFromTsl";
	
// properties
	String sArKey[0];
	sArKey.append("Art des BV");
	sArKey.append("Strasse / Nr");
	sArKey.append("PLZ / Ort");
	sArKey.append("Flur Nr");
	sArKey.append("Land");
	sArKey.append("Arbeitsplaner");
	sArKey.append("Sanitärbemusterer");
	sArKey.append("Abbundplaner");
	sArKey.append("Wandplaner");
	sArKey.append("Techniker");

	
	sArKey.append("Projekt Start");
	sArKey.append("Projekt Ende");

	sArKey.append("Bauherr");
	sArKey.append("Strasse / Nr");
	sArKey.append("PLZ / Ort");
	sArKey.append("Land");
	sArKey.append("Telefon privat");
	sArKey.append("Telefon geschäftlich");
	sArKey.append("Telefon Handy");
	sArKey.append("Telefon Handy2");
	sArKey.append("Telefax");
	sArKey.append("Email");	
		
	sArKey.append("Infornummer");		
	sArKey.append("Art der Bestellung");		
	sArKey.append("Bestelldatum");		
	sArKey.append("Lieferdatum");		


	String sArMode[] = {T("|Setup|"), T("|Project|")};
	PropString sMode(1,sArMode, T("|Mode|"));	
	PropDouble dTxtH(0, U(4), T("|Text Height|"));
	PropDouble dTxtHModifications(1, U(4), T("|Text Height|") + " " + T("|Modifications|"));
	PropString sDimStyle(0,_DimStyles, T("|Dimstyle|"));	
	PropString sGroup(2,"Haus\\Z\\Schriftkopf", T("|Group|"));	
	PropInt nColor(0,7, T("|Color|"));
	
	String sFileName = _kPathDwg + "\\ProjektDaten.xml";
	Map mapEntries, mapModifications;
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
		// read or create data
		_Map.readFromXmlFile(sFileName);
		if (_Map.length()<1)
		{	
			for (int i=0;i<sArKey.length();i++)
			{
				Map mapEntry;	
				mapEntry.setString("Label",sArKey[i]);
				mapEntry.setString("Value", "");
				mapEntry.setInt("Visible", 1);
				mapEntries.appendMap("Entry", mapEntry);
			}
			_Map.setMap("Entry[]",mapEntries);		
			_Map.writeToXmlFile(sFileName);			
		}	
		else
		{
			mapEntries=_Map.getMap("Entry[]");
		}

		Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, _Map);
		mapEntries = mapOut.getMap("Entry[]");
		mapModifications= mapOut.getMap("Modification[]");

		_Map.setMap("Entry[]",mapEntries);		
		_Map.setMap("Modification[]",mapModifications);
		_Map.writeToXmlFile(sFileName);	
					
		_Pt0 = getPoint();
		
		// create default grips
		double dThisTxtH = dTxtH*1.4;
		for (int i=0;i<mapEntries.length();i++)
		{	
			if (!mapEntries.hasMap(i)) continue;		
			_PtG.append(_Pt0 - _YW*(i+1)*dThisTxtH);
		}

		// search to group
			String sGroupName = sGroup;
			if (sGroupName =="") sGroupName="Haus\\Z\Schriftkopf";
			Group gr(sGroupName);
			if (!gr.bExists())
				gr.dbCreate();

		// update all other instances
			Entity ents[0];
			ents = gr.collectEntities(true,TslInst(),_kAllSpaces);
			for (int i=0;i<ents.length();i++)
			{
				TslInst tsl = (TslInst)ents[i];
				if (tsl.scriptName() == scriptName() && tsl!=_ThisInst)
				{
					tsl.transformBy(Vector3d(0,0,0));
				}	
			}	


		return;
	}
//end on insert________________________________________________________________________________
		
// standards
	Vector3d vx=_XW,vy=_YW;
// assign to group
	String sGroupName = sGroup;
	if (sGroupName =="") sGroupName="Haus\\Z\Schriftkopf";
	Group gr(sGroupName);
	if (!gr.bExists())
		gr.dbCreate();
	gr.addEntity(_ThisInst,true);
		
	
// read data
	Map mapXml;
	mapXml.readFromXmlFile(sFileName);	
	mapEntries=mapXml.getMap("Entry[]");	
	mapModifications=mapXml.getMap("Modification[]");	

// replace the visible flags by the values stored in _Map
	Map mapEntriesThis=_Map.getMap("Entry[]");	
	Map mapModificationsThis=_Map.getMap("Modification[]");		
	
	if (mapEntriesThis.length()>0)
	{
		Map map;
		for (int i=0;i<mapEntries.length();i++)
		{
			if (!mapEntries.hasMap(i)) continue;
			Map mapEntry;
			mapEntry = mapEntries.getMap(i);				
			Map mapEntryThis;
			// the entry does not exist in this, so we add it
			if (!mapEntriesThis.hasMap(i))
				mapEntryThis = mapEntry;	
			else			
				mapEntryThis= mapEntriesThis.getMap(i);		
			mapEntry.setInt("Visible",mapEntryThis.getInt("Visible"));
			map.appendMap("Entry", mapEntry);			
		}
		mapEntries = map;
	}
	if (mapModificationsThis.length()>0)
	{
		Map map;
		for (int i=0;i<mapModifications.length();i++)
		{
			if (!mapModifications.hasMap(i)) continue;
			Map mapEntry;
			mapEntry = mapModifications.getMap(i);	
			Map mapEntryThis;		
			// the entry does not exist in this, so we add it
			if (!mapModificationsThis.hasMap(i))
				mapEntryThis = mapEntry;			
			else
				mapEntryThis= mapModificationsThis.getMap(i);		
			mapEntry.setInt("Visible",mapEntryThis.getInt("Visible"));
			map.appendMap("Entry", mapEntry);			
		}
		mapModifications= map;
	}


// Display
	Display dp(nColor), dpModification(nColor);	
	dp.dimStyle(sDimStyle);
	dp.textHeight(dTxtH);
	dpModification.dimStyle(sDimStyle);
	dpModification.textHeight(dTxtHModifications);
	double dThisTxtH = dTxtH*1.4;
	
// mode
	int nMode = sArMode.find(sMode);

// reloacte grips if dimStyle changes and it was'nt located
	if (_kNameLastChangedProp == T("|Dimstyle|") || _kNameLastChangedProp == T("|Text Height|"))
		for (int i=0;i<_PtG.length();i++)
		{
			if (abs(vx.dotProduct(_Pt0-_PtG[i]))<dEps)
				_PtG[i] = _Pt0 -vy*(i+1)*dThisTxtH ;
		}	

// add triggers
	String sTrigger[] = {T("Änderung ergänzen"), T("|Daten bearbeiten|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: add modification / edit data
	if (_bOnRecalc && (_kExecuteKey==sTrigger[0] || _kExecuteKey==sTrigger[1])) 
	{
		setExecutionLoops(2);
		
		_Map.setMap("Modification[]",mapModifications);		
		_Map.setMap("Entry[]",mapEntries);	
				
		if(_kExecuteKey==sTrigger[0])
		{
			int index = mapModifications.length()+1;
			_PtG.append(_PtG[_PtG.length()-1]-vy*dTxtHModifications*2);
	
			Map mapEntry;
			mapEntry.setString("Label", "Änderung " + index);
			mapEntry.setString("Value", "");
			mapEntry.setInt("Visible", true);
			String date;
			date.formatTime("%d.%m.%y");
			mapEntry.setString("Date", date);
			mapModifications.setMap("Modification",mapEntry);
			_Map.setMap("Modification[]",mapModifications);	
		}
		
		Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, _Map);
		if (mapOut.getInt("DialogResult"))
		{
			_Map.setMap("Modification[]",mapOut.getMap("Modification[]"));		
			_Map.setMap("Entry[]",mapOut.getMap("Entry[]"));		
			_Map.writeToXmlFile(sFileName);
		}
		
	// update all other instances
		Entity ents[0];
		ents = gr.collectEntities(true,TslInst(),_kAllSpaces);
		for (int i=0;i<ents.length();i++)
		{
			TslInst tsl = (TslInst)ents[i];
			if (tsl.scriptName() == scriptName() && tsl!=_ThisInst)
			{
				tsl.transformBy(Vector3d(0,0,0));
			}	
		}	
	}



// display	entries
	int nGripIndex;
	for (int i=0;i<mapEntries.length();i++)
	{	
		if (!mapEntries.hasMap(i)) continue;
		
		Map mapEntry;
		mapEntry = mapEntries.getMap(i);
		
		if (i>_PtG.length()-1)
			continue;
		
		int nMyColor = nColor;
		if (nMode==0) 
		{
			dp.color(252);
			dp.draw(mapEntry.getString("Label"),_PtG[i]-vx*dTxtH,vx,vy,-1,1);
			if (mapEntry.getInt("Visible"))dp.color(1);
			dp.draw(mapEntry.getString("Value"),_PtG[i],vx,vy,1,1);	
		}
		else if (nMode==1 && mapEntry.getInt("Visible")) 					
			dp.draw(mapEntry.getString("Value"),_PtG[i],vx,vy,1,1);
		nGripIndex++;	
	}
	
// display modifications
	for (int i=0;i<mapModifications.length();i++)
	{	
		if (!mapModifications.hasMap(i)) continue;
		
		// validate grip
		if (_PtG.length()<i+nGripIndex+1)
			_PtG.append(_PtG[_PtG.length()-1]-vy*dTxtHModifications*2);

		if (i>_PtG.length()-1+nGripIndex)
			continue;
		
		Map mapEntry;
		mapEntry = mapModifications.getMap(i);
		
		int nMyColor = nColor;
		if (nMode==0) 
		{
			dpModification.color(153);
			dpModification.draw(mapEntry.getString("Label"),_PtG[i+nGripIndex]-vx*dTxtHModifications,vx,vy,-1,1);
			if (mapEntry.getInt("Visible"))dp.color(1);
		}
		if (mapEntry.getInt("Visible")==0 && nMode==1)continue;
		dpModification.draw(mapEntry.getString("Date"),_PtG[i+nGripIndex],vx,vy,1,1);		
		dpModification.draw(mapEntry.getString("User"),_PtG[i+nGripIndex]+vx*dTxtHModifications*7,vx,vy,1,1);
		dpModification.draw(mapEntry.getString("Value"),_PtG[i+nGripIndex]+vx*dTxtHModifications*16,vx,vy,1,1);		
	}	
		



#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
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
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#WHAFE*AV4
M!0>`/?U'M2^6W_/9_P`E_P`*!_Q\/_NK_,UXYI>M>.['PCHOC.]\4PZE97,T
M"W&F2Z=%%\DD@C^61,$L"P(X'OD#!XZ5)33E)O=]7W?F4W8]C\MO^>S_`)+_
M`(4>6W_/9_R7_"O/OBMXMUKPQ#I`T-E69I);NX#QA@]O`FYT.0<`[E&1@].1
M6[XJUNYL],T.ZTV?RUO=5LH7)0'=#+(`PY!QD'J.1VK7ZO#N_P#P*7^8KG2>
M6W_/9_R7_"CRV_Y[/^2_X5S_`(LU2]TRZ\-I9S>6MYK$=M.-H.^,Q2L5Y''*
MKR,'BH_B'J6HZ3X)O+O2KO[)>B6WCCG\M9-F^>-"=K`@\,:/J\.[_P#`I?YA
M<Z3RV_Y[/^2_X4>6W_/9_P`E_P`*Y/1/#OC*PUB"YU;QW_:EBF[S+/\`LB&#
MS,J0/G4Y&"0??&.]<G;V_P`1W\$6_BB+Q[#,S6":@;*?2840@H'*&0<CC(S@
M?AV/J\.[_P#`I?YA<]8\MO\`GL_Y+_A1Y;?\]G_)?\*Y32M:U#Q*UV+2Y-@+
MK0+*\M28UE^RS3_:,MR!OQLCX/!V]LFN:TFR\?W/C#4](F^(.Z+3$M9G;^QH
M!YZR[R5X^[C9C.3U[8H^KP[O_P`"E_F%SU#RV_Y[/^2_X4>6W_/9_P`E_P`*
M\N\>)XY\.V5YJUEXZ=A/="*PTN/1H&=VD?"0JYR20.Y&2%-=[+J+>'O"']HZ
MY.TTEC9"2\E1`#(ZI\Q"C`R3G`&!S1]7AW?_`(%+_,+FIY;?\]G_`"7_``H\
MMO\`GL_Y+_A7EMNWQ0UW13XHL-9LK&.=?M-IH;6:R;H<956E(W;B,=/7^'M<
MU#QQK$NI>!+JTM;BRL=6WG4;2>$%T!>&),DC(`>48/&0P]11]7AW?_@4O\PN
M>C>6W_/9_P`E_P`*/+;_`)[/^2_X5QFL^(=6M_BMX>T.U<KIDT3M>CR@0S-'
M.T8W8R.8&/&,X^M<O<ZCX[_LWQ+XGL_%D(M-(U"\5-*GTZ(H\4$A^0RC#<J,
M>OOSFCZO#N__``*7^87/6_+;_GL_Y+_A1Y;?\]G_`"7_``KF+;7KR[\=Z;9*
M^RPNM">^:#:IQ)YL0!W8SP'(]/:IX]4O6^)=SI!F_P!!31X;E8MHXD::12V<
M9Z*!C..*/J\.[_\``I?YA<Z#RV_Y[/\`DO\`A1Y;?\]G_)?\*X7XD:YKFG3:
M7I^AZC!IDMS%=W+W<T(D&((@_EX;@;LG)Z@*2/0];X?U&35_#>EZG-&(I;RT
MBN'C'12Z!B/PS1]7AW?_`(%+_,+EWRV_Y[/^2_X4>6W_`#V?\E_PKAM=U'Q1
MK_BRX\/>%=1@TF+3(XI-0OY8%F8M("4C1&&#A1N)SW`XQS2M_%?BKP_HNK:?
MKMM'?:[;7$-MIERL?E1:B\^1'Z*-I#;L$``>O)/J\.[_`/`I?YA<]&\MO^>S
M_DO^%'EM_P`]G_)?\*\PN=0\?^!?LFL^(]7L]<T=Y4BOX8+41-9AVP)$8*-R
MCC.[KG&!]X>IT?5X=W_X%+_,+D?EM_SV?\E_PH\MO^>S_DO^%<1J/C8^'M<\
M72ZG.7T_3+6R>VMPJAFDD$N54XR2Q5>N<8^M07'B7Q'HO@G^U]1@\S6]8NTA
MTW2W4*MHTIQ'&S``L5`+,3@YR/EZT?5X=W_X%+_,+G?>6W_/9_R7_"CRV_Y[
M/^2_X5YLT?Q)\,-8ZKJ6MPZ_9^<L=_IUKIZH\:,P7=$5`9R,YP0.G>O3:/J\
M.[_\"E_F%R/RV_Y[/^2_X4>6W_/9_P`E_P`*\ZU?5?%OB3QYJOAWPUJ]KHD.
MC0Q/-/);K.]P\J;E`5A@*.A(Y'7G(%-75_&>KZ!I.G27+^'M<?6)-.N+PV2R
MI,D=O+)YB)(`"KE%Y!QP<''%'U>'=_\`@4O\PN>C^6W_`#V?\E_PH\MO^>S_
M`)+_`(5P=S8>,O#/A[Q!JVH^-?[5^SZ5<R6\7]E0P>7,J;EDRN<XVD;2,'/M
M4?BM?%S>%CXCTGQ=_9T5KH_VF6T_LV*;SY%1G+;V^[G@8`P,9H^KP[O_`,"E
M_F%ST#RV_P">S_DO^%'EM_SV?\E_PK'\-:7KNEV\Z:[XB_MN5W!CD^Q);>6,
M<C"$Y^M<GXZ\=W^E>+_#N@:0LJ";5+6+4;DP@HJ2MA8@2#\S*&.1R`O!ZX/J
M\.[_`/`I?YA<]$\MO^>S_DO^%'EM_P`]G_)?\*\P\8^)?%L>K>(;G0=0L[.Q
M\,0PR7%K<1*_VXL@E8%C@H-IP`#DD'!YXMZAJOBWQ5XF_LSPUJL&AVUG80W=
MQ-);+<-(\P)1,,,``*>1@]>O2CZO#N__``*7^87/1/+;_GL_Y+_A1Y;?\]G_
M`"7_``KS)?%?BCQ!IWAS1;"6+2=>OUN&O[MH1(+9;>0Q2;8VX)9QWZ?CD=CX
M0'B./29K?Q0T4U[;W+QQW4851=1<%9-J\*>2,<?=]\T?5X=W_P"!2_S"YN>6
MW_/9_P`E_P`*/+;_`)[/^2_X5)11]7AW?_@4O\PN1^6W_/9_R7_"CRV_Y[/^
M2_X5)11]7AW?_@4O\PN1^6W_`#V?\E_PH\MO^>S_`)+_`(4YW6-2SD!1W-8E
MSXCB0R+;1-,R#)(&5'.#D_U&1TJ?81<N6"DWY.7XZV7S:.?$XVAAH\U:2BOZ
MV6[^1L^6W_/9_P`E_P`*/+;_`)[/^2_X5S?_``D\GEA_(ZYX\X<'Z;<]_P#Z
M_!JW:^)(9-BW$30LXR"?NGG'!_J<#@^E5+!U(J\Z<TO\3?X1DW^!Q4L]R^K+
MDC55_--?BTD;/EM_SV?\E_PH\MO^>S_DO^%.1UD0,C`J>XIU)4*<E=-_^!2_
MS/5N1^6W_/9_R7_"FN'0!O-8_,!@@>H]JFJ.;[@_WE_F*SKT8PI2E%NZ3^U+
MMZC3U`?\?#_[J_S->#V_A30[3X):;XG%Q<66K6L"7=O,;B21'G5CL3RF8I\Q
MP.`,9SZU[P/^/A_]U?YFN8MOAIX+M+F*X@\-V"RQ,'1BF<$<@X-:X?X'ZR_]
M*8GN<CJEIXJU[XC>(+KP['H4UG:V<>D2G53*48,/,D1/+[Y<!L^PK*M=;G/P
MKTQ-3VBX\,>(+6SO6S@*L,Z@,>!@;2HR>X->R66G6>G"<6=ND/VB9KB7:/OR
M-]YC[FJ__"/Z04U!#IML8]1;?>(8P5G;&,L.A/%;B.0^(5^]U?\`A*PT::SF
MU274/MEHLC[D(6WFVNP7GR\D9([`XK-\7Q>+9_AYK$7B\:(4>YL5@&DF8'!N
MHP^\OR/X<8]_:NTT;P3X9\/WAN])T2SM+DJ5\V./Y@#U`)Z?A6M?Z?::I:-:
M7L"3V[,K&-^A*L&4_@0#^%`&5HG@W1/#MX]WIL%S',\9B8RWL\PVD@]'<CJ!
MSC->1ZIX0TK2OACX4\51VMQ/%;Q64^J6LEW*\5Q"Z*'^0L0""00!@`9R".GO
M54QI=BNCC21;1_V>+?[-]GQ\OE;=NWZ8XH`Q]+:%_'.J/;-&T#:/IYC,9!4K
MYMWC&.,8Z53T+_DJ/B__`*]-._E/71V.DV&F!?L=LD.V".V7;GB*/=L3GLN]
ML?6I(M/M(+^YOHH$6ZN519I1U<)G:#]-Q_.@#D=$)\4^.[_7F);3='+Z?IPS
M\KS<>?,/_18/H&K2^(6G7.J_#[7;&SB:6YEM'\N-!EG(YP!W)QBJK?"WP.S%
MF\-61).22IY_6NIM+6"PLH+.UB6*W@C6**->B(HP`/H`*`.&;5=&\<?#NRU)
M_$MUH<$026YETR]%L\+A"&B8G.%R3\O?"FN`L?M_B+X6:5)>75Q=7S>'M8F$
MT\C/(S1W=NR?,>2?D7'T%>LWGP]\(7^HR7]UX=T^6ZD<R22-$/G8G))'0D]\
MUN)86D<]O,EO&DEO"T$)5<>7&Q4E0!T'R)_WR*`/'_`NI3>)-;M_$\_6^\2-
M#&<8_=Q:=<!>/3YC^.:DM_!/AS6_#OC#4-7GN+-UUC4"UXMS)LB"S,0QCW;&
MQCICGZUZE8>'='TJTM+6QT^"W@LY6FMTC7`C=E92P]R'8?C63=?#?P;>WTU[
M<^'K*6YGD:661U)+NQR2>>Y-`''VFF6WC#Q/X4.N1RR-+X4%RXBGD@/F%X<G
M,;*?XCQT_*M?P]H.G^'OBO?VFFQRQPOH<$K"6XDF.XSRCJ[$C@#C.*[==,LD
MOX[Y+6-;F*`VT<BC!6(D$H/;*C\J<-/M%U-M1$"?;&A$#3?Q&,$L%^F6)_&@
M#RSQG8KXQ\>:EX?U'6/L=MI>EK>V%MD*DDYW9F?(PRJ``03T8X_B-=3\,?$E
M]XK\(_VM?RV1DDN)$6&TZ6ZKA0C>^06'^RRULZWX1\/>(YHIM8T>TO)8EVI)
M+'E@N<XSUQGM[U:TO0]*T1)4TO3[:S24J76",(&*J%'`]@!0!S>C:O;V/Q'\
M4:/=RP0374EM>VN]@KSJ84B8#/7#1=/]HUA>*_%5MJMU]IM8UDTSPMK-E<7=
MZC>8C*RNLF`!SY8=2<9^G%=SK?A30?$AB.LZ3:WK1#"-+'EE'H#UQ[5-I_A_
M1]*TI]+L=-M8+!PP>W2,;'W##;A_%D<'/:@#E?B/XDTW_A![BPL[NUN[W6XQ
M96$$;B0S&4[-RA3T`+'=TR`.N`>\KG])\#>%]"OQ?Z9H5E:W0!"S)'\RYX.#
MVXR..U:\&GVEK=W=W!`B3W;*UQ(.LA50JD_0`#\*`/(O%7@NX\5?$'Q/=Z==
MRP:MI=G8SZ>%?:IG^=@3VSA"HSTWDUJ7WC0W_@_P[XHN[40R:5K*1ZQ`R'_1
M'V20294\C!E5AGID5Z3%I]I!?W-]%`BW5RJ+-*.KA,[0?IN/YU`FB:9&^H,M
MC"/[1_X_!MRL_P`NWYAT.1P?7O0!YW\5S9GPW+XFL?&FJ6,XMA'8V^GZF(X+
MIPYY"KR[?-@D'H!Z5ZI7-6'P]\(:9?QWUGX>L(;F)@\<@BR48=",]#[U:\.^
M'E\/MK#+.LIU+4I;\A8@@0N%&WJ<_=Y/<DG%`'(7T7A7QQXFUO2M7M3IFM:.
MX6.\ANO)GDA9`PD5A@D`9R"&"C!S\U8'AQ?^$JT32=+U:]N=4T^W\575I;7;
M3NDEQ!':3LC>8A#'GOGMCI7IFL^#/#7B&X6YU;1+*[G48\V2(;R/0L.2/K3[
MWPEX?U'1;?1[K2;633;9@\-MLPB,`0"`/]X_F:`.>U_PEH_ASP'XKETR"XC>
M72+E7,MY-,"!$QX$CL!^%6]=_P"2-ZG_`-B_+_Z3FKFG^`/"FE?:OL.AVD'V
MJW>UGV*?WD38W(>>AP*VY=/M)],DTV6!&LY(3`T)^Z8R-I7Z8XH`LUY_\4_^
M9*_[&NQ_]GKT"J>H:58ZK]E^W6T<_P!DN$NH-X_U<JYVN/<9-`'E&H:'H'BK
M4?'5SXDU5[2XLKA8(F$Y06T"1HR.4!`<%F/W@?08)J>VLVU]['4=-\9R:!KS
MZ!:R:PGV9762$IN#_/A5()8;@3MR.G?O-5\#^%]<U#[?J>AV5U=X`,LD8W,!
MP,^O''-/UCP9X;U^2"35=%L[IX$$<3/&,J@Z+D=AZ=.3ZT`>4>$-%TC4M5\'
M1ZG:/+87.GZC)9P7;>8)3]K,BA\X$G[MMW(Y(!Q7H?P^BL+6+Q#9Z3*7TRWU
MB2.V`;*QCRHBZ)Z*)#(`!QQ^-;>I^&-"UG3H-/U'2;2XM+<`0PM$-L0`P`N/
MNC''':K.EZ3I^B:?'8:9:0VEK'DK%$N%!)R3]:`+M%%%`!4-S<QVD#32MM1>
M]2D@`D]!6);2RZK>-)D"V1OW>.HQWSV/Z@=AG-3*]GY?UIYOI?3[CEQ.(=/E
MA#6<MOU;\EU^[S(8;2ZU>7S[LR1P9^6(\9`.03Z=NG)]1Q3-0U'2/#^HZ182
M1L);^Y^SP%5W9<(6^8]A@`9]6'8$CHU544*H`4=`*\Y^,7AO^TO"3ZU9DQZK
MHI^W6LRL%*[""_4'/RKNQQR@]P>''4Y3II/2-_DNWJ[VNWJ]>F@83!4J+YY>
M]-[R>[_R79+3YZGHH1"`0J_E4%QI]K=*1+"O/<#!KD_#'CO3]5^'5KXCO+M;
M2-8@MS).RCRW!VMG''+#@<$AEXR<5VB-O16]1ZYIT*]&K+V:C:26OK>S7JG^
M:MY=52FI1M-77F<_):W6CSB6T+R6['YXSEMHR,D=_7U_'J-RVN8[N!98FW*W
M0U(RJZE6`(/4&L60MI%]YN\?99"3(#W/KGN>.G&>P)YKL]Z^NK_/UM]I=&MU
MH[NS/+Y%@'S1_A/=?RONO[O==-UIH;E1S?<'^\O\Q3P00".E,F^X/]Y?YBLL
M2[T)M=G^1ZL=T`_X^'_W5_F:Q;;6[F;5OLK)%Y;W)C4@'*H!,N#SR=T!.>.'
MQC(W':'_`!\/_NK_`#-8T/@[0;:=)[:Q-O.I)::WGDC>9L$;Y65@97Y;YG+'
MYFY^8Y>'^!^LO_2F#W,K4/%%[;:QK%E!>:>YM1&$A2U>::#=Y/S2(DFZ3=YK
M;555)V8!-0W?C&]TP:6MP8)5N[*]FDGELI;+;)$\:Q#RI6+*&,@3!.6+*01D
M`]=-IUK/'/&\;8GD660J[*2Z[<$$'(QL7IZ54O/#>DZ@B)>VIN1'#)`IFE=R
M$=T=N2<YW1QD-U4J,$5N(H)J6KS^(+NPCN;&':C^7;W%E,KHH'RS+)N"7"[B
MFY$"[?,`+A@`V#J?B[7-*BT!;BZT\RZC;27#-'I<\@=]T"Q0@+*=FXS;=[$C
M.W@9P>U?2K.2^BO9%D>:%S)%OF=E1BI4E5)V@[68<#H33'T33I/)W6^?(M)+
M*/YV^6%]FY>O?RTYZ\=>30!EZAXEN+7Q!-I=G8QWA%E))"1.(]]V@#K:ECP'
M=&#@'D*I;!'(SSXBU46-I*NI:,T4DKI+J+VLD<,;C:%@DB,FZ&1B77<S':4"
ME=SJM;TGAC1)-0;46TRV&HL23?*FVXZ8XE'SCCY<`_=XZ<5(VA6#P/"PN2DA
M)D!NY?GR`IW'=EN%`P:`,_1]7O;[7[ZVFF7[/"952)=*GCQM?:#]I9C%)Q_"
MH!Y_V36?KWB'7-)N7MHDMI99Y%\H6UC/=FQBWG]Y.L9WOO57V[54!QMRP!<=
M1;Z?;VDTDL/FJ9"S,IF=DRQW$A2=HYYX'>H?[%L_-GD#7:M/)YLA6\F7+8QQ
MAN.`!@<<#TH`L6$WVC3K:?[3!=>9$K^?;C$<N0#N09;Y3U')X/4]:R_$5_J5
MK-H]II<MI#/?WIMVENH&F5%$$TN0JNA)S$!U[FKDNA:3/I$.DW&FVD^GP(B1
MVT\2R1J%&%&U@1P.E27^EVFIFV-TDA:UE\Z%HY7C9'V,F05(/W78?C0!BZSX
MAO++P]!?0Q117)G:&5#$]PJL@?>%V[21N0@.0``=S``$4W5]7U&RU'5E75=-
M@L[+3Q>R&73I96MESPSE91Y@813X"@$;1G/&[2N/#.BW4B2RZ?$9TC,0N!E9
M2AR2ID!W$$LQ()Y))/-7FL;=_-W1_P"LE29_F/+KMVG\-B_E0!S^H^(=2TNS
M@$]M`US'9&>\90Q`D\F1PJ(,D@M$^?FR!@#=G*Y^H^*=4M-%TF6*X@:XN]0:
MUEF_L:Z9E40RR?\`'IN$JM\BC!)^4[^AXZ:^\/Z1J5['?7>G6TMY'&T27)C`
ME5&5E*AQ\V,.W&>_K22Z!ITRP"2.8M!.;F.07,@<2;#'NWAMQ^1BO)QCZ"@#
M&O?$.IV_B?3].MQ'/'/%`S0G3YD9][.';SBVR+8B%_+<%FVE0<D8HZ#X]DUC
MPLFM&!?*@%G#="&"21FGE$+2".-<MM42@#[Q)SP`N7[!].M9)TG:-C*FS:^]
MLC9NQSG_`&VSZ@D'-5K7P]I5E%#%;6HC2"""V3YV)$<)W1*23D[221GGD^M`
M'':3XXU36/$*6J&.WM-Y(7^Q;J9W7[9<P@.RL!;G9`N3(O!9CC"D!MU\1KNS
M\)MJ$EM;?;V\-P:Q`F&V/(V1(,9X5"T7&<G><'@D=A;>&M*LKZ2\MH989Y"2
MY2YD`?,LDO*[L'YYI#@C^+'3`JO/X,\/W-A#93:<K6\-F+%%\UP1;A2OEDYR
M1@YY/WE5OO*I`!#J?B&\L;XQ16R2Q17:)+P<B$^0K-GMM\\R%B,;8R,#.Y9I
M=;N8[C1HPD6+W5+BSDR#PD<=PP(YZYA7/7J>.F)+GPEH-],TU[IL5W*265[D
MF4QL2260L3L/(&5P<*@Z(H$LGAS3961G2XW1W+749%W*-DK!PS+AN,B5Q@<<
M].!@`H67B-[G688VFM%M+NXN;2VMV*I<;[=F61^7^=-R,,(I(!0G@MM9HOB"
M2_N94$`2-]2:**4R,ZW%N83)'-'G@(V-H(RIVL1UXUET+3DD#I;E2&=U`D;"
M.X(9U&<*YW/EQACO;GYCF"W\*Z%9(4L=,@L5+AR+(&W&X!@#^[QSAF&>X^@H
M`O:;<O>:59W4@4/-`DC!>@)4$X_.K51P01VMM%;PKMBB0(BYSA0,`<U)0`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`9NMW)@T\HA^>4B-?QX/<58T^`
M6]G&@50<9.S..>>,]N:S=5"W.L6-LQ?8"68#H2!\N?QX_&MRLU9M?-_BXK\I
M?>_._!0O4Q=6H]HVBON4G^:^X*X+XO>)CX9\`7T\%Q)!>S[;>U>,D,'?/(8#
MY2$#G/'W>H.*[PD`$GH*^?\`Q;='Q[\:8="O&6/P_H"-<7H>153Y5#2,Q;'&
M2D9ZX`+#@FN?%U$DHO;=^B_5NR2ZZV/1BCE=3-]8^`?#WP\L89Y=4U4KJ=WY
M9+*B.2R1E`NX8"H[<#&W/S`\>V?"#Q2/$W@.R::[,]_:C[/<[V)<,N<%B0,D
MKM.><Y/)(:O&++7-3@LM>^*,D(N;R6\-CIOV@92V5LEGVGT4JB[6/);((K?\
M&:XOA7XK)%:Q?9O#7BF)+JRC)5(T=URH`&[!#[XBH(Y(/0`5P1J.$F[:Q;;\
MW;WE]S5O\)5CZ'JEJELMS9L#'OVD-MSC=[9[9Z9[=>U7`00".E!`(P1D'M7L
M2NXWCONO7=&%6G&K!TY[/1F?HTYEL%1F!>+Y#CT[?0X[=JNS?<'^\O\`,5D:
M6HM]8O;<%MA"NH/0'^+]?Y5KS?<'^\O\Q6.(:="IR[6;7HU=?=>QSY=.4J$5
M/>+<7_VZVOQM<!_Q\/\`[J_S-<Q=7^J6VGVS0OJ-]+-J,MN5MA;+($3S<8\S
M:G_+-2<\^E=*6*W#81F^1>F/4^IK/OM&L]0M8[:6"\CCCG:X4VUW)`X=MV3N
MC=6YWMQG'/3I44:T8Q::>\NC?VGV1VM%NSN))KJ_C<C;!.(TP.WEHW\V-4-?
MOKNQTN*6)EAF.\OMPX!6&23`)'(R@&<`XSTJ0Z-:&]O;P)J"RWL9CF"7TJIC
M:JY5!)M1L*/F4!O?DU)?:9:ZE91VEU;W#PQD%<7#*W`(Y8,&.02"">03G.:U
M^L0[/_P&7^0K&3!J>J7-UJ$*I=KL\\PD+"?.$<NW$'S<''RDRX&XJ1E0:R];
M\2ZUI>FZ;>0PSS_;C9QC:D(C)F=$9(\L&\[EF!?$0'!.1@]$WA_3G-X6MKS_
M`$L[GQ>2#8=V[,?S_NLM@G9MR0">@J.3POI$K,7L;AE,:QA#=/L3:`%=5WX6
M10JXD4!QCAJ/K$.S_P#`9?Y!9F7>:WJOF6#P-<K91#&I>79^=<QAO,52%3<"
MR21!&V*ZGS&8;0N:Q;7QQK-Q9Z5.S0*VIRS1,JQ\0A-1M[0%/<I,S'=N&X#@
M#*GLIO#VFSVJ6[V=P`@0)*ERZS*5W882APX8[WRV=S!V!)R:C'A;10;C;I14
M3#&U9"%B^8.3$`V(2757)CVDNJL3N`(/K$.S_P#`9?Y!8HOXC,]UIVE6VHP-
M=OJ<EE>>6R--"BQ7$B,5Y"LWD+U7!!;`'&.@L+WS]&MKZX,<?F6ZS2'.%7*@
MGKT%59]%L;G38;"2UN/*@(:)TN629&P06$H<.&(+`MNRP9LD[CG0CQ%&L<=N
MR1H`JJNT``=`!FCZQ#L__`9?Y!8YO4==GN=?T*UTB:6YL+^VN)FGT]H'P$>!
M1(6D."@$C9VY8\8!P:2]\2L-6UK3;74],BO+.TEF6.YE`6'8D3*\N#N6,F4[
MCZ*,8.2=][6&348;]K5S=0120QON'RHY0L,9QR8T_+W-49O#NDW-K%:S::9(
M(KF6[6-I"5,DOF>82-WS!O.D!4Y7#$8QBCZQ#L__``&7^06':!J=UJ]A!?O;
M20PW'FL8K@>7-`0X5(RF#S@,6RV0PP,@_+PX\<:W_9ZS[HV9O#]MK3,L:[8'
MD$A;?DY-NFQ<A=TW/R[NWH4-G#;W3W$4-PK.68KYY\O+;<D)NVC[@/`ZECU=
MLY8\(:&(S&-,E",1E?M#X,8SB'&__4<G]S_J^3\M'UB'9_\`@,O\@L/$VI_:
MM3M3)=,;>*.9#''"'FW!R5AR=JC*A1YG/#9."&K$TWQ/JFIVK$2*DMQ:6_V>
MZCA4VK22I!^\0,PEPK3YVN%R-HR"#6]_PCFF^3<1+;WRB=PY9;Z56CQG`C82
M9B4;F&U"HP2,8)%21:#ID%QYT.GO$0D:+&DI6-`A4J%C#;5QL3H!D*`<@4?6
M(=G_`.`R_P`@L8#^(]0`NH1+=1W$"*\PGLS&J2>7.S)&60!X]T*C<"W&<-R#
M6LFMI8S/<ZIJ$,%DQN2TERR1QP^7.L:X8XZ[AG<3SC&.E/;PQI3QRQM:7A26
M02$?;9?EQN`5?WGR)AF&Q<+@D8Q5RTTRUL;RXNX+>X\VX)+;[AG5<G)V*S%4
MR>2%`R0,YP*/K$.S_P#`9?Y!8Y-O'T1\*W&K+K&D*KW9BBGW@Q1_N!-Y1^?Y
MI,93.1\QW;<?)6_H6OKJ^LZQ:I>6<RV3B/R8&!>`AY$(D.3\Q,>[HN`0,'&3
MIO:PR1743VKE+K/G#</FRH0]^/E`'%2*BK</<"W?S7149LCD*20.O^T?SH^L
M0[/_`,!E_D%BQ14?F-_SQ?\`-?\`&CS&_P">+_FO^-'UB'9_^`R_R"Q)14?F
M-_SQ?\U_QH\QO^>+_FO^-'UB'9_^`R_R"Q)14?F-_P`\7_-?\:/,;_GB_P":
M_P"-'UB'9_\`@,O\@L245'YC?\\7_-?\:/,;_GB_YK_C1]8AV?\`X#+_`""Q
M)14?F-_SQ?\`-?\`&CS&_P">+_FO^-'UB'9_^`R_R"Q)14?F-_SQ?\U_QH\Q
MO^>+_FO^-'UB'9_^`R_R"Q)14?F-_P`\7_-?\:/,;_GB_P":_P"-'UB'9_\`
M@,O\@L245'YC?\\7_-?\:/,;_GB_YK_C1]8AV?\`X#+_`""Q)14?F-_SQ?\`
M-?\`&CS&_P">+_FO^-'UB'9_^`R_R"Q)14?F-_SQ?\U_QH\QO^>+_FO^-'UB
M'9_^`R_R"QC2L6\5Q1G[HCW?U_H*W:P;A@GB:V<JRO(NT`^G^<UO4J#3Z:[_
M`"YI?K<X,%?FK)_SO_TF/Z'/^-?$$?ACPCJ>K.<&V@+)P<&0_*BG`/5BH].N
M:^<FTZ_T7X?6`B5[CQ#XXG,;-<,=WD[U(&2=I+LR-O8CA^G\5='^T!XN>35K
M'PRJ;K2+9=W6URIE))"ITXP,G/(RW0;>>9N/BEHMSXEL-=D\(.+K3XEAM8X]
M1$<42*#M4*L0X&X_RZ`"O/J.M-^UA!R3UTMLOA6K6[U>^QZ2MLSWO_A7NE'X
M9GP?AQ:>1M#[CNW[M_F=>N\E\=,G'3BOG^"WO-4\#7UC+*]MXE\%3M+!Y<@\
MPP>9^\`(;/[IP6W#(`P!US78?\-+3#@>%U_\#_\`[76+K>L16/B'0?B/!IDP
MT?6X7@U.U0;XW.6CDC;(`;*KG#`!BA.>"1FHU*;BE!I[ZVUDM7LWK)7OZ(-&
M>\^`O$\7B[P?8:LBE'D0K*A(^1U)5AQ[C(Z<$<#.*Z:OE_1/B%>_"'5-:\--
MIXU&T2Z\RT8W(3;&PRK`@,"'0HV.,9/<\>C?#WXT#QMXE.D3Z0+$>0TJR?:?
M,W$$#;C8,<$G.>WO792K.A32E%\BVEI:W3K?1;Z":NSO86*>*I8N,&/=G]?Z
MULS?<'^\O\Q6/",^))Y-I9PF./3D?T%:LCL54&-A\R\G'J/>IJ5(*C-).SBK
M:/;D5M=MO,X,O3M._P#/+_TICQ_Q\/\`[J_S-><_%O4]6:/0O#6@75U;:GJU
MT3YUK(RR)#&N7QM(/<'KV->C#_CX?_=7^9KQ#Q5XOU2#XTR7FE>%K[7HM"M/
MLFRT5ODEE&XL65&QP2N/8\UUX?X'ZR_]*9VO<[SX3>([GQ-\/-/O+Z0R7D):
MVG=CEF9#@%O<KM)]S7&>%M#O_&GB;QDUYXO\4V<=AK,\$$5CJ31HJ;VP,$'&
M,8&,5+\&]:N_^$H\3Z+=Z-<:+'<2?VK;Z?<(5:'>0KXRJ_+G;C@`8^M9?A72
M?%E_KWQ!G\,^)ETMXM9N?]&:QBF$\FYRN7?[GIT/K6XCJ?!LNN:!\4M4\'WV
MNW6KZ8-/_M"UDO)!)-'EU3:S=>YXZ<`@#-9_AKPU>>,=1\57EYXP\56?V7Q!
M=V<,-CJ9CC6-2"H"D'&-Q''&`.*?\%["WU.34?&-YK-QJ'B&Z!MKZ.:,1FU(
M8'9M'8[5P1@8&,#!`RO#'@>_\2ZKXPO+7Q?K6CHGB2]B-O83LB,0P.\@$<_-
MC\!0!U_PXN]9M]?\4^&-4UB35HM&EMQ;W<PS(1*C.59NI(P!SDCD=,`<U\._
M!]YXN\":;KE_XX\8Q75SYN](-6*H-LKH,`J3T4=ZT?AO87G@GQUJ_@BYD2]B
MFM1JT-^R[99066-@_)S\V0,GL3WKFOAI\/-2USX?:7J5OXX\0:9%-YNVTM+A
MEBCQ*Z\`,.N,GW)H`]"\76MSX6^$.K06>KZI/<6ML[1WUS<EKDDOG)D&#QG`
M]@*)?!3^)+:PU*3Q9XIL'DLX0T5AJ/E1D[!EL;3R>YS47CK3I-)^"VKV$U]<
M7TD%B4:YN6W22\CEB>IKK]!_Y%[3/^O2+_T`4`>3_#OP?>>+O`FFZY?^./&,
M5U<^;O2#5BJ#;*Z#`*D]%'>M:]@UCQM\3M=T,^)=0TC2=$BMRL.F2^3-.TL>
M[<7YX!XZ$=.!DFM+X)?\DAT+_MX_]*)*H:KX1T?QQXGOM=\,^)[W2M<L)#87
MLEJI'[Q.,,IVD\<9!VG'?!H`T/!B>*="\6:CX:UFXOM6TE+9;G3]5N$Y^]AH
MG<`[FRQQDYPN<8(QSWAKPU>>,=1\57EYXP\56?V7Q!=V<,-CJ9CC6-2"H"D'
M&-Q''&`.*V_#NO>*M*\>#PAXGFM=22>V>ZL]3AB$+NJG!#H/E!Z].GOFN<\'
M_P#"=_VCXQ_X1?\`X1S[#_PDM[O_`+3\_P`SS,KG'E\;<;??.:`+^BW7B+PS
MXH\1^$-1UFYU2U71WU2PO+A\SHN=F"V<_>S_`-\Y&,XKH?A!?WFI_"W1KR_N
MY[NZD\_?-/(9';$\@&6/)P`!^%9FC^"=6TE?$OB;Q-JD-_KE]8/`?LR;8HH@
MOW5X&?NKV'3N235OX)?\DAT+_MX_]*)*`-OX@:^?#/@35]41B)HX"D)!P?,<
M[$(^A8'\*XCX/:OKT&KZYX5\1WMU=7EI'!=(UW(SRKYB`NN6).`2N/J?6CXX
M:O<K%H'A^QTV?4IKN[^URVL"%GDBAP2H`!ZYZX.-IKGK#QCJ\_QCT36K[PA?
M^'4U"/\`LJX-TC;;C<<I@M&OS!@OJ<`#@"@"WXN\9ZQX:^.<92]N&T6*W@^V
M6KS'R4C=@A?:3C<"RG/],UUGCW4K^S^(WP_M;6]N8+>ZN;A;B**5E28`1X#@
M'#8R>OK6%J&AVOB3XY>)-&O1^XN_#0C8CJI\R(AA[@@$?2N<MM8N[[Q5\.-)
MU.,IJNAZA=:==`G._8L.UP>X*XY[X)[T`?0U8?C2>:U\"^(;BWEDAGBTRY>.
M2-BK(PB8@@CD$'G-;E<_X[_Y)YXE_P"P5=?^BFH`XKX(ZWJEYI6I:5K=Y<W=
M];&WO$FN9S*YAN(5=!DDG`P3U_B[5A^$O$>L:K\>=25]4O'T@RW<$-M]I9H?
MW05<JF=O?.<=S2>&=23PEKNG7KKF+4O!5O<@XZRV\()'7^XN?RJ+X<:<NG^)
M?`K=9;O1[N[F<]7:1]V3^&T?A0![??WUOIFG7-_>2>7:VL3S3/M)VHH)8X&2
M<`'I7#_\+M^'G_0P_P#DE<?_`!NNPUV7R?#VIR_V?_:6RTE;[#MW?:<(?W>,
M'.[[N,'KT->'_P#"2?\`5O?_`)(?_<U`'N&B:WIWB/1X-5TFX^T6,^[RY=C)
MNVL5/#`$<J1TK@/BMXTUO2TFT#PU92M?G3I+^ZO>BVML`X+`YX?Y&P>W&,D\
M=?X)N?MGA"QG_P"$>_X1[=YG_$L\O9Y&)&'3:N-V-WW1][\:3QTJCX?^)F"@
M,=)N03CD@1/C^9_.@"7P7/-=>!?#UQ<2R33RZ9;/))(Q9G8Q*223R23SFKFL
M:WIV@6:7>IW'D0/*D*ML9LNQPHPH)Y-9_@3_`))YX:_[!5K_`.BEK8O+"SU&
M%8;VT@N8E<.$GC#J&'(.".H[&@"Q7B5FJ>)-=\3:IK_Q"U70[*+6);"QAM=7
M6TC(B`!P&X/!3IWR3UKVVO+H/@1X3:[O[O5&O-0GNY))`6E,:Q%CG*A<9()/
M7(]J`*_BFXO_``?X=TCPYX>\1:E?:CXDU`1V^I:E<_:7AC8(&*.`,#E2,`_>
M8CG%4]637_A?X@\.W*^*=3UC2]3NTL[V#4W\TJQQET.?EZD@=L#):N,L5?2/
MB)X:\//</<Z=HWB*YMK1Y3N95<1%5)X'!SV')->B_'!D.D^&(@/WS:]`4..P
M5P?U(H`]3HHHH`****`"BBB@#"UZ.2.ZL[N-3^[8ABO7'4Y/88#5M';+'U^5
MA^E5]1M?M=D\8;:P^9&QT8<BJNBW8DTU8F&)8!L>/^(8XY'K_GUK*=N5\_PK
M1^CU7X\WX(\ZG:CCI1_Y^)->L;)KUM9_TSS3XS/HWA[2DO8-%TB[UV_N$BC:
MZLXYI9,#DX(RP`"KGG&0.XKR;S_&?_1.K/\`\)D?_$5W$2O\4?CI)ODN7T7P
M^P*#@QET<`^J_.X)[%D3M@`>^^1%_P`\D_[Y%>/2PG,K4H1[N]]+[)6[*U_4
M]9R[GR5Y_C/_`*)U9_\`A,C_`.(INHS>/-2T"71'\%O;V,DHF,=KH1BVR#'S
MKA>&P-I(YQD=*^M_(B_YY)_WR*/(B_YY)_WR*UC@ZT6I*$+KU%S+S/+_`(=:
M'9>)/"-E)XL\,P'5[8?9'DU"P'FR*GW"=ZY/R\9Y&0><\#M+7P;X9TJY2]L=
M"T^UN8LE)H+6-'7(QP0`1D$C\:W!#$#D1H".X45FZ]=F"T6%$\QYFV!.[>V.
MOY?IP:THY=S1<:L8N4GI:]M?+R_(Y\5BHX>E*M+:*_K[R#00TUS>7;8(8B-3
MCL/0]QC%;,WW!_O+_,5!IUJ+2S2/=N8Y9FQU)Y-3S?<'^\O\Q77B+>PFX[6=
MO2UE^%C'+Z,J-"$)_%N_5N[_`!8#_CX?_=7^9KEO`OAG4=`76KS6)K>34=5U
M![N06SLT<:G`5`6`)P,]JZD?\?#_`.ZO\S4E5A_@?K+_`-*9UO<Y'5O"U]-\
M1=$\4Z;<11BWMY+/4(I78>;`>5"@`Y(8D\D#@>E1^!_"5_X:U7Q3=7DMM(FK
M:I)>0"%F)5&9B`V0,'GMGZUV5%;B.%TCP7J7A_XFZIKNG7%LVC:PFZ\MW9ED
MCF&2&0!<-R3U(^^W7'.3IWAOXC^'-1UW^PY/"KV.I:K<:@OVYK@R+YA&`=@`
M'"CCGG/->H44`<-X.\&:KIOB35/%/B2_MKK6]000[+-66""(8^5=W)^ZO7T[
MDDU@>%O#?Q3\(^'+30["3P=+:VN_8\[71<[G9SD@`=6/:O6**`.)U'1/%GB/
MX>:QH^N/HB:M=AHX&L3*(`F%QN+@MG.[H.F*ZS3;9[/2K.UD*EX8$C8KT)"@
M''Y5:HH`Y?X=^&[SPCX$TW0[^2"6ZM?-WO`Q*'=*[C!(!Z,.U8>H^"O$FD>*
MK_Q!X)U/3X6U-E>]L-1C8PNX!^<,F6!.2<<<D\]J]$HH`X/PUX-UX>+7\5^+
M=5M;K4U@:UMK:QC*P01$[N"0&8Y)Z\^Y[:G@OPW>>'/^$A^V20/_`&EK5SJ$
M/DL3MCDV[0V0,-P<@9'O7444`5=2MGO-*O+6,J'F@>-2QX!*D#/YUYCX6\-_
M%/PCX<M-#L)/!TMK:[]CSM=%SN=G.2`!U8]J]8HH`XK3_#.NW'Q`M_$VN3:>
M%M=*6TBALW<CSFPTKX8<+NW`<DD!<\U:^(/A:Z\6>&EM=.N5MM3M;J*\LIG<
MJJ2H>"2`3T+=.^*ZNB@#BM/\)ZG!\5;KQ9<2V?V6XTE;,Q1NQ<2[D8G!7&WY
M3SG/3BL;6?A?<7/Q;TSQEIT]M';HZR7L,K,&+J-NY`%(Y`&<D<CWKTZB@`K+
M\2Z;-K'A75]+MVC6>\LIK>-I"0H9T*@G`)QD^E:E%`'E'B_X8ZYKG@_PIIVF
MZA:6VHZ/9FSGE>1U1T>%8I`I"DD';CD#@FNE3P;-:>,_#VI6<D0TW2=,>PV.
MQ\T\`*0`,'@<\CZ5V5%`!1110`5E^)=-FUCPKJ^EV[1K/>64UO&TA(4,Z%03
M@$XR?2M2B@#+\-:;-HWA72-+N&C:>SLH;>1HR2I9$"D@D`XR/05)K']L?8T_
ML3[#]J\U-_VW?L\O/S8V\[L=.U:%%`!7F$'@SQSX6O-2B\'ZQI#Z7?3R7`AU
M2-]]O(_4H4'.,#&>/;O7I]%`'ELGP@W>#FM1K$G_``DIOO[5&JE>1=>W<)^N
M<'MBGQ>!/%WB/Q#I-_XWU?3)+32)%FM[33(VQ-*,?-(7`[@9`R.H`7->GT4`
M%%%%`!1110`4444`%8=_:BQG:]B0,KG][R0`,>@[#&>.>O;BMRD(!&#TJ)P4
MDTU>^C3V:>Z9AB*"K12O9K5/L^_]="I9-:S(LT&.1D$$G_)]1VJY7/W&EW-C
M*US8R.^2,QLV!@=/H`./IGD4\:^UM((;^`Q29QWZ>IXZ=N,]#[9SP]"%*+AA
MX^ZM;)6:]8K?U5TSC69^R]W&KDEW^R_26R]'JC=HK(_X2/3^GF\^NUL?RS^E
M1-KQN)##80^=)T[XQZCCIGCG';MTVBIR=E"7S37XNR_$TGFN"BOXL7Y)J3^Y
M79J75W#:1%Y750.>3C_]9XZ=ZSM/C>^NFOIE79TC&.WJ.,X//7J.O&,1V^FW
M%Y*;B]=E'("9!XSSSTP1P<=L<GFMP`*`!TK-)26][[]K=EWOU?5:+<FFJN)J
M*I4BXPCJD]V^[[6Z+OOL+4<WW!_O+_,5)4<WW!_O+_,5.*_@3]'^1Z4=T`_X
M^'_W5_F:DJ,?\?#_`.ZO\S7CY^(6NZ<5CO;^&4Z;:75KJ+A4427J_:/*(RHQ
MN%L<`8_UBC!-&'^!^LO_`$I@]SV2J4&L:9=7#6]OJ-I-,LKPF..=682)C>F`
M<[ER,CJ,C->61^)?'%GX^LM&D?4]0M[2:TM+^2WTI'MI7DC1I9&G4`Q[?,!"
MA?NJ,GFLC0]0O3\3)K]Y8!!8ZKKP%O#:QQ>8J)"?F90"6)9<L<M\G).:W$>[
MT5X-I?C_`,<2>%]<U*[;4U7^ROMMK=W.D);PPR;TPL3?,)5*N2"W.%SBKOB+
MQ7X]T3Q#'H]I<:CJLVG6T4UTVGZ,DRW3R.[;7(_U*[0%!4$G:30![!J6K:;H
MUNMQJFH6EC`SA%DNIEB4M@G`+$#.`3CV-10:_HUSIS:C!J]A+8JXC-S'<HT8
M8D`+N!QG+`8]2/6N1^*D8EL_#*'2TU4'7(A]A?9B;]S-\IW_`"_G7+ZGH-WI
MGA;Q1J4NA0:#:W]YI8ATV&1&"&.X0-)B/Y%W;AP/[N3UH`]976M*:^2R74[,
MW;R/$L`G7S&=%#.H7.255@2.P()ZU>KPR+6M:B^,=K)]EA;2)=9N+6*1M)AC
M7>5,;M'-_K&?]WM9AP=F#D8%;.A^(_&.FZ,NKZ[J]MJ45YX:N-7@MX[58C"\
M2Q$`L!\VX2@GC`.<<4`>M45Y?X+U#QOXDT/6K&]OM4TR_0P-::GJ.B)`R[B3
M(BQ9VN`$QG.?G!P,"O4*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**YF?Q)<V-]<:?=0Q&]A%Q=J
MB9`ELT7*N#D[2&:.,@\DAF"[2,2:=K-__P`)0WA[4/LTMQ#8"\>YMXVC20/(
M44!"S%<;&S\S9X.1T`!T50R6L,D91D&T]5QP?PZ&L:Q\0"30I[Z^N;*S<7UW
M9Q/,^R,M'<211@Y/)(1<@'DYQBL[2/&%UK%M:ZA'9QPV%\D#6N\[G*EH5D8X
M/]Z9D`P,&(ME@X`B=.$[.2V_#T?0&KJSV-QM`T]IO-,6&R#@8"\>W2KT=K#%
M&$5!M'1<<#\.@KA7\3>+(O!UIJ<MC&M]/<9*"QC($'D-(6"?;,'E3R9`<?P=
MST"7NL0ZQ-)J%[I5KIEM:1W%Q%Y+EH\JX;]^TBKM5D)W&,?+Q@=:F5&,M)WD
MO-MK[FV8TL/1HMRI046][)+\CH**Y,^++F7Q)I]A:V/F:==WODIJ*O&T,D9L
MVG&PB3<6)`YV[=N><X-'AWQI#XC8-9O:2P&],4<D,PDWP&)I$<@<QOE2I1OF
M&W)`W"M38ZRHYON#_>7^8KG+?6=6DU+2FF6&'3KNVC<L+1W#R,N2OFB3]T<D
M8#H0W`#[FPO1S?<'^\O\Q6&*_@3]'^0X[H!_Q\/_`+J_S-<G??#;0M0;4FG:
MYSJ%_#?S89.)(^@'R_=/.0<GD\BNL'_'P_\`NK_,U)1A_@?K+_TI@]SDK_X>
M:1J'B^/Q)+<7Z7"RQ3O;1SXMY9(AB-W3'++VY_K3;/X<Z/9:U_:B7%\TIOKR
M]:-Y%V.UTBK(A`493Y%(&<@CJ:Z^BMQ'G]K\(=!M;+4+0:AK$T5Y:&R7S[H/
M]F@+!]D65^49`ZYZ5?\`$OPUT7Q3K2ZI>7&H03&)8)X[6?9'<QJVX)(,'<,X
M].@]*[&B@#-U;1+;6)=-DN'E4Z?>+>1>60-SJK*`V0>,.>F.W-&O:);>(=(D
MTV[>5(7DBD+1$!LQR+(.H(ZJ,\=,UI44`<,GPLT./Q:GB);W5/M"7KWL=N;@
M&!)'R7VJ5X#$Y/.>!S6U'X0TU+"PLF:>6"STJ3255V'SPN(@Q;`'S8A7D8')
MXZ8WZ*`.*TSX::=I&B:EIUEK6NQR7_DJ]\+P"YC2+[B(X7Y5`RN,="17:T44
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110!"UI`\DKO$K&:,12!N0R#=@$=/XF_.LD^$M(-ND*B^C*N
MSF:+4;A)I"P`)>57#OPJCYF.`J@<`8W**`,O3O#^GZ5>W%W9_:T>=Y'>-KV9
MXMTC[W*Q,Y126).0!U/J:L-I=D[VKM#\UK</<PG<?ED=75FZ\Y$K\'CGV&+E
M%`&78^'M-T^RCLXHYY+>-RZ)=74MQMRA3`,C,=NTD;>G)XJY;64%I@Q"0L(D
MAWR2M(Q5,[<LQ))^8\GDYY)JQ10!GWFB:=?,&N;?>1*TP^=A\YB,)/!_YYLR
M_CGKS1J&BV.IY-PLZN=O[R"YD@<;=V,-&P(^^W0\YYK0HH`RU\/::EY;W*1S
MJUNBHD:W4HB.T84M'NV.P&,,P)^5>?E&-";[@_WE_F*DJ.;[@_WE_F*PQ7\"
M?H_R''=`/^/A_P#=7^9J2HQ_Q\/_`+J_S-<AIOQ.T+4I;`+;:M;P:A*L-K=7
M-A)'!*[9VJ),8).#BC#_``/UE_Z4P>YV=%8MMXITN[\67GAJ*5SJ=G"L\J%"
M%"G;T;H3\Z_G2P>)]-G\+W'B*-I/[/MTGDD)3YL0LRO@?5&Q6XC9HK+L=?L=
M1UW5M&MVD-WI7D_:05PH\U2R8/?@5SS?%#0FNH;6VM=6O;B6%YUBL[%YF")*
M\+,0N2!O0C\1ZT`=K17)7'Q!TZV-G&VE:Z]S=PO.EK'ILC3(BOL+.@&5&<=1
MW'K21_$719M'34;>WU.<->M8?9HK)VN%F5#(5,>,\*I)H`ZZBL'P[XMT[Q-+
M>P6<=Y!<V)07%O>6S0R)N!*Y5O7!_*M:]G%K87-P7V"*)G+'M@$YH`L45YII
M/Q.M-9O[>SMI[M'NE9[9YK,QI.%Y.QBN#@9_*M/3_%\FHW4UK%),D\,,,TD<
MT`1D$@)4$$<'Y3D=J`.XHKD9/$%Y'>06Q,S&978.L(*)MQ]YL8!.>,]<'TJ?
M^UK[_GO_`..+_A0!T]%<Q_:U]_SW_P#'%_PJO?\`B*XTW3[F^N)R(+:)YI"L
M:D[5!)P,>@H`Z^BO/-)\>S:Q<I##::M"'3>LMSI[1QD?[Q&.>U;G]K7W_/?_
M`,<7_"@#IZ*YC^UK[_GO_P".+_A5.P\4RZB]XEO<,39W!MI=T8&'"JQQQR,,
M*`.SHKSO5?B`VE:H-.>+4;JY\D3E;.R,VU"Q4$[1QRIK0TCQ6^MZ7!J-C=,]
MM,"5+1!3P2""".,$$4`=I17&0>*9;C5+S3H[AOM%HD;R@QC`#[MN#CG[IHL/
M%,NHO>);W#$V=P;:7=&!APJL<<<C#"@#LZ*YC^UK[_GO_P".+_A73T`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5'-]P?
M[R_S%25'-]P?[R_S%88K^!/T?Y#CN@'_`!\/_NK_`#-?//A2_P#(T?P5]N\8
MV>JV:7T!_P"$?CCCCDM3\VV1G0ER(V(<A@`<<]*^AA_Q\/\`[J_S-95IX2\-
M:?-YUGX>TFVEVE/,ALHT;:1@C('0@X-&'^!^LO\`TI@]SQSPMK.MS^+M%\4W
M.BSVVF:MJ]T@OWNU;SDG4)%$4QN"J8(\$\';QC(K6L_$^B6?P@UWP_<:G!%K
M*C4K/[`QQ.9I)9=BA.ISO7D#`SR>#7KPL;-;.&T%K`+6'9Y4(C&R/804VKT&
MTJI&.F!CI5:7P_HT^J+J<VD6$FH(05NGMD,H(Z$.1GC`[UN(\P@TCQ%JGQ>\
M=_V!XG_L/R_[/\[_`$".Y\[-O\OWR-N,-TZ[O:N(\.M>6OB?2@GC*T\.SKHE
MTLFHW4$3+,?[2GR@60A02?FXY^4U]'PV%G;WES>0VD$=S=;?/F2,*\NT87<P
MY;`X&>E9MQX/\,790W/AS2)O+!5/,LHVV@L6(&5XRS,?JQ/>@#SN\M=>UGQ=
MHP\/^-;9]070+AFU:*TBEBN]LZ*5V@E5&[&2,XVGBJFC6>J:AX;T5+7Q%=6_
MB6X\23&_O+JU21[:Y2RF5X_+)VE=B*HYZ,#@=!ZW9:+I6FF(V.F6=J88VBC\
MB!4V(S;F48'`+<D=SS3QI>G"]:]%A:B[9Q(TXA7>6"%`Q;&<A&90?0D=#0!Y
MIX2L(;FT\8VWCS6&O;X/';:I]J(MX8[==[0LC*1A&#LV?EYR,=SZ5JT<<NCW
MT<H8QM;R*P4$G!4YP!276CZ9?2RR7>G6EQ)+#]GD::!7+Q9W;"2.5SSCIFK,
M\9EMY8UQED*C/N*`/`O">I+#K.D:9!KFEZ[II#)99CVWEF%B;DC'RC`V'.#R
M/<5BZ6@M+RPUTDJFEV6D/.X_AA>&2-SZ\;@3[`U[=!X,MK6]DO;>RTZ&ZE),
MD\<05WSR<L%R:!X,MA#)"++3A%+&L,B"(;711A5(V\J`2`.@H`\=Q%&;'6IT
MN8FU.TU?4)?+<"1498]@0D<$1A,9'6D^$P6'Q%J<$,=M#$UE$[1VUW]H4MN(
MW,V2-_/('`ST%>SGPFC>23;V1\F,QQ93_5H0`57Y>`0`"!Z"HK'P3::8[/I]
MCIMHS+M+6\(C)&<X.%'&:`/%[74+..XOM->YC%[)XW$JP$_.4\U/FQZ<'FO1
M/%%S!<^"?$)MYHY0EC<QN8V#;66-@5..A!ZBNDD\%6LMX;R2QTY[HE6,[1`N
M2N"IW;<\8&/3`J4>%%%O/;B"R$%P7,T>SY9"WWBPQ@YR<YZT`>?:3I>O6?AZ
M>?4O$?\`:%H^F,([7[#'%Y9*`@[U.3@`CWSFN#UW2]-T_P`!^%K=849[RW>\
MD^TWABA+F*/+-SEF&5VJI['@U]!?\(Y+Y'D8MO)V[/+YV[<8QC'3':JTW@NV
MN;>WMY[+3I8;;'D1R1!EBP,#:"N%P..*`/"SH<6MV&IZI=W%QY^G>'+*ZA*2
M$$S>2SAR>Y&PC_@1K4TZ1&^)]S;ZF95T[^U9I+/!Q&]X(X^']PN"ON37L*>#
MH(XI8DM-/6.6)8)$6,`/&H(5"-O*@$@#H`33_P#A$+9N7L[)CYXN2=H_UHX$
MGW?O<#YNO%1.3BM$WZ6_5H#S?6AXA/Q'E'AXZ8)O['B\TW_F8"^=+C;L[Y]:
MY[7M&M8;O1])\7:PL4(L[VZDG4E(Y+IY"Y(QCD;RP'?:!CG%>WCPTHNC="&W
M^T%!&9<_.5!)"YVYQDDX]ZBO?"-KJ2(E_96=TJ'*B=0X4^HRO%9^VG_S[?\`
MY+_F.WF>%RZ+%K=CK&IW\EP+S3_#]E=1,LA4K.(7?<?4Y4CG^\>_-,\27`74
M+NUNK%+[39==NGFMY;U;1'=8(=FZ4XQC<Y`R,D>U>\MX3MV\_=:6A^T1B*?(
M'[U`"`K?+\P`)&#ZFHI_!=C=0RPW&G6$T4LOG2)(BLKR8QN(*<M@`9ZT>VG_
M`,^W_P"2_P"86\SROP]8OKO_``A,FIEBUG:7<Z*)0VX1S0K%EEP&P-C9[E>:
M]_KG$\,I$T1C@MT,,9BB*G&Q#C*K\O`^5>!_='I71*,*`3G`Q5PG*3UBUZV_
M1L+"T445H(****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"HYON#_>7^8J2HYON#_>7^8K#%?P)^C_(<=T`_P"/A_\`=7^9J2HQ_P`?
M#_[J_P`S4E&'^!^LO_2F#W"BBBMQ!1110`4444`%,FF2"(R2-M0=3C-/KG/'
M\TMO\/O$$\$CQ2QV$KI(C%65@I(((Z$'O0!K?VM8_P#/?_QQO\*/[6L?^>__
M`(XW^%>'^%KF./QM;VFE>(=<U.TDM)7N4U5G^0@J%*;U4D\G.!5;4_B'<ZMH
M>O6D5A-I=Q#8O<02I=@R@+(J'<JX:)OF'!YH`]Y_M:Q_Y[_^.-_A1_:UC_SW
M_P#'&_PKQV7XB74-G=RR>&KN.:*:W2"WEE"O/',6"..#@_*?EYYXS5*]\8:S
M->:/*FBW<%_#J$]I/I2W0Q*WD;ER^`I7YU;)&!C-`'M_]K6/_/?_`,<;_"C^
MUK'_`)[_`/CC?X5X]/\`$:0Z9I]S8:#<74]Q;S7,]N9EC-ND3;9#DCYL,"`,
M`GZG%9.N^);T>+X-4A747T6TTE-0$=O>+$D@;>5:1,'<"=J8[8STH`]W_M:Q
M_P">_P#XXW^%']K6/_/?_P`<;_"O%K;QGK.L7F@-#X?FMHY-3:&<B\4QNGDL
M05;`$@P6?CC,0'5A@B^)&I2>'X=7/A9TAN9%2V9[]%1QAMS,Y4",`K@;OO9X
MH`]I_M:Q_P">_P#XXW^%']K6/_/?_P`<;_"O%)?BK&T6E&RT2XNI;V`SR1+,
MH*`2&,A.#YC;E;@8)&#W.-2+QS)-XUDT"+1II((YO(DO$E#%&V;LM&!D+VW$
MX_E0!ZO_`&M8_P#/?_QQO\*/[6L?^>__`(XW^%>6>%_&P\2:G-:'3FM8S$;B
MUE,P?SX@VTL0`-AY4X/.&!Z5-XKEUJ.;3&L)HK?3TOK7[6^X^;*&G1!&N.B\
MY8]Q@=,T`>F_VM8_\]__`!QO\*MHZR(KH<JP!!]J\`U;4#;_`!(G;4K_`,1V
M]E#<VL=O]C8K9@E5)$W;#,<8'OFO>[/_`(\;?_KFO\J`)J***`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*CF^X/]Y?YB
MI*CF^X/]Y?YBL,5_`GZ/\AQW0#_CX?\`W5_F:DJ,?\?#_P"ZO\S4E&'^!^LO
M_2F#W"BBBMQ!1110`4444`%87C2QEU3P7K&GP,BRW5H\"%R0H9AM&<9XR:W:
M*`/'-+T?Q1<^)K;5O$=QI(2S@DC@AT\2<L^W<6+^RBN:MOAQXA2QO+2:YT?R
MSILEA;^0C1DDR1L'DPO+$)R>>@ZY)KZ(HH`\CUOPY>:EK27L,D"QK+8/AV(.
M()I7?H.XD&/?.<4/X<O&\60ZKYD'D)J$ET5W'=L:T2`#&,9W*3UZ>_%>N44`
M>"R^!_$-O8V@TR^L([M8;RUN#*7*^5/*7!4@9W#(ZC&16P/"VHV-Q))I-]%`
MT>B0Z=:RNNYEDC9B&92"-N"/7OQ7L5%`'A6@>"]<TCR;EY=*6Z.L"]EB@#B%
M8C$\;A!@8;#D@=,@?2EN?!.L#PIX=LK673'O]*8[ENU:2!\JRDXVY)&01D=?
MI7NE%`'SW/X`\42>%M/T(:GIC6ZB07,<D1(1S,SB6)@N[?M;&.`,=\ULWGA3
M7+_Q]9ZO<WE@VFV4QD@(C*W*J4QY1(&"N[)Y)/)^E>UT4`>*^#/"&I>'-1D>
M[_L?[-';FW@>SM52:4;@0TK[02<`#`.#U.3S73:S8RZA8QP1,BLMU;3$N2!M
MCF21NG?"G'OBO1**`/&=<\.>(=5UF2%-3MAX?N+B"XFAD#&9/+VDI'Q@*Q0'
MZY]3GV"S_P"/&W_ZYK_*IJ*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"HYON#_>7^8J2HYON#_>7^8K#%?P)^C_
M`"''=`/^/A_]U?YFI*C'_'P_^ZO\S4E&'^!^LO\`TI@]PHHHK<04444`%%%%
M`!3)21"Y!P0II]1W#!+:5F("A"22>`,4`<-:^)[>]U:]TJWU-WOK(*9X0S`H
M&&1R>#[XSCOBC6/$T&@:>U]JFIO;6RD+O9V))/0`#))]AZ'TKRKPG<7S>,M.
MUV?2I+.RUB:[47CW*L)O,^>--H`*X$0`!ZGD8Z5KZ[+K^M7?AM;JSC\/WQU"
M98C)*ET%Q`2'XP"<[@`>X'K0!U]U\0=&LM(M-5N-=*65X2(),N2^.N%`W<=^
M..].OO'VCZ;J%K8W>O".XNE5H1O9E96^Z2PRH!]217F<LFK7LVGW$.IZ?;WE
MMI5_NN1`C13>5/M8HO"_.%R3CH2<5'K5P^H_;-5!BM;*/2=.GU#3AP+U68MY
M:MUC`'RY'J!WH`]3O_'&F:7K$&DWNM&&^GQY<19SU.!DCA<^Y%:#ZWY6HPV#
MWLRW,T;21H6;YU4@-@],C<..O-<IKUM;ZSK2:#:01K)(\-YJETD8RJ1L#&K'
M^^Q4`9Z*">E3^+HS!<:%JX(46.H(LKE@H6*7,3$D]LLF:`-AO&%DEW/:G5)3
M-!+Y,@&\A7\MI=N0,$[$8^V,=>*OV>KO?V4%Y;7DSV]Q&LL3[F&Y6&0<'D<'
MO7F&GV<MIX5TZ^D++-K%_=7THSR5DM+AD!/?Y0I^M8VF12VVL^&[RXU![BSD
M@TV%(;2^*RV+F)-HDBZ&.0YSQT/4=P#Z9B),*$\DJ*?3(?\`41_[H_E3Z`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`*CF^X/]Y?YBI*CF^X/]Y?YBL,5_`GZ/\AQW0#_CX?\`W5_F
M:DJ,?\?#_P"ZO\S4E&'^!^LO_2F#W"BBBMQ!1110`4444`%,FB6:&2)P"KJ5
M((R"",<BGT4`<Y_PB%E]G@M]MOY-NRM#']G&V(K]TJ,X!';'2EO/"5IJ-N;>
M]$%S`2"8Y[<.I(]B<5T5%`'+3>!-(N+2&TFM+*2V@_U4+V:%(_\`=4\#\*6X
M\#Z7=7,5S<6UG-/"`(Y9+169,=,$\BNHHH`Y2X\`:+=WAO+FQL)KHD$SR62,
M^1@`[CSQ@?E5RY\+6][;O;W313P.,/%+`&5A[@G!K?HH`YYO"=J\443^2T</
M$:&`$)\I7@9X^4D?0D56'@/1Q<07`L['SK=56&3[&FZ,+PH4]0!VQTKJJ*`&
MHNR-5SG``S3J**`"BBB@`HJF^IV<;LC389201M/7\J3^UK'_`)[_`/CC?X4`
M7:*I?VM8_P#/?_QQO\*/[6L?^>__`(XW^%`%VBJ7]K6/_/?_`,<;_"C^UK'_
M`)[_`/CC?X4`7:*I?VM8_P#/?_QQO\*/[6L?^>__`(XW^%`%VBJ7]K6/_/?_
M`,<;_"C^UK'_`)[_`/CC?X4`7:*I?VM8_P#/?_QQO\*/[6L?^>__`(XW^%`%
MVBJ7]K6/_/?_`,<;_"E75;)F`$W).!\K?X4`7****`"BBB@`HHHH`****`"B
MBB@`HHHH`*CF^X/]Y?YBI*CF^X/]Y?YBL,5_`GZ/\AQW0#_CX?\`W5_F:DJ,
M?\?#_P"ZO\S4E&'^!^LO_2F#W"BBBMQ!1110`4444`%%%%`!1110`5POCNQ'
M]J>&Y8[W4X#>ZO%:7"VVI7$*/$8I6(VHX4<JO(`/'6NZK'UW0O[:GT>3[3Y/
M]FZ@E[C9N\S:CIMZC'W\YYZ=*`..\;>.KWP;JEMINGG2_LEG91W5T-3O")YH
M]Y0+"6<-))A'))SG`YR0"SQ%XSU'P_?:I;6=SIZW5SK:VT$NKSE+6VC%C!(V
M3D8&2<`=2Y[GG0\:?#6/Q?KMKJ?]H0VVR%;>>.73XKGS(U<L`K/_`*L_,W(]
M:7Q3\-T\2?:I%U*.WN9-1%_"\MDEQ''_`*/'`4:-SM<$1[LG&"1Z9H`Y.3QA
MJFM:WH^O1R!=*M?#UUJ=U:17DL8>:!RK[?+;:X\P(!NR"A?(SBKR_$+QI96.
MK6VJZ%8+K=O%8W%I!`)`DR7$RQE""<[@6*Y!QN!Z@<]#9_#:TM+>&V^V[K==
M$N-)D1+=8]_G.'>0;<!>0?E`[]>.8-+^'-[;RSW>K^)[C5K^22RVW$UN$V16
MTZS!`H;DL5P6SU)."<Y`+WAW5_%NIZ?<PW]KI-OJUAJJ6MV$9S"T&V.0M'R3
MO*2#&>,]<=*[&L/^P[V&ZOKBRU7[,U[J<-[+_HX?,:111O#R?XA%]X<C=P..
M=R@`HHHH`\/\7:SXGL_%.J7]E>1)H^GZE;VLMLT*$R"387;<?F&/,08'K[4[
M3M3\2OXLAGN;R-]%N]0N[&*V\I`8_*5]K;A\Q),3\'ICW%,\6Z-XHO/%>JV%
MG9Q/HVH:E;W4MR9D!B$80.NT_,<F-#QZ>YI^FZ9XEC\61075I&NBVFHW=]%<
MB5"9/-#[5V_>!!E?D]<^PH`GT_Q/?:OXSUW3M.>%K:SLP+7S%PCSAB&8L!NP
M&!4X_NG%1Z#JVMV47B*/7-4M;^338$F\ZWBVK$Y1V>/@#.W:I]<,,^@JZ9X#
MO=$\1W$NF:IJ"VXTTQP3SR1.#.S2'#+MR0I8/TZGJ>E9H\/^+]1%R;S3H;.2
MYAALKQH;A!]M'F@R3L$P!\@9<=<.0.N*`)/#VL^+;_4M/CN]=L(EC\@307$:
M(UYO02R!,+G<B21C"C'3/7G3:?Q%H_C*VM[KQ)_:-FUO<7D]H+&.+RXE&%^<
M9/WF`[?=-,U;PUJ4OC@74&C64]M<7MK>-JC.!-;"(*&C`)R=WECIQ\QSGMN0
M:1=W'B+Q%<WB!8+F"&ULY3M)$80E\8Y`WL>#C./I0!E^!M4UO5YS>W^N:==V
M]Q;"8V$*JLMF[$%5P.2NT]6.>GUI_CMO$%E'%>Z1XA^Q!VBM8K+[%'+YTSOC
M.]LD<'IC^'WJGX(\.:GI.L1M>:'8Z=%9V!LS<VTBL;Y]Z'S"!R.$_B&?F/T'
M1ZQI]Y?>)-`D6)7TZU>:>XW%<"39MB.#R3EF(QTQ]*`.4N/$NMCQQ-;#6;:&
M&'4H+1-(:W!EGA<+NE#8S@`EL].#G'&;^EZCXCM_B#_96IZG:7D$\$UP;6WB
MQ]D4,!'EL`G(..??V)HW'AO6_P#A-YIUT>TF@FU*"[75VF'G01(%W1`9W8(7
M;QQ@GKD8N:;IOB23QC:W&IZ9:K'9S3L=61T$ES$RLL<150"`-P)SW4?B`+XS
MU#Q+#?WQT34([2VTO3!?3JT"2><Q9\)\W(&V-CD?UJOK]WXGCU/1;C3?$!6/
M5KB%(]-6QC;RTV!I&\PY;`P2>.,^U3^,].\2S:A?#1-/CN[75-,%C,6G2,PL
M&?#_`#<D;9&&!_2M>VTB\C\6V4\L:O86.E""%R0<3LX#$#J#M1>?0X]:`,&;
M7_$">*9;I+V/^QXM9BTHV1@7G>JY??\`>R&8<=.?:CPKXDUR]\9VL%SJ4%S%
M<7%S'/IJ6X5]/6-B$9F'/S$`?-_>&,GH2Z!X@;Q5+:BRC_L>768M5-[YZY&Q
M%_=[/O9+*O/3CWI?"WAO6[+QG;37&FV]M#;7%S)-J23!I-065B45@/F^4D'Y
MO[HQ[@'NM%%%`!1110!B>+-;_L#P[<WB'_2&*P6P(R#-(0D>?;<03[`UYSJ5
M_P"-DLO%FLVOC9;>TT"ZDA2TN=.@;SQ'%&_,@`P6+XP!UZ=>.R^)$$S^&[:Z
MBB\U;#4K2\F7&1Y<<JER?8#)/L":S=,^'&D7VL^(-1\1Z#:W$]QJCRVLDV'+
M0>7&%X!X&X/P>:`(-:^)4(MKJPMHM5M;^U%FUQ=V]DDT47FF%@GSN!\PD*\X
M(PQ'09VG^(NB1>'])UF5+J.VU*5XT5HUWP[`YD:0;N`HC;."3Z`UG>(/#&HW
M>D>*8;.Q0SWVK64]N`R*7AB6T!.2>`#'+P<=.!R,TD\'^(SXO\02),(M/CAN
M9M"G=P1#=W*#S'P"2`K;^HQ^\8CK0!2UOXR6L_A^\.CV&LVFIQ"VGBCNK$!I
M;=YD4R(,D%2#M!/4NN/;N]/U.=/%NJZ+>7"2,(H[VS`7#"!LHRG`&=KH?P=>
M37BT'P^\9O>:G?'PJMK+)IL$:QG4TF-Q/'=02N6=G)!81N>>!P,YZ^M1P/<_
M%N:\BV&"RT5;>5E/(DEFWA3[A8\X[!QZB@#K:***`"HYON#_`'E_F*DJ.;[@
M_P!Y?YBL,5_`GZ/\AQW0#_CX?_=7^9J2HQ_Q\/\`[J_S-248?X'ZR_\`2F#W
M"BBBMQ!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`%9K"U=
MBS0*6)R3[TG]G6?_`#[I7G.N_$>RT?Q9+HLQU+<+A(6GC3,,32$[%9L\$CGI
MT^E):?$&VO/$[Z#&VI+.LDD2SNI$,CQC+JK9Y('7B@#T?^SK/_GW2C^SK/\`
MY]TKA(_&5M)?:Q:B^G']D1I)=RER44,K-@8.20%.>*J>'_B!;>([:]GM7U&!
M;15DD%RI0E&!*LO)R"%.*`/1O[.L_P#GW2C^SK/_`)]TKRO1OBC#KM];VMC8
MZ^_FA2\OE9CA#9V^8P<[<@9JQ#\2K*Y\02Z/;OJ<TL9E19D0F*22-=SQJV>6
M`![8]^10!Z9_9UG_`,^Z4?V=9_\`/NE>;Z'X^;6]7?3/L&O:?<+`;C_B80^4
M&0,%X^8GJ?3L:/$/Q"M?#5_%:7CZE(SQB:1[=2ZPQEMH=SD8&>.]`'I']G6?
M_/NE']G6?_/NE>;7GQ%LK/Q+'H1FU"6X:6.%Y8E)BBD?[BNV>"?8']#A-.^(
MUKJ?B#^QX?[41VDECBN9$*PS-']\(V><?2@#TK^SK/\`Y]TH_LZS_P"?=*\W
M\1_$*#PS>I:W2ZK<.8?M$AM4+K#'NV[WY&!FK]QXO@M]9TS2C>SO=ZBKO"J/
MG"*A;<W.0#@@>I^AP`=S_9UG_P`^Z4HT^T4@B!,CI7FS_$.UC\3?V&S:GYGG
M+;FZ"'R!*R[EC+Y^\1VQ5CQ'XU7PT+83C4[J:Y+^7!9J9'(099L9'`!YH`]*
MHKR2Z^)T$/V$6EKKFI->6HNT6QA,C)&3C+#<,<\5M7GBN*RUW3M%DO)VO;_>
M8HT?.U54L6;G@?*0/4_0X`/0:*\PT_XA6M[XM&@(VI"83/"L[J1#))&,NBMG
MD@=>*]/H`CG@BN;>2WGC62&52DB.,AE(P01Z8IR((XU0%L*`!N8D_B3R:AO[
MV'3=.N;ZY)6"VB::0@9(502?T%<GX@^)FD^'KM+*6PU6\OE@%Q=6MA`L[V2'
M',Q#;5Z]B?7H02`=I1532]2M-8TNUU*QE$MK<QK+$X[@COZ'U'8U;H`*KP65
MM;37$T,*)+<N))G`YD8*%!)[X``^@IUW<I9V4]U(&*0QM(P4<D`9.*ATG4H=
M9T:QU2W618+VWCN(UD`#!74,`<$C.#ZT`7**IV.H1WTEY&D<D<EI.;>59,9S
MM5@1@D8*NK#OSR`<BKE`!4<WW!_O+_,5)4<WW!_O+_,5ABOX$_1_D..Z`?\`
M'P_^ZO\`,U)48_X^'_W5_F:DHP_P/UE_Z4P>X4445N(****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`^?_&VJ:='J_B?29-G]IW.N630+@;F
M7;#@CO@;)!GMN']ZFQZO`;^WT_2X8IM>M=8U680MM!8[+@KN.00K&2(9.,[3
MS\M>OW?@[3;W5?[3FM[5[P-N2=[96D3G(PQYXIL?@S3XK][^.*U2\<8>X6V4
M2,/=NIH`\;\!MJ>AZYXE.IZ+/%(MG%=WC"Y2:1Y1YC<`8!+Y<@9PNT`]<U%J
M'BN&[FU6YT:\-P-7TR%")B"]I(TOE)'\APN!+(V#DY&<G->WIX7@CN);A'C6
M:4*))%A`9PN=H)SDXR<>F356+P+I,&[R;6RCW2K,VRT49D4Y5SC^('D'J*`/
M*YXM&T?Q,+;2]4O[;58[VPMOL'F@1S1;8U)"@?.HBW9)Z,IZ9&:W@K4#9:G9
MZ;#JZF>?4[U+W3/)4&,*)&$A;&[.509S@AL`94D^Q/X-L)+]+^2.V:\0;4N&
MME,BCT#=10O@ZQ34'OU2V%ZZ[6N!;*)&'H6ZD<#\J`.%\*Q->:WXAUJX:1IF
MO7L80S95(83@!1VRQ<G_`/7FMXNU;3AJL?A^>[M-/.H6Q-]=SLB'[*"R^6I;
M&68LX']T%CBO2HO#44"%(94C4LSD)$`-S$LQX/4DDGU)-4K[P'H^J3K/J%G8
MW<JKL#W%FDC!<DXR<\9)X]Z`/(X-0.E>,=82+5UMK^XURVC.GF%2;B%P@+9(
MS@*6(*XQMYSN&'^%]2T^2;PYI:/&VI6^JW\DR#!>-=L^=W<9WIC/7'M7K\O@
MZQFOHKZ5+9[N(;8YVME,B#G@-U'4_G38O!6FP7SWT,%I'>29WW"6JB1L]<L.
M30!Y;XWU33M/OO$<%\\<<]WX>5+8R8&Y@\X*KGOET.!Z9[5<GL(+?Q)X+N!;
MHMU)YBRR[?G;;:L`">N!Z?7UKT:\\$Z;J,D<E]!:73Q?ZMI[57*?0GI4\GA>
M"6:&:1XWEA),3M""T9(P2ISQD$CCM0!XK/>6O]N7>F;T_M%O%EO.L61O\L*A
MW8ZX`5N>G/O76>,?$$6A&PCC-I%J5ZSP6]U=,J);I\ID<LQ'`PIVY^8@5W!\
M&:>=1&HF*V-\!M%S]F7S`,8QNZ].*;?^"-,U7R_[1M[2\\K/E_:+59-F<9QN
MSC.!^5`'C>OIX:T2P)L/$%]:WEIHJ_V?+!<J$N0'?:`5'SG?]X=,$''!(Z._
MM47Q;X/O9+=$OYWE^T2;,.2+5N"?0<\?6N^;P'I#I;HUI8LMMQ`#9H1%_N_W
M?PJW)X7@EFAFD>-Y823$[0@M&2,$J<\9!(X[4`>=:3JVG:QXY%I%=VEM%I5W
M((;,,BRW-T0_FR;>NT!WZ#YB6)/%>R5R]OX$T>UU,:E#9V*7N\N;A+-%D+'.
MX[ASDY.3[FNHH`XWXE/C0-.B=V2WFUBQCN"#_P`LS.I/\A7*PZQ:>&_%/CJQ
MOM3MO#^JW=Q%?6NHWL?F)/;A5`"(2`Y7#C`.<N>#M(KTO6]'MM=TB?3[H$))
MAD<=8W4AD<>ZL`?3CGBDO-#T_5[>V36]/T_4981D--:JRAL#<45MVW)'3)[<
MF@#YPUJ]O-<L_#UO=76B6.F)I=U=6YO%EL[<RBYD7S(UA^8R;%C95.0<G@EN
M>BO9+9OB9X9U:\U^+5-79M.AN;,B:W>W,B)^\@SM#(S$LRE>`Q!`)./<;[1=
M*U.*&*_TRSNXX#F))X%D$9_V00<?A2SZ1IESJ,.HSZ=:2WT`VQ7,D"M+&.>%
M8C(ZGH>]`'COA$^&'EUB[DU"=O&5Q%J2W<)E=@R+(^-P^Z,*$P#CIQ5WX=V%
MAX9UG1IXKB2WM[_PDM_J#3W!,9=&BPYW'"A5=@.@`_&O44T'1X[Z>]32;!;N
MX4K-.MN@DE!ZAFQD@^]/.BZ48UC.F691;8V87R%P(#C,6,?<X'R].!Q0!S.F
MS(?BWJPM9M\$^C6LTFTY4OYDH4C_`(#C\Z[2LG2]"@TW4;^__=M<W91-T<>Q
M8X4&(XP,G@`DD]RQZ#`&M0`5'-]P?[R_S%25'-]P?[R_S%88K^!/T?Y#CN@'
M_'P_^ZO\S4E1C_CX?_=7^9J2C#_`_67_`*4P>X4445N(****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`RX=2FDU0VI6/8'9<@'/&??VK4KB-
M#UW^T?&M_8_V5JEK]EFE7S[JWV138+#,;9^8<9'M7;T`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110!%<7$5I;2W,\BQPPH9)';HJ@9)/X54TK6K
M#6H[A[&5W%M-Y$RO"\;1R;5;:5<`@X=?SQU!K`^(T\J>'K2T28Q1W^IVEG._
M_3*250X/L1D$=P2*RO"T&O2ZMXO;2]2TVV@_MV4,EUI[SL6\F'D,LR`#&.,=
MCSSP`=Y87UOJ>G6U_9R>9:W,230OM*[D8`J<'D<$=:L5\UZ]K'B"+1M(;1M7
MOK2#2/#=A<3!-06WB#,@V_N\;I<X`^I`.._;K!K$OB'5]='B;54AL/%%O8Q:
M<LQ\AHY)+='#`]1B7@=`03WH`]5N+ZWM)[2&>3;)=RF&`;2=[A&D(XZ?*C'G
MT]2*L5XKH;76L:WH=[>>*+Z:?4M7U")].+_+;>5!<H&B(YC*JRY`Z[U/:M;P
M5>ZUK'C&VT^\U&\/_"+VDEMJ&)F"7<[2-'&SJ3\^8TW@G/)_,`]&NM7L++4K
M#3KBX6.[U!G6UBP29"BEVZ=,`9R?;N14UE>V^H6B75LY:)B0-R%"""0058`@
M@@@@@$$5Q/B+2+2'XK>#M6"NU[/-<PM(SDA8UM9"%4=`,DGU)/TJ_P"$9Y4\
M2^,-.\XR6UMJ*20CLAEA21U'I\Y8_4D]Z`.OJ.;[@_WE_F*DJ.;[@_WE_F*P
MQ7\"?H_R''=`/^/A_P#=7^9J2HQ_Q\/_`+J_S-248?X'ZR_]*8/<****W$%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`8UO8W$>L&=H\1;
MW.[<.ASBMFBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`,CQ-
MH4?B+0Y;!W\N0.DT$G]R5&#H3ZC(&1W&>G6I]*TRWTZ.XDBMDM[B]F^U7:I*
MTBF8JJL06QQA0.@Z9P,UH44`<AJ/PN\&:J;1KW1(Y3:6J6<)\^4;8E&%4X89
M('<Y/O6VOAW2DCND6UPMU>IJ$P\QOFG1D97Z\8,2<#CCIR<ZE%`'.V?@7PS8
M:])KEII$,6I/,9VN%9L[RKJ2!G`!$C9`&"2"1D`B'PEX<O=)O-8U?57M3JFK
MSI+/':`^5$J+L15)`+<<DD#ECZ9/444`4[K2[*]O[&^N(=]S8.[VS[B-A9"C
M'`.#E21SFJ'AW0SI(U"ZGV?;M2NFNKGRW+(IP%5%)`)`55&2!DY.!G`VZ*`"
=HYON#_>7^8J2HYON#_>7^8K#%?P)^C_(<=T?_]E%
`




#End
