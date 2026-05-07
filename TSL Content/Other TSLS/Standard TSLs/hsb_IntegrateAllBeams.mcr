#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
01.11.2009  -  version 1.0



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
* date: 01.11.2009
* version 1.0: Release Version
*
*/

_ThisInst.setSequenceNumber(100);

Unit(1,"mm"); // script uses mm

String sArNY[] = {T("No"), T("Yes")};

PropDouble dDepth1 (0, U(8), T("Depth inside Plate"));
dDepth1.setDescription(T("Depth that the Studs are going to be cut inside the top and bottom plate"));

if(_bOnInsert)
{
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}

	if (_kExecuteKey=="")
		showDialogOnce();

	PrEntity ssE(T("Please select Elements"),Element());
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
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if (_Element.length()==0)
{
	eraseInstance();
	return;
}

for (int e=0; e<_Element.length(); e++)
{
	Element el=_Element[e];
	
	CoordSys csEl=el.coordSys();
	Vector3d vx=csEl.vecX();
	Vector3d vy=csEl.vecY();
	Vector3d vz=csEl.vecZ();
	
	Beam bmAll[]=el.beam();
	if (bmAll.length()<1)	
	{
		return;
	}
	_Pt0=el.ptOrg();
	Beam bmHor[]=vy.filterBeamsPerpendicular(bmAll);
	Beam bmHeaders[0];
	for (int h=0; h<bmHor.length(); h++)
	{
		if (bmHor[h].type()==_kHeader)
			bmHeaders.append(bmHor[h]);
	}
	for (int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		int nHeader=FALSE;
		if (bm.type()==_kHeader)
		{
			nHeader=TRUE;
		}
		//	continue;
		Beam bmToCut[0];
		bm.realBody().vis(1);
		Beam bmAux[]=bm.filterGenBeamsNotThis(bmAll);
		bmToCut=bm.filterBeamsCapsuleIntersect(bmAux);//, U(10), false
		int nBirdsmouth=FALSE;
		
		if (bm.type()==_kSFAngledTPLeft || bm.type()==_kSFAngledTPRight)
			nBirdsmouth=TRUE;
		
		for (int j=0; j<bmToCut.length(); j++)
		{
			bmToCut[j].realBody().vis(2);
			if (bmToCut[j].dD(vx)>bmToCut[j].dD(vz))
				continue;
			if (bmToCut[j].hasTConnection(bm, U(15), TRUE))
			{
				Vector3d vCut=bm.vecD(bm.ptCen()-bmToCut[j].ptCen());
				vCut.vis(bmToCut[j].ptCen(), 2);
				Plane pln (bm.ptCen()-vCut*(bm.dD(vCut)*0.5), vCut);
				
				Vector3d vNormalCut=bmToCut[j].vecX();
				if (vCut.dotProduct(vNormalCut)<0)
					vNormalCut=-vNormalCut;
				
				Point3d ptTmp1=Line(bmToCut[j].ptCen()-vx*U(bmToCut[j].dD(vx)*0.5), bmToCut[j].vecX()).intersect(pln, 0);
				Point3d ptTmp2=Line(bmToCut[j].ptCen()+vx*U(bmToCut[j].dD(vx)*0.5), bmToCut[j].vecX()).intersect(pln, 0);
				Point3d ptInter;
				if (ptTmp1.Z()>=ptTmp2.Z())
				{
					ptInter=Line(bmToCut[j].ptCen(), bmToCut[j].vecX()).closestPointTo(ptTmp1);
				}
				else
				{
					ptInter=Line(bmToCut[j].ptCen(), bmToCut[j].vecX()).closestPointTo(ptTmp2);
				}
				ptInter.vis();
				
				//Cut ctMale (ptInter+vCut*dDepth1, vCut);
				if (nBirdsmouth)
				{
					Cut ctMale (ptInter, vNormalCut);
					bmToCut[j].addToolStatic(ctMale, TRUE);//_kStretchOnToolChange
					
					BeamCut bcFemale (ptInter, vNormalCut, vz, vNormalCut.crossProduct(vz), U(20), U(300), bmToCut[j].dD(vx), -1,0,0 );
					bcFemale.cuttingBody().vis();
					bm.addToolStatic(bcFemale);
					
				}
				else
				{
					if (nHeader)
					{
						Cut ctMale (ptInter+vNormalCut*dDepth1, vNormalCut);
						bmToCut[j].addToolStatic(ctMale, TRUE);//_kStretchOnToolChange
						
						BeamCut bcFemale (ptInter+vNormalCut*dDepth1, vNormalCut, vz, vNormalCut.crossProduct(vz), U(20), U(300), bmToCut[j].dD(bm.vecX()), -1,0,0 );
						Body dbNotch=bcFemale.cuttingBody();
						for (int k=0; k<bmHeaders.length(); k++)
							if (bmHeaders[k].envelopeBody(FALSE, TRUE).hasIntersection(dbNotch))
								bmHeaders[k].addToolStatic(bcFemale);

					}
					else
					{
						Cut ctMale (ptInter+vNormalCut*dDepth1, vNormalCut);
						bmToCut[j].addToolStatic(ctMale, TRUE);//_kStretchOnToolChange
					
						BeamCut bcFemale (ptInter+vNormalCut*dDepth1, vNormalCut, vz, vNormalCut.crossProduct(vz), U(20), U(300), bmToCut[j].dD(bm.vecX()), -1,0,0 );
						bcFemale.cuttingBody().vis();
						bm.addToolStatic(bcFemale);
					}
				}
			}
		}
	}
}

eraseInstance();
return;





#End
#BeginThumbnail


#End
