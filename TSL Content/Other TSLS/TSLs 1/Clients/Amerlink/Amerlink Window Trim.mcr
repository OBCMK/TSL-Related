#Version 7
#BeginDescription
v: 1.6 allow depth of zero. Date: 09/Feb/2007 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.5 allow octagon windows. Date: 07/Feb/2007 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.4 bugfix with the trims. Date: 11/Dic/2006 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.3 erase the top and bottom bucks. Date: 08/Dic/2006 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.2 add the trim. Date: 13/Nov/2006 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.1 add the buck. Date: 20/09/2006 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 initial version. Date: 13/09/2006 Author: Alberto Jena (aj@hsb-cad.com)





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
Unit (1,"mm");
PropDouble dDe(0, U(0,0), T("Milling depth"));

// milling widths
PropDouble dWt(1, U(100, 3), T("Milling width top"));
PropDouble dWb(2, U(70, 2), T("Milling width bottom"));
PropDouble dWs(3, U(33, 3), T("Milling width sides"));
PropDouble dTd(4, U(27, 1), T("Trim Depth"));

PropDouble dBH(5, U(10, 4.5), T("Buck Height"));
PropDouble dBW(6, U(4, 1.5), T("Buck Width"));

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

_Element.append(_Opening[0].element());
_Pt0 = _Opening[0].coordSys().ptOrg();
// check execute conditions
if (_Element.length()==0) return;
ElementLog el = (ElementLog) _Element[0];
if (!el.bIsValid()) return;

if (_Opening.length()==0) return;
OpeningLog opn = (OpeningLog) _Opening[0];
if (!opn.bIsValid()) return;

setDependencyOnEntity(opn);

double dLogWith = el.dBeamWidth();
// define origin plane
PLine pl =el. plOutlineWall();
Point3d arPts[] =  pl.vertexPoints(TRUE);  
CoordSys cs = el.coordSys(); // vecZ points against wall arrow

Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();

Point3d ptSnap;
Vector3d vecTest = arPts[1]-arPts[3];
if (vecTest.dotProduct(cs.vecZ()) > 0) 
	ptSnap = arPts[1];
else
	ptSnap = arPts[3];
Plane plSnap(ptSnap, -el.vecZ());
Vector3d vecL2R = arPts[0] - arPts[1];
vecL2R = el.vecY().crossProduct(el.vecZ());
vecL2R.normalize();
vecL2R.vis(arPts[0], 3);

// add the script entity to the element group itself
assignToElementGroup(el,TRUE,0,'E');

// define midPoint on top of opening.
CoordSys csOp = opn.coordSys();

Point3d ptMid = csOp.ptOrg();
Vector3d vxOp=csOp.vecX();//vxOp.vis(_Pt0, 1);
Vector3d vyOp=csOp.vecY();//vyOp.vis(_Pt0, 3);
Vector3d vzOp=csOp.vecZ();//vzOp.vis(_Pt0, 150);

// define tolerance toavoid modeling problems
//double dTol = U(2,.125);
double dTol = U(0, 0);
Beam arLogs[] = el.beam();
for (int i=0; i<arLogs.length(); i++)
{
	if (arLogs[i].type()!=_kLog)
	{
		arLogs.removeAt(i);
		i--;
	}
}

Plane pnSheetZone(el.ptOrg(), el.vecZ());
PLine plEnvOpn = opn.plShape();
plEnvOpn.projectPointsToPlane(pnSheetZone, vz);

plEnvOpn.transformBy(-vz*dDe);
plEnvOpn.vis(1);

Point3d ptExtremeOp[]=plEnvOpn.vertexPoints(FALSE);

if (ptExtremeOp.length()>5)
{
	PLine plOut=plEnvOpn;
	PlaneProfile ppOp (plEnvOpn);
	ppOp.shrink(-dWs);
	PLine plTmp[]=ppOp.allRings();
	plOut=plTmp[0];
		
	Body bdOpShape (plOut, vz*U(100));
		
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
		Vector3d vecOut=vz.crossProduct(vecSeg);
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
		Line lnPrv (ptStPrv+vecOutPrv*dWs, vecSegPrv);
		
		Point3d pt_1=ln.closestPointTo(lnNxt);
		Point3d pt_2=ln.closestPointTo(lnPrv);
		
		double dLen=(pt_1-pt_2).length();
		
		LineSeg ls(pt_1,pt_2);


		Point3d ptMill=ls.ptMid();
		
		if (dDe>0)
		{
			// create milling below opening
			
			//BeamCut bcBot(ptMill, vecSeg, vz, -vecOut, dLen,dDe*3, dWs, 0,1,1);
			//bcBot.setDoSolid(FALSE);
			//bcBot.cuttingBody().vis(1);
			//bcBot.addMeToGenBeamsIntersect(arLogs);
		}
		
		
		PLine plTrim(vx);
		plTrim.addVertex(ptSt);
		plTrim.addVertex(ptEn);
		plTrim.addVertex(pt_1);
		plTrim.addVertex(pt_2);
		plTrim.close();
		
		Body bdTrim (plTrim, vz*dTd);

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
	
	
	

ptMid  = ptMid .projectPoint(plSnap,0);
ptMid += vxOp*opn.width()*0.5;
if (vyOp.dotProduct(vy)>0)
{
	ptMid += vyOp*opn.height();
}
//ptMid.vis(1);



// create milling on top of opening
double dLen = opn.width() + dWs*2;

Point3d ptMill = ptMid +cs.vecZ()*dTol;
Point3d ptTop = ptMill;

if (dDe>0)
{
	// create milling below opening
	ptMill -= el.vecY()*(opn.height()+dWb);
	BeamCut bcBot(ptMill, -cs.vecZ(), -cs.vecX(), cs.vecY(),(dDe+dTol)*2,dLen, dWb, 0,0,1);
	bcBot.addMeToGenBeamsIntersect(arLogs);

	// create left milling
	ptMill += el.vecY()*(dWb)-vecL2R*(opn.width()+dWs)*0.5;
	BeamCut bcL(ptMill, -cs.vecZ(), -cs.vecX(), cs.vecY(),(dDe+dTol)*2,dWs, opn.height(), 0,0,1);
	bcL.addMeToGenBeamsIntersect(arLogs);

	// create right milling
	ptMill += vecL2R*(opn.width()+dWs);
	//ptMill.vis(40);
	BeamCut bcR (ptMill, -cs.vecZ(), -cs.vecX(), cs.vecY(),(dDe+dTol)*2,dWs, opn.height(), 0,0,1);
	bcR.addMeToGenBeamsIntersect(arLogs);

	// create top milling
	//ptTop.vis(1);
	BeamCut bcTop(ptTop, -cs.vecZ(), -cs.vecX(), cs.vecY(),(dDe+dTol)*2,dLen, dWt, 0,0,1);
	bcTop.addMeToGenBeamsIntersect(arLogs);
}

Point3d ptAuxTop=ptMid-vz*dDe;
Point3d ptAuxBottom=ptMid-vy*opn.height()-vz*dDe;
Point3d ptAuxLeft=ptMid-vy*(opn.height()*0.5)-vx*(opn.width()*0.5)-vz*dDe;
Point3d ptAuxRight=ptMid-vy*(opn.height()*0.5)+vx*(opn.width()*0.5)-vz*dDe;
//ptAuxTop.vis(1);
//ptAuxBottom.vis(1);
//ptAuxLeft.vis(1);
//ptAuxRight.vis(1);

Beam bmToCut[0];

if (_bOnElementConstructed==TRUE || nFlag==TRUE)
{
//Beam bmBuckTop;
//bmBuckTop.dbCreate(ptMid-vz*dDe, vx, vy, vz, opn.width()+(dBW*2), dBW, dBH, 0, 1, -1);
//bmBuckTop.setColor(32);
//_Map.setEntity("bmBuckTop",bmBuckTop);
//bmBuckTop.assignToElementGroup(el,TRUE,0,'Z');

//Beam bmBuckBottom;
//bmBuckBottom.dbCreate(ptMid-vy*opn.height()-vz*dDe, vx, vy, vz, opn.width()+(dBW*2), dBW, dBH, 0, -1, -1);
//bmBuckBottom.setColor(32);
//_Map.setEntity("bmBuckBottom",bmBuckBottom);
//bmBuckBottom.assignToElementGroup(el,TRUE,0,'Z');

Beam bmBuckLeft;
bmBuckLeft.dbCreate(ptMid-vy*(opn.height()*0.5)-vx*(opn.width()*0.5)-vz*dDe, vy, vx, vz, opn.height(), dBW, dBH, 0, -1, -1);
bmBuckLeft.setColor(32);
//_Map.setEntity("bmBuckLeft",bmBuckLeft);
bmBuckLeft.assignToElementGroup(el,TRUE,0,'Z');

Beam bmBuckRight;
bmBuckRight.dbCreate(ptMid-vy*(opn.height()*0.5)+vx*(opn.width()*0.5)-vz*dDe, vy, vx, vz, opn.height(), dBW, dBH, 0, 1, -1);
bmBuckRight.setColor(32);
//_Map.setEntity("bmBuckRight",bmBuckRight);
bmBuckRight.assignToElementGroup(el,TRUE,0,'Z');

Beam bmTrimTop;
bmTrimTop.dbCreate(ptMid-vz*dDe, vx, vy, vz, opn.width()+(dWs*2), dWt, dTd, 0, 1, 1);
bmTrimTop.setColor(32);
//_Map.setEntity("bmBuckTop",bmBuckTop);
bmTrimTop.assignToElementGroup(el,TRUE,0,'Z');

Beam bmTrimBottom;
bmTrimBottom.dbCreate(ptMid-vy*opn.height()-vz*dDe, vx, vy, vz, opn.width()+(dWs*2), dWb, dTd, 0, -1, 1);
bmTrimBottom.setColor(32);
//_Map.setEntity("bmBuckBottom",bmBuckBottom);
bmTrimBottom.assignToElementGroup(el,TRUE,0,'Z');

Beam bmTrimLeft;
bmTrimLeft.dbCreate(ptMid-vy*(opn.height()*0.5)-vx*(opn.width()*0.5)-vz*dDe, vy, vx, vz, opn.height(), dWs, dTd, 0, -1, 1);
bmTrimLeft.setColor(32);
//_Map.setEntity("bmBuckLeft",bmBuckLeft);
bmTrimLeft.assignToElementGroup(el,TRUE,0,'Z');

Beam bmTrimRight;
bmTrimRight.dbCreate(ptMid-vy*(opn.height()*0.5)+vx*(opn.width()*0.5)-vz*dDe, vy, vx, vz, opn.height(), dWs, dTd, 0, 1, 1);
bmTrimRight.setColor(32);
//_Map.setEntity("bmBuckRight",bmBuckRight);
bmTrimRight.assignToElementGroup(el,TRUE,0,'Z');

Vector3d vecTopAux ((ptAuxLeft+vy*(opn.height()*0.5) + vy*dWt - vx*dWs) - (ptAuxLeft+vy*(opn.height()*0.5)));
vecTopAux.normalize();
Vector3d vecTopCutXLeft = vz.crossProduct(vecTopAux);
//vecTopCutXLeft.vis(ptAuxLeft, 1); 

Cut ctTopLeft (ptAuxLeft+vy*(opn.height()*0.5), vecTopCutXLeft);
bmTrimTop.addToolStatic(ctTopLeft);

Cut ctTrimLeft (ptAuxLeft+vy*(opn.height()*0.5), -vecTopCutXLeft);
bmTrimLeft.addToolStatic(ctTrimLeft, 1);

Vector3d vecTopAux1 ((ptAuxRight+vy*(opn.height()*0.5) + vy*dWt + vx*dWs) - (ptAuxRight+vy*(opn.height()*0.5)));
vecTopAux1.normalize();

Vector3d vecTopCutXRight = vz.crossProduct(vecTopAux1);
//vecTopCutXRight.vis(ptAuxRight, 1); 

Cut ctTopRight (ptAuxRight+vy*(opn.height()*0.5), -vecTopCutXRight);
bmTrimTop.addToolStatic(ctTopRight);

Cut ctTrimRight (ptAuxRight+vy*(opn.height()*0.5), vecTopCutXRight);
bmTrimRight.addToolStatic(ctTrimRight, 1);
}

}
//display
double dSize = Unit(35, "mm");
Display dspl (-1);
Point3d ptDisp=_Pt0+vyOp*U(25)+vxOp*U(25);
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
