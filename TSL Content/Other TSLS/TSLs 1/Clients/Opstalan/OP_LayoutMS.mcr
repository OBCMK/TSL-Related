#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents


String sScriptNameLayoutMgr = "OP_LayoutMgr";

//All tslInst entities
Entity arEntTsl[] = Group().collectEntities(TRUE, TslInst(), _kAllSpaces);

String arSNameLayoutMgr[0];
TslInst arTslLayoutMgr[0];
for( int i=0;i<arEntTsl.length();i++ ){
	TslInst tsl = (TslInst)arEntTsl[i];
	if( tsl.bIsValid() && tsl.scriptName() == sScriptNameLayoutMgr ){
		arSNameLayoutMgr.append(tsl.propString("|Name|"));
		arTslLayoutMgr.append(tsl);	
	}
}

PropString sLayoutMgr(0, arSNameLayoutMgr, T("|Layout|"));




#End
#BeginThumbnail


#End
