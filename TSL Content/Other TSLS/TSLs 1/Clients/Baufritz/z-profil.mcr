#Version 7
#BeginDescription
Version 1.8   26.09.2006   mn
   - Ausblattung unten 65mm Tiefe		
Version 1.7   06.09.2006   th@hsbCAD.de
   - Ausblattung unten mit 5mm Luft
Version 1.6   30.08.2006   th@hsbCAD.de
   - schräge Verbindungen sind nun auch möglich
Version 1.5   31.07.2006   th@hsbCAD.de
   - Mehrfachauswahl möglich
Version 1.4   30.11.2005   th@hsbCAD.de
   - bugFix Version11 Kompatibilität
Version 1.3   07.11.2005   th@hsbCAD.de
   - Ausblattungsbreite unten nicht abhängig von Breite Z-Profil
   - Dialog ergänzt
Geändert HJ 1.7.05 Ausfräsung unten geändert!

Version 1.2   24.05.2005   th@hsbCAD.de
   - untere Ausfräsung kann optional mit Unifräse oder Fingerfräse bearbeitet werden
Version 1.1   12.04.2005   th@hsbCAD.de
   - die Breite steht nun als veränderbarer Parameter zur Verfügung

* Version 1.0
* Date created: 14-01-2004
* Last edited: 16-01-2004
* Author: as@hsb-cad.com

**************
How to use.
**************
This TSL requires a beam and an insert point A second beam is optional.

On insert:
1. select the beam.
2. select second beam (optional).
3. select the insertpoint

The TSL creates a beamcarrier connected to the selected beam. The beamcarrier is inserted on a point which is the result of the projection of the selected insert point on the x-axis of the beam. If a second beam is available and it intersects with the metalpart. Housing is applied.

***********










#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
String arStrHouse [] = {T("Yes"),T("No")};
int arNHouse [] = {0,1};
PropString pStrHouse(0,arStrHouse,T("Apply housing on top"),0);
PropString pStrHouseBot(1,arStrHouse,T("Apply housing bottom"),1);
PropDouble dWidth(0,U(85), T("Width"));
int nHouse0 = arNHouse[arStrHouse.find(pStrHouseBot,0)];
int nHouse = arNHouse[arStrHouse.find(pStrHouse,0)];

// Extra margin for housing
double dHouseMargin = U(5);

// Dimensions of the horizontal metalpart-parts on top and bottom.
double dHMpHor = U(10);
double dLMpHor = U(65);
double dWMpHor = dWidth;
// Dimensions of the vertical metalpart.
double dHMpVer = U(215);
double dLMpVer = U(10);
double dWMpVer = dWidth;

if(_bOnInsert){

	showDialog();
  	PrEntity ssE(T("Select male beam(s)"), Beam());
	Beam ssBeams[0];
  	if (ssE.go()) {
		ssBeams= ssE.beamSet();
  		reportMessage ("\nNumber of beams selected: " + ssBeams.length());
  	}
	Beam bmFemale = getBeam(T("Select female beam"));		
	
	
	// set TSL Props
	TslInst tsl;
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[2];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	lstPropString.append(pStrHouse);
	lstPropString.append(pStrHouseBot);	
	lstPropDouble.append(dWidth);

	lstBeams[1] = bmFemale;
	int nInvalid;
	for(int i = 0; i < ssBeams.length(); i++)
	{
		/*if (!ssBeams[i].vecX().isPerpendicularTo(bmFemale.vecX()))
		{
			nInvalid++;
			
			continue;	
		}*/
		lstBeams[0] = ssBeams[i];
		tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
			lstPropInt, lstPropDouble, lstPropString ); // create new instance			
	}
	
	/*if (nInvalid == 1)
		reportMessage("\n" + nInvalid + " " + T("connection is invalid. Selected beams are not perpendicular."));
	else if (nInvalid > 1)	
		reportMessage("\n" + nInvalid + " " + T("connections are invalid. Selected beams are not perpendicular."));*/
	
	eraseInstance();
	return;
}




// Cut beam0
Cut ct(_Pt0-dLMpVer*_Z1,_Z1);
_Beam0.addTool(ct,1);

// *
// Define metalpart
// Find points on the top and bottom of the metalpart. Use _Pt0 as base.
Point3d ptTopMp = _Pt0+(_H0*0.5+dHMpHor*nHouse)*_Z0;
Point3d ptBotMp = ptTopMp-dHMpVer*_Z0;

// Metalpart is built in three steps.
// The horizontal one on top.

MetalPart mp1(ptTopMp, _Z1, _X1, _Z0, dLMpHor, dWMpHor, dHMpHor, 1, 0, -1);
//Cut ctMp1(ptTopMp+(dLMpHor*0.5-dLMpVer)*_X0,_Z0.rotateBy(10,_X1));
//mp1.addTool(ctMp1);
// The vertical part.
MetalPart mp2(ptBotMp,_Z1,_X1,_Z0,dLMpVer,dWMpVer,dHMpVer,-1,0,1);
// And the horizontal part on the bottom of the beam.
MetalPart mp3(ptBotMp,_Z1,_X1,_Z0,dLMpHor,dWMpHor,dHMpHor,-1,0,1);

// Apply housing from vZ0 direction. 
	if( nHouse0 == 0){
		House hs(ptBotMp+dHouseMargin*_Z1,_Z1,_X1,_Z0,dLMpHor+dHouseMargin + U(5),dWMpHor,dHMpHor,-1,0,1);
		hs.setEndType(_kFemaleSide);
		hs.setRoundType(_kReliefSmall);
		_Beam0.addTool(hs);
	}
	else{
		ptBotMp.vis(2);
		BeamCut bc(ptBotMp + _Z0 * dHMpHor, _X1, _Z1, _Z0, _H0, dLMpHor  + U(5), _W0 * 2, 0,-1,-1);//dWMpHor - dLMpVer
		_Beam0.addTool(bc);		
		
	}
	

// Define points for calculation of possible intersection of beam and metalpart.
Point3d ptBmTop = _Beam1.ptCen()+_W1*0.5*_Z0;
Point3d ptTopMpLow = ptTopMp-dHMpHor*_Z0;
// Check if beam needs to be 'housed' If beam metalpart and beam intersect. apply housing.
if( nHouse == 0){
  // Housing must be applied from the -vZ0 direction.
  House hs1(ptTopMp-dHouseMargin*_Z1,_Z1,_X1,-_Z0,dLMpHor+dHouseMargin,dWMpHor,dHMpHor,1,0,1);
  hs1.setEndType(_kFemaleSide);
  hs1.setRoundType(_kReliefSmall);
  _Beam1.addTool(hs1);
}

model(T("Z-profil"));//Artikelnummer
dxaout("HSBDESC2",T("Z-profil"));//Bezeichnung
material(T("Alu"));






// Automatic recorded v1.1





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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P""@`H`<&!7:XW+^H^E`#)(
MMHW(=R>O<?6@"*@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@"S%:,W,GRCT[TK@6T1(QA%Q[]S2N586D`M`!0`4`%`
M!0`4`%`!0`4`)0!0JR0H`*`%5BIRIP:`!HUDY3"/Z=C]/2@"%@5)##!':@!*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`FBMGD
MY/RKZF@"Y%"D7W1SZGK4W'8?2&%`"T`)0`M`!0`4`%`!0`4`)0`4`%`%"K)"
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
J`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`E7YX'+<E<8]J`(:`"@`/_9
`


#End
