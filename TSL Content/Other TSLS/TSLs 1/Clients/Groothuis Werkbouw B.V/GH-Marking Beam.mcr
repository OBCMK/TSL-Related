#Version 7
#BeginDescription
.

		--------------------------------------------------------------------------------
			Version: 	1.0
			Date: 	24.10.2007
			Author: 	aj@hsb-cad.com
		--------------------------------------------------------------------------------
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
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
* Modified by: Alberto Jena (aj@hsb-cad.com)
* date: 24.10.2007
* version 1.0: First revision
*
*/

Unit(1,"mm");

int arNZone[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nZoneIndex(0,arNZone, T("Sheet Zone"),4);  	
nZoneIndex.setReadOnly(TRUE);

PropDouble dDepth(0,U(3),T("Depth"));	
dDepth.setReadOnly(TRUE);
PropInt nToolingIndex(1,0,T("Tooling index"));  	

String arSSide[]= {T("Left"),T("Right")};  	
int arNSide[]={_kLeft, _kRight};  	
PropString strSide(0,arSSide,T("Side"));  	
int nSide = arNSide[arSSide.find(strSide,0)];  	

String arSTurn[]= {T("Against course"),T("With course")};  	
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};  	
PropString strTurn(1,arSTurn,T("Turning direction"));  	
int nTurn = arNTurn[arSTurn.find(strTurn,0)];  	

String arSOShoot[]= {T("No"),T("Yes")};  	
int arNOShoot[]={_kNo, _kYes};  	
PropString strOShoot(2,arSOShoot,T("Overshoot"));  	
int nOShoot = arNOShoot[arSOShoot.find(strOShoot,0)]; 	



if( _bOnInsert ){
	
	
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	showDialogOnce();
	
	PrEntity ssE(T("Selecteer elementen"), ElementRoof());
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		for( int i=0;i<arEnt.length();i++ ){
			Entity ent = arEnt[i];
			ElementRoof elMW = (ElementRoof)ent;
			
			if( elMW.bIsValid() ){
				_Element.append(elMW);
			}
		}
	}
	
	String sScriptName = scriptName();
	Vector3d vUcsX = _XU;
	Vector3d vUcsY = _YU;
	
	int nArPropInt[0];
	double dArPropDouble[0];
	String sArPropString[0];
	
	Point3d ptAr[0];
	GenBeam gBmAr[0];
	Element elAr[0];

	for( int e=0;e<_Element.length();e++ ){
		elAr.setLength(0);
		elAr.append(_Element[e]);
		
		TslInst thisTsl;
		thisTsl.dbCreate(sScriptName, vUcsX, vUcsY, gBmAr, elAr, ptAr, nArPropInt, dArPropDouble, sArPropString);
	}

	eraseInstance();
	return;
}

// declare standards
if (_Element.length() < 1)
{
	eraseInstance();
	return;
}

ElementRoof elAr[0];

for (int i=0; i<_Element.length(); i++)
{
	ElementRoof elAux = (ElementRoof) _Element[i];
	if (elAux.bIsValid())
		elAr.append(elAux);
}


String strScriptName = "GH-Mark"; // name of the script  	
Vector3d vecUcsX(1,0,0);  	
Vector3d vecUcsY(0,1,0);  	
Beam lstBeams[0];
Element lstElements[0];  	
Point3d lstPoints[0];  	
	
int lstPropInt[0];  	
double lstPropDouble[0];  	
String lstPropString[0];  

Map mp;

for (int e=0; e<elAr.length(); e++)
{
	ElementRoof el=elAr[e];
	CoordSys cs=el.coordSys();
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = cs.ptOrg();
	_Pt0=ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);
	
	Beam bm[]=el.beam();
	
	Beam bmArJoist[0];
	Beam bmArToMark[0];
	Beam bmArSupport[0];
	
	String sSupportCode[]= {"S"};
	
	for (int i=0; i<bm.length(); i++)
	{
		if (bm[i].beamCode()=="ML")
			bmArToMark.append(bm[i]);
			
		if (bm[i].hsbId()=="4101")
			bmArJoist.append(bm[i]);
		
		if (sSupportCode.find(bm[i].beamCode(),-1)>=0)
			bmArSupport.append(bm[i]);
	}
	
	for (int i=0; i<bmArToMark.length(); i++)
	{
		Beam bmToMark=bmArToMark[i];
		Body bdBmToMark=bmToMark.envelopeBody(FALSE, TRUE);
		Line ln (bmToMark.ptCen(), bmToMark.vecX());
		
		//	ln.vis();
		Vector3d vecNor=bmToMark.vecD(-vz);
		mp.setVector3d("vMark", vecNor);
		
		ln.transformBy(vecNor*(bmToMark.dD(vecNor))*.5);
		
		for (int j=0; j<bmArJoist.length(); j++ )
		{
			Beam bmJoist=bmArJoist[j];
			Body bdBmJoist=bmJoist.envelopeBody(FALSE, TRUE);
			if (bdBmToMark.hasIntersection(bdBmJoist))
			{
				
				bdBmJoist.intersectWith(bdBmToMark);
				//bdBmJoist.vis(i);
				Point3d ptExtreme[]=bdBmJoist.extremeVertices(bmToMark.vecX());
				if (ptExtreme.length()>1)
				{
					ptExtreme=ln.projectPoints(ptExtreme);
					ptExtreme=ln.orderPoints(ptExtreme);
					//ptExtreme[0].vis(1);
					//ptExtreme[ptExtreme.length()-1].vis(2);
					//Mark mrk (ptExtreme[0], ptExtreme[ptExtreme.length()-1], vecNor); 
					//vecNor.vis(ptExtreme[0], 5);
					//bmToMark.addTool(mrk);
					
					lstBeams.setLength(0);
					lstBeams.append(bmToMark);
					lstPoints.setLength(0);
					lstPoints.append(ptExtreme[0]);

					TslInst tsl;
					tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, FALSE, mp ); // create new instance 	

					lstPoints.setLength(0);
					lstPoints.append(ptExtreme[ptExtreme.length()-1]);
					tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, FALSE, mp ); // create new instance 	

				}
			}

		}
	}
	String strScriptName = "GH-ElemSaw"; // name of the script
	lstBeams.setLength(0);
	lstPoints.setLength(0);
	lstElements.setLength(0);
	
	lstPropInt.append(nZoneIndex); 
	lstPropInt.append(nToolingIndex);  	
	lstPropDouble.append(dDepth);  	
	lstPropString.append(strSide); 
	lstPropString.append(strTurn);
	lstPropString.append(strOShoot);
	
	
	for (int i=0; i<bmArSupport.length(); i++)
	{
		Beam bmSupport=bmArSupport[i];
		Vector3d vecNor=bmSupport.vecD(-vz);
		Vector3d vecYBm=bmSupport.vecD(vy);
		
		Line ln (bmSupport.ptCen(), bmSupport.vecX());
		
		ln.transformBy(vecYBm*(bmSupport.dD(vecYBm))*.5);
		
		Body bdBmSupport=bmSupport.envelopeBody(FALSE, TRUE);
		Point3d ptExtreme[]=bdBmSupport.extremeVertices(bmSupport.vecX());

		ptExtreme=ln.projectPoints(ptExtreme);
		ptExtreme=ln.orderPoints(ptExtreme);
		
		lstElements.setLength(0);
		lstElements.append(el);
		lstPoints.setLength(0);
		lstPoints.append(ptExtreme[0]);
		lstPoints.append(ptExtreme[ptExtreme.length()-1]);

		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString); // create new instance 	


		//ElemSaw elSaw(-1, ptExtreme[0], ptExtreme[ptExtreme.length()-1], vecNor, U(3), int nToolingIndex, int nSideRight, int nTurningDirectionWith, int nOverShoot);
		ElemSaw elSaw(-1, ptExtreme[0], ptExtreme[ptExtreme.length()-1], vecNor, U(3), nToolingIndex, nSide, nTurn, nOShoot);
		el.addTool(elSaw);
	}
	//assignToElementGroup(el,TRUE, 0, 'Z');
}

eraseInstance();
return;



#End
#BeginThumbnail

#End
