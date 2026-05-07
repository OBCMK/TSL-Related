#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
28.02.2011  -  version 1.2









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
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
* date: 19.12.2010
* version 1.0: Release Version
*
* date: 28.02.2010
* version 1.2: Cut blocking with the angle of the top plates
*/

//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                      Properties

_ThisInst.setSequenceNumber(100);

//String arSCodeExternalWalls[] = { "A", "B", "H", "I"}; //Add more External Walls codes as you request

String sArNY[] = {T("No"), T("Yes")};

PropString psExtType(1, "M;",  T("Code SpaceStud Wall"));

//PropDouble dSizeFloor (1, U(0), T("Offset for Floor"));


//PropDouble dOffsetCenters (2, U(1200), T("Centers Spacing"));

//PropDouble dOSBTh (3, U(12), T("OSB Thickness"));

double dOffsetBottom=U(70);
double dOffsetTop=U(70);
double dOffsetCenters=U(1200);
double dOSBTh=U(15);

double dSizeFloor=U(0);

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
	if (_kExecuteKey=="")
		showDialogOnce();
	PrEntity ssE("\n"+T("Select a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);


if( _Element.length()==0 ){
	eraseInstance();
	return;
}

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

ElementWallSF elWall[0];

for( int e=0; e<_Element.length(); e++ )
{
	ElementWallSF el = (ElementWallSF) _Element[e];
	if (el.bIsValid())
	{
		String sCode = el.code();
		if( sArrExtCode.find(sCode) != -1 )
		{
			elWall.append(el);
		}
	}
}
double dTh=U(1);
double dWi=U(38);
double dLe=U(250);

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


for( int e=0; e<elWall.length(); e++ )
{
	ElementWallSF el=elWall[e];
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

	//Remove old Metal Part TSL
	TslInst tslIns[]=el.tslInstAttached();
	for (int i=0; i<tslIns.length(); i++)
	{
		if (tslIns[i].scriptName()==sScriptName)
			tslIns[i].dbErase();
	}
	
	PLine plEnvEl=el.plEnvelope();
	Point3d ptVertexEl[]=plEnvEl.vertexPoints(FALSE);
	
	//Some values and point needed after
	Point3d ptFront=el.zone(1).coordSys().ptOrg(); ptFront.vis(1);
	Point3d ptBack=el.zone(-1).coordSys().ptOrg(); ptBack.vis(2);
	
	Plane plnFront (ptFront, vz);
	Plane plnBack (ptBack, vz);
	
	double dWallThickness=abs(vz.dotProduct(ptFront-ptBack));
	
	Beam bmAll[]=el.beam();
	Beam bmToSplit[0];
	
	double dValidWidth=U(38);
	double dValidHeight=U(258);
	
	Beam bmAngle[0];
	
	for (int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		if (abs(bm.dW()-dValidWidth)<U(1) && abs(bm.dH()-dValidHeight)<U(1))
		{
			bmToSplit.append(bm);
		}
		int nType=bm.type();
		if (nType==_kSFAngledTPLeft || nType==_kSFAngledTPRight)
			bmAngle.append(bm);
	}
	
	double dNewWidth=U(38);
	double dNewHeight=U(89);
	
	for (int i=0; i<bmToSplit.length(); i++)
	{
		Beam bm=bmToSplit[i];
		
		Beam bmNewFront=bm.dbCopy();
		bmNewFront.setD(vz, dNewHeight);
		bmNewFront.transformBy(-bm.vecZ()*U(84.5));
		
		Beam bmNewBack=bm.dbCopy();
		bmNewBack.setD(vz, dNewHeight);
		bmNewBack.transformBy(bm.vecZ()*U(84.5));

		PlaneProfile ppBm=bm.realBody().shadowProfile(plnFront);
		LineSeg ls=ppBm.extentInDir(vy);
		Line lnBm (bm.ptCen(), vy);
		Point3d ptBaseBm=ls.ptStart();
		Point3d ptStartDist=ls.ptStart();
		Point3d ptEndDist=ls.ptEnd();
		ptStartDist=lnBm.closestPointTo(ptStartDist);
		ptEndDist=lnBm.closestPointTo(ptEndDist);
		ptBaseBm=lnBm.closestPointTo(ptBaseBm);
		LineSeg lsNew(ptStartDist, ptEndDist);
		
		//Create the Metal Plates
		Point3d ptToCreatePlate[0];

		double dBmLength=abs(vy.dotProduct(ptStartDist-ptEndDist));
	
		if (dBmLength>U(100)  && dBmLength<=U(300))
		{
			ptToCreatePlate.append(lsNew.ptMid());
		}
		else if (dBmLength>U(300) && dBmLength<=U(1400))
		{
			ptToCreatePlate.append(lsNew.ptStart()+vy*dOffsetBottom);
			ptToCreatePlate.append(lsNew.ptEnd()-vy*dOffsetTop);
		}
		else if (dBmLength>U(1400))
		{
			dOffsetCenters=(dBmLength/3);
			Point3d ptBottom=lsNew.ptStart()+vy*dOffsetBottom;
			Point3d ptTop=lsNew.ptEnd()-vy*dOffsetTop;
			
			ptToCreatePlate.append(ptBottom);
			ptToCreatePlate.append(ptTop);
			
			//ptBaseBm=ptBaseBm+vy*dOffsetBottom;
			//ptBaseBm=lnBm.closestPointTo(ptBaseBm);
			
			ptBaseBm=ptBaseBm+vy*dOffsetCenters;
			
			while(ppBm.pointInProfile(ptBaseBm)==_kPointInProfile )
			{
				if ((ptBaseBm-ptBottom).length()>U(100) && (ptBaseBm-ptTop).length()>U(100))
					ptToCreatePlate.append(ptBaseBm);
	
				//Move the Point the offset needed
				ptBaseBm=ptBaseBm+vy*dOffsetCenters;
			}
		}
		
		lstBeams.setLength(0);
		lstBeams.append(bmNewFront);
		lstBeams.append(bmNewBack);

		for (int x=0; x<ptToCreatePlate.length(); x++)
		{
			lstPoints.setLength(0);
			ptToCreatePlate[x]=lnBm.closestPointTo(ptToCreatePlate[x]);
			lstPoints.append(ptToCreatePlate[x]);
	
			if (x<2)
			{	lstPropDouble.setLength(0);
				lstPropString.setLength(0);
				lstPropDouble.append(dTh);
				lstPropDouble.append(dWi+U(10));
				lstPropDouble.append(dLe);
				lstPropString.append(sDispRep);
				lstPropString.append("Metal Plate 2");
			}
			else
			{
				lstPropDouble.setLength(0);
				lstPropString.setLength(0);
				lstPropDouble.append(dTh);
				lstPropDouble.append(dWi);
				lstPropDouble.append(dLe);
				lstPropString.append(sDispRep);
				lstPropString.append("Metal Plate");
			}
	
			tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);
			
			if (x<2)
			{
				//Create Beam
				Beam bmBlock;
				bmBlock.dbCreate(ptToCreatePlate[x], bm.vecX(), bm.vecY(), bm.vecZ(), U(140), U(38), U(80));
				bmBlock.setName("PLATEBLOCKING");
				bmBlock.setMaterial(bm.material());
				bmBlock.setGrade(bm.grade());
				bmBlock.setColor(bm.color());
				bmBlock.setType(_kBlocking);
				bmBlock.assignToElementGroup(el, TRUE, 0, 'Z');

				if (bmAngle.length()>0)
				{				
					Beam bmTools[]=bmBlock.filterBeamsCapsuleIntersect(bmAngle);
					if (bmTools.length()>0)
					{
						Vector3d vzBm=bmTools[0].vecD(vy);
						Point3d ptTool=bmTools[0].ptCen();
						ptTool=ptTool-vzBm*bmTools[0].dD(vzBm)*0.5;
						Cut ct (ptTool, vzBm);
						bmBlock.addToolStatic(ct, true);
					}
				}
				
				
			}
		}

		bm.dbErase();
	}


}


//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                 Erase instance

if (_bOnElementConstructed)
{
	eraseInstance();
	return;
}















#End
#BeginThumbnail


#End
