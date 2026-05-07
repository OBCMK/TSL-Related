#Version 7
#BeginDescription
Select the elements and the Very Top plate shall turn Green.
The Very Top Plate will Also change to hsbID - 75000 and be called Double Top in the BOM.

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
			String hsbid = arBeam[i].beamCode().token(0);
			if (hsbid == "X") {
				arBeam[i].setColor(32); 
			}
			else if (hsbid == "E") {
				arBeam[i].setColor(3); 
			}
			else if (hsbid == "B") {
				arBeam[i].setColor(2); 
			}
			else if (hsbid == "A") {
				arBeam[i].setColor(3); 
				arBeam[i].setHsbId(75000); 

			}
		}
  }
  eraseInstance();
  return;
}



#End
#BeginThumbnail


#End
