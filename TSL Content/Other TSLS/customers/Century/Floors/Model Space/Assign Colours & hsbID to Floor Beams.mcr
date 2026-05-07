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
if (_bOnInsert || _bOnElementConstructed) {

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
			if (hsbid == "C") {
				arBeam[i].setColor(6); 
arBeam[i].setHsbId(53333); 
			}
			else if (hsbid == "T") {
				arBeam[i].setColor(6);
arBeam[i].setHsbId(53333);  
			}

			else if (hsbid == "LB") {
				arBeam[i].setColor(6);
arBeam[i].setHsbId(53333);  
			}
			else if (hsbid == "O") {
				arBeam[i].setColor(32);
arBeam[i].setHsbId(4101);  
			}
			else if (hsbid == "PCJ") {
				arBeam[i].setColor(32);
arBeam[i].setHsbId(4101);  
			}
			else if (hsbid == "SHY") {
				arBeam[i].setColor(32);
arBeam[i].setHsbId(4101);  
			}
			else if (hsbid == "FJ") {
				arBeam[i].setColor(32); 
				arBeam[i].setHsbId(41147); 
			}
			else if (hsbid == "J") {
				arBeam[i].setColor(32); 
				arBeam[i].setHsbId(4101); 
			}
			else if (hsbid == "BLOCKING") {
				arBeam[i].setColor(55); 
				arBeam[i].setHsbId(53334); 
			}
			else if (hsbid == "SHEETPLY") {
				arBeam[i].setColor(2); 
				arBeam[i].setHsbId(41811); 
			}
		}
  }
 // eraseInstance();
  return;
}






#End
#BeginThumbnail





#End
