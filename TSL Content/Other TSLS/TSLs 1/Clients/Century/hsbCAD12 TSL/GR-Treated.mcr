#Version 7
#BeginDescription
Grading of all Timbers set to Treated




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents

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
	String strBCode = arBeam[i].beamCode().token(0);


if (strBCode =="")						{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="A")					{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="2x219x44_C16")		{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="2x219x44_C24")		{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="3x140x38_C16")		{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="3x140x38_C24")		{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="3x219x44_C16")		{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="3x219x44_C24")		{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="220x90_Kerto-S")		{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="219x72_C16")		{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="219x72_C24")		{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="Vent")					{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
if (strBCode =="S")					{arBeam[i].setGrade("Treated");arBeam[i].setColor(56);arBeam[i].setSubLabel2("Manufactured Element");}//Shear Stud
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
dp.draw(str, pt, vecRead, - vecUp, 4,-4);
//dp.draw(str,_Pt0,- csEl.vecX(), csEl.vecZ(),0,3);

assignToElementGroup(el,TRUE,5,'I');




#End
#BeginThumbnail





#End
