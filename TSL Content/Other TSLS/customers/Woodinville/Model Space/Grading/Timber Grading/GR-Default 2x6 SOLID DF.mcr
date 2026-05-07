#Version 7
#BeginDescription
2x6 lumber grades #2 & BTR KD FIR lumber for plates and studs





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
PropString TM(0,T("xxxx"),T("Enter Grade for 3X Material"));
PropString FM(1,T("xxxxxxxxxxxxxx"),T("Enter Grade for 4X Material"));
if (_bOnInsert) {
	
	_Element.append(getElement());
	_Pt0 = _Element[0].ptOrg();
	return;
}

if (_Element.length()==0) {
  eraseInstance();
  return;
}

Element el  = _Element[0];
if (!el.bIsValid()) return;

CoordSys csEl= el.zone(1).coordSys();

if (_bOnRecalc || _bOnElementConstructed) {

  Plane planeBeam(csEl.ptOrg(),csEl.vecZ());
  Beam arBeam[] = el.beam();

  for (int i=0; i < arBeam.length(); i++) {
	String strId = arBeam[i].hsbId();
	String strBCode = arBeam[i].beamCode().token(0);


if (strId ==""){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//THIS WILL APPLY TO ALL TIMBERS WHOSE ID IS NOT SET BELOW   
if (strId =="78006")		{arBeam[i].setGrade(TM);arBeam[i].setColor(5);}//Shear Stud
if (strId =="78007")		{arBeam[i].setGrade(FM);arBeam[i].setColor(5);}//Shear Stud
if (strId =="32"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//BOTTOM PLATE
if (strId =="4"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//TOP PLATE
if (strId =="75000"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(227);}//Double TOP PLATE
if (strId =="4" && strBCode == "A"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(227);arBeam[i].setHsbId(75000);}//Double TOP PLATE
if (strId =="18"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//END OF PANEL SIDE 1
if (strId =="24"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//END OF PANEL SIDE 2
if (strId =="114"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//STUDS IN PANEL
if (strId =="3"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//TOP PLATE ANGLED WALL SIDE1
if (strId =="5"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//TOP PLATE ANGLED WALL SIDE 2
if (strId =="94"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//SILL
if (strId =="83"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR SILL
if (strId =="86"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR SILL
if (strId =="73"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//JACK
if (strId =="74"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//JACK
if (strId =="79"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//JACK
if (strId =="80"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//JACK
if (strId =="95"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//SILL CRIPPLE
if (strId =="96"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//SILL CRIPPLE
if (strId =="99"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//SILL CRIPPLE
if (strId =="130"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//JACK
if (strId =="105"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="214"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="84"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="85"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="88"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="90"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="66"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="67"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="68"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="69"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="12"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//BLOCKING
if (strId =="412")		{arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//BLOCKING DN
if (strId =="413")		{arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//BLOCKING Up
if (strId =="2023")		{arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//Ladder
if (strId =="112211")		{arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//Strapping
if (strId =="81"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING STUD
if (strId =="82"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING STUD
if (strId =="75"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING STUD
if (strId =="76"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING STUD
if (strId =="131"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING STUD
if (strId =="133"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING STUD
if (strId =="30"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING STUD
if (strId =="25"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING STUD
if (strId =="26"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING STUD
if (strId =="75"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING STUD
if (strId =="76"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING STUD
if (strId =="78000"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//Shear Stud
if (strId =="78005"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//Shear Stud
if (strId =="78001"){arBeam[i].setGrade("CDX");arBeam[i].setColor(5);}//shear stud filler
if (strId =="93"){arBeam[i].setGrade("CDX");arBeam[i].setColor(5);}//shear stud filler
if (strId =="87"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR SILL
if (strId =="89"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="97"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//SILL CRIPPLE
if (strId =="98"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//SILL CRIPPLE
if (strId =="117"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//STUDS IN PANEL
if (strId =="128"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//STUDS IN PANEL
if (strId =="138"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING
if (strId =="139"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//KING 
if (strId =="10002"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE
if (strId =="10003"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//HDR CRIPPLE

if (strId =="78002"){arBeam[i].setGrade("#2 & BTR KD FIR");arBeam[i].setColor(5);}//"L" stud

String strModule = arBeam[i].name("Module");
if (strModule !="") {arBeam[i].setColor(2);}
 }
}

Display dp(-1);
dp.dimStyle("Gradetsl");
String str = scriptName();
Point3d pt = _Pt0;
Vector3d vecRead = csEl.vecX();
Vector3d vecUp = csEl.vecZ();
dp.draw(str, pt, vecRead, - vecUp, 4,-55);
//dp.draw(str,_Pt0,- csEl.vecX(), csEl.vecZ(),0,3);

assignToElementGroup(el,TRUE,5,'I');




#End
#BeginThumbnail





#End
