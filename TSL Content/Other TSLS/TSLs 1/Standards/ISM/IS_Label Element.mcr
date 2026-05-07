#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
25.03.2010  -  version 1.4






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
* date: 24.07.2008
* version 1.0: Release Version
*
* date: 27.07.2008
* version 1.1: BugFix with the Label
*
* date: 12.08.2008
* version 1.2: Show in the viewport when the panel is reverse
*
* date: 13.01.2009
* version 1.3: Add the Information of Width, Height and Thickness to export to the data base.
*
* date: 24.03.2009
* version 1.4: Allow to rotate the text on the master panels.
*/


Unit (1,"mm");

PropDouble dOffset(0, U(-200), T("Distance text"));

//Used to set the dimensioning layout.
PropString sDimStyle(0, _DimStyles, "Dimension layout");

PropDouble dAngleRot(1, U(20), T("Angle of Rotation for the Text"));

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	if (_kExecuteKey=="")
		showDialogOnce();
	
	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	
	String strScriptName = scriptName(); // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[0];
	
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	//lstPropString.append(sWithDoor);
	lstPropString.append(sDimStyle);
	
	//lstPropDouble.append(dOffSet);
	//lstPropDouble.append(dOffSetCenters);
	lstPropDouble.append(dOffset);
	
	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
	
		lstElements.setLength(0);
		lstElements.append(el);
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}
	
	eraseInstance();
	return;
}

if( _Element.length() == 0 ){eraseInstance(); return;}


if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Display dp(-1);
//dp.textHeight(U(5));


ElementWallSF el= (ElementWallSF) _Element[0];
if (!el.bIsValid())
{
	eraseInstance();
	return;
}
setDependencyOnEntity(el);

CoordSys cs=el.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();
_Pt0=cs.ptOrg();

assignToElementGroup(el, TRUE, 0, 'E');


Map mpLabel;
Point3d ptLocation[0];
String sWallCode[0];
String sWidth[0];
String sLength[0];
String sHeight[0];

if (_Map.hasMap("mpLabel"))
	mpLabel=_Map.getMap("mpLabel");


if (mpLabel.hasPoint3dArray("ptLocation"))
	ptLocation=mpLabel.getPoint3dArray("ptLocation");






for( int j=0; j<mpLabel.length(); j++ )
{
	if (mpLabel.keyAt(j)=="sWallCode")
		sWallCode.append(mpLabel.getString(j));
	if (mpLabel.keyAt(j)=="sWidth")
		sWidth.append(mpLabel.getString(j));
	if (mpLabel.keyAt(j)=="sLength")
		sLength.append(mpLabel.getString(j));
	if (mpLabel.keyAt(j)=="sHeight")
		sHeight.append(mpLabel.getString(j));
}

if (sWallCode.length()!=ptLocation.length())
{
	eraseInstance();
	return;
}

String sElName=el.number();
String sElCode=el.code();

String sMPCode=sElName;//+sElCode

Display dp(-1); // use color of entity
dp.dimStyle(sDimStyle);
dp.addHideDirection(-_ZW);

Display dp2(-1);
dp2.dimStyle(sDimStyle);
dp2.addViewDirection(-_YW);
dp2.addViewDirection(_YW);


Vector3d vxText=_XW;
vxText=vxText.rotateBy(dAngleRot, _ZW);
vxText.vis(_Pt0, 1);
Vector3d vyText = _ZW.crossProduct(vxText);
vyText.vis(_Pt0, 2);

_XW.vis(_Pt0, 3);

//Vector3d vxText=_XW;
//Vector3d vyText=_YW;

//vxText.rotateBy(25, _ZW); vxText.vis(_Pt0, 1);
//vyText.rotateBy(25, _ZW); vyText.vis(_Pt0, 2);

for (int i=0; i<ptLocation.length(); i++)
{
	//Drill drl (ptValidDrills[i]+vz*U(200), ptValidDrills[i]-vz*U(200), dDiam*0.5);
	//drl.addMeToGenBeamsIntersect(arGBm);

	
	String strText=sMPCode+" - "+sWallCode[i] + " - " + projectNumber();
	// draw the text at insert point
	dp.draw(strText ,ptLocation[i]-_YW*(dOffset), vxText, vyText, 1, 1);
	dp2.draw(strText ,ptLocation[i]-_ZW*(dOffset),-_XW,_ZW,-1,1);

	Map itemMap= Map();
	itemMap.setString("DESCRIPTION", sWallCode[i]);
	itemMap.setString("LENGTH", sLength[i]);
	itemMap.setString("WIDTH", sHeight[i]);
	itemMap.setString("THICKNESS", sWidth[i]);
	ElemItem item(1, T("MASTERCHILD"), _Pt0, el.vecZ(), itemMap);
	item.setShow(_kNo);
	el.addTool(item);
	//Display something
}





#End
#BeginThumbnail







#End
