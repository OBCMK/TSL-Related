#Version 8
#BeginDescription




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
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
				arBeam[i].setColor(41); 
				arBeam[i].setHsbId(53333);
				arBeam[i].setGrade("White"); 
				arBeam[i].setSubLabel2("Manufactured Element");
			}
			else if (hsbid == "T") {
				arBeam[i].setColor(41);
				arBeam[i].setHsbId(53333); 
				arBeam[i].setGrade("White");  
				arBeam[i].setSubLabel2("Manufactured Element");
			}
			else if (hsbid == "") {
				arBeam[i].setColor(41);
				arBeam[i].setGrade("White");  
				arBeam[i].setSubLabel2("Manufactured Element");
			}
			else if (hsbid == "E") {
				arBeam[i].setColor(41);
				arBeam[i].setHsbId(41141); 
				arBeam[i].setGrade("White"); 
				arBeam[i].setSubLabel2("Manufactured Element"); 
			}

			else if (hsbid == "LB") {
				arBeam[i].setColor(41);
				arBeam[i].setHsbId(53333);
				arBeam[i].setGrade("White");   
				arBeam[i].setSubLabel2("Manufactured Element");
			}
			else if (hsbid == "O") {
				arBeam[i].setColor(41);
				arBeam[i].setHsbId(4101);  
				arBeam[i].setGrade("White"); 
				arBeam[i].setSubLabel2("Manufactured Element");
			}
			else if (hsbid == "PCJ") {
				arBeam[i].setColor(41);
				arBeam[i].setHsbId(4101); 
				arBeam[i].setGrade("White");  
				arBeam[i].setSubLabel2("Manufactured Element");
			}
			else if (hsbid == "SHY") {
				arBeam[i].setColor(41);
				arBeam[i].setHsbId(4101);
				arBeam[i].setGrade("White"); 
				arBeam[i].setSubLabel2("Manufactured Element");  
			}
			else if (hsbid == "FJ") {
				arBeam[i].setColor(2); 
				arBeam[i].setHsbId(41147); 
				arBeam[i].setGrade("Glulam"); 
				arBeam[i].setSubLabel2("Manufactured Element");
				arBeam[i].setName("SMTS Glulam");
			}
			else if (hsbid == "J") {
				arBeam[i].setColor(41); 
				arBeam[i].setHsbId(4101); 
				arBeam[i].setGrade("White");
				arBeam[i].setSubLabel2("Manufactured Element"); 
			}
			else if (hsbid == "BLOCKING") {
				arBeam[i].setColor(41); 
				arBeam[i].setHsbId(53334);
				arBeam[i].setGrade("White"); 
				arBeam[i].setSubLabel2("Manufactured Element"); 
			}
		}
  }
 // eraseInstance();
  return;
}








#End
#BeginThumbnail







#End
