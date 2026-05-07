#Version 7
#BeginDescription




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
Unit(1,"inch");

if (_bOnInsert) {
  // gets executed only during insert
  Opening op = getOpening("Select an opening please");
  _Opening.append(op);
  _Pt0 = op.coordSys().ptOrg();
  _Element.append(op.element());
}
if (_Opening.length()==0) {
  eraseInstance();
  return;
}

Opening op = _Opening[0];
Element el = op.element();
if (!el.bIsValid()) {
 reportMessage("\nNo valid element found.");
 return;
}
CoordSys csEl = el.coordSys();
Beam arBeam[] = el.beam();
for (int b=0; b<arBeam.length(); b++) {
String strId = arBeam[b].hsbId();
String strBCode = arBeam[b].beamCode().token(0);

	if (strId == "77"&& strBCode== "O") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="78" && strBCode== "O") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="70" && strBCode== "O") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="71" && strBCode== "O") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }

	if (strId =="77" && strBCode== "P") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="78" && strBCode== "P") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="70" && strBCode== "P") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="71" && strBCode== "P") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }

	if (strId =="77" && strBCode== "Q") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="78" && strBCode== "Q") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="70" && strBCode== "Q") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="71" && strBCode== "Q") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }

	if (strId =="77" && strBCode== "R") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="78" && strBCode== "R") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="70" && strBCode== "R") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="71" && strBCode== "R") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }

	if (strId == "77"&& strBCode== "OO") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="78" && strBCode== "OO") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="70" && strBCode== "OO") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="71" && strBCode== "OO") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }

	if (strId =="77" && strBCode== "PP") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="78" && strBCode== "PP") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="70" && strBCode== "PP") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	if (strId =="71" && strBCode== "PP") {arBeam[b].setColor(5);arBeam[b].setGrade("PARALLAM COLUMN"); }
	
//FILLER PIECES COMMON TO ALL TSL
	if (strId =="77" && strBCode== "ZZ") {arBeam[b].setColor(5);arBeam[b].setGrade("7/16 OSB FILLER"); }
	if (strId =="78" && strBCode== "ZZ") {arBeam[b].setColor(5);arBeam[b].setGrade("7/16 OSB FILLER"); }
	if (strId =="70" && strBCode== "ZZ") {arBeam[b].setColor(5);arBeam[b].setGrade("7/16 OSB FILLER"); }
	if (strId =="71" && strBCode== "ZZ") {arBeam[b].setColor(5);arBeam[b].setGrade("7/16 OSB FILLER"); }
	if (strId =="77" && strBCode== "YY") {arBeam[b].setColor(5);arBeam[b].setGrade("1/2 CDX FILLER"); }
	if (strId =="78" && strBCode== "YY") {arBeam[b].setColor(5);arBeam[b].setGrade("1/2 CDX FILLER"); }
	if (strId =="70" && strBCode== "YY") {arBeam[b].setColor(5);arBeam[b].setGrade("1/2 CDX FILLER"); }
	if (strId =="71" && strBCode== "YY") {arBeam[b].setColor(5);arBeam[b].setGrade("1/2 CDX FILLER"); }

	if (strId =="77" && strBCode== "BB") {arBeam[b].setColor(5);arBeam[b].setGrade("STD/BTR KD"); }
	if (strId =="78" && strBCode== "BB") {arBeam[b].setColor(5);arBeam[b].setGrade("STD/BTR KD"); }
	if (strId =="70" && strBCode== "BB") {arBeam[b].setColor(5);arBeam[b].setGrade("STD/BTR KD"); }
	if (strId =="71" && strBCode== "BB") {arBeam[b].setColor(5);arBeam[b].setGrade("STD/BTR KD"); }

	if (strId =="77" && strBCode== "B") {arBeam[b].setColor(5);arBeam[b].setGrade("2/BTR KD"); }
	if (strId =="78" && strBCode== "B") {arBeam[b].setColor(5);arBeam[b].setGrade("2/BTR KD"); }
	if (strId =="70" && strBCode== "B") {arBeam[b].setColor(5);arBeam[b].setGrade("2/BTR KD"); }
	if (strId =="71" && strBCode== "B") {arBeam[b].setColor(5);arBeam[b].setGrade("2/BTR KD"); 

	

}
Display dp(-1);
dp.dimStyle("Gradetsl");
String str = scriptName();
Point3d pt = _Pt0;
Vector3d vecRead = csEl.vecX();
Vector3d vecUp = csEl.vecZ();
dp.draw(str, pt, vecRead, - vecUp, 0,-5 );
//dp.draw(str,_Pt0,- csEl.vecX(), csEl.vecZ(),0,3);

assignToElementGroup(el,TRUE,1,'I');


#End
#BeginThumbnail


#End
