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

	Map modelData;
	
	// Build Element map.
	Map elementMap;
	
	// Build Element Header map.
	Map headerMap;
	Map headerExtDataMap;
	if (el.bIsValid()){
		headerExtDataMap.setString("TYPE",el.code());
		headerExtDataMap.setString("DOMAIN", el.elementGroup().namePart(1));
		headerExtDataMap.setString("FILE",el.number());
	}
	else 
	{
		headerExtDataMap.setString("TYPE", "?");
		headerExtDataMap.setString("DOMAIN", "UNKNOWN");
		headerExtDataMap.setString("FILE","UNKNOWN");
	}
	headerMap.setMap("EXTDATA", headerExtDataMap);
	elementMap.setMap("HEADER", headerMap);

	// Build Solid map.
	Map solidMap;
	Map extDataMap;
	extDataMap.setDouble("L", bm.solidLength());
	extDataMap.setDouble("H", bm.dW());
	extDataMap.setDouble("B", bm.dH());
	extDataMap.setVector3d("XAS", bm.vecX());
	extDataMap.setVector3d("YAS", bm.vecY());
	extDataMap.setVector3d("ZAS", bm.vecZ());
	extDataMap.setPoint3d("ORG", bm.ptCen());
	extDataMap.setString("EXTRPROF", bm.name("profile"));
	extDataMap.setString("ELEMENTNAME", el.number());
	extDataMap.setString("OLDNUMBER", bm.posnum());
	solidMap.setMap("EXTDATA", extDataMap);

	// Add some tools.
	Map tools;
	CncExport e[] = bm.getToolsOfTypeCncExport();

	for(int i = 0; i < e.length(); i++){
		tools.setMap(e[i].toolName(), e[i].map());	
	}	
  //Map steelTool1;
  //steelTool1.setString("FACE", "FB");
  //steelTool1.setPoint3d("POSITION", Point3d(19, 100, 0));
  //steelTool1.setString("TOOLCODE", "06");
  //tools.setMap("STEELTOOL", steelTool1);

  //Map steelTool2;
  //steelTool2.setString("FACE", "WE");
  //steelTool2.setPoint3d("POSITION", Point3d(0, 2000, 30));
  //steelTool2.setString("TOOLCODE", "FA");
  //tools.setMap("STEELTOOL", steelTool2);

	solidMap.setMap("TOOLS", tools);

	elementMap.setMap("SOLID", solidMap);	
	modelData.setMap("ELEMENT", elementMap);
	
	
	Map projectMap;
	projectMap.setString("HSB-PROJECT", dwgFullName());
	projectMap.setString("PROJECTNAME", projectName());
	projectMap.setString("PROJECTNUMBER", projectNumber());
	projectMap.setString("ADDRESS1", projectStreet());
	projectMap.setString("ADDRESS2", projectCity());
	projectMap.setString("COMMENT", projectComment());
	projectMap.setString("USER", projectUser());
	projectMap.setString("REVISION", projectRevision());
	projectMap.setString("HSB-COMPANYABBUND", @"C:\\Company\\Abbund\\");
	projectMap.setString("HSB-COMPANY", @"C:\\Company\\");
	projectMap.setString("HSB-COMPANYDAK", @"C:\\Company\\Dak\\");
	projectMap.setString("HSB-OPTIONDIR", @"C:\\Options\\");
	modelData.setMap("HSBPROJECT", projectMap);

	Map settings;
	settings.setString("OUTPUTPATH", "C:\\kxxgenerator");
	settings.setString("OUTPUTFILE", "test.kfx");
	Map parameterMap;
	parameterMap.setMap("MODELDATA", modelData);
	parameterMap.setMap("SETTINGS", settings);

	String dxData = parameterMap.getDxContent(TRUE); 
	String strAssemblyPath = "C:\\KxxGenerator\\KxxGenerator.exe";
	String strType = "hsbSoft.CNC.Kxx.KaxCNCGenerator";
	String strFunction = "GenerateFromDXString";

	String strInAr[0];
	strInAr.append(dxData);
	String strOutAr[] = callDotNetFunction1(strAssemblyPath, strType, strFunction, strInAr);
	reportWarning(strOutAr[0]);
	for(int i = 1; i < strOutAr.length(); i++){
	  reportMessage(strOutAr[i]);
	}
	eraseInstance();
	return;
}


#End
#BeginThumbnail



#End
