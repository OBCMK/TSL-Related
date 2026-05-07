#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
17.11.2010  -  version 1.2



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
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
* date: 27.05.2008
* version 1.0: Release Version
*
* date: 27.10.2010
* version 1.1: Release Version
*
* date: 18.11.2010
* version 1.2: Project all the points to the origin of the viewport or place holder
*/

String arDir[]= {"Horizontal", "Vertical"};
PropString strDir(0, arDir, "Direction");
int nDir = arDir.find(strDir,0);

String sPaperSpace = T("|paper space|");
String sShopdrawSpace = T("|shopdraw multipage|");
String sArSpace[] = { sPaperSpace , sShopdrawSpace };
PropString sSpace(1, sArSpace, T("|Drawing space|"));


int nBmType[0];
char arCrossH[0];
char arCrossV[0];

// symbols :  '/'  
//                   'O'   : letter O (not number zero)
//                   '\\'     need to have a double backslash
//                   'X'
//                   ' '      need blank (not empty otherwise TSL doesn't work)
//			   'S' 	Show only the Shadow on that with

//BEAM TYPES										//HORIZONTAL SECTION				//VERTICAL SECTION
nBmType.append(_kSFJackOverOpening);			arCrossH.append(' ');					arCrossV.append(' ');
nBmType.append(_kSFJackUnderOpening);			arCrossH.append(' ');					arCrossV.append(' ');
nBmType.append(_kCrippleStud);					arCrossH.append('/');					arCrossV.append(' ');
nBmType.append(_kSFTransom);						arCrossH.append(' ');					arCrossV.append('X');
nBmType.append(_kKingStud);						arCrossH.append('X');					arCrossV.append(' ');
nBmType.append(_kSill);								arCrossH.append(' ');					arCrossV.append('X');
nBmType.append(_kSFAngledTPLeft);				arCrossH.append(' ');					arCrossV.append(' ');
nBmType.append(_kSFAngledTPRight);				arCrossH.append(' ');					arCrossV.append(' ');
nBmType.append(_kSFTopPlate);						arCrossH.append('S');					arCrossV.append('X');
nBmType.append(_kSFBottomPlate);					arCrossH.append('S');					arCrossV.append('X');
nBmType.append(_kSFBlocking);						arCrossH.append('/');					arCrossV.append('X');
nBmType.append(_kSFSupportingBeam);			arCrossH.append('/');					arCrossV.append(' ');
nBmType.append(_kStud);							arCrossH.append('X');					arCrossV.append(' ');
nBmType.append(_kSFStudLeft);						arCrossH.append('X');					arCrossV.append('S');
nBmType.append(_kSFStudRight);					arCrossH.append('X');					arCrossV.append('S');
nBmType.append(_kHeader);							arCrossH.append('-');					arCrossV.append('X');
nBmType.append(_kBrace);							arCrossH.append(' ');					arCrossV.append('X');
nBmType.append(_kLocatingPlate);					arCrossH.append(' ');					arCrossV.append('X');
nBmType.append(_kSFPacker);						arCrossH.append(' ');					arCrossV.append('X');
nBmType.append(_kSFSolePlate);					arCrossH.append(' ');					arCrossV.append('X');
nBmType.append(_kBlocking);						arCrossH.append(' ');					arCrossV.append('X');
nBmType.append(_kTopPlate);						arCrossH.append(' ');					arCrossV.append('X');
//nBmType.append(_kLog);							arCrossH.append('');					arCrossV.append('');

if (_bOnInsert)
{
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	
	showDialog();
	
	if (sSpace == sPaperSpace)
	{	//Paper Space
  		Viewport vp = getViewport(T("Select the viewport from which the element is taken")); // select viewport
		_Viewport.append(vp);
	}
	else if (sSpace == sShopdrawSpace)
	{	//Shopdraw Space
		Entity ent = getShopDrawView(T("|Select the view entity from which the module is taken|")); // select ShopDrawView
		_Entity.append(ent);
	}

	//Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
	//_Viewport.append(vp);
	
	return;
}

Display dp(-1); // use color of entity for frame

// determine the space type depending on the contents of _Entity[0] and _Viewport[0]
if (_Viewport.length()>0)
	sSpace.set(sPaperSpace);
else if (_Entity.length()>0 && _Entity[0].bIsKindOf(ShopDrawView()))
	sSpace.set(sShopdrawSpace);

sSpace.setReadOnly(TRUE);
	
/////////////////////////

Element el;
CoordSys csVp;

//paperspace
if ( sSpace == sPaperSpace ){
	Viewport vp;
	if (_Viewport.length()==0) return; // _Viewport array has some elements
	vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost
	
	// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;
	
	csVp = vp.coordSys();
	el = vp.element();
}

//shopdrawspace	
if (sSpace == sShopdrawSpace )
{
	if (_Entity.length()==0) return; // _Entity array has some elements
	ShopDrawView sv = (ShopDrawView)_Entity[0];
	if (!sv.bIsValid()) return;
	
	// interprete the list of ViewData in my _Map
	ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
	int nIndFound = ViewData().findDataForViewport(arViewData, sv);// find the viewData for my view
	if (nIndFound<0) return; // no viewData found
	
	ViewData vwData = arViewData[nIndFound];
	Entity arEnt[] = vwData.showSetEntities();
	
	csVp = vwData.coordSys();
	
	for (int i = 0; i < arEnt.length(); i++)
	{
		Entity ent = arEnt[i];
		if (arEnt[i].bIsKindOf(Element()))
		{
			el=(Element) ent;
		}
	}
}


Beam arBeam[0]; 
arBeam  = el.beam();

Plane pln (csVp.ptOrg(), csVp.vecZ());

for (int i=0; i<arBeam.length(); i++) 
{
	// loop over list items
	int bOK = false;
	Beam bm = arBeam[i];
	
	int nLocation = nBmType.find(bm.type(), -1);	

	char Cross;
	if (nLocation!=-1)
	{
		if (nDir==0)
			Cross=arCrossH[nLocation];
		else
			Cross=arCrossV[nLocation];
	}
	if (nLocation!=-1 && Cross!=' ')
	{
		double dHL = bm.dL()/2;
		double dHH = bm.dH()/2;
		double dHW = bm.dW()/2;

    		Point3d ptM = bm.ptCen();
   		Point3d pta = bm.ptCen()+bm.vecX()*dHL+bm.vecY()*dHW+bm.vecZ()*dHH;
   		Point3d ptb = bm.ptCen()-bm.vecX()*dHL-bm.vecY()*dHW-bm.vecZ()*dHH;

   		Point3d ptc = bm.ptCen()+bm.vecX()*dHL-bm.vecY()*dHW+bm.vecZ()*dHH;
   		Point3d ptd = bm.ptCen()-bm.vecX()*dHL+bm.vecY()*dHW-bm.vecZ()*dHH;

   		Point3d ptm1 = bm.ptCen()+bm.vecX()*dHL;
   		Point3d ptm2 = bm.ptCen()-bm.vecX()*dHL;

		pta.transformBy(csVp);
		ptb.transformBy(csVp);
		PLine L1(pta, ptb);
		L1.projectPointsToPlane(pln, csVp.vecZ());
		
 		ptc.transformBy(csVp);
		ptd.transformBy(csVp);
		PLine L2(ptc, ptd);
		L2.projectPointsToPlane(pln, csVp.vecZ());

 		ptm1.transformBy(csVp);
		ptm2.transformBy(csVp);
		PLine L3(ptm1, ptm2);
		L3.projectPointsToPlane(pln, csVp.vecZ());

		double dStr = dHW*.8;
		if (dHH<dHW){
			dStr = dHH*.8;
		}
		PLine Plcir; Plcir.createCircle(ptM,bm.vecX(),dStr);
		Plcir.projectPointsToPlane(pln, csVp.vecZ());

		Body bdBeam = bm.realBody();
		bdBeam.transformBy(csVp);
		PlaneProfile ppBm=bdBeam.shadowProfile(pln);
		dp.draw(ppBm);

   	
    		if (Cross=='X') {
			dp.draw(L1);
			dp.draw(L2);
    		}	   	

    		if (Cross=='-') {
			dp.draw(L3);
    		}	   	

   	
    		if (Cross=='/') {
			dp.draw(L1);
    		}	   	

   	
    		if (Cross=='\\') {
			dp.draw(L2);
    		}	   	


    		if (Cross=='O') {
			Plcir.transformBy(csVp);
			dp.draw(Plcir);
    		}	   	
	}
}



#End
#BeginThumbnail




#End
