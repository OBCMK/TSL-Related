#Version 7
#BeginDescription
Ver 1.1 04-15-06 
- Adjusted TSL for Name and Grade values



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                         Properties
String sTreated = T("Treated");
String sWhite = T("White");
String Types[] = {sTreated ,sWhite};
PropString sMat(0,Types,"Treated/White");

String sStock = T("Stock");
String sMan = T("Maufactured Component");
String Types1[] = {sStock ,sMan };
PropString sMat1(1,Types1,"Stock/Manufactured component?");





String arSYesNo[] = {T("Yes"), T("No")};
int arNTrueFalse[] = {TRUE, FALSE};
PropString sUseWidthBP(2, arSYesNo, T("Use current bottomplate width"));
int nUseWidthBP = arNTrueFalse[ arSYesNo.find(sUseWidthBP,0) ];
PropDouble dWSolePlate(0, U(140), T("Specify width of soleplates"));
PropDouble dH1SolePlate(1, U(38), T("Height of soleplate 1"));
PropDouble dH2SolePlate(2, U(47), T("Height of soleplate 2"));
PropDouble dH3SolePlate(3, U(38), T("Height of soleplate 3"));
PropDouble dH4SolePlate(4, U(0), T("Height of soleplate 4"));


//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                           Insert

if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE("\n"+T("Select a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	showDialogOnce();
	return;
}

if( _Element.length()==0 ){
	eraseInstance();
	return;
}

double arDHSolePlate[] = {
	dH1SolePlate,
	dH2SolePlate,
	dH3SolePlate,
	dH4SolePlate
};


//-----------------------------------------------------------------------------------------------------------------------------------
//                                      Loop over all elements. Check beamtype and copy BottomPlate

int arNBmType[] = {
	_kSFBottomPlate
};

for( int e=0; e<_Element.length(); e++ ){
	Element el = _Element[e];
			
	Beam arBm[] = el.beam();
	
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( arNBmType.find(bm.type()) != -1 ){
			if( nUseWidthBP ){
				dWSolePlate.set(bm.dD(el.vecZ()));
			}
			double dHBottomPlate = bm.dD(el.vecY());
			Vector3d vTransform;
			double dTransform  = 0.5 * dHBottomPlate;
			for( int j=0;j<arDHSolePlate.length();j++ ){
				double dHSolePlate = arDHSolePlate[j];
				if( dHSolePlate == 0 )break;
				dTransform = dTransform + 0.5 * dHSolePlate;
											
				Beam bmSolePlate = bm.dbCopy();
				bmSolePlate.setD( el.vecY(), dHSolePlate );
				bmSolePlate.setD( el.vecZ(), dWSolePlate );
				bmSolePlate.setColor(1);
				bmSolePlate.assignToElementFloorGroup( el, TRUE );
				bmSolePlate.setType(_kAnyType);
				bmSolePlate.setHsbId("60000");
				bmSolePlate.setType(_kPanelSplineLumber);
				bmSolePlate.setName("Soleplate");
				bmSolePlate.setGrade(sMat);
				bmSolePlate.setSubLabel2(sMat1);
				
									
				vTransform = -el.vecY() * dTransform;
				bmSolePlate.transformBy(vTransform);
				
				dTransform = dTransform + 0.5 * dHSolePlate;
			}
		}
	}
}


//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                 Erase instance

eraseInstance();



#End
#BeginThumbnail




#End
