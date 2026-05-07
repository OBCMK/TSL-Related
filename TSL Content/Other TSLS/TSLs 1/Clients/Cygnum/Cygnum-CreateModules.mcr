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
	if( insertCycleCount() > 1 ){eraseInstance();return;}
	
	PrEntity ssE(T("Select a set of elements"),Element());
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();
		for( int i=0;i<arSelectedElement.length();i++ ){
			Element el = arSelectedElement[i];
			if( ((ElementRoof)el).bIsValid() ){
				_Element.append(el);
			}
		}
	}

	return;
}

if( _Element.length()==0 ){eraseInstance(); return;}

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();

	Beam arBm[] = el.beam();

	//Sort beams perpendicular to vx. Sort from right to left. Add them to an array
	Beam arBmPerpVecXRightToLeft[] = (-vx).filterBeamsPerpendicularSort(arBm);
	if( arBmPerpVecXRightToLeft.length() == 0 )return;

	Beam arBmConnected[0];
	arBmConnected.append(arBm);
	//loop over these sorted beams and create modules out of it.
	int nNrOfModules = 0;
	for( int i=0;i<arBmPerpVecXRightToLeft.length();i++ ){
		Beam bmPerpVecXRightToLeft = arBmPerpVecXRightToLeft[i];
		arBmPerpVecXRightToLeft[i] = Beam();
		if( !bmPerpVecXRightToLeft.bIsValid() )continue;
		String sModuleName = bmPerpVecXRightToLeft.handle();
		
		Beam arBmThisModule[0];
		arBmThisModule = bmPerpVecXRightToLeft.filterBeamsContactCutHead(arBmPerpVecXRightToLeft);
		arBmThisModule.append(bmPerpVecXRightToLeft);
	
		for( int j=0;j<arBmThisModule.length();j++ ){
			Beam bmThisModule = arBmThisModule[j];
			arBmThisModule.append(bmThisModule.filterBeamsContactCutHead(arBmPerpVecXRightToLeft));
			
			int nIndex = arBmPerpVecXRightToLeft.find(bmThisModule);
			if( nIndex != -1 ){
				arBmPerpVecXRightToLeft[ nIndex ] = Beam();
			}
		
			bmThisModule.setModule(sModuleName);
	 
			for( int k=0;k<arBmConnected.length();k++ ){
				Beam bmConnected = arBmConnected[k];
		
				//Beam must be a valid beam
				if( !bmConnected.bIsValid() )continue;
		
				//bmConnected must be on left side of bmModule
				if( vx.dotProduct(bmConnected.ptCen() - bmThisModule.ptCen()) > 0 )continue;
		
				//Beam cannot be perpendicular to vx.
				if( arBmPerpVecXRightToLeft.find(bmConnected) != -1 ){
					arBmConnected[k]= Beam();
					continue;
				}
		
				//Beam is part of module.
				if( bmConnected.hasTConnection(bmThisModule, U(0.1), TRUE) ){
					bmConnected.setModule(sModuleName);
				}
			}
		}
		nNrOfModules++;
	}
}

eraseInstance();

#End
#BeginThumbnail

#End
