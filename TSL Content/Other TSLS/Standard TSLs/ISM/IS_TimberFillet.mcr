#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
02.09.2008  -  version 1.2





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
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
* date: 01.09.2008
* version 1.0: First version
*
* date: 02.09.2008
* version 1.1: Update
*
* date: 02.09.2008
* version 1.1: Fix the vector to create the beams
*/

//Props
//String sYesNo[]={T("Yes"),T("No")};
//int arNYesNo[] = {_kYes, _kNo};


//PropDouble dBmFillWidth (0,U(89),T("Timber fillet Width"));
PropDouble dBmFillHeight (0,U(38),T("Max Timber Fillet Height"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if (_bOnInsert) 
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
	if (_kExecuteKey=="")
		showDialogOnce();
	PrEntity ssE("\nSelect element(s)",ElementWall());
	if (ssE.go()) 
	{ 
		Entity ents[0]; 
		ents = ssE.set(); 
	
		for (int i=0; i<ents.length(); i++) 
		{
        		ElementWall el = (ElementWall)ents[i];     
			_Element.append(el);	
      		}
  	}
	PrEntity ssE2("\nSelect RoofPlane(s)", ERoofPlane());
	if (ssE2.go()) 
	{ 
		Entity ents[0]; 
		ents = ssE2.set(); 
	
		for (int i=0; i<ents.length(); i++) 
		{
        		ERoofPlane eRP = (ERoofPlane)ents[i];     
			_Entity.append(eRP);	
      		}
  	}	
	return;
}

if(_Element.length()==0){
	reportMessage("\nNo element selected");
	eraseInstance();
	return;
}


Body bdRoof;
for(int i=0;i<_Entity.length();i++)
{
	ERoofPlane eRP= (ERoofPlane ) _Entity[i];
	if (eRP.bIsValid())
	{
		CoordSys cs=eRP.coordSys();
		Vector3d VecZ=cs.vecZ();
		PLine plOut=eRP.plEnvelope();
		Body dbRoof (plOut, VecZ*U(3000), -1);
		bdRoof.addPart(dbRoof );
	}
}

bdRoof.vis(2);

if (bdRoof.volume()<U(1))
{
	eraseInstance();
	return;
}

for(int i=0;i<_Element.length();i++)
{
	
	Element el=_Element[i];
	CoordSys csEl=el.coordSys();
	Vector3d vx=csEl.vecX();
	Vector3d vy=csEl.vecY();
	Vector3d vz=csEl.vecZ();
	_Pt0=csEl.ptOrg();
	Plane plnZ(_Pt0, vz);
	

	double dDistBack=abs(el.dPosZOutlineBack());
	double dElWidth=abs(el.dPosZOutlineFront());
	dElWidth+=abs(el.dPosZOutlineBack());
	
	double dBmFillWidth=dElWidth;
	
	Beam bmAll[]=el.beam();
	if (bmAll.length()<1)
		continue;
	
	Beam bmAllNew[0];
	Point3d ptAllLeft[0];
	Point3d ptAllRight[0];
	
	//Body bdBm;
	Point3d ptAllBm[0];
	for (int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		
		String sName=bm.name();
		sName.makeUpper();
		if (sName=="HEADPLATE")
		{
			Vector3d vDirCopy=bm.vecD(vy);
			
			double dBmWidth=bm.dD(vz);
	
			Plane plnBack (el.ptOrg()-vz*dDistBack, vz);

			dBmWidth=bm.dD(vy);
			
			Body bdBm=bm.realBody();
			Vector3d vecXBm=bm.vecX();
			if (vecXBm.dotProduct(vx)<0.001)
				vecXBm=-vecXBm;
			
			Point3d ptExtreme[]=bdBm.extremeVertices(vecXBm);
			Point3d ptCutLeft=ptExtreme[0];
			Point3d ptCutRight=ptExtreme[ptExtreme.length()-1];
			
			//Plane plnTop (bm.ptCen() + vDirCopy*(dBmWidth*0.5), vDirCopy);
			
			Point3d ptCreateBm=bm.ptCen() + vDirCopy*(dBmWidth*0.5);
			ptCreateBm=plnBack.closestPointTo(ptCreateBm);
			
			Body bdNewBm (ptCreateBm, vecXBm, vDirCopy, vecXBm.crossProduct(vDirCopy), bm.dL(),  dBmFillHeight, dBmFillWidth, 0, 1, 1);
			bdNewBm.vis(2);
			
			double dVolumeOriginal=bdNewBm.volume();
			double dNewVolume;
			int nCheck=0;
			int nValidInter=FALSE;

			int nFlag=FALSE;
			do
			{
				nFlag=FALSE;
				Body bdBeamToCreate=bdNewBm;
				bdBeamToCreate.transformBy(vDirCopy*(dBmFillHeight*nCheck));
				
				if (bdBeamToCreate.volume()<U(1))
					continue;
			
				if (!(bdBeamToCreate.hasIntersection(bdRoof)))
				{
					continue;
				}
				else
				{
					nFlag=TRUE;
				}
				
				Body bdResult;	
				bdResult=bdBeamToCreate;
				
				bdResult.intersectWith(bdRoof);
				
				dNewVolume=bdResult.volume();
				//if (dNewVolume<(dVolumeOriginal-U(1)))
				{
					Beam bmNew;
					bmNew.dbCreate(bdResult);
					bmNew.setColor(32);
					
					bmAllNew.append(bmNew);
					ptAllLeft.append(ptCutLeft);
					ptAllRight.append(ptCutRight);
					//dp.draw(bdResult);
				}
				
				nCheck++;
				if (nCheck>10)
					break;
			}while(nFlag);
			
			for (int i=0; i<bmAllNew.length(); i++)
			{
				Cut ctLeft (ptAllLeft[i], -vx);
				Cut ctRight (ptAllRight[i], vx);
				bmAllNew[i].addToolStatic(ctLeft);
				bmAllNew[i].addToolStatic(ctRight);
			}
		}
	}
}	

eraseInstance();




#End
#BeginThumbnail






#End
