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
			

if (hsbid == "A"){arBeam[i].setColor(1);arBeam[i].setHsbId(75000);}
if (hsbid == "B"){arBeam[i].setColor(51);arBeam[i].setHsbId(75000);}
if (hsbid == "C"){arBeam[i].setColor(5);arBeam[i].setHsbId(75002);}
if (hsbid == "D"){arBeam[i].setColor(5);arBeam[i].setHsbId(75001);}
//Below this line aresetting the hsbID for the headers
if (hsbid == "2X6HEADER"){arBeam[i].setColor(6);arBeam[i].setHsbId(76000);}
if (hsbid == "2X8HEADER"){arBeam[i].setColor(6);arBeam[i].setHsbId(76001);}
if (hsbid == "2X10HEADER"){arBeam[i].setColor(6);arBeam[i].setHsbId(76002);}
if (hsbid == "2X12HEADER"){arBeam[i].setColor(6);arBeam[i].setHsbId(76003);}
if (hsbid == "2X10LVL"){arBeam[i].setColor(6);arBeam[i].setHsbId(76004);}
if (hsbid == "2X12LVL"){arBeam[i].setColor(6);arBeam[i].setHsbId(76005);}
			}
		}
}








#End
#BeginThumbnail

#End
