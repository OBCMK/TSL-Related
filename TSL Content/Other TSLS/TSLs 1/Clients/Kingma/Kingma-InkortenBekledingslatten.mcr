#Version 7
#BeginDescription
Last modified: as@hsb-cad.com
04.12.2007: v1.4





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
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
* REVISION HISTORY
* -------------------------
*
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 14.11.2007
* version 1.2: Check intersection on bodies
* date: 26.11.2007
* version 1.3: 
* date: 04.12.2007
* version 1.4: Find intersection at centre of sheets
*
*/

Unit (1, "mm");

if (_bOnInsert) {
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
	EntPLine pl1 = getEntPLine("Select PLine");
	_Entity.append(pl1);

	// the constructor of PrEntity requires a type of entity. This could be Beam(), Sip(), GenBeam(),...  	

	PrEntity ssE(T("Selecteer een of meerdere elementen"), ElementWallSF());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	return;  	
}

PLine pLine;
EntPLine entPL= (EntPLine) _Entity[_Entity.length()-1];
if (entPL.bIsValid())
{
	pLine=entPL.getPLine();
}
else
{
	eraseInstance();
	return;
}

for (int e=0; e<_Element.length(); e++)
{
	ElementWallSF el = (ElementWallSF)_Element[e];
	_Pt0=el.ptOrg();
	ElemZone elZ1 = el.zone(1);
	
	Point3d ptOrgZ1=elZ1.ptOrg();
	ptOrgZ1=ptOrgZ1+el.vecY()*U(600);
	Plane pln (ptOrgZ1, el.vecY());
	pLine.projectPointsToPlane(pln, el.vecY());

	Sheet sheets[]=el.sheet(1);
	
	for (int s=0; s<sheets.length(); s++)
	{
		Sheet sh=sheets[s];
		CoordSys cs=sh.coordSys();
		//cs.vis(3+s);
		if (sh.material()=="Bekl. Lat" )
		{
			for( int j=0;j<sheets.length();j++ ){
				if( j==s || sheets[j].material() != "Extra Bekl. Lat" )continue;
				
				if( sheets[j].realBody().hasIntersection(sh.realBody()) ){
					sh.dbErase();
					continue;
				}
			}
		}
		
		double dThick=sh.dH();
		Body bdEnvel=sh.envelopeBody(FALSE, TRUE);
		PlaneProfile pp=bdEnvel.shadowProfile(pln);
		pp.shrink(U(-20));
		pp.vis(3);

		Line ln (ptOrgZ1 + _ZW * _ZW.dotProduct(sh.ptCen() - ptOrgZ1)+el.vecZ()*(sh.dH()*0.5), el.vecX());
		Point3d ptExtremes[]=bdEnvel.intersectPoints(ln);

	//Point3d ptExtremes[]=bdEnvel.extremeVertices(el.vecX());
		Point3d ptIntersection[0];
		for (int j=0; j<ptExtremes.length(); j++)
		{
			Plane pl1 (ptExtremes[j], el.vecX());ptExtremes[j].vis();
			ptIntersection.append(pLine.intersectPoints(pl1));
		}
		
		for (int i=0; i<ptIntersection.length(); i++)
		{
			if (pp.pointInProfile(ptIntersection[i]))
			{
				ptIntersection.removeAt(i);
				i--;
			}
		}
		
		if (ptIntersection.length()<1)
			continue;
		
		Point3d ptCut;
		double dMin=U(10000);
		for (int i=0; i<ptIntersection.length(); i++)
		{
			ptIntersection[i].vis(2);
			if (abs(el.vecZ().dotProduct(el.ptOrg()-ptIntersection[i]))<dMin)
			{
				dMin=abs(el.vecZ().dotProduct(el.ptOrg()-ptIntersection[i]));
				ptCut=ptIntersection[i];
				ptCut.vis(i);
			}
		}
		
		sh.setDH(dMin);
		sh.setMaterial("Bekl. Lat");

		//Check if the sheet CS is positive or negative
		if (cs.vecY().dotProduct(el.vecZ())<0)
			sh.transformBy(-el.vecZ()*((dThick-dMin)));
		//else
			//sh.transformBy(+el.vecZ()*((dThick-dMin)));
	}
}

eraseInstance();




#End
#BeginThumbnail






#End
