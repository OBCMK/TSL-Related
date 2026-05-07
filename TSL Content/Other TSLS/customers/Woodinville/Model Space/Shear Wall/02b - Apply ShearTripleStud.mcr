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
arHsbId.append("114"); 

double dbSZ = 1.5;
double dbSX = 3.5;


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

if (_bOnInsert || _bOnElementConstructed || _bOnRecalc ) {

	for (int iElement=0;iElement<_Element.length();iElement++){
  		Element el  = _Element[iElement];
  		CoordSys csElement = el.zone(1).coordSys();
  		Beam arBeam[] = el.beam();
            Sheet arSheet[]=el.sheet();
		double arXpos[0];

  		for (int iSheet=0; iSheet<arSheet.length(); iSheet++) {
			
  			Sheet sh = arSheet[iSheet];

   			PLine plEnv = sh.plEnvelope();
    			Point3d ptEnv[] = plEnv.vertexPoints(1);

    			double XMin=0;

    			for (int j=0;j<ptEnv.length();j++){
				double Xtemp = csElement.vecX().dotProduct(ptEnv[j]-csElement.ptOrg());
				if(j==0 || Xtemp<XMin){
					XMin = Xtemp;
				}    	
    			}
			if(arXpos.find(XMin)==-1){
				arXpos.append(XMin);
			}
		}
		
		for (int iBeam=0;iBeam<arBeam.length();iBeam++){
			Beam BmStud = arBeam[iBeam];
			String hsbid = BmStud.name("hsbid");
			if (arHsbId.find(hsbid)>-1){
				Point3d ptL = BmStud.ptCen()- BmStud.dD(csElement.vecX())*csElement.vecX()/2;
				Point3d ptR = BmStud.ptCen()+ BmStud.dD(csElement.vecX())*csElement.vecX()/2;
				double xL = csElement.vecX().dotProduct(ptL-csElement.ptOrg());
				double xR = csElement.vecX().dotProduct(ptR-csElement.ptOrg());

				ptL.vis(1);
				ptR.vis(2);
				
				for (int iXPos=0;iXPos<arXpos.length();iXPos++){
					if((xL<arXpos[iXPos])&&(arXpos[iXPos]<xR)) {
						BmStud.setColor(1);
						double dbZ = BmStud.dD(csElement.vecZ());
						double dbX = BmStud.dD(csElement.vecX());
						double dbMove = 0;

						Beam bmNew1=BmStud.dbCopy();
						String strModuleHandle = bmNew1.handle();

		
						Vector3d vcMove = csElement.vecZ()* dbMove;	
						bmNew1.transformBy(vcMove);
						bmNew1.setColor(2);	 
						bmNew1.setHsbId(78005);
						bmNew1.setModule(strModuleHandle);
bmNew1.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element
						dbMove = dbMove -dbX;

						Beam bmNew2=BmStud.dbCopy();		
						vcMove =csElement.vecX()* dbMove;	
						bmNew2.transformBy(vcMove);
						bmNew2.setColor(2);	 
						bmNew2.setHsbId(78005);
						bmNew2.setModule(strModuleHandle);
						bmNew2.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element
						

						Beam bmNew3=BmStud.dbCopy();		
						vcMove =-csElement.vecX()* dbMove;	

						bmNew3.transformBy(vcMove);
						bmNew3.setColor(2);	 
						bmNew3.setHsbId(78005);
						bmNew3.setModule(strModuleHandle);
						bmNew3.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element
						double dbRest = dbZ-dbSZ*2;
Display dp(-1);
dp.dimStyle("Sheartsl");
String str = "WS";//scriptName();
Point3d pt = _Pt0;
Vector3d vecRead =-csElement.vecX();
Vector3d vecUp = csElement.vecZ();
//dp.draw(str, pt, vecRead, - vecUp, 0,-8 );
dp.draw(str,ptR,_XW,_YW,0,0);//-csElement.vecX(), csElement.vecZ(),0,3);
//dp.draw(str,_Pt0,- csElement.vecX(), csElement.vecZ(),0,3);
assignToElementGroup(el,TRUE,5,'I');
						
						/*if(dbRest>dbX){
					             dbRest = dbZ-dbSZ*3;

							Beam bmNew3=bmNew2.dbCopy();
							bmNew3.setD(csElement.vecZ(),dbRest);
							vcMove = -csElement.vecZ()*((dbSZ+dbRest)/2);
							bmNew3.transformBy(vcMove);
							bmNew3.setColor(2);	 
							bmNew3.setHsbId(78001);
							bmNew3.setMaterial("Filler");
							bmNew3.setModule(strModuleHandle);
bmNew3.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element

							Beam bmNew4=bmNew2.dbCopy();
							vcMove = -csElement.vecZ()*(dbSZ+dbRest);
							bmNew4.transformBy(vcMove);
							bmNew4.setColor(2);	 
							bmNew4.setHsbId(78000);
							bmNew4.setModule(strModuleHandle);
						}
						else {

							Beam bmNew3=bmNew2.dbCopy();
							bmNew3.setD(csElement.vecZ(),dbRest);
							vcMove = -csElement.vecZ()*((dbSZ+dbRest)/2);
							bmNew3.transformBy(vcMove);
							bmNew3.setColor(2);	 
							bmNew3.setHsbId(78001);
							bmNew3.setMaterial("Filler");
							bmNew3.setModule(strModuleHandle);
bmNew3.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element
						}*/
						BmStud.dbErase();

					}
				}
			}
		}

 	 }
return;
}









#End
#BeginThumbnail



#End
