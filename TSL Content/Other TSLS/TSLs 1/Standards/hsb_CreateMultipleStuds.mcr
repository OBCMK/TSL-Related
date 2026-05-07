#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
04.11.2010  -  version 1.1





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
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
* date: 26.05.2010
* version 1.0: Release Version
*
* date: 04.11.2010
* version 1.1: Only duplicete beams that are not part of a module
*/

_ThisInst.setSequenceNumber(-40);

Unit(1,"mm"); // script uses mm

double dEps = Unit(0.01,"mm");

PropInt nNumberOfStuds(0, 2, T("|Number of studs|"));

PropInt nColorStuds(1, 2, T("|Color of studs|"));

if (_bOnInsert) {
	PrEntity ssE("\nSelect a set of elements",ElementWallSF());
  	if (ssE.go()) { 
		_Element.append(ssE.elementSet());
		showDialogOnce();
	}
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

int arValidBeamType[]={
	_kStud
};

int nExecuted=FALSE;
for (int e=0; e<_Element.length(); e++)
{
	Element el  = _Element[e];
	CoordSys csEl = el.coordSys();
	Beam arBeam[] = el.beam();	
	
	//Create beams
	Beam arBmNew[0];
	int arBMinSet[0];
	int arBMaxSet[0];
	double arDDistMin[0];
	double arDDistMax[0];
	Beam arBmMin[0];
	Beam arBmMax[0];
	Beam bmToErase[0];
	Plane plnZ(csEl.ptOrg(), csEl.vecZ());
	
	for (int b=0; b<arBeam.length(); b++)
	{
		Beam bm=arBeam[b];
		if (arValidBeamType.find(bm.type()) != -1 )
		{	
			if (bm.module()!="")
				continue;
			
			Point3d ptToCreate=bm.ptCen();
			
			ptToCreate=plnZ.closestPointTo(ptToCreate);
			
			for( int i=0;i<nNumberOfStuds;i++){
				Point3d ptBm = ptToCreate + csEl.vecY() * U(200) + csEl.vecX() * (-nNumberOfStuds/2 + i) * el.dBeamHeight();
				Beam bmStud;
				bmStud.dbCreate(ptBm, csEl.vecY(), csEl.vecX(), -csEl.vecZ(), U(100), el.dBeamHeight(), el.dBeamWidth(), 1, 1, 1);
				bmStud.setColor(nColorStuds);
				bmStud.assignToElementGroup(el, TRUE, 0, 'Z');
				bmStud.setType(_kStud);
				bmStud.setHsbId("114");
				nExecuted=TRUE;

				//fill arrays
				arBmNew.append(bmStud);
				bmToErase.append(bm);
				arBMinSet.append(FALSE);
				arBMaxSet.append(FALSE);
				arDDistMin.append(double());
				arDDistMax.append(double());
				arBmMin.append(Beam());
				arBmMax.append(Beam());
			}
		}
	}
	for (int i=0; i<bmToErase.length(); i++)
	{
		bmToErase[i].dbErase();
	}
	//Stretch beams
	Beam arBm[] = el.beam();
	for (int b=0; b<arBm.length(); b++)
	{
		if (arBm[b].type() == _kSFBlocking || arBm[b].type() == _kBlocking)	
		{
			arBm.removeAt(b);	
			b--;
		}
	}
	
	//Stretch beams
	//Beam arBm[] = el.beam();
	for( int i=0;i<arBmNew.length();i++ ){
		Beam bmNew = arBmNew[i];
		Line lnBmNewX(bmNew.ptCen(), bmNew.vecX());
		
		for( int j=0;j<arBm.length();j++ ){
			Beam bm = arBm[j];
			Body bdBm = bm.realBody();
			
			if( bm.vecX().isParallelTo(csEl.vecY()) )continue;
			Point3d ptBmMin = bdBm.ptCen() - bm.vecX() * .5 * bdBm.lengthInDirection(bm.vecX());
			Point3d ptBmMax = bdBm.ptCen() + bm.vecX() * .5 * bdBm.lengthInDirection(bm.vecX());
			
			Point3d ptIntersect = lnBmNewX.intersect(Plane(bm.ptCen(), csEl.vecZ().crossProduct(bm.vecX())),0);
			if( (csEl.vecX().dotProduct(ptIntersect - ptBmMin) * csEl.vecX().dotProduct(ptIntersect - ptBmMax)) > 0 )continue;
			
			double dDist = csEl.vecY().dotProduct(ptIntersect - bmNew.ptCen());
			if( dDist <= 0 ){
				if( !arBMinSet[i] ){
					arBMinSet[i] = TRUE;
					arDDistMin[i] = dDist;
					arBmMin[i] = bm;
				}
				else{
					if( (dDist-arDDistMin[i]) > dEps ){
						arDDistMin[i] = dDist;
						arBmMin[i] = bm;
					}
				}
			}
			else{
				if( !arBMaxSet[i] ){
					arBMaxSet[i] = TRUE;
					arDDistMax[i] = dDist;
					arBmMax[i] = bm;
				}
				else{
					if( (arDDistMax[i] - dDist) > dEps ){
						arDDistMax[i] = dDist;
						arBmMax[i] = bm;
					}
				}
			}			
		}
		
		bmNew.stretchDynamicTo(arBmMin[i]);
		bmNew.stretchDynamicTo(arBmMax[i]);	
	}
}		

if (_bOnElementConstructed || nExecuted)
{
	eraseInstance();
	return;
}




#End
#BeginThumbnail




#End
