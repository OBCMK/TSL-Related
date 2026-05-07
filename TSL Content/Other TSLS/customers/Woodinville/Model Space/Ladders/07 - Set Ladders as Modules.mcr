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


String arHsbId[0];
arHsbId.append("2023"); 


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
	return;
 }


//if (_bOnInsert ) {

	for (int iElement=0;iElement<_Element.length();iElement++){
  		Element el  = _Element[iElement];
  		CoordSys csElement = el.zone(1).coordSys();
  		Beam arBeam[] = el.beam();
	
		double arMid[0];

		for (int iBeam=0;iBeam<arBeam.length();iBeam++){
			Beam BmStud = arBeam[iBeam];
			String hsbid = BmStud.name("hsbid");
			if (arHsbId.find(hsbid)>-1){
				Point3d ptL = BmStud.ptCen()- BmStud.dL()*csElement.vecX()/2;
				Point3d ptR = BmStud.ptCen()+ BmStud.dL()*csElement.vecX()/2;
				double xL = csElement.vecX().dotProduct(ptL-csElement.ptOrg());
				double xR = csElement.vecX().dotProduct(ptR-csElement.ptOrg());
				double xM = csElement.vecX().dotProduct(BmStud.ptCen()-csElement.ptOrg());
				
				if (arMid.find(xM)==-1){
					arMid.append(xM);
				}

				
				Body bdStud = BmStud.realBody();
				bdStud.vis(5);
				ptL.vis(1);
				ptR.vis(2);
				
	//			String strModuleHandle = bmNew1.handle();
	//					bmNew1.setModule(strModuleHandle);

			}
		}
		reportMessage(arMid.length());

		for (int iMid=0;iMid<arMid.length();iMid++){
			int OK = true;
			String strModuleHandle ="";
			double xL;
			double xR;
			Beam BmStudOK;

			for (int iBeam=0;iBeam<arBeam.length();iBeam++){
				Beam BmStud = arBeam[iBeam];
				String hsbid = BmStud.name("hsbid");
				if (arHsbId.find(hsbid)>-1){
					double xM = csElement.vecX().dotProduct(BmStud.ptCen()-csElement.ptOrg());
					if (abs(xM -arMid[iMid])< .1){
						if (OK){
							OK=false;
							strModuleHandle = BmStud.handle();
							Point3d ptL = BmStud.ptCen()- BmStud.dL()*csElement.vecX()/2;
							Point3d ptR = BmStud.ptCen()+ BmStud.dL()*csElement.vecX()/2;
							xL = csElement.vecX().dotProduct(ptL-csElement.ptOrg());
							xR = csElement.vecX().dotProduct(ptR-csElement.ptOrg());
							BmStudOK = BmStud;
						}
					}
				}
			}
			
			Beam arBeamVer[] = BmStudOK.filterBeamsPerpendicular(arBeam);

			for (int iBeam=0;iBeam<arBeamVer .length();iBeam++){
				Beam BmStud = arBeamVer [iBeam];
				double dbDX = BmStud.dD(csElement.vecX());
				Point3d ptBL =  BmStud.ptCen()- dbDX*csElement.vecX()/2;
				Point3d ptBR =  BmStud.ptCen()+ dbDX*csElement.vecX()/2;
				double	xBL = csElement.vecX().dotProduct(ptBL -csElement.ptOrg());
				double	xBR = csElement.vecX().dotProduct(ptBR -csElement.ptOrg());
				if(abs(xBL-xR)<.2){
					BmStud.setModule(strModuleHandle);
					BmStud.setColor(2);
				}
				if(abs(xBR-xL)<.2){
					BmStud.setModule(strModuleHandle);
					BmStud.setColor(2);
				}

			}

			for (int iBeam=0;iBeam<arBeam .length();iBeam++){
				Beam BmStud = arBeam[iBeam];
				double dbDL= BmStud.dL();
				Point3d ptBL =  BmStud.ptCen()- dbDL*BmStud.vecX()/2;
				Point3d ptBR =  BmStud.ptCen()+ dbDL*BmStud.vecX()/2;
				double	xBL = csElement.vecX().dotProduct(ptBL -csElement.ptOrg());
				double	xBR = csElement.vecX().dotProduct(ptBR -csElement.ptOrg());
				if((xBL>xL-.1)&&(xBR<xR+.1))   {
					BmStud.setModule(strModuleHandle);
					BmStud.setColor(2);
				}
			}

		}
 	 }
//  eraseInstance();
//}






#End
#BeginThumbnail






#End
