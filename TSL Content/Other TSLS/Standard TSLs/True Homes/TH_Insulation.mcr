#Version 8
#BeginDescription
Modified by: Alberto Jena (aj@hsb-cad.com)
10.02.2011  -  version 1.0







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
*  Copyright (C) 2011 by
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
* date: 10.02.2011
* version 1.0:	Change of the Standard TSL to Work for Tru Homes Spec
*/

//basics and props
U(1,"mm");

String sArNY[] = {T("No"), T("Yes")};

PropString sElementCode1(0, "A", T("Wall Code 1"));

PropDouble dThick1(0, U(140), T("Insulation Thickness Wall 1"));

PropString sName1 (1, "", T("Insulation Name Wall 1"));

PropString sElementCode2(2, "B", T("Wall Code 2"));

PropDouble dThick2 (1, U(90), T("Insulation Thickness Wall 2"));

PropString sName2 (3, "", T("Insulation Name Wall 2"));

PropString sDisplay(4,sArNY,T("Display Hatch Pattern"), 1);
PropString pHatchPattern(5, _HatchPatterns, T("Hatch Pattern"));
PropDouble dHatchScale(2, U(7.5), T("Hatch Scale"));
PropDouble dAngle(3, 0, T("Hatch Angle"));
PropInt nColor(0, 51, T("Hatch Color"));

PropString sDimStyle(6,_DimStyles,T("|Dimstyle|"));

//Entity ent = _ThisInst;
//ent.dispRepNames();
PropString pDispRep(7,"",T("|Show Only In Disp Rep Name|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

int bDisplay = sArNY.find(sDisplay,0);

double dMinWidth=U(10);

//on insert
if(_bOnInsert){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();

	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	
	// declare tsl props
	TslInst tsl;
	String strScriptName=scriptName();
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Element lstElements[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPropDouble.append(dThick1);
	lstPropDouble.append(dThick2);
	lstPropDouble.append(dHatchScale);
	lstPropDouble.append(dAngle);
	
	lstPropInt.append(nColor);
	lstPropString.append(sElementCode1);
	lstPropString.append(sName1);
	lstPropString.append(sElementCode2);
	lstPropString.append(sName2 );
	lstPropString.append(sDisplay);
	lstPropString.append(pHatchPattern);	
	lstPropString.append(sDimStyle);
	lstPropString.append(pDispRep);
	
	Map mpToClone;
	mpToClone.setInt("nExecutionMode", 1);
	
	for( int e=0; e<_Element.length(); e++ )
	{
		Element el = _Element[e];
	
		lstElements.setLength(0);
		lstElements.append(el);
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModel, mpToClone);
	}
	
	eraseInstance();
	return;
}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


if (_bOnElementConstructed)
{
	_Map.setInt("nExecutionMode", 1);
}

String strChangeEntity = T("Reapply Insulation Sheets");
addRecalcTrigger(_kContext, strChangeEntity );
if (_bOnRecalc && _kExecuteKey==strChangeEntity)
{
	_Map.setInt("nExecutionMode", 1);
}

// declare standards
	if (_Entity.length() < 1)
	{
		eraseInstance();
		return;	
	}
	
	Element el = (Element) _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	_Pt0 = ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	setMarbleDiameter(U(0.1));
	//Plane pn(ptOrg-vz*U(1), vz);
	Plane pn(ptOrg, vz);

	Beam bm[]=el.beam();
	
	if (bm.length()<1)
		return;
	
	double dElHeight=abs(el.dPosZOutlineBack());
	
	String sElCode=el.code();
	double dShThickness=0;
	String sShName="";
	if (sElCode==sElementCode1)
	{
		sShName=sName1;
		dShThickness=dThick1;
	}
	else if (sElCode==sElementCode2)
	{
		sShName=sName2;
		dShThickness=dThick2;
	}
	
	if (dShThickness==0)
	{
		eraseInstance();
		return;
	}
	
//Execution Mode
	int nExecutionMode=0;
	if (_Map.hasInt("nExecutionMode"))
	{
		nExecutionMode=_Map.getInt("nExecutionMode");
	}

//Find Another TSLs that could have areas that doesnt need to have Insulation and erase if exist anothet insulation TSL and it's not this instance
	PLine plToAvoid[0];
	
	TslInst tlsAll[]=el.tslInstAttached();
	for (int i=0; i<tlsAll.length(); i++)
	{
		String sName = tlsAll[i].scriptName();
		if (sName == scriptName() && tlsAll[i].handle()!= _ThisInst.handle())
		{
			tlsAll[i].dbErase();
		}
		if (sName=="hsb_Vent")
		{
			Map mp=tlsAll[i].map();
			if (mp.hasPLine("noinsulation"))
				plToAvoid.append(mp.getPLine("noinsulation"));
		}
	}

// collect opening pp's
	PlaneProfile ppOp(cs);
	//PlaneProfile ppTemp(cs);
	Opening op[0];
	op = el.opening();
	for (int i = 0; i < op.length(); i++)
	{
		PlaneProfile ppTemp(cs);
		ppTemp.joinRing(op[i].plShape(), FALSE);
		ppTemp.shrink(- U(5));
		ppOp.unionWith(ppTemp);
	}
	for (int i = 0; i < plToAvoid.length(); i++)
	{
		PlaneProfile ppTemp(cs);
		ppTemp.joinRing(plToAvoid[i], FALSE);
		ppTemp.shrink(- U(5));
		ppOp.unionWith(ppTemp);
	}
	//ppOp.vis(1);
	
// get PP of element
	PlaneProfile pp(cs);
	Beam bmRotate[0];
	PlaneProfile ppRotateBeam(cs);
	Vector3d vxRot=vx;
	vxRot=vxRot.rotateBy(30, vz);
	vxRot.vis(_Pt0);
	for (int i = 0 ; i < bm.length(); i++)
	{
		PlaneProfile ppBm(cs);
		//PlaneProfile ppBmContour(cs);
		ppBm = bm[i].realBody().extractContactFaceInPlane(pn, dShThickness);
		
		if (bm[i].dD(vz)<bm[i].dD(vxRot))
		{
			bmRotate.append(bm[i]);
			PlaneProfile ppRot(cs);
			ppRot = bm[i].realBody().extractContactFaceInPlane(pn, dShThickness);
			ppRot.transformBy(U(0.01)*vy.rotateBy(i*123.456,vz));
			ppRot.shrink(-U(2));
			ppRotateBeam.unionWith(ppRot);
			//reportNotice("TRUE");
		}
		
		//PLine pl = plAll[0];
		ppBm.transformBy(U(0.01)*vy.rotateBy(i*123.456,vz));
		//int a=ppOutline.joinRing(pl, FALSE);

		ppBm.shrink(-U(2));
		pp.unionWith(ppBm);
	}
	pp.shrink(U(2));
	ppRotateBeam.shrink(U(2));
	pp.unionWith(ppOp);
	pp.vis();
	ppRotateBeam.vis(1);
		
	int nSpecialSheet[0];
// find outer contour
	//PLine plContour;
	PLine plAllContour[] = pp.allRings();
	int nIsOp[]=pp.ringIsOpening();
	for (int i=0; i<plAllContour.length(); i++)
	{
		nSpecialSheet.append(FALSE);
	}

//PLine of Special Insulation Type
	PLine plContourSheet2[] = ppRotateBeam.allRings();
	int nIsOpSheet2[]=ppRotateBeam.ringIsOpening();
	for (int i=0; i<plContourSheet2.length(); i++)
	{
		plAllContour.append(plContourSheet2[i]);
		nIsOp.append(TRUE);
		nSpecialSheet.append(TRUE);
	}

//Increase or decrease sizes due to properties
	PLine plInsulation[0];
	for(int i=0;i<plAllContour.length();i++)
	{
		if (nIsOp[i]==FALSE)
			continue;
			
		Point3d ptAllExtremeFromEveryRing[0];
		ptAllExtremeFromEveryRing=plAllContour[i].vertexPoints(TRUE);
		Point3d ptCenter;
		ptCenter.setToAverage(ptAllExtremeFromEveryRing);
		
		PLine plNewRing(vz);
		for(int j=0;j<ptAllExtremeFromEveryRing.length();j++)
		{
			plNewRing.addVertex(ptAllExtremeFromEveryRing[j]);
		}
		plNewRing.close();
		
		//plNewRing.transformBy(vx*U(4000));
		plNewRing.vis(3);
		//Replacing older ring
		plInsulation.append(plNewRing);
	}

	if (nExecutionMode)
	{
		// workaround for duplicates
		Sheet sh5[0];
		sh5 = el.sheet(-5);
		for (int i = 0; i < sh5.length(); i++)
			sh5[i].dbErase();
		
		for (int i = 0 ; i < plInsulation.length(); i++)
		{
			PlaneProfile ppSingle (cs);
			ppSingle.joinRing(plInsulation[i], FALSE);
			LineSeg ls = ppSingle.extentInDir(vx);
			if (abs(vx.dotProduct(ls.ptStart() - ls.ptEnd())) > dMinWidth && abs(vy.dotProduct(ls.ptStart() - ls.ptEnd())) > dMinWidth)
			{
				//create sheet
				Sheet sh;
				sh.dbCreate(ppSingle, dShThickness, -1);		
				sh.setColor(nColor);
				sh.setName(sShName);
				sh.setMaterial("Insulation");
				sh.assignToElementGroup(el, TRUE, -5, 'Z');

				_Sheet.append(sh);
			}
		}
	}

// loop each insulation area again to find tooling beams
	Beam bmBc[0];	
	for (int i = 0 ; i < plAllContour.length(); i++)
	{	
		PlaneProfile ppSh(cs);
		ppSh.joinRing(plAllContour[i], FALSE);		
		//ppSh.shrink(U(5));
		for (int b = 0 ; b < bm.length(); b++){	
			PlaneProfile ppBm = bm[b].realBody().extractContactFaceInPlane(pn, el.zone(0).dH());
			ppBm.intersectWith(ppSh);
			if (ppBm.area()/(U(1)*U(1)) > U(10))
				bmBc.append(bm[b]);
		}
	}

// create toolings
	for (int b = 0 ; b < bmBc.length(); b++){
		BeamCut bc(bmBc[b].ptCen(),bmBc[b].vecX(),bmBc[b].vecY(),bmBc[b].vecZ(), bmBc[b].dL(), bmBc[b].dW(), bmBc[b].dH(),0,0,0); 
		bc.addMeToGenBeamsIntersect(_Sheet);
	}
	
//Display of the Hatch pf the Insulation
	Display dpHatch(nColor);
	Hatch hatch(pHatchPattern ,dHatchScale);
	hatch.setAngle(dAngle); 
	dpHatch.addViewDirection(vy);
	
	Display dpTop(nColor);
	dpTop.dimStyle(sDimStyle);
	dpTop.addViewDirection(vy);
	dpTop.showInDispRep(pDispRep);
	Display dpFront(nColor);
	dpFront.dimStyle(sDimStyle);
	dpFront.addHideDirection(vy);
	dpFront.showInDispRep(pDispRep);
	
	Plane pln(ptOrg, vy);
	if (bDisplay)
	{
		for( int i=0; i<_Sheet.length(); i++ ){
			Sheet sh = _Sheet[i];
			Body bdSh=sh.realBody();
			//bdBm.vis();
			PlaneProfile ppBm=bdSh.shadowProfile(pln);
			PlaneProfile ppInsu=bdSh.shadowProfile(pn);
			ppBm.shrink(U(1));
			
			LineSeg ls=ppInsu.extentInDir(vx);
			
			dpHatch.draw(ppBm, hatch);
			
			dpFront.draw("Insulation", ls.ptMid(), vx, vy, 0, 0);
			dpTop.draw("Insulation", ls.ptMid()-vz*dShThickness*.5, vx, -vz, 0, 0);
		}
	}

// assigning
assignToElementGroup(el,TRUE, -5, 'I');

_Map.setInt("nExecutionMode", 0);

#End
#BeginThumbnail

#End
