#Version 8
#BeginDescription
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 23.02.2009
* version 1.0: Release Version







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
* date: 25.05.2008
* version 1.0: Release Version
*
*/

//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                      Properties

String arSCodeExternalWalls[]={	"A", "B", "H", "I"}; //Add more External Walls codes as you request


String sArNY[] = {T("No"), T("Yes")};


String sArType[] = {T("|L Backer|"), T("|L Backet Reverse|"), T("|U Shape|"), T("Multiple Studs")};
PropString sType (0, sArType, T("|Type|"));
sType.setDescription("");
int nType = sArType.find(sType);

int nQty[]={2, 3, 4, 5};
PropInt nstuds (0, nQty, T("|Studs Qty|"));

PropDouble dBackerBmHeight(0, 89, T("Backer Beam Height"));
PropDouble dBackerBmWidth(1, 38, T("Backer Beam Width"));


PropString sMaterial(1,"","Material");
sMaterial.setDescription("");

PropString sGrade(2,"","Grade");
sGrade.setDescription("");

PropString sInformation(3,"","Information");
sInformation.setDescription("");

//PropString sLabel(4,"","Label");
PropString sSublabel(4,"","Sublabel");
sSublabel.setDescription("");

PropString sSublabel2(5,"","Sublabel 2");
sSublabel2.setDescription("");

/*
//PropDouble dWSolePlate(0, U(140), T("Specify width of soleplates"));
PropDouble dH1SolePlate(1, U(38), T("Height of soleplate 1"));
dH1SolePlate.setDescription("");
PropDouble dH2SolePlate(2, U(38), T("Height of soleplate 2"));
dH2SolePlate.setDescription("");
PropDouble dH3SolePlate(3, U(0), T("Height of soleplate 3"));
dH3SolePlate.setDescription("");
PropDouble dH4SolePlate(4, U(0), T("Height of soleplate 4"));
dH4SolePlate.setDescription("");

PropDouble dMaxLength(5, U(4800), T("Max Length"));
dMaxLength.setDescription("");
PropDouble dMinLength(6, U(600), T("Min Length"));
dMinLength.setDescription("");

PropString sPrecut(8, sArNY, T("Create Precut Group"));
sPrecut.setDescription("");
int bPrecut = sArNY.find(sPrecut,0);

String sArOri[] = {T("Down"), T("Up")};
PropString sOrientation(9, sArOri, T("Orientation"));
sOrientation.setDescription("");
int bOrientation = sArOri.find(sOrientation,0);

PropString sBottomDetail (10, sArNY, T("Overwrite Bottom Detail"));
sBottomDetail .setDescription("");
int bBottomDetail= sArNY.find(sBottomDetail,0);
*/


//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                           Insert

if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialogOnce();
	PrEntity ssE("\n"+T("Select 2 Walls Connected"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	if (_Element.length()!=2)
	{
		eraseInstance();
		return;
	}
	
	//ExecutionMode set to Insert
	_Map.setInt("ExecutionMode",0);
	
	return;
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if (_bOnElementConstructed)
{
	_Map.setInt("ExecutionMode",0);
}

if( _Element.length()!=2 ){
	eraseInstance();
	return;
}

//Execution modes:
	//0 = Insert
	//1 = Recalc (default)
	//2 = Edit
	//3 = Delete
	//4 = ...
int nExecutionMode = 1;
if( _Map.hasInt("ExecutionMode") )
{
	nExecutionMode = _Map.getInt("ExecutionMode");
}

_Map.setInt("ExecutionMode", 1);

//-----------------------------------------------------------------------------------------------------------------------------------
//                                      Loop over all elements.

ElementWall elWall[0];
String strWallNames[0];

for( int e=0; e<_Element.length(); e++ )
{
	ElementWall el = (ElementWall) _Element[e];
	if (el.bIsValid())
	{
		elWall.append(el);
	}
}

ElementWall elM;
ElementWall elF;
for (int j=0; j<elWall.length(); j++)
{
	ElementWall el=elWall[j];
	int nNext=j+1;
	if (elWall.length()==nNext)
	{
		nNext=0;
	}
	ElementWall elNext=elWall[nNext];

	String strName=elNext.code()+elNext.number();
	Element elCon[] = el.getConnectedElements();
	for (int i=0; i<elCon.length(); i++)
	{
		//Element elC=elCon[i];//dPosZOutlineFront
		ElementWall elC = (ElementWall) elCon[i];
		if (elC.bIsValid())
		{
			String strNameCon=elC.code()+elC.number();
			if (strNameCon==strName)
			{
				elM=el;
				elF=elC;
			}
		}
	}
}

// get the polyline of this element
PLine plEl = elF.plOutlineWall();
// visualize something
CoordSys csOther = elM.coordSys();
Line ln(csOther.ptOrg(),csOther.vecX());
ln.vis();
Point3d pnts[] = plEl.intersectPoints(ln);
if (pnts.length()<=0) { // at least one intersection point
	ElementWall elAux=elF;
	elF=elM;
	elM=elAux;
}
if (!elM.bIsValid() || !elF.bIsValid())
{
	eraseInstance();
	return;
}

CoordSys cs=elF.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();


plEl = elF.plOutlineWall();

Point3d ptVertex[]=plEl.vertexPoints(TRUE);
Point3d ptCenFemale;
ptCenFemale.setToAverage(ptVertex);
//ptCenFemale.vis(2);


PLine plElM = elM.plOutlineWall();

Point3d ptVertexM[]=plElM.vertexPoints(TRUE);
Point3d ptCenMale;
ptCenMale.setToAverage(ptVertexM);
//ptCenMale.vis(1);

Vector3d vCon=elM.vecX();
if (vCon.dotProduct(ptCenMale-ptCenFemale)>0)
	vCon=-vCon;
	
vCon.vis(ptCenMale, 3);



// visualize something
CoordSys csM = elM.coordSys();
ln=Line(csM.ptOrg(),vCon);
Line lnBack(csM.ptOrg()-elM.vecZ()*elM.dBeamWidth(),vCon);
//ln.vis();
pnts = plEl.intersectPoints(ln);
Point3d ptBacks[]=plEl.intersectPoints(lnBack);
Point3d ptFront;
if (pnts.length()>0) { // at least one intersection point
	ptFront = pnts[0];
	ptFront.vis();
}

Point3d ptBack;
if (ptBacks.length()>0) { // at least one intersection point
	ptBack = ptBacks[0];
	ptBack.vis();
}

_Pt0=ptFront;

double dWidth=elF.dBeamHeight();
double dHeight=elF.dBeamWidth();

Vector3d vDir=ptBack-ptFront;
vDir.normalize();
vDir.vis(_Pt0, 2);


Body bdBm;

String sConCode=elM.number()+elF.number();
Map mpBm;
mpBm.setInt("bErase", TRUE);

//Custom Menu to Generate the construction
if ( _bOnDebug || nExecutionMode==0)
{
	for (int i=0; i< _Map.length(); i++)
	{
		if (_Map.keyAt(i)=="beam")
		{
			Entity ent=_Map.getEntity(i);
			ent.dbErase();
		}
	}
	
	Beam bmAll[]=elF.beam();
	
	if (bmAll.length()<1)
		return;
		
	Beam bmVer[]=elF.vecX().filterBeamsPerpendicular(bmAll);
	
	Beam bmTop;
	Beam bmBottom;
	for (int i=0; i<bmAll.length(); i++)
	{
		
		Beam bm=bmAll[i];
		if (bm.type()==_kSFTopPlate)
			bmTop=bm;
		if (bm.type()==_kSFBottomPlate)
			bmBottom=bm;
		Map mpNewBm=bm.subMap("mpBm");
		if (mpNewBm.hasInt("bErase"))
			bm.dbErase();
	}
	
	if (nType==0) // L Shape
	{
		Beam bm;//Stud
		bm.dbCreate(ptFront+elF.vecY()*U(200), vy, vDir, vCon,  U(40),  dWidth, dHeight,  0,  -1, 1);//vy.crossProduct(vCon)
		bm.setColor(31);
		bm.setMaterial(sMaterial);
		bm.setGrade(sGrade);
		bm.stretchDynamicTo(bmTop);
		bm.stretchDynamicTo(bmBottom);
		bm.assignToElementGroup(elF, TRUE, 0, 'Z');
		bdBm.addPart(bm.realBody());
		bm.realBody().vis();
	
		
		bm.setSubMap(sConCode, mpBm);
		_Map.appendEntity("beam", bm);
		
		Beam bm2;//Nailing Beam
		bm2.dbCreate(ptFront+elF.vecY()*U(200), vy, vCon, vDir,  U(40), dBackerBmWidth, dBackerBmHeight,  0, 1, 1);//vy.crossProduct(vCon)
		bm2.setColor(32);
		bm2.setMaterial(sMaterial);
		bm2.setGrade(sGrade);
		bm2.stretchDynamicTo(bmTop);
		bm2.stretchDynamicTo(bmBottom);
		bm2.assignToElementGroup(elF, TRUE, 0, 'Z');
		bdBm.addPart(bm2.realBody());
		bm2.realBody().vis();
		_Map.appendEntity("beam", bm2);
	}
	if (nType==1)
	{
		Beam bm;//Stud
		bm.dbCreate(ptBack+elF.vecY()*U(200), vy, vDir, vCon,  U(40),  dWidth,dHeight,  0,  1, 1);//vy.crossProduct(vCon)
		bm.setColor(31);
		bm.setMaterial(sMaterial);
		bm.setGrade(sGrade);
		bm.stretchDynamicTo(bmTop);
		bm.stretchDynamicTo(bmBottom);
		bm.assignToElementGroup(elF, TRUE, 0, 'Z');
		bdBm.addPart(bm.realBody());
		bm.realBody().vis();
		_Map.appendEntity("beam", bm);
		
		Beam bm2;//Nailing Beam
		bm2.dbCreate(ptBack+elF.vecY()*U(200), vy, vCon, vDir,  U(40), dBackerBmWidth, dBackerBmHeight,  0, 1, -1); //vy.crossProduct(vCon)
		bm2.setColor(32);
		bm2.setMaterial(sMaterial);
		bm2.setGrade(sGrade);
		bm2.stretchDynamicTo(bmTop);
		bm2.stretchDynamicTo(bmBottom);
		bm2.assignToElementGroup(elF, TRUE, 0, 'Z');
		bdBm.addPart(bm2.realBody());
		bm2.realBody().vis();
		_Map.appendEntity("beam", bm2);
	}
	if (nType==2)
	{
		Beam bm;//Stud Left
		bm.dbCreate(ptBack+elF.vecY()*U(200), vCon.crossProduct(vDir), vCon, vDir,  U(40), dWidth, dHeight,  0, 1, 1);
		bm.setColor(32);
		bm.setMaterial(sMaterial);
		bm.setGrade(sGrade);
		bm.stretchDynamicTo(bmTop);
		bm.stretchDynamicTo(bmBottom);
		bm.assignToElementGroup(elF, TRUE, 0, 'Z');
		bdBm.addPart(bm.realBody());
		bm.realBody().vis();
		_Map.appendEntity("beam", bm);
		
		Beam bm3;//Stud Right
		bm3.dbCreate(ptFront+elF.vecY()*U(200), vCon.crossProduct(vDir), vCon, vDir,  U(40), dWidth, dHeight,  0, 1, -1);
		bm3.setColor(32);
		bm3.setMaterial(sMaterial);
		bm3.setGrade(sGrade);
		bm3.stretchDynamicTo(bmTop);
		bm3.stretchDynamicTo(bmBottom);
		bm3.assignToElementGroup(elF, TRUE, 0, 'Z');
		bdBm.addPart(bm3.realBody());
		bm3.realBody().vis();
		_Map.appendEntity("beam", bm3);

		
		Beam bm2;//Nailing Beam
		bm2.dbCreate(ptBack+elF.vecY()*U(200), vCon.crossProduct(vDir), vDir, vCon,  U(40), dBackerBmHeight, dBackerBmWidth,  0, -1, 1);
		bm2.setColor(32);
		bm2.setMaterial(sMaterial);
		bm2.setGrade(sGrade);
		bm2.stretchDynamicTo(bmTop);
		bm2.stretchDynamicTo(bmBottom);
		bm2.assignToElementGroup(elF, TRUE, 0, 'Z');
		bdBm.addPart(bm2.realBody());
		bm2.realBody().vis();
		_Map.appendEntity("beam", bm2);
	}
	for (int i=0; i<bmVer.length(); i++)
	{
		if (bmVer[i].envelopeBody(TRUE, TRUE).hasIntersection(bdBm))
		{
			bmVer[i].dbErase();
		}
	}
}

eraseInstance();

assignToElementGroup(elF, TRUE, 0, 'I');
_Map.setInt("nExecutionMode", 1);

Display dp(-1);
//Display something
double dSize = Unit(25, "mm");
//Display dspl (-1);
PLine pl1(_ZW);
PLine pl2(_ZW);
PLine pl3(_ZW);
Point3d ptDraw=_Pt0;
ptDraw=ptDraw-vx*U(5)-vy*U(5)+vz*U(5);
pl1.addVertex(ptDraw+vx*dSize);
pl1.addVertex(ptDraw-vx*dSize);
pl2.addVertex(ptDraw-vy*dSize);
pl2.addVertex(ptDraw+vy*dSize);
pl3.addVertex(ptDraw-vz*dSize);
pl3.addVertex(ptDraw+vz*dSize);

dp.draw(pl1);
dp.draw(pl2);
dp.draw(pl3);









#End
#BeginThumbnail




#End
