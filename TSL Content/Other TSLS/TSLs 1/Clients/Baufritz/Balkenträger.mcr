#Version 6
#BeginDescription
* Version 1.1
* Date created: 13-01-2004
* Last edited: 16-01-2004
* Author: as@hsb-cad.com

**************
How to use.
**************
This TSL requires a beam and an insert point

On insert:
1. select the beam.
2. select the insertpoint

The TSL creates a beamcarrier connected to the selected beam. The beamcarrier is inserted on a point which is the result of the projection of the selected insert point on the x-axis of the beam. The beam is stretched to that point or cut on that point.

Properties:

- Side: The property "Side" allows the user to drill the from the left or righthand side of the beam.
***********









#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
double offset = U(2,"mm");

String arStrSide [] = {T("Right"),T("Left")};
int arNSide [] = {1,-1};
PropString pStrSide(0,arStrSide,T("Side"),0);
int nSide = arNSide[arStrSide.find(pStrSide,0)];

if (_bOnInsert) {
  _Beam.append(getBeam(T("Select a beam")));
  _Pt0 = getPoint(T("Select insertion point"));

  return;
}

// Check if the beam is available. If not return and delete TSL.
if (!_Beam0.bIsValid()) { eraseInstance(); return; }
Beam bm = _Beam0;
Point3d ptInsert = _Pt0;

// Cut beam after insertion point.
Cut ct1(ptInsert,_X0);
bm.addTool(ct1,1);

// ***
// Define the metalparts
// I defined four metalparts. One on the top of the _Beam0 (beam which was selected on insert),
// one on top of the beam the metalpart is connecting to, 
// one inside the beam and
// one between the two beams.
// ***

// *
// Dimensions of metalparts (mp's)
// *
// Dimensions for front top mp. 
double dWFT = U(120);
double dLFT = U(120);
double dHFT = U(25);
// Dimensions for back top mp (the one with the drill in it.)
double dWBT = U(120);
double dLBT = U(70);
double dHBT = U(25);
// Dimensions for front mp (the one with the drills in it.) 
double dWF = U(8);
double dLF = U(120);
double dHF = U(260);
// Dimensions for the back mp
double dWB = U(120);
double dLB = U(8);
double dHB = U(260);
//Dimensions for slot
double dSlW = U(10);
double dSlL = U(135);
double dSlH = U(270);
//Dimensions for houses
double dHsW = U(125);
double dHsL = U(10);

// *
// Determine ptOrg for each mp
// *
// Base point from where all the other points are calculated
Point3d ptTopCBm = ptInsert + _H0/2*_Z0;
// ptOrg for top metalparts.
Point3d ptOrgTop = ptTopCBm - dHFT/2*_Z0;
// ptOrg for bottom metalparts (the one with the drills in it
// and the one between the beams.)
Point3d ptOrgBottom = ptTopCBm -dHF/2*_Z0;

// *
// Create metalpart
// *
// Metalpart on top-front side of the beam. 
MetalPart mpFT(ptOrgTop, _X0, _Y0, _Z0, dLFT, dWFT, dHFT, -1, 0, 0);
// Metalpart on top of the beam the metalpart is connecting to.
MetalPart mpBT(ptOrgTop, _X0, _Y0, _Z0, dLBT, dWBT, dHBT, 1, 0, 0);
// Metalpart inside the beam.
MetalPart mpF(ptOrgBottom, _X0, _Y0, _Z0, dLF, dWF, dHF, -1, 0, 0);
// Metalpart between the two beams.
MetalPart mpB(ptOrgBottom, _X0, _Y0, _Z0, dLB, dWB, dHB, -1, 0, 0);

// *
// Apply drilling on metalpart.
// *
Drill drBT(ptTopCBm + U(42)*_X0, -_Z0, dHBT, U(11)*0.5);
mpBT.addTool(drBT);

Point3d ptsDrF[0];
ptsDrF.append(ptOrgBottom-U(101)*_X0-(dHF/2-U(200))*_Z0);
ptsDrF.append(ptOrgBottom-U(89)*_X0-(dHF/2-U(140))*_Z0);
ptsDrF.append(ptOrgBottom-U(101)*_X0-(dHF/2-U(80))*_Z0);
ptsDrF.append(ptOrgBottom-U(89)*_X0-(dHF/2-U(20))*_Z0);
for (int i=0; i<ptsDrF.length(); i++){
  Drill drF(ptsDrF[i]-dWF/2*_Y0,ptsDrF[i]+dWF/2*_Y0,U(13)*0.5);
  mpF.addTool(drF);
  Drill drBm(ptsDrF[i]-offset*_X0-_W0/2*_Y0*nSide, ptsDrF[i]-offset*_X0+(_W0/2-U(20))*_Y0*nSide,U(12)*0.5);
  bm.addTool(drBm);
}

// ***
// End of defining the metalparts.
// ***

// ***
// Add tools to beam
//
// The metalpart needs to fit in the beam, so tools need to be added. 
// ***

// Define a slot. The slot must be applied from the top of the element. 
// That explains the -_Z0; This is the direction from where the chain-saw enters the beam.
Slot sl(ptOrgBottom, _X0, _Y0, -_Z0, dSlL, dSlW, dSlH, -1, 0, 0);
bm.addTool(sl);
// Define a house. The house must also be applied from the top of the element (-_Z0).
// setEndType is used to declare what kind of housing must be applied.
// setRoundType declares how toact in the corners of the housing.
House hFT(ptOrgTop, _X0, _Y0, -_Z0, dSlL, dHsW, dHFT, -1, 0, 0);
hFT.setEndType(_kFemaleSide);
hFT.setRoundType(_kRelief);
bm.addTool(hFT);
// This house is also applied form the top (-_Z0).
House hFT2(ptTopCBm, _X0, _Y0, -_Z0, dSlL, U(40), U(10)+dHFT, -1, 0, 1);
hFT2.setEndType(_kFemaleSide);
hFT2.setRoundType(_kReliefSmall);
bm.addTool(hFT2);
// This house is applied form the end of the beam (-_X0).
House hB(ptOrgBottom, _Z0, _Y0, -_X0, dSlH, dHsW, dHsL, 0, 0, 1);
hB.setEndType(_kFemaleEnd);
hB.setRoundType(_kReliefSmall);
bm.addTool(hB);
// This house is also applied form the end of the beam (-_X0).
House hB2(ptOrgBottom, _Z0, _Y0, -_X0, dSlH, U(40), U(10)+dLB, 0, 0, 1);
hB2.setEndType(_kFemaleEnd);
hB2.setRoundType(_kReliefSmall);
bm.addTool(hB2);
// ***
// End add tools tobeam.
// ***


double dDL = U(130);
if(_W0 == U(180)){
  dDL = U(150);
}
model(T("Balkenträger"));//Artikelnummer
dxaout("HSBDESC2",T("Balkenträger"));//Bezeichnung
material(T("Stahl, verzinkt"));
Hardware( T("Dübel"), T("Stabdübel"), T("Stabdübel"), dDL, U(12), 4, T("Stahl, verzinkt"), "Werk");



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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"*MC<*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@!"H/4"E9":3&F,=B12Y43R(:8V'H?I4\K)<&-(
M(ZC%23:PE`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0!8K8W"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$*`]O
MRI<J8G%,88O0_G4\I+@(8V';/TI<K)<&,J20H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`L5L;A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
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
'`!0`4`#_V0%`
`

#End
