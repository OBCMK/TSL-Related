#Version 7
#BeginDescription
V: 1.0 initial version  Date: 20/07/2006 Author: Alberto Jena (aj@hsb-cad.com)


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
PropInt nC(0,1,"Log course for plan view layout");

if (_bOnInsert) {
	showDialogOnce();
	PrEntity ssE("\nSelect a set of Log Walls",Element());
  	if (ssE.go()) { 
		Entity ents[0];
    		ents = ssE.set(); 
    		for (int i=0; i<ents.length(); i++) {
			 Element el = (Element)ents[i]; 
			 _Element.append(el); 
		}
	}
}
for (int iElement=0;iElement<_Element.length();iElement++){
 		Element el  = _Element[iElement];

	if(_Element.length()==0)
	{
		reportMessage("\n No element selected");
		return;
	}

	ElementLog elLog=(ElementLog) el;
	if (!elLog.bIsValid()) 
	{
		reportMessage("\n Element" + el.number()+"is not a valid element");
		//eraseInstance();
		return;
	}

	Beam arBmAll[]=el.beam();
	for (int b=0; b<arBmAll.length(); b++){
		arBmAll[b].setBeamCode("");
	}
	
	
	
	//Get the log courses from the ElementLog
	LogCourse lgCourses[] = elLog.logCourses(nC);
	int n=lgCourses.length();
	if(nC-1>n)reportMessage("\nYour log course does not exist. Please choose another one.");
	else{Beam arBm[]=lgCourses[nC-1].beam();
		
		for (int b=0; b<arBm.length(); b++){
			arBm[b].setBeamCode("CPlan");
		}	
	}
}
	
	

eraseInstance();


#End
#BeginThumbnail



#End
