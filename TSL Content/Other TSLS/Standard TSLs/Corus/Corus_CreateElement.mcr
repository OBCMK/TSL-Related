#Version 8
#BeginDescription
* Last modified by: Alberto Jena (aj@hsb-cad.com)
* 07.07.2010  -  version 1.0



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*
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
* --------------------------------
* Modified by: Alberto Jena (aj@hsb-cad.com)
* date: 07.07.2010
* version 1.0: First Release
*/


//basics and props
U(1,"mm");

String sElementName="1";	

double dLongSideOffset=U(1.5);
double dShortSideOffset=U(0.5);

//on insert
if (_bOnInsert)
{	
	if (insertCycleCount()>1) { eraseInstance(); return; }
	Group gr = _kCurrentGroup;
	if ( (gr.namePart(0)=="") || (gr.namePart(1)=="") ) {
		reportMessage("\n" + T("Make a floor group current before inserting this TSL."));
		eraseInstance(); return;
	}

	
	if ( sElementName == "" ) {
		reportMessage("\n" + T("You must give a component name"));
		eraseInstance(); return;
	}
				
	
	PrEntity ssE(T("Select 4 walls to define the roof area"), ElementWall());	
  		if (ssE.go()){
    		_Element = ssE.elementSet();
	}
	return;
}
	
if (_Element.length()!=4)
{
	reportMessage("\n" + T("This TSL can only work with 4 elements that create a modular unit"));
	eraseInstance();
	return;
}

Group gr = _kCurrentGroup;
if ( (gr.namePart(0)=="") || (gr.namePart(1)=="") ) {
	reportMessage("\n" + T("Make a floor group current before inserting this TSL."));
	eraseInstance(); return;
}	

double dGroupHeight=gr.dFloorHeight();

Plane pln(_PtW+_ZW*dGroupHeight, _ZW);

PlaneProfile ppOutlineWalls (pln);

Vector3d vxEl;
Vector3d vyEl;
double dLengthBigSide=0;
double dLengthSmallSide=U(10000);


for (int i=0; i<_Element.length(); i++)
{
	Element el=_Element[i];
	Plane plnEl(el.ptOrg(), el.vecY());
	PlaneProfile ppEl(plnEl);
	ppEl.joinRing(el.plOutlineWall(), FALSE);
	ppEl.shrink(U(2));
	ppOutlineWalls.unionWith(ppEl);
	
	LineSeg ls=ppEl.extentInDir(el.vecX());
	if (abs(el.vecX().dotProduct(ls.ptStart()-ls.ptEnd())) > dLengthBigSide)
	{
		dLengthBigSide=abs(el.vecX().dotProduct(ls.ptStart()-ls.ptEnd()));
		vxEl=el.vecX();
	}
	if (abs(el.vecX().dotProduct(ls.ptStart()-ls.ptEnd())) < dLengthSmallSide)
	{
		dLengthSmallSide=abs(el.vecX().dotProduct(ls.ptStart()-ls.ptEnd()));
		vyEl=el.vecX();
	}
}

Vector3d vAux=_XW+_YW;
vAux.normalize();

ppOutlineWalls.shrink(U(-2));

if (vxEl.dotProduct(vAux)<0)
	vxEl=-vxEl;

if (vyEl.dotProduct(vAux)<0)
	vyEl=-vyEl;



PlaneProfile ppValidArea =ppOutlineWalls;
PlaneProfile ppAux1=ppValidArea;
ppAux1.transformBy(vxEl*dShortSideOffset);
ppValidArea.intersectWith(ppAux1);

PlaneProfile ppAux2=ppValidArea;
ppAux2.transformBy(-vxEl*dShortSideOffset);
ppValidArea.intersectWith(ppAux2);

PlaneProfile ppAux3=ppValidArea;
ppAux3.transformBy(vyEl*dLongSideOffset);
ppValidArea.intersectWith(ppAux3);

PlaneProfile ppAux4=ppValidArea;
ppAux4.transformBy(-vyEl*dLongSideOffset);
ppValidArea.intersectWith(ppAux4);

double dMaxArea=U(0);
PLine plAllRings[]=ppValidArea .allRings();
PLine plElement;

for (int i=0; i<plAllRings.length(); i++)
{
	if ((plAllRings[i].area()/U(1)*U(1))>dMaxArea)
	{
		dMaxArea=(plAllRings[i].area()/U(1)*U(1));
		plElement=plAllRings[i];
	}
}

if (dMaxArea<U(10))
{
	reportMessage("\n" + T("The area define by the elements is not valid"));
	eraseInstance();
	return;
}

PLine plOutlineElement(_ZW);

Point3d arPtAll[] = plElement.vertexPoints(FALSE);

if( arPtAll.length() > 2 )
{
	plOutlineElement.addVertex(arPtAll[0]);
	for (int i=1; i<arPtAll.length()-1; i++)
	{
		//Analyze initial point with last point and next point
		Vector3d v1(arPtAll[i-1] - arPtAll[i]);
		v1.normalize();
		Vector3d v2(arPtAll[i] - arPtAll[i+1]);
		v2.normalize();
	
		if( abs(v1.dotProduct(v2)) <0.99 ) 
		{
			plOutlineElement.addVertex(arPtAll[i]);
		}
	}
}

plOutlineElement.close();


//create the element
gr.setNamePart(2,sElementName);
ElementRoof er;
er.dbCreate(gr,plOutlineElement);	
er.setVecY(vyEl);
er.setVecZ(_ZW);

eraseInstance();
return;

#End
#BeginThumbnail

#End
