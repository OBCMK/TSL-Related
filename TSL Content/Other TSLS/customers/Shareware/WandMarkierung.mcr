#Version 7
#BeginDescription
Version 1.0   01.07.2004   th@hsb-systems.de
   erzeugt Markierungen auf Ober und Untergurt eines Elements. Der Stabcode 'U' oder 'O' ist erfoderlich
   Die Visualisierung ist nur in der Elementansicht im Modellbereich sichtbar.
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
U(1,"mm");

String arNoMarkCodes[]={"TW","SW","FPQ","F01_BO","F01_BS","F03_BO","F03_BS","H01_BO","H01_BS","A_H1_A","E_H1_A","H_H1_A"};

	if (_bOnInsert){
	//   _Pt0 = getPoint ();
   		_Element.append(getElement());
   		return;
	}

// The length of array _Element could be zero on Preview button hit, with no entity added
	if (_Element.length()==0) return; // check if TSL is attached to element, if not, do nothing

	Element elToUse = _Element[0]; // use the elToUse element reference further on

// Get the coordinate system of the element (with origin in _Pt0)
	CoordSys csel  = elToUse.coordSys(_Pt0);
	_Pt0 = csel.ptOrg(); // project _Pt0 onto element, zone 0

	//Display  dp(-1);
	//dp.draw("Wandmarkierung", _Pt0, _XW,_YW,1,1);

// list of all beams of the element
	Beam arBeam[] =elToUse.beam();

	assignToElementGroup(elToUse,TRUE,1,'T');

	for (int i = 0; i < arBeam.length(); i ++) {
		arBeam[i].setColor(32);//TH: color all beams brown
		String CodeNM = arBeam[i].name("beamcode").token(0);
		//	if (arNoMarkCodes.find(CodeNM)<0) {
		_Beam.append(arBeam[i]);
		//reportMessage (CodeNM);
		//	}
	}

// set display
	Display dp(1);
	dp.addViewDirection(csel.vecZ());

// loop over every beam, looking for all other beams that make contact
	int nBeamNum = _Beam.length();
	for (int m=0; m<nBeamNum ; m++) {
		String strTokenM = _Beam[m].name("beamcode").token(0);
		//mark only bottom and top plate
		if ( strTokenM == "U" || strTokenM == "O") {
			Beam bmMark = _Beam[m];
			//_Beam[m].setInformation(elToUse.number()); // TH
			
			// check if the beam has a first beamcode token that is not in the list
			String strTokenM = bmMark.name("beamcode").token(0);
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
						bmMark.addTool(mrk);

						PLine pl0(ptT2 + vecX * U(2) - csel.vecX() * U(2), ptT2,
								ptT2 + vecX * U(2) + csel.vecX() * U(2));
						PLine pl1(ptT1 + vecX * U(2) - csel.vecX() * U(2), ptT1,
								ptT1 + vecX * U(2) + csel.vecX() * U(2));
						dp.elemZone(elToUse,0,'C');
						dp.draw(pl0);
						dp.draw(pl1);
					}
				}
			}
		}// END if ( strTokenM == "U" || strTokenM == "O")	
	}//END for (int m=0; m<_Beam.length(); m++)


/*
double th1,th2,th3,th4,th5,tha;

th1 = elToUse.zone(1).dH();
th2 = elToUse.zone(2).dH();
th3 = elToUse.zone(3).dH();
th4 = elToUse.zone(4).dH();
th5 = elToUse.zone(5).dH();
tha = th1+th2+th3+th4+th5;

Point3d ptE1 = elToUse.ptOrg()+elToUse.vecZ()*(tha+20);
Point3d ptE2 = ptE1 + elToUse.vecX()*1000;



PLine pl1(ptE1,ptE2);
dp.draw(pl1);
*/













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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P`K$V"@`H`:XR/I30F(AXQ0
MP0^D,*`(W&#FFB6(W7(Z&F@8A&013$059`4`%`$L#88KZU$EU*BRQ4&@4`%`
M!0`AY%`B/H:HD9YF"0W;N*JW85^X\$$9!S4C"@84`%`!0`H%(!X&*0Q:!D3#
M#52)8Z,\XI,1(_S*1Z<C^M2M!(AQ5E"4""@`H`"`>HS3`C,?]WGVIW)L,JA!
M0`4`%`!0`4`%`%VL38*`"@!*`(Q\K56Y.Q+4E!0`C#(H0F,'*D?C5"&T"(Y!
MAL^O-6B6,IB"@!0<$'TH`MJ0P!'>L7H:BT#"@`H`*`(W'.::)9%(.A_"KB2Q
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
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`"@X.10`E`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
;!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/_9
`



#End
