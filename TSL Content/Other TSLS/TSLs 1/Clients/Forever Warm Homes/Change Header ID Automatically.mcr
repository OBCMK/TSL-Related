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
//if (_bOnInsert || _bOnRecalc || _bOnElementConstructed) {



if (_bOnInsert) {
  _Element.append(getElement());
 
  return;
}

		for (int iElement=0;iElement<_Element.length();iElement++){
  		Element el  = _Element[iElement];
  		CoordSys csBeam = el.zone(1).coordSys();
  		Plane planeBeam(csBeam.ptOrg(),csBeam.vecZ());
  		Beam arBeam[] = el.beam();


/*Display dp(-1);
dp.dimStyle("20mm");
String str = "HDR Assigned";
Point3d pt = _Pt0;
Vector3d vecRead = el.vecX();
Vector3d vecUp = el.vecZ();
dp.draw(str, pt, vecRead, - vecUp, 0,0 );
assignToElementGroup(el, TRUE, -5, 'I');
*/


		for (int i=0; i < arBeam.length(); i++) {
			String hsbid = arBeam[i].beamCode().token(0);
			//if (hsbid == "") {



	if (hsbid == "") {
				arBeam[i].setColor(7);}
				
	if (hsbid == "3x140x38_C16") {
				arBeam[i].setColor(40); 
				arBeam[i].setHsbId(57004);}
	if (hsbid == "3x140x38_C24") {
				arBeam[i].setColor(40); 
				arBeam[i].setHsbId(57005);}
	if (hsbid == "2x219x44_C16") {
				arBeam[i].setColor(40); 
				arBeam[i].setHsbId(57006);}
	if (hsbid == "2x219x44_C24") {
				arBeam[i].setColor(40); 
				arBeam[i].setHsbId(57007);}
	if (hsbid == "3x219x44_C16") {
				arBeam[i].setColor(40); 
				arBeam[i].setHsbId(57008);}
	if (hsbid == "3x219x44_C24") {
				arBeam[i].setColor(40); 
				arBeam[i].setHsbId(57009);}
	if (hsbid == "160X80X16IPE") {
				arBeam[i].setColor(1); 
				arBeam[i].setHsbId(57010);}
	if (hsbid == "127X76X13UB") {
				arBeam[i].setColor(1); 
				arBeam[i].setHsbId(57011);}
	if (hsbid == "180X91X19IPE") {
				arBeam[i].setColor(1); 
				arBeam[i].setHsbId(57012);}
	if (hsbid == "200X100X23IPE") {
				arBeam[i].setColor(1); 
				arBeam[i].setHsbId(57013);}
	if (hsbid == "203X102X23UB") {
				arBeam[i].setColor(1); 
				arBeam[i].setHsbId(57014);}

	if (hsbid == "178X102X19UB") {
				arBeam[i].setColor(1); 
				arBeam[i].setHsbId(57015);}
	if (hsbid == "90x90x5SHS") {
				arBeam[i].setColor(1); 
				arBeam[i].setHsbId(57016);}
	if (hsbid == "B") {
				arBeam[i].setColor(6); 
				arBeam[i].setHsbId(60002);}
	if (hsbid == "221X44") {
				arBeam[i].setColor(1); 
				arBeam[i].setHsbId(60001);}

String strModule = arBeam[i].name("Module");
if (strModule !=""){arBeam[i].setColor(1);}

if (hsbid == "Packer1") {
				arBeam[i].setColor(6); 
arBeam[i].setHsbId(57000);}


			}
		}









#End
#BeginThumbnail








#End
