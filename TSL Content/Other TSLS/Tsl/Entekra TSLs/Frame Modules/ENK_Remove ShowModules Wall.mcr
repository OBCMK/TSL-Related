#Version 8
#BeginDescription
Removes Show Modules TSL on Wall Elements

Modified by: Mick Kelly (mick.kelly@entekra.com)
Date: 20.10.2020 version 1.2





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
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
* date: 02.09.2009
* version 1.0: Release Version for UK Content
*
* Modulified by: Mick Kelly (mick.kelly@entekra.com)
* date: 02.09.2020
* version 1.1: Change to sremove ENK_Apply Naillines to Elements NEW
*
*
* Modulified by: Mick Kelly (mick.kelly@entekra.com)
* date: 20.10.2020
* version 1.2: Change stop nails being affected
*
*/

if( _bOnInsert ){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	//if (_kExecuteKey=="")
	//	showDialogOnce();
	PrEntity ssE(T("Select one or More Elements"), ElementWallSF());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	return;
}

if( _Element.length() == 0 ){eraseInstance(); return;}


for (int e=0; e<_Element.length(); e++)
{	
	
	ElementWallSF el = (ElementWallSF) _Element[e];
	if (!el.bIsValid())
		continue;

	TslInst arTsl[] = el.tslInstAttached();
	for (int t=0; t<arTsl.length(); t++)
	{
		if (arTsl[t].scriptName()=="ENK_WALL_INFO_COLOR_ID_MODULES")
			arTsl[t].dbErase();
  	}
}

eraseInstance();
return;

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
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End