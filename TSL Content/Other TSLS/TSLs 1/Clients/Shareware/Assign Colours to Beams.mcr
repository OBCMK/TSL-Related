#Version 7
#BeginDescription
Select the elements and the Very Top plate shall turn Green

MK:24-9-04: TSL to change the colour of Any Beam based upon its BeamCODE.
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
if (_bOnInsert) {

	PrEntity ssE("\nSelect a set of elements",Element());
  	if (ssE.go()) { 
		Entity ents[0];
    		ents = ssE.set(); 
    		for (int i=0; i<ents.length(); i++) {
			 Element el = (Element)ents[i]; 
			 _Element.append(el); 
		}
	}
	for (int iElement=0;iElement<_Element.length();iElement++){
  		Element el  = _Element[iElement];
  		CoordSys csBeam = el.zone(1).coordSys();
  		Plane planeBeam(csBeam.ptOrg(),csBeam.vecZ());
  		Beam arBeam[] = el.beam();

		for (int i=0; i < arBeam.length(); i++) {
			String hsbcode = arBeam[i].beamCode().token(0);
			String hsbid = arBeam[i].name("hsbid");

			if (hsbcode == "X") {
				arBeam[i].setColor(32); 
			}
			else if (hsbcode == "A") {
				arBeam[i].setColor(3); 
			}
			else if (hsbid == "2023"){
				arBeam[i].setColor(7); }
			}
 	 }
  eraseInstance();
  return;
}

#End
#BeginThumbnail



#End
