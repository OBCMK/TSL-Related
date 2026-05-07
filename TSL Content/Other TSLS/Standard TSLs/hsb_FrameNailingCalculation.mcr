#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
26.03.2010  -  version 1.0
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
*
* date: 26.03.2010
* version 1.19:	Release Version for UK Content
*				Export the follow information to the database:
* 				element number, name of nail, number of nails used of that type, the material it is used on ie OSB etc.
*
*/

//Units
	Unit(1,"mm");

//Props and basics
	String sArNY[] = {T("No"), T("Yes")};
	int arNNY[]={FALSE, TRUE};

	PropString strNailType (0,"","   "+T("Nail Model for Frame"));
	strNailType.setDescription(T("This is the Nail Model that will be export to the Data Base for the frame"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert )
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialog();
	
	PrEntity ssE(T("Select one or More Elements"), ElementWallSF());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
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
	
	lstPropString.append(strNailType);

	Map mpToClone;
	mpToClone.setInt("ExecutionMode",0);

	for (int i=0; i<_Element.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Element[i]);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpToClone);
	}

	//_Element.append(getElement(T("Select an element")));
	_Map.setInt("ExecutionMode",0);
	eraseInstance();
	return;
}

int nBmType[0];
nBmType.append(_kSFAngledTPLeft);
nBmType.append(_kSFAngledTPRight);
nBmType.append(_kSFStudLeft);
nBmType.append(_kSFStudRight);
nBmType.append(_kSFTopPlate);	
nBmType.append(_kSFBottomPlate);

if( _Element.length() == 0 ){eraseInstance(); return;}

_Pt0=_Element[0].ptOrg();

String strChangeEntity = T("Recalculate FrameNails");
addRecalcTrigger(_kContext, strChangeEntity );
if (_bOnRecalc && _kExecuteKey==strChangeEntity) {
	_Map.setInt("ExecutionMode",0);
}

if (_bOnElementConstructed)
{
	_Map.setInt("ExecutionMode",0);
}

int nExecutionMode = 1;
if (_Map.hasInt("ExecutionMode"))
{
	nExecutionMode = _Map.getInt("ExecutionMode");
}

int nBmTypeToAvoid[0];
nBmTypeToAvoid.append(_kSFAngledTPLeft);
nBmTypeToAvoid.append(_kSFAngledTPRight);
nBmTypeToAvoid.append(_kSFTopPlate);	
nBmTypeToAvoid.append(_kSFBottomPlate);

//nBmTypeToAvoid.append(_kTypeNotSet);
ElementWallSF el = (ElementWallSF) _Element[0];
if (!el.bIsValid())
{
	eraseInstance();
	return;
}

CoordSys cs =el.coordSys();
Vector3d vx = cs.vecX();
Vector3d vy = cs.vecY();
Vector3d vz = cs.vecZ();
_Pt0 = cs.ptOrg();

String sElNumber=el.number();

double dQty=0;

if (nExecutionMode==0)
{	
	Beam arBm[] = el.beam();
	Beam bmValid[0];
	
	//Remove the Beams that are not needed	
	for (int i=0; i<arBm.length(); i++)
	{
		int nBeamType=arBm[i].type();
		if (nBmTypeToAvoid.find(nBeamType, -1) == -1)
		{
			bmValid.append(arBm[i]);
		}
	}
	
	for (int i=0; i<bmValid.length(); i++)
	{
		Beam bm=bmValid[0];
		double dHeight=0;
		double dBmHeight=bm.dH();
		double dBmWidth=bm.dW();
		if (dBmHeight>dBmWidth)
			dHeight=dBmHeight;
		else
			dHeight=dBmWidth;
		
		if (dHeight<U(100))		
			dQty+=4;
		else if (dHeight<U(200))
			dQty+=6;
		else if (dHeight>U(200))
			dQty+=8;
	}

	TslInst tslAll[]=el.tslInstAttached();
	for (int i=0; i<tslAll.length(); i++)
	{
		if ( tslAll[i].scriptName() == scriptName() && tslAll[i].handle() != _ThisInst.handle() )
		{
			tslAll[i].dbErase();
		}
	}
}

Map itemMap1= Map();
itemMap1.setString("QUANTITY",dQty);
itemMap1.setString("LABEL",sElNumber);
itemMap1.setString("DESCRIPTION",strNailType);
ElemItem item1(0, T("FRAMENAILING"), el.ptOrg(), el.vecZ(), itemMap1);
item1.setShow(_kNo);
el.addTool(item1);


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

dspl.draw("", ptDraw+vy*U(200), _XW, _YW, 0, 0);

_Map.setInt("ExecutionMode",1);


assignToElementGroup(_Element[0], TRUE, 0, 'E');
//eraseInstance();
//return;






#End
#BeginThumbnail

#End
