#Version 8
#BeginDescription
/// Version 1.3   16.03.2010   AL
///  Abfrage Federschiene an Decke hinzu






























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt einen Schriftkopf mit den Stammdaten
/// </summary >

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.3   16.03.2010   AL
///  Abfrage Federschiene an Decke hinzu
/// Version 1.2   16.11.2009   AL
///  - Text-Anordnung überarbeitet !
/// Version 1.1   27.10.2009   AL
///  - Wand-Markierung deaktiviert
/// Version 1.0   01.10.2009   AL
///  - Wand-Bezeichnung QS + GW für Gaubenseitenwände hinzu



Unit(1,"mm"); // script uses mm
String sScaleAr[] = {"1:10","1:25", "1:50", "1:100", "1:200", "1:500"};
PropString sPath (1, "", T("Path"));
PropString sScale(0,sScaleAr,"Scale",2);

// check for linked TSL's
String sTSLtoCheck[] = {"WBZ-Beschriftung"};
int bForceModelSpace[] = {TRUE, FALSE};
int nFound[3];// !! index must correspond with number of tsl-names in sTSLtoCheck !!

String sInfoOverwrite[7];
showDialog();
if (_bOnInsert) {
  
  //reportMessage("\n" + T("After inserting you can change the OPM value to set the direction, and the zone.");
   _Pt0 = getPoint(); // select point
  Viewport vp = getViewport(T("Ansichtsfenster wählen")); // select viewport
  _Viewport.append(vp);

  return;
}
// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));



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


// check for element type
	int bIsMultiWall = false;
	if (el.typeDxfName() == "HSB_DBMULTIELEMENT")
		bIsMultiWall = true;
		

// get path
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
	_Map.readFromXmlFile(sPath + "\\Stammdat.xml");




int bIsDE, bIsEG, bIsOG, bIsDG;
int bInsta, bLoad;
String sWandNummer = el.number();
sWandNummer.makeUpper();
if (sWandNummer.find("EG_DE",0) > -1){
	bIsDE = TRUE;
	bIsEG = TRUE;
}
else if (sWandNummer.find("OG_DE",0) > -1){
	bIsDE = TRUE;
	bIsOG = TRUE;
}
else if (sWandNummer.find("DG_DE",0) > -1){
	bIsDE = TRUE;
	bIsDG = TRUE;
}









// display
	Display dp(0); 
	dp.dimStyle("hsbLayout50"); // dimstyle was adjusted for display in paper space, sets textHeight

	double dxOff = U(57);
	double dxOff_A = U(80);
	double dxOff1 = U(230);
	double dxOff2 = U(321);
	double dxOff3 = U(25);
	double dyOff = U(6);
	double dyOff1 = U(43);
	dp.textHeight(U(3));
	dp.color(0);


// set strings from map
	String sBV = _Map.getString("BAUHERR");
	String sKV = _Map.getString("KAUFVER");



// collect element enities
	_Beam = el.beam();

	
// prepare write wbz info
	String sTxt;
	String sForbiddenChars[] = {"ä", "ü", "ö", "ß", "Ä", "Ü", "Ö"};
	String sReplaceChars[] = {"ae", "ue", "oe", "ss", "Ae", "Ue", "Oe"};
	sTxt = sBV.left(3);
	
	// replace forbidden characters
	int n;
	for (int j = 0; j < sForbiddenChars.length(); j++)
	{
		for (int i = 0; i < sTxt.length(); i++)
		{
			n = sTxt.find(sForbiddenChars[j],i);
			if (n == -1)
				break;
			sTxt = sTxt.left(n) + sReplaceChars[j] + sTxt.right(sTxt.length()-n-1);
		}	// next j
	}// next i
	sTxt = sTxt.left(3);
	sTxt = sKV.left(5) + "_" + sTxt + "_" + el.number().left(8) + "_";
	
	// write wbz info
	for(int i = 0; i < _Beam.length(); i++)
		_Beam[i].setLabel(sTxt + _Beam[i].posnum());		


// declare table array
	String sTableKey[0];
	String sTableValue[0];

// actions depending on attached tsl's
	TslInst tslList[] = el.tslInstAttached();
	for (int i = 0; i < tslList.length(); i++) {
		String sTSLName = tslList[i].scriptName();
		sTSLName.makeUpper();

	// flag list of tsl's to check if aleady attached to element
		int nCnt;
/*		for (int j = 0; j < sTSLtoCheck.length(); j++){
			String sTSLNameToCheck = sTSLtoCheck[j];
			sTSLNameToCheck.makeUpper();
			if (sTSLName == sTSLNameToCheck){
				if (j==0 && bIsMultiWall){ // wandmarkierung
					Map map;
					map = tslList[i].map();
					if (!map.hasInt("bMWMarking"))
						tslList[i].dbErase();
					else{//15.12.2006

						nFound[nCnt] = TRUE;
						nCnt++;
					}	
				}	
				else{
					nFound[nCnt] = TRUE;
					nCnt++;
				}
			}
		}// next j
*/


	// draw additional information to header 
		if (sTSLName == "LUX_INSTA") {
			sWandNummer = sWandNummer + " INSTA";
			dp.draw(T("Batterien") + ":       " + tslList[i].propString(1),_Pt0 + _XW * dxOff2  + _YW * (U(27)+ dyOff1),_XW,_YW,1,1);	
			bInsta=TRUE;
		}

	// draw additional information to header 
		if (sTSLName == "LUX-GIEBELDEFINITION") {;
			sTableKey.append(T("FP"));
			sTableValue.append(tslList[i].propString(0));

			if (tslList[i].propString(0) != "0 - Giebelspitze"){
			// do not append this entry for giebelspitze
				sTableKey.append(T("Giebel steht auf"));
					double dElemOffsetZ = tslList[i].propDouble(0);
					if (dElemOffsetZ  == 0)
						sTableValue.append("Deckenspanplatte");
					else if (dElemOffsetZ  == U(19))
						sTableValue.append("Deckenbalken");
					else if (dElemOffsetZ  >= U(239))
						sTableValue.append("Aussenwand");//"Aussenwand");
			}
			sTableKey.append(T("Farbe"));
			sTableValue.append(tslList[i].propString(2));
			sTableKey.append(T("Wandaufbau"));
			sTableValue.append(tslList[i].propString(1));
			sTableKey.append(T("Ansicht"));
			sTableValue.append(T("von außen"));
			sTableKey.append(T("Giebel"));
			sTableValue.append(tslList[i].propString(5) + " " + T("Dämmung"));
		}
			else if (sTSLName == "LUX-KNIESTOCK") {
			sTableKey.append("Farbe Pfettenkopf");
			sTableValue.append(_Map.getString("sColPlate"));
			//sTableValue.append(tslList[i].propString(1));	
			sTableKey.append("Pfettenköpfe");
			sTableValue.append(_Map.getString("sPfettenKopf"));
			//sTableValue.append(tslList[i].propString(2));			
			sTableKey.append("Farbe Kniestock");
			sTableValue.append(_Map.getString("KniestockColor"));
			sTableKey.append("Ausführung");
			sTableValue.append(tslList[i].propString(0));
			sTableKey.append("Ansicht von außen");
			sTableValue.append("");
			sTableKey.append("Kniestock");
			sTableValue.append(_Map.getString("KNIEDAEMM") + " Dämmung");			
			
		}
		
	}// next i


Line lnZ(el.coordSys().ptOrg(), _ZW);
PLine plelzo= el.plEnvelope(el.coordSys().ptOrg());
Point3d pTmp[] = plelzo.intersectPoints(lnZ);
pTmp = lnZ.orderPoints(pTmp);

Point3d pX = _Pt0;
sTxt = "";
dp.draw(dwgFullName(),pX  + _XW * U(30) + _YW * U(1) ,_XW,_YW,1,1);


pX = _Pt0 + _YW * dyOff1;
pX = pX + _XW * dxOff1;
dp.draw("Deckenbalkenhöhe:",pX,_XW,_YW,1,1);
sTxt = el.zone(0).dH() + " mm";
if (sInfoOverwrite[0] !="") sTxt = sInfoOverwrite[0] + " mm";
dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,1,1);



// Wandstärke anhand der Zonen berechnen
double WDicke = U(0);
for (int j = -5; j < 5; j++) 
	WDicke = WDicke + el.zone(j).dH();

// Wandstärke in cm ausgeben
pX = pX - dyOff * _YW;
dp.draw("Gesamtstärke:",pX,_XW,_YW,1,1);
//dp.draw((el.dPosZOutlineFront() - el.dPosZOutlineBack())/10 + " cm",pX + _XW * (dxOff),_XW,_YW,-1,1);
dp.draw(WDicke + " mm",pX + _XW * (dxOff),_XW,_YW,1,1);


if (bIsDE){
	pX = pX - dyOff * _YW;
	dp.draw("Dämmung:" ,pX,_XW,_YW,1,1);
	dp.draw(_Map.getDouble("MINERALWOLLE") + " mm",pX + _XW * (dxOff),_XW,_YW,1,1);
	pX = pX - dyOff * _YW;
	dp.draw("Tragwandverschraubung: ",pX,_XW,_YW,1,1);
	dp.draw(_Map.getString("DECKENVER"),pX + _XW * (dxOff),_XW,_YW,1,1);
	pX = pX - dyOff * _YW;
	dp.draw("Füllhölzer: " ,pX,_XW,_YW,1,1);
	dp.draw(_Map.getString("FUELLHOLZBOHR" )+ " bohren",pX + _XW * (dxOff),_XW,_YW,1,1);
	pX = pX - dyOff * _YW;
	dp.draw("Federschiene: " ,pX,_XW,_YW,1,1);
	dp.draw(_Map.getString("FEDERSCHIENE_DECKE" ),pX + _XW * (dxOff),_XW,_YW,1,1);
}

// write weight
	//pX = pX - dyOff * _YW;
	//dp.draw("Gewicht:",pX,_XW,_YW,1,1);
	//dp.draw(el.information(),pX + _XW * (dxOff),_XW,_YW,-1,1);

//pX = pX - dyOff * _YW;
//dp.draw("Wandhöhe",pX,_XW,_YW,1,1);
//dp.draw((pTmp[1].Z() - pTmp[0].Z())/10  + " cm",pX + _XW * (dxOff),_XW,_YW,-1,1);



pX = _Pt0 + _XW * dxOff2 + _YW * dyOff1;
dp.draw("BV:",pX,_XW,_YW,1,1);
sTxt ="";
sTxt = _Map.getString("BAUHERR");
dp.draw(sTxt,pX + _XW * (dxOff3),_XW,_YW,1,1);
pX = pX - dyOff * _YW;

dp.draw("KV:",pX,_XW,_YW,1,1);
//String sWBZPrefixBauherr = sTxt.left(3);
//sWBZPrefixBauherr.makeUpper();
sTxt ="";
sTxt = _Map.getString("KAUFVER");
dp.draw(sTxt,pX + _XW * (dxOff3),_XW,_YW,1,1);
pX = pX - dyOff * _YW;

dp.draw("DE-Nr.:",pX,_XW,_YW,1,1);	
dp.draw(sWandNummer,pX + _XW * (dxOff3),_XW,_YW,1,1);

// WBZ PREFIX GENERATION MOVED TO LUX-WANDMARKIERUNG
// wbz file prefix
//	Map mapItem;
//	mapItem.setString("NAME",sTxt + "_" + sWBZPrefixBauherr);
//	ElemItem item(0,"WBZPREFIX",pX, _XW, mapItem);
//	item.setShow(FALSE);
//	el.addTool(item);

pX = pX + U(25) * _YW;

//if (bIsDE){
//	sTxt = "";
//	sTxt = _Map.getString("ECK_FASCH");
//	if (sTxt == "Ja"){
//		dp.draw("Eckfaschen:",pX,_XW,_YW,1,1);	
//		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
//   	pX = pX + dyOff * _YW; 
//	}
//	sTxt = "";
//	sTxt = _Map.getString("FEN_FASCH");
//	if (sTxt == "Ja"){
//		dp.draw("Fensterfaschen:",pX,_XW,_YW,1,1);	
//		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
//   	pX = pX + dyOff * _YW; 
//	}
//	sTxt = "";
//	sTxt = _Map.getString("GURTWICKKA");
//	if (sTxt != ""){
//		dp.draw("Gurtwickler:",pX,_XW,_YW,1,1);	
//		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
//   	pX = pX + dyOff * _YW; 
//	}


//	sTxt = "";
//	sTxt = _Map.getString("Dichtband");
//	if (sInfoOverwrite[1] !="") sTxt = sInfoOverwrite[1];
//	if (sTxt != ""){
//		dp.draw("Dichtband oben:",pX,_XW,_YW,1,1);	
//		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1); 
//   	pX = pX + dyOff * _YW; 
//	}
//	sTxt = "";
//}

	sTxt = "";
	if (bIsEG > 0) sTxt = _Map.getDouble("FUSSBODENAB");
	if (bIsOG) sTxt = _Map.getDouble("FUSSBODENAB_OG");
	if (bIsDG) sTxt = _Map.getDouble("FUSSBODENAB_DG");


// write fba to description
//	Wall wall0;
//	wall0 = (Wall)el;
//	wall0.setDescription("FBA=" + sTxt + ";");
	
// write extra info 3- 7
for (int i = 4 ; i < 7; i++) {
	sTxt = "";
	if (sInfoOverwrite[i] !=""){
	   sTxt = sInfoOverwrite[i];
		//dp.draw("Info " + (i-3) +":",pX,_XW,_YW,1,1);	Text "Info:" ausgeblendet
		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
   	pX = pX + dyOff * _YW; 
	}
}	

dp.textHeight(2);
pX = _Pt0 + _XW * dxOff2 + _YW * U(7);
dp.draw("Datum:",pX,_XW,_YW,1,1);
dp.draw(_Map.getString("Datum"),pX + _XW * U(15),_XW,_YW,1,1);
pX = pX - _YW * U(4);
dp.draw("Masstab:",pX,_XW,_YW,1,1);
dp.draw(sScale,pX + _XW * U(15),_XW,_YW,1,1);

pX = pX + _XW * U(38) + _YW * U(4);
dp.draw("geä:",pX,_XW,_YW,1,1);
//dp.draw(_Map.getString("Datum"),pX + _XW * U(15),_XW,_YW,1,1);
pX = pX - _YW * U(4);
sTxt = _Map.getString("NAME3");
dp.draw("gez:",pX,_XW,_YW,1,1);
dp.draw(sTxt,pX + _XW * U(9),_XW,_YW,1,1);


// write table
	//erster einfügepunkt bezogen von _Pt0
	double dTableXOffset = dxOff2;//U(320);
	double dTableYOffset = U(57);
	Point3d ptIns=_Pt0 + _XW * dTableXOffset + _YW * dTableYOffset;

	//verschiebung zwischen einträgen
	double dKeyValueXOffset = U(80);
	double dKeyValueYOffset = U(6);

	dp.textHeight(U(3));
	for (int i = 0; i < sTableKey.length();i++){
		dp.draw(sTableKey[i], ptIns, _XW,_YW, 1,1);
		dp.draw(sTableValue[i], ptIns + _XW * dKeyValueXOffset, _XW,_YW, -1,1);
		ptIns.transformBy(_YW * dKeyValueYOffset);	
	}



// loop all linked tsls
	for (int j = 0; j < sTSLtoCheck.length(); j++)
		if (nFound[j] == FALSE){
		// declare tsl props
			String strScriptName = sTSLtoCheck[j]; // name of the script
			Vector3d vecUcsX = el.coordSys().vecX();
			Vector3d vecUcsY = el.coordSys().vecY();
			Beam lstBeams[0];
			Element lstElements[0];
			Point3d lstPoints[0];
	
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			

			lstPropString.append(_Map.getString("BAUHERR"));
			lstPropString.append(_Map.getString("KAUFVER"));
				
			lstElements.append(el);

			TslInst tslAutoInsert;
			Map map;//15.12.2006


//			if (j== 0 && bIsMultiWall){
//
//				map.setInt("bMWMarking", TRUE);
//			}			
//			tslAutoInsert.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
//						lstPropInt, lstPropDouble,lstPropString,bForceModelSpace[j],map); // create new instance
//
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
M"`!W`(X#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0!CUJ(4#)Q0`N
MWW%`";3Z4`&#Z&@`P1VH`2@`H`*`"@#8K(84`%`!0`4`%`!0`4`8]:B'#Y>3
MU["@!/X:3`04(!:8!N/;I2`,9Y'Y4TP$H`*`"@#8K(84`%`!0`4`%`!0`4`9
M(X7(Y/\`*M1"4`':DP$Z4;`&:0!3N`?2@!WWO8_SH3`;3`*`-BLAA0`4`%`!
M0`4`%`!0!D*<'VK40,,=.0>AH`.E)L`5=QZ\TD`X[0<$'\Z=P`[`V"IQ]:+@
M!V@X*G\Z+@)\K'`&#]:&`'KANOK1<!",4P->LAA0`4`%`!0`4`%`!0!CUJ(<
M#C@]*`$9<#/4'H:3`2D,<RD`$<T`(`6/]:-P%<Y/3IP*;$(O<=#20!N/?GZU
M0`3F@#7K(84`%`!0`4`%`!0`4`8]:B"@!02.AH`-Q]30`9-`!DGO0`9/J:`#
M)]30`E`!0!L5D,*`"@`H`0D`$GH*`(OM,/\`?_2JY6!*K!E!!R#4@!(4$DX`
MH`K^9:^B?]\__6J[2_I@2B*(@$1I@_[-3=@(R0HI9D0`?[-"NP(_,M?1/^^?
M_K55I?TP)$6"091$(_W:EW0#O*C_`.>:?]\BB[`B9K96((3(_P!G_P"M3M(!
M5-L[!55"3_L__6H::`D\J/\`YYI_WR*5V`UU@C&71`#_`+--78"I-'(V%;)I
M.+0$E(`H`*`"@#/NH?+?<H^5OTK1.XAUG-M;RVZ'I]:)*X"WDV3Y:]!UI15M
M0([6'S'W$?*OZTV[`:-9C(;O_CV?\/YTX[@9M:"+=@WS,GKS4RV`N,VU2Q[#
M-0M1F22223U-:B);3_CY3\?Y4I;`:59C*M__`*M?K5Q`ALO]?^!IRV$:%9C"
M@`H`*`&R()$*MT--.P&6Z&-RIZBM!`JM(X`Y)H`TXXQ&@5>U9MW&/I`0W?\`
MQ[/^'\Z<=P*,*;Y`OJ#_`"K2]A!`VR93[X-#0%V\;;`1W8XJ([C**+F.1O[H
M'\ZL0^T_X^4_'^5*6P&E68RK?_ZM?K5Q`ALO]?\`@:<MA&A68PH`*`"@!&(4
M$DX`H`S)I#+(6/X5K:PA(I#%(&';K0!J*P90RG(-9-6&+0!#=_\`'L_X?SIQ
MW`IVG_'RGX_RJY;"&SKLF8>_%-=P'W,OF"/G/RY/UH2L`]4VV#-W8Y_6D]P(
M[3_CY3\?Y42V`TJS&5;_`/U:_6KB!#9?Z_\``TY;"-"LQA0`4`%`%*\FR?+7
MH.M:1741':P^:^2/E7K0W8!;N'RWW`?*WZ4)W`=9S;3Y;=#T^M$E<"]68R&[
M_P"/9_P_G3CN!3M/^/E/Q_E5RV$2WRX=6]1BE'8"J`20!5@7[A=EF5]`!^HK
M-:L95M/^/E/Q_E52V$:59C*M_P#ZM?K5Q`@M75)LL<#%-JZ$7/M$7]\5'*QA
M]HB_OBCE8$BL&4%3D&EL`V3?L.P9;M35KZ@4?LDQ/0?G6ET(O1H(T"CM^M9M
MW&+(@D0JW0T)V`H?9)@>`/SJ[H1>CW;!O&&[U#M?08VX0O"RKU/^-"W`KV]O
M(DRLP&![U3:L(GN8S+%A>H.12B[,97AM9%E5G``!SUJG)6$6;A"\+*O4_P"-
M0MQE>WMY$F5F`P/>J;5A%VH&07432HH09(-5%V`J_9)O[H_.JNA!]DF_NC\Z
M+H`^R3?W1^=%T!=@0I"JMU%1)W8QAG8R,D<9?;U.<4[=P'13JZ,2"I7[P/:D
MT`P7+%2XA.P=\_TIV`4W`_=;1D2''IBE8!T\ODH&VYR<=:$K@-:=O.:-(]Q'
M/WL4[:7`5)R9?+="C=N<YI6Z@,^U_N?,V?Q;<9I\NM@'^9-_SP_\?%*R[@-D
MN)(UR\.!T^]323`5II$1F>'`'^U19`*TX"IA=SN`0H-*P"S3>4JY7+-T44)7
M`:)V$BI)&4W=#G-.W8`:=O.:-(]Q'/WL46TN`+<9WAD*N@SC-%@$2>5U#+!D
M'_;%%D!,A8J"R[3Z9S4@5F\EI7`9HG'4YQG_`#^&:K6P"!GG@E7[V.AQC/>G
MLQ$D5Q&+=26Y48([TFG<9'<,)6@(W*&/T/:FM+B$NXMD0.]VYZ,<T18#MK->
MR!'VG'7&?2CH`L(_TIA(2SJ.#VQ_DTGL,K_\N?\`VT_I5=1%T1RA@3-D=QM'
M-1=#([[_`%(_WO\`&G'<!]W_`,>S_A_.E'<"",&W*2,=R.`">X_S_GM5/701
M).?+N8Y6^[C'\_\`&DM588VZ=9=D49#,3GCD"A::@&UFO9`C[3CKC/I3Z"'F
M'8DKLQ9V4\TKC&6Z2F%2LNT<\;0>]#M<"T`0H!.3W/K4@(R(QRRJ3[BBX"@!
M1A0`/04`-\M-V[8N>N<4[@.*JQ!(!(Z9'2D`,JL,,`1[B@`VJ&+8&X]\4`&U
M2P;`W#OB@!OEIMV[%QUQBG<!](!&56&&`(]Q0`$!AA@"/0T`!52NT@;?3%``
M54KM(&WTQ0`BHBG*JH/L*+@+M4,6P-Q[XH`"`1@\@T```484`#T%`"T``/_9
`

















#End
