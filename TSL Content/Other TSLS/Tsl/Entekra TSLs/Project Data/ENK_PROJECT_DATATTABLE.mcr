#Version 8
#BeginDescription


4.10 03/08/2022 Update group no with current delivery Author: Robert Pol
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 4
#MinorVersion 10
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

*Modified by: Mick Kelly (mick.kelly@entekra.com) & Anno Sportel
* date: 23.03.2020
* version 2.15: Changes made on the ordering of strings so we can easily add more with screwing up the current orders. Version number of the main TSL is not changing 
			   as I do not want this TSL updating existing drawings. 
*			   
* Modified by: Robert Pol (support.nl@hsbcad.com)
* date: 08.02.2021
* version 4.00: Split the revisions from project table.
*			   
* Modified by: Robert Pol (support.nl@hsbcad.com)
* date: 09.02.2021
* version 4.01: Remove redundant columns
*			   
* Modified by: Mick Kelly
* date: 26.02.2021
* version 4.02: Add Roof panels
*			   
* Modified by: Mick Kelly
* date: 05.03.2021
* version 4.03: Added new values for ProjectName
*			   
* Modified by: Mick Kelly
* date: 15.03.2021
* version 4.05: Change for Building & Lot Naming
*			   
* Modified by: Mick Kelly
* date: 15.03.2021
* version 4.06: Rename TSL
*			   
* Modified by: Mick Kelly
* date: 30.06.2021
* version 4.07: Change to Building/Lot naming conventions
*			   
* Modified by: Mick Kelly
* date: 23.07.2021
* version 4.08: Change to Lot name and how handing is shown in comment
*			   
* Modified by: Mick Kelly
* date: 29.08.2021
* version 4.09: Change to Lot name and how handing is shown in comment - changed to _
*/
// #Versions
//4.10 03/08/2022 Update group no with current delivery Author: Robert Pol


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

///////////////////////////////////////////////////////////////////////////////////////////////////// Read ProjectName XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathPM= _kPathHsbCompany+"\\Abbund\\ENKProjectName.xml";

String sFindPM=findFile(sPathPM);

if (sFindPM=="")
{
	reportNotice("\n ENK ProjectName does not exist.");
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
		if (mpUserPM.getString("ProjectName")!="ProjectName List")
			sUserPM.append(mpUserPM.getString("ProjectName"));
	}
}

if (sUserPM.length()==0)
{
	reportNotice("\n Enk ProjectName does not exist.");
	eraseInstance();
	return;
}


///////////////////////////////////////////////////////////////////////////////////////////////////// PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////

//int strProp=1,nProp=1,dProp=1;
String arYN[]={"","Yes","No"};
//Values for Entekra


String arBL[]={"","Single Residential","Multi-Family with Building No./Lot","Multi-Family with Building No./Group/Lot","Multi-Family by Building Name/Group/Lot","Multi-Family with Building No./Group","Multi-Family by Building Name/Group"};


String arHanding[]={" ", "AD", "OD"};
String arFloorType[]={" ", "Truss", "I-Joist", "Solid"};
String arSpandrels[]={" ", "Wall"};
//Values for Entekra

//String stCat = "GENERAL";

PropDouble dpTH(0,U(10),T("Text Height"));
dpTH.setCategory("GENERAL");

//tCat02 = "PROJECT DATA";

PropString strPNum(1,"",T("Project No."));
strPNum.setCategory("PROJECT NO");
strPNum.setDescription(T( "Only enter the project number into this Field.                                                             DO NOT include any suffix to the project number."  ));

PropString strPName(2,sClient, T("Client"));
strPName.setCategory("PROJECT CLIENT");

PropString strPAddressLn1(6,sUserPM,T("Project Name"));
strPAddressLn1.setCategory("PROJECT CLIENT");
PropString strPAddressLn2(7,"",T("Address Line 2"));
strPAddressLn2.setCategory("PROJECT CLIENT");

PropString strBL(98,arBL,T("Specify the type of Job this is."));
strBL.setCategory("PROJECT DATA");

PropString strPLot(3,"",T("Lot No."));
strPLot.setCategory("PROJECT DATA");
strPLot.setDescription(T( "Only enter the Lot number into this field. Lot will be automatically added to this number.                                             If there is a need to add the description such as Building 4, then enter : 22 Building 4. This will then appear in the paperwork as Lot 22 Building 4."  ));

PropString strBuilding(99,"",T("Building No. (Multi-Family)"));
strBuilding.setCategory("PROJECT DATA");
strBuilding.setDescription(T( "Only enter the Lot number into this field. Lot will be automatically added to this number.                                             If there is a need to add the description such as Building 4, then enter : 22 Building 4. This will then appear in the paperwork as Lot 22 Building 4."  ));

PropString strBuildingName(26,"",T("Building Name (Multi-Family)"));
strBuildingName.setCategory("PROJECT DATA");
strBuildingName.setDescription(T( ""  ));

PropString strPGroup(25,"",T("Group No."));
strPGroup.setCategory("PROJECT DATA");
strPGroup.setDescription(T( "Only enter the Group number into this field. Lot will be automatically added to this number.                                             If there is a need to add the description such as Building 4, then enter : 22 Building 4."  ));

PropString strPHanding(4,arHanding,T("Handing"));
strPHanding.setCategory("PROJECT DATA");
PropString strPPlanElev(5,"",T("Plan & Elevation"));
strPPlanElev.setCategory("PROJECT DATA");
strPPlanElev.setDescription(T( "Ensure that you enter as follows: Plan X Elev X."  ));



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
PropString strPWalls(13,"", "Wall CAD File No.");
strPWalls.setCategory("Wall Engineering");
strPWalls.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));


PropString strPWallDesigner(14,sUser,T("Wall Designer"));
strPWallDesigner.setCategory("Wall Engineering");
strPWallDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));

PropString strPBottomPLateTreatment(15,sBPT, "BottomPlate Treatment");
strPBottomPLateTreatment.setCategory("Wall Engineering");


//stCat = "Floor Engineering";

PropString strPFloor(16,"", "Floor CAD File No.");
strPFloor.setCategory("Floor Engineering");
strPFloor.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));

PropString strPFloorDesigner(17,sUser,T("Floor Designer"));
strPFloorDesigner.setCategory("Floor Engineering");
strPFloorDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));

//stCat = "Roof Panel Engineering";


PropString strPRoofP(23,"", "Roof Panels CAD File No.");
strPRoofP.setCategory("Roof Panel Engineering");
strPRoofP.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));

PropString strPRoofPDesigner(24,sUser,T("Roof Panels Designer"));
strPRoofPDesigner.setCategory("Roof Panel Engineering");
strPRoofPDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));




//stCat = "Stairs Engineering";

PropString strPStairs(18,"", "Stairs CAD File No.");
strPStairs.setCategory("Stairs Engineering");
strPStairs.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));

PropString strPStairsDesigner(19,sUser,T("Stairs Designer"));
strPStairsDesigner.setCategory("Stairs Engineering");
strPStairsDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));


//stCat = "Roof Engineering";

PropString strPRoof(20,"", "Roof Framing CAD File No.");
strPRoof.setCategory("Roof Framing Engineering");
strPRoof.setDescription(T( "Only enter the suffix number as per the Drawing register. This number will be automatically added to the Project Number. For example: entering a Project number of 181010 and a CAD File Number of 13 will result in 181010_13 appearing in the table."  ));

PropString strPRoofDesigner(21,sUser,T("Roof Framing Designer"));
strPRoofDesigner.setCategory("Roof Framing Engineering");
strPRoofDesigner.setDescription(T( "Only fill this out if this is the drawing that you are working in."  ));

PropString strPRoofSpandrels(22,arSpandrels,T("Select Walls if detailing Spandrels"));
strPRoofSpandrels.setCategory("Roof Framing Engineering");
strPRoofSpandrels.setDescription(T( "Only select this option if you are detailing Spandrels.."  ));

//stCat = "Roof Engineering";

///////////////////////////////////////////////////////////////////////////////////////////////////// Insertion /////////////////////////////////////////////////////////////////////////////////////////////////////
// bOnInsert
if (_bOnInsert){
	if(insertCycleCount()>1)eraseInstance();
	_Pt0=getPoint("\nSelect the upper left corner ot the table");
	showDialogOnce();
}

if (!_Map.hasEntity("HSB_G-ExportInformation") || !_Map.getEntity("HSB_G-ExportInformation").bIsValid())
{ 
	Entity arEntTsl[] = Group().collectEntities(TRUE, TslInst(), _kAllSpaces);
	for( int i=0;i<arEntTsl.length();i++ ){
		TslInst tsl = (TslInst)arEntTsl[i];
		if( !tsl.bIsValid() )
			continue;
		
		if (tsl.scriptName() == "HSB_G-ExportInformation")
		{
			_Entity.append(tsl);
			_Map.setEntity("HSB_G-ExportInformation", tsl);
		}
	}
}

if (_Map.hasEntity("HSB_G-ExportInformation") && _Map.getEntity("HSB_G-ExportInformation").bIsValid())
{
	setDependencyOnEntity(_Map.getEntity("HSB_G-ExportInformation"));
}

if (_Map.getEntity("HSB_G-ExportInformation").bIsValid())
{
	Map projectMapXDelivery = subMapXProject("Hsb_Delivery");
	String currentDelivery = projectMapXDelivery.getString("DELIVERY");
	if (currentDelivery.length() >0)
	{
		strPGroup.set(currentDelivery);
	}
}
///////////////////////////////////////////////////////////////////////////////////////////////////// Handling Display and Text /////////////////////////////////////////////////////////////////////////////////////////////////////

Display dp(-1);
dp.dimStyle("Entekra Design");

Display dp2(9);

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

String wallFileNumber = strPWalls + "_W";
String floorFileNumber = strPFloor + "_FP";
String stairsFileNumber = strPStairs + "_ST";
String roofFileNumber = strPRoof + "_R";
String roofPFileNumber = strPRoofP + "_RP";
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

 Building = "Building" + strBuilding + "\Lot "+ strPLot;
}
if(strBL==arBL[3])
{

 Building = "Building" + strBuilding + "\Group"+ strPGroup + "\Lot "+ strPLot;
}

if(strBL==arBL[4])
{

 Building = strBuildingName + "\Group"+ strPGroup + "\Lot "+ strPLot;
}
if(strBL==arBL[5])
{

 Building = "Building" + strBuilding + "\Group"+ strPGroup;
}

if(strBL==arBL[6])
{

 Building = strBuildingName + "\Group"+ strPGroup;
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
arLHdr.append("Roof Panel CAD File Number:");arLValue.append(strPNum+"_"+roofPFileNumber);
arLHdr.append("  Roof Panel Designer:");arLValue.append(strPRoofPDesigner);

arLHdr.append(" ");arLValue.append("");
arLHdr.append("Stairs CAD File Number:");arLValue.append(strPNum+"_"+stairsFileNumber);
arLHdr.append("  Stairs Designer:");arLValue.append(strPStairsDesigner);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Roof Framing CAD File Number:");arLValue.append(strPNum+"_"+roofFileNumber);
arLHdr.append("  Roof Framing Designer:");arLValue.append(strPRoofDesigner);
arLHdr.append("  Detailing Spandrels:");arLValue.append(strPRoofSpandrels);


arLHdr.append(" ");arLValue.append("");


///////////////////////////////////////////////////////////////////////////////////////////////////// Configuration of right hand list /////////////////////////////////////////////////////////////////////////////////////////////////////

String arRHdr[0], arRDate[0], arRValue[0], arRENGDES[0], arRRevLetter[0], arRENGCHK[0];


///////////////////////////////////////////////////////////////////////////////////////////////////// Handling Table /////////////////////////////////////////////////////////////////////////////////////////////////////
//add Grips
double dpTblWidth1 = U(225);
if(_PtG.length() != 2)
{ 
	_PtG.setLength(2);
	_PtG[0] = ptRef + dpTblWidth1 * _XW;
	_PtG[1] = _PtG[0] + dpTblWidth1 * _XW;
//	_PtG[2] = _PtG[1] + dpTblWidth1 * _XW;
//	_PtG[3] = _PtG[2] + dpTblWidth1 * _XW;
//	_PtG[4] = _PtG[3] + dpTblWidth1 * _XW;
//	_PtG[5] = _PtG[4] + dpTblWidth1 * _XW;
//	_PtG[6] = _PtG[5] + dpTblWidth1 * _XW;
}
Line lnG(ptRef, _XW);
for (int i = 0; i < _PtG.length(); i++)_PtG[i] = lnG.closestPointTo(_PtG[i]);

double dOffsetY = dTH * 2;

Point3d ptText1=ptRef+_XW*dTW-_YW*dTH;
Point3d ptText2=_PtG[0]+dTW*_XW-_YW*dTH;
LineSeg lnSeg1(ptRef,_PtG[1]);


Point3d ptText3=_PtG[1]+_XW*dTW-_YW*dTH;
Point3d ptText4 = _PtG[1] + _XW * dTW - _YW * dTH;
//Point3d ptText5 = _PtG[3] + _XW * dTW - _YW * dTH;
//Point3d ptText6 = _PtG[4] + _XW * dTW - _YW * dTH;
//Point3d ptText7 = _PtG[5] + _XW * dTW - _YW * dTH;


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
			dp2.draw(	lnSeg1);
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



//{
//	for(int i=0;i<arRHdr.length();i++)
//	{
//		String str1=arRHdr[i];
//		String str2=arRENGDES[i];
//		String str3 = arRValue[i];
//		String str4=arRDate[i];
//		String str5 = arRRevLetter[i];
//		String str6 = arRENGCHK[i];
//		
//		
//		
//		
//		if(str3.length() > 0)
//		{
//			sLatestRevLetter = str5;
//			stLatestRev = str3;
//			stLatestRevDate = str4;
//			stLatestRevDesigner = str2;
//			
//		}
//		
//		dp.draw(str1,ptText3,_XW,_YW,1,0);
//		dp.draw(str3,ptText5,_XW,_YW,1,0);
//	
//		
//		ptText3.transformBy(-_YW*dOffsetY);
//		ptText4.transformBy(-_YW*dOffsetY);
//		ptText5.transformBy(-_YW*dOffsetY);
//	
//		
//		if(arRHdr.length()>arLHdr.length())
//		{
//			dp.draw(	lnSeg1);
//			lnSeg1.transformBy(-_YW*dOffsetY);
//		}
//		
//	}
//}	

double dHT = _YW.dotProduct(_PtG[0] - lnSeg1.ptStart());
//boundary
PLine plRec;plRec.createRectangle(LineSeg(ptRef,lnSeg1.ptEnd()),_XW,_YW);
dp2.draw(plRec);

//vertical lines
LineSeg lnSegCenter( _PtG[0], _PtG[0] - _YW * dHT);
dp2.draw(lnSegCenter);
LineSeg lnSegCenter2( _PtG[1], _PtG[1] - _YW * dHT);
dp2.draw(lnSegCenter2);
//LineSeg lnSegCenter4( _PtG[3], _PtG[3] - _YW * dHT);
//dp.draw(lnSegCenter4);


//Draw Header
LineSeg lnHdr(_Pt0, _PtG[1]);
PLine plHdr;plHdr.createRectangle(lnHdr,_XW,_YW);
dp2.draw(plHdr);

dp.textHeight(dTH*3);
dp.color(1);
dp.draw(T("|Project Information|"), lnHdr.ptMid(),_XW,_YW,0,0);
	
///////////////////////////////////////////////////////////////////////////////////////////////////// Assigning Properties to Project Settings /////////////////////////////////////////////////////////////////////////////////////////////////////

String newProjectNumber = strPNum + "_" + wallFileNumber;
if (strPFloor != "") newProjectNumber = strPNum + "_" + floorFileNumber;
else if (strPStairs != "") newProjectNumber = strPNum + "_" + stairsFileNumber;
else if (strPRoof != "") newProjectNumber = strPNum + "_" + roofFileNumber+" "+strPRoofSpandrels;
else if (strPRoofP != "") newProjectNumber = strPNum + "_" + roofPFileNumber;
String FinalProjectNumber = newProjectNumber;
if (strPName == "_Live Test Location") FinalProjectNumber = "DNU"+newProjectNumber;

setProjectName(strPName);
setProjectNumber(FinalProjectNumber);

setProjectComment(Building + "_"+ strPHanding);
//setProjectUser(stLatestRevDesigner);
setProjectStreet(strPAddressLn1);
setProjectCity(strPAddressLn2);

///////////////////////////////////////////////////////////////////////////////////////////////////// Configuring Maps /////////////////////////////////////////////////////////////////////////////////////////////////////

//Create a mapObject
MapObject moPD("MoProjectData", "MoProjectData");
Map mp;
if (! moPD.bIsValid())
{
	moPD.dbCreate(mp);
}
	
//Create a mapObject
mp = moPD.map();
Map mpProjectXData = mp.getMap("mpProjectXData");
mpProjectXData.setMapName("mpProjectXData");

for(int i=0;i<arLHdr.length();i++)
{
	mpProjectXData.appendString(arLHdr[i],arLValue[i]);
}

//arLHdr[0],arLValue[0];
Map mpProjetXGenData = mp.getMap("mpXData");
for(int i=0;i<arLHdr.length();i++)
{
	mpProjetXGenData.setString(arLHdr[i], arLValue[i]);
	
}


mp.setMap("mpProjectXData", mpProjectXData);
mp.setMap("mpXData", mpProjetXGenData);


moPD.setMap(mp);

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
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Update group no with current delivery" />
      <int nm="MAJORVERSION" vl="4" />
      <int nm="MINORVERSION" vl="10" />
      <str nm="DATE" vl="8/3/2022 11:54:43 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End