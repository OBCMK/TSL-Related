#Version 8
#BeginDescription
Modified by: Mick Kelly [mick.kelly@entekra.com]

Date: 20.12.2019-  version 2.14
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 14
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
* date: 20.12.2019
* version 2.14: Addition of Revisions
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


///////////////////////////////////////////////////////////////////////////////////////////////////// PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////

int strProp=0,nProp=0,dProp=0;
String arYN[]={"","Yes","No"};
//Values for Entekra

String arHanding[]={" ", "AD", "OD"};
String arFloorType[]={" ", "Truss", "I-Joist", "Solid"};
//Values for Entekra

String stCat = "GENERAL";

PropDouble dpTH(dProp++,U(10),T("Text Height"));
dpTH.setCategory(stCat);

stCat = "PROJECT DATA";

PropString strPNum(strProp++,"",T("Project Number"));
strPNum.setCategory(stCat);
strPNum.setDescription(T( "Only enter the project number into this Field.                                                             DO NOT include any suffix to the project number."  ));

PropString strPName(strProp++,sClient, T("Client"));
strPName.setCategory(stCat);
	
PropString strPLot(strProp++,"",T("Lot No."));
strPLot.setCategory(stCat);
strPLot.setDescription(T( "Only enter the Lot number into this field. Lot will be automatically added to this number.                                             If there is a need to add the description such as Building 4, then enter : 22 Building 4. This will then appear in the paperwork as Lot 22 Building 4."  ));

PropString strPHanding(strProp++,arHanding,T("Handing"));
strPHanding.setCategory(stCat);
PropString strPPlanElev(strProp++,"",T("Plan & Elevation"));
strPPlanElev.setCategory(stCat);
strPPlanElev.setDescription(T( "Ensure that you enter as follows: Plan X Elev X."  ));

PropString strPAddressLn1(strProp++,"",T("Address Line 1"));
strPAddressLn1.setCategory(stCat);
PropString strPAddressLn2(strProp++,"",T("Address Line 2"));
strPAddressLn2.setCategory(stCat);

stCat = "PROJECT TEAM";
PropString strPArchitect(strProp++,"",T( "Project Engineer"));
strPArchitect.setCategory(stCat);

stCat = "HARDWARE";
PropString strPHardware(strProp++,sHDRS, "Hardware Manufacturer");
strPHardware.setCategory(stCat);

stCat = "MATERIAL";
PropString strPMaterial(strProp++,"", "BottomPlate Treatment");
strPMaterial.setCategory(stCat);

stCat = "Design";
PropString strPDesignDesigner(strProp++,sUser,T("Entekra GA/Setting Out Designer"));
strPDesignDesigner.setCategory(stCat);

PropString strPDesignCheck(strProp++,sUser,T("Entekra GA/Setting Out Checker"));
strPDesignCheck.setCategory(stCat);

stCat = "Wall Engineering";
PropString strPWalls(strProp++,"", "Wall CAD File Number");
strPWalls.setCategory(stCat);
strPWalls.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));


PropString strPWallDesigner(strProp++,sUser,T("Entekra Wall Designer"));
strPWallDesigner.setCategory(stCat);
strPWallDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));


stCat = "Floor Engineering";

PropString strPFloor(strProp++,"", "Floor CAD File Number");
strPFloor.setCategory(stCat);
strPFloor.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));

PropString strPFloorDesigner(strProp++,sUser,T("Entekra Floor Designer"));
strPFloorDesigner.setCategory(stCat);
strPFloorDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));


stCat = "Stairs Engineering";

PropString strPStairs(strProp++,"", "Stairs CAD File Number");
strPStairs.setCategory(stCat);
strPStairs.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));

PropString strPStairsDesigner(strProp++,sUser,T("Entekra Stairs Designer"));
strPStairsDesigner.setCategory(stCat);
strPStairsDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));


stCat = "Roof Engineering";

PropString strPRoof(strProp++,"", "Roof CAD File Number");
strPRoof.setCategory(stCat);
strPRoof.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));

PropString strPRoofDesigner(strProp++,sUser,T("Entekra Roof Designer"));
strPRoofDesigner.setCategory(stCat);
strPRoofDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));


stCat = "ISSUE 0";
PropString strRev0Date(strProp++,"",T("R0_Date"));
strRev0Date.setCategory(stCat);
strRev0Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev0(strProp++,"",T("R0_Description"));
strRev0.setCategory(stCat);
PropString strDES0(strProp++,sUser,T("R0_Designed by"));
strDES0.setCategory(stCat);
PropString strCheck0(strProp++,sUser,T("R0_Checked by"));
strCheck0.setCategory(stCat);

stCat = "REVISIONS A";
PropString strRev1Date(strProp++,"",T("RA_Date"));
strRev1Date.setCategory(stCat);
strRev1Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev1(strProp++,"",T("RA_Description"));
strRev1.setCategory(stCat);
PropString strDES1(strProp++,sUser,T("RA_Designed by"));
strDES1.setCategory(stCat);
PropString strCheck1(strProp++,sUser,T("RA_Checked by"));
strCheck1.setCategory(stCat);

stCat = "REVISIONS B";
PropString strRev2Date(strProp++,"",T("RB_Date")+" ");
strRev2Date.setCategory(stCat);
strRev2Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev2(strProp++,"",T("RB_Description") + " ");
strRev2.setCategory(stCat);
PropString strDES2(strProp++,sUser,T("RB_Designed by"));
strDES2.setCategory(stCat);
PropString strCheck2(strProp++,sUser,T("RB_Checked by"));
strCheck2.setCategory(stCat);

stCat = "REVISIONS C";
PropString strRev3Date(strProp++,"",T("RC_Date")+"  ");
strRev3Date.setCategory(stCat);
strRev3Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev3(strProp++,"",T("RC_Description") + "  ");
strRev3.setCategory(stCat);
PropString strDES3(strProp++,sUser,T("RC_Designed by"));
strDES3.setCategory(stCat);
PropString strCheck3(strProp++,sUser,T("RC_Checked by"));
strCheck3.setCategory(stCat);

stCat = "REVISIONS D";
PropString strRev4Date(strProp++,"",T("RD_Date")+"   ");
strRev4Date.setCategory(stCat);
strRev4Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev4(strProp++,"",T("RD_Description") + "   ");
strRev4.setCategory(stCat);
PropString strDES4(strProp++,sUser,T("RD_Designed by"));
strDES4.setCategory(stCat);
PropString strCheck4(strProp++,sUser,T("RD_Checked by"));
strCheck4.setCategory(stCat);

stCat = "REVISIONS E";
PropString strRev5Date(strProp++,"",T("RE_Date")+"    ");
strRev5Date.setCategory(stCat);
strRev5Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev5(strProp++,"",T("RE_Description") + "    ");
strRev5.setCategory(stCat);
PropString strDES5(strProp++,sUser,T("RE_Designed by"));
strDES5.setCategory(stCat);
PropString strCheck5(strProp++,sUser,T("RE_Checked by"));
strCheck5.setCategory(stCat);

stCat = "REVISIONS F";
PropString strRev6Date(strProp++,"",T("RF_Date")+"     ");
strRev6Date.setCategory(stCat);
strRev6Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev6(strProp++,"",T("RF_Description") + "     ");
strRev6.setCategory(stCat);
PropString strDES6(strProp++,sUser,T("RF_Designed by"));
strDES6.setCategory(stCat);
PropString strCheck6(strProp++,sUser,T("RF_Checked by"));
strCheck6.setCategory(stCat);

stCat = "REVISIONS G";
PropString strRev7Date(strProp++,"",T("RG_Date")+"      ");
strRev7Date.setCategory(stCat);
strRev7Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev7(strProp++,"",T("RG_Description") + "      ");
strRev7.setCategory(stCat);
PropString strDES7(strProp++,sUser,T("RG_Designed by"));
strDES7.setCategory(stCat);
PropString strCheck7(strProp++,sUser,T("RG_Checked by"));
strCheck7.setCategory(stCat);

stCat = "REVISIONS H";
PropString strRev8Date(strProp++,"",T("RH_Date")+"       ");
strRev8Date.setCategory(stCat);
strRev8Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev8(strProp++,"",T("RH_Description") + "       ");
strRev8.setCategory(stCat);
PropString strDES8(strProp++,sUser,T("RH_Designed by"));
strDES8.setCategory(stCat);
PropString strCheck8(strProp++,sUser,T("RH_Checked by"));
strCheck8.setCategory(stCat);

stCat = "REVISIONS I";
PropString strRev9Date(strProp++,"",T("RI_Date")+"        ");
strRev9Date.setCategory(stCat);
strRev9Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev9(strProp++,"",T("RI_Description") + "        ");
strRev9.setCategory(stCat);
PropString strDES9(strProp++,sUser,T("RI_Designed by"));
strDES9.setCategory(stCat);
PropString strCheck9(strProp++,sUser,T("RI_Checked by"));
strCheck9.setCategory(stCat);

stCat = "REVISIONS J";
PropString strRev10Date(strProp++,"",T("RJ_Date")+"         ");
strRev10Date.setCategory(stCat);
strRev10Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev10(strProp++,"",T("RJ_Description") + "         ");
strRev10.setCategory(stCat);
PropString strDES10(strProp++,sUser,T("RJ_Designed by"));
strDES10.setCategory(stCat);
PropString strCheck10(strProp++,sUser,T("RJ_Checked by"));
strCheck10.setCategory(stCat);

stCat = "REVISIONS K";
PropString strRev11Date(strProp++,"",T("RK_Date")+"          ");
strRev11Date.setCategory(stCat);
strRev11Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev11(strProp++,"",T("RK_Description") + "          ");
strRev11.setCategory(stCat);
PropString strDES11(strProp++,sUser,T("RK_Designed by"));
strDES11.setCategory(stCat);
PropString strCheck11(strProp++,sUser,T("RK_Checked by"));
strCheck11.setCategory(stCat);

stCat = "REVISIONS L";
PropString strRev12Date(strProp++,"",T("RL_Date")+"           ");
strRev12Date.setCategory(stCat);
strRev12Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev12(strProp++,"",T("RL_Description") + "           ");
strRev12.setCategory(stCat);
PropString strDES12(strProp++,sUser,T("RL_Designed by"));
strDES12.setCategory(stCat);
PropString strCheck12(strProp++,sUser,T("RL_Checked by"));
strCheck12.setCategory(stCat);

stCat = "REVISIONS M";
PropString strRev13Date(strProp++,"",T("RM_Date")+"            ");
strRev13Date.setCategory(stCat);
strRev13Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev13(strProp++,"",T("RM_Description") + "            ");
strRev13.setCategory(stCat);
PropString strDES13(strProp++,sUser,T("RM_Designed by"));
strDES13.setCategory(stCat);
PropString strCheck13(strProp++,sUser,T("RM_Checked by"));
strCheck13.setCategory(stCat);

stCat = "REVISIONS N";
PropString strRev14Date(strProp++,"",T("RN_Date")+"             ");
strRev14Date.setCategory(stCat);
strRev14Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev14(strProp++,"",T("RN_Description") + "             ");
strRev14.setCategory(stCat);
PropString strDES14(strProp++,sUser,T("RN_Designed by"));
strDES14.setCategory(stCat);
PropString strCheck14(strProp++,sUser,T("RN_Checked by"));
strCheck14.setCategory(stCat);

stCat = "REVISIONS P";
PropString strRev15Date(strProp++,"",T("RP_Date")+"               ");
strRev15Date.setCategory(stCat);
strRev15Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev15(strProp++,"",T("RP_Description") + "               ");
strRev15.setCategory(stCat);
PropString strDES15(strProp++,sUser,T("RP_Designed by"));
strDES15.setCategory(stCat);
PropString strCheck15(strProp++,sUser,T("RP_Checked by"));
strCheck15.setCategory(stCat);

stCat = "REVISIONS Q";
PropString strRev16Date(strProp++,"",T("RQ_Date")+"              ");
strRev16Date.setCategory(stCat);
strRev16Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev16(strProp++,"",T("RQ_Description") + "              ");
strRev16.setCategory(stCat);
PropString strDES16(strProp++,sUser,T("RQ_Designed by"));
strDES16.setCategory(stCat);
PropString strCheck16(strProp++,sUser,T("RQ_Checked by"));
strCheck16.setCategory(stCat);

stCat = "REVISIONS R";
PropString strRev17Date(strProp++,"",T("RR_Date")+"                  ");
strRev17Date.setCategory(stCat);
strRev17Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev17(strProp++,"",T("RR_Description") + "                  ");
strRev17.setCategory(stCat);
PropString strDES17(strProp++,sUser,T("RR_Designed by"));
strDES17.setCategory(stCat);
PropString strCheck17(strProp++,sUser,T("RR_Checked by"));
strCheck17.setCategory(stCat);

stCat = "REVISIONS S";
PropString strRev18Date(strProp++,"",T("RS_Date")+"                ");
strRev18Date.setCategory(stCat);
strRev18Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev18(strProp++,"",T("RS_Description") + "                ");
strRev18.setCategory(stCat);
PropString strDES18(strProp++,sUser,T("RS_Designed by"));
strDES18.setCategory(stCat);
PropString strCheck18(strProp++,sUser,T("RS_Checked by"));
strCheck18.setCategory(stCat);


stCat = "REVISIONS T";
PropString strRev19Date(strProp++,"",T("RS_Date")+"                ");
strRev19Date.setCategory(stCat);
strRev19Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev19(strProp++,"",T("RS_Description") + "                ");
strRev19.setCategory(stCat);
PropString strDES19(strProp++,sUser,T("RS_Designed by"));
strDES19.setCategory(stCat);
PropString strCheck19(strProp++,sUser,T("RS_Checked by"));
strCheck19.setCategory(stCat);


stCat = "REVISIONS U";
PropString strRev20Date(strProp++,"",T("RS_Date")+"                ");
strRev20Date.setCategory(stCat);
strRev20Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev20(strProp++,"",T("RS_Description") + "                ");
strRev20.setCategory(stCat);
PropString strDES20(strProp++,sUser,T("RS_Designed by"));
strDES20.setCategory(stCat);
PropString strCheck20(strProp++,sUser,T("RS_Checked by"));
strCheck20.setCategory(stCat);

stCat = "REVISIONS V";
PropString strRev21Date(strProp++,"",T("RS_Date")+"                ");
strRev21Date.setCategory(stCat);
strRev21Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev21(strProp++,"",T("RS_Description") + "                ");
strRev21.setCategory(stCat);
PropString strDES21(strProp++,sUser,T("RS_Designed by"));
strDES21.setCategory(stCat);
PropString strCheck21(strProp++,sUser,T("RS_Checked by"));
strCheck21.setCategory(stCat);

stCat = "REVISIONS W";
PropString strRev22Date(strProp++,"",T("RS_Date")+"                ");
strRev22Date.setCategory(stCat);
strRev22Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev22(strProp++,"",T("RS_Description") + "                ");
strRev22.setCategory(stCat);
PropString strDES22(strProp++,sUser,T("RS_Designed by"));
strDES22.setCategory(stCat);
PropString strCheck22(strProp++,sUser,T("RS_Checked by"));
strCheck22.setCategory(stCat);

stCat = "REVISIONS X";
PropString strRev23Date(strProp++,"",T("RS_Date")+"                ");
strRev23Date.setCategory(stCat);
strRev23Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev23(strProp++,"",T("RS_Description") + "                ");
strRev23.setCategory(stCat);
PropString strDES23(strProp++,sUser,T("RS_Designed by"));
strDES23.setCategory(stCat);
PropString strCheck23(strProp++,sUser,T("RS_Checked by"));
strCheck23.setCategory(stCat);

stCat = "REVISIONS Y";
PropString strRev24Date(strProp++,"",T("RS_Date")+"                ");
strRev24Date.setCategory(stCat);
strRev24Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev24(strProp++,"",T("RS_Description") + "                ");
strRev24.setCategory(stCat);
PropString strDES24(strProp++,sUser,T("RS_Designed by"));
strDES24.setCategory(stCat);
PropString strCheck24(strProp++,sUser,T("RS_Checked by"));
strCheck24.setCategory(stCat);

stCat = "REVISIONS Z";
PropString strRev25Date(strProp++,"",T("RS_Date")+"                ");
strRev25Date.setCategory(stCat);
strRev25Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev25(strProp++,"",T("RS_Description") + "                ");
strRev25.setCategory(stCat);
PropString strDES25(strProp++,sUser,T("RS_Designed by"));
strDES25.setCategory(stCat);
PropString strCheck25(strProp++,sUser,T("RS_Checked by"));
strCheck25.setCategory(stCat);

stCat = "REVISIONS AA";
PropString strRev26Date(strProp++,"",T("RS_Date")+"                ");
strRev26Date.setCategory(stCat);
strRev26Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev26(strProp++,"",T("RS_Description") + "                ");
strRev26.setCategory(stCat);
PropString strDES26(strProp++,sUser,T("RS_Designed by"));
strDES26.setCategory(stCat);
PropString strCheck26(strProp++,sUser,T("RS_Checked by"));
strCheck26.setCategory(stCat);

stCat = "REVISIONS AB";
PropString strRev27Date(strProp++,"",T("RS_Date")+"                ");
strRev27Date.setCategory(stCat);
strRev27Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev27(strProp++,"",T("RS_Description") + "                ");
strRev27.setCategory(stCat);
PropString strDES27(strProp++,sUser,T("RS_Designed by"));
strDES27.setCategory(stCat);
PropString strCheck27(strProp++,sUser,T("RS_Checked by"));
strCheck27.setCategory(stCat);

stCat = "REVISIONS AC";
PropString strRev28Date(strProp++,"",T("RS_Date")+"                ");
strRev28Date.setCategory(stCat);
strRev28Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev28(strProp++,"",T("RS_Description") + "                ");
strRev28.setCategory(stCat);
PropString strDES28(strProp++,sUser,T("RS_Designed by"));
strDES28.setCategory(stCat);
PropString strCheck28(strProp++,sUser,T("RS_Checked by"));
strCheck28.setCategory(stCat);

stCat = "REVISIONS AD";
PropString strRev29Date(strProp++,"",T("RS_Date")+"                ");
strRev29Date.setCategory(stCat);
strRev29Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev29(strProp++,"",T("RS_Description") + "                ");
strRev29.setCategory(stCat);
PropString strDES29(strProp++,sUser,T("RS_Designed by"));
strDES29.setCategory(stCat);
PropString strCheck29(strProp++,sUser,T("RS_Checked by"));
strCheck29.setCategory(stCat);

stCat = "REVISIONS AE";
PropString strRev30Date(strProp++,"",T("RS_Date")+"                ");
strRev30Date.setCategory(stCat);
strRev30Date.setDescription(T( "Ensure that the date is entered as Day, Month, Year. For Example 08 May 2019. The Month must always be a text value."  ));
PropString strRev30(strProp++,"",T("RS_Description") + "                ");
strRev30.setCategory(stCat);
PropString strDES30(strProp++,sUser,T("RS_Designed by"));
strDES30.setCategory(stCat);
PropString strCheck30(strProp++,sUser,T("RS_Checked by"));
strCheck30.setCategory(stCat);


stCat = "Spacer";
PropString strSpacer(strProp++, "", T("Blank"));
strSpacer.setCategory(stCat);	strSpacer.setReadOnly(TRUE);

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

String arLHdr[0],arLValue[0];
arLHdr.append("Project Number:");arLValue.append(strPNum);
arLHdr.append("    Client:");arLValue.append(strPName);
arLHdr.append("    Lot Number:");arLValue.append(strPLot);
arLHdr.append("    Handing:");arLValue.append(strPHanding);
arLHdr.append("    Plan & Elevation:");arLValue.append(strPPlanElev);
arLHdr.append("    Address Line 1:");arLValue.append(strPAddressLn1);
arLHdr.append("    Address Line 2:");arLValue.append(strPAddressLn2);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Project Engineer:");arLValue.append(strPArchitect);
//arLHdr.append("Entekra Engineering Designer:");arLValue.append(strPDesigner);
//arLHdr.append("Entekra Engineering Checker:");arLValue.append(strPCheck);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Hardware Manufacturer:");arLValue.append(strPHardware);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("GA/Setting Out Designer:");arLValue.append(strPDesignDesigner);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Wall CAD File Number:");arLValue.append(strPNum+"_"+strPWalls);
arLHdr.append("  Wall Designer:");arLValue.append(strPWallDesigner);
arLHdr.append("  BottomPlate Treatment:");arLValue.append(strPMaterial);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Floor CAD File Number:");arLValue.append(strPNum+"_"+strPFloor);
arLHdr.append("  Floor Designer:");arLValue.append(strPFloorDesigner);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Stairs CAD File Number:");arLValue.append(strPNum+"_"+strPStairs);
arLHdr.append("  Stairs Designer:");arLValue.append(strPStairsDesigner);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Roof CAD File Number:");arLValue.append(strPNum+"_"+strPRoof);
arLHdr.append("  Roof Designer:");arLValue.append(strPRoofDesigner);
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
arRHdr.append("Revision S" + " - " + strRev18Date + " -  Designed by: " + strDES18 + " & Checked by: " + strCheck18);arRDate.append(strRev18Date);arRValue.append(strRev18);arRENGDES.append(strDES18);arRRevLetter.append("S");arRENGCHK.append(strCheck18);
arRHdr.append("Revision T" + " - " + strRev19Date + " -  Designed by: " + strDES19 + " & Checked by: " + strCheck19);arRDate.append(strRev19Date);arRValue.append(strRev19);arRENGDES.append(strDES19);arRRevLetter.append("S");arRENGCHK.append(strCheck19);
arRHdr.append("Revision U" + " - " + strRev20Date + " -  Designed by: " + strDES20 + " & Checked by: " + strCheck20);arRDate.append(strRev20Date);arRValue.append(strRev20);arRENGDES.append(strDES20);arRRevLetter.append("S");arRENGCHK.append(strCheck20);
arRHdr.append("Revision V" + " - " + strRev21Date + " -  Designed by: " + strDES21 + " & Checked by: " + strCheck21);arRDate.append(strRev21Date);arRValue.append(strRev21);arRENGDES.append(strDES21);arRRevLetter.append("S");arRENGCHK.append(strCheck21);
arRHdr.append("Revision W" + " - " + strRev22Date + " -  Designed by: " + strDES22 + " & Checked by: " + strCheck22);arRDate.append(strRev22Date);arRValue.append(strRev22);arRENGDES.append(strDES22);arRRevLetter.append("S");arRENGCHK.append(strCheck22);
arRHdr.append("Revision X" + " - " + strRev23Date + " -  Designed by: " + strDES23 + " & Checked by: " + strCheck23);arRDate.append(strRev23Date);arRValue.append(strRev23);arRENGDES.append(strDES23);arRRevLetter.append("S");arRENGCHK.append(strCheck23);
arRHdr.append("Revision Y" + " - " + strRev24Date + " -  Designed by: " + strDES24 + " & Checked by: " + strCheck24);arRDate.append(strRev24Date);arRValue.append(strRev24);arRENGDES.append(strDES24);arRRevLetter.append("S");arRENGCHK.append(strCheck24);
arRHdr.append("Revision Z" + " - " + strRev25Date + " -  Designed by: " + strDES25 + " & Checked by: " + strCheck25);arRDate.append(strRev25Date);arRValue.append(strRev25);arRENGDES.append(strDES25);arRRevLetter.append("S");arRENGCHK.append(strCheck25);
arRHdr.append("Revision AA" + " - " + strRev26Date + " -  Designed by: " + strDES26 + " & Checked by: " + strCheck26);arRDate.append(strRev26Date);arRValue.append(strRev26);arRENGDES.append(strDES26);arRRevLetter.append("S");arRENGCHK.append(strCheck26);
arRHdr.append("Revision AB" + " - " + strRev27Date + " -  Designed by: " + strDES27 + " & Checked by: " + strCheck27);arRDate.append(strRev27Date);arRValue.append(strRev27);arRENGDES.append(strDES27);arRRevLetter.append("S");arRENGCHK.append(strCheck27);
arRHdr.append("Revision AC" + " - " + strRev28Date + " -  Designed by: " + strDES28 + " & Checked by: " + strCheck28);arRDate.append(strRev28Date);arRValue.append(strRev28);arRENGDES.append(strDES28);arRRevLetter.append("S");arRENGCHK.append(strCheck28);
arRHdr.append("Revision AD" + " - " + strRev29Date + " -  Designed by: " + strDES29 + " & Checked by: " + strCheck29);arRDate.append(strRev29Date);arRValue.append(strRev29);arRENGDES.append(strDES29);arRRevLetter.append("S");arRENGCHK.append(strCheck29);
arRHdr.append("Revision AE" + " - " + strRev30Date + " -  Designed by: " + strDES30 + " & Checked by: " + strCheck30);arRDate.append(strRev30Date);arRValue.append(strRev30);arRENGDES.append(strDES30);arRRevLetter.append("S");arRENGCHK.append(strCheck30);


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
dp.draw("Project Information : "  + strPName + " - "+  strPNum + " - Lot "+ strPLot + " " + strPHanding + " - " + strPPlanElev   + " - Rev:"+ sLatestRevLetter,lnHdr.ptMid(),_XW,_YW,0,0);
	
///////////////////////////////////////////////////////////////////////////////////////////////////// Assigning Properties to Project Settings /////////////////////////////////////////////////////////////////////////////////////////////////////

setProjectName(strPName);
setProjectNumber(strPNum +"_"+strPWalls+strPFloor+strPStairs+strPRoof);
setProjectComment("Lot "+ strPLot + " "+ strPHanding + " - " + strPPlanElev);
setProjectUser(strPFloorDesigner + ""+strPWallDesigner+""+strPStairsDesigner+""+strPRoofDesigner);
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