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
if (_bOnInsert) {
	Beam bm = getBeam();

	if (!bm.bIsValid()){
		eraseInstance();
		return;
  	}  

  	Element el = bm.element();  


	String strAssemblyPath = "C:\\KxxGenerator\\KxxGenerator.exe";
	String strType = "hsbSoft.CNC.Kxx.KxxTsl12Validation";
	String strFunction = "SectionExists";

	String strInAr[0];
	strInAr.append(bm.extrProfile());
	String strOutAr[] = callDotNetFunction1(strAssemblyPath, strType, strFunction, strInAr);
	if (strOutAr[1] == ""){
		reportNotice("\nSection check successful.");	
	}
	else {
	      reportNotice("\nSection check failed: " + strOutAr[1]);	
	}
	reportNotice("\nResult = " + strOutAr[0]);

	strInAr[0] = "DUMMY";
	strOutAr = callDotNetFunction1(strAssemblyPath, strType, strFunction, strInAr);
	if (strOutAr[1] == ""){
		reportNotice("\nSection check successful.");	
	}
	else {
	      reportNotice("\nSection check failed: " + strOutAr[1]);	
	}
	reportNotice("\nResult = " + strOutAr[0]);
	
	eraseInstance();
	return;
}



#End
#BeginThumbnail

#End
