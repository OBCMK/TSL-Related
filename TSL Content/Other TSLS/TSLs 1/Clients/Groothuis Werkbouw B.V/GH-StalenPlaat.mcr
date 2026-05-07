#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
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
*
* REVISION HISTORY
* ----------------
*
* Revised: Alberto Jena 071024
* Change:  First revision
*
*/

Unit(1,"mm");

PropDouble dH1(0, U(48), "dH1");
PropDouble dH2(1, U(18), "dH2");
PropDouble dFirstDrill(2, U(47), "First Drill");
PropDouble dCenterSpacing(3, U(600), "Center Spacing");
PropDouble dLength(4, U(7000), "Length");
PropDouble dDiam(5, U(18), "Drill Diameter");

double dHeight=U(180);
double dThick=U(15);

if(_bOnInsert){
	showDialogOnce();
	_Beam.append(getBeam(T("Select a beam")));
	_Pt0 = getPoint(T("Select location point"));
	return;
}

if( _Beam.length() == 0 ){eraseInstance(); return;}

Beam bm = _Beam[0];

Line ln (bm.ptCen(), bm.vecX());

Point3d ptMinBm = bm.ptRef() + bm.dLMin()*bm.vecX();
Point3d ptMaxBm = bm.ptRef() + bm.dLMax()*bm.vecX();

Point3d ptBase;

if (abs(bm.vecX().dotProduct(_Pt0-ptMinBm ))<abs(bm.vecX().dotProduct(_Pt0-ptMaxBm)))
	ptBase=ptMinBm;
else
	ptBase=ptMaxBm;

Vector3d vecZMP=bm.vecD(_ZW);

Plane pl(bm.ptCen(), vecZMP);
Line lnPt0 (_Pt0, vecZMP);

_Pt0=lnPt0.intersect(pl, 0);
	
Vector3d vecAux =_Pt0-ptBase;
vecAux.normalize();

Vector3d vecYMP=bm.vecD(vecAux);



Vector3d vecXMP=bm.vecX();
if (bm.vecX().dotProduct(ptBase-bm.ptCen())>0)
	vecXMP=-vecXMP;

vecXMP.vis(ptBase, 1);
vecYMP.vis(ptBase, 3);
vecZMP.vis(ptBase, 150);

ptBase=ptBase+vecYMP*bm.dD(vecYMP)*.5-vecZMP*bm.dD(vecZMP)*.5;

_Pt0=ptBase;

PLine plPlate(vecYMP);
plPlate.addVertex(ptBase+vecZMP*dHeight);
plPlate.addVertex(ptBase+vecZMP*dHeight+vecXMP*dLength);
plPlate.addVertex(ptBase+vecXMP*dLength);
plPlate.addVertex(ptBase);
plPlate.close();

Body bdPlate (plPlate, vecYMP*dThick);

Point3d ptArDrill[0];
Point3d ptDrill=ptBase+vecZMP*(dHeight-dH2)+vecXMP*dFirstDrill;
Point3d ptDrill2=ptBase+vecZMP*dH1+vecXMP*(dFirstDrill+(dCenterSpacing*.5));
do
{
	if((ptDrill-ptBase).length()<dLength)
	{
		ptArDrill.append(ptDrill);
	}
	ptDrill=ptDrill+vecXMP*dCenterSpacing;
	if((ptDrill2-ptBase).length()<dLength)
	{
		ptArDrill.append(ptDrill2);
	}
	ptDrill2=ptDrill2+vecXMP*dCenterSpacing;

}while((ptDrill-ptBase).length()<dLength);

for(int i=0; i<ptArDrill.length(); i++)
{
	Drill drl (ptArDrill[i]-vecYMP*U(30), ptArDrill[i]+vecYMP*U(30), dDiam*.5);
	bdPlate.addTool(drl);
	//ptArDrill[i].vis();
	
	
}




Display dp(-1);
dp.draw(bdPlate);



#End
#BeginThumbnail

#End
