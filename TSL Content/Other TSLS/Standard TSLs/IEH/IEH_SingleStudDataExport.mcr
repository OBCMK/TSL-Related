#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
19.04.2010  -  version 1.5




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 01.02.2010
* version 1.0: Release Version
*
* date: 09.02.2010
* version 1.1: Add an index on the information to export
*
* date: 15.03.2010
* version 1.2: Add All the information from the beam and export to the DB
*
* date: 06.04.2010
* version 1.3: Remove the Display of this TSL
*
* date: 14.04.2010
* version 1.4: Bugfix with the export of the floor height
*
* date: 19.04.2010
* version 1.5: Create the way to export beams and made all the CN and CP Positive
*/

U(1,"mm");	

int nLunit = 2; // architectural (only used for beam length, others depend on hsb_settings)
int nPrec = 0; // precision (only used for beam length, others depend on hsb_settings)

PropString sDimStyle (0,_DimStyles,T("DimStyle"));
PropString sDispRep (1,"",T("Show In Display Rep"));

PropInt nColor (0,171,T("Set the Text Color"));
PropDouble dOffset (0, 100, T("Offset Between Lines"));


if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialogOnce();
	
	PrEntity ssE("\n"+T("Select one or More Elements"),ElementWallSF());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	//Insert the TSL again for each Element
	TslInst tsl;
	String sScriptName = scriptName(); // name of the script
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	lstPropString.append(sDimStyle);
	lstPropString.append(sDispRep);
	
	lstPropInt.append(nColor);

	lstPropDouble.append(dOffset);

	for (int i=0; i<_Element.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Element[i]);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}

	eraseInstance();
	return;
}


if( _Element.length()<=0 )
{
	eraseInstance();
	return;
}

setDependencyOnEntity(_Element[0]);

ElementWallSF el = (ElementWallSF)_Element[0];

if (!el.bIsValid()){
	eraseInstance();
	return;
}

String strElCode=el.code();
String strElNumber=el.number();

Beam bmAll[]=el.beam();

//Element vectors
CoordSys csEl=el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
Point3d ptOrgEl=csEl.ptOrg();

_Pt0=ptOrgEl;

TslInst tslAll[]=el.tslInstAttached();
for (int i=0; i<tslAll.length(); i++)
{
	if ( tslAll[i].scriptName() == scriptName() && tslAll[i].handle() != _ThisInst.handle() )
	{
		tslAll[i].dbErase();
	}
}

double dElThick=abs(el.dPosZOutlineBack());

Line lnFront (ptOrgEl, vx);
//Line lnBack (ptOrgEl-vz*(dElThick), vx);
	
LineSeg ls=el.segmentMinMax();
double dLen=abs(el.vecX().dotProduct(ls.ptStart()-ls.ptEnd()));

Point3d ptLeft=ptOrgEl;
Point3d ptRight=ptOrgEl+vx*dLen;

//control the color if the designer places a stupid value
if (nColor > 255 || nColor < -1) nColor.set(171);
	
//setting the display colour
Display disp(nColor);
disp.dimStyle(sDimStyle);

if (sDispRep!="")
	disp.showInDispRep(sDispRep);

Point3d ptDisp=ptOrgEl;
ptDisp=ptDisp+vz*dOffset;
//display the Strings
disp.draw("", ptDisp, vx, -vz,1,-1);
ptDisp=ptDisp+vz*dOffset;
//disp.draw("(this is only on for test)" + " " +sArPlateTagArt[nPlate],_Pt0,_XW,_YW,0,-3,_kDeviceX);
//create the compare Keys for the number sequence
String sCompareKey = strElCode+strElNumber;
//String sCompareKey = strElNumber;
	
setCompareKey(sCompareKey);
//export dxa

for (int i=0; i<bmAll.length(); i++)
{
	Beam bm=bmAll[i];
	if (!bm.bIsValid())
		continue;
	//export dxa
	double dHeightFront;
	double dHeightBack;
	double dLength;
	double dWidth;
	double dSizeFloor=0;
	String sCutN;
	String sCutP;
	
	Map mpBeam=bm.subMap("mpBeam");
	if (mpBeam.hasDouble("dHeightFrontBeam"))
	{
		dHeightFront=mpBeam.getDouble("dHeightFrontBeam");
		dHeightBack=mpBeam.getDouble("dHeightBackBeam");
		dWidth=mpBeam.getDouble("dWidth");
		dLength=mpBeam.getDouble("dLength");
		sCutN=mpBeam.getString("x");
		sCutP=mpBeam.getString("y");
		if (mpBeam.hasDouble("dSizeFloor"))
		{
			dSizeFloor=mpBeam.getDouble("dSizeFloor");
		}
	}
	else
	{
		continue;
	}
	
	String sCutNPart1=sCutN.token(0,">");
	String sCutNPart2=sCutN.token(1,">");
	String sCutPPart1=sCutP.token(0,">");
	String sCutPPart2=sCutP.token(1,">");
	double dCutNPart1=sCutNPart1.atof();
	double dCutNPart2=sCutNPart2.atof();
	double dCutPPart1=sCutPPart1.atof();
	double dCutPPart2=sCutPPart2.atof();
	dCutNPart1=abs(dCutNPart1);
	dCutNPart2=abs(dCutNPart2);
	dCutPPart1=abs(dCutPPart1);
	dCutPPart2=abs(dCutPPart2);
	sCutNPart1.formatUnit(dCutNPart1, 2, 2);
	sCutNPart2.formatUnit(dCutNPart2, 2, 2);
	sCutPPart1.formatUnit(dCutPPart1, 2, 2);
	sCutPPart2.formatUnit(dCutPPart2, 2, 2);
	
	sCutN=sCutNPart1+">"+sCutNPart2;
	sCutP=sCutPPart1+">"+sCutPPart2;
	
	String sLength;
	sLength.formatUnit(dLength,2,2);
	String sHeightFront;
	sHeightFront.formatUnit(dHeightFront,2,2);
	String sHeightBack;
	sHeightBack.formatUnit(dHeightBack,2,2);
	String sWidth;
	sWidth.formatUnit(dWidth,2,2);
	
	Map itemMap1= Map();
	itemMap1.setString("LENGTH", sLength);
	itemMap1.setString("THICKNESS", sHeightFront);
	itemMap1.setString("WIDTH", sWidth);
	itemMap1.setString("MATERIAL",bm.material());
	itemMap1.setString("ARTICLENUMBER",bm.posnum());
	itemMap1.setString("LABEL",sCompareKey);
	itemMap1.setString("DIAMETER", sCutN);
	itemMap1.setString("DESCRIPTION",sCutP);
	ElemItem item1(1, T("kartoStud"), el.ptOrg(), el.vecZ(), itemMap1);
	item1.setShow(_kNo);
	el.addTool(item1);

	if (dSizeFloor>0)
	{
		dLength=dLength-dSizeFloor;
	}
	sLength.formatUnit(dLength,2,2);

	Map itemMap2= Map();
	itemMap2.setString("LENGTH", sLength);
	itemMap2.setString("THICKNESS", sHeightBack);
	itemMap2.setString("WIDTH", sWidth);
	itemMap2.setString("MATERIAL",bm.material());
	itemMap2.setString("ARTICLENUMBER",bm.posnum());
	itemMap2.setString("LABEL",sCompareKey);
	itemMap2.setString("DIAMETER", sCutN);
	itemMap2.setString("DESCRIPTION",sCutP);
	ElemItem item2(1, T("kartoStud"), el.ptOrg(), el.vecZ(), itemMap2);
	item2.setShow(_kNo);
	el.addTool(item2);
}

assignToElementGroup(el, TRUE, 0, 'E');










#End
#BeginThumbnail





#End
