#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
23.10.2008  -  version 1.1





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
* date: 15.04.2008
* version 1.0: Release Version
*
* date: 23.10.2009
* version 1.1: Fix the text around the element
*/

Unit (1, "mm");

String strTSLName="OSCD_Det-StandardShapes (Slave)";

int nInt=0;
int nDouble=0;
int nString=0;

PropString sDimStyle(nString,_DimStyles,T("Dimstyle"));nString++;
PropInt nColor (nInt,-1,T("Color"));nInt++;
PropInt nTextH (nInt,5,T("Text Height"));nInt++;
PropInt nOffsetText (nInt,U(200),T("Offset Text"));nInt++;
PropInt nOffsetX (nInt,U(0),T("Lateral Offset"));nInt++;

PropDouble dRotation (nDouble,0,T("Set Rotation"));nDouble++;
//PropDouble dOffset (nDouble, U(25), T("Offset with the Sides"));nDouble++;



//Material
String arSMaterial[] = {"Steel B500A"};
PropString sMaterial(nString, arSMaterial, T("Material"));nString++;
int nMaterial = arSMaterial.find(sMaterial,0);

//Bar Diameter     //Corresponding bending radius
double arDBarDiameter[0];  double arDBendingRadius[0];
arDBarDiameter.append(U(6)); arDBendingRadius.append(U(12));
arDBarDiameter.append(U(8)); arDBendingRadius.append(U(16));
arDBarDiameter.append(U(10)); arDBendingRadius.append(U(20));
arDBarDiameter.append(U(12)); arDBendingRadius.append(U(24));
arDBarDiameter.append(U(16)); arDBendingRadius.append(U(32));
arDBarDiameter.append(U(20)); arDBendingRadius.append(U(70));
arDBarDiameter.append(U(25)); arDBendingRadius.append(U(87));
arDBarDiameter.append(U(32)); arDBendingRadius.append(U(112));
arDBarDiameter.append(U(40)); arDBendingRadius.append(U(140));
arDBarDiameter.append(U(50)); arDBendingRadius.append(U(175));
//PropDouble dBarDiameter(1, arDBarDiameter, T("Diameter of bar"));
//Bending radius
//double dBendingRadius = arDBendingRadius[arDBarDiameter.find(dBarDiameter,0)];


String sBarTypes[0];
sBarTypes.append("00");//Straight
sBarTypes.append("12");//L
sBarTypes.append("21");//U
sBarTypes.append("51");//O

String sBarGeometry[0];
sBarGeometry.append("NF");//Near Face
sBarGeometry.append("CC");//Center
sBarGeometry.append("FF");//Far Face
sBarGeometry.append("Both");//Near and Far Face


PropString sTop (nString,"------", T("TOP")); nString++; sTop.setReadOnly(TRUE);
PropString sTopM1Type (nString, sBarTypes, T("Tension/Compression Bar Type Top"), 0);nString++;
PropInt nTopM1Qty (nInt, 2, T("Tension/Compression Top Bar Qty"));nInt++;
PropDouble dTopM1Dia (nDouble, arDBarDiameter, T("Tension/Compression Top Bar Diameter"));nDouble++;
PropString sTopM1Geo (nString, sBarGeometry, T("Geometry Top"));nString++;
PropDouble dTopM1Cover (nDouble, U(75), T("T/C Concrete Cover Top"));nDouble++;
PropDouble dTopM1A (nDouble, U(1500), T("T/C A Top"));nDouble++;
PropDouble dTopM1B (nDouble, U(0), T("T/C B Top"));nDouble++;
PropDouble dTopM1C (nDouble, U(0), T("T/C C Top"));nDouble++;
PropDouble dTopM1D (nDouble, U(0), T("T/C D Top"));nDouble++;

PropString sTopM2Type (nString, sBarTypes, T("Lap Bar Type Top"), 2);nString++;
//PropInt nTopM2Qty (nInt, 2, T("Lap Top Bar Qty"));nInt++;
PropDouble dTopM2Off (nDouble, U(250), T("Lap Center Spacing Top"));nDouble++;
PropDouble dTopM2Dia (nDouble, arDBarDiameter, T("Lap Diameter Top"));nDouble++;
PropDouble dTopM2Cover (nDouble, U(75), T("Lap Concrete Cover Top"));nDouble++;
PropDouble dTopM2A (nDouble, U(400), T("Lap A Top"));nDouble++;
PropDouble dTopM2B (nDouble, U(80), T("Lap B Top"));nDouble++;
PropDouble dTopM2C (nDouble, U(400), T("Lap C Top"));nDouble++;
PropDouble dTopM2D (nDouble, U(0), T("Lap D Top"));nDouble++;


PropString sBottom (nString,"------", T("BOTTOM"));nString++; sBottom.setReadOnly(TRUE);
PropString sBottomM1Type (nString, sBarTypes, T("Tension/Compression Bar Type Bottom"), 0);nString++;
PropInt nBottomM1Qty (nInt, 2, T("Tension/Compression Bottom Bar Qty"));nInt++;
PropDouble dBottomM1Dia (nDouble, arDBarDiameter, T("Tension/Compression Bottom Bar Diameter"));nDouble++;
PropString sBottomM1Geo (nString, sBarGeometry, T("Geometry Bottom"));nString++;
PropDouble dBottomM1Cover (nDouble, U(75), T("T/C Concrete Cover Bottom"));nDouble++;
PropDouble dBottomM1A (nDouble, U(1500), T("T/C A Bottom"));nDouble++;
PropDouble dBottomM1B (nDouble, U(0), T("T/C B Bottom"));nDouble++;
PropDouble dBottomM1C (nDouble, U(0), T("T/C C Bottom"));nDouble++;
PropDouble dBottomM1D (nDouble, U(0), T("T/C D Bottom"));nDouble++;

PropString sBottomM2Type (nString, sBarTypes, T("Lap Bar Type Bottom"), 2);nString++;
//PropInt nBottomM2Qty (nInt, 2, T("Lap Top Bar Qty"));nInt++;
PropDouble dBottomM2Off (nDouble, U(250), T("Lap Center Spacing Bottom"));nDouble++;
PropDouble dBottomM2Dia (nDouble, arDBarDiameter, T("Lap Diameter Bottom"));nDouble++;
PropDouble dBottomM2Cover (nDouble, U(75), T("Lap Concrete Cover Bottom"));nDouble++;
PropDouble dBottomM2A (nDouble, U(400), T("Lap A Bottom"));nDouble++;
PropDouble dBottomM2B (nDouble, U(80), T("Lap B Bottom"));nDouble++;
PropDouble dBottomM2C (nDouble, U(400), T("Lap C Bottom"));nDouble++;
PropDouble dBottomM2D (nDouble, U(0), T("Lap D Bottom"));nDouble++;


PropString sLeft (nString,"------", T("LEFT"));nString++; sLeft.setReadOnly(TRUE);
PropString sLeftM1Type (nString, sBarTypes, T("Tension/Compression Bar Type Left"), 0);nString++;
PropInt nLeftM1Qty (nInt, 2, T("Tension/Compression Left Bar Qty"));nInt++;
PropDouble dLeftM1Dia (nDouble, arDBarDiameter, T("Tension/Compression Left Bar Diameter"));nDouble++;
PropString sLeftM1Geo (nString, sBarGeometry, T("Geometry Left"));nString++;
PropDouble dLeftM1Cover (nDouble, U(75), T("T/C Concrete Cover Left"));nDouble++;
PropDouble dLeftM1A (nDouble, U(2200), T("T/C A Left"));nDouble++;
PropDouble dLeftM1B (nDouble, U(0), T("T/C B Left"));nDouble++;
PropDouble dLeftM1C (nDouble, U(0), T("T/C C Left"));nDouble++;
PropDouble dLeftM1D (nDouble, U(0), T("T/C D Left"));nDouble++;

PropString sLeftM2Type (nString, sBarTypes, T("Lap Bar Type Left"), 2);nString++;
//PropInt nLeftM2Qty (nInt, 2, T("Lap Top Bar Qty"));nInt++;
PropDouble dLeftM2Off (nDouble, U(250), T("Lap Center Spacing Left"));nDouble++;
PropDouble dLeftM2Dia (nDouble, arDBarDiameter, T("Lap Diameter Left"));nDouble++;
PropDouble dLeftM2Cover (nDouble, U(75), T("Lap Concrete Cover Left"));nDouble++;
PropDouble dLeftM2A (nDouble, U(400), T("Lap A Left"));nDouble++;
PropDouble dLeftM2B (nDouble, U(80), T("Lap B Left"));nDouble++;
PropDouble dLeftM2C (nDouble, U(400), T("Lap C Left"));nDouble++;
PropDouble dLeftM2D (nDouble, U(0), T("Lap D Left"));nDouble++;


PropString sRight (nString,"------", T("RIGHT"));nString++; sRight.setReadOnly(TRUE);
PropString sRightM1Type (nString, sBarTypes, T("Tension/Compression Bar Type Right"), 0);nString++;
PropInt nRightM1Qty (nInt, 2, T("Tension/Compression Right Bar Qty"));nInt++;
PropDouble dRightM1Dia (nDouble, arDBarDiameter, T("Tension/Compression Right Bar Diameter"));nDouble++;
PropString sRightM1Geo (nString, sBarGeometry, T("Geometry Right"));nString++;
PropDouble dRightM1Cover (nDouble, U(75), T("T/C Concrete Cover Right"));nDouble++;
PropDouble dRightM1A (nDouble, U(2200), T("T/C A Right"));nDouble++;
PropDouble dRightM1B (nDouble, U(0), T("T/C B Right"));nDouble++;
PropDouble dRightM1C (nDouble, U(0), T("T/C C Right"));nDouble++;
PropDouble dRightM1D (nDouble, U(0), T("T/C D Right"));nDouble++;

PropString sRightM2Type (nString, sBarTypes, T("Lap Bar Type Right"), 2);nString++;
//PropInt nRightM2Qty (nInt, 2, T("Lap Top Bar Qty"));nInt++;
PropDouble dRightM2Off (nDouble, U(250), T("Lap Center Spacing Right"));nDouble++;
PropDouble dRightM2Dia (nDouble, arDBarDiameter, T("Lap Diameter Right"));nDouble++;
PropDouble dRightM2Cover (nDouble, U(75), T("Lap Concrete Cover Right"));nDouble++;
PropDouble dRightM2A (nDouble, U(400), T("Lap A Right"));nDouble++;
PropDouble dRightM2B (nDouble, U(80), T("Lap B Right"));nDouble++;
PropDouble dRightM2C (nDouble, U(400), T("Lap C Right"));nDouble++;
PropDouble dRightM2D (nDouble, U(0), T("Lap D Right"));nDouble++;


if(_bOnInsert)
{
	showDialogOnce();
	//if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Elements"),Element());
	Element elAr[0];
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Element el = (Element) ents[i];
 			elAr.append(el);
 		 }
 	}

 	if (elAr.length() < 1)
	{
		eraseInstance();
	}

	//Clonning TSL 
	TslInst tsl;
	String sScriptName = scriptName(); // name of the script
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[1];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
				
	lstPropString.append(sDimStyle);
	lstPropString.append(sMaterial);
	lstPropString.append(sTop);
	lstPropString.append(sTopM1Type);
	lstPropString.append(sTopM1Geo);
	lstPropString.append(sTopM2Type);
	lstPropString.append(sBottom);
	lstPropString.append(sBottomM1Type);
	lstPropString.append(sBottomM1Geo);
	lstPropString.append(sBottomM2Type);
	lstPropString.append(sLeft);
	lstPropString.append(sLeftM1Type);
	lstPropString.append(sLeftM1Geo);
	lstPropString.append(sLeftM2Type);
	lstPropString.append(sRight);
	lstPropString.append(sRightM1Type);
	lstPropString.append(sRightM1Geo);
	lstPropString.append(sRightM2Type);
	
	lstPropInt.append(nColor);
	lstPropInt.append(nTextH);
	lstPropInt.append(nOffsetText);
	lstPropInt.append(nOffsetX);
	lstPropInt.append(nTopM1Qty);
	//lstPropInt.append(nTopM2Qty);
	lstPropInt.append(nBottomM1Qty);
	//lstPropInt.append(nBottomM2Qty);
	lstPropInt.append(nLeftM1Qty);
	//lstPropInt.append(nLeftM2Qty);
	lstPropInt.append(nRightM1Qty);
	//lstPropInt.append(nRightM2Qty);
	
	lstPropDouble.append(dRotation);
	//lstPropDouble.append(dOffset);
	
	lstPropDouble.append(dTopM1Dia);
	lstPropDouble.append(dTopM1Cover);
	lstPropDouble.append(dTopM1A);
	lstPropDouble.append(dTopM1B);
	lstPropDouble.append(dTopM1C);
	lstPropDouble.append(dTopM1D);
	lstPropDouble.append(dTopM2Off);
	lstPropDouble.append(dTopM2Dia);
	lstPropDouble.append(dTopM2Cover);
	lstPropDouble.append(dTopM2A);
	lstPropDouble.append(dTopM2B);
	lstPropDouble.append(dTopM2C);
	lstPropDouble.append(dTopM2D);
	
	lstPropDouble.append(dBottomM1Dia);
	lstPropDouble.append(dBottomM1Cover);
	lstPropDouble.append(dBottomM1A);
	lstPropDouble.append(dBottomM1B);
	lstPropDouble.append(dBottomM1C);
	lstPropDouble.append(dBottomM1D);
	lstPropDouble.append(dBottomM2Off);
	lstPropDouble.append(dBottomM2Dia);
	lstPropDouble.append(dBottomM2Cover);
	lstPropDouble.append(dBottomM2A);
	lstPropDouble.append(dBottomM2B);
	lstPropDouble.append(dBottomM2C);
	lstPropDouble.append(dBottomM2D);
	
	lstPropDouble.append(dLeftM1Dia);
	lstPropDouble.append(dLeftM1Cover);
	lstPropDouble.append(dLeftM1A);
	lstPropDouble.append(dLeftM1B);
	lstPropDouble.append(dLeftM1C);
	lstPropDouble.append(dLeftM1D);
	lstPropDouble.append(dLeftM2Off);
	lstPropDouble.append(dLeftM2Dia);
	lstPropDouble.append(dLeftM2Cover);
	lstPropDouble.append(dLeftM2A);
	lstPropDouble.append(dLeftM2B);
	lstPropDouble.append(dLeftM2C);
	lstPropDouble.append(dLeftM2D);
	
	lstPropDouble.append(dRightM1Dia);
	lstPropDouble.append(dRightM1Cover);
	lstPropDouble.append(dRightM1A);
	lstPropDouble.append(dRightM1B);
	lstPropDouble.append(dRightM1C);
	lstPropDouble.append(dRightM1D);
	lstPropDouble.append(dRightM2Off);
	lstPropDouble.append(dRightM2Dia);
	lstPropDouble.append(dRightM2Cover);
	lstPropDouble.append(dRightM2A);
	lstPropDouble.append(dRightM2B);
	lstPropDouble.append(dRightM2C);
	lstPropDouble.append(dRightM2D);
	
	Map mpToExport;
		mpToExport.setInt("bOnInsert", TRUE);
	
	for (int k=0; k<elAr.length(); k++)
	{
		lstEnts.setLength(0);
		lstEnts.append(elAr[k]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble,lstPropString, TRUE, mpToExport);
	}
	eraseInstance();
	return;
}




Point3d ptOpTop;
Point3d ptOpBottom;
Point3d ptOpLeft;
Point3d ptOpRight;


if (_Element.length()<1)
{
	eraseInstance();
	return;
}
	
Element el= (Element ) _Element[0];

if (!el.bIsValid()) return;
setDependencyOnEntity(el);

//String strMessage="Metal Description";

	
CoordSys csEl=el.coordSys();
Vector3d vx=csEl.vecX();
Vector3d vy=csEl.vecY();
Vector3d vz=csEl.vecZ();

Vector3d vX=el.vecX();
_Pt0 = csEl.ptOrg();

String strOpDetail=el.code() + el.number() +".0"+ _Map.getString("OpDetail");;

//Force a Recalc of the metal parts
String strChangeEntity = T("Recalc Metal Structure");
addRecalcTrigger(_kContext, strChangeEntity );
if (_bOnRecalc && _kExecuteKey==strChangeEntity)
{
	//Get all tsl's connected to the element
	TslInst arTsl[] = el.tslInst();
	//Filter OSCD_Det-StandardShapes tsl's
	TslInst arTslShapes[0];
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
		if( tsl.scriptName() == strTSLName )
		{
			Map mp=tsl.map();
			if (mp.hasString("sMasterId"))
			{
				String sMasterId=mp.getString("sMasterId");
				if (sMasterId==_ThisInst.handle())
				{
					tsl.dbErase();
				}
			}
		}	
	}
	_Map.setInt("bOnInsert", TRUE);
}
	
int bOnInsert=FALSE;
if (_Map.hasInt("bOnInsert"))
{
	bOnInsert=_Map.getInt("bOnInsert");
	_Map.setInt("bOnInsert", FALSE);
}
else
{
	eraseInstance();
	return;	
}
	
//Centre of opening
PLine plOpShape = el.plEnvelope();
Point3d arPtPl[] = plOpShape.vertexPoints(TRUE);
Point3d ptCenter;
ptCenter.setToAverage(arPtPl);

Line lnX (_Pt0, vx);
Line lnY (_Pt0, vy);

PLine plEnv=el.plEnvelope();
plEnv.vis(2);
Point3d ptAllVertical[]=plEnv.vertexPoints(TRUE);
Point3d ptAllHorizontal[0];
ptAllHorizontal.append(ptAllVertical);
ptAllVertical=lnY.projectPoints(ptAllVertical);
ptAllVertical=lnY.orderPoints(ptAllVertical);
ptAllHorizontal=lnX.projectPoints(ptAllHorizontal);
ptAllHorizontal=lnX.orderPoints(ptAllHorizontal);

double dElLength=abs(vx.dotProduct(ptAllHorizontal[0]-ptAllHorizontal[ptAllHorizontal.length()-1]));
double dElHeight=abs(vy.dotProduct(ptAllVertical[0]-ptAllVertical[ptAllVertical.length()-1]));


double dOpHeight=dElHeight;
double dOpWidth=dElLength;

ptOpTop=ptCenter + vy * dOpHeight * 0.5;ptOpTop.vis();
ptOpBottom=ptCenter - vy * dOpHeight * 0.5;ptOpBottom.vis();
ptOpLeft=ptCenter - vx * dOpWidth * 0.5;ptOpLeft.vis();
ptOpRight=ptCenter + vx * dOpWidth * 0.5;ptOpRight.vis();
	
	
LineSeg ls=el.segmentMinMax();
Point3d ptElBase=ls.ptStart();ptElBase.vis();
Point3d ptElTop=ls.ptEnd();ptElTop.vis();
	
Point3d ptAllOpCen[0];
Point3d ptAllPoints[0];
	
if(_bOnElementConstructed || bOnInsert)
{	
	/*Opening opEl[]=el.opening();
	
	for (int i=0; i<opEl.length(); i++)
	{
		PLine plOpShapeA = opEl[i].plShape();
		Point3d arPtPlA[] = plOpShapeA.vertexPoints(TRUE);
		Point3d ptCenterA;
		ptCenterA.setToAverage(arPtPlA);
		if ((ptCenterA-ptCenter).length()<U(0.5))
		{
			opEl.removeAt(i);
			i--;
		}
		else
		{
			ptAllOpCen.append(ptCenterA);
		}
	}
	
	ptAllOpCen=Line(ptCenter, vx).projectPoints(ptAllOpCen);
	
	for (int i=0; i<ptAllOpCen.length()-1; i++)
	{
		for (int j=i+1; j<ptAllOpCen.length(); j++)
		{
			if (vx.dotProduct(ptAllOpCen[i]-ptAllOpCen[j])>0.1)
			{
				Point3d ptAux=ptAllOpCen[i];
				ptAllOpCen[i]=ptAllOpCen[j];
				ptAllOpCen[j]=ptAux;
				Opening opAux=opEl[i];
				opEl[i]=opEl[j];
				opEl[j]=opAux;
			}
		}
	}
	
	ptAllPoints.append(ptElBase);
	
	for (int i=0; i< opEl.length(); i++)
	{
			double dOpThisWidth=opEl[i].width();
			double dOpThisHeight=opEl[i].height();
			Point3d ptOpCen = Body(opEl[i].plShape(),vz).ptCen();
			ptAllPoints.append(ptOpCen- vx * dOpThisWidth * 0.5);
			ptAllPoints.append(ptOpCen+ vx * dOpThisWidth * 0.5);			

	}
	ptAllPoints.append(ptElTop);
	
	double dDistTop;
	double dDistBottom;
	double dDistLeft;
	double dDistRight;
	
	
	ptAllPoints=Line(ptCenter, vx).projectPoints(ptAllPoints);
	
	for (int i=1; i<ptAllPoints.length(); i++)
	{
		if (vx.dotProduct(ptCenter-ptAllPoints[i])<0.1)
		{
			dDistLeft=abs(vx.dotProduct(ptCenter-ptAllPoints[i-1]));
			dDistRight=abs(vx.dotProduct(ptCenter-ptAllPoints[i]));
			ptAllPoints[i-1].vis(i);
			ptAllPoints[i].vis(i);
			break;
		}
		
	}
	dDistTop=abs(vy.dotProduct(ptElTop-ptOpTop));
	dDistBottom=abs(vy.dotProduct(ptElBase-ptOpBottom));
	
	dDistTop=dDistTop*0.5;
	dDistBottom=dDistBottom*0.5;
	dDistLeft=dDistLeft*0.5;
	dDistRight=dDistRight*0.5;
	

	//ptAllOpCen.append(ptElBase);
	
	
	double dElWidth = el.zone(0).dH();
	
	//Vector3d vZ=-op.coordSys().vecZ();
	//Point3d ptDraw=ptCenter-_ZW*op.height()*0.5+vZ*U(nOffset)+vX*U(nOffsetX);
	
	//CoordSys cs3;
	//cs3.setToRotation(dRotation, _ZW, ptDraw);
	//setToRotation(dRotation, Vector3d vecAxis, Point3d ptCenter);
	*/
	
	TslInst tsl;
	String sScriptName = strTSLName; // name of the script
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[1];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

/*
//Type of shape    
String arSTypeOfShape[0];
arSTypeOfShape.append(T("Straight bar"));
arSTypeOfShape.append(T("Bended bar"));
arSTypeOfShape.append(T("U bar"));
arSTypeOfShape.append(T("O bar"));
PropString sTypeOfShape(0, arSTypeOfShape, T("Type of shape"));
int eTypeOfShape = arSTypeOfShape.find(sTypeOfShape,0);
//Centre Spacing
PropDouble dCentreSpacing(0, U(250), T("Centre Spacing"));
//Bar Diameter     //Corresponding bending radius
double arDBarDiameter[0];  double arDBendingRadius[0];
arDBarDiameter.append(U(6)); arDBendingRadius.append(U(12));
arDBarDiameter.append(U(8)); arDBendingRadius.append(U(16));
arDBarDiameter.append(U(10)); arDBendingRadius.append(U(20));
arDBarDiameter.append(U(12)); arDBendingRadius.append(U(24));
arDBarDiameter.append(U(16)); arDBendingRadius.append(U(32));
arDBarDiameter.append(U(20)); arDBendingRadius.append(U(70));
arDBarDiameter.append(U(25)); arDBendingRadius.append(U(87));
arDBarDiameter.append(U(32)); arDBendingRadius.append(U(112));
arDBarDiameter.append(U(40)); arDBendingRadius.append(U(140));
arDBarDiameter.append(U(50)); arDBendingRadius.append(U(175));
PropDouble dBarDiameter(1, arDBarDiameter, T("Diameter of bar"));
//Bending radius
double dBendingRadius = arDBendingRadius[arDBarDiameter.find(dBarDiameter,0)];
//Length of variable A
PropDouble dVarA(2, U(400), T("Variable A"));
//Length of variable A
PropDouble dVarB(3, U(400), T("Variable B"));
//Length of variable A
PropDouble dVarC(4, U(400), T("Variable C"));
//Length of variable A
PropDouble dVarD(5, U(400), T("Variable D"));
//Offset to wall
PropDouble dOffset(6, U(25), T("Offset"));
//Dimension style
PropString sDimStyle(1, _DimStyles, T("Dimension style"));


	double dDistTop;
	double dDistBottom;
	double dDistLeft;
	double dDistRight;


PropString sTop (nString,"------", T("TOP")); nString++; sTop.setReadOnly(TRUE);
PropString sTopM1Type (nString, sBarTypes, T("Tension/Compression Bar Type Top"), 0);nString++;
PropInt nTopM1Qty (nInt, 2, T("Tension/Compression Top Bar Qty"));nInt++;
PropDouble dTopM1Dia (nDouble, arDBarDiameter, T("Tension/Compression Top Bar Diameter"));nDouble++;
PropString sTopM1Geo (nString, sBarGeometry, T("Geometry Top"));nString++;
PropDouble dTopM1A (nDouble, U(1200), T("T/C A Top"));nDouble++;
PropDouble dTopM1B (nDouble, U(0), T("T/C B Top"));nDouble++;
PropDouble dTopM1C (nDouble, U(0), T("T/C C Top"));nDouble++;
PropDouble dTopM1D (nDouble, U(0), T("T/C D Top"));nDouble++;

PropString sTopM2Type (nString, sBarTypes, T("Lap Bar Type Top"), 2);nString++;
PropInt nTopM2Qty (nInt, 2, T("Lap Top Bar Qty"));nInt++;
PropDouble dTopM2Off (nDouble, U(250), T("Lap Center Spacing Top"));nDouble++;
PropDouble dTopM2Dia (nDouble, arDBarDiameter, T("Lap Diameter Top"));nDouble++;
PropDouble dTopM2A (nDouble, U(400), T("Lap A Top"));nDouble++;
PropDouble dTopM2B (nDouble, U(80), T("Lap B Top"));nDouble++;
PropDouble dTopM2C (nDouble, U(400), T("Lap C Top"));nDouble++;
PropDouble dTopM2D (nDouble, U(0), T("Lap D Top"));nDouble++;




	 
	*/
	
	Map mpToExport;
	mpToExport.setString("sMasterId", _ThisInst.handle());
	mpToExport.setString("OpeningDetail", strOpDetail);
	mpToExport.setInt("WallEdge", TRUE);
	lstEnts.setLength(0);
	lstEnts.append(el);
	
	{	//Top
		// Straight Bar
		if (nTopM1Qty>0)
		{		
			double dA=dTopM1A;
			double dB=dTopM1B;
			double dC=dTopM1C;
			double dD=dTopM1D;
			String sBarType=sTopM1Type;
	
			lstPropString.setLength(0);
			lstPropInt.setLength(0);
			lstPropDouble.setLength(0);
			lstPoints.setLength(0);
			
			lstPropString.append(sBarType);
			lstPropString.append(sMaterial);
			lstPropString.append(sDimStyle);
			
			lstPropInt.append(nTopM1Qty);
			
			lstPropDouble.append(0);
			lstPropDouble.append(dTopM1Dia);
			lstPropDouble.append(dA);
			lstPropDouble.append(dB);
			lstPropDouble.append(dC);
			lstPropDouble.append(dD);
			lstPropDouble.append(dTopM1Cover);
	
			lstPoints.append(ptOpTop);
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble, lstPropString, TRUE, mpToExport);
		}
		////// U Bars

		if (dTopM2Off>0)
		{
		
			double dA=dTopM2A;
			double dB=dTopM2B;
			double dC=dTopM2C;
			double dD=dTopM2D;
	
			String sBarType=sTopM2Type;
			
			int nQty=dOpWidth/dTopM2Off;
			//sBarType
			//dOpWidth
			lstPropString.setLength(0);
			lstPropInt.setLength(0);
			lstPropDouble.setLength(0);
			lstPoints.setLength(0);
			
			lstPropString.append(sBarType);
			lstPropString.append(sMaterial);
			lstPropString.append(sDimStyle);
			
			//lstPropInt.append(nTopM2Qty);
			lstPropInt.append(nQty);
	
			lstPropDouble.append(dTopM2Off);
			lstPropDouble.append(dTopM2Dia);
			lstPropDouble.append(dA);
			lstPropDouble.append(dB);
			lstPropDouble.append(dC);
			lstPropDouble.append(dD);
			lstPropDouble.append(dTopM2Cover);
	
			lstPoints.append(ptOpTop+vy*(U(20)));
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble,lstPropString, TRUE, mpToExport);
		}
	}// End Top
	
	{	//Bottom
		// Straight Bar
		if (nBottomM1Qty>0)
		{
			double dA=dBottomM1A;
			double dB=dBottomM1B;
			double dC=dBottomM1C;
			double dD=dBottomM1D;
			String sBarType=sBottomM1Type;
	
			lstPropString.setLength(0);
			lstPropInt.setLength(0);
			lstPropDouble.setLength(0);
			lstPoints.setLength(0);
			
			lstPropString.append(sBarType);
			lstPropString.append(sMaterial);
			lstPropString.append(sDimStyle);
			
			lstPropInt.append(nBottomM1Qty);
			
			lstPropDouble.append(0);
			lstPropDouble.append(dBottomM1Dia);
			lstPropDouble.append(dA);
			lstPropDouble.append(dB);
			lstPropDouble.append(dC);
			lstPropDouble.append(dD);
			lstPropDouble.append(dBottomM1Cover);
	
			lstPoints.append(ptOpBottom);
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble, lstPropString, TRUE, mpToExport);
		}		
		////// U Bars

		if (dBottomM2Off>0)
		{
			double dA=dBottomM2A;
			double dB=dBottomM2B;
			double dC=dBottomM2C;
			double dD=dBottomM2D;
	
			String sBarType=sBottomM2Type;
			int nQty=dOpWidth/dBottomM2Off;
			//sBarType
			//dOpWidth
			lstPropString.setLength(0);
			lstPropInt.setLength(0);
			lstPropDouble.setLength(0);
			lstPoints.setLength(0);
			
			lstPropString.append(sBarType);
			lstPropString.append(sMaterial);
			lstPropString.append(sDimStyle);
			
			//lstPropInt.append(nBottomM2Qty);
			lstPropInt.append(nQty);
			
			lstPropDouble.append(dBottomM2Off);
			lstPropDouble.append(dBottomM2Dia);
			lstPropDouble.append(dA);
			lstPropDouble.append(dB);
			lstPropDouble.append(dC);
			lstPropDouble.append(dD);
			lstPropDouble.append(dBottomM2Cover);
	
			lstPoints.append(ptOpBottom+vy*(U(20)));
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble,lstPropString, TRUE, mpToExport);
		}
	}//End Bottom
	
	{	
		//Left
		// Straight Bar
		if (nLeftM1Qty>0)
		{
			double dA=dLeftM1A;
			double dB=dLeftM1B;
			double dC=dLeftM1C;
			double dD=dLeftM1D;
			String sBarType=sLeftM1Type;
	
			lstPropString.setLength(0);
			lstPropInt.setLength(0);
			lstPropDouble.setLength(0);
			lstPoints.setLength(0);
			
			lstPropString.append(sBarType);
			lstPropString.append(sMaterial);
			lstPropString.append(sDimStyle);
			
			lstPropInt.append(nLeftM1Qty);
			
			lstPropDouble.append(0);
			lstPropDouble.append(dLeftM1Dia);
			lstPropDouble.append(dA);
			lstPropDouble.append(dB);
			lstPropDouble.append(dC);
			lstPropDouble.append(dD);
			lstPropDouble.append(dLeftM1Cover);
	
			lstPoints.append(ptOpLeft);
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble, lstPropString, TRUE, mpToExport);
		}		
		////// U Bars
		if (dLeftM2Off>0)
		{
			double dA=dLeftM2A;
			double dB=dLeftM2B;
			double dC=dLeftM2C;
			double dD=dLeftM2D;
	
			String sBarType=sLeftM2Type;
			int nQty=dOpWidth/dLeftM2Off;
			//sBarType
			//dOpWidth
			lstPropString.setLength(0);
			lstPropInt.setLength(0);
			lstPropDouble.setLength(0);
			lstPoints.setLength(0);
			
			lstPropString.append(sBarType);
			lstPropString.append(sMaterial);
			lstPropString.append(sDimStyle);
			
			//lstPropInt.append(nLeftM2Qty);
			lstPropInt.append(nQty);
	
			lstPropDouble.append(dLeftM2Off);
			lstPropDouble.append(dLeftM2Dia);
			lstPropDouble.append(dA);
			lstPropDouble.append(dB);
			lstPropDouble.append(dC);
			lstPropDouble.append(dD);
			lstPropDouble.append(dLeftM2Cover);
	
			lstPoints.append(ptOpLeft+vy*(U(20)));
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble,lstPropString, TRUE, mpToExport);
		}
	}// End Left
	
	{	//Right
		// Straight Bar
		if (nRightM1Qty>0)
		{
			double dA=dRightM1A;
			double dB=dRightM1B;
			double dC=dRightM1C;
			double dD=dRightM1D;
			String sBarType=sRightM1Type;
	
			lstPropString.setLength(0);
			lstPropInt.setLength(0);
			lstPropDouble.setLength(0);
			lstPoints.setLength(0);
			
			lstPropString.append(sBarType);
			lstPropString.append(sMaterial);
			lstPropString.append(sDimStyle);
			
			lstPropInt.append(nRightM1Qty);
			
			lstPropDouble.append(0);
			lstPropDouble.append(dRightM1Dia);
			lstPropDouble.append(dA);
			lstPropDouble.append(dB);
			lstPropDouble.append(dC);
			lstPropDouble.append(dD);
			lstPropDouble.append(dRightM1Cover);
	
			lstPoints.append(ptOpRight);
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble, lstPropString, TRUE, mpToExport);
		}			
		////// U Bars
		if (dRightM2Off>0)
		{
			double dA=dRightM2A;
			double dB=dRightM2B;
			double dC=dRightM2C;
			double dD=dRightM2D;

			String sBarType=sRightM2Type;
			int nQty=dOpWidth/dRightM2Off;
			//sBarType
			//dOpWidth
			lstPropString.setLength(0);
			lstPropInt.setLength(0);
			lstPropDouble.setLength(0);
			lstPoints.setLength(0);
			
			lstPropString.append(sBarType);
			lstPropString.append(sMaterial);
			lstPropString.append(sDimStyle);
			
			//lstPropInt.append(nRightM2Qty);
			lstPropInt.append(nQty);
	
			lstPropDouble.append(dRightM2Off);
			lstPropDouble.append(dRightM2Dia);
			lstPropDouble.append(dA);
			lstPropDouble.append(dB);
			lstPropDouble.append(dC);
			lstPropDouble.append(dD);
			lstPropDouble.append(dRightM2Cover);
	
			lstPoints.append(ptOpRight+vy*(U(20)));
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble,lstPropString, TRUE, mpToExport);
		}
	}//End Right
}


Display dp(nColor);
dp.dimStyle(sDimStyle);
dp.draw(strOpDetail, ptOpBottom-vy*(nOffsetText), vx, vy, 0, 0);

Display dp2(6);
dp2.draw(LineSeg(ptOpBottom, ptOpTop));
dp2.draw(LineSeg(ptOpRight, ptOpLeft));
dp2.draw(plOpShape);
PLine plOutlineWall(vz);

assignToElementGroup(el, TRUE, 0, 'T');


#End
#BeginThumbnail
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
M'W_?.D?_`!-'V7Q%_P`__P`/O^^=(_\`B:\VHHY7W_+_`"#VT/\`GVO_`";_
M`#/2?LOB+_G_`/A]_P!\Z1_\31]E\1?\_P#\/O\`OG2/_B:\VHHY7W_+_(/;
M0_Y]K_R;_,]1ETR\U3P]-I.IZKX3@\W4+:X\VPN=.AVQHDROD1LF]OWBE03C
M@\KGF.#P5H>E7$5Q;Z]%?3HX>.2/7K'3F@93D$$/.6.><_)MQWSQYE11ROO^
M7^0>VA_S[7_DW^9[?#JVIQ6]_P#\3;29YOL<EO9-J/BJ*^),I42>>'E6-E";
M]JB,*3LW*Q7=7`:WX/UE]4>2:?0DDDCBD(75[&%2&C4@JGF`!2"",`#!&.,5
MQ]:FOZE#JNHQ7$"R*B65I;D.`#NBMXXF/!/&Y"1[8Z=*2A9WN54Q//35-122
M[7\^[?=F71115G,%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M=!X$_P"2A^&O^PK:_P#HU:Y^KFDZE-HVLV.J6ZQM/97$=Q&L@)4LC!@#@@XR
M/44`2:%IG]M^(=,TGSO)^W7<5MYNW=LWN%W8R,XSG&16?7>>"]=TZ;QUX>B3
MPGHT#OJ=LJRQRWA9"95^8;IR,CKR"/4&L/\`X2'2_P#H3-#_`._U[_\`)%`!
MX[_Y*'XE_P"PK=?^C6KGZN:MJ4VLZS?:I<+&L][<27$BQ@A0SL6(&23C)]35
M.@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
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
MM5U7^U]*1[R0?8IP,)N(YE50%X.W.#GJ,:GP-\<V/A+Q+=V.JRQV]AJB(AN'
M'$4J$[-QSA4(=P3@X.TG`!->5T4`?0>L^)='\+>#KBWMH_",]O%;W%C96-AK
M4]Y(T5QM,L;8"D#>ID,A(X41@`MOKRCPAXFT#P[;WPU3PQ)J]Q=(81+_`&BU
MOY41'S*NQ<@MR&.[E3MP`6W<G10!Z!I?Q,A\.Z8%\.^&X-*U.66)[JYBO[EX
M9DCDWA/)9SC.`I)8_*7`QOXC\:?$2T\3:,VEZ;X=CTF"?4WU6[8W;W#37#*5
M+#(`48)R`,=,8P<\'10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
0%`!1110`4444`%%%%`'_V444
`


#End
