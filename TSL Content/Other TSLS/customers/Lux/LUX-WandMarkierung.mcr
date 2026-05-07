#Version 8
#BeginDescription
/// Version 3.0   16.06.2010   th@hsbCAD.de
/// redundante Bauteilverknüpfungen entfernt

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 3
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt Markierungen auf Ober- und Untergurt eines Elements, wertet die Dämmung aus und schreibt
/// spezifische Daten zur Übergabe an die WBZ

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// <History Lang=de>
/// Version 3.0   16.06.2010   th@hsbCAD.de
/// redundante Bauteilverknüpfungen entfernt
/// Version 2.9   10.05.2010   th@hsbCAD.de
/// Markierungen auch beim verschieben von Stäben!
/// Version 2.8   07.05.2010   th@hsbCAD.de
/// WBZ Beschriftung wieder integriert
/// Version 2.7   06.05.2010   th@hsbCAD.de
/// Markierung dynamisch zu Stäben
/// Zeitmanagement, Gewichtsberechnung und WBZ Beschriftung ist nun Teil von LUX-XML Schriftkopfwand
/// Version 2.6   29.04.2010   th@hsbCAD.de
/// redundante Abhängigkeiten entfernt = Leistungssteigerung
/// Gewichtsberechnung und Markierung nur bei vorhandenen Bauteilen in Zone 0
/// Version 2.5   19.08.2009   th@hsbCAD.de
/// Gewichtsermittlung auch für Element TSL's mit Map TSLBOM und Materialdefinition
/// Version 2.4   19.08.2009   th@hsbCAD.de
/// Version 2.3   19.08.2009   th@hsbCAD.de
/// Report ergänzt
/// bugFix Profile
/// Version 2.2   18.08.2009   th@hsbCAD.de
/// Gewichtsausgabe integriert
/// Beim Erzeugen des TSL's oder bei einer nicht vorhandenen Definition der Materialen (_Map) der Instanz 
/// werden die Materialdefinitionen aus <hsbCompany>\tsl\Gewicht.xml gelesen
/// Unbekannte Materialen werden im Textfenster gelistet.
/// Das berechnete Gewicht wird als Zeichenkette in die Infomation des Elementes geschrieben. Bei z.T. unbekannten
/// Materialien wird dieser Wert durch '?' geklammert
/// Version 2.1   20.03.2009   th@hsbCAD.de
/// Zeitmanagement Auswertung Dämmung, bugfix Stärke
/// Version 2.0   20.03.2009   th@hsbCAD.de
/// Zeitmanagement Auswertung Dämmung
/// Version 1.9   02.02.2007   th@hsbCAD.de
///    - Farbzuwesieung 'braun = 32' für alle Stäbe entfernt
/// Version 1.8   04.12.2006   th@hsbCAD.de
///    - Abhängigkeiten zu jedem Stab ergänzt, Markierungen werden nun
///      bei jeder Änderung am Rahmenwerk auf ihre Gültigkeit geprüft und
///      entsprechend gesetzt
/// Version 1.7   09.06.2006   th@hsbCAD.de
///    - es werden alle Verbindungen markiert
/// Version 1.6   11.11.2005   th@hsbCAD.de
///    - Ausrichtung IW / AW auch bei Multiwänden
/// Version 1.5   03.11.2005   th@hsbCAD.de
///    - Markierung bleibt auch bei Multiwänden im Status 'automatisch'
/// Version 1.4   13.10.2005   th@hsbCAD.de
///    - ein WBZ-Prefix wird für das gewählte Element erzeugt
/// Version 1.3   20.08.2004   th@hsb-systems.de
///    - zusätzliche Visualisierung entfernt
///    - Darstellung im Papierbereich unterdrückt
/// Version 1.2   11.08.2004   th@hsb-systems.de
///    bei Aussenwänden wird die Markierung auf der Innenseite der Wand ausgführt, 
///    wenn die Markierebene parallel zur Elementebene liegt
/// Version 1.1   11.08.2004   th@hsb-systems.de
///    Markierung wird immer auf der Schmalseite des Bauteils ausgeführt
/// Version 1.0   01.07.2004   th@hsb-systems.de
///    erzeugt Markierungen auf Ober und Untergurt eines Elements. Der Stabcode 'U' oder 'O' ist erfoderlich
///    Die Visualisierung ist nur in der Elementansicht im Modellbereich sichtbar.
///  </History>


// basics and props
	U(1,"mm");
	double dEps = U(0.01);

	PropString sBauherr(0, "", "Bauherr");
	PropString sKVNumber(1, "", "KV-Nummer");
	
	String arNoMarkCodes[]={"TW","SW","FPQ","F01_BO","F01_BS","F03_BO","F03_BS","H01_BO","H01_BS","A_H1_A","E_H1_A","H_H1_A"};
	String sArOutsideWalls[] = {"A", "B", "C", "D", "E", "F",  "G", "H"};

	
// on insert
	if (_bOnInsert){
	//   _Pt0 = getPoint ();
   		_Element.append(getElement());
			_Pt0 = getPoint();
   		return;
	}// end on insert


// The length of array _Element could be zero on Preview button hit, with no entity added
	if (_Element.length()==0) return; // check if TSL is attached to element, if not, do nothing

	Element el = _Element[0]; // use the el element reference further on
	CoordSys cs  = el.coordSys();	
	Point3d ptOrg = cs.ptOrg();
	_Pt0=ptOrg;
	Vector3d vx,vy,vz;

	//reportNotice("\n" + el.number() + " start " + getTickCount());

	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();		
	assignToElementGroup(el,TRUE,0,'T');	


	int nFlip = 1;
	for(int i = 0; i < sArOutsideWalls.length(); i++)
		if (sArOutsideWalls[i] == el.code())
			nFlip = -1;

// check AW
	int bIsAW;
	if (sArOutsideWalls.find(el.code())> -1)
		bIsAW=TRUE;
		

	Display  dp(-1);
	//dp.draw("Wandmarkierung", _Pt0, _XW,_YW,1,1);
	Beam arBeam[] =el.beam();
	//_Beam.append(arBeam);
	
	for (int m=0; m<arBeam.length(); m++) 
		if (_Beam.find(arBeam[m])<0)
			_Beam.append(arBeam[m]);
	//for (int m=0; m<_Beam.length(); m++) 		
	//	_Beam[m].realBody().vis(m);	
		
// loop over every beam, looking for all other beams that make contact
	int nBeamNum = arBeam.length();//_Beam.length();

// stop execution if no beams found (performance)
	if (nBeamNum<1)return;

	for (int m=0; m<nBeamNum ; m++) {
		String strTokenM = arBeam[m].name("beamcode").token(0);
		//mark only bottom and top plate
		
		// condition removed 09.06.2006
		//if ( strTokenM == "U" || strTokenM == "O") {
			Beam bmMark = arBeam[m];
			//_Beam[m].setInformation(el.number()); // TH
			
			// check if the beam has a first beamcode token that is not in the list
			
			// condition removed 09.06.2006
			//String strTokenM = bmMark.name("beamcode").token(0);

			//	if (arNoMarkCodes.find(strTokenM)>=0) // found
			//		continue; // jump to end of for loop, increase loop counter, and continue
			//reportMessage  (strTokenM);
		
			Vector3d vecXM = bmMark.vecX();
			Point3d ptRefM = bmMark.ptRef();
			double dLMinM = bmMark.dLMin();
			double dLMaxM = bmMark.dLMax();
			// ptRefM.vis();
		
			// Also add the contact beam to the list of beams. 
			// This way the tool recalculation gets triggered if the contact beam changes.
			//_Beam.append(bmMark);
		
			// find the beams that have a cut contact with this mark beam.
			Beam arBeamContact[] = bmMark.filterBeamsContactCut(arBeam);
		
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
					
					//if (bIsMW && bIsAW)
					//	vecNorm = cs.vecZ();
						
					Point3d ptT1 = LBI1.pt1();
					//vecNorm.vis(ptT1);
					Point3d ptT2 = LBI2.pt1();
					// check if marking would be on smaller face of beam
						double dHH = bmMark.dD(vecNorm);
						double dWW = bmMark.dD(bmMark.vecD(cs.vecZ()));
						if (dWW>dHH && el.code() != "F" ) vecNorm = nFlip * bmMark.vecD(cs.vecZ());

					// find out if the beamintersection is on the mark beam
					Point3d ptMid = 0.5*(ptT1 + ptT2);
					double dL = vecXM.dotProduct(ptMid-ptRefM);
					if ((dL>dLMinM)&&(dL<dLMaxM)) {
						Mark mrk(ptT1,ptT2,vecNorm);
						bmMark.addTool(mrk);

						PLine pl0(ptT2 + vecX * U(2) - cs.vecX() * U(2), ptT2,
								ptT2 + vecX * U(2) + cs.vecX() * U(2));
						PLine pl1(ptT1 + vecX * U(2) - cs.vecX() * U(2), ptT1,
								ptT1 + vecX * U(2) + cs.vecX() * U(2));
						dp.elemZone(el,0,'C');
						dp.draw(pl0);
						dp.draw(pl1);
					}
				}
			}
		// condition removed 09.06.2006
		//}// END if ( strTokenM == "U" || strTokenM == "O")	
	}//END for (int m=0; m<_Beam.length(); m++)




// WBZ Data   ----   WBZ Data   ----   WBZ Data   ----   WBZ Data   ----   WBZ Data   ----   WBZ Data   ----   WBZ Data
//create prefix for wbz file
	String sWBZPrefixBauherr = sBauherr.left(3);
	sWBZPrefixBauherr.makeUpper();
	sWBZPrefixBauherr = sKVNumber + "_" + sWBZPrefixBauherr;

// wbz file prefix
	Map mapItem;
	mapItem.setString("NAME",sWBZPrefixBauherr);
	ElemItem item(0,"WBZPREFIX",el.coordSys().ptOrg(), _XW, mapItem);
	item.setShow(FALSE);
	el.addTool(item);
	
	//reportNotice("\n" + el.number() + " end " + getTickCount());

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
M,=&Q1PP_A.:8C6K0S"@`H`JW:YVR+R",$CT[5$UU+B[$%9&H4`%`!0`AY%`B
M'H:L@MFU$B!XB5SV:KMV)YNY79"APP(/H:@H90,*`"@`H`<!2`D`Q4E"T#('
M&'JT0Q\1YQ28B63YU(].1_6I6A**^*LL2@04`%`#E=ESM9AGK@XI@78KU6X<
M;3CJ.<U7,18M50@H`*`"@`H`*`"@#.KG.@*`"@!*`(1\CU>Y&Q/4%A0`CC(H
M0F1CE"/QJR1E`C2M'+P#/;BM$0R>F(*`&NNY&7.,C&:`,]"&`([U@]#86D4%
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
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
4%`!0`4`%`!0`4`%`!0`4`%`'_]D`
`

















#End
