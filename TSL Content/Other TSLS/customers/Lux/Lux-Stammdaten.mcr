#Version 7
#BeginDescription
Version 3.2   15.12.2005   th@hsbCAD.de
 - bugfixes mw
Version 3.1   30.03.2006   AL
   - Wandstärke wird nicht mehr von der Hülle abgeleitet, sondern von den Einzelen Zonen-Dicken. Diese werden addiert.
Version 3.0   04.11.2005   th@hsbCAD.de
   - Erkennung der Multiwände automatisiert
   - Hinweistext im Schriftfeld bei Elementen mit GKB Beplankung
Version 2.9   03.11.2005   th@hsbCAD.de
   - alle TSL's 'LUX-WandMarkierung' werden bei Multiwänden durch ein aktives TSL
     ersetzt, wenn die neue Option 'Modus' auf 'Multi Element' eingestellt ist
Version 2.8   13.10.2005   th@hsbCAD.de
   - WBZ-Dateiprefix entfernt
   - LUX-WandMarkierung wird im Modellbereich eingesetzt
   - KV und Bauherr werden an LUX-WandMarkierung übertragen
Version 2.7   11.07.2005   AL
   - In Zeile 139 Offset >= 239 für Typ Juwel ergänzt.
Version 2.6   06.07.2005   th@hsb-systems.de
   - WBZ-Dateiprefix ergänzt
Version 2.5   03.03.2005   th@hsb-systems.de
   - Giebel steht auf... korrigiert
Version 2.4   03.03.2005   th@hsb-systems.de
   - Textdarstellung Giebelspitze angepaßt
Version 2.3   25.02.2005   th@hsb-systems.de
   - bugFix Autoinsert Giebeldefinition
Version 2.2   17.02.2005   th@hsb-systems.de
   - Giebelinformationen ergänzt
Version 2.1   27.09.2004   th@hsb-systems.de
   - Vorbereitung für Release: LUX-Wandmarkierung wird im Modellbereich eingefügt und 
     bewirkt dadurch ebenfalls die Markierung von Multiwänden.
     Um die Änderungen wirksam zu machen müssen die Kommentare nach
     'next release' entfernt werden
Version 2.0   20.08.2004   th@hsb-systems.de
   - Fußbodenaufbau (Zeile 225ff) bis zum Erscheinen des neuen Releases auskommentiert
Version 1.9   13.08.2004   th@hsb-systems.de
   - der Fußbodenaufbau wird in die Beschreibung des Wandelements geschrieben. Dieser Wert wird für
     die Eingabe der Elektroinstallationen benötigt
Version 1.8   11.08.2004   th@hsb-systems.de
   Liste der AutoInsert TSL's:  <LUX-WandMarkierung, WBZ Beschriftung>
Version 1.7   11.08.2004   th@hsb-systems.de
   AutoInsert prüft Liste der einzufügenden TSL's auf Einmaligkeit
Version 1.6   01.07.2004   th@hsb-systems.de
   TSL Autoinsert ergänzt
   das Vorhandensein einer Liste an TSL's wird geprüft. Sollte dieses TSL nicht dem Element zugeordnet sein, so wird es eingefügt
   Liste der AutoInsert TSL's:  <LUX-WandMarkierung>
Version 1.5   13.05.2004   AL
   Abfrage "Wandhöhe" wurde rausgenommen.
Version 1.4   11.05.2004   AL
   Abfrage "Schweißbahn" wurde rausgenommen.
Version 1.3   14.04.2004   th@hsb-systems.de
   bei INSTA wird FBA + Batterieart angezeigt
Version 1.2   07.04.2004   th@hsb-systems.de
   bei Wandtypen 'K' und 'L' wird der Hinweis 'Achtung Tragwand' mit angedruckt
Version 1.1   07.04.2004   th@hsb-systems.de
   Eck- und Fensterfaschen werden nur ausgedruckt, wenn in der Datenbank 'Ja' hinterlegt wurde
   Angaben über die Schweissbahn werden bei EG AW oder bei EIngaben über das TSL
   "Lux-ElementInfo" immer angedruckt
Version 1.0   23.03.2004   th@hsb-systems.de
   editieren von Wanddaten über neues TSL "Lux-ElementInfo" (Rahmenstärke,  Leitungen etc.) möglich
   Darstellung im Layout dieses TSL, die Daten werden einmalig aus den Stammdaten ausgelesen und können
   nur über das TSL "Lux-ElementInfo" editiert werden
   Die Beschriftung des Masstabes kann über die Eigenschaften des TSL's geändert werden. Beachte: die
   Skalierung der Ansichtsfenster wird dadurch nicht angepaßt.
   HINWEIS: bei älteren Zeichnungen muss der Block "hsbSchriftkopf" bereinigt und neu eingefügt werden,
   da sich die Verwendung der Attribute geändert hat. Das TSL "LayoutInfo" ist nicht mehr erforderlich und
   kann gelöscht werden
   <hsb>\ARX2000\HSB_LANGUAGE_MCR.MAP muss neuer 31.04.2004 sein 


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm
//int nArFlags[] = {0,255,255,255,255,0,0,0,0,0,0,0,255,255,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,21,21,0,0,0,0,0,0,0,0,0,0,0,0,65,80,68,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,21,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,64,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,21,0,0,0,0};
String sScaleAr[] = {"1:10","1:25", "1:50", "1:100", "1:200", "1:500"};
PropString sScale(0,sScaleAr,"Scale",2);
PropString s9(9,"",T("Key"));
PropString s10(10,"",T("Value"));
/*String sArMode[] = { T("Multi Element"), T("Single Element")};
PropString sMode(1,sArMode,T("Mode"),1);
int nMode = sArMode.find(sMode);*/

// check for linked TSL's
String sTSLtoCheck[] = {"LUX-WandMarkierung", "WBZ-Beschriftung"};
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
		
	
String sConv[0];
sConv.append(s9);
sConv.append(s10);
for (int i = 0; i <168;i++) {
  	String sKey = sConv[0].left(sConv[0].find("|",0));//.atof();
	String sValue = sConv[1].left(sConv[1].find("|",0));//.atof();
   _Map.setString(sKey,sValue);
	//_Map.setString(sKey + "Flag",nArFlags[i]);
   sConv[0].delete(0,sConv[0].find("|",0)+1);
   sConv[1].delete(0,sConv[1].find("|",0)+1);	
}


int bIsAW, bIsIW, bIsEG, bIsOG, bIsDG,bIsGZ;
int bInsta, bLoad;
String sWandNummer = el.number();
sWandNummer.makeUpper();
if (sWandNummer.find("EG_AW",0) > -1){
	bIsAW = TRUE;
	bIsEG = TRUE;
}
else if (sWandNummer.find("EG_IW",0) > -1){
	bIsIW = TRUE;
	bIsEG = TRUE;
}
else if (sWandNummer.find("OG_AW",0) > -1){
	bIsAW = TRUE;
	bIsOG = TRUE;
}
else if (sWandNummer.find("OG_IW",0) > -1){
	bIsIW = TRUE;
	bIsOG = TRUE;
}
else if (sWandNummer.find("DG_AW",0) > -1){
	bIsAW = TRUE;
	bIsDG = TRUE;
}
else if (sWandNummer.find("DG_IW",0) > -1){
	bIsIW = TRUE;
	bIsDG = TRUE;
}

// display
	Display dp(0); 
	dp.dimStyle("hsbLayout50"); // dimstyle was adjusted for display in paper space, sets textHeight

	double dxOff = U(60);
	double dxOff_A = U(80);
	double dxOff1 = U(245);
	double dxOff2 = U(321);
	double dyOff = U(6);
	double dyOff1 = U(30);
	dp.textHeight(U(3));
	dp.color(0);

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
		for (int j = 0; j < sTSLtoCheck.length(); j++){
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

	// overwrite framethickness if added to LUX-ELEMENTINFO
		else if (sTSLName == "LUX-ELEMENTINFO") {
			sInfoOverwrite[0] = tslList[i].map().getDouble("d0")/10;//convert to cm
			for (int j = 1; j < 7; j++) 
				sInfoOverwrite[j] = tslList[i].map().getString("s" + (j-1));
		}
	}// next i


Line lnZ(el.coordSys().ptOrg(), _ZW);
PLine plelzo= el.plEnvelope(el.coordSys().ptOrg());
Point3d pTmp[] = plelzo.intersectPoints(lnZ);
pTmp = lnZ.orderPoints(pTmp);

Point3d pX = _Pt0;
String sTxt;
dp.draw(dwgFullName(),pX  + _XW * U(30) + _YW * U(1) ,_XW,_YW,1,1);

if (el.code() == "I" || el.code() == "K")
	bLoad = TRUE;
if(bLoad)
	dp.draw("Achtung Tragwand",_Pt0 + _XW * U(170) + _YW * dyOff1,_XW,_YW,1,1);

pX = _Pt0 + _YW * dyOff1;
pX = pX + _XW * dxOff1;
dp.draw("Rahmenstärke",pX,_XW,_YW,1,1);
sTxt = el.zone(0).dH()/10 + " cm";
if (sInfoOverwrite[0] !="") sTxt = sInfoOverwrite[0] + " cm";
dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);


// Wandstärke anhand der Zonen berechnen
double WDicke = U(0);
for (int j = -5; j < 5; j++) 
	WDicke = WDicke + el.zone(j).dH();

// Wandstärke in cm ausgeben
pX = pX - dyOff * _YW;
dp.draw("Wandstärke",pX,_XW,_YW,1,1);
//dp.draw((el.dPosZOutlineFront() - el.dPosZOutlineBack())/10 + " cm",pX + _XW * (dxOff),_XW,_YW,-1,1);
dp.draw((WDicke)/10 + " cm",pX + _XW * (dxOff),_XW,_YW,-1,1);


// text for gkb elements
	if (el.zone(-2).dH() > 0){
		pX = pX - dyOff * _YW;
		dp.draw("Wandelement mit GKB",pX,_XW,_YW,1,1);
	}

/*pX = pX - dyOff * _YW;
dp.draw("Wandhöhe",pX,_XW,_YW,1,1);
/*dp.draw((pTmp[1].Z() - pTmp[0].Z())/10  + " cm",pX + _XW * (dxOff),_XW,_YW,-1,1);


			 
/*if (bIsAW && bIsEG || sInfoOverwrite[3] !=""){
	pX = pX - dyOff * _YW;
	sTxt = _Map.getString("SCHWEISSB");
	if (sInfoOverwrite[3] !="") sTxt = sInfoOverwrite[3];
	if (sTxt != ""){
		dp.draw("Schweißbahn",pX,_XW,_YW,1,1);
		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
	}
}
*/

			 
pX = _Pt0 + _XW * dxOff2 + _YW * dyOff1;
dp.draw("BV:",pX,_XW,_YW,1,1);
sTxt ="";
sTxt = _Map.getString("BAUHERR");
dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
pX = pX - dyOff * _YW;
dp.draw("KV:",pX,_XW,_YW,1,1);

//String sWBZPrefixBauherr = sTxt.left(3);
//sWBZPrefixBauherr.makeUpper();

sTxt ="";
sTxt = _Map.getString("KAUFVER");
dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
pX = pX - dyOff * _YW;
dp.draw("Wand-Nr.:",pX,_XW,_YW,1,1);	
dp.draw(sWandNummer,pX + _XW * (dxOff),_XW,_YW,-1,1);

// WBZ PREFIX GENERATION MOVED TO LUX-WANDMARKIERUNG
// wbz file prefix
//	Map mapItem;
//	mapItem.setString("NAME",sTxt + "_" + sWBZPrefixBauherr);
//	ElemItem item(0,"WBZPREFIX",pX, _XW, mapItem);
//	item.setShow(FALSE);
//	el.addTool(item);

pX = pX + U(25) * _YW;

if (bIsAW){
	sTxt = "";
	sTxt = _Map.getString("ECK_FASCH");
	if (sTxt == "Ja"){
		dp.draw("Eckfaschen:",pX,_XW,_YW,1,1);	
		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
   	pX = pX + dyOff * _YW; 
	}
	sTxt = "";
	sTxt = _Map.getString("FEN_FASCH");
	if (sTxt == "Ja"){
		dp.draw("Fensterfaschen:",pX,_XW,_YW,1,1);	
		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
   	pX = pX + dyOff * _YW; 
	}
	sTxt = "";
	sTxt = _Map.getString("GURTWICKKA");
	if (sTxt != ""){
		dp.draw("Gurtwickler:",pX,_XW,_YW,1,1);	
		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
   	pX = pX + dyOff * _YW; 
	}
	sTxt = "";
	sTxt = _Map.getString("WASSERNASE");
	if (sInfoOverwrite[1] !="") sTxt = sInfoOverwrite[1];
	if (sTxt != ""){
		dp.draw("Dichtband oben:",pX,_XW,_YW,1,1);	
		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
   	pX = pX + dyOff * _YW; 
	}
	sTxt = "";
}

	sTxt = "";
	if (bIsEG) sTxt = _Map.getString("FUSSB_AUF");
	if (bIsOG) sTxt = _Map.getString("FUSSB_AUFO");
	if (bIsDG) sTxt = _Map.getString("FUSSB_AUFD");

// write fba to description
//	Wall wall0;
//	wall0 = (Wall)el;
//	wall0.setDescription("FBA=" + sTxt + ";");
	

if (bIsIW & bInsta) {
	if (sTxt != ""){
		dp.draw("FBA:",pX,_XW,_YW,1,1);	
		dp.draw(sTxt + " mm",pX + _XW * (dxOff),_XW,_YW,-1,1);
   	pX = pX + dyOff * _YW; 
	}
}
sTxt = "";
if (bInsta) {
	sTxt = _Map.getString("SANITAER");
	if (sInfoOverwrite[2] !="") sTxt = sInfoOverwrite[2];
	if (sTxt != ""){
		dp.draw("Leitungen:",pX,_XW,_YW,1,1);	
		dp.draw(sTxt,pX + _XW * (dxOff),_XW,_YW,-1,1);
   	pX = pX + dyOff * _YW; 
	}
	sTxt = "";
}
// write extra info 3- 7
for (int i = 4 ; i < 7; i++) {
	sTxt = "";
	if (sInfoOverwrite[i] !=""){
	   sTxt = sInfoOverwrite[i];
		dp.draw("Info " + (i-3) +":",pX,_XW,_YW,1,1);	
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
dp.draw("geä.:",pX,_XW,_YW,1,1);
//dp.draw(_Map.getString("Datum"),pX + _XW * U(15),_XW,_YW,1,1);
pX = pX - _YW * U(4);
sTxt = _Map.getString("NAME1");
dp.draw("gez:",pX,_XW,_YW,1,1);
dp.draw(sTxt,pX + _XW * U(15),_XW,_YW,1,1);


// write table
	//erster einfügepunkt bezogen von _Pt0
	double dTableXOffset = U(330);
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
			if (j== 0 && bIsMultiWall){
				map.setInt("bMWMarking", TRUE);
			}			
			tslAutoInsert.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
						lstPropInt, lstPropDouble,lstPropString,bForceModelSpace[j],map); // create new instance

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0!*Z%II`@X!/X#-`#3&RC/!'LP/\J`';2L`8;>2<\@G
M''^/;GUH`8J,PR,8]R!_.@!""IP>M`"4`*#M.1C\1F@"5R?)&0AW'D@#CT''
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
L`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4``_]D%
`

















#End
