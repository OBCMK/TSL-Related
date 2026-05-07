#Version 8
#BeginDescription
Created by: Mick Kelly (mick.kelly@entekra.com)
date: 12.12.2018 version: 1.0









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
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
						bmNew1.setColor(6);	 
						bmNew1.setName("Critical Stud");	
						bmNew1.setHsbId(114);
						bmNew1.setType(_kPost);
						//bmNew1.setGrade(" ");
						bmNew1.setModule(strModuleHandle);
						bmNew1.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element
						dbMove = dbMove -dbX*.5;

						Beam bmNew2=BmStud.dbCopy();		
						vcMove =csElement.vecX()* dbMove;	
						bmNew2.transformBy(vcMove);
						bmNew2.setColor(6);	 
						bmNew2.setName("Critical Stud");	
						bmNew2.setHsbId(114);
						bmNew2.setType(_kPost);
						//bmNew2.setGrade(" ");
						bmNew2.setModule(strModuleHandle);
						bmNew2.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element
						

						Beam bmNew3=BmStud.dbCopy();		
						vcMove =-csElement.vecX()* dbMove*1;	

						bmNew3.transformBy(vcMove);
						bmNew3.setColor(6);	 
						bmNew3.setName("Critical Stud");	
						bmNew3.setHsbId(114);
						bmNew3.setType(_kPost);
						//bmNew3.setGrade(" ");
						bmNew3.setModule(strModuleHandle);
						bmNew3.assignToElementGroup(el,TRUE,0,'Z'); // assign the beam to the zone 0 of this element
						double dbRest = dbZ-dbSZ*2;



Display dp(-1);
dp.dimStyle("Sheartsl");
String str = "WS";
Point3d pt = _Pt0;
Vector3d vecRead =-csElement.vecX();
Vector3d vecUp = csElement.vecZ();
dp.draw(str,ptR,_XW,_YW,0,0);
assignToElementGroup(el,TRUE,5,'I');
						
						BmStud.dbErase();

	bmNew1.dbErase();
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