#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
20.10.2010  -  version 1.3



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* date: 31.03.2010
* version 1.0: Release Version
*
* date: 26.04.2010
* version 1.1: Mark stud on front face of beams
*
* date: 29.04.2010
* version 1.2: Mark all the connections on front face of the beams
*
* date: 20.10.2010
* version 1.3: Filter out elements that are not Shaped
*/

_ThisInst.setSequenceNumber(60);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		_Element.append( ssE.elementSet() );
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
	double lstPropDouble[0];	
	String lstPropString[0];
	//Map mpToClone;
	//mpToClone.setInt("ExecutionMode",0);

	for (int i=0; i<_Element.length(); i++)
	{
		String sInfo=_Element[i].information();
		sInfo.makeUpper();
		if (sInfo=="SHAPED")
		{
			lstEnts.setLength(0);
			lstEnts.append(_Element[i]);
			tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
		}
	}
	//_Element.append(getElement(T("Select an element")));
	//_Map.setInt("ExecutionMode",0);
	eraseInstance();
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = (Element) _Element[0];
if (!el.bIsValid())
{
	eraseInstance();
	return;
}

TslInst tslAll[]=el.tslInstAttached();
for (int i=0; i<tslAll.length(); i++)
{
	if ( tslAll[i].scriptName() == scriptName() && tslAll[i].handle() != _ThisInst.handle() )
	{
		tslAll[i].dbErase();
	}
}

String sInfo=el.information();
sInfo.makeUpper();
if (sInfo!="SHAPED")
{
	eraseInstance();
	return;
}

CoordSys cs =el.coordSys();
Vector3d vxEl = cs.vecX();
Vector3d vyEl = cs.vecY();
Vector3d vzEl = cs.vecZ();
_Pt0 = cs.ptOrg();

int nBeamType[0];
nBeamType.append(_kSFBottomPlate);

Beam arBm[] = el.beam();

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];//Male beam
	
	Beam arBmT[] = bm.filterBeamsTConnection(arBm, U(2), TRUE);
	bm.ptCen().vis();
	
	int nModule=FALSE;
	String sModule=bm.module();
	if (sModule!="")
		nModule=TRUE;
	
	Line lnBmX(bm.ptCen(), bm.vecX());
	
	for( int j=0;j<arBmT.length();j++ )
	{
		Beam bmT = arBmT[j];
		

		
		int nBmType=bmT.type();
		int nBP=FALSE;//Bottom Plate
		if (nBeamType.find(nBmType, -1) != -1)
			nBP=TRUE;
		
		int bIsValidMark = TRUE;
		Vector3d v1 = bmT.vecY();v1.vis(bmT.ptCen(),1);
		if( bm.vecX().isPerpendicularTo(bmT.vecX()) ){
			if( !bm.vecD(vzEl).isParallelTo(bmT.vecD(vzEl)) && !bm.vecD(vzEl).isParallelTo(vzEl) ){
				bIsValidMark = FALSE;
			}
		}
		else{//beams NOT perpendicular
			if( !bm.vecD(vzEl).isParallelTo(bmT.vecD(vzEl)) ){
				bIsValidMark = FALSE;
			}
		}

		if( bIsValidMark )
		{
			Point3d ptIntersect = lnBmX.closestPointTo(Line(bmT.ptCen(), bmT.vecX()));
			Vector3d vAux=bm.ptCen() - ptIntersect;
			vAux.normalize();
			
			Vector3d vNormal = bmT.vecD(vAux);
			vNormal.vis(bm.ptCen(), 3);
			
			Vector3d vy = vzEl.crossProduct(vNormal);
			
			Plane pnMark(ptIntersect + vNormal * 0.5 * bmT.dD(vNormal), vNormal);
			
			Point3d ptMark1 = bm.ptCen() - vy * 0.5 * bm.dD(vy);
			Point3d ptMark2 = bm.ptCen() + vy * 0.5 * bm.dD(vy);
			Line lnMark1(ptMark1, bm.vecX());
			Line lnMark2(ptMark2, bm.vecX());

			ptMark1 = lnMark1.intersect(pnMark,0);ptMark1.vis(2);
			ptMark2 = lnMark2.intersect(pnMark,0);ptMark2.vis(2);
			
			ptMark1=ptMark1+vzEl*(0.5 * bm.dD(vzEl));
			ptMark2=ptMark2+vzEl*(0.5 * bm.dD(vzEl));
			
			Mark mrk(ptMark1, ptMark2, vzEl);
			bmT.addTool(mrk);
			if (nBP)
			{
				double dOffset=U(20);
				if (nModule && bm.solidLength()>U(200))
				{
					dOffset=U(200);
				}
					
				Plane pnMarkMale(ptIntersect + vNormal * 0.5 * bmT.dD(vNormal) + dOffset*vNormal, vNormal);
				//+ vz*(bmT.dD(vz)*0.5
				Point3d ptMarkA = lnMark1.intersect(pnMarkMale,0);
				Point3d ptMarkB = lnMark2.intersect(pnMarkMale,0);
			
				Plane plnFront (bm.ptCen()+bm.vecD(vzEl)*bm.dD(vzEl)*0.5, bm.vecD(vzEl));
				ptMarkA=plnFront.closestPointTo(ptMarkA);
				ptMarkB=plnFront.closestPointTo(ptMarkB);
			
				Mark mrkA(ptMarkA, bm.vecD(vzEl));
				bm.addTool(mrkA);
				//Mark mrkB(ptMarkB, bm.vecD(-vzEl));
				//bm.addTool(mrkB);

			}
		}
	}
}

Point3d ptDraw = _Pt0;
Display dspl (-1);

//PLine pl1(_XW);
//PLine pl2(_YW);
//PLine pl3(_ZW);
//pl1.addVertex(ptDraw+_ZW*U(1));
//pl1.addVertex(ptDraw-_ZW*U(1));
//pl2.addVertex(ptDraw-_XW*U(1));
//pl2.addVertex(ptDraw+_XW*U(1));
//pl3.addVertex(ptDraw-_YW*U(1));
//pl3.addVertex(ptDraw+_YW*U(1));

//dspl.draw(pl1);
//dspl.draw(pl2);
//dspl.draw(pl3);

dspl.draw("", ptDraw, _XW, _YW, 0, 0);

assignToElementGroup(el, TRUE, 0, 'E');

//eraseInstance();
//return;


#End
#BeginThumbnail








#End
