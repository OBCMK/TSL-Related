#Version 8
#BeginDescription











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
`Unit DuPerMm(1,"mm");
String P1 = T("None");
String P2 = T("Frameshield");
String P3 = T("Reflective");
String N1 = T("None");
String N2 = T("Netlon");
String Paper[] = {P1,P2, P3};
String Netlon[]={N1,N2};
String Nails[]={"None","150mm", "100mm", "75mm", "50mm"};
PropString psPaper(1,Paper,"Select type of breatherpaper:");
PropString psNetlon(2,Netlon,"Select if there is Netlon:");
PropString psNails(3,Nails,"Select Perimeter Nail Spacing:");
String sCurrInfo="";
String nCurrPaper="";
String nCurrNetlon="";
String nCurrNails="";
String sAppendInfo="";

if (_bOnDbCreated) {
	setPropValuesFromCatalog(_kExecuteKey);
}

if(_bOnInsert)
{


	if (_kExecuteKey=="")
		showDialogOnce();

	PrEntity ssE(T("Please select Elements"),Element());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Element el = (Element) ents[i];
 			_Element.append(el);
 		 }
 	}
	return;
}
//    Entity ents[0]; // the PrEntity will return a list of entities, and not elements
//    ents = ssE.set();  // copy the list of selected entities to a local array: for performance and readability
   
ElementWall elWall[0];

for (int i=0; i<_Element.length(); i++) {
      ElementWall eltemp = (ElementWall)_Element[i]; // cast the entity to a element
	elWall.append(eltemp);
}

for (int i=0; i<elWall.length(); i++) {
	ElementWall el=elWall[i];
	sCurrInfo=el.information();
	if (sCurrInfo=="") {  // If information is empty, populate with psPaper and psNetlon
		el.setInformation(psPaper+";"+psNetlon+";"+psNails+";");
	}
	if (sCurrInfo.right(5)=="None;" && psNails!="None") {  //  If nails are set to None then populate nails
		sAppendInfo=sCurrInfo.left(sCurrInfo.length()-5);
		el.setInformation(sAppendInfo+psNails);		
	}
	if (sCurrInfo!="") {  //  If panels need reassiging of Paper, Netlon or Nails
		nCurrPaper=sCurrInfo.token(0,";");		
		nCurrNetlon=sCurrInfo.token(1,";");		
		nCurrNails=sCurrInfo.token(2,";");		
		if (nCurrPaper!=psPaper && psNetlon=="None" && psNails=="None") {el.setInformation(psPaper+";"+"None"+";"+nCurrNails+";");}	
		if (nCurrNetlon!=psNetlon && psPaper=="None" && psNails=="None") {el.setInformation("None"+";"+psNetlon +";"+"None"+";") ;}	
		if (nCurrNails!=psNails && psPaper=="None" && psNetlon=="None") { el.setInformation(nCurrPaper+";"+"None"+";"+psNails +";");}		
	}
}



  eraseInstance();
  return;





















#End
#BeginThumbnail









#End
