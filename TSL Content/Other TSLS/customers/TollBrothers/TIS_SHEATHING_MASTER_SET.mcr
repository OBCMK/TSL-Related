#Version 8
#BeginDescription
Version 1.0; RL
version 1.1 remove "hello" remove




































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"inch");

String arSplittingType[]={T("STANDARD OSB"),T("RESTRICTED SIZE OSB"),T("T-PLY")};
PropString psSplittingType(1,arSplittingType,T("Splitting Rule"));

if(_bOnInsert){
	if(insertCycleCount()>1)eraseInstance();
	showDialogOnce();
	Group grAll[] = Group().subGroups(TRUE);
	for (int i=0; i<grAll.length(); i++) {
		Entity arEntEl[] = grAll[i].collectEntities( TRUE, Element(), _kModelSpace);
		
		for (int e=0; e<arEntEl.length(); e++) {
			Element el=(Element)arEntEl[e];
			_Element.append(el);
		}
	}
}
else{
	Group grAll[] = Group().subGroups(TRUE);
	for (int i=0; i<grAll.length(); i++) {
		Entity arEntEl[] = grAll[i].collectEntities( TRUE, Element(), _kModelSpace);
		
		for (int e=0; e<arEntEl.length(); e++) {
			Element el=(Element)arEntEl[e];
			_Element.append(el);
		}
	}
}

//reportWarning("\nHello" + "\n" + psSplittingType);

if( _Element.length()==0){
	eraseInstance();
	return;
}

for (int i=0; i<_Element.length(); i++) {
	
	TslInst arTsl[]=_Element[i].tslInst();
	
	for (int j=0; j<arTsl.length(); j++) {
		String strName=arTsl[j].scriptName();strName.makeUpper();
		if(strName=="TIS_DET_SHEATHING"){
			String strCurrentRule=arTsl[j].propString("Splitting Rule");
			if(strCurrentRule !=  psSplittingType)arTsl[j].setPropString("Splitting Rule", psSplittingType);
			break;
		}
	}
}	
			
			
eraseInstance();		
		
		
	
	
	







#End
#BeginThumbnail



#End
