#Version 7
#BeginDescription
This tsl places DPC where an internal wall hits an external wall

		--------------------------------------------------------------------------------
			Version: 	1.1
			Date: 	28-06-2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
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
* Revised: David Rueda (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 28.06.2007 (v1.1)
* Change: 	An internal wall is a wall with el.dBeamWidth() == U(89,"mm");
*			Only valid connection if two points of the innerwall are intersecting with the outer wall
*
*/


// basics and props
U(1,"mm");

PropString sCode(0,"J;K;E",T("Non Load Bearing"));
String sListOfCodes = sCode+";";
	sListOfCodes.makeUpper();
String arSCode[0];
int nIndexCode = 0; 
int sIndexCode = 0;
while(sIndexCode < sListOfCodes.length()-1){
  String sTokenCode = sListOfCodes.token(nIndexCode);
  sTokenCode.makeUpper();
  nIndexCode++;
  if(sTokenCode.length()==0){
    sIndexCode++;
    continue;
  }
  sIndexCode = sListOfCodes.find(sTokenCode,0);

  arSCode.append(sTokenCode);
}

PropDouble dTextHeight(0, U(125), T("Text Height"));
PropInt nColor(0,171,T("Color"));
PropString sDimStyle(1, _DimStyles, T("Text Style"));
PropDouble dTextXPosition(1, U(100), T("Text X-Position"));
PropDouble dTextYPosition(2, U(300), T("Text Y-Position"));

//Wall types
String arSExt[] = {"A", "B", "R", "S"};
String arSInt[] = {"C", "D", "E", "F", "G", "H", "J", "K", "P", "Q"};

//_bOnInsert
if( _bOnInsert ){
if( insertCycleCount() > 1 ){eraseInstance(); return;}
	showDialogOnce();
	PrEntity ssE(T("Select a set of elements"),Element());
	if( ssE.go() ){
		Element elem[0];
		elem = ssE.elementSet();
		for( int i = 0; i < elem.length(); i++ )
		{
			Element el = (ElementWall)elem[i]; // cast the entity to a element
			_Element.append(el);
		}
	}
	return;
}//end be on insert

//check number of elements
//reportNotice("\n"+_Element.length());
if(_Element.length()==0)
{
	reportMessage("\n"+T("No element found"));
	eraseInstance(); 
	return;
}

Element elInt[0];
Element elExt[0];
Element elNLB[0];

for (int i=0; i<_Element.length(); i++)
{
	Element el = _Element[i];
	String aux=el.code();
	if (!el.bIsValid())
		continue;
	if (arSCode.find(el.code())>=0)
	{
		ElementWallSF elWall = (ElementWallSF) el;
		if (elWall.bIsValid())
			if (elWall.forceLevelDetail()==0)
				elNLB.append(el);
	}
	
//	if (arSInt.find(el.code())>=0)
	if( el.dBeamWidth() == U(89) ){
		elInt.append(el);
	}
	else{
//	if (arSExt.find(el.code())>=0)
		elExt.append(el);
	}
}

//Scripname
String strScriptName = "Cygnum-DPC";
//Vectors
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
//Entities
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
//Properties
int lstPropInt[0];
lstPropInt.append(nColor);
double lstPropDouble[0];
lstPropDouble.append(dTextHeight);
lstPropDouble.append(dTextXPosition);
lstPropDouble.append(dTextYPosition);
String lstPropString[0];
lstPropString.append(sDimStyle);

if (elExt.length()>0 || elInt.length()>0)
{
	for (int i=0; i<elExt.length(); i++)
	{
		TslInst arTsl[] = elExt[i].tslInst();
		for( int j=0;j<arTsl.length();j++ ){
			TslInst tsl = arTsl[j];
			if( tsl.scriptName() == strScriptName ){
				tsl.dbErase();
			}
		}
		
		lstElements.setLength(0);
		lstElements.append(elExt[i]);
	// 	outline first wall
		PLine pl0=elExt[i].plOutlineWall();
	// vertexof outline of first wall
		Point3d pt0[]=pl0.vertexPoints(TRUE);
	// outline second wall
		for (int j=0; j<elInt.length(); j++)
		{
			PLine pl1=elInt[j].plOutlineWall();
			Point3d pt0[]=pl1.vertexPoints(TRUE);
	
			int nNrOfIntersectingPoints = 0;
			// check points of el 0 on pline of el 1
			for(int k=0; k<pt0.length();k++)
			{
				if( Vector3d(pl0.closestPointTo(pt0[k]) - pt0[k]).length() < U(1) )
				{
					nNrOfIntersectingPoints++;
				}
				if( nNrOfIntersectingPoints > 1 ){
					Point3d ptTsl = pt0[k];
					ptTsl += elInt[j].vecZ() * elInt[j].vecZ().dotProduct((elInt[j].ptOrg() - elInt[j].vecZ() * .5 * elInt[j].zone(0).dH()) - ptTsl);
					lstPoints.setLength(0);
					lstPoints.append(ptTsl);
					TslInst tslDPC;
					tslDPC.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString );

					break;
				}	
			}
		}
		for (int j=0; j<elNLB.length(); j++)
		{
			PLine pl1=elNLB[j].plOutlineWall();
			Point3d pt0[]=pl1.vertexPoints(TRUE);
	
			// check points of el 0 on pline of el 1
			for(int k=0; k<pt0.length();k++)
			{
				if (pl0.isOn(pt0[k]))
				{
					Point3d ptTsl = pt0[k];
					ptTsl += elNLB[j].vecZ() * elNLB[j].vecZ().dotProduct((elNLB[j].ptOrg() - elNLB[j].vecZ() * .5 * elNLB[j].zone(0).dH()) - ptTsl);
					lstPoints.setLength(0);
					lstPoints.append(ptTsl);
					TslInst tslDPC;
					tslDPC.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString );
					
					break;
				}	
			}
		}
	}
}

eraseInstance();



#End
#BeginThumbnail






#End
