#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
15.01.2010  -  version 1.0



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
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
* date: 15.01.2010
* version 1.0: Release Version
*
*/

U(1,"mm");	
		
	PropDouble dTopSpace (0, 150, T("Top Spacing"));
	PropDouble dBottomSpace (1, 150, T("Bottom Spacing"));
		
	PropString sDimStyle (2,_DimStyles,T("DimStyle"));
	PropInt nColor (4,171,T("Set the Text Color"));
	
	

if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialogOnce();
	
	PrEntity ssE("\n"+T("Select a set of elements"),Element());
	
	if( ssE.go() ){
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
	
	lstPropDouble.append(dTopSpace);
	lstPropDouble.append(dBottomSpace );

	lstPropInt.append(nColor);
	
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

	
	
	if( _Element.length()<=0 )
	{
		eraseInstance();
		return;
	}

	Element el = _Element[0];
	String strElCode=el.code();
	String strElNumber=el.number();

	if (!el.bIsValid()){
		eraseInstance();
		return;
	}

	TslInst tslAll[]=el.tslInstAttached();
	for (int i=0; i<tslAll.length(); i++)
	{
		if ( tslAll[i].scriptName() == scriptName() && tslAll[i].handle() != _ThisInst.handle() )
		{
			tslAll[i].dbErase();
		}
	}
	

	
	LineSeg ls=el.segmentMinMax();
	double dLen=abs(el.vecX().dotProduct(ls.ptStart()-ls.ptEnd()));
	
	double dQtyTop=dLen/dTopSpace;
	double dQtyBottom=dLen/dBottomSpace;
	String sQtyTop=dQtyTop;
	String sQtyBottom=dQtyBottom;
	
	//control the color if the designer places a stupid value
	if (nColor > 255 || nColor < -1) nColor.set(171);
	
	//setting the display colour
	Display disp(nColor);
	disp.dimStyle(sDimStyle);
	//display the Strings
	disp.draw("Ancillaries",el.ptOrg(),_XW,_YW,0,0,_kDeviceX);
	//disp.draw("(this is only on for test)" + " " +sArPlateTagArt[nPlate],_Pt0,_XW,_YW,0,-3,_kDeviceX);
	//create the compare Keys for the number sequence
	String sCompareKey = strElCode+" "+strElNumber;
	
	setCompareKey(sCompareKey);
	
	//export dxa
	Map itemMap= Map();
	itemMap.setString("DESCRIPTION", "TOPSPACE");
	itemMap.setString("QUANTITY", sQtyTop);
	ElemItem item(1, T("ANCILLARIES"), el.ptOrg(), el.vecZ(), itemMap);
	item.setShow(_kNo);
	el.addTool(item);

	Map itemMap2= Map();
	itemMap2.setString("DESCRIPTION", "BOTTOMSPACE");
	itemMap2.setString("QUANTITY", sQtyBottom);
	ElemItem item2(1, T("ANCILLARIES"), el.ptOrg(), el.vecZ(), itemMap2);
	item2.setShow(_kNo);
	el.addTool(item2);

	assignToElementGroup(el, TRUE, 0, 'E');




#End
#BeginThumbnail




#End
