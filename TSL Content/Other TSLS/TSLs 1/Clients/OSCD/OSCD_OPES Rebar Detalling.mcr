#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
14.04.2008  -  version 1.0 Release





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
* date: 14.04.2008
* version 1.0: Release Version
*
*/


Unit (1, "mm");

String strTSLName="OSCD_Det-StandardShapes (Slave)";

int nInt=0;
int nDouble=0;
int nString=0;

PropString sDimStyle(nString,_DimStyles,T("Dimstyle"));nString++;
PropInt nColor (nInt,-1,T("Color"));nInt++;
PropInt nTextH (nInt,5,T("Text Height"));nInt++;
PropInt nOffsetText (nInt,U(500),T("Offset Text"));nInt++;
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
PropString sTopM1Geo (nString, sBarGeometry, T("T/C Geometry Top"));nString++;
PropDouble dTopM1Cover (nDouble, U(75), T("T/C Concrete Cover Top"));nDouble++;
PropDouble dTopM1A (nDouble, U(1500), T("T/C A Top"));nDouble++;
PropDouble dTopM1B (nDouble, U(0), T("T/C B Top"));nDouble++;
PropDouble dTopM1C (nDouble, U(0), T("T/C C Top"));nDouble++;
PropDouble dTopM1D (nDouble, U(0), T("T/C D Top"));nDouble++;

PropString sTopM2Type (nString, sBarTypes, T("Lap Bar Type Top"), 2);nString++;
//PropInt nTopM2Qty (nInt, 2, T("Lap Top Bar Qty"));nInt++;
PropDouble dTopM2Off (nDouble, U(250), T("Lap Center Spacing Top"));nDouble++;
PropDouble dTopM2Dia (nDouble, arDBarDiameter, T("Lap Diameter Top"));nDouble++;
PropString sTopM2Geo (nString, sBarGeometry, T("Lap Geometry Top"), 1);nString++;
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
PropString sBottomM2Geo (nString, sBarGeometry, T("Lap Geometry Bottom"), 1);nString++;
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
PropString sLeftM2Geo (nString, sBarGeometry, T("Lap Geometry Left"), 1);nString++;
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
PropString sRightM2Geo (nString, sBarGeometry, T("Lap Geometry Right"), 1);nString++;
PropDouble dRightM2Cover (nDouble, U(75), T("Lap Concrete Cover Right"));nDouble++;
PropDouble dRightM2A (nDouble, U(400), T("Lap A Right"));nDouble++;
PropDouble dRightM2B (nDouble, U(80), T("Lap B Right"));nDouble++;
PropDouble dRightM2C (nDouble, U(400), T("Lap C Right"));nDouble++;
PropDouble dRightM2D (nDouble, U(0), T("Lap D Right"));nDouble++;


if(_bOnInsert)
{
	showDialogOnce();
	//if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Openings"),Opening());
	Opening elOp[0];
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Opening el = (Opening) ents[i];
 			elOp.append(el);
 		 }
 	}

 	if (elOp.length() < 1)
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
	lstPropString.append(sTopM2Geo);
	lstPropString.append(sBottom);
	lstPropString.append(sBottomM1Type);
	lstPropString.append(sBottomM1Geo);
	lstPropString.append(sBottomM2Type);
	lstPropString.append(sBottomM2Geo);
	lstPropString.append(sLeft);
	lstPropString.append(sLeftM1Type);
	lstPropString.append(sLeftM1Geo);
	lstPropString.append(sLeftM2Type);
	lstPropString.append(sLeftM2Geo);
	lstPropString.append(sRight);
	lstPropString.append(sRightM1Type);
	lstPropString.append(sRightM1Geo);
	lstPropString.append(sRightM2Type);
	lstPropString.append(sRightM2Geo);
	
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
	
	for (int k=0; k<elOp.length(); k++)
	{
		mpToExport.setString("OpDetail", k+1);

		lstEnts.setLength(0);
		lstEnts.append(elOp[k]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble,lstPropString, TRUE, mpToExport);
	}
	eraseInstance();
	return;
}




Point3d ptOpTop;
Point3d ptOpBottom;
Point3d ptOpLeft;
Point3d ptOpRight;


if (_Opening.length()<1)
{
	eraseInstance();
	return;
}
	
Opening op= (Opening) _Opening[0];

if (!op.bIsValid()) return;

setDependencyOnEntity(op);

//String strMessage="Metal Description";

Element el = op.element();
if (!el.bIsValid()) return;
	
CoordSys csEl=el.coordSys();
Vector3d vx=csEl.vecX();
Vector3d vy=csEl.vecY();
Vector3d vz=csEl.vecZ();

Vector3d vX=el.vecX();
_Pt0 = op.coordSys().ptOrg();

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
PLine plOpShape = op.plShape();
Point3d arPtPl[] = plOpShape.vertexPoints(TRUE);
Point3d ptCenter;
ptCenter.setToAverage(arPtPl);
	
double dOpHeight=op.height();
double dOpWidth=op.width();

ptOpTop=ptCenter + vy * dOpHeight * 0.5;//ptOpTop.vis();
ptOpBottom=ptCenter - vy * dOpHeight * 0.5;//ptOpBottom.vis();
ptOpLeft=ptCenter - vx * dOpWidth * 0.5;//ptOpLeft.vis();
ptOpRight=ptCenter + vx * dOpWidth * 0.5;//ptOpRight.vis();
	
	
LineSeg ls=el.segmentMinMax();
Point3d ptElBase=ls.ptStart();ptElBase.vis();
Point3d ptElTop=ls.ptEnd();ptElTop.vis();
	
Point3d ptAllOpCen[0];
Point3d ptAllPoints[0];
	
if(_bOnElementConstructed || bOnInsert)
{	
	Opening opEl[]=el.opening();
	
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
	lstEnts.setLength(0);
	lstEnts.append(op);
	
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
F***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`__]FB
`

#End
