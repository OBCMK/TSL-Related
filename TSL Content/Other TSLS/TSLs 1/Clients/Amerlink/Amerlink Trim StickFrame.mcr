#Version 7
#BeginDescription
v: 1.3 bugfix. Date: 05/Mar/2007 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.2 bugfix. Date: 09/Feb/2007 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 allow shape windows. Date: 07/Feb/2007 Author: Alberto Jena (aj@hsb-cad.com)
v:1.0: initial version (12/Jan/2006)
Author: Santiago Ramírez (sr@hsb-cad.com)

*  COPYRIGHT

*  ---------

*  Copyright (C) 2006 by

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

* Revised: 

* Change: First revision

*










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
Unit (1,"mm");

PropDouble dDe(0, U(13, 0), T("Milling depth"));

// milling widths
PropDouble dWt(1, U(100, 3.5), T("Milling width top"));
PropDouble dWb(2, U(70, 1.5), T("Milling width bottom"));
PropDouble dWs(3, U(33, 3.5), T("Milling width sides"));
PropDouble dTd(4, U(27, 1.5), T("Trim Depth"));

int nFlag=FALSE;

if (_bOnInsert) {
	showDialogOnce();
	Opening opng = getOpening();
	_Opening.append(opng);
	nFlag=TRUE;
	_Map.setInt("nFlag",nFlag);
	return;
}

nFlag=_Map.getInt("nFlag");
_Map = Map();

if (_Opening.length()==0) return;
Opening opn = _Opening[0];
if (!opn.bIsValid()) return;
setDependencyOnEntity(opn);

Element elMain = _Opening[0].element();

//_Element.append(_Opening[0].element());
_Pt0 = _Opening[0].coordSys().ptOrg();
// check execute conditions
if (!elMain.bIsValid()) return;

ElementWallSF el = (ElementWallSF) elMain;

if (!el.bIsValid()) return;


// define origin plane

CoordSys cs = el.coordSys(); // vecZ points against wall arrow

Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();

assignToElementGroup(el,TRUE,0,'E');

int arNZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
int nZone=0;
Point3d ptZn;

//Select  all the beams with code "HSB-PL14"

GenBeam arLogs[0];

for (int i=0; i<arNZone.length(); i++)
{
	ElemZone elZone=el.zone(arNZone[i]);
	if (elZone.code()=="HSB-PL14")
	{
		double dThick=elZone.dH();
		nZone=arNZone[i];
		ptZn=elZone.ptOrg()+vz*dThick;
		arLogs=el.genBeam(arNZone[i]);
	}
}

ptZn.vis(1);

//Plane locate in the front of the   "HSB-PL14" beams
Plane pnSheetZone(ptZn,vz);
//pnSheetZone.vis(4);


PLine plEnvOpn = opn.plShape();
plEnvOpn.projectPointsToPlane(pnSheetZone, vz);
plEnvOpn.transformBy(-vz*dDe);
plEnvOpn.vis(1);
Point3d ptExtremeOp[]=plEnvOpn.vertexPoints(TRUE);

if (ptExtremeOp.length()<3)
{
	eraseInstance();
	 return;
}

Point3d ptCenter;
ptCenter.setToAverage(ptExtremeOp); 
ptCenter.vis();
int nShape=FALSE;

if (ptExtremeOp.length()!=4)
	nShape=TRUE;
else
{
	if (abs((ptExtremeOp[0]-ptExtremeOp[1]).length()-(ptExtremeOp[2]-ptExtremeOp[3]).length())>0.01)
		nShape=TRUE;
}


if (nShape)
{
	Point3d ptAux=ptExtremeOp[0];
	ptExtremeOp.append(ptAux);
	PLine plOut=plEnvOpn;
	PlaneProfile ppOp (plEnvOpn);
	ppOp.shrink(-dWs);
	PLine plTmp[]=ppOp.allRings();
	plOut=plTmp[0];
	
	Body bdOpShape (plOut, vz*(U(100)));
		
	SolidSubtract sosuOp(bdOpShape);
	sosuOp.addMeToGenBeamsIntersect(arLogs);

	for(int i=0; i<ptExtremeOp.length()-1; i++)
	{
		int iN = i==ptExtremeOp.length()-2 ? 0 : i+1;
		int iP = i==0 ? ptExtremeOp.length()-2 : i-1;
		
		//Actual
		Point3d ptSt=ptExtremeOp[i];
		//ptSt.vis();
		Point3d ptEn=ptExtremeOp[i+1];
		//ptEn.vis();
		Vector3d vecSeg=ptEn-ptSt;
		double dSegLen=(ptEn-ptSt).length();
		vecSeg.normalize();
		//vecSeg.vis(ptSt, 1);
		Vector3d vecOut=vz.crossProduct(vecSeg);
		if (vecOut.dotProduct(ptCenter-ptSt)>0)
		{
			vecOut=-vecOut;
		}

		//vecOut.vis(ptSt, 1);
		Line ln (ptSt+vecOut*dWs, vecSeg);
		
		//Next
		Point3d ptStNxt=ptExtremeOp[iN];
		//ptStNxt.vis();
		Point3d ptEnNxt=ptExtremeOp[iN+1];
		//ptEnNxt.vis();
		Vector3d vecSegNxt=ptEnNxt-ptStNxt;
		double dSegLenNxt=(ptEnNxt-ptStNxt).length();
		vecSegNxt.normalize();
		Vector3d vecOutNxt=vz.crossProduct(vecSegNxt);
		if (vecOutNxt.dotProduct(ptCenter-ptStNxt)>0)
		{
			vecOutNxt=-vecOutNxt;
		}
		Line lnNxt (ptStNxt+vecOutNxt*dWs, vecSegNxt);
		
		//Prev
		Point3d ptStPrv=ptExtremeOp[iP];
		//ptStPrv.vis();
		Point3d ptEnPrv=ptExtremeOp[iP+1];
		//ptEnPrvvis();
		Vector3d vecSegPrv=ptEnPrv-ptStPrv;
		double dSegLenPrv=(ptEnPrv-ptStPrv).length();
		vecSegPrv.normalize();
		Vector3d vecOutPrv=vz.crossProduct(vecSegPrv);
		if (vecOutPrv.dotProduct(ptCenter-ptStPrv)>0)
		{
			vecOutPrv=-vecOutPrv;
		}
		Line lnPrv (ptStPrv+vecOutPrv*dWs, vecSegPrv);
		
		Point3d pt_1=ln.closestPointTo(lnNxt);
		Point3d pt_2=ln.closestPointTo(lnPrv);
		
		double dLen=(pt_1-pt_2).length();
		
		LineSeg ls(pt_1,pt_2);


		Point3d ptMill=ls.ptMid();
		
		PLine plTrim(vx);
		plTrim.addVertex(ptSt);
		ptSt.vis(0);
		plTrim.addVertex(ptEn);
		ptEn.vis(0);
		plTrim.addVertex(pt_1);
		pt_1.vis(0);
		plTrim.addVertex(pt_2);
		pt_2.vis(0);
		plTrim.close();
		
		Body bdTrim (plTrim, vz*dTd);
		bdTrim.vis(2);
		if (_bOnElementConstructed==TRUE || nFlag==TRUE)
		{
			Beam bmTrim;
			bmTrim.dbCreate(bdTrim);
			bmTrim.setColor(32);
			//_Map.setEntity("bmBuckLeft",bmBuckLeft);
			bmTrim.assignToElementGroup(el,TRUE,0,'Z');
		}
	}
}
else
{


//the reference points now are proyected at the  "HSB-PL14" beams for locate the mill and the new beams

//Point3d ptDefOp[]=pnSheetZone.projectPoints(ptOpn);
Point3d ptDefOp[0];
ptDefOp=ptExtremeOp;
//ptAuxTop=ptDefOp[0];
//ptAuxBottom=ptDefOp[1];
//ptAuxLeft=ptDefOp[2];
//ptAuxRight=ptDefOp[3];
//ptMid =ptDefOp[4];

Point3d ptMid =ptCenter+vy*(opn.height()*0.5);

Point3d ptAuxTop=ptMid;
Point3d ptAuxBottom=ptCenter-vy*(opn.height()*0.5);
Point3d ptAuxLeft=ptCenter-vx*(opn.width()*0.5);
Point3d ptAuxRight=ptCenter+vx*(opn.width()*0.5);



ptAuxTop.vis(1);
ptAuxBottom.vis(1);
ptAuxLeft.vis(1);
ptAuxRight.vis(1);
ptMid.vis(7);
// create milling on top of opening
double dLen = opn.width()+ dWs*2;

Point3d ptMill = ptMid;
Point3d ptTop = ptMill;

//////MILLING
//if (dDe>0)
//{
	// create milling below opening
	//ptMill -= el.vecY()*(opn.height()+dWb);
	BeamCut bcBot(ptAuxBottom, vz, vy, vx, U(100),dWb*2, dLen, 1,0,0);
	Body bdBO=bcBot.cuttingBody();
	bdBO.vis(3);
	bcBot.addMeToGenBeamsIntersect(arLogs);

	// create left milling
	//ptMill += el.vecY()*(dWb)-vx*(opn.width()+dWs)*0.5;
	BeamCut bcL(ptAuxLeft, vz, vy, vx, U(100),opn.height(), dWs*2, 1,0,0);
	Body bdLO=bcL.cuttingBody();
	bdLO.vis(3);
	bcL.addMeToGenBeamsIntersect(arLogs);

	// create right milling
	//ptMill += vx*(opn.width()+dWs);
	//ptMill.vis(40);
	BeamCut bcR (ptAuxRight, vz, vy, vx, U(100),opn.height(), dWs*2, 1,0,0);
	Body bdRO=bcR.cuttingBody();
	bdRO.vis(3);
	bcR.addMeToGenBeamsIntersect(arLogs);

	// create top milling
	//ptTop.vis(1);
	BeamCut bcTop(ptAuxTop, vz, vy, vx, U(100),dWt*2, dLen,1,0,0);
	Body bdTO=bcTop.cuttingBody();
	bdTO.vis(3);
	bcTop.addMeToGenBeamsIntersect(arLogs);
//}

////  BEAMS CREATION
if (_bOnElementConstructed==TRUE || nFlag==TRUE)
{
Beam bmTrimTop;
bmTrimTop.dbCreate(ptMid, vx, vy, vz, opn.width()+(dWs*2), dWt, dTd, 0, 1, 1);
//Body bdT(ptMid-vz*dDe, vx, vy, vz, opn.width()+(dWs*2), dWt, dTd, 0, 1, 1);
//bdT.vis(1);
bmTrimTop.setColor(32);
bmTrimTop.assignToElementGroup(el,TRUE,0,'Z');

Beam bmTrimBottom;
bmTrimBottom.dbCreate(ptMid-vy*opn.height(), vx, vy, vz, opn.width()+(dWs*2), dWb, dTd, 0, -1, 1);
//Body bdB(ptMid-vy*opn.height()-vz*dDe, vx, vy, vz, opn.width()+(dWs*2), dWb, dTd, 0, -1, 1);
//bdB.vis(1);
bmTrimBottom.setColor(32);
bmTrimBottom.assignToElementGroup(el,TRUE,0,'Z');

Beam bmTrimLeft;
bmTrimLeft.dbCreate(ptMid-vy*(opn.height()*0.5)-vx*(opn.width()*0.5), vy, vx, vz, opn.height(), dWs, dTd, 0, -1, 1);
//Body bdL(ptMid-vy*(opn.height()*0.5)-vx*(opn.width()*0.5)-vz*dDe, vy, vx, vz, opn.height(), dWs, dTd, 0, -1, 1);
//bdL.vis(1);
bmTrimLeft.setColor(32);
bmTrimLeft.assignToElementGroup(el,TRUE,0,'Z');

Beam bmTrimRight;
bmTrimRight.dbCreate(ptMid-vy*(opn.height()*0.5)+vx*(opn.width()*0.5), vy, vx, vz, opn.height(), dWs, dTd, 0, 1,1);
//Body bdR(ptMid-vy*(opn.height()*0.5)+vx*(opn.width()*0.5)-vz*dDe, vy, vx, vz, opn.height(), dWs, dTd, 0, 1,1);
//bdR.vis(1);
bmTrimRight.setColor(32);
bmTrimRight.assignToElementGroup(el,TRUE,0,'Z');

Vector3d vecTopAux ((ptAuxLeft+vy*(opn.height()*0.5) + vy*dWt - vx*dWs) - (ptAuxLeft+vy*(opn.height()*0.5)));
vecTopAux.normalize();
Vector3d vecTopCutXLeft = vz.crossProduct(vecTopAux);
vecTopCutXLeft.vis(ptAuxLeft, 1); 

Cut ctTopLeft (ptAuxLeft+vy*(opn.height()*0.5), vecTopCutXLeft);
bmTrimTop.addToolStatic(ctTopLeft);

Cut ctTrimLeft (ptAuxLeft+vy*(opn.height()*0.5), -vecTopCutXLeft);
bmTrimLeft.addToolStatic(ctTrimLeft, 1);


////   TRIM vector orientation
Vector3d vecTopAux1 ((ptAuxRight+vy*(opn.height()*0.5) + vy*dWt + vx*dWs) - (ptAuxRight+vy*(opn.height()*0.5)));
vecTopAux1.normalize();

Vector3d vecTopCutXRight = vz.crossProduct(vecTopAux1);
vecTopCutXRight.vis(ptAuxRight, 1); 


//creating MILL
Cut ctTopRight (ptAuxRight+vy*(opn.height()*0.5), -vecTopCutXRight);
bmTrimTop.addToolStatic(ctTopRight);

Cut ctTrimRight (ptAuxRight+vy*(opn.height()*0.5), vecTopCutXRight);
bmTrimRight.addToolStatic(ctTrimRight, 1);

}

}
//display
double dSize = Unit(35, "mm");
Display dspl (-1);
Point3d ptDisp=_Pt0+vy*U(25)+vx*U(25);
PLine pl1(el.vecY());
PLine pl2(el.vecX());
pl1.addVertex(ptDisp+el.vecX()*U(10));
pl1.addVertex(ptDisp-el.vecX()*U(10));
pl2.addVertex(ptDisp-el.vecY()*U(10));
pl2.addVertex(ptDisp+el.vecY()*U(10));
dspl.draw(pl1);
dspl.draw(pl2);

















#End
#BeginThumbnail










#End
