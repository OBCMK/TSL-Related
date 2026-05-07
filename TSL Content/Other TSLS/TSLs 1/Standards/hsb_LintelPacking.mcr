#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
11.06.2010  -  version 1.2


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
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
* date: 10.11.2009
* version 1.0: Release Version
*
* date: 10.06.2010
* version 1.1: Remove a report notice
*
* date: 11.06.2010
* version 1.2: Remove the erase instance
*/

_ThisInst.setSequenceNumber(-80);

Unit(1,"mm");

double dBaseH = U(9);
double dMaxH = U(38);
double dPackerH = U(9);

if(_bOnInsert){
	_Element.append(getElement("Select an element"));
	return;
}

if(_Element.length() == 0)return;

Element el = _Element[0];

CoordSys cs=el.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();

_Pt0 = el.ptOrg();

//--------------------------------------------------------------------------------------------------------------------
//                                                             collect packer and transom
Beam arBm[] = el.beam();
Beam arBmPacker[0];
Beam arBmTransom[0];
Beam arBmHeader[0];
String sModule;
Beam bmJackOverOp[0];
for(int i=0; i<arBm.length(); i++){
	Beam bm = arBm[i];
	if(bm.type() == _kHeader){
		arBmHeader.append(bm);
	}

	if(bm.type() == _kSFTransom){
		arBmTransom.append(bm);
	}
	if(bm.type() == _kSFJackOverOpening){
		bmJackOverOp.append(bm);
	}

}

//--------------------------------------------------------------------------------------------------------------------
//                                                collect all openings and calculate packer height

Plane plnZ(el.ptOrg(), vz);

double dElVecZ = el.zone(0).dH();
Opening arOp[] = el.opening();
for(int i=0;i<arOp.length();i++){
	Opening op = arOp[i];
	Body bdOp(op.plShape(), el.vecZ() * dElVecZ, 0);
	Point3d ptOpCen = bdOp.ptCen();
	Point3d ptBaseHeader;
	Point3d ptTopTransom = bdOp.ptCen();
	ptOpCen.vis(5);
	bdOp.vis(3);

	double dOpW = op.width();

	OpeningSF opSF = (OpeningSF)op;
	double dGapT = opSF.dGapTop();
	dOpW=dOpW+opSF.dGapSide()*2;
	double dTransom;
	double dPackerL;
	int nColor=32;
	
	for(int j=0;j<arBmTransom.length();j++){
		Beam bm = arBmTransom[j];
		if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW ){
			dTransom = bm.dD(el.vecY());
			ptTopTransom=bm.ptCen()+vy*(bm.dD(vy)*0.5);
			dPackerL = bm.dL();
			sModule = bm.module();
			j = arBmTransom.length();
		}
	}
	for(int j=0;j<arBmHeader.length();j++){
		Beam bm = arBmHeader[j];
		if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW ){
			ptBaseHeader= bm.ptCen()-vy*bm.dD(vy)*0.5;
			ptBaseHeader.vis(3);
			sModule = bm.module();
			nColor = bm.color();
			j = arBmHeader.length();
		}
	}

	for(int j=0;j<arBmPacker.length();j++){
		Beam bm = arBmPacker[j];
		if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW ){
			j = arBmPacker.length();
		}
	}
	Beam bmJacksThisOp[0];
	for(int j=0;j<bmJackOverOp.length();j++){
		Beam bm = bmJackOverOp[j];
		if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW ){
			bmJacksThisOp.append(bm);
		}
	}
	
	//Point3d ptTopOp = ptOpCen + el.vecY() * (0.5 * op.height() + dGapT + dTransom) + el.vecZ() * el.vecZ().dotProduct(el.ptOrg() - ptOpCen);
	Point3d ptTopOp = ptOpCen + vy * (0.5 * op.height() + dGapT) + vz * vz.dotProduct(el.ptOrg() - ptOpCen);
	ptTopOp.vis(4);
	
	
	//if(dPackerH > dMaxH)return;

	//--------------------------------------------------------------------------------------------------------------
	//                                                          remove packer
	for(int j=0;j<arBmPacker.length();j++)
	{
		Beam bm = arBmPacker[j];
		if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW )
		{
			bm.dbErase();
		}
	}
	
	if (dTransom<1)
		dTransom=el.dBeamHeight();
	//--------------------------------------------------------------------------------------------------------------
	//                                                       create new packers
	double dDist=abs(vy.dotProduct(ptBaseHeader-ptTopOp));
	double dDistAboveTransom=abs(vy.dotProduct(ptBaseHeader-ptTopTransom));
	Point3d ptCreatePacker=ptBaseHeader;
	ptCreatePacker=plnZ.closestPointTo(ptCreatePacker);
	Point3d ptCreatePackerAbT=plnZ.closestPointTo(ptTopTransom);
	int nRemoveJacks=FALSE;
	
	
	if (dDist<dTransom)
	{
		for(int j=0;j<arBmTransom.length();j++)
		{
			Beam bm = arBmTransom[j];
			if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW ){
				bm.dbErase();
			}
		}
		if (dDist<U(9))//No Packer
		{
			
		} else if (dDist<U(18))//1 Pack
		{
			Beam bmNew;
			bmNew.dbCreate(ptCreatePacker, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, -1, -1);
			bmNew.setModule(sModule);
			bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePacker= ptCreatePacker- el.vecY() * dPackerH;
			bmNew.setColor(nColor);
			bmNew.setType(_kSFPacker);
		}else if (dDist<U(27))//2 Pack
		{
			Beam bmNew;
			bmNew.dbCreate(ptCreatePacker, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, -1, -1);
			bmNew.setModule(sModule);
			bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePacker= ptCreatePacker- el.vecY() * dPackerH;
			bmNew.setColor(nColor);
			bmNew.setType(_kSFPacker);
			
			Beam bmNew2;
			bmNew2.dbCreate(ptCreatePacker, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, -1, -1);
			bmNew2.setModule(sModule);
			bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePacker= ptCreatePacker- el.vecY() * dPackerH;
			bmNew2.setColor(nColor);
			bmNew2.setType(_kSFPacker);
		}else if (dDist<U(36))//3 Pack
		{
			Beam bmNew;
			bmNew.dbCreate(ptCreatePacker, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, -1, -1);
			bmNew.setModule(sModule);
			bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePacker= ptCreatePacker- el.vecY() * dPackerH;
			bmNew.setColor(nColor);
			bmNew.setType(_kSFPacker);
			
			Beam bmNew2;
			bmNew2.dbCreate(ptCreatePacker, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, -1, -1);
			bmNew2.setModule(sModule);
			bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePacker= ptCreatePacker- el.vecY() * dPackerH;
			bmNew2.setColor(nColor);
			bmNew2.setType(_kSFPacker);
			
			Beam bmNew3;
			bmNew3.dbCreate(ptCreatePacker, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, -1, -1);
			bmNew3.setModule(sModule);
			bmNew3.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePacker= ptCreatePacker- el.vecY() * dPackerH;
			bmNew3.setColor(nColor);
			bmNew3.setType(_kSFPacker);
		}
	}
	else if (dDistAboveTransom<=dTransom) // This Option Create the Packer between the Tansom and the Header
	{
		if (dDistAboveTransom<U(9))//No Packer
		{
			
		} else if (dDistAboveTransom<U(18))//1 Pack
		{
			nRemoveJacks=TRUE;
			Beam bmNew;
			bmNew.dbCreate(ptCreatePackerAbT, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, 1, -1);
			bmNew.setModule(sModule);
			bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePackerAbT= ptCreatePackerAbT + el.vecY() * dPackerH;
			bmNew.setColor(nColor);
			bmNew.setType(_kSFPacker);
		}else if (dDistAboveTransom<U(27))//2 Pack
		{
			nRemoveJacks=TRUE;
			Beam bmNew;
			bmNew.dbCreate(ptCreatePackerAbT, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, 1, -1);
			bmNew.setModule(sModule);
			bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePackerAbT= ptCreatePackerAbT + el.vecY() * dPackerH;
			bmNew.setColor(nColor);
			bmNew.setType(_kSFPacker);
			
			Beam bmNew2;
			bmNew2.dbCreate(ptCreatePackerAbT, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, 1, -1);
			bmNew2.setModule(sModule);
			bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePackerAbT= ptCreatePackerAbT + el.vecY() * dPackerH;
			bmNew2.setColor(nColor);
			bmNew2.setType(_kSFPacker);
		}else if (dDistAboveTransom<U(36))//3 Pack
		{
			nRemoveJacks=TRUE;
			Beam bmNew;
			bmNew.dbCreate(ptCreatePackerAbT, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, 1, -1);
			bmNew.setModule(sModule);
			bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePackerAbT= ptCreatePackerAbT + el.vecY() * dPackerH;
			bmNew.setColor(nColor);
			bmNew.setType(_kSFPacker);
			
			Beam bmNew2;
			bmNew2.dbCreate(ptCreatePackerAbT, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, 1, -1);
			bmNew2.setModule(sModule);
			bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePackerAbT= ptCreatePackerAbT + el.vecY() * dPackerH;
			bmNew2.setColor(nColor);
			bmNew2.setType(_kSFPacker);
			
			Beam bmNew3;
			bmNew3.dbCreate(ptCreatePackerAbT, el.vecX(), el.vecY(), el.vecZ(), dOpW, dPackerH, dElVecZ, 0, 1, -1);
			bmNew3.setModule(sModule);
			bmNew3.assignToElementGroup(el, TRUE, 0, 'Z');
			ptCreatePackerAbT= ptCreatePackerAbT + el.vecY() * dPackerH;
			bmNew3.setColor(nColor);
			bmNew3.setType(_kSFPacker);
		}else if (dDistAboveTransom<U(40) && dTransom<U(40))//Copy Transom
		{
			nRemoveJacks=TRUE;
			Beam bmNew;
			bmNew.dbCreate(ptCreatePackerAbT, el.vecX(), el.vecY(), el.vecZ(), dOpW, dTransom, dElVecZ, 0, 1, -1);
			bmNew.setModule(sModule);
			bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
			bmNew.setColor(nColor);
			bmNew.setType(_kSFTransom);

		}
	}
	if (nRemoveJacks)
	{
		for(int j=0;j<bmJacksThisOp.length();j++)
		{
			Beam bm = bmJacksThisOp[j];
			bm.dbErase();
		}
	}
}

if (_bOnElementConstructed)
{
	eraseInstance();
	return;
}



#End
#BeginThumbnail



#End
