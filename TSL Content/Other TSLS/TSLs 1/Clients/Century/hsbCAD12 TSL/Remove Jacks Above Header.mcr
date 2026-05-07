#Version 7
#BeginDescription
By applying this TSL to any opening whose header is flush to the top of the opening, it will automatically delete any HDR Cripple.

Once attached, it will automatically remove these timbers upon generation. If you wish to delete the TSL you must delete the TEXT "CALHEADER" from the plan of the Frame.

This removes timbers with hsbID of 66, 67, 68, 69 and 214.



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

	
if (strId == "214") {arBeam[b].dbErase(); }
if (strId == "66") {arBeam[b].dbErase(); }
if (strId == "67") {arBeam[b].dbErase(); }
if (strId == "68") {arBeam[b].dbErase(); }
if (strId == "69") {arBeam[b].dbErase(); }
}
Display dp(-1);
dp.dimStyle("20mm");
String str = "Jacks over Beam Removed";
Point3d pt = _Pt0;
Vector3d vecRead = csEl.vecX();
Vector3d vecUp = csEl.vecZ();
dp.draw(str, pt, vecRead, - vecUp, 0,-5 );
//dp.draw(str,_Pt0,- csEl.vecX(), csEl.vecZ(),0,3);

assignToElementGroup(el,TRUE,-5,'I');




#End
#BeginThumbnail



#End
