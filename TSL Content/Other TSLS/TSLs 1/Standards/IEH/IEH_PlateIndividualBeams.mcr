#Version 8
#BeginDescription
Last modified by: 
Alberto Jena (aj@hsb-cad.com)
04.11.2009  -  version 1.0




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
* date: 04.11.2009
* version 1.0: Release Version
*
*/

//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                      Properties


//String arSCodeExternalWalls[] = { "A", "B", "H", "I"}; //Add more External Walls codes as you request

String sArNY[] = {T("No"), T("Yes")};

//PropString psExtType(1, "K;X;",  T("Code FireWall"));

//PropDouble dOffsetBottom (1, U(100), T("Offset From Bottom"));


//PropDouble dOffsetCenters (2, U(1200), T("Centers Spacing"));

//PropDouble dOSBTh (3, U(12), T("OSB Thickness"));

double dOffsetBottom=U(100);
double dOffsetCenters=U(1200);
double dOSBTh=U(15);

//PropString sShowNailPlate(12, sArNY, T("Insert Nail Plates"));
//sShowNailPlate.setDescription("");
//int bShowNailPlate = sArNY.find(sShowNailPlate,0);


//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                           Insert

if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}

	PrEntity ssE("\n"+T("Select the Profile Beams to Plate"),Beam());
	
	if( ssE.go() ){
		_Beam.append(ssE.beamSet());
	}
	
	return;
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);


if( _Beam.length()==0 ){
	eraseInstance();
	return;
}

/*
//Fill and array with the code of the firewalls

String sArrExtCode[0];
String sExtType=psExtType;
sExtType.trimLeft();
sExtType.trimRight();
sExtType=sExtType+";";
for (int i=0; i<sExtType.length(); i++)
{
	String str=sExtType.token(i);
	str.trimLeft();
	str.trimRight();
	if (str.length()>0)
		sArrExtCode.append(str);
}

//-----------------------------------------------------------------------------------------------------------------------------------
//          Loop over all elements.
*/

double dTh=U(1);
double dWi=U(38);
double dLe=U(250);

double dDistanceBtwStuds=U(190); //180

String sDispRep="";

//Clonning TSL 
TslInst tsl;
String sScriptName = "hsb_MetalPlate"; // name of the script of the Metal Part
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
Entity lstEnts[0];
Beam lstBeams[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

lstPropDouble.append(dTh);
lstPropDouble.append(dWi);
lstPropDouble.append(dLe);
lstPropString.append(sDispRep);
lstPropString.append("Metal Plate");



for( int e=0; e<_Beam.length(); e++ )
{
	Beam bm=_Beam[e];
	if (!bm.bIsValid())
		continue;
	
	Element elAux=bm.element();
	
	ElementWallSF el = (ElementWallSF) elAux;
	if (!el.bIsValid()) continue;

	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	Point3d ptOrgEl=cs.ptOrg();
	_Pt0=ptOrgEl;

	//Map to Clone the Metal Part TSL
	Map mp;
	mp.setVector3d("vx", vz);
	mp.setVector3d("vy", vy);
	mp.setVector3d("vz", -vx);

	PLine plEnvEl=el.plEnvelope();
	Point3d ptVertexEl[]=plEnvEl.vertexPoints(FALSE);
	
	//Some values and point needed after
	Point3d ptFront=el.zone(1).coordSys().ptOrg(); ptFront.vis(1);
	Point3d ptBack=el.zone(-1).coordSys().ptOrg(); ptBack.vis(2);
	
	Plane plnFront (ptFront, vz);
	Plane plnBack (ptBack, vz);
	
	double dWallThickness=abs(vz.dotProduct(ptFront-ptBack));
	
	double dBmWidth=bm.dD(vx);
	double dBmHeight=bm.dD(vz);
	
	if (bm.dD(vx)>bm.dD(vz))
	{
		continue;
	}
	
	String sName="Blocking";
	String sMaterial=bm.material();
	String sGrade=bm.grade();
	
	
	//Create the Plates
	PlaneProfile ppBm=bm.realBody().shadowProfile(plnFront);
	LineSeg ls=ppBm.extentInDir(vy);
	Line lnBm (bm.ptCen(), vy);
	Point3d ptBaseBm=ls.ptStart();
	
	//Create the Metal Plates
	Point3d ptToCreatePlate[0];

	double dBmLength=bm.solidLength();
	
	if (dBmLength>U(50)  && dBmLength<=U(300))
	{
		ptToCreatePlate.append(ls.ptMid());
	}
	else if (dBmLength>U(300) && dBmLength<=U(1400))
	{
		ptToCreatePlate.append(ls.ptStart()+vy*dOffsetBottom);
		ptToCreatePlate.append(ls.ptEnd()-vy*dOffsetBottom);
	}
	else if (dBmLength>U(1400) && dBmLength<U(2600))
	{
		ptToCreatePlate.append(ls.ptStart()+vy*dOffsetBottom);
		ptToCreatePlate.append(ls.ptMid());
		ptToCreatePlate.append(ls.ptEnd()-vy*dOffsetBottom);
		
	}
	else if (dBmLength>U(2600))
	{
		ptToCreatePlate.append(ls.ptStart()+vy*dOffsetBottom);
		ptToCreatePlate.append(ls.ptEnd()-vy*dOffsetBottom);
		
		ptBaseBm=ptBaseBm+vy*dOffsetBottom;
		ptBaseBm=Line(bm.ptCen(), vy).closestPointTo(ptBaseBm);
		
		ptBaseBm=ptBaseBm+vy*dOffsetCenters;
		
		while(ppBm.pointInProfile(ptBaseBm)==_kPointInProfile )
		{
			//Move the Point the offset needed
			ptToCreatePlate.append(ptBaseBm);
			ptBaseBm=ptBaseBm+vy*dOffsetCenters;
		}
	}
	
	//Create the Plates on the location of the Points
	
	lstBeams.setLength(0);
	lstBeams.append(bm);
	//lstBeams.append(bmPosibleBack[0]);
	int nColor=32;
	for (int x=0; x<ptToCreatePlate.length(); x++)
	{
		lstPoints.setLength(0);
		ptToCreatePlate[x]=lnBm.closestPointTo(ptToCreatePlate[x]);
		lstPoints.append(ptToCreatePlate[x]);

		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);
		
		//Create Beam
		Beam bmBlock;
		bmBlock.dbCreate(ptToCreatePlate[x], -vz, vy, vx, U(90), U(100), dBmWidth);
		//bmBlock.stretchStaticTo(bm, TRUE);
		//bmBlock.stretchStaticTo(bmPosibleBack[0], TRUE);
		bmBlock.setName(sName);
		bmBlock.setMaterial(sMaterial);
		bmBlock.setGrade(sGrade);
		bmBlock.setColor(nColor);
		bmBlock.setType(_kBlocking);
		bmBlock.assignToElementGroup(el, TRUE, 0, 'Z');
	}
	bm.setExtrProfile("39x90-Stud");
	//bm.transformBy(-vz*U(90));
	bm.setColor(nColor);

}


//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                 Erase instance

eraseInstance();






#End
#BeginThumbnail


#End
