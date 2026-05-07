#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
23.02.2011  -  version 1.4













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2009 by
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
* date: 12.01.2011
* version 1.0: Release Version
*
* date: 13.01.2011
* version 1.1: Add Property to filter beams with beam codes
*
* date: 02.02.2011
* version 1.3: Increased size of beamcut to allow some tolerance, in cutting the header beam
*
* date: 23.02.2011
* version 1.4: Add the label N to the beams that are notch
*/

_ThisInst.setSequenceNumber(-100);

Unit(1,"mm"); // script uses mm

PropString sFilterBeams(0, "", T("|Filter Beams with Code|"));
sFilterBeams.setDescription(T("|Separate multiple entries by|") +" ';'");

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if(_bOnInsert)
{
	//_Map.setInt("nExecutionMode", 1);
	//showDialogOnce();
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
	if (_kExecuteKey=="")
		showDialogOnce();
	
	PrEntity ssE("\n"+T("Select a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}


// transform filter tsl property into array
String sBeamFilter[0];
String sList = sFilterBeams;
int bBmFilter;

while (sList.length()>0 || sList.find(";",0)>-1)
{
	String sToken = sList.token(0);	
	sToken.trimLeft();
	sToken.trimRight();		
	sToken.makeUpper();
	sBeamFilter.append(sToken);
	//double dToken = sToken.atof();
	//int nToken = sToken.atoi();
	int x = sList.find(";",0);
	sList.delete(0,x+1);
	sList.trimLeft();	
	if (x==-1)
		sList = "";	
}

if (sBeamFilter.length() > 0)
	bBmFilter=TRUE;

int nErase=FALSE;

for (int e=0; e<_Element.length(); e++)
{
	Element el=_Element[e];
	
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	_Pt0=csEl.ptOrg();

	Beam bmAll[]=el.beam();

	Beam bmWithTool[0];
	
	Beam bmNoBlocking[0];
	for (int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		if (bm.beamCode().token(0)=="H")
		{
			bmWithTool.append(bm);
		}
		else
		{
			if (bBmFilter)
			{
				if (sBeamFilter.find(bm.beamCode().token(0), -1) == -1)
					bmNoBlocking.append(bm);
			}
			else
			{
				bmNoBlocking.append(bm);
			}
		}
	}
	
	Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmNoBlocking);
	if (bmVer.length()<1)	
	{
		continue;
	}
	else
	{
		nErase=TRUE;
	}
	
	for (int i=0; i<bmWithTool.length(); i++)
	{
		Beam bm=bmWithTool[i];
		Body bdCut=bm.realBody();
		
		
		Beam bmToCut[0];
		bmToCut=bdCut.filterGenBeamsIntersect(bmVer);
		Point3d ptShiftedCentre=bm.ptCen()+(U(5)*bm.vecY())+(U(5)*bm.vecZ());
		BeamCut bmCut(ptShiftedCentre, bm.vecX(), bm.vecY(), bm.vecZ(), U(10000), (bm.dD(bm.vecY())+U(10)), (bm.dD(bm.vecZ())+U(10))); 
		for(int j=0; j<bmToCut.length(); j++)
		{
			bmToCut[j].addToolStatic(bmCut);
			bmToCut[j].setLabel("N");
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
