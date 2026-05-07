#Version 8
#BeginDescription
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 18.03.2010
* version 1.0: Release Version
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2010 by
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
* date: 18.03.2010
* version 1.0: Release Version
*
*/

Unit(1,"mm"); // script uses mm

//PropDouble dBattenWidth (0, U(38), T("Batten Width"));
//PropDouble dBattenHeight (1, U(20), T("Batten Height"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);


if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	//if (_kExecuteKey=="")
	//	showDialogOnce();
		
	PrEntity ssE("\n"+T("Select a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if( _Element.length()==0 ){
	eraseInstance();
	return;
}

for( int e=0; e<_Element.length(); e++ )
{
	ElementWall el = (ElementWall) _Element[e];
	if (!el.bIsValid()) continue;

	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	Point3d ptOrgEl=cs.ptOrg();
	_Pt0=ptOrgEl;

	double dWallThickness=abs(el.dPosZOutlineBack());
	//Some values and point needed after
	
	Plane plnFront (ptOrgEl, vz);

	Opening opAll[]=el.opening();
	
	String sName;
	String sMaterial;
	String sGrade;
	String sInformation;
	String sLabel;
	String sSublabel;
	String sSublabel2;
	int nColor=32;
	double dBmWidth=U(38);
	double dBmHeight=U(89);
	Beam bmAll[]=el.beam();
	PlaneProfile pp(cs);
	for (int n=0; n<bmAll.length(); n++)
	{
		PlaneProfile ppBm(cs);
		//PlaneProfile ppBmContour(cs);
		ppBm = bmAll[n].realBody().extractContactFaceInPlane(plnFront, U(40));
		ppBm.transformBy(U(0.01)*vy.rotateBy(n*123.456,vz));
		ppBm.shrink(-U(2));
		pp.unionWith(ppBm);
		if (bmAll[n].type()==_kKingStud || bmAll[n].type()==_kSFSupportingBeam )
		{
			sName=bmAll[n].name();
			sMaterial=bmAll[n].material();
			sGrade=bmAll[n].grade();
			sInformation=bmAll[n].information();
			sLabel=bmAll[n].label();
			sSublabel=bmAll[n].subLabel();
			sSublabel2=bmAll[n].subLabel2();
			dBmWidth=bmAll[n].dD(vx);
			dBmHeight=bmAll[n].dD(vz);
			nColor=bmAll[n].color();
		}
	}
	pp.shrink(U(2));
	
	Beam bmNew[0];
	for (int n=0; n<opAll.length(); n++)
	{
		Opening op=opAll[n];
		int nDoor=FALSE;
		if (op.openingType()==_kDoor)
			nDoor=TRUE;
		
		PLine plOp=op.plShape();
		plOp.vis();
		Point3d ptAllVertex[]=plOp.vertexPoints(FALSE);
		Point3d ptCenOp;
		ptCenOp.setToAverage(ptAllVertex);

		//Create the OSB Around the Opening
		ptAllVertex=plnFront.projectPoints(ptAllVertex);
		for (int j=0; j<ptAllVertex.length()-1; j++)
		{
			int nHeader=FALSE;
			LineSeg ls (ptAllVertex[j+1], ptAllVertex[j]);
			Vector3d vxBm=ptAllVertex[j+1]-ptAllVertex[j];
			
			
			double dLen=vxBm.length();
			vxBm.normalize();
			if (abs(vxBm.dotProduct(vx))<0.98)
				continue;
			
			Vector3d vAux=ls.ptMid()-ptCenOp;
			vAux.normalize();
			Vector3d vyBm=vxBm.crossProduct(vz);
			vyBm.normalize();
			if (vyBm.dotProduct(vAux)<0)
				vyBm=-vyBm;
			Vector3d vzBm=vz;
			
			if (vyBm.dotProduct(-vy)>0.95 && nDoor)
				continue;

			if (ls.ptMid().Z()>ptCenOp.Z())
			{
				nHeader=TRUE;
			}
			else if (abs(ls.ptMid().Z()-ptOrgEl.Z())<dBmWidth)
			{
				continue;
			}
			
			//if (abs(vyBm.dotProduct(vy))>0.95 && bCorners==1)//Horizontal
			//	dLen=dLen+dBattenWidth*2;
			
			//if (abs(vyBm.dotProduct(vx))>0.95 && bCorners==0)//Vertical
			//	dLen=dLen+dBattenWidth*2;		
			//vxBm.crossProduct(vyBm);
			vxBm.vis(ptCenOp, 1);
			vyBm.vis(ptCenOp, 3);
			vzBm.vis(ptCenOp, 150);
			
			
			Beam bm;
			bm.dbCreate(ls.ptMid(), vxBm, vyBm, vzBm, dLen, dBmWidth, dBmHeight, 0, 1, -1);
			bm.setColor(nColor);
			bm.setName(sName);
			bm.setMaterial(sMaterial);
			bm.setGrade(sGrade);
			
			bm.setInformation(sInformation);
			bm.setLabel(sLabel);
			bm.setSubLabel(sSublabel);
			bm.setSubLabel2(sSublabel2);
			if (nHeader)
				bm.setType(_kHeader);
			else
				bm.setType(_kSill);
			bm.realBody().vis(2);
			
			bm.assignToElementGroup(el, TRUE, 0, 'Z');
			bmNew.append(bm);
		}
	}
	for (int n=0; n<bmNew.length(); n++)
	{
		PlaneProfile ppBm(cs);
		//PlaneProfile ppBmContour(cs);
		ppBm = bmNew[n].realBody().extractContactFaceInPlane(plnFront, U(40));
		ppBm.intersectWith(pp);
		if ((ppBm.area()/U(1)*U(1))>U(5))
		{
			bmNew[n].dbErase();
		}
	}
}

eraseInstance();
return;





#End
#BeginThumbnail

#End
