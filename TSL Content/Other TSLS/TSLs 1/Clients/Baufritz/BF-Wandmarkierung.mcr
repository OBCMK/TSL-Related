#Version 7
#BeginDescription
Version 1.33   26.06.2007   th@hsb-systems.de
   - Mehrfachauswahl von Elementen möglich
   - optionale Auswahl von bereits vorhandenen TSL-Instanzen möglich
     um diese zugleich zu löschen
Version 1.32   11.01.2005   th@hsb-systems.de
Version 1.32   11.01.2005   th@hsb-systems.de
   - ersetzt WandMarkierung
   - zusätzliche Aktionen einzelnd wählbar
Version 1.31   18.08.2004   th@hsb-systems.de
   - die maximale Elementhöhe und Breite wird als Item in die DXA-Datei exportiert
Version 1.3   17.08.2004   th@hsb-systems.de
   - die maximale Elementabmessung wird als Item in die DXA-Datei exportiert
Version 1.2   15.04.2004   th@hsb-systems.de
   alle Stäbe werden auf die Farbe 32 gesetzt
Version 1.1   31.03.2004   th@hsb-systems.de
   Die Wandnummer wird in das Feld Information jedes Stabes geschrieben. Eventuell vorhandene Einträge werden überschrieben.
  Das Feld "Information" ist durch diese Funktion nicht mehr manuell editierbar.
The beams that belong the the element selected will be marked
- whereever they make contact with another beam by a straight cut
- if they do not have a special code




















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 33
#KeyWords 
#BeginContents
// KR: 13-2-2003: initial version
// KR: 17-2-2003: added list of beamcodes of beams that will not be marked

U(1,"mm");
// props
	String arNoMarkCodes[]={"TW","SW","FPQ","F01_BO","F01_BS","F03_BO","F03_BS","H01_BO","H01_BS","A_H1_A","E_H1_A","H_H1_A"};
	String sArNY[] = {T("No"), T("Yes")};
	PropString sWithMark(0,sArNY,T("With marking"),1);
	PropString sChangeColor(1,sArNY,T("Change color"),1);
	PropString sWithWallNr2Info(2,sArNY,T("Write wallnumber to info"),1);
	PropString sWithDXAItem(3,sArNY,T("Write additional dxa item"),1);

// on insert
	if (_bOnInsert){
		showDialog();
		// selection of element		
		PrEntity ssEl(T("Select Element(s) and (optional) existing tsl's of this type to delete"), ElementWallSF());
		ssEl.addAllowedClass(TslInst());
		Element el[0];

  		if (ssEl.go()){
			Entity ents[0];
    		ents = ssEl.set();
			for (int i = 0; i < ents.length(); i++){
				if (ents[i].bIsKindOf(ElementWallSF()))
					el.append((Element)ents[i]);
				else if(ents[i].bIsKindOf(TslInst()))
				{
					// check tsl name
					TslInst tslDelete;
					tslDelete = (TslInst)ents[i];
					String sScriptName = tslDelete.scriptName();
					sScriptName.makeUpper();
					if (sScriptName == "BF-WANDMARKIERUNG")
					{
						tslDelete.dbErase();
						reportMessage("\n" + T("|An instance of this tsl was linked to the element and has been deleted|"));	
					}
				}
			}// next i
		}


		// declare TSL Props
		TslInst tsl;
		Vector3d vUcsX;
		Vector3d vUcsY;
		Beam lstBeams[0];
		Element lstEnts[1];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		
		// remove comments and add properties with correct enumeration
		//lstPoints.append(ptYourPoint);
		//lstPropInt.append(nXX);
		//lstPropDouble.append(dXX);
		lstPropString.append(sWithMark);
		lstPropString.append(sChangeColor);
		lstPropString.append(sWithWallNr2Info);
		lstPropString.append(sWithDXAItem);

		// create tsl for every selected element
		for (int e = 0; e < el.length(); e++)
		{
			lstEnts[0] = el[e];
			vUcsX = el[e].vecX();
			vUcsY = el[e].vecY();
			tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstEnts, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl ); 		
		}

		// erase the caller instance
		eraseInstance();
		return;
	}
// end on insert____________________________________________________________________________________

	// The length of array _Element could be zero on Preview button hit, with no entity added
	if (_Element.length()==0) return; // check if TSL is attached to element, if not, do nothing
	Element elToUse = _Element[0]; // use the elToUse element reference further on

	// Get the coordinate system of the element (with origin in _Pt0)
	CoordSys csel  = elToUse.coordSys();
	_Pt0 = csel.ptOrg(); // project _Pt0 onto element, zone 0

	// list of all beams of the element
	Beam arBeam[] =elToUse.beam();

	assignToElementGroup(elToUse,TRUE,1,'T');

	for (int i = 0; i < arBeam.length(); i ++) {
		if (sChangeColor== sArNY[1]) 
			arBeam[i].setColor(32);//TH: color all beams brown
		String CodeNM = arBeam[i].name("beamcode").token(0);
		_Beam.append(arBeam[i]);

	}

	// loop over every beam, looking for all other beams that make contact
	for (int m=0; m<_Beam.length(); m++) {
		Beam bmMark = _Beam[m];
		// with wallnumber to info
		if (sWithWallNr2Info== sArNY[1]) 
			_Beam[m].setInformation(elToUse.number());//TH: set wall number to all beams
		
		// check if the beam has a first beamcode token that is not in the list
		String strTokenM = bmMark.name("beamcode").token(0);
		//	if (arNoMarkCodes.find(strTokenM)>=0) // found
		//	continue; // jump to end of for loop, increase loop counter, and continue
		//	reportMessage  (strTokenM);
	
		Vector3d vecXM = bmMark.vecX();
		Point3d ptRefM = bmMark.ptRef();
		double dLMinM = bmMark.dLMin();
		double dLMaxM = bmMark.dLMax();
		// ptRefM.vis();
	
		// Also add the contact beam to the list of beams. 
		// This way the tool recalculation gets triggered if the contact beam changes.
		//_Beam.append(bmMark);
	
		// find the beams that have a cut contact with this mark beam.
		Beam arBeamContact[] = bmMark.filterBeamsContactCut(_Beam);
	
		// loop over all contact beams, find the intersection with the mark beam, and mark
		for (int i = 0; i < arBeamContact.length(); i ++) {
		//reportNotice (i + "\n");
			Beam bmMarker = arBeamContact[i];
	
			// collect some geometry of the marker beam
			Point3d ptCen = bmMarker.ptCen();
			Vector3d vecX = bmMarker.vecX();
			Vector3d vecDiag = bmMarker.dD(vecXM)*bmMarker.vecD(vecXM); 
			Point3d pt1 = ptCen + 0.5*vecDiag; // shift center to surface in vecXM dir
			Point3d pt2 = ptCen - 0.5*vecDiag; // shift center to opposite surface
	
			LineBeamIntersect LBI1(pt1,vecX,bmMark); // infinite line - infinite beam intersection
			LineBeamIntersect LBI2(pt2,vecX,bmMark); // and from other point
			if ((LBI1.nNumPoints()>=1) && (LBI2.nNumPoints()>=1)) {
			
				// Define the marking tool and append to beam
				Vector3d vecNorm = -LBI1.vecNrm1();
				Point3d ptT1 = LBI1.pt1();
				// vecNorm.vis(ptT1);
				Point3d ptT2 = LBI2.pt1();
	
				// find out if the beamintersection is on the mark beam
				Point3d ptMid = 0.5*(ptT1 + ptT2);
				double dL = vecXM.dotProduct(ptMid-ptRefM);
				if ((dL>dLMinM)&&(dL<dLMaxM)) {
					Mark mrk(ptT1,ptT2,vecNorm);
					// with marking
					if (sWithMark == sArNY[1]) bmMark.addTool(mrk);
				}
			}
		}
	
	}

	double th1,th2,th3,th4,th5,tha;

	th1 = elToUse.zone(1).dH();
	th2 = elToUse.zone(2).dH();
	th3 = elToUse.zone(3).dH();
	th4 = elToUse.zone(4).dH();
	th5 = elToUse.zone(5).dH();
	tha = th1+th2+th3+th4+th5;

	Point3d ptE1 = elToUse.ptOrg()+elToUse.vecZ()*(tha+20);
	Point3d ptE2 = ptE1 + elToUse.vecX()*1000;


	Display dp1(6);
	PLine pl1(ptE1,ptE2);
	dp1.draw(pl1);


// add some special infos
	// collect extremevertices of element
		GenBeam gb[0];
		gb = elToUse.genBeam();
		Point3d pExtreme[0],pExtremeY[0],pExtremeZ[0];
		for (int i = 0; i < gb.length(); i++){
			pExtreme.append(gb[i].realBody().extremeVertices(csel.vecX()));
			pExtremeY.append(gb[i].realBody().extremeVertices(csel.vecY()));
			pExtremeZ.append(gb[i].realBody().extremeVertices(csel.vecZ()));
		}

	// get distance between extremevertices for max element dimensions
		pExtreme = Line(csel.ptOrg(), csel.vecX()).orderPoints(pExtreme);
		double dMaxElemLength = abs(csel.vecX().dotProduct(pExtreme[0] - pExtreme[pExtreme.length()-1]));

		pExtremeY = Line(csel.ptOrg(), csel.vecY()).orderPoints(pExtremeY);
		double dMaxElemHeight = abs(csel.vecY().dotProduct(pExtremeY[0] - pExtremeY[pExtremeY.length()-1]));

		pExtremeZ = Line(csel.ptOrg(), csel.vecZ()).orderPoints(pExtremeZ);
		double dMaxElemThick = abs(csel.vecZ().dotProduct(pExtremeZ[0] - pExtremeZ[pExtremeZ.length()-1]));

	// add the item with the information
		Map myMap;
		myMap.setDouble("MaxElemLength", dMaxElemLength );
		myMap.setDouble("MaxElemHeight", dMaxElemHeight );
		myMap.setDouble("MaxElemThickness", dMaxElemThick );
		ElemItem itemMaxLength(0, "sExtraInfo" , csel.ptOrg(),csel.vecX(), myMap);
		itemMaxLength.setShow(_kNo);
		elToUse.addTool(itemMaxLength);














#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`,0`>``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$`#LH+#0L)3LT,#1"/SM&691@65%16;:"B6N4U[WBW]2]
MT,SN____[OS__\S0____________YO____________\!/T)"64Y9KF!@KO_U
MT/7_________________________________________________________
M___________$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`9,!:`,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`"N<Z`H`*`&2#(^E-"8D9XQ38(DJ1A0!%(,'-4B&-?KD=#30
M,=&Q1PP_A.:8C6K0S"@`H`J72YVR+R",$CT[5$UU+B[$-9&H4`%`!0`AY%`B
M'H:L@MFU$B!XB5SV:KMV)YNY79"APP(/H:@H90,*`"@`H`<!2`D`Q4E"T#('
M&'JT0Q\1YQ28B63YU(].1_6I6A**^*LL2@04`%`#E=ESM9AGK@XI@7(KQ6X<
M;3CJ.<U7,18MU0@H`*`"@`H`*`"@#.KG.@*`"@!*`(1\CU>Y&Q/4%A0`CC(H
M0F1CE"/QJR1E`C2M'+P#/;BM$0R>F(*`&.NY&7.,C&:`*"$,`1WK!Z&PM(H*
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
3`H`*`"@`H`*`"@`H`*`"@#__V0``
`



#End
