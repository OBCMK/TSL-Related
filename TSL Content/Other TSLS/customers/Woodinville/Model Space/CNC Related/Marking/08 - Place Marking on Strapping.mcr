#Version 7
#BeginDescription
Select all the Walls and it will place a marking on all the Blocking Pieces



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
Unit(4,"inch");




Display dp(1);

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
}
	for (int iElement=0;iElement<_Element.length();iElement++){
  		Element el  = _Element[iElement];
  		CoordSys csBeam = el.zone(1).coordSys();
  		Plane planeBeam(csBeam.ptOrg(),csBeam.vecZ());
  		Beam arBeam[] = el.beam();
  		for (int i=0; i<arBeam.length(); i++) {
			String hsbid = arBeam[i].name("hsbid");
			if (hsbid=="112211"){
				Point3d pta = arBeam[i].ptCen()+arBeam[i].vecX()*arBeam[i].dL()/2;
				Point3d ptb = arBeam[i].ptCen()-arBeam[i].vecX()*arBeam[i].dL()/2;
				PLine plab(pta,ptb);
				dp.draw(plab);
				ElemMarker  elMark(1,plab,1);
				el.addTool(elMark);

			}
		if (hsbid=="78008"){
				Point3d pta = arBeam[i].ptCen()+arBeam[i].vecX()*arBeam[i].dL()/2;
				Point3d ptb = arBeam[i].ptCen()-arBeam[i].vecX()*arBeam[i].dL()/2;
				PLine plab(pta,ptb);
				dp.draw(plab);
				ElemMarker  elMark(1,plab,1);
				el.addTool(elMark);

			}
		if (hsbid=="78009"){
				Point3d pta = arBeam[i].ptCen()+arBeam[i].vecX()*arBeam[i].dL()/2;
				Point3d ptb = arBeam[i].ptCen()-arBeam[i].vecX()*arBeam[i].dL()/2;
				PLine plab(pta,ptb);
				dp.draw(plab);
				ElemMarker  elMark(1,plab,1);
				el.addTool(elMark);

			}
		}
	}





#End
#BeginThumbnail




#End
