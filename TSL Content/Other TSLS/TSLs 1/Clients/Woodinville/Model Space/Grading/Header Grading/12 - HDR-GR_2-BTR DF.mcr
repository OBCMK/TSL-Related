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

	if (strId == "77"&& strBCode== "F") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="78" && strBCode== "F") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="70" && strBCode== "F") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="71" && strBCode== "F") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }

	if (strId =="77" && strBCode== "G") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="78" && strBCode== "G") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="70" && strBCode== "G") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="71" && strBCode== "G") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }

	if (strId =="77" && strBCode== "H") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="78" && strBCode== "H") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="70" && strBCode== "H") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="71" && strBCode== "H") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }

	if (strId =="77" && strBCode== "I") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="78" && strBCode== "I") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="70" && strBCode== "I") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="71" && strBCode== "I") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }

	if (strId =="77" && strBCode== "J") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="78" && strBCode== "J") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="70" && strBCode== "J") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="71" && strBCode== "J") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }

	if (strId =="77" && strBCode== "GG") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="78" && strBCode== "GG") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="70" && strBCode== "GG") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="71" && strBCode== "GG") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }

	if (strId =="77" && strBCode== "HH") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="78" && strBCode== "HH") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="70" && strBCode== "HH") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="71" && strBCode== "HH") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }

	if (strId =="77" && strBCode== "II") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="78" && strBCode== "II") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="70" && strBCode== "II") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="71" && strBCode== "II") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }

	if (strId =="77" && strBCode== "JJ") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="78" && strBCode== "JJ") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="70" && strBCode== "JJ") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF"); }
	if (strId =="71" && strBCode== "JJ") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR DF");
 }
	if (strId == "77"&& strBCode== "B") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR KD"); }
	if (strId =="78" && strBCode== "B") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR KD"); }
	if (strId =="70" && strBCode== "B") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR KD"); }
	if (strId =="71" && strBCode== "B") {arBeam[b].setColor(9);arBeam[b].setGrade("2/BTR KD"); }

	if (strId == "77"&& strBCode== "BB") {arBeam[b].setColor(9);arBeam[b].setGrade("STD/BTR KD"); }
	if (strId =="78" && strBCode== "BB") {arBeam[b].setColor(9);arBeam[b].setGrade("STD/BTR KD"); }
	if (strId =="70" && strBCode== "BB") {arBeam[b].setColor(9);arBeam[b].setGrade("STD/BTR KD"); }
	if (strId =="71" && strBCode== "BB") {arBeam[b].setColor(9);arBeam[b].setGrade("STD/BTR KD"); }
	
	//FILLER PIECES COMMON TO ALL TSL
	if (strId =="77" && strBCode== "ZZ") {arBeam[b].setColor(5);arBeam[b].setGrade("7/16 OSB FILLER"); }
	if (strId =="78" && strBCode== "ZZ") {arBeam[b].setColor(5);arBeam[b].setGrade("7/16 OSB FILLER"); }
	if (strId =="70" && strBCode== "ZZ") {arBeam[b].setColor(5);arBeam[b].setGrade("7/16 OSB FILLER"); }
	if (strId =="71" && strBCode== "ZZ") {arBeam[b].setColor(5);arBeam[b].setGrade("7/16 OSB FILLER"); }
	if (strId =="77" && strBCode== "YY") {arBeam[b].setColor(5);arBeam[b].setGrade("1/2 CDX FILLER"); }
	if (strId =="78" && strBCode== "YY") {arBeam[b].setColor(5);arBeam[b].setGrade("1/2 CDX FILLER"); }
	if (strId =="70" && strBCode== "YY") {arBeam[b].setColor(5);arBeam[b].setGrade("1/2 CDX FILLER"); }
	if (strId =="71" && strBCode== "YY") {arBeam[b].setColor(5);arBeam[b].setGrade("1/2 CDX FILLER"); }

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
