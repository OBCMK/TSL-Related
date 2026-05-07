#Version 7
#BeginDescription
Skanska-Change Zone of Beams
-----------------------------------------------------
This tsl assigns beams to the zone they are positioned in.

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
double dEps = U(0.01,"mm");
//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelecteer een set van elementen",Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	return;
};

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }

for( int e=0;e<_Element.length();e++ ){
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	Element el = _Element[e];
	
	double arDZonePos[0];
	arDZonePos.append(el.zone(1).dH());
	arDZonePos.append(arDZonePos[0]+el.zone(2).dH());
	arDZonePos.append(arDZonePos[1]+el.zone(3).dH());
	arDZonePos.append(arDZonePos[2]+el.zone(4).dH());
	arDZonePos.append(arDZonePos[3]+el.zone(5).dH());
	
	double arDZoneNeg[0];
	arDZoneNeg.append(-el.zone(0).dH());
	arDZoneNeg.append(arDZoneNeg[0]-el.zone(-1).dH());
	arDZoneNeg.append(arDZoneNeg[1]-el.zone(-2).dH());
	arDZoneNeg.append(arDZoneNeg[2]-el.zone(-3).dH());
	arDZoneNeg.append(arDZoneNeg[3]-el.zone(-4).dH());
	arDZoneNeg.append(arDZoneNeg[4]-el.zone(-5).dH());

	Beam arBm[] = el.beam();
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		Point3d ptCenterBm = bm.ptCen();
		double dToElOrg = el.vecZ().dotProduct(ptCenterBm - el.ptOrg());
		
		if( dToElOrg > dEps ){//front
			for(int j=0;j<arDZonePos.length();j++ ){
				double dZone = arDZonePos[j];
				
				if( dToElOrg < dZone ){
					bm.assignToElementGroup(el, TRUE, j+1, 'Z');
					break;
				}
			}
		}
		else if( dToElOrg < dEps ){//back
			for(int j=0;j<arDZoneNeg.length();j++ ){
				double dZone = arDZoneNeg[j];
				
				if( dToElOrg > dZone ){
					bm.assignToElementGroup(el, TRUE, -j, 'Z');
					break;
				}
			}
		}	
	}
}
eraseInstance();

#End
#BeginThumbnail


#End
