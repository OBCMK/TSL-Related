#Version 8
#BeginDescription
Modified by: Mick Kelly [mick.kelly@entekra.com]

Date: 05.03.2019  -  version 2.2
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 2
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
*/

//Units
Unit(1,"inch");
//Tolerance
double dTolerance=.01;

///////////////////////////////////////////////////////////////////////////////////////////////////// PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////

int strProp=0,nProp=0,dProp=0;
String arYN[]={"Yes","No"};
//Values for Entekra
String arCustomer[]={" ","New Client","Beazer Homes","DR Horton","Lennar Homes","Perennial Builders", "UC Construction","Van Daele Homes","KB Homes"};
String arDesignDeptDesigner[] ={" ", "New User","Micheal Symth"};
String arEngineeringDeptDesigner[] ={" ", "New Engineering Designer","Aaron Smith", "Corey McAree","Donal Morgan","Gerard McArdle","Ian O Neill","Martin Kieran","Padraig MCArdle","Stephen Daly","Stephen Kerr"};
String arEngineeringDepthChecker[] ={ " ","New Engineering Checker","Aaron Smith", "Corey McAree","Donal Morgan","Gerard McArdle","Ian O Neill","Martin Kieran","Padraig MCArdle","Stephen Daly","Stephen Kerr"};
String arHanding[]={" ", "AD", "OD"};
String arHardwareSupplier[]={" ","New Hardware Manufacturer", "Simpson Strong-Tie Products", "USP"};

String stCat = "GENERAL";

PropString strDim(strProp++,"Entekra Design",T("Dim Style"));
strDim.setCategory(stCat);
PropDouble dpTH(dProp++,U(10),T("Text Height"));
dpTH.setCategory(stCat);

stCat = "PROJECT DATA";

PropString strPNum(strProp++,"",T("Project Number"));
strPNum.setCategory(stCat);
PropString strPName(strProp++,arCustomer, T("Client"));
strPName.setCategory(stCat);

PropString strNewClient (strProp++, "**New Client**","   "+T("New Client"));
strNewClient.setCategory(stCat);
strNewClient.setDescription(T("Please enter the New Client name if it does not already exist in the client list."));
	
PropString strPLot(strProp++,"",T("Lot No."));
strPLot.setCategory(stCat);
PropString strPHanding(strProp++,arHanding,T("Handing"));
strPHanding.setCategory(stCat);
PropString strPPlanElev(strProp++,"",T("Plan & Elevation"));
strPPlanElev.setCategory(stCat);

PropString strPAddressLn1(strProp++,"",T("Address Line 1"));
strPAddressLn1.setCategory(stCat);
PropString strPAddressLn2(strProp++,"",T("Address Line 2"));
strPAddressLn2.setCategory(stCat);

stCat = "DESIGN TEAM";
PropString strPArchitect(strProp++,"",T( "Project Engineer"));
strPArchitect.setCategory(stCat);

PropString strPDesigner(strProp++,arEngineeringDeptDesigner,T("Entekra Engineering Designer"));
strPDesigner.setCategory(stCat);
PropString strNewEngineeringDesigner (strProp++, "**New Engineering Designer**","   "+T("New Engineering Designer"));
strNewEngineeringDesigner.setCategory(stCat);
strNewEngineeringDesigner.setDescription(T("Please enter your name if it does not already exist in the Engineering Designer list."));

PropString strPCheck(strProp++,arEngineeringDepthChecker,T("Entekra Engineering Checker"));
strPCheck.setCategory(stCat);
PropString strNewEngineeringChecker (strProp++, "**New Engineering Checker**","   "+T("New Engineering Checker"));
strNewEngineeringChecker.setCategory(stCat);
strNewEngineeringChecker.setDescription(T("Please enter your name if it does not already exist in the Engineering Checker list."));


stCat = "HARDWARE";
PropString strPHardware(strProp++,arHardwareSupplier, "Hardware Manufacturer");
strPHardware.setCategory(stCat);
PropString strNewHardwareManufacturer (strProp++, "**New Hardware Manufacturer**","   "+T("New Hardware Manufacturer"));
strNewHardwareManufacturer.setCategory(stCat);
strNewHardwareManufacturer.setDescription(T("Please enter the new Hardware Manufacturer name if it does not already exist in the Hardware Manufacturer list."));

stCat = "DEFAULT WALL NAILING";
PropString strNailTypeFraming(strProp++,"8d (3 1/4\" x 0.131)", "Wall Framing Nail Type");
strNailTypeFraming.setCategory(stCat);
PropString strNailType(strProp++,"8d (2 1/2\" x 0.131)", "Wall Sheathing Nail Type");
strNailType.setCategory(stCat);
PropDouble dWallEdge(dProp++,U(6),"Wall Edge Nail Spacing");
dWallEdge.setFormat(_kNone);
dWallEdge.setCategory(stCat);
PropDouble dWallField(dProp++,U(12),"Wall Field Nail Spacing");
dWallField.setFormat(_kNone);
dWallField.setCategory(stCat);

stCat = "DEFAULT FLOOR NAILING";
PropString strFloorNailType(strProp++,"8d (2 1/2\" x 0.131)", "Floor Sheathing Nail Type");
strFloorNailType.setCategory(stCat);
PropDouble dFloorEdge(dProp++,U(6),"Floor Edge Nail Spacing");
dFloorEdge.setFormat(_kNone);
dFloorEdge.setCategory(stCat);
PropDouble dFloorField(dProp++,U(12),"Floor Field Nail Spacing");
dFloorField.setFormat(_kNone);
dFloorField.setCategory(stCat);

stCat = "REVISIONS 1";
PropString strRev1Date(strProp++,"",T("Date"));
strRev1Date.setCategory(stCat);
PropString strRev1(strProp++,"",T("Description"));
strRev1.setCategory(stCat);
PropString strDES1(strProp++,arEngineeringDeptDesigner,T("R1 Designed by"));
strDES1.setCategory(stCat);
PropString strCheck1(strProp++,arEngineeringDepthChecker,T("R1 Checked by"));
strCheck1.setCategory(stCat);

stCat = "REVISIONS 2";
PropString strRev2Date(strProp++,"",T("Date")+" ");
strRev2Date.setCategory(stCat);
PropString strRev2(strProp++,"",T("Description") + " ");
strRev2.setCategory(stCat);
PropString strDES2(strProp++,arEngineeringDeptDesigner,T("R2 Designed by"));
strDES2.setCategory(stCat);
PropString strCheck2(strProp++,arEngineeringDepthChecker,T("R2 Checked by"));
strCheck2.setCategory(stCat);

stCat = "REVISIONS 3";
PropString strRev3Date(strProp++,"",T("Date")+"  ");
strRev3Date.setCategory(stCat);
PropString strRev3(strProp++,"",T("Description") + "  ");
strRev3.setCategory(stCat);
PropString strDES3(strProp++,arEngineeringDeptDesigner,T("R3 Designed by"));
strDES3.setCategory(stCat);
PropString strCheck3(strProp++,arEngineeringDepthChecker,T("R3 Checked by"));
strCheck3.setCategory(stCat);

stCat = "REVISIONS 4";
PropString strRev4Date(strProp++,"",T("Date")+"   ");
strRev4Date.setCategory(stCat);
PropString strRev4(strProp++,"",T("Description") + "   ");
strRev4.setCategory(stCat);
PropString strDES4(strProp++,arEngineeringDeptDesigner,T("R4 Designed by"));
strDES4.setCategory(stCat);
PropString strCheck4(strProp++,arEngineeringDepthChecker,T("R4Checked by"));
strCheck4.setCategory(stCat);

stCat = "REVISIONS 5";
PropString strRev5Date(strProp++,"",T("Date")+"    ");
strRev5Date.setCategory(stCat);
PropString strRev5(strProp++,"",T("Description") + "    ");
strRev5.setCategory(stCat);
PropString strDES5(strProp++,arEngineeringDeptDesigner,T("R5 Designed by"));
strDES5.setCategory(stCat);
PropString strCheck5(strProp++,arEngineeringDepthChecker,T("R5 Checked by"));
strCheck5.setCategory(stCat);

stCat = "REVISIONS 6";
PropString strRev6Date(strProp++,"",T("Date")+"     ");
strRev6Date.setCategory(stCat);
PropString strRev6(strProp++,"",T("Description") + "     ");
strRev6.setCategory(stCat);
PropString strDES6(strProp++,arEngineeringDeptDesigner,T("R6 Designed by"));
strDES6.setCategory(stCat);
PropString strCheck6(strProp++,arEngineeringDepthChecker,T("R6 Checked by"));
strCheck6.setCategory(stCat);

stCat = "REVISIONS 7";
PropString strRev7Date(strProp++,"",T("Date")+"      ");
strRev7Date.setCategory(stCat);
PropString strRev7(strProp++,"",T("Description") + "      ");
strRev7.setCategory(stCat);
PropString strDES7(strProp++,arEngineeringDeptDesigner,T("R7 Designed by"));
strDES7.setCategory(stCat);
PropString strCheck7(strProp++,arEngineeringDepthChecker,T("R7 Checked by"));
strCheck7.setCategory(stCat);

stCat = "REVISIONS 8";
PropString strRev8Date(strProp++,"",T("Date")+"       ");
strRev8Date.setCategory(stCat);
PropString strRev8(strProp++,"",T("Description") + "       ");
strRev8.setCategory(stCat);
PropString strDES8(strProp++,arEngineeringDeptDesigner,T("R8 Designed by"));
strDES8.setCategory(stCat);
PropString strCheck8(strProp++,arEngineeringDepthChecker,T("R8 Checked by"));
strCheck8.setCategory(stCat);

stCat = "REVISIONS 9";
PropString strRev9Date(strProp++,"",T("Date")+"        ");
strRev9Date.setCategory(stCat);
PropString strRev9(strProp++,"",T("Description") + "        ");
strRev9.setCategory(stCat);
PropString strDES9(strProp++,arEngineeringDeptDesigner,T("R9 Designed by"));
strDES9.setCategory(stCat);
PropString strCheck9(strProp++,arEngineeringDepthChecker,T("R9 Checked by"));
strCheck9.setCategory(stCat);

stCat = "REVISIONS 10";
PropString strRev10Date(strProp++,"",T("Date")+"         ");
strRev10Date.setCategory(stCat);
PropString strRev10(strProp++,"",T("Description") + "         ");
strRev10.setCategory(stCat);
PropString strDES10(strProp++,arEngineeringDeptDesigner,T("R10 Designed by"));
strDES10.setCategory(stCat);
PropString strCheck10(strProp++,arEngineeringDepthChecker,T("R10 Checked by"));
strCheck10.setCategory(stCat);

stCat = "REVISIONS 11";
PropString strRev11Date(strProp++,"",T("Date")+"          ");
strRev11Date.setCategory(stCat);
PropString strRev11(strProp++,"",T("Description") + "          ");
strRev11.setCategory(stCat);
PropString strDES11(strProp++,arEngineeringDeptDesigner,T("R11 Designed by"));
strDES11.setCategory(stCat);
PropString strCheck11(strProp++,arEngineeringDepthChecker,T("R11 Checked by"));
strCheck11.setCategory(stCat);

stCat = "REVISIONS 12";
PropString strRev12Date(strProp++,"",T("Date")+"           ");
strRev12Date.setCategory(stCat);
PropString strRev12(strProp++,"",T("Description") + "           ");
strRev12.setCategory(stCat);
PropString strDES12(strProp++,arEngineeringDeptDesigner,T("R12 Designed by"));
strDES12.setCategory(stCat);
PropString strCheck12(strProp++,arEngineeringDepthChecker,T("R12 Checked by"));
strCheck12.setCategory(stCat);

stCat = "REVISIONS 13";
PropString strRev13Date(strProp++,"",T("Date")+"            ");
strRev13Date.setCategory(stCat);
PropString strRev13(strProp++,"",T("Description") + "            ");
strRev13.setCategory(stCat);
PropString strDES13(strProp++,arEngineeringDeptDesigner,T("R13 Designed by"));
strDES13.setCategory(stCat);
PropString strCheck13(strProp++,arEngineeringDepthChecker,T("R13 Checked by"));
strCheck13.setCategory(stCat);

stCat = "REVISIONS 14";
PropString strRev14Date(strProp++,"",T("Date")+"             ");
strRev14Date.setCategory(stCat);
PropString strRev14(strProp++,"",T("Description") + "             ");
strRev14.setCategory(stCat);
PropString strDES14(strProp++,arEngineeringDeptDesigner,T("R14 Designed by"));
strDES14.setCategory(stCat);
PropString strCheck14(strProp++,arEngineeringDepthChecker,T("R14 Checked by"));
strCheck14.setCategory(stCat);

stCat = "REVISIONS 15";
PropString strRev15Date(strProp++,"",T("Date")+"               ");
strRev15Date.setCategory(stCat);
PropString strRev15(strProp++,"",T("Description") + "               ");
strRev15.setCategory(stCat);
PropString strDES15(strProp++,arEngineeringDeptDesigner,T("R15 Designed by"));
strDES15.setCategory(stCat);
PropString strCheck15(strProp++,arEngineeringDepthChecker,T("R15 Checked by"));
strCheck15.setCategory(stCat);

stCat = "REVISIONS 16";
PropString strRev16Date(strProp++,"",T("Date")+"              ");
strRev16Date.setCategory(stCat);
PropString strRev16(strProp++,"",T("Description") + "              ");
strRev16.setCategory(stCat);
PropString strDES16(strProp++,arEngineeringDeptDesigner,T("R16 Designed by"));
strDES16.setCategory(stCat);
PropString strCheck16(strProp++,arEngineeringDepthChecker,T("R16 Checked by"));
strCheck16.setCategory(stCat);

stCat = "REVISIONS 17";
PropString strRev17Date(strProp++,"",T("Date")+"                  ");
strRev17Date.setCategory(stCat);
PropString strRev17(strProp++,"",T("Description") + "                  ");
strRev17.setCategory(stCat);
PropString strDES17(strProp++,arEngineeringDeptDesigner,T("R17 Designed by"));
strDES17.setCategory(stCat);
PropString strCheck17(strProp++,arEngineeringDepthChecker,T("R17 Checked by"));
strCheck17.setCategory(stCat);

stCat = "REVISIONS 18";
PropString strRev18Date(strProp++,"",T("Date")+"                ");
strRev18Date.setCategory(stCat);
PropString strRev18(strProp++,"",T("Description") + "                ");
strRev18.setCategory(stCat);
PropString strDES18(strProp++,arEngineeringDeptDesigner,T("R18 Designed by"));
strDES18.setCategory(stCat);
PropString strCheck18(strProp++,arEngineeringDepthChecker,T("R18 Checked by"));
strCheck18.setCategory(stCat);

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

/////////////////////////////////////////////////////////////////////////////////////// Configuration for setting other values //////////////////////////////////////////////////////////////////////////////////////
//Handle the option for adding in new options if it doesnt exist within the pull downs
String strProjectName;
		if (arCustomer.find(strPName, 0)==1)
			strProjectName=strNewClient;
			else
			strProjectName = strPName;
			
String strEngineeringDesigner;
		if (arEngineeringDeptDesigner.find(strPDesigner, 0)==1)
			strEngineeringDesigner=strNewEngineeringDesigner;
			else
			strEngineeringDesigner = strPDesigner;

String strEngineeringChecker;
		if (arEngineeringDepthChecker.find(strPCheck, 0)==1)
			strEngineeringChecker=strNewEngineeringChecker;
			else
			strEngineeringChecker = strPCheck;
			
String NewstrHardwareManufacturer;
		if (arHardwareSupplier.find(strPHardware, 0)==1)
			NewstrHardwareManufacturer=strNewHardwareManufacturer;
			else
			NewstrHardwareManufacturer = strPHardware;

///////////////////////////////////////////////////////////////////////////////////////////////////// Handling Display and Text /////////////////////////////////////////////////////////////////////////////////////////////////////

Display dp(-1);
dp.dimStyle(strDim);



double dTW=dp.textLengthForStyle("TT",strDim);
double dTH=dp.textHeightForStyle("TT",strDim);
double dRatio = dTH/dTW;
if(dpTH>0)
{
	dp.textHeight(dpTH);
	dTH=dpTH;
	dTW=dTH*dRatio;
}

Point3d ptRef=_Pt0- 4*dTH*_YW;

///////////////////////////////////////////////////////////////////////////////////////////////////// Configuration of Left Hand List /////////////////////////////////////////////////////////////////////////////////////////////////////

String arLHdr[0],arLValue[0];
arLHdr.append("Project Number:");arLValue.append(strPNum);
arLHdr.append("Client:");arLValue.append(strProjectName);
arLHdr.append("Lot Number:");arLValue.append(strPLot);
arLHdr.append("Handing:");arLValue.append(strPHanding);
arLHdr.append("Plan & Elevation:");arLValue.append(strPPlanElev);
arLHdr.append("Address Line 1:");arLValue.append(strPAddressLn1);
arLHdr.append("Address Line 2:");arLValue.append(strPAddressLn2);
arLHdr.append("");arLValue.append(strSpacer);
arLHdr.append("Project Engineer:");arLValue.append(strPArchitect);
arLHdr.append("");arLValue.append(strSpacer);
arLHdr.append("Entekra Engineering Designer:");arLValue.append(strEngineeringDesigner);
arLHdr.append("Entekra Engineering Checker:");arLValue.append(strEngineeringChecker);
arLHdr.append("");arLValue.append(strSpacer);
arLHdr.append("Hardware Manufacturer:");arLValue.append(NewstrHardwareManufacturer);
arLHdr.append("");arLValue.append(strSpacer);
arLHdr.append("Wall Framing Nail:");arLValue.append(strNailTypeFraming);
arLHdr.append("Wall Sheathing Nail:");arLValue.append(strNailType);
arLHdr.append("Wall Edge Nail Spacing"); arLValue.append( dWallEdge+"\"");
arLHdr.append("Wall Field Nail Spacing"); arLValue.append(dWallField+"\"");
arLHdr.append("");arLValue.append(strSpacer);
arLHdr.append("Floor Sheathing Nail");arLValue.append(strFloorNailType);
arLHdr.append("Floor Edge Nail Spacing"); arLValue.append( dFloorEdge+"\"");
arLHdr.append("Floor Field Nail Spacing"); arLValue.append(dFloorField +"\"");

///////////////////////////////////////////////////////////////////////////////////////////////////// Configuration of right hand list /////////////////////////////////////////////////////////////////////////////////////////////////////

String arRHdr[0], arRDate[0], arRValue[0], arRENGDES[0];
arRHdr.append("Revision 1" + " - "+ strRev1Date + " -  Designed by: " + strDES1 + " & Checked by: " + strCheck1);arRDate.append(strRev1Date);arRValue.append(strRev1);arRENGDES.append(strRev1Date + " - " + strDES1 + " " + "/" + " " + strCheck1);
arRHdr.append("Revision 2" + " - " +strRev2Date + " - Designed by: " + strDES2 + " & Checked by: " + strCheck2);arRDate.append(strRev2Date);arRValue.append(strRev2);arRENGDES.append(strRev2Date + " " + "- " + " " + strDES2 + " " + "/" + " " + strCheck2);
arRHdr.append("Revision 3" + " - " + strRev3Date + " -  Designed by: " + strDES3 + " & Checked by: " + strCheck3);arRDate.append(strRev3Date);arRValue.append(strRev3);arRENGDES.append(strRev3Date + " " + "- " + " " + strDES3 + " " + "/" + " " + strCheck3);
arRHdr.append("Revision 4" + " - " + strRev4Date + " -  Designed by: " + strDES4 + " & Checked by: " + strCheck4);arRDate.append(strRev4Date);arRValue.append(strRev4);arRENGDES.append(strRev4Date + " " + "- " + " " + strDES4 + " " + "/" + " " + strCheck4);
arRHdr.append("Revision 5" + " - " + strRev5Date + " -  Designed by: " + strDES5 + " & Checked by: " + strCheck5);arRDate.append(strRev5Date);arRValue.append(strRev5);arRENGDES.append(strRev5Date + " " + "- " + " " + strDES5 + " " + "/" + " " + strCheck5);
arRHdr.append("Revision 6" + " - " + strRev6Date + " -  Designed by: " + strDES6 + " & Checked by: " + strCheck6);arRDate.append(strRev6Date);arRValue.append(strRev6);arRENGDES.append(strRev6Date + " " + "- " + " " + strDES6 + " " + "/" + " " + strCheck6);
arRHdr.append("Revision 7" + " - " + strRev7Date + " -  Designed by: " + strDES7 + " & Checked by: " + strCheck7);arRDate.append(strRev7Date);arRValue.append(strRev7);arRENGDES.append(strRev7Date + " " + "- " + " " + strDES7 + " " + "/" + " " + strCheck7);
arRHdr.append("Revision 8" + " - " + strRev8Date + " -  Designed by: " + strDES8 + " & Checked by: " + strCheck8);arRDate.append(strRev8Date);arRValue.append(strRev8);arRENGDES.append(strRev8Date + " " + "- " + " " + strDES8 + " " + "/" + " " + strCheck8);
arRHdr.append("Revision 9" + " - " + strRev9Date + " -  Designed by: " + strDES9 + " & Checked by: " + strCheck9);arRDate.append(strRev9Date);arRValue.append(strRev9);arRENGDES.append(strRev9Date + " " + "- " + " " + strDES9 + " " + "/" + " " + strCheck9);
arRHdr.append("Revision 10" + " - " + strRev10Date + " -  Designed by: " + strDES10 + " & Checked by: " + strCheck10);arRDate.append(strRev10Date);arRValue.append(strRev10);arRENGDES.append(strRev10Date + " " + "- " + " " + strDES10 + " " + "/" + " " + strCheck10);
arRHdr.append("Revision 11" + " - " + strRev11Date + " -  Designed by: " + strDES11 + " & Checked by: " + strCheck11);arRDate.append(strRev11Date);arRValue.append(strRev11);arRENGDES.append(strRev11Date + " " + "- " + " " + strDES11 + " " + "/" + " " + strCheck11);
arRHdr.append("Revision 12" + " - " + strRev12Date + " -  Designed by: " + strDES12 + " & Checked by: " + strCheck12);arRDate.append(strRev12Date);arRValue.append(strRev12);arRENGDES.append(strRev12Date + " " + "- " + " " + strDES12 + " " + "/" + " " + strCheck12);
arRHdr.append("Revision 13" + " - " + strRev13Date + " -  Designed by: " + strDES13 + " & Checked by: " + strCheck13);arRDate.append(strRev13Date);arRValue.append(strRev13);arRENGDES.append(strRev13Date + " " + "- " + " " + strDES13 + " " + "/" + " " + strCheck13);
arRHdr.append("Revision 14" + " - " + strRev14Date + " -  Designed by: " + strDES14 + " & Checked by: " + strCheck14);arRDate.append(strRev14Date);arRValue.append(strRev14);arRENGDES.append(strRev14Date + " " + "- " + " " + strDES14 + " " + "/" + " " + strCheck14);
arRHdr.append("Revision 15" + " - " + strRev15Date + " -  Designed by: " + strDES15 + " & Checked by: " + strCheck15);arRDate.append(strRev15Date);arRValue.append(strRev15);arRENGDES.append(strRev15Date + " " + "- " + " " + strDES15 + " " + "/" + " " + strCheck15);
arRHdr.append("Revision 16" + " - " + strRev16Date + " -  Designed by: " + strDES16 + " & Checked by: " + strCheck16);arRDate.append(strRev16Date);arRValue.append(strRev16);arRENGDES.append(strRev16Date + " " + "- " + " " + strDES16 + " " + "/" + " " + strCheck16);
arRHdr.append("Revision 17" + " - " + strRev17Date + " -  Designed by: " + strDES17 + " & Checked by: " + strCheck17);arRDate.append(strRev17Date);arRValue.append(strRev17);arRENGDES.append(strRev17Date + " " + "- " + " " + strDES17 + " " + "/" + " " + strCheck17);
arRHdr.append("Revision 18" + " - " + strRev18Date + " -  Designed by: " + strDES18 + " & Checked by: " + strCheck18);arRDate.append(strRev18Date);arRValue.append(strRev18);arRENGDES.append(strRev18Date + " " + "- " + " " + strDES18 + " " + "/" + " " + strCheck18);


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

int iLatestRev = -1;
String stLatestRev = "";
String stLatestRevDate = "";



{
	for(int i=0;i<arRHdr.length();i++)
	{
		String str1=arRHdr[i];
		String str2=arRENGDES[i];
		String str3 = arRValue[i];
		String str4=arRDate[i];
		
		
		
		
		if(str3.length() > 0)
		{
			iLatestRev = i+1;
			stLatestRev = str3;
			stLatestRevDate = str4 ;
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

dp.textHeight(dTH*2);

dp.draw("Project Information",lnHdr.ptMid(),_XW,_YW,0,0);
	
///////////////////////////////////////////////////////////////////////////////////////////////////// Assigning Properties to Project Settings /////////////////////////////////////////////////////////////////////////////////////////////////////

setProjectName(strProjectName);
setProjectNumber(strPNum);
setProjectComment("Lot"+ " " + strPLot + " "+ strPHanding + " " + strPPlanElev);
setProjectUser(strEngineeringDesigner);
setProjectStreet(strPAddressLn1);
setProjectCity(strPAddressLn2);
setProjectRevision(iLatestRev);

///////////////////////////////////////////////////////////////////////////////////////////////////// Configuring Maps /////////////////////////////////////////////////////////////////////////////////////////////////////

//Create a mapObject
Map mpProjectXData;
mpProjectXData.setMapName("mpProjectXData");
mpProjectXData.setString("stLatestRevisionDescription", stLatestRev);
mpProjectXData.setString("stLatestRevisionDate", stLatestRevDate);
mpProjectXData.setInt("iLatestRevision", iLatestRev);

for(int i=0;i<arLHdr.length();i++)
{
	mpProjectXData.appendString(arLHdr[i],arLValue[i]);
}

Map mpRevList;
mpRevList.setMapName("mpProjectRevisions");
mpRevList.setString("stLatestRevisionDescription", stLatestRev);
mpRevList.setString("stLatestRevisionDate", stLatestRevDate);
mpRevList.setInt("iLatestRevision", iLatestRev);

for(int i=0;i<arRHdr.length();i++)
{
	mpRevList.setString("mpRev" + String(i+1) + "\\Date", arRDate[i]);
	mpRevList.setString("mpRev" + String(i+1) + "\\Description", arRValue[i]);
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