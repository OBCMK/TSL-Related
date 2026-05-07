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
if (_bOnInsert || _bOnRecalc || _bOnElementConstructed) {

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
			

if (hsbid == "J"){
	arBeam[i].setColor(6); //sets the colur of the beam
	arBeam[i].setExtrProfile("A312");//set the profile of to be assigned
	arBeam[i].transformBy(Vector3d(0,0,0));//move the beam on its axis to trigger a regen to allowyou to view it.
							}
			}
		}
}







#End
#BeginThumbnail

#End
