#Version 7
#BeginDescription
Deze funderings TSL creert een vaste fundering of een kunststof fundering, dmv 2 diagonaal liggende punten, linksonder/ rechtsboven.




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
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
*
* Created by: Gerrit-Jan Brandriet (GJB@Hsb-Cad.com)
* dd 03/01/2007 (v1.0)
*
* REVISION HISTORY
* ----------------
*/



if( _bOnInsert ){
	_Pt0 = getPoint(T("Selecteer startpunt fundering"));
	_PtG.append(getPoint(T("Selecteer diagonale hoek fundering")));
}

Display dp(-1);

//Toevoegen in Dxi ;
//ARGUMENT
//TYPEFUNDERING;VASTE FUNDATIE
// 0 = Vaste fundatie.
// 1 = Kunstof fundatie.

String arSBaseFundering[] = {T("VASTE FUNDATIE"),T("KUNSTSTOF FUNDATIE")};
PropString sBaseFundering(0, arSBaseFundering, T("Type fundatie"));

if( _Map.hasString("TYPEFUNDERING") ){
	sBaseFundering.set(_Map.getString("TYPEFUNDERING"));
	_Map.removeAt("TYPEFUNDERING",TRUE);
}

if( _PtG.length() < 0 ){ reportError("Geen diagonale punt geselecteerd");} 

int iSpeling=15;

int nIndex = 0;
while( _Map.hasEntity("bm"+nIndex) ){
	Entity ent = _Map.getEntity("bm"+nIndex);
	ent.dbErase();
	_Map.removeAt("bm"+nIndex, TRUE);
	nIndex++;
}

//change marble diameter
setMarbleDiameter(U(5));

Vector3d vecX = _XU; // UCS X at time of insert
Vector3d vecY = _YU;
Vector3d vecZ = vecX.crossProduct(vecY);

vecX.vis(_Pt0);
vecY.vis(_Pt0);
vecZ.vis(_Pt0);

double dXlength = vecX.dotProduct(_PtG[0] - _Pt0);
double dYlength = vecY.dotProduct(_PtG[0] - _Pt0);

Point3d pPntLB;
Point3d pPntRO;

if (sBaseFundering =="VASTE FUNDATIE") //vaste fundatie
{
   int iTotDikteFund = 260;
   int iDikteVloer= 60;
   int iDikteVoet=85;

	Beam bm ;
	Point3d pStartLoFund= _Pt0 + (iSpeling * vecX) + (iSpeling * vecY) - ( iTotDikteFund * vecZ);
	bm.dbCreate(pStartLoFund, vecX,vecY,vecZ, (dXlength- ( 2*iSpeling))  , (dYlength - ( 2*iSpeling)) ,iTotDikteFund ,1,1,1);
   bm.setColor(255);
	_Map.setEntity("bm" + 0, bm);
   _Beam.append(bm);

//   Point3d pStartFrees= pStartLoFund  - (100* vecX) + (iDikteVoet * vecY) - (50 * vecZ);pStartLoFund.vis();
	Point3d pStartFrees= bm.ptCen() + vecZ * (.5 * bm.dH() - U(50));pStartLoFund.vis();
   pStartFrees.vis();

   BeamCut bcPsFrees(pStartFrees, vecX, vecY,vecZ, (dXlength + 200), (dYlength - (2* iDikteVoet)),((iTotDikteFund- iDikteVloer) + 50),0,0,-1);
   bcPsFrees.cuttingBody().vis(1);

   bm.addTool(bcPsFrees);
  

}
else  //kunststof fundering
{
	
	int iMoveDist = iSpeling + 25;

	Point3d pStartLoFund = _Pt0 + (iMoveDist  * vecX) + (iMoveDist  * vecY);
	double dXFundL= dXlength-(2 * iMoveDist);
	double dYFundL= dYlength-(2 * iMoveDist); 
	
	pPntLB = pStartLoFund  + (dYFundL*vecY);
	pPntRO = pStartLoFund  + (dXFundL*vecX);
	Point3d pPntRB = pPntRO + (dYFundL*vecY);
	
	Beam bm ;
	Beam bm1 ;
	Beam bm2 ;
	Beam bm3 ;

   String strRnd = "KunstStofFundatie";

   bm.dbCreate(pStartLoFund, vecX, vecY,vecZ, dXFundL, 50,50,1,0,0);
   bm.setExtrProfile(strRnd );
   _Map.setEntity("bm" + 0, bm);

	_Beam.append(bm);
   bm1.dbCreate(pStartLoFund, vecY, vecX,vecZ, dYFundL,50, 50,1,0,0);
	bm1.setExtrProfile(strRnd );
	_Map.setEntity("bm" + 1, bm1);
	
	_Beam.append(bm1);
	bm2.dbCreate(pPntRO , vecY, vecX,vecZ,  dYFundL,50, 50,1,0,0);
	bm2.setExtrProfile(strRnd );
	_Map.setEntity("bm" + 2, bm2);
	
	_Beam.append(bm2);
	bm3.dbCreate(pPntLB , vecX, vecY,vecZ, dXFundL, 50,50,1,0,0);
   bm3.setExtrProfile(strRnd );
_Map.setEntity("bm" + 3, bm3);

	_Beam.append(bm3);



	
}






#End
#BeginThumbnail





#End
