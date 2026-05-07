#Version 8
#BeginDescription
Create rows of blocking between the studs that are at the left and right of a wall T connection.

Modified by: Alberto Jena (aj@hsb-cad.com)
Date: 14.05.2013 - version 1.4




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
* date: 08.07.2010
* version 1.0: Release Version
*
* date: 08.07.2010
* version 1.1: Bugfix when male and female wall have the same type and it's a valid connection
* version 1.2: Support corners that are overlaping more than the 50% of the beam
*
* date: 22.09.2010
* version 1.3: Fix issue when the connection is overlaping an existing stud
*
* date: 14.05.2013
* version 1.4: Add option for number of blockin or centers
*/

Unit(1,"mm"); // script uses mm

//Add The elements that will need this type of connection

_ThisInst.setSequenceNumber(-20);

PropString sWallCodes(0, "F;I;", T("Wall codes of connecting wall"));
sWallCodes.setDescription(T("The selected walls will find any connected wall with this code and will create the blocking. To add more than 1 use ';' after each code"));

String sOptions[]={"Qty of Blockings", "Centers"};
PropString sOption(1, sOptions, "Spacing Option");

PropInt nAmount(0, 4, "Amount/Centers");

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                           Insert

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

	return;
}

if( _Element.length()<1 ){
	eraseInstance();
	return;
}


// filter wall codes//////////////////////
String sValidElements[0];
String sFBMC = sWallCodes + ";";
String arBMCode[0];
int nIndexBMC = 0; 
int sIndexBMC = 0;

while(sIndexBMC < sFBMC.length()-1)
{
	String sTokenBMC = sFBMC.token(nIndexBMC);
	nIndexBMC++;
	if(sTokenBMC.length()==0)
	{
		sIndexBMC++;
		continue;
	}
	sIndexBMC = sFBMC.find(sTokenBMC,0);
	sTokenBMC.trimLeft();
	sTokenBMC.trimRight();
	sTokenBMC.makeUpper();
	sValidElements.append(sTokenBMC);
}


int nOption=sOptions.find(sOption, 0);


////////////////////////////////////////////////////////////



//-----------------------------------------------------------------------------------------------------------------------------------
//                                      Loop over all elements.

int nColor=32;

ElementWall elWall[0];

for( int e=0; e<_Element.length(); e++ )
{
	ElementWall el = (ElementWall) _Element[e];
	if (el.bIsValid())
	{
		elWall.append(el);
	}
}

int nErase=false;

for (int e=0; e<elWall.length(); e++)
{
	ElementWall el=elWall[e];
	Element elCon[] = el.getConnectedElements();
	
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	_Pt0=csEl.ptOrg();
	PlaneProfile ppEl (csEl);
	ppEl.unionWith(el.profBrutto(0));
	LineSeg ls=ppEl.extentInDir(vy);
	
	double dElHeight=abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
	double dHeightAr[0];
	
	if (nOption==0)
	{
		double dSpace=dElHeight/(nAmount+1);
		for (int i=1; i<=nAmount; i++)
		{
			dHeightAr.append(dSpace*i);
		}
	}
	else
	{
		double dTempHeight=nAmount;
		int nCount=1;
		while (dTempHeight<(dElHeight-U(38)) && nCount<50)
		{
			dHeightAr.append(dTempHeight);
			dTempHeight+=nAmount;
		}
	}
	
	//={((dElHeight/4)*1), ((dElHeight/4)*2), ((dElHeight/4)*3)};
	
	Beam bmAll[]=el.beam();
	Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmAll);

	if (bmVer.length()<1)	
	{
		continue;
	}
	for (int i=0; i<bmVer.length(); i++)
	{
		if (bmVer[i].dD(vx)>bmVer[i].dD(vz))
		{
			bmVer.removeAt(i);
			i--;
		}
	}
	double dBeamWidth=bmVer[0].dD(vx);
	double dBeamHeight=bmVer[0].dD(vz);
	
	Line lnEl(el.ptOrg()-vz*U(dBeamHeight*0.5), vx);
	Plane plnY(el.ptOrg(), vy);
	PlaneProfile ppBm(plnY);
	
	for (int i=0; i<bmVer.length(); i++)
	{
		ppBm.unionWith(bmVer[i].envelopeBody().shadowProfile(plnY));
	}
	ppBm.shrink(-U(5));
	ppBm.vis();
	
	nErase=true;
	
	for (int c=0; c<elCon.length(); c++)
	{
		//Element elC=elCon[i];//dPosZOutlineFront
		ElementWall elC = (ElementWall) elCon[c];
		if (elC.bIsValid())
		{
			if (sValidElements.find(elC.code(),-1)==-1)
				continue;

			PLine plOutline=elC.plOutlineWall();
			
			Line lnElC(elC.ptOrg()+elC.vecZ()*(elC.dPosZOutlineBack()*0.5), elC.vecX());
			//Point3d ptArr[]=el.plOutlineWall().vertexPoints(TRUE);
			//int nIntersection=FALSE;
			
			Point3d ptInter = lnEl.closestPointTo(lnElC);
			ptInter.vis(1);
			
			PlaneProfile ppElBase(el.plOutlineWall());

			if (!ppElBase.pointInProfile(ptInter) == _kPointInProfile)
			{
				continue;
			}
			
			if (ppBm.pointInProfile(ptInter) == _kPointInProfile)
			{
				ptInter=ppBm.closestPointTo(ptInter);
				ptInter = lnEl.closestPointTo(ptInter);
			}
			
			if (!ppElBase.pointInProfile(ptInter) == _kPointInProfile)
				continue;
			
			ptInter.vis(2);
			for (int c=0; c<dHeightAr.length(); c++)
			{
				Point3d ptBlock=ptInter+vy*dHeightAr[c];

				Beam bmFullBlock;
				bmFullBlock.dbCreate(ptBlock, vx, vy, vz, U(10), dBeamWidth, dBeamHeight, 0, 0, 0);
				bmFullBlock.setGrade(bmAll[0].grade());
				bmFullBlock.setMaterial(bmAll[0].material());
				bmFullBlock.setType(_kSFBlocking);
				bmFullBlock.setName("BLOCKING");
				bmFullBlock.setColor(32);
				bmFullBlock.assignToElementGroup(el, TRUE, 0, 'Z');
				Beam bmAux[0];
				bmAux=Beam().filterBeamsHalfLineIntersectSort(bmVer, ptBlock, vx);
				if (bmAux.length()>0)
					bmFullBlock.stretchStaticTo(bmAux[0], TRUE);
					
				bmAux.setLength(0);
				bmAux=Beam().filterBeamsHalfLineIntersectSort(bmVer, ptBlock, -vx);
				if (bmAux.length()>0)
					bmFullBlock.stretchStaticTo(bmAux[0], TRUE);

			}				
		}
	}
}

if (_bOnElementConstructed || nErase)
{
	eraseInstance();
	return;
}




#End
#BeginThumbnail






#End
