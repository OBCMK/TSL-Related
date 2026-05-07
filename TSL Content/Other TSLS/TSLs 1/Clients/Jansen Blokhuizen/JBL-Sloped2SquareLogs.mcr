#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
16.04.2009  -  version 1.0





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
* date: 16.04.2008
* version 1.0: First version
*
*/

Unit (1, "mm");

PropDouble dExtend (0, U(38),T("Extend Length in:"));
dExtend.setDescription(T("This value allow you to increase the lenght of the log the amount that you require"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if (_bOnInsert) 
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
	if (_kExecuteKey=="")
		showDialogOnce();
		
	PrEntity ssE("\nSelect element(s)",ElementLog());
	if (ssE.go()) 
	{ 
		Entity ents[0]; 
		ents = ssE.set(); 
	
		for (int i=0; i<ents.length(); i++) 
		{
        		ElementLog el = (ElementLog)ents[i];     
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

ERoofPlane eRPAll[0];
for(int i=0;i<_Entity.length();i++)
{
	ERoofPlane eRP= (ERoofPlane ) _Entity[i];
	if (eRP.bIsValid())
	{
		eRPAll.append(eRP);
	}
}

if (eRPAll.length()<=0)
{
	eraseInstance();
	return;
}		

for(int i=0;i<_Element.length();i++)
{
	
	ElementLog el=(ElementLog) _Element[i];
	if (!el.bIsValid())
		continue;
	CoordSys csEl=el.coordSys();
	Vector3d vx=csEl.vecX();
	Vector3d vy=csEl.vecY();
	Vector3d vz=csEl.vecZ();
	_Pt0=csEl.ptOrg();
	Plane plnZ(_Pt0, vz);
	
	Beam bmAll[]=el.beam();
	bmAll=vy.filterBeamsPerpendicularSort(bmAll);
	
	//Loop all the beams
	for (int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		Body bdBm=bm.envelopeBody(FALSE, TRUE); //False for a little better performance
		//Loop all the Roof Planes
		for (int j=0; j<eRPAll.length(); j++)
		{
			ERoofPlane eRP=eRPAll[j];
			//Coorsys of the Roof Plane
			CoordSys cs=eRP.coordSys();
			Vector3d vyRF=cs.vecY();
			Vector3d vzRF=cs.vecZ();
			
			//Find the plane profile of the intersection between the beam annd one of the planes
			Plane plnRoof (cs.ptOrg(), vzRF);
			PlaneProfile ppIntersection(cs);
			ppIntersection=bdBm.extractContactFaceInPlane(plnRoof, U(2)); //Allow a gap of 2mm
			
			//If the intersection was succesfull then cut the beam square
			if ((ppIntersection.area()/U(1)*U(1))>U(2))
			{
				//Find the point to cut the beam
				LineSeg ls=ppIntersection.extentInDir(vyRF);
				Point3d ptCutBm=ls.ptStart();
				Vector3d vxBm=bm.vecX();
				if ((ptCutBm-bm.ptCen()).dotProduct(vxBm)<0)
					vxBm=-vxBm;
				ptCutBm+=vxBm*dExtend;
				//Cut the beam
				Cut ct (ptCutBm, vxBm);
				bm.addToolStatic(ct, _kStretchOnInsert); //_kStretchOnToolChange
			}
		}
	}	
}	

eraseInstance();




#End
#BeginThumbnail


#End
