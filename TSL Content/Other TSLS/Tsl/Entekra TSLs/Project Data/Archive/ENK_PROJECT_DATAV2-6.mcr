#Version 8
#BeginDescription
Modified by: Mick Kelly [mick.kelly@entekra.com]

Date: 12.03.2019  -  version 2.6
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 6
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
String arYN[]={"Yes","No"};
//Values for Entekra

String arHanding[]={" ", "AD", "OD"};
String arFloorType[]={" ", "Truss", "I-Joist", "Solid"};

String stCat = "GENERAL";

PropDouble dpTH(dProp++,U(10),T("Text Height"));
dpTH.setCategory(stCat);

stCat = "PROJECT DATA";

PropString strPNum(strProp++,"",T("Project Number"));
strPNum.setCategory(stCat);

PropString strPCADFile(strProp++,"",T("CAD File Number"));
strPCADFile.setCategory(stCat);

PropString strPName(strProp++,sClient, T("Client"));
strPName.setCategory(stCat);
	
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

PropString strPDesigner(strProp++,sUser,T("Entekra Engineering Designer"));
strPDesigner.setCategory(stCat);


PropString strPCheck(strProp++,sUser,T("Entekra Engineering Checker"));
strPCheck.setCategory(stCat);


stCat = "HARDWARE";
PropString strPHardware(strProp++,sHDRS, "Hardware Manufacturer");
strPHardware.setCategory(stCat);


stCat = "WALL DETAILS";
PropDouble strPWallHeight1st(dProp++,U(""), "1st Floor Wall Heights");
strPWallHeight1st.setCategory(stCat);
PropDouble strPWallHeight2nd(dProp++,U(""), "2nd Floor Wall Heights");
strPWallHeight2nd.setCategory(stCat);
PropDouble strPWallSpacing(dProp++,U(16), "Stud Spacing");
strPWallSpacing.setCategory(stCat);
PropString strNailTypeFraming(strProp++,"", "Wall Framing Nail Type");
strNailTypeFraming.setCategory(stCat);
PropString strNailType(strProp++,"", "Wall Sheathing Nail Type");
strNailType.setCategory(stCat);
PropDouble dWallEdge(dProp++,U(6),"Wall Edge Nail Spacing");
dWallEdge.setFormat(_kNone);
dWallEdge.setCategory(stCat);
PropDouble dWallField(dProp++,U(12),"Wall Field Nail Spacing");
dWallField.setFormat(_kNone);
dWallField.setCategory(stCat);

stCat = "FLOOR DETAILS";
PropString strPFloorType(strProp++,arFloorType, "Floor Type");
strPFloorType.setCategory(stCat);
PropString strPFloorJoist(strProp++,"","Joist Type");
strPFloorJoist.setCategory(stCat);
PropString strPFloorRimboardType(strProp++,"", "Rimboard Type");
strPFloorRimboardType.setCategory(stCat);
PropString strPFloorSpacing(strProp++,"", "Joist Spacing");
strPFloorSpacing.setCategory(stCat);
PropString strPFloorSheathing(strProp++,"", "Floor Sheathing");
strPFloorSheathing.setCategory(stCat);
PropString strPFloorGlue(strProp++,"", "Adhesive Glue");
strPFloorGlue.setCategory(stCat);
PropString strFloorNailType(strProp++,"", "Floor Sheathing Nail Type");
strFloorNailType.setCategory(stCat);
PropDouble dFloorEdge(dProp++,U(6),"Floor Edge Nail Spacing");
dFloorEdge.setFormat(_kNone);
dFloorEdge.setCategory(stCat);
PropDouble dFloorField(dProp++,U(12),"Floor Field Nail Spacing");
dFloorField.setFormat(_kNone);
dFloorField.setCategory(stCat);

stCat = "STAIRS DETAILS";
PropString strPStairStringers(strProp++,"", "Stringers");
strPStairStringers.setCategory(stCat);
PropString strPStairTreads(strProp++,"", "Treads");
strPStairTreads.setCategory(stCat);
PropString strPStairRisers(strProp++,"", "Risers");
strPStairRisers.setCategory(stCat);


stCat = "ROOFING DETAILS";
PropString strPRoofLoading(strProp++,"", "Roof Loading");
strPRoofLoading.setCategory(stCat);
PropString strPRoofLumber(strProp++,"", "Roof Lumber");
strPRoofLumber.setCategory(stCat);
PropString strPRoofTrussSize(strProp++,"", "Roof Truss Size");
strPRoofTrussSize.setCategory(stCat);
PropString strPRoofTrussSpacing(strProp++,"", "Spacing");
strPRoofTrussSpacing.setCategory(stCat);
PropString strPRoofSheathing(strProp++,"", "Sheathing");
strPRoofSheathing.setCategory(stCat);
PropString strPRoofLateralBracing(strProp++,"", "Lateral Bracing");
strPRoofLateralBracing.setCategory(stCat);
PropString strPRoofFriezeBlocksSolid(strProp++,"", "Frieze Blocks (Solid)");
strPRoofFriezeBlocksSolid.setCategory(stCat);
PropString strPRoofFriezeBlocksVented(strProp++,"", "Frieze Blocks (Vented)");
strPRoofFriezeBlocksVented.setCategory(stCat);
PropString strPRoofRidgeBlocks(strProp++,"", "Ridge Blocks");
strPRoofRidgeBlocks.setCategory(stCat);
PropString strPRoofFascia(strProp++,"", "Fascia");
strPRoofFascia.setCategory(stCat);
PropString strPRoofBlockingDryWall(strProp++,"", "Blocking for DryWall");
strPRoofBlockingDryWall.setCategory(stCat);


stCat = "ISSUE 0";
PropString strRev0Date(strProp++,"",T("R0_Date"));
strRev0Date.setCategory(stCat);
PropString strRev0(strProp++,"",T("R0_Description"));
strRev0.setCategory(stCat);
PropString strDES0(strProp++,sUser,T("R0_Designed by"));
strDES0.setCategory(stCat);
PropString strCheck0(strProp++,sUser,T("R0_Checked by"));
strCheck0.setCategory(stCat);

stCat = "REVISIONS A";
PropString strRev1Date(strProp++,"",T("RA_Date"));
strRev1Date.setCategory(stCat);
PropString strRev1(strProp++,"",T("RA_Description"));
strRev1.setCategory(stCat);
PropString strDES1(strProp++,sUser,T("RA_Designed by"));
strDES1.setCategory(stCat);
PropString strCheck1(strProp++,sUser,T("RA_Checked by"));
strCheck1.setCategory(stCat);

stCat = "REVISIONS B";
PropString strRev2Date(strProp++,"",T("RB_Date")+" ");
strRev2Date.setCategory(stCat);
PropString strRev2(strProp++,"",T("RB_Description") + " ");
strRev2.setCategory(stCat);
PropString strDES2(strProp++,sUser,T("RB_Designed by"));
strDES2.setCategory(stCat);
PropString strCheck2(strProp++,sUser,T("RB_Checked by"));
strCheck2.setCategory(stCat);

stCat = "REVISIONS C";
PropString strRev3Date(strProp++,"",T("RC_Date")+"  ");
strRev3Date.setCategory(stCat);
PropString strRev3(strProp++,"",T("RC_Description") + "  ");
strRev3.setCategory(stCat);
PropString strDES3(strProp++,sUser,T("RC_Designed by"));
strDES3.setCategory(stCat);
PropString strCheck3(strProp++,sUser,T("RC_Checked by"));
strCheck3.setCategory(stCat);

stCat = "REVISIONS D";
PropString strRev4Date(strProp++,"",T("RD_Date")+"   ");
strRev4Date.setCategory(stCat);
PropString strRev4(strProp++,"",T("RD_Description") + "   ");
strRev4.setCategory(stCat);
PropString strDES4(strProp++,sUser,T("RD_Designed by"));
strDES4.setCategory(stCat);
PropString strCheck4(strProp++,sUser,T("RD_Checked by"));
strCheck4.setCategory(stCat);

stCat = "REVISIONS E";
PropString strRev5Date(strProp++,"",T("RE_Date")+"    ");
strRev5Date.setCategory(stCat);
PropString strRev5(strProp++,"",T("RE_Description") + "    ");
strRev5.setCategory(stCat);
PropString strDES5(strProp++,sUser,T("RE_Designed by"));
strDES5.setCategory(stCat);
PropString strCheck5(strProp++,sUser,T("RE_Checked by"));
strCheck5.setCategory(stCat);

stCat = "REVISIONS F";
PropString strRev6Date(strProp++,"",T("RF_Date")+"     ");
strRev6Date.setCategory(stCat);
PropString strRev6(strProp++,"",T("RF_Description") + "     ");
strRev6.setCategory(stCat);
PropString strDES6(strProp++,sUser,T("RF_Designed by"));
strDES6.setCategory(stCat);
PropString strCheck6(strProp++,sUser,T("RF_Checked by"));
strCheck6.setCategory(stCat);

stCat = "REVISIONS G";
PropString strRev7Date(strProp++,"",T("RG_Date")+"      ");
strRev7Date.setCategory(stCat);
PropString strRev7(strProp++,"",T("RG_Description") + "      ");
strRev7.setCategory(stCat);
PropString strDES7(strProp++,sUser,T("RG_Designed by"));
strDES7.setCategory(stCat);
PropString strCheck7(strProp++,sUser,T("RG_Checked by"));
strCheck7.setCategory(stCat);

stCat = "REVISIONS H";
PropString strRev8Date(strProp++,"",T("RH_Date")+"       ");
strRev8Date.setCategory(stCat);
PropString strRev8(strProp++,"",T("RH_Description") + "       ");
strRev8.setCategory(stCat);
PropString strDES8(strProp++,sUser,T("RH_Designed by"));
strDES8.setCategory(stCat);
PropString strCheck8(strProp++,sUser,T("RH_Checked by"));
strCheck8.setCategory(stCat);

stCat = "REVISIONS I";
PropString strRev9Date(strProp++,"",T("RI_Date")+"        ");
strRev9Date.setCategory(stCat);
PropString strRev9(strProp++,"",T("RI_Description") + "        ");
strRev9.setCategory(stCat);
PropString strDES9(strProp++,sUser,T("RI_Designed by"));
strDES9.setCategory(stCat);
PropString strCheck9(strProp++,sUser,T("RI_Checked by"));
strCheck9.setCategory(stCat);

stCat = "REVISIONS J";
PropString strRev10Date(strProp++,"",T("RJ_Date")+"         ");
strRev10Date.setCategory(stCat);
PropString strRev10(strProp++,"",T("RJ_Description") + "         ");
strRev10.setCategory(stCat);
PropString strDES10(strProp++,sUser,T("RJ_Designed by"));
strDES10.setCategory(stCat);
PropString strCheck10(strProp++,sUser,T("RJ_Checked by"));
strCheck10.setCategory(stCat);

stCat = "REVISIONS K";
PropString strRev11Date(strProp++,"",T("RK_Date")+"          ");
strRev11Date.setCategory(stCat);
PropString strRev11(strProp++,"",T("RK_Description") + "          ");
strRev11.setCategory(stCat);
PropString strDES11(strProp++,sUser,T("RK_Designed by"));
strDES11.setCategory(stCat);
PropString strCheck11(strProp++,sUser,T("RK_Checked by"));
strCheck11.setCategory(stCat);

stCat = "REVISIONS L";
PropString strRev12Date(strProp++,"",T("RL_Date")+"           ");
strRev12Date.setCategory(stCat);
PropString strRev12(strProp++,"",T("RL_Description") + "           ");
strRev12.setCategory(stCat);
PropString strDES12(strProp++,sUser,T("RL_Designed by"));
strDES12.setCategory(stCat);
PropString strCheck12(strProp++,sUser,T("RL_Checked by"));
strCheck12.setCategory(stCat);

stCat = "REVISIONS M";
PropString strRev13Date(strProp++,"",T("RM_Date")+"            ");
strRev13Date.setCategory(stCat);
PropString strRev13(strProp++,"",T("RM_Description") + "            ");
strRev13.setCategory(stCat);
PropString strDES13(strProp++,sUser,T("RM_Designed by"));
strDES13.setCategory(stCat);
PropString strCheck13(strProp++,sUser,T("RM_Checked by"));
strCheck13.setCategory(stCat);

stCat = "REVISIONS N";
PropString strRev14Date(strProp++,"",T("RN_Date")+"             ");
strRev14Date.setCategory(stCat);
PropString strRev14(strProp++,"",T("RN_Description") + "             ");
strRev14.setCategory(stCat);
PropString strDES14(strProp++,sUser,T("RN_Designed by"));
strDES14.setCategory(stCat);
PropString strCheck14(strProp++,sUser,T("RN_Checked by"));
strCheck14.setCategory(stCat);

stCat = "REVISIONS P";
PropString strRev15Date(strProp++,"",T("RP_Date")+"               ");
strRev15Date.setCategory(stCat);
PropString strRev15(strProp++,"",T("RP_Description") + "               ");
strRev15.setCategory(stCat);
PropString strDES15(strProp++,sUser,T("RP_Designed by"));
strDES15.setCategory(stCat);
PropString strCheck15(strProp++,sUser,T("RP_Checked by"));
strCheck15.setCategory(stCat);

stCat = "REVISIONS Q";
PropString strRev16Date(strProp++,"",T("RQ_Date")+"              ");
strRev16Date.setCategory(stCat);
PropString strRev16(strProp++,"",T("RQ_Description") + "              ");
strRev16.setCategory(stCat);
PropString strDES16(strProp++,sUser,T("RQ_Designed by"));
strDES16.setCategory(stCat);
PropString strCheck16(strProp++,sUser,T("RQ_Checked by"));
strCheck16.setCategory(stCat);

stCat = "REVISIONS R";
PropString strRev17Date(strProp++,"",T("RR_Date")+"                  ");
strRev17Date.setCategory(stCat);
PropString strRev17(strProp++,"",T("RR_Description") + "                  ");
strRev17.setCategory(stCat);
PropString strDES17(strProp++,sUser,T("RR_Designed by"));
strDES17.setCategory(stCat);
PropString strCheck17(strProp++,sUser,T("RR_Checked by"));
strCheck17.setCategory(stCat);

stCat = "REVISIONS S";
PropString strRev18Date(strProp++,"",T("RS_Date")+"                ");
strRev18Date.setCategory(stCat);
PropString strRev18(strProp++,"",T("RS_Description") + "                ");
strRev18.setCategory(stCat);
PropString strDES18(strProp++,sUser,T("RS_Designed by"));
strDES18.setCategory(stCat);
PropString strCheck18(strProp++,sUser,T("RS_Checked by"));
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
arLHdr.append("CAD File Number:");arLValue.append(strPCADFile);
arLHdr.append("Project Engineer:");arLValue.append(strPArchitect);
arLHdr.append("Entekra Engineering Designer:");arLValue.append(strPDesigner);
arLHdr.append("Entekra Engineering Checker:");arLValue.append(strPCheck);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Hardware Manufacturer:");arLValue.append(strPHardware);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Wall Framing");arLValue.append("--------------");
arLHdr.append("    1st Floor Wall Height:");arLValue.append(strPWallHeight1st);
arLHdr.append("    2nd Floor Wall Height:");arLValue.append(strPWallHeight2nd);
arLHdr.append("    Stud Spacing:");arLValue.append(strPWallSpacing);
arLHdr.append("    Wall Framing Nail:");arLValue.append(strNailTypeFraming);
arLHdr.append("    Wall Nailing");arLValue.append("--");
arLHdr.append("      Wall Sheathing Nail:");arLValue.append(strNailType);
arLHdr.append("      Wall Edge Nail Spacing"); arLValue.append( dWallEdge+"\"");
arLHdr.append("      Wall Field Nail Spacing"); arLValue.append(dWallField+"\"");
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Floor Framing");arLValue.append("--------------");
arLHdr.append("    Floor Type:");arLValue.append(strPFloorType);
arLHdr.append("    Joist Type:");arLValue.append(strPFloorJoist);
arLHdr.append("    Rimboard Type:");arLValue.append(strPFloorRimboardType);
arLHdr.append("    Floor Spacing:");arLValue.append(strPFloorSpacing);
arLHdr.append("    Floor Sheathing:");arLValue.append(strPFloorSheathing);
arLHdr.append("    Floor Glue:");arLValue.append(strPFloorGlue);
arLHdr.append("    Floor Nailing");arLValue.append("--");
arLHdr.append("      Floor Sheathing Nail");arLValue.append(strFloorNailType);
arLHdr.append("      Floor Edge Nail Spacing"); arLValue.append( dFloorEdge+"\"");
arLHdr.append("      Floor Field Nail Spacing"); arLValue.append(dFloorField +"\"");
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Stairs Framing");arLValue.append("--------------");
arLHdr.append("    Stairs Stringers:");arLValue.append(strPStairStringers);
arLHdr.append("    Stairs Treads:");arLValue.append(strPStairTreads);
arLHdr.append("    Stairs Risers:");arLValue.append(strPStairRisers);
arLHdr.append(" ");arLValue.append("");
arLHdr.append("Roof Framing");arLValue.append("--------------");
arLHdr.append("    Roof Loading:");arLValue.append(strPRoofLoading);
arLHdr.append("    Roof Lumber:");arLValue.append(strPRoofLumber);
arLHdr.append("    Roof Truss Size:");arLValue.append(strPRoofTrussSize);
arLHdr.append("    Spacing :");arLValue.append(strPRoofTrussSpacing);
arLHdr.append("    Sheathing :");arLValue.append(strPRoofSheathing);
arLHdr.append("    Lateral Bracing :");arLValue.append(strPRoofLateralBracing);
arLHdr.append("    Frieze Blocks (Solid) :");arLValue.append(strPRoofFriezeBlocksSolid);
arLHdr.append("    Frieze Blocks (Vented) :");arLValue.append(strPRoofFriezeBlocksVented);
arLHdr.append("    Ridge Blocks :");arLValue.append(strPRoofRidgeBlocks);
arLHdr.append("    Fascia :");arLValue.append(strPRoofFascia);
arLHdr.append("    Blocking for DryWall :");arLValue.append(strPRoofBlockingDryWall);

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
dp.draw("Project Information : "  + strPName + " - "+  strPNum + " - Lot "+ strPLot + " " + strPHanding + " " + strPPlanElev   + " - Rev:"+ sLatestRevLetter,lnHdr.ptMid(),_XW,_YW,0,0);
	
///////////////////////////////////////////////////////////////////////////////////////////////////// Assigning Properties to Project Settings /////////////////////////////////////////////////////////////////////////////////////////////////////

setProjectName(strPName);
setProjectNumber(strPNum +"_"+strPCADFile);
setProjectComment("Lot"+ " " + strPLot + " "+ strPHanding + " " + strPPlanElev);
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