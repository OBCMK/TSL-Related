#Version 8
#BeginDescription
Modified by: Mick Kelly [mick.kelly@entekra.com]

Date: 03.12.2020 -  version 2.16
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 16
#KeyWords 
#BeginContents
/*
* REVISION HISTORY
* -------------------------
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 04.03.2019
* version 2.0: Changes made for Entekra Specific needs - focus on left column.
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 04.03.2019
* version 2.1: Format changes for revision fields on midlle and right columns.
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 05.03.2019
* version 2.2: Tidy up of unused code
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 05.03.2019
* version 2.3: Revisions now using Letters instead of Numbers
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 05.03.2019
* version 2.4: Revision Map now includes latest Revision Designer and Checker
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 07.03.2019
* version 2.5: Addition of XML Inputs, Floor/Wall/Stairs/Roof inputs based off Order Summary sheet.
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 12.03.2019
* version 2.6: Addition of CAD File and joing of Project Number and CADFile into the hsbSettings.
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 08.05.2019
* version 2.8: Changes to the number of fields being input into the table. 
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 21.06.2019
* version 2.9: Reduction of properties. Sheet Numbers no longer required
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 20.08.2019
* version 2.10: Change form Design Team to Project Team
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 01.11.2019
* version 2.11: Change to Lot to remove the space between the word Lot and the number entered. This is done so we can parse the Project Comment. 
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 29.11.2019
* version 2.12: Addition of - into the Project Comment for the inclusion of AD/OD on the labels. 
* 
*Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 02.12.2019
* version 2.13: Removal of space in lot number 
*
*Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 06.01.2020
* version 2.13: No change to number as I do not want this updating existing drawings - change made to include I joist supplier and Bottomplate Treatment
*
*Modified by: Mick Kelly (mick.kelly@entekra.com) & Anno Sportel
* date: 24.02.2020
* version 2.14: Changes to naming for hsbMake and adding of field for Spandral Walls. 
*
*Modified by: Mick Kelly (mick.kelly@entekra.com) & Anno Sportel
* date: 23.03.2020
* version 2.15: Changes made on the ordering of strings so we can easily add more with screwing up the current orders. Version number of the main TSL is not changing 
			   as I do not want this TSL updating existing drawings. 
			   *
*Modified by: Mick Kelly (mick.kelly@entekra.com) & Anno Sportel
* date: 03.12.2020
* version 2.16: Inclusion of Project Name drop down, multi/single family, last rev designer issue
*/



//Units
Unit(1,"inch");
//Tolerance
double dTolerance=.01;

///////////////////////////////////////////////////////////////////////////////////////////////////// Read User XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPath= _kPathHsbCompany+"\\Abbund\\ENKUserENG.xml";

String sFind=findFile(sPath);

if (sFind=="")
{
	reportNotice("\n ENK Users does not exist.");
	eraseInstance();
	return;
}

Map mp1;
mp1.readFromXmlFile(sPath);

String sUser[0];

if (mp1.hasMap("Name[]"))
{
	Map mpUsers=mp1.getMap("Name[]");
	for(int i=0; i<mpUsers.length(); i++)
	{
		Map mpUser=mpUsers.getMap(i);
		if (mpUser.getString("Name")!="User List")
			sUser.append(mpUser.getString("Name"));
	}
}

if (sUser.length()==0)
{
	reportNotice("\n Enk Users does not exist.");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Read ProjectNames XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathPM= _kPathHsbCompany+"\\Abbund\\ENKProjectName.xml";

String sFindPM=findFile(sPathPM);

if (sFindPM=="")
{
	reportNotice("\n ENK ProjectName XML does not exist.");
	eraseInstance();
	return;
}

Map mp1PM;
mp1PM.readFromXmlFile(sPathPM);

String sUserPM[0];

if (mp1PM.hasMap("ProjectName[]"))
{
	Map mpUsersPM=mp1PM.getMap("ProjectName[]");
	for(int i=0; i<mpUsersPM.length(); i++)
	{
		Map mpUserPM=mpUsersPM.getMap(i);
		if (mpUserPM.getString("ProjectName")!="ProjecName List")
			sUserPM.append(mpUserPM.getString("ProjectName"));
	}
}

if (sUserPM.length()==0)
{
	reportNotice("\n ENK ProjectName XML does not exist.");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Read Client XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathClient= _kPathHsbCompany+"\\Abbund\\ENKClient.xml";

String sFindClient=findFile(sPathClient);

if (sFindClient=="")
{
	reportNotice("\n ENK Clients does not exist.");
	eraseInstance();
	return;
}

Map mpClient;
mpClient.readFromXmlFile(sPathClient);

String sClient[0];

if (mpClient.hasMap("Client[]"))
{
	Map mpClients=mpClient.getMap("Client[]");
	for(int i=0; i<mpClients.length(); i++)
	{
		Map mpClient=mpClients.getMap(i);
		if (mpClient.getString("Client")!="Client List")
			sClient.append(mpClient.getString("Client"));
	}
}

if (sClient.length()==0)
{
	reportNotice("\n Enk clients does not exist.");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Read Hardware Supplier XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathHDRS= _kPathHsbCompany+"\\Abbund\\ENKHardwareSupplier.xml";

String sFindHDRS=findFile(sPathHDRS);

if (sFindHDRS=="")
{
	reportNotice("\n ENK Hardware Supplier List does not exist.");
	eraseInstance();
	return;
}

Map mpHDRS;
mpHDRS.readFromXmlFile(sPathHDRS);

String sHDRS[0];

if (mpHDRS.hasMap("HardwareSupplier[]"))
{
	Map mpHDRSs=mpHDRS.getMap("HardwareSupplier[]");
	for(int i=0; i<mpHDRSs.length(); i++)
	{
		Map mpHDRS=mpHDRSs.getMap(i);
		if (mpHDRS.getString("HardwareSupplier")!="Hardware List")
			sHDRS.append(mpHDRS.getString("HardwareSupplier"));
	}
}

if (sHDRS.length()==0)
{
	reportNotice("\n Enk clients does not exist.");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Read I-Joist Supplier XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathIJS= _kPathHsbCompany+"\\Abbund\\ENKIJOISTSupplier.xml";

String sFindIJS=findFile(sPathIJS);

if (sFindIJS=="")
{
	reportNotice("\n ENK I-JOIST Supplier List does not exist.");
	eraseInstance();
	return;
}

Map mpIJS;
mpIJS.readFromXmlFile(sPathIJS);

String sIJS[0];

if (mpIJS.hasMap("IJOISTSupplier[]"))
{
	Map mpIJSs=mpIJS.getMap("IJOISTSupplier[]");
	for(int i=0; i<mpIJSs.length(); i++)
	{
		Map mpIJS=mpIJSs.getMap(i);
		if (mpIJS.getString("IJOISTSupplier")!="SUPPLIER List")
			sIJS.append(mpIJS.getString("IJOISTSupplier"));
	}
}

if (sIJS.length()==0)
{
	reportNotice("\n Enk I-JOIST SUPPLIER List does not exist.");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Read BottomPlate Treatment XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathBPT= _kPathHsbCompany+"\\Abbund\\ENKTimberTreatment.xml";

String sFindBPT=findFile(sPathBPT);

if (sFindBPT=="")
{
	reportNotice("\n ENK I-JOIST Supplier List does not exist.");
	eraseInstance();
	return;
}

Map mpBPT;
mpBPT.readFromXmlFile(sPathBPT);

String sBPT[0];

if (mpBPT.hasMap("Treatment[]"))
{
	Map mpBPTs=mpBPT.getMap("Treatment[]");
	for(int i=0; i<mpBPTs.length(); i++)
	{
		Map mpBPT=mpBPTs.getMap(i);
		if (mpBPT.getString("Treatment")!="Treatment List")
			sBPT.append(mpBPT.getString("Treatment"));
	}
}

if (sBPT.length()==0)
{
	reportNotice("\n ENKTimberTreatment.xml not exist.");
	eraseInstance();
	return;
}


///////////////////////////////////////////////////////////////////////////////////////////////////// PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////

//int strProp=1,nProp=1,dProp=1;
String arYN[]={"","Yes","No"};
//Values for Entekra


String arBL[]={"","Single Residential","Multi-Family"};


String arHanding[]={" ", "AD", "OD"};
String arFloorType[]={" ", "Truss", "I-Joist", "Solid"};
String arSpandrels[]={" ", "Wall"};
//Values for Entekra

//String stCat = "GENERAL";

PropDouble dpTH(0,U(10),T("Text Height"));
dpTH.setCategory("GENERAL");

//tCat02 = "PROJECT DATA";

PropString strPNum(1,"",T("Project Number"));
strPNum.setCategory("PROJECT DATA");
strPNum.setDescription(T( "Only enter the project number into this Field.                                                             DO NOT include any suffix to the project number."  ));

PropString strPName(2,sClient, T("Client"));
strPName.setCategory("PROJECT DATA");

PropString strBL(98,arBL,T("Specify the type of Job this is."));
strBL.setCategory("PROJECT DATA");

PropString strPLot(3,"",T("Lot No."));
strPLot.setCategory("PROJECT DATA");
strPLot.setDescription(T( "Only enter the Lot number into this field. Lot will be automatically added to this number.                                             If there is a need to add the description such as Building 4, then enter : 22 Building 4. This will then appear in the paperwork as Lot 22 Building 4."  ));

PropString strBuilding(99,"",T("Multi-Family Building No."));
strBuilding.setCategory("PROJECT DATA");
strBuilding.setDescription(T( "Only enter the Lot number into this field. Lot will be automatically added to this number.                                             If there is a need to add the description such as Building 4, then enter : 22 Building 4. This will then appear in the paperwork as Lot 22 Building 4."  ));

PropString strPHanding(4,arHanding,T("Handing"));
strPHanding.setCategory("PROJECT DATA");
PropString strPPlanElev(5,"",T("Plan & Elevation"));
strPPlanElev.setCategory("PROJECT DATA");
strPPlanElev.setDescription(T( "Ensure that you enter as follows: Plan X Elev X."  ));

PropString strPAddressLn1(6,sUserPM,T("Project Name"));
strPAddressLn1.setCategory("PROJECT DATA");
PropString strPAddressLn2(7,"",T("Address Line 2"));
strPAddressLn2.setCategory("PROJECT DATA");

//stCat = "PROJECT TEAM";
PropString strPArchitect(8,"",T( "Project Engineer"));
strPArchitect.setCategory("PROJECT TEAM");

//stCat = "SUPPLIERS";
PropString strPHardware(9,sHDRS, "Hardware Manufacturer");
strPHardware.setCategory("SUPPLIERS");

PropString strPIJoistSupplier(10,sIJS, "EWP Supplier");
strPIJoistSupplier.setCategory("SUPPLIERS");

//stCat = "Design";
PropString strPDesignDesigner(11,sUser,T("Entekra GA/Setting Out Designer"));
strPDesignDesigner.setCategory("Design");

PropString strPDesignCheck(12,sUser,T("Entekra GA/Setting Out Checker"));
strPDesignCheck.setCategory("Design");

//stCat = "Wall Engineering";
PropString strPWalls(13,"", "Wall CAD File Number");
strPWalls.setCategory("Wall Engineering");
strPWalls.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));


PropString strPWallDesigner(14,sUser,T("Entekra Wall Designer"));
strPWallDesigner.setCategory("Wall Engineering");
strPWallDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));

PropString strPBottomPLateTreatment(15,sBPT, "BottomPlate Treatment");
strPBottomPLateTreatment.setCategory("Wall Engineering");


//stCat = "Floor Engineering";

PropString strPFloor(16,"", "Floor CAD File Number");
strPFloor.setCategory("Floor Engineering");
strPFloor.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));

PropString strPFloorDesigner(17,sUser,T("Entekra Floor Designer"));
strPFloorDesigner.setCategory("Floor Engineering");
strPFloorDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));




//stCat = "Stairs Engineering";

PropString strPStairs(18,"", "Stairs CAD File Number");
strPStairs.setCategory("Stairs Engineering");
strPStairs.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));

PropString strPStairsDesigner(19,sUser,T("Entekra Stairs Designer"));
strPStairsDesigner.setCategory("Stairs Engineering");
strPStairsDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));


//stCat = "Roof Engineering";

PropString strPRoof(20,"", "Roof CAD File Number");
strPRoof.setCategory("Roof Engineering");
strPRoof.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));

PropString strPRoofDesigner(21,sUser,T("Entekra Roof Designer"));
strPRoofDesigner.setCategory("Roof Engineering");
strPRoofDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));

PropString strPRoofSpandrels(22,arSpandrels,T("Select Walls if detailing Spandrels"));
strPRoofSpandrels.setCategory("Roof Engineering");
strPRoofSpandrels.setDescription(T( "Only select this option if you are detailing Spandrels.."  ));


//stCat = "ISSUE 0";
PropString strRev0Date(23,"",T("R0_Date"));
strRev0Date.setCategory("ISSUE 0");
strRev0Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev0(24,"",T("R0_Description"));
strRev0.setCategory("ISSUE 0");
PropString strDES0(25,sUser,T("R0_Designed by"));
strDES0.setCategory("ISSUE 0");
PropString strCheck0(26,sUser,T("R0_Checked by"));
strCheck0.setCategory("ISSUE 0");

//stCat = "REVISION A";
PropString strRev1Date(27,"",T("RA_Date"));
strRev1Date.setCategory("REVISION A");
strRev1Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev1(28,"",T("RA_Description"));
strRev1.setCategory("REVISION A");
PropString strDES1(29,sUser,T("RA_Designed by"));
strDES1.setCategory("REVISION A");
PropString strCheck1(30,sUser,T("RA_Checked by"));
strCheck1.setCategory("REVISION A");

//stCat = "REVISION B";
PropString strRev2Date(31,"",T("RB_Date")+" ");
strRev2Date.setCategory("REVISION B");
strRev2Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev2(32,"",T("RB_Description") + " ");
strRev2.setCategory("REVISION B");
PropString strDES2(33,sUser,T("RB_Designed by"));
strDES2.setCategory("REVISION B");
PropString strCheck2(34,sUser,T("RB_Checked by"));
strCheck2.setCategory("REVISION B");

//stCat = "REVISIONS C";
PropString strRev3Date(35,"",T("RC_Date")+"  ");
strRev3Date.setCategory("REVISIONS C");
strRev3Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev3(36,"",T("RC_Description") + "  ");
strRev3.setCategory("REVISIONS C");
PropString strDES3(37,sUser,T("RC_Designed by"));
strDES3.setCategory("REVISIONS C");
PropString strCheck3(38,sUser,T("RC_Checked by"));
strCheck3.setCategory("REVISIONS C");

//stCat = "REVISIONS D";
PropString strRev4Date(39,"",T("RD_Date")+"   ");
strRev4Date.setCategory("REVISIONS D");
strRev4Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev4(40,"",T("RD_Description") + "   ");
strRev4.setCategory("REVISIONS D");
PropString strDES4(41,sUser,T("RD_Designed by"));
strDES4.setCategory("REVISIONS D");
PropString strCheck4(42,sUser,T("RD_Checked by"));
strCheck4.setCategory("REVISIONS D");

//stCat = "REVISIONS E";
PropString strRev5Date(43,"",T("RE_Date")+"    ");
strRev5Date.setCategory("REVISIONS E");
strRev5Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev5(44,"",T("RE_Description") + "    ");
strRev5.setCategory("REVISIONS E");
PropString strDES5(45,sUser,T("RE_Designed by"));
strDES5.setCategory("REVISIONS E");
PropString strCheck5(46,sUser,T("RE_Checked by"));
strCheck5.setCategory("REVISIONS E");

//stCat = "REVISIONS F";
PropString strRev6Date(47,"",T("RF_Date")+"     ");
strRev6Date.setCategory("REVISIONS F");
strRev6Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev6(48,"",T("RF_Description") + "     ");
strRev6.setCategory("REVISIONS F");
PropString strDES6(49,sUser,T("RF_Designed by"));
strDES6.setCategory("REVISIONS F");
PropString strCheck6(50,sUser,T("RF_Checked by"));
strCheck6.setCategory("REVISIONS F");

//stCat = "REVISIONS G";
PropString strRev7Date(51,"",T("RG_Date")+"      ");
strRev7Date.setCategory("REVISIONS G");
strRev7Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev7(52,"",T("RG_Description") + "      ");
strRev7.setCategory("REVISIONS G");
PropString strDES7(53,sUser,T("RG_Designed by"));
strDES7.setCategory("REVISIONS G");
PropString strCheck7(54,sUser,T("RG_Checked by"));
strCheck7.setCategory("REVISIONS G");

//stCat = "REVISIONS H";
PropString strRev8Date(55,"",T("RH_Date")+"       ");
strRev8Date.setCategory("REVISIONS H");
strRev8Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev8(56,"",T("RH_Description") + "       ");
strRev8.setCategory("REVISIONS H");
PropString strDES8(57,sUser,T("RH_Designed by"));
strDES8.setCategory("REVISIONS H");
PropString strCheck8(58,sUser,T("RH_Checked by"));
strCheck8.setCategory("REVISIONS H");

//stCat = "REVISIONS I";
PropString strRev9Date(59,"",T("RI_Date")+"        ");
strRev9Date.setCategory("REVISIONS I");
strRev9Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev9(60,"",T("RI_Description") + "        ");
strRev9.setCategory("REVISIONS I");
PropString strDES9(61,sUser,T("RI_Designed by"));
strDES9.setCategory("REVISIONS I");
PropString strCheck9(62,sUser,T("RI_Checked by"));
strCheck9.setCategory("REVISIONS I");

//stCat = "REVISIONS J";
PropString strRev10Date(63,"",T("RJ_Date")+"         ");
strRev10Date.setCategory("REVISIONS J");
strRev10Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev10(64,"",T("RJ_Description") + "         ");
strRev10.setCategory("REVISIONS J");
PropString strDES10(65,sUser,T("RJ_Designed by"));
strDES10.setCategory("REVISIONS J");
PropString strCheck10(66,sUser,T("RJ_Checked by"));
strCheck10.setCategory("REVISIONS J");

//stCat = "REVISIONS K";
PropString strRev11Date(67,"",T("RK_Date")+"          ");
strRev11Date.setCategory("REVISIONS K");
strRev11Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev11(68,"",T("RK_Description") + "          ");
strRev11.setCategory("REVISIONS K");
PropString strDES11(69,sUser,T("RK_Designed by"));
strDES11.setCategory("REVISIONS K");
PropString strCheck11(70,sUser,T("RK_Checked by"));
strCheck11.setCategory("REVISIONS K");

//stCat = "REVISIONS L";
PropString strRev12Date(71,"",T("RL_Date")+"           ");
strRev12Date.setCategory("REVISIONS L");
strRev12Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev12(72,"",T("RL_Description") + "           ");
strRev12.setCategory("REVISIONS L");
PropString strDES12(73,sUser,T("RL_Designed by"));
strDES12.setCategory("REVISIONS L");
PropString strCheck12(74,sUser,T("RL_Checked by"));
strCheck12.setCategory("REVISIONS L");

//stCat = "REVISIONS M";
PropString strRev13Date(75,"",T("RM_Date")+"            ");
strRev13Date.setCategory("REVISIONS M");
strRev13Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev13(76,"",T("RM_Description") + "            ");
strRev13.setCategory("REVISIONS M");
PropString strDES13(77,sUser,T("RM_Designed by"));
strDES13.setCategory("REVISIONS M");
PropString strCheck13(78,sUser,T("RM_Checked by"));
strCheck13.setCategory("REVISIONS M");

//stCat = "REVISIONS N";
PropString strRev14Date(79,"",T("RN_Date")+"             ");
strRev14Date.setCategory("REVISIONS N");
strRev14Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev14(80,"",T("RN_Description") + "             ");
strRev14.setCategory("REVISIONS N");
PropString strDES14(81,sUser,T("RN_Designed by"));
strDES14.setCategory("REVISIONS N");
PropString strCheck14(82,sUser,T("RN_Checked by"));
strCheck14.setCategory("REVISIONS N");

//stCat = "REVISIONS P";
PropString strRev15Date(83,"",T("RP_Date")+"               ");
strRev15Date.setCategory("REVISIONS P");
strRev15Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev15(84,"",T("RP_Description") + "               ");
strRev15.setCategory("REVISIONS P");
PropString strDES15(85,sUser,T("RP_Designed by"));
strDES15.setCategory("REVISIONS P");
PropString strCheck15(86,sUser,T("RP_Checked by"));
strCheck15.setCategory("REVISIONS P");

//stCat = "REVISIONS Q";
PropString strRev16Date(87,"",T("RQ_Date")+"              ");
strRev16Date.setCategory("REVISIONS Q");
strRev16Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev16(88,"",T("RQ_Description") + "              ");
strRev16.setCategory("REVISIONS Q");
PropString strDES16(89,sUser,T("RQ_Designed by"));
strDES16.setCategory("REVISIONS Q");
PropString strCheck16(90,sUser,T("RQ_Checked by"));
strCheck16.setCategory("REVISIONS Q");

//stCat = "REVISIONS R";
PropString strRev17Date(91,"",T("RR_Date")+"                  ");
strRev17Date.setCategory("REVISIONS R");
strRev17Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev17(92,"",T("RR_Description") + "                  ");
strRev17.setCategory("REVISIONS R");
PropString strDES17(93,sUser,T("RR_Designed by"));
strDES17.setCategory("REVISIONS R");
PropString strCheck17(94,sUser,T("RR_Checked by"));
strCheck17.setCategory("REVISIONS R");

/*
//stCat = "REVISIONS S";
PropString strRev18Date(95,"",T("RS_Date")+"                ");
strRev18Date.setCategory("REVISIONS S");
strRev18Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev18(96,"",T("RS_Description") + "                ");
strRev18.setCategory("REVISIONS S");
PropString strDES18(97,sUser,T("RS_Designed by"));
strDES18.setCategory("REVISIONS S");
PropString strCheck18(98,sUser,T("RS_Checked by"));
strCheck18.setCategory("REVISIONS S");

//stCat = "Spacer";
//PropString strSpacer(99, "", T("Blank"));
//strSpacer.setCategory("Spacer");	strSpacer.setReadOnly(TRUE);
*/
///////////////////////////////////////////////////////////////////////////////////////////////////// Insertion /////////////////////////////////////////////////////////////////////////////////////////////////////
// bOnInsert
if (_bOnInsert){
	if(insertCycleCount()>1)eraseInstance();
	_Pt0=getPoint("\nSelect the upper left corner ot the table");
	showDialogOnce();
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Handling Display and Text /////////////////////////////////////////////////////////////////////////////////////////////////////

Display dp(-1);
dp.dimStyle("Entekra Design");



double dTW=dp.textLengthForStyle("TT","Entekra Design");
double dTH=dp.textHeightForStyle("TT","Entekra Design");
double dRatio = dTH/dTW;
if(dpTH>0)
{
	dp.textHeight(dpTH);
	dTH=dpTH;
	dTW=dTH*dRatio;
}

Point3d ptRef=_Pt0- 5*dTH*_YW;

///////////////////////////////////////////////////////////////////////////////////////////////////// Configuration of Left Hand List /////////////////////////////////////////////////////////////////////////////////////////////////////

String wallFileNumber = strPWalls + "_Wall";
String floorFileNumber = strPFloor + "_Floor";
String stairsFileNumber = strPStairs + "_Stairs";
String roofFileNumber = strPRoof + "_Roof";
String Building;
if(strBL==arBL[0])
{

 Building = "Please enter the Building/Lot Details***********************";
}
if(strBL==arBL[1])
{

 Building = "Lot " + strPLot;
}
if(strBL==arBL[2])
{

 Building = "Building " + strBuilding + "\Lot "+ strPLot;
}

String arLHdr[0],arLValue[0];
arLHdr.append("Project Number:");arLValue.append(strPNum);
arLHdr.append("    Client:");arLValue.append(strPName);
//arLHdr.append("    Number");
arLHdr.append("    Reference Number:");arLValue.append(Building);
arLHdr.append("    Handing:");arLValue.append(strPHanding);
arLHdr.append("    Plan & Elevation:");arLValue.append(strPPlanElev);
arLHdr.append("    Project Name:");arLValue.append(strPAddressLn1);
arLHdr.append("    Address Line 2:");arLValue.append(strPAddressLn2);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Project Engineer:");arLValue.append(strPArchitect);
//arLHdr.append("Entekra Engineering Designer:");arLValue.append(strPDesigner);
//arLHdr.append("Entekra Engineering Checker:");arLValue.append(strPCheck);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Hardware Manufacturer:");arLValue.append(strPHardware);
arLHdr.append("EWP Supplier:");arLValue.append(strPIJoistSupplier);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("GA/Setting Out Designer:");arLValue.append(strPDesignDesigner);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Wall CAD File Number:");arLValue.append(strPNum+"_"+wallFileNumber);
arLHdr.append("  Wall Designer:");arLValue.append(strPWallDesigner);
arLHdr.append("  1st FL BottomPlate Treatment:");arLValue.append(strPBottomPLateTreatment);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Floor CAD File Number:");arLValue.append(strPNum+"_"+floorFileNumber);
arLHdr.append("  Floor Designer:");arLValue.append(strPFloorDesigner);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Stairs CAD File Number:");arLValue.append(strPNum+"_"+stairsFileNumber);
arLHdr.append("  Stairs Designer:");arLValue.append(strPStairsDesigner);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Roof CAD File Number:");arLValue.append(strPNum+"_"+roofFileNumber);
arLHdr.append("  Roof Designer:");arLValue.append(strPRoofDesigner);
arLHdr.append("  Detailing Spandrels:");arLValue.append(strPRoofSpandrels);

arLHdr.append(" ");arLValue.append("");


///////////////////////////////////////////////////////////////////////////////////////////////////// Configuration of right hand list /////////////////////////////////////////////////////////////////////////////////////////////////////

String arRHdr[0], arRDate[0], arRValue[0], arRENGDES[0], arRRevLetter[0], arRENGCHK[0];
arRHdr.append("Revision 0" + " - " + strRev0Date + " - Designed by: " + strDES0 + " & Checked by: " + strCheck0);arRDate.append(strRev0Date);arRValue.append(strRev0);arRENGDES.append(strDES0);arRRevLetter.append("0");arRENGCHK.append(strCheck0);
arRHdr.append("Revision A" + " - "+ strRev1Date + " -  Designed by: " + strDES1 + " & Checked by: " + strCheck1);arRDate.append(strRev1Date);arRValue.append(strRev1);arRENGDES.append(strDES1);arRRevLetter.append("A");arRENGCHK.append(strCheck1);
arRHdr.append("Revision B" + " - " +strRev2Date + " - Designed by: " + strDES2 + " & Checked by: " + strCheck2);arRDate.append(strRev2Date);arRValue.append(strRev2);arRENGDES.append(strDES2);arRRevLetter.append("B");arRENGCHK.append(strCheck2);
arRHdr.append("Revision C" + " - " + strRev3Date + " -  Designed by: " + strDES3 + " & Checked by: " + strCheck3);arRDate.append(strRev3Date);arRValue.append(strRev3);arRENGDES.append(strDES3);arRRevLetter.append("C");arRENGCHK.append(strCheck3);
arRHdr.append("Revision D" + " - " + strRev4Date + " -  Designed by: " + strDES4 + " & Checked by: " + strCheck4);arRDate.append(strRev4Date);arRValue.append(strRev4);arRENGDES.append(strDES4);arRRevLetter.append("D");arRENGCHK.append(strCheck4);
arRHdr.append("Revision E" + " - " + strRev5Date + " -  Designed by: " + strDES5 + " & Checked by: " + strCheck5);arRDate.append(strRev5Date);arRValue.append(strRev5);arRENGDES.append(strDES5);arRRevLetter.append("E");arRENGCHK.append(strCheck5);
arRHdr.append("Revision F" + " - " + strRev6Date + " -  Designed by: " + strDES6 + " & Checked by: " + strCheck6);arRDate.append(strRev6Date);arRValue.append(strRev6);arRENGDES.append(strDES6);arRRevLetter.append("F");arRENGCHK.append(strCheck6);
arRHdr.append("Revision G" + " - " + strRev7Date + " -  Designed by: " + strDES7 + " & Checked by: " + strCheck7);arRDate.append(strRev7Date);arRValue.append(strRev7);arRENGDES.append(strDES7);arRRevLetter.append("G");arRENGCHK.append(strCheck7);
arRHdr.append("Revision H" + " - " + strRev8Date + " -  Designed by: " + strDES8 + " & Checked by: " + strCheck8);arRDate.append(strRev8Date);arRValue.append(strRev8);arRENGDES.append(strDES8);arRRevLetter.append("H");arRENGCHK.append(strCheck8);
arRHdr.append("Revision I" + " - " + strRev9Date + " -  Designed by: " + strDES9 + " & Checked by: " + strCheck9);arRDate.append(strRev9Date);arRValue.append(strRev9);arRENGDES.append(strDES9);arRRevLetter.append("I");arRENGCHK.append(strCheck9);
arRHdr.append("Revision J" + " - " + strRev10Date + " -  Designed by: " + strDES10 + " & Checked by: " + strCheck10);arRDate.append(strRev10Date);arRValue.append(strRev10);arRENGDES.append(strDES10);arRRevLetter.append("J");arRENGCHK.append(strCheck10);
arRHdr.append("Revision K" + " - " + strRev11Date + " -  Designed by: " + strDES11 + " & Checked by: " + strCheck11);arRDate.append(strRev11Date);arRValue.append(strRev11);arRENGDES.append(strDES11);arRRevLetter.append("K");arRENGCHK.append(strCheck11);
arRHdr.append("Revision L" + " - " + strRev12Date + " -  Designed by: " + strDES12 + " & Checked by: " + strCheck12);arRDate.append(strRev12Date);arRValue.append(strRev12);arRENGDES.append(strDES12);arRRevLetter.append("L");arRENGCHK.append(strCheck12);
arRHdr.append("Revision M" + " - " + strRev13Date + " -  Designed by: " + strDES13 + " & Checked by: " + strCheck13);arRDate.append(strRev13Date);arRValue.append(strRev13);arRENGDES.append(strDES13);arRRevLetter.append("M");arRENGCHK.append(strCheck13);
arRHdr.append("Revision N" + " - " + strRev14Date + " -  Designed by: " + strDES14 + " & Checked by: " + strCheck14);arRDate.append(strRev14Date);arRValue.append(strRev14);arRENGDES.append(strDES14);arRRevLetter.append("N");arRENGCHK.append(strCheck14);
arRHdr.append("Revision P" + " - " + strRev15Date + " -  Designed by: " + strDES15 + " & Checked by: " + strCheck15);arRDate.append(strRev15Date);arRValue.append(strRev15);arRENGDES.append(strDES15);arRRevLetter.append("P");arRENGCHK.append(strCheck15);
arRHdr.append("Revision Q" + " - " + strRev16Date + " -  Designed by: " + strDES16 + " & Checked by: " + strCheck16);arRDate.append(strRev16Date);arRValue.append(strRev16);arRENGDES.append(strDES16);arRRevLetter.append("Q");arRENGCHK.append(strCheck16);
arRHdr.append("Revision R" + " - " + strRev17Date + " -  Designed by: " + strDES17 + " & Checked by: " + strCheck17);arRDate.append(strRev17Date);arRValue.append(strRev17);arRENGDES.append(strDES17);arRRevLetter.append("R");arRENGCHK.append(strCheck17);
//arRHdr.append("Revision S" + " - " + strRev18Date + " -  Designed by: " + strDES18 + " & Checked by: " + strCheck18);arRDate.append(strRev18Date);arRValue.append(strRev18);arRENGDES.append(strDES18);arRRevLetter.append("S");arRENGCHK.append(strCheck18);


///////////////////////////////////////////////////////////////////////////////////////////////////// Handling Table /////////////////////////////////////////////////////////////////////////////////////////////////////
//add Grips
double dpTblWidth1 = U(225);
if(_PtG.length() != 7)
{ 
	_PtG.setLength(7);
	_PtG[0] = ptRef + dpTblWidth1 * _XW;
	_PtG[1] = _PtG[0] + dpTblWidth1 * _XW;
	_PtG[2] = _PtG[1] + dpTblWidth1 * _XW;
	_PtG[3] = _PtG[2] + dpTblWidth1 * _XW;
	_PtG[4] = _PtG[3] + dpTblWidth1 * _XW;
	_PtG[5] = _PtG[4] + dpTblWidth1 * _XW;
	_PtG[6] = _PtG[5] + dpTblWidth1 * _XW;
}
Line lnG(ptRef, _XW);
for (int i = 0; i < _PtG.length(); i++)_PtG[i] = lnG.closestPointTo(_PtG[i]);

double dOffsetY = dTH * 2;

Point3d ptText1=ptRef+_XW*dTW-_YW*dTH;
Point3d ptText2=_PtG[0]+dTW*_XW-_YW*dTH;
LineSeg lnSeg1(ptRef,_PtG[6]);


Point3d ptText3=_PtG[1]+_XW*dTW-_YW*dTH;
Point3d ptText4 = _PtG[2] + _XW * dTW - _YW * dTH;
Point3d ptText5 = _PtG[3] + _XW * dTW - _YW * dTH;
Point3d ptText6 = _PtG[4] + _XW * dTW - _YW * dTH;
Point3d ptText7 = _PtG[5] + _XW * dTW - _YW * dTH;


if(dpTblWidth1>0)
{
	for(int i=0;i<arLHdr.length();i++)
	{
		String str1=arLHdr[i];
		String str2=arLValue[i];
		
		dp.draw(str1,ptText1,_XW,_YW,1,0);
		dp.draw(str2,ptText2,_XW,_YW,1,0);
		
		
	
		ptText1.transformBy(-_YW*dOffsetY);
		ptText2.transformBy(-_YW*dOffsetY);
		
		if(arLHdr.length()>=arRHdr.length())
		{
			dp.draw(	lnSeg1);
			lnSeg1.transformBy(-_YW*dOffsetY);
		}
	}
}

//int iLatestRev = -1;
String sLatestRevLetter = "";
String stLatestRev = "";
String stLatestRevDate = "";
String stLatestRevDesigner = "";
String stLatestRevChecker = "";



{
	for(int i=0;i<arRHdr.length();i++)
	{
		String str1=arRHdr[i];
		String str2=arRENGDES[i];
		String str3 = arRValue[i];
		String str4=arRDate[i];
		String str5 = arRRevLetter[i];
		String str6 = arRENGCHK[i];
		
		
		
		
		if(str3.length() > 0)
		{
			sLatestRevLetter = str5;
			stLatestRev = str3;
			stLatestRevDate = str4;
			stLatestRevDesigner = str2;
			
		}
		
		dp.draw(str1,ptText3,_XW,_YW,1,0);
		dp.draw(str3,ptText5,_XW,_YW,1,0);
	
		
		ptText3.transformBy(-_YW*dOffsetY);
		ptText4.transformBy(-_YW*dOffsetY);
		ptText5.transformBy(-_YW*dOffsetY);
	
		
		if(arRHdr.length()>arLHdr.length())
		{
			dp.draw(	lnSeg1);
			lnSeg1.transformBy(-_YW*dOffsetY);
		}
		
	}
}	

double dHT = _YW.dotProduct(_PtG[0] - lnSeg1.ptStart());
//boundary
PLine plRec;plRec.createRectangle(LineSeg(ptRef,lnSeg1.ptEnd()),_XW,_YW);
dp.draw(plRec);

//vertical lines
LineSeg lnSegCenter( _PtG[0], _PtG[0] - _YW * dHT);
dp.draw(lnSegCenter);
LineSeg lnSegCenter2( _PtG[1], _PtG[1] - _YW * dHT);
dp.draw(lnSegCenter2);
LineSeg lnSegCenter4( _PtG[3], _PtG[3] - _YW * dHT);
dp.draw(lnSegCenter4);


//Draw Header
LineSeg lnHdr(_Pt0, _PtG[6]);
PLine plHdr;plHdr.createRectangle(lnHdr,_XW,_YW);
dp.draw(plHdr);

dp.textHeight(dTH*3);
dp.color(1);
dp.draw("Project Information : "  + strPName + " - "+  strPNum + " " + Building + " " + strPHanding + " - " + strPPlanElev   + " - Rev:"+ sLatestRevLetter,lnHdr.ptMid(),_XW,_YW,0,0);
	
///////////////////////////////////////////////////////////////////////////////////////////////////// Assigning Properties to Project Settings /////////////////////////////////////////////////////////////////////////////////////////////////////

String newProjectNumber = strPNum + "_" + wallFileNumber;
if (strPFloor != "") newProjectNumber = strPNum + "_" + floorFileNumber;
else if (strPStairs != "") newProjectNumber = strPNum + "_" + stairsFileNumber;
else if (strPRoof != "") newProjectNumber = strPNum + "_" + roofFileNumber+" "+strPRoofSpandrels;


setProjectName(strPName);
setProjectNumber(newProjectNumber);



setProjectComment(Building + " "+ strPHanding);
setProjectUser(stLatestRevDesigner);
setProjectStreet(strPAddressLn1);
setProjectCity(strPAddressLn2);
setProjectRevision(sLatestRevLetter);

///////////////////////////////////////////////////////////////////////////////////////////////////// Configuring Maps /////////////////////////////////////////////////////////////////////////////////////////////////////

//Create a mapObject
Map mpProjectXData;
mpProjectXData.setMapName("mpProjectXData");
mpProjectXData.setString("stLatestRevisionDescription", stLatestRev);
mpProjectXData.setString("stLatestRevisionDate", stLatestRevDate);
mpProjectXData.setString("iLatestRevision", sLatestRevLetter);
mpProjectXData.setString("iLatestRevisionDesigner", stLatestRevDesigner);
mpProjectXData.setString("iLatestRevisionChecker", stLatestRevChecker);

for(int i=0;i<arLHdr.length();i++)
{
	mpProjectXData.appendString(arLHdr[i],arLValue[i]);
}

Map mpRevList;
mpRevList.setMapName("mpProjectRevisions");
mpRevList.setString("stLatestRevisionDescription", stLatestRev);
mpRevList.setString("stLatestRevisionDate", stLatestRevDate);
mpRevList.setString("iLatestRevision", sLatestRevLetter);
mpRevList.setString("iLatestRevisionDesigner", stLatestRevDesigner);
mpRevList.setString("iLatestRevisionChecker", stLatestRevChecker);

for(int i=0;i<arRHdr.length();i++)
{
	mpRevList.setString("mpRev" + String(i+1) + "\\Date", arRDate[i]);
	mpRevList.setString("mpRev" + String(i+1) + "\\Description", arRValue[i]);
	mpRevList.setString("mpRev" + String(i+1) + "\\Designed by", arRENGDES[i]);
	mpRevList.setString("mpRev" + String(i+1) + "\\Checked by", arRENGCHK[i]);
}

//arLHdr[0],arLValue[0];
Map mpProjetXGenData;
for(int i=0;i<arLHdr.length();i++)
{
	mpProjetXGenData.setString(arLHdr[i], arLValue[i]);
	
}



Map mp;
mp.setMap("mpProjectXData", mpProjectXData);
mp.setMap("mpXData", mpProjetXGenData);
mp.setMap("mpProjectRevisions", mpRevList);

MapObject moPD("MoProjectData","MoProjectData");
moPD.dbErase();

if(moPD.bIsValid())moPD.setMap(mp);
else moPD.dbCreate(mp);

setSubMapXProject("mpProjectXData", mp);




#End
#BeginThumbnail





















#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End