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

Point3d ptBeam18;
Beam Beam18;
Element Elem;
CoordSys csElement;
PropDouble dDNew (0,U(5.5),"Set the Turned Stud Depth"); // new dimension 

if (_bOnInsert){
showDialog();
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
		
						//Vector3d vcMove = csElement.vecZ()* dbX-csElement.vecX();//* dbSX;	
Vector3d vcMove = csElement.vecX()-csElement.vecZ()*dbSX;	
						//bmNew1.setD(csElement.vecX(),dbSX);
						bmNew1.setD(csElement.vecX(),dDNew);
						bmNew1.transformBy(vcMove);
						bmNew1.setColor(2);	 
						bmNew1.setHsbId(78002);
                                    bmNew1.assignToElementGroup(Elem,true,0,'Z'); // assign the beam to the zone 0 of this element
//);


						String strModuleHandle = bmNew1.handle();
						bmNew1.setModule(strModuleHandle);


						Beam bmNew2=Beam18 .dbCopy();
		
						
						vcMove = -csElement.vecX()* (dbX/2+dbSX/2)-csElement.vecZ()*(dbZ/2+dbSZ/2);	
						bmNew2.setD(csElement.vecX(),dbSX);
						bmNew2.setD(csElement.vecZ(),dbSZ);
						bmNew2.transformBy(vcMove);
						bmNew2.setColor(2);	 
						bmNew2.setHsbId(78002);
                                    bmNew2.assignToElementGroup(Elem,true);
						bmNew2.setModule(strModuleHandle);
bmNew2.assignToElementGroup(Elem,true,0,'Z'); // assign the beam to the zone 0 of this element

	}
	}




eraseInstance();
  return;
}







#End
#BeginThumbnail


#End
