#Version 8
#BeginDescription
AS: 16.02.2010
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents


Group arGrp[] = Group().allExistingGroups();
for( int i=0;i<arGrp.length();i++ ){
	Group grp = arGrp[i];
	if( grp.namePart(1) != "" && grp.namePart(2) == "" )
		grp.setBIsDeliverableContainer(TRUE);
}
	
eraseInstance();
#End
#BeginThumbnail

#End
