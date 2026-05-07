#Version 8
#BeginDescription
Remove the area of the internal PlaneProfiles assigned to the zones during generate construction. 











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

if (_bOnInsert) {

	PrEntity ssE(T("|Select the elements to reset|"), Element ());
	if (ssE.go()) {
		Element ssElem[] = ssE.elementSet();
		reportMessage (T("\n|Number of elements selected:| ") + ssElem.length());
		
		PlaneProfile profEmpty;
		for (int e=0; e<ssElem.length(); e++) {
			for (int z=-5;z<6;z++) {
				
				ssElem[e].setProfNetto(z, profEmpty);
			}
		}
	}
	
	
	eraseInstance();
	return;
}








#End
#BeginThumbnail






#End
