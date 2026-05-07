#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
13.07.2010  -  version 1.1 Release







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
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
* date: 07.05.2010
* version 1.0: Release Version
*
* date: 13.07.2010
* version 1.1: Fix the issue of multiple beams and unlimited beams
*/

Unit(1,"mm"); // script uses mm

int nBmType[0];
String sBmName[0];

String sArNY[] = {T("No"), T("Yes")};
PropString strStager (0, sArNY,T("Stager the Blocking"));

PropString strNailing (1, sArNY,T("Set Blocking as NO Nail"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

int nStager=sArNY.find(strStager);
int nNoNail=sArNY.find(strNailing);

double dMinLength=U(50);

if(_bOnInsert)
{
	if( insertCycleCount()>1 )
	{
		eraseInstance();
		return;
	}

	if (_kExecuteKey=="")
		showDialogOnce();

	PrEntity ssE(T("Select one or More Elements"), ElementWallSF());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	//Insert the TSL again for each Element
	TslInst tsl;
	String sScriptName = scriptName(); // name of the script
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	String lstPropString[0];
	double lstPropDouble[0];
	lstPropString.append(strStager);
	lstPropString.append(strNailing);
	
	Map mpToClone;
	mpToClone.setInt("ExecutionMode",0);

	for (int i=0; i<_Element.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Element[i]);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpToClone);
	}

	//_Element.append(getElement(T("Select an element")));
	_Map.setInt("ExecutionMode",0);
	eraseInstance();
	return;
}

double dHeightAr[0];

if (_Element.length()==0)
{
	eraseInstance();
	return;
}

if (_bOnElementConstructed)
{
	_Map.setInt("ExecutionMode",0);
}

int nExecutionMode = 1;
if (_Map.hasInt("ExecutionMode"))
{
	nExecutionMode = _Map.getInt("ExecutionMode");
}

//Point3d ptToDisplay[0];

Element el=_Element[0];

if (!el.bIsValid())
{
	eraseInstance();
	return;
}

CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
_Pt0=csEl.ptOrg();

if (nExecutionMode==0)
{
	//reportNotice("yes"+scriptName());
	_Map=Map();
	Beam bmVer[0];
	Beam bmAll[]=el.beam();
	Beam bmHor[]=vy.filterBeamsPerpendicularSort(bmAll);
	
	Beam bmAngleLeft[0];
	Beam bmAngleRight[0];
	
	for (int i = 0; i < bmAll.length(); i++)
	{
		if ( bmAll[i].type()==_kSFAngledTPLeft )
		{
			bmAngleLeft.append(bmAll[i]);
		}
		else if( bmAll[i].type()==_kSFAngledTPRight )
		{
			bmAngleRight.append(bmAll[i]);
		}
	}
	
	bmVer.append(bmAngleLeft);
	bmVer.append(vx.filterBeamsPerpendicularSort(bmAll));
	bmVer.append(bmAngleRight);

	if (bmVer.length()<1)	
	{
		return;
	}
	
	double dBeamWidth=bmVer[0].dD(vx);
	double dBeamHeight=bmVer[0].dD(vz);
// collect opening pp's
	PlaneProfile ppOp(csEl);
	Opening op[0];
	op = el.opening();
	for (int i = 0; i < op.length(); i++)
	{
		PlaneProfile ppTemp(csEl);
		ppTemp.joinRing(op[i].plShape(), FALSE);
		ppTemp.shrink(- U(5));
		ppOp.unionWith(ppTemp);
	}

	PlaneProfile ppShapeBeams(csEl);
	Plane plnZ (csEl.ptOrg(), vz);
	for (int i=0; i<bmHor.length(); i++)
	{
		Beam bm=bmHor[i];

		PlaneProfile ppBm(csEl);
		ppBm = bm.realBody().extractContactFaceInPlane(plnZ, dBeamHeight);
		
		ppBm .transformBy(U(0.01)*vy.rotateBy(i*123.456,vz));
		ppBm.shrink(-U(2));
		ppShapeBeams.unionWith(ppBm);

	}
	ppShapeBeams.shrink(U(2));
	ppShapeBeams.unionWith(ppOp);
	
	LineSeg lsEl=el.segmentMinMax();
	Point3d ptStart=lsEl.ptStart();
	Point3d ptEnd=lsEl.ptEnd();
	
	double dElHeight=abs(vy.dotProduct(ptStart-ptEnd));
	dHeightAr.append(dElHeight*0.5);
	//reportNotice("\n"+dElHeight);
	
	ptStart=plnZ.closestPointTo(ptStart);
	ptEnd=plnZ.closestPointTo(ptEnd);
	
	Vector3d vAux=ptEnd-ptStart;
	vAux.normalize();
	
	Vector3d vDirection=vx;
	if (vx.dotProduct(vAux)<0)
	{
		vDirection=-vDirection;
	}

	vDirection.vis(ptStart);
	
	for (int d=0; d<dHeightAr.length(); d++)
	{
		Line ln(csEl.ptOrg()+vy*(dHeightAr[d])-vz*(dBeamHeight*0.5), vx);
		ptStart=ln.closestPointTo(ptStart);
		ptEnd=ln.closestPointTo(ptEnd);
		LineSeg ls(ptStart, ptEnd);
		Point3d ptAux=ls.ptMid();
		ptAux.vis(1);
		double dLengthFullBlock=(ptStart-ptEnd).length();
		Beam bmFullBlock;
		bmFullBlock.dbCreate(ls.ptMid(), vx, vy, vz, dLengthFullBlock, dBeamWidth, dBeamHeight, 0, 0, 0);
		bmFullBlock.setGrade(bmAll[0].grade());
		bmFullBlock.setMaterial(bmAll[0].material());
		bmFullBlock.setType(_kSFBlocking);
		bmFullBlock.setName("BLOCKING");

		bmFullBlock.setColor(32);
		
		Beam bmToSplit=bmFullBlock;

		PlaneProfile ppBlocking = bmToSplit.envelopeBody(TRUE, TRUE).extractContactFaceInPlane(plnZ, dBeamHeight);
		
		Beam bmVerValid[0];
		for (int b = 0 ; b < bmVer.length(); b++)
		{
			Beam bm=	bmVer[b];
			PlaneProfile ppBm = bm.envelopeBody(TRUE, TRUE).extractContactFaceInPlane(plnZ, dBeamHeight);
			ppBm.intersectWith(ppBlocking);
			if (ppBm.area()/(U(1)*U(1)) > U(10))
				bmVerValid.append(bm);
		}
		
		Beam bmAux[0];
		bmAux=Beam().filterBeamsHalfLineIntersectSort(bmVer, ptStart, -vDirection);
		if (bmAux.length()>0)
			bmVerValid.append(bmAux[0]);

		bmAux.setLength(0);
		bmAux=Beam().filterBeamsHalfLineIntersectSort(bmVer, ptEnd, vDirection);

		if (bmAux.length()>0)
		{
			bmAux[0].realBody().vis();
			bmVerValid.append(bmAux[0]);
		}
		
		for (int i=0; i<bmVerValid.length()-1; i++)
			for (int j=i+1; j<bmVerValid.length(); j++)
			{
				if (bmVerValid[i].handle()==bmVerValid[j].handle())
				{
					bmVerValid.removeAt(i);
					i--;
					break;
				}
			}
		
		bmVerValid=vx.filterBeamsPerpendicularSort(bmVerValid);
		
		
		Point3d ptCentPointBeams[0];

		Point3d ptToSplit[0];
		//central line in the split beam
		Vector3d vxBm=bmToSplit.vecX();
		Line lnSplitBm(bmToSplit.ptCen(),bmToSplit.vecX()); 

		double dBmH=bmToSplit.dD(bmToSplit.vecY()); 
		double dBmW=bmToSplit.dD(bmToSplit.vecZ());
		//find the points where the beams have intersection
		for(int j=0; j<bmVerValid.length(); j++)
		{
			Point3d ptIntersection[0];
			Body bdAll=bmVerValid[j].envelopeBody(TRUE, TRUE);
			ptIntersection.append(bdAll.intersectPoints(lnSplitBm));
			
			if (ptIntersection.length()>1)
			{
				LineSeg ls1 (ptIntersection[0], ptIntersection[ptIntersection.length()-1]);
				ptToSplit.append(ls1.ptMid());
			}
		}
			
		Beam bmAllBlocking[0];
		int nOffset=0;
		if (nStager)
			nOffset=1;
		
		for(int j=0; j<ptToSplit.length()-1; j++)
		{
			
			//take the points where the nwe beam will be located
			//ptToSplit[j].vis(2);
			LineSeg ls(ptToSplit[j], ptToSplit[j+1]);
			ls.ptMid().vis();
			double dNewLength=(ptToSplit[j]-ptToSplit[j+1]).length()-dBeamWidth;
			if (nStager)
			{
				nOffset=pow(-1,j);
			}
			if (dNewLength>dMinLength)
			{
				Beam bmBlock;
				bmBlock.dbCreate(ls.ptMid(), bmToSplit.vecX(), vy, vz, (ptToSplit[j]-ptToSplit[j+1]).length()-dBeamWidth, dBmH, dBmW, 0, nOffset, 0);
				bmBlock.setType(_kSFBlocking);
				bmBlock.setName("BLOCKING");
				bmBlock.setMaterial(bmToSplit.material());
				bmBlock.setGrade(bmToSplit.grade());
				bmBlock.setColor(bmToSplit.color());
				bmBlock.assignToElementGroup(el, TRUE, 0, 'Z');
				if (nNoNail)
				{
					bmBlock.setBeamCode("BLOCKING;;;;;;;;NO;");
				}
				
				Beam bmAux1[0];
				bmAux1=Beam().filterBeamsHalfLineIntersectSort(bmVer, ls.ptMid(), vx);
				if (bmAux1.length()>0)
					bmBlock.stretchStaticTo(bmAux1[0], true);
		
				Beam bmAux2[0];
				bmAux2=Beam().filterBeamsHalfLineIntersectSort(bmVer, ls.ptMid(), -vx);
				if (bmAux2.length()>0)
					bmBlock.stretchStaticTo(bmAux2[0], true);
				
				bmAllBlocking.append(bmBlock);
			}
			
		}
		
		for (int b = 0 ; b < bmAllBlocking.length(); b++)
		{
			Beam bm=	bmAllBlocking[b];
			PlaneProfile ppBm = bm.envelopeBody(TRUE, TRUE).extractContactFaceInPlane(plnZ, dBeamHeight);
			ppBm.intersectWith(ppShapeBeams);
			if (ppBm.area()/(U(1)*U(1)) > U(10))
				bm.dbErase();
		}
	
		//Beam bmBc[0];	
		for (int i = 0 ; i < bmAllBlocking.length(); i++)
		{	
			//PlaneProfile ppBlock(csEl);
			PlaneProfile ppBlock= bmAllBlocking[i].envelopeBody(TRUE, TRUE).extractContactFaceInPlane(plnZ, el.zone(0).dH());
			//ppSh.shrink(U(5));
			for (int b = 0 ; b < bmAll.length(); b++)
			{	
				PlaneProfile ppBm(csEl); 
				ppBm= bmAll[b].realBody().extractContactFaceInPlane(plnZ, el.zone(0).dH());
				ppBm.intersectWith(ppBlock);
				ppBm.vis();
				if ((ppBm.area()/(U(1)*U(1))) > U(10))
				{
					//reportNotice("TRUE");
					BeamCut bc(bmAll[b].ptCen(),bmAll[b].vecX(),bmAll[b].vecY(),bmAll[b].vecZ(), bmAll[b].dL(), bmAll[b].dW(), bmAll[b].dH()+U(2),0,0,0); 
					bmAllBlocking[i].addToolStatic(bc);//.addMeToGenBeamsIntersect(bmAllBlocking);
					//bmBc.append(bmVer[b]);
				}
			}
		}

		Point3d ptDisplay[0];
		for (int b = 0 ; b < bmAllBlocking.length(); b++)
		{
			ptDisplay.append(bmAllBlocking[b].ptCen());
		}
		_Map.appendPoint3dArray("Points", ptDisplay);
		bmToSplit.dbErase();
	}

	_Map.setInt("ExecutionMode",1);
}

Point3d ptToDisplay[0];
if (_Map.hasPoint3dArray("Points"));
for (int i=0; i<_Map.length(); i++)
{
	if (_Map.keyAt(i)=="Points")
		ptToDisplay.append(_Map.getPoint3dArray(i));
}
	
Display dp(-1);

for (int i=0; i<ptToDisplay.length(); i++)
{
	LineSeg ls (ptToDisplay[i]-vx*U(5), ptToDisplay[i]+vx*U(5));
	dp.draw(ls);
}

if (_bOnElementConstructed)
{
	eraseInstance();
	return;
}
#End
#BeginThumbnail




#End
