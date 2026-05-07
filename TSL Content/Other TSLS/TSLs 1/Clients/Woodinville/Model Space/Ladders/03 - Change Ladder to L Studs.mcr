#Version 7
#BeginDescription
MK:22-12-04:Changed hsbID to 78002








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

Point3d ptBeam18;
Beam Beam18;
Element Elem;
CoordSys csElement;

if (_bOnInsert){

	PrEntity ssE("\nSelect a set of beams",Beam());
  	if (ssE.go()) { 
		Beam arBeams[] = ssE.beamSet(); 
    		for (int i=0; i<arBeams.length(); i++) {
			 String hsbid = arBeams[i].name("hsbid");
			 if (hsbid == "2023"){
				Elem = arBeams[i].element();
				arBeams[i].dbErase();

			}
			 if (hsbid == "12"){
				Elem = arBeams[i].element();
				arBeams[i].dbErase();
			}
			 if (hsbid == "412"){
				Elem = arBeams[i].element();
				arBeams[i].dbErase();
			}
			 if (hsbid == "413"){
				Elem = arBeams[i].element();
				arBeams[i].dbErase();
			}
			 if (hsbid == "114"){
				Elem = arBeams[i].element();
				arBeams[i].dbErase();
			}





			 if (hsbid == "18"){
				Beam18 = arBeams[i];
				ptBeam18 = arBeams[i].ptCen();
			}
			 if (hsbid == "24"){
				Beam18 = arBeams[i];
				ptBeam18 = arBeams[i].ptCen();
			}
		}

		if(Elem.bIsValid() &&  Beam18.bIsValid() ){

		                 csElement = Elem.coordSys();

						double dbSZ = Elem.dBeamWidth();
						double dbSX = Elem.dBeamHeight();


						double dbZ = Beam18 .dD(csElement.vecZ());
						double dbX = Beam18 .dD(csElement.vecX());
						double dbMove = dbZ;

						Beam bmNew1=Beam18 .dbCopy();
		
						Vector3d vcMove = csElement.vecZ()* dbZ-csElement.vecX()* dbSX;	
//						bmNew1.setD(csElement.vecX(),dbSX);
//						bmNew1.setD(csElement.vecZ(),dbSZ);
						bmNew1.transformBy(vcMove);
						bmNew1.setColor(2);	 
						bmNew1.setHsbId(78002);
                                    bmNew1.assignToElementGroup(Elem,true,0,'Z'); // assign the beam to the zone 0 of this element
//);


						String strModuleHandle = bmNew1.handle();
						bmNew1.setModule(strModuleHandle);


						Beam bmNew2=Beam18 .dbCopy();
		
						
						vcMove = csElement.vecZ()* (dbZ/2+dbSZ/2)+csElement.vecX()*(dbX/2+dbSX/2);	
						bmNew2.setD(csElement.vecX(),dbSX);
						bmNew2.setD(csElement.vecZ(),dbSZ);
						bmNew2.transformBy(vcMove);
						bmNew2.setColor(2);	 
						bmNew2.setHsbId(78002);
                                    bmNew2.assignToElementGroup(Elem,true);
						bmNew2.setModule(strModuleHandle);
bmNew2.assignToElementGroup(Elem,true,0,'Z'); // assign the beam to the zone 0 of this element

						Beam bmNew3=bmNew2 .dbCopy();
		
						
						vcMove = -csElement.vecX()*dbSX;	
						bmNew3.setD(csElement.vecX(),dbSX);
						bmNew3.setD(csElement.vecZ(),dbSZ);
						bmNew3.transformBy(vcMove);
						bmNew3.setColor(2);	 
						bmNew3.setHsbId(78002);
                                    bmNew3.assignToElementGroup(Elem,true);
						bmNew3.setModule(strModuleHandle);
bmNew3.assignToElementGroup(Elem,true,0,'Z'); // assign the beam to the zone 0 of this element

		}
	}




eraseInstance();
  return;
}







#End
#BeginThumbnail








#End
