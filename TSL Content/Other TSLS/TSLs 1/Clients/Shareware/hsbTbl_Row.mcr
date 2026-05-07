#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
27.08.2008  -  version 0.2






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 0
#MinorVersion 3
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT B.V.B.A.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT B.V.B.A., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 26.08.2008
* version 0.1: Pilot version
*
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 27.08.2008
* version 0.2: 	Add gridlines
*				Adjust alignment
*
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 27.08.2008
* version 0.3:	Adjust precision
*
*/

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));
sDimStyle.setReadOnly(TRUE);


//Values
double dHeight;
int nColor;
//Read _Map
//Get ptOrg
if( _Map.hasPoint3d("OriginPoint") ){
	_Pt0 = _Map.getPoint3d("OriginPoint");
}

//Get dRowHeight
if( _Map.hasDouble("Height") ){
	dHeight = _Map.getDouble("Height");
}

//Get nColor
if( _Map.hasInt("Color") ){
	nColor = _Map.getInt("Color");
}

//Get Table TSL
TslInst tslTable;
if( _Map.hasEntity("Table") ){
	Entity ent = _Map.getEntity("Table");
	tslTable= (TslInst)ent;
}

//Check if we have a valid combination tsl
if( !tslTable.bIsValid() ){
	eraseInstance();
	return;
}

//Get Linked Entities
Map mpLinkedEntities;
if( _Map.hasMap("LinkedEntity[]") ){
	mpLinkedEntities = _Map.getMap("LinkedEntity[]");
}

//Get Linked Entities
Map mpAllGroup;
if( _Map.hasMap("Group[]") ){
	mpAllGroup= _Map.getMap("Group[]");
}
for (int g=0; g<mpAllGroup.length(); g++)
{
	if (mpAllGroup.keyAt(g)=="Group")
	{
		Map mpGroup=mpAllGroup.getMap(g);
		for (int i=0; i<mpGroup.length(); i++)
		{
			

			String sGroup=mpGroup.getString(i);
			Group grp (sGroup);
			
			if ( i==0 )
			{
				grp.addEntity(_ThisInst, TRUE);
			}
			else
			{
				grp.addEntity(_ThisInst, FALSE);
			}
		}
	}
}


//Add recalc trigger to the context menu.
String sDeleteItem = T("Delete Item");
addRecalcTrigger(_kContext, sDeleteItem);
if( _kExecuteKey == sDeleteItem){
	//Delete combination
	//tslTable.dbErase();
	for (int i=0; i<mpLinkedEntities.length(); i++)
	{
		if (mpLinkedEntities.keyAt(i)=="LinkedEntity")
		{
			Entity ent = mpLinkedEntities.getEntity(i);
			if(ent.bIsValid() )
			{
				ent.dbErase();
			}
		}
	}
	//Delete this instance
	eraseInstance();
	return;
}

//Get map of combination tsl
Map mpAllCell;
if( _Map.hasMap("Cell[]") ){
	mpAllCell= _Map.getMap("Cell[]");
}

Point3d ptTxt = _Pt0 - _YU * .5 * dHeight;
int nIndex=0;


//Display
Display dpLines(nColor);

Display dp(-1);
dp.dimStyle(sDimStyle);



for (int i=0; i<mpAllCell.length(); i++)
{	
	Map mpCell;
	if( mpAllCell.keyAt(i)=="Cell" ){
		mpCell=mpAllCell.getMap(i);
		nIndex++;
	}
			
	String sValue;
	int nValue;
	double dValue;
	int nFormat=0;
	double dTextHeight=0;
	if(mpCell.hasInt("Format"))
		nFormat=mpCell.getInt("Format");
	
	if (nFormat==0) //String
	{
		if(mpCell.hasString("Value"))
		{
			sValue=mpCell.getString("Value");
		}
	}
	if (nFormat==1) //Int
	{
		if(mpCell.hasInt("Value"))
		{
			nValue=mpCell.getInt("Value");
		}
	}
	if (nFormat==2) //Double
	{
		if(mpCell.hasDouble("Value"))
		{
			dValue=mpCell.getDouble("Value");
		}
	}
	
	//Alignments Values
	double dWidth=0;
	int HAlignment=0;
	int VAlignment=0;
	int nColor=0;
	String sUnit;
	int nPrecision;
	if(mpCell.hasDouble("Width"))
	{
		dWidth=mpCell.getDouble("Width");
	}
	if(mpCell.hasInt("HorizontalAlignment"))
	{
		HAlignment=mpCell.getInt("HorizontalAlignment");
	}
	if(mpCell.hasInt("VerticalAlignment"))
	{
		VAlignment=mpCell.getInt("VerticalAlignment");
	}
	if(mpCell.hasInt("Color"))
	{
		nColor=mpCell.getInt("Color");
	}
	if(mpCell.hasDouble("TextHeight"))
	{
		dTextHeight=mpCell.getDouble("TextHeight");
	}
	if(mpCell.hasString("Unit"))
	{
		sUnit=mpCell.getString("Unit");
	}
	if(mpCell.hasInt("Precision"))
	{
		nPrecision=mpCell.getInt("Precision");
	}
	
	dp.textHeight(dTextHeight);
	
	if( nIndex == 1 ){
		dpLines.draw(PLine(ptTxt + _YU * .5 * dHeight, ptTxt - _YU * .5 * dHeight));
	}
	ptTxt = ptTxt + _XU * 0.5 * dWidth;
	dp.color(nColor);
	
	String sDraw;
	if (nFormat==0) //String
	{	
		sDraw=sValue;
	}
	if (nFormat==1) //Int
	{
		sDraw=nValue+" "+sUnit;
	}
	if (nFormat==2) //Double
	{
		sDraw.formatUnit(dValue, 2, nPrecision);
		sDraw=sDraw+" "+sUnit;
		
	}
	dp.draw(sDraw, ptTxt-_XU*(HAlignment*(0.5 * dWidth))+_YU*(VAlignment*(0.5 * dHeight)), _XU, _YU, HAlignment, -VAlignment);
	ptTxt = ptTxt + _XU * 0.5 * dWidth;
	dpLines.draw(PLine(ptTxt + _YU * .5 * dHeight, ptTxt - _YU * .5 * dHeight));
}








#End
#BeginThumbnail







#End
