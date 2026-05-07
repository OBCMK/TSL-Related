#Version 7
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Gerrit-Jan Brandriet
* Change:  First revision
*
* Revised: 
* Change:  
*
*/
PropString sDimStyle(0,_DimStyles,T("Dimension style"));

Unit(1,"mm");


if(_bOnInsert)
{
 	//Select an element
 	_Element.append(getElement(T("Select an element")));
 	//Return to drawing. _bOnInsert is set to FALSE
 	return;
}



if (_Element.length()> 0 )
{
	Element el  = _Element[0];
 	Display dp(-1);
	dp.dimStyle(sDimStyle);

	// collect all openings 
	Opening arOp[] = el.opening();

	for (int iOpening=0;iOpening<arOp.length();iOpening++)
	{
		Opening oOp = arOp[iOpening];
		OpeningSF oOpSF = (OpeningSF)oOp;
				
		Body bdOp(oOpSF.plShape(), el.vecZ());
				
		Point3d ptCenter = bdOp.ptCen();
		String tWidth = oOpSF.width();
		String tHeight = oOpSF.height();
		String tDescr = oOpSF.descrSF();
				
		dp.draw(tWidth, ptCenter,el.vecX(),el.vecY(),0,3);				
		dp.draw("x", ptCenter,el.vecX(),el.vecY(),0,1);	
		dp.draw(tHeight , ptCenter,el.vecX(),el.vecY(),0,-2);
		dp.draw(tDescr , ptCenter,el.vecX(),el.vecY(),0,-5);
		
		assignToElementGroup(el,TRUE,0,'Z');
	}
}
#End
#BeginThumbnail



#End
