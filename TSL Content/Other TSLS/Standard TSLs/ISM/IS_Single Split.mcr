#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
27.04.2009  -  version 1.0
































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
* date: 27.04.2009
* version 1.0: Release Version
*
*/

Unit(1,"mm"); // script uses mm

if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	//if (_kExecuteKey=="")
	//	showDialogOnce();
	
	PrEntity ssE(T("Please select An Element"),ElementWall());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Element el = (Element) ents[i];
			if (el.bIsValid())
	 			_Element.append(el);
 		 }
 	}
	_Pt0=getPoint(T("Pick A Point"));
	
	if (_Element.length()== 0)eraseInstance();
	return;
}//End On Insert


if (_Element.length()<1)
{
	eraseInstance();
	return;
}

Element el=_Element[0];

CoordSys cs=el.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();


ElementWallSF elNew;

Wall wll=(Wall) el;
if (wll.bIsValid())
{
	Wall wallNew=wll.dbSplit(_Pt0);
	elNew= (ElementWallSF) wallNew;
	if (elNew.bIsValid())
	{
		if (vx.dotProduct(elNew.ptOrg()-el.ptOrg())>0) // The new element is on the right of the main element  
		{
			//The information will be store token 0 = Left... token 1 = Right
			String sSubType=el.subType();
			String sPartLeft=sSubType.token(0);
			String sPartRight=sSubType.token(1);
			if (sPartLeft.length()<=0)
				sPartLeft=FALSE;
			if (sPartRight.length()<=0)
				sPartRight=FALSE;
		
			elNew.setSubType(TRUE+";"+sPartRight+";");

			el.setSubType(sPartLeft+";"+TRUE+";");
		}
		else
		{
			// The new element is on the left of the main element
			String sSubType=el.subType();
			String sPartLeft=sSubType.token(0);
			String sPartRight=sSubType.token(1);
			if (sPartLeft.length()<=0)
				sPartLeft=FALSE;
			if (sPartRight.length()<=0)
				sPartRight=FALSE;
			
			elNew.setSubType(sPartLeft+";"+TRUE+";");
			
			el.setSubType(TRUE+";"+sPartRight+";");
			
		}
	}
}

eraseInstance();


#End
#BeginThumbnail


#End
