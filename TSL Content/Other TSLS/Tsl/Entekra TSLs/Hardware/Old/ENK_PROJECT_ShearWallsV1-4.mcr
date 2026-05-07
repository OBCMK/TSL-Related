#Version 8
#BeginDescription
Modified by: Mick Kelly (mick.kelly@entekra.com)

Date: 19.08.2019  -  version 1.04
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*
* REVISION HISTORY
* -------------------------
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 04.03.2019  version 0.1: Initial Draft.
*
* Modified by: Anno Sportal
* date: 25.07.2019 version 1.1: Changes to Mapping
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 08.08.2019 version 1.2: Changes to naming of Sections
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 13.08.2019 version 1.3: Default values set to 0
*
* Modified by: Mick Kelly (mick.kelly@entekra.com)
* date: 19.08.2019 version 1.4: Inclusion of a main reference to allow us to handle the differences of the fixings per level of the building. 
*/

//Units
Unit(1,"inch");
//Tolerance
double dTolerance=.01;

///////////////////////////////////////////////////////////////////////////////////////////////////// PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////

int strProp=0,nProp=0,dProp=0;
String arYN[]={"Yes","No"};

String stCat = "GENERAL";

PropString strDim(strProp++,"Entekra Design",T("Dim Style"));
strDim.setCategory(stCat);
PropDouble dpTH(dProp++,U(10),T("Text Height"));
dpTH.setCategory(stCat);

stCat = "ENGINEER";

PropString strPEngineer(strProp++,"",T("Project Engineer"));
strPEngineer.setCategory(stCat);
PropString strPEngineerREF(strProp++,"",T("Engineering Drawing No."));
strPEngineerREF.setCategory(stCat);

stCat = "Option 1";
PropString strPRefLevelSW1(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW1.setCategory(stCat);
PropString strPRefSW1(strProp++,"",T("Shear Wall Reference"));
strPRefSW1.setCategory(stCat);
PropString strPHoldDownSW1(strProp++,"",T("Hold Down Type & Centers"));
strPHoldDownSW1.setCategory(stCat);
PropDouble strPEdgeSW1(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW1.setCategory(stCat);
PropDouble strPFieldSW1(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW1.setCategory(stCat);

stCat = "Option 2";
PropString strPRefLevelSW2(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW2.setCategory(stCat);
PropString strPRefSW2(strProp++,"SW2",T("Shear Wall Reference"));
strPRefSW2.setCategory(stCat);
PropString strPHoldDownSW2(strProp++,"",T("HoldDown Type & Centers"));
strPHoldDownSW2.setCategory(stCat);
PropDouble strPEdgeSW2(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW2.setCategory(stCat);
PropDouble strPFieldSW2(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW2.setCategory(stCat);

stCat = "Option 3";
PropString strPRefLevelSW3(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW3.setCategory(stCat);
PropString strPRefSW3(strProp++,"SW3",T("Shear Wall Reference"));
strPRefSW3.setCategory(stCat);
PropString strPHoldDownSW3(strProp++,"",T("HoldDown Type & Centers"));
strPHoldDownSW3.setCategory(stCat);
PropDouble strPEdgeSW3(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW3.setCategory(stCat);
PropDouble strPFieldSW3(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW3.setCategory(stCat);

stCat = "Option 4";
PropString strPRefLevelSW4(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW4.setCategory(stCat);
PropString strPRefSW4(strProp++,"SW4",T("Shear Wall Reference"));
strPRefSW4.setCategory(stCat);
PropString strPHoldDownSW4(strProp++,"",T("HoldDown Type & Centers"));
strPHoldDownSW4.setCategory(stCat);
PropDouble strPEdgeSW4(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW4.setCategory(stCat);
PropDouble strPFieldSW4(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW4.setCategory(stCat);

stCat = "Option 5";
PropString strPRefLevelSW5(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW5.setCategory(stCat);
PropString strPRefSW5(strProp++,"SW5",T("Shear Wall Reference"));
strPRefSW5.setCategory(stCat);
PropString strPHoldDownSW5(strProp++,"",T("HoldDown Type & Centers"));
strPHoldDownSW5.setCategory(stCat);
PropDouble strPEdgeSW5(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW5.setCategory(stCat);
PropDouble strPFieldSW5(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW5.setCategory(stCat);

stCat = "Option 6";
PropString strPRefLevelSW6(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW6.setCategory(stCat);
PropString strPRefSW6(strProp++,"SW6",T("Shear Wall Reference"));
strPRefSW6.setCategory(stCat);
PropString strPHoldDownSW6(strProp++,"",T("HoldDown Type & Centers"));
strPHoldDownSW6.setCategory(stCat);
PropDouble strPEdgeSW6(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW6.setCategory(stCat);
PropDouble strPFieldSW6(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW6.setCategory(stCat);

stCat = "Option 7";
PropString strPRefLevelSW7(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW7.setCategory(stCat);
PropString strPRefSW7(strProp++,"SW7",T("Shear Wall Reference"));
strPRefSW7.setCategory(stCat);
PropString strPHoldDownSW7(strProp++,"",T("HoldDown Type & Centers"));
strPHoldDownSW7.setCategory(stCat);
PropDouble strPEdgeSW7(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW7.setCategory(stCat);
PropDouble strPFieldSW7(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW7.setCategory(stCat);

stCat = "Option 8";
PropString strPRefLevelSW8(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW8.setCategory(stCat);
PropString strPRefSW8(strProp++,"SW8",T("Shear Wall Reference"));
strPRefSW8.setCategory(stCat);
PropString strPHoldDownSW8(strProp++,"",T("HoldDown Type & Centers"));
strPHoldDownSW8.setCategory(stCat);
PropDouble strPEdgeSW8(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW8.setCategory(stCat);
PropDouble strPFieldSW8(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW8.setCategory(stCat);

stCat = "Option 9";
PropString strPRefLevelSW9(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW9.setCategory(stCat);
PropString strPRefSW9(strProp++,"SW9",T("Shear Wall Reference"));
strPRefSW9.setCategory(stCat);
PropString strPHoldDownSW9(strProp++,"",T("HoldDown Type & Centers"));
strPHoldDownSW9.setCategory(stCat);
PropDouble strPEdgeSW9(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW9.setCategory(stCat);
PropDouble strPFieldSW9(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW9.setCategory(stCat);

stCat = "Option 10";
PropString strPRefLevelSW10(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW10.setCategory(stCat);
PropString strPRefSW10(strProp++,"SW10",T("Shear Wall Reference"));
strPRefSW10.setCategory(stCat);
PropString strPHoldDownSW10(strProp++,"",T("HoldDown Type & Centers"));
strPHoldDownSW10.setCategory(stCat);
PropDouble strPEdgeSW10(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW10.setCategory(stCat);
PropDouble strPFieldSW10(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW10.setCategory(stCat);

stCat = "Option 11";
PropString strPRefLevelSW11(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW11.setCategory(stCat);
PropString strPRefSW11(strProp++,"SW11",T("Shear Wall Reference"));
strPRefSW11.setCategory(stCat);
PropString strPHoldDownSW11(strProp++,"",T("HoldDown Type & Centers"));
strPHoldDownSW11.setCategory(stCat);
PropDouble strPEdgeSW11(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW11.setCategory(stCat);
PropDouble strPFieldSW11(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW11.setCategory(stCat);

stCat = "Option 12";
PropString strPRefLevelSW12(strProp++,"",T("Shear Wall Level Reference"));
strPRefLevelSW12.setCategory(stCat);
PropString strPRefSW12(strProp++,"SW12",T("Shear Wall Reference"));
strPRefSW12.setCategory(stCat);
PropString strPHoldDownSW12(strProp++,"",T("HoldDown Type & Centers"));
strPHoldDownSW12.setCategory(stCat);
PropDouble strPEdgeSW12(dProp++,U(0),T("Edge Nail Spacing"));
strPEdgeSW12.setCategory(stCat);
PropDouble strPFieldSW12(dProp++,U(0),T("Field Nail Spacing"));
strPFieldSW12.setCategory(stCat);



///////////////////////////////////////////////////////////////////////////////////////////////////// Insertion /////////////////////////////////////////////////////////////////////////////////////////////////////
// bOnInsert
if (_bOnInsert){
	if(insertCycleCount()>1)eraseInstance();
	_Pt0=getPoint("\nSelect the upper left corner ot the table");
	showDialogOnce();
}

/////////////////////////////////////////////////////////////////////////////////////// Configuration for setting other values //////////////////////////////////////////////////////////////////////////////////////
//Handle the option for adding in new options if it doesnt exist within the pull downs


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

Point3d ptRef=_Pt0- 5*dTH*_YW;

///////////////////////////////////////////////////////////////////////////////////////////////////// Configuration of Left Hand List /////////////////////////////////////////////////////////////////////////////////////////////////////

String arLHdr[0], arLValue[0];
arLHdr.append("");arLValue.append("");
arLHdr.append("Project Engineer :");arLValue.append(strPEngineer);
arLHdr.append("Engineering Drawing No :");arLValue.append(strPEngineerREF);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 1");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW1);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW1);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW1);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW1);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW1);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 2");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW2);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW2);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW2);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW2);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW2);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 3");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW3);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW3);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW3);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW3);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW3);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 4");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW4);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW4);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW4);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW4);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW4);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 5");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW5);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW5);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW5);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW5);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW5);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 6");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW6);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW6);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW6);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW6);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW6);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 7");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW7);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW7);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW7);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW7);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW7);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 8");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW8);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW8);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW8);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW8);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW8);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 9");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW9);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW9);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW9);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW9);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW9);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 10");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW10);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW10);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW10);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW10);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW10);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 11");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW11);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW11);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW11);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW11);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW11);
arLHdr.append("");arLValue.append("");
arLHdr.append("Option 12");arLValue.append("--------------------- ");
arLHdr.append("    SW Main Reference :");arLValue.append(strPRefLevelSW12);
arLHdr.append("    SW Reference :");arLValue.append(strPRefSW12);
arLHdr.append("    Hold Down Type & Centers :");arLValue.append(strPHoldDownSW12);
arLHdr.append("    Edge Nail Spacing :");arLValue.append(strPEdgeSW12);
arLHdr.append("    Field Nail Spacing :");arLValue.append(strPFieldSW12);



///////////////////////////////////////////////////////////////////////////////////////////////////// Configuration of right hand list /////////////////////////////////////////////////////////////////////////////////////////////////////



///////////////////////////////////////////////////////////////////////////////////////////////////// Handling Table /////////////////////////////////////////////////////////////////////////////////////////////////////
//add Grips
double dpTblWidth1 = U(225);
if(_PtG.length() != 2)
{ 
	_PtG.setLength(2);
	_PtG[0] = ptRef + dpTblWidth1 * _XW;
	_PtG[1] = _PtG[0] + dpTblWidth1 * _XW;
	//_PtG[2] = _PtG[1] + dpTblWidth1 * _XW;
	//_PtG[3] = _PtG[2] + dpTblWidth1 * _XW;
}
Line lnG(ptRef, _XW);
for (int i = 0; i < _PtG.length(); i++)_PtG[i] = lnG.closestPointTo(_PtG[i]);

double dOffsetY = dTH * 2;

Point3d ptText1=ptRef+_XW*dTW-_YW*dTH;
Point3d ptText2=_PtG[0]+dTW*_XW-_YW*dTH;
LineSeg lnSeg1(ptRef,_PtG[1]);


Point3d ptText3=_PtG[1]+_XW*dTW-_YW*dTH;
//Point3d ptText4 = _PtG[2] + _XW * dTW - _YW * dTH;
//Point3d ptText5 = _PtG[3] + _XW * dTW - _YW * dTH;


if (dpTblWidth1 > 0)
{
	for (int i = 0; i < arLHdr.length(); i++)
	{
		String str1 = arLHdr[i];
		String str2 = arLValue[i];
		//String str3=arRRev[i];
		
		dp.draw(str1, ptText1, _XW, _YW, 1, 0);
		dp.draw(str2, ptText2, _XW, _YW, 1, 0);
		//dp.draw(str3,ptText3,_XW,_YW,1,0);
		
		ptText1.transformBy(-_YW * dOffsetY);
		ptText2.transformBy(-_YW * dOffsetY);
		//ptText3.transformBy(-_YW*dOffsetY);
		
		
	}
}
	
	double dHT = _YW.dotProduct(_PtG[0] - lnSeg1.ptStart());
	//boundary
	PLine plRec;plRec.createRectangle(LineSeg(ptRef, lnSeg1.ptEnd()), _XW, _YW);
	dp.draw(plRec);
	
	//vertical lines
	LineSeg lnSegCenter( _PtG[0], _PtG[0] - _YW * dHT);
	dp.draw(lnSegCenter);
	LineSeg lnSegCenter2( _PtG[1], _PtG[1] - _YW * dHT);
	dp.draw(lnSegCenter2);
	
	//Draw Header
	LineSeg lnHdr(_Pt0, _PtG[1]);
	PLine plHdr;plHdr.createRectangle(lnHdr, _XW, _YW);
	dp.draw(plHdr);
	
	dp.textHeight(dTH * 3);
	dp.color(1);
	dp.draw("Shear Wall Specification", lnHdr.ptMid(), _XW, _YW, 0, 0);

	
	///////////////////////////////////////////////////////////////////////////////////////////////////// Configuring Maps /////////////////////////////////////////////////////////////////////////////////////////////////////
	
Map shearWallDataSet;
String shearWallMainReferences[] = 
{
	strPRefLevelSW1,
	strPRefLevelSW2,
	strPRefLevelSW3,
	strPRefLevelSW4,
	strPRefLevelSW5,
	strPRefLevelSW6,
	strPRefLevelSW7,
	strPRefLevelSW8,
	strPRefLevelSW9,
	strPRefLevelSW10,
	strPRefLevelSW11,
	strPRefLevelSW12
};
String shearWallReferences[] = 
{
	strPRefSW1,
	strPRefSW2,
	strPRefSW3,
	strPRefSW4,
	strPRefSW5,
	strPRefSW6,
	strPRefSW7,
	strPRefSW8,
	strPRefSW9,
	strPRefSW10,
	strPRefSW11,
	strPRefSW12
};
String shearWallHoldDowns[] =
{
	strPHoldDownSW1,
	strPHoldDownSW2,
	strPHoldDownSW3,
	strPHoldDownSW4,
	strPHoldDownSW5,
	strPHoldDownSW6,
	strPHoldDownSW7,
	strPHoldDownSW8,
	strPHoldDownSW9,
	strPHoldDownSW10,
	strPHoldDownSW11,
	strPHoldDownSW12
};
double shearWallEdgeNailSpacings[] =
{ 
	strPEdgeSW1,
	strPEdgeSW2,
	strPEdgeSW3,
	strPEdgeSW4,
	strPEdgeSW5,
	strPEdgeSW6,
	strPEdgeSW7,
	strPEdgeSW8,
	strPEdgeSW9,
	strPEdgeSW10,
	strPEdgeSW11,
	strPEdgeSW12
};
double shearWallFieldNailSpacings[] =
{ 
	strPFieldSW1,
	strPFieldSW2,
	strPFieldSW3,
	strPFieldSW4,
	strPFieldSW5,
	strPFieldSW6,
	strPFieldSW7,
	strPFieldSW8,
	strPFieldSW9,
	strPFieldSW10,
	strPFieldSW11,
	strPFieldSW12
};

for (int s = 0; s < shearWallMainReferences.length(); s++)
{
	String shearWallMainReference = shearWallMainReferences[s];
	String shearWallReference = shearWallReferences[s];
	String shearWallHoldDown = shearWallHoldDowns[s];
	double shearWallEdgeNailSpacing = shearWallEdgeNailSpacings[s];
	double shearWallFieldNailSpacing = shearWallFieldNailSpacings[s];
	
	Map shearWallData;
	shearWallData.setString("ShearWallMainReference", shearWallMainReference);
	shearWallData.setString("ShearWallReference", shearWallReference);
	shearWallData.setString("HoldDown", shearWallHoldDown);
	shearWallData.setDouble("EdgeNailSpacing", shearWallEdgeNailSpacing);
	shearWallData.setDouble("FieldNailSpacing", shearWallFieldNailSpacing);
	shearWallDataSet.appendMap("ShearWallData", shearWallData);
}
setSubMapXProject("ShearWallData[]", shearWallDataSet);

#End
#BeginThumbnail






#End