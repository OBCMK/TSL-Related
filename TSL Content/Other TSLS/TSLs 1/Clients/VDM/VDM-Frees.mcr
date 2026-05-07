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

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	PrEntity ssE(T("Selecteer een aantal elementen"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();
		for( int i=0;i<arSelectedElement.length();i++ ){
			Element elSelected = arSelectedElement[i];
			
			if( ((ElementRoof)elSelected).bIsValid() ){
				_Element.append(elSelected);
			}
		}
	}
}

if( _Element.length()==0 ){eraseInstance(); return;}

String arSValidBmCode[] = {
	"FREES",
	"FREESSP"
};

String strScriptName = "VDM-Drill"; // name of the script
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
lstPropDouble.append(U(70));
String lstPropString[0];

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	Vector3d vecUcsX(el.vecX());
	Vector3d vecUcsY(el.vecY());
	
	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		Body bdBm = bm.realBody();
		
		if( arSValidBmCode.find(bm.name("beamcode").token(0)) != -1 ){
			for( int j=0;j<arBm.length();j++ ){
				Beam bmToDrill = arBm[j];
				if( j==i )continue;
				
				Body bdBmToDrill = bmToDrill.realBody();
				if( bdBm.hasIntersection(bdBmToDrill) ){				
					lstBeams.setLength(0);
					lstBeams.append(bmToDrill);
					lstPoints.setLength(0);
					lstPoints.append(bm.ptRef() + bm.vecX() * bm.dLMin() * 1.0001);
					lstPoints.append(bm.ptRef() + bm.vecX() * bm.dLMax() * 1.0001);
					TslInst tsl;
					tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance
				}
			}
			
			bm.dbErase();
		}
	}		
}

eraseInstance();

#End
#BeginThumbnail


#End
