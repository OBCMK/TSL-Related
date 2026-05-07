#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
14.04.2008  -  version 1.0 Release

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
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

Unit(1,"mm"); // script uses mm

double dStdLength=U(4800);
double dStdWidth=U(2400);


String strMeshType[]={"A393", "A252", "A193", "A142"};
PropString sMeshType (0, strMeshType, T("|Mesh Type|"));
PropDouble dOffsetOp (0, U(50), T("Offset Opening"));
int nMesh=strMeshType.find(sMeshType, -1);
double dDiamVertical[]={U(10), U(8), U(7), U(6)};
double dDiamHorizontal[]={U(10), U(8), U(7), U(6)};

double dOffVertical[]={U(200), U(200), U(200), U(200)};
double dOffHorizontal[]={U(200), U(200), U(200), U(200)};


//Used to set the distance to the element.
//PropDouble dDimOffVer(0,U(200),T("Vertical Offset "));
//PropDouble dDimOffDig(2,U(1),T("Offset dimension Diagonal"));
//PropString psMaterialVertical(0,"Steel B500A",T("|Vertical Material|"));
//PropString psTypeVertical(1,"T8",T("|Vertical Type|"));
//PropDouble dWVertical(1,0.39,T("|V Weight/m|"));

//PropDouble dDimOffHor(2,U(250),T("Horizontal Offset"));
//PropString psMaterialHorizontal(2,"Steel B500A",T("|Horizontal Material|"));
//PropString psTypeHorizontal(3,"T10",T("|Horizontal Type|"));
//PropDouble dWHorizontal(2, 0.60,T("|H Weight/m|"));

//PropString sDimStyle(4, _DimStyles, T("Dimstyle"));

//PropInt nColorDia(0, 1, T("Diagonal Color"));
//PropInt nColorHat(1, 2, T("Hatch Color"));	
//sr

double dTolerance=100;

if(_bOnInsert)
{
	showDialogOnce();
	//if (insertCycleCount()>1) { eraseInstance(); return; }
	Element elSe=getElement("Select an Element");
	Element el= (Element) elSe;
	if (el.bIsValid())
	{
		_Element.append(el);
	}
	
	_Element.append(getElement("Select an Element"));

	if (_Element.length()== 0)eraseInstance();
	
	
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

	lstPropString.append(sMeshType);
	//lstPropString.append(psTypeVertical);
	//lstPropString.append(psMaterialHorizontal);
	//lstPropString.append(psTypeHorizontal);

	lstPropDouble.append(dOffsetOp);
	//lstPropDouble.append(dWVertical);
	//lstPropDouble.append(dWHorizontal);

	for (int i=0; i<_Element.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Element[i]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints,	lstPropInt, lstPropDouble,lstPropString);
	}

	eraseInstance();
	return;
}//End On Insert

if (nMesh==-1)
{
	eraseInstance();
	return;
}
if (_Element.length()<1)
{
	eraseInstance();
	return;
}

Element el= (Element) _Element[0];

if (!el.bIsValid())
{
	eraseInstance();
	return;
}

CoordSys cs=el.coordSys();
Vector3d vX=cs.vecX();
Vector3d vY=cs.vecY();
Vector3d vZ=cs.vecZ();
Point3d ptElOrg=cs.ptOrg();

Beam bmAll[]=el.beam();
if (bmAll.length()<1)
	return;

Beam bmVer[]=vX.filterBeamsPerpendicularSort(bmAll);
if (bmVer.length()<1)
	return;

double dBmHeight=bmVer[0].dD(vZ);

Plane plnFront(ptElOrg, vZ);
Plane plnBack(ptElOrg-vZ*(dBmHeight), vZ);

Point3d ptBL;
Point3d ptTR;

if (_Map.hasPoint3d("ptStart"))
	ptBL=_Map.getPoint3d("ptStart");
else
	ptBL= _Pt0;

if (_Map.hasPoint3d("ptEnd"))
	ptTR=_Map.getPoint3d("ptEnd");
else
{
	ptTR=_PtG[0];
}
ptBL=plnFront.closestPointTo(ptBL);
ptTR=plnFront.closestPointTo(ptTR);

Point3d ptBL2=plnBack.closestPointTo(ptBL);
Point3d ptTR2=plnBack.closestPointTo(ptBL);

_Map.setPoint3d("ptStart", ptBL);
_Map.setPoint3d("ptEnd", ptTR);
_PtG.setLength(0);
_Pt0=ptBL;

Body bdAll[0];

double dDistVer=abs(vY.dotProduct(ptBL-ptTR));
double dDistHor=abs(vX.dotProduct(ptBL-ptTR));
//double dDistHor=dStdLength;
//double dDistVer=dStdWidth;
double d1=(dDistVer-dOffVertical[nMesh])/dOffVertical[nMesh];
int nNumberHor=(dDistVer-dOffVertical[nMesh])/dOffVertical[nMesh];
Point3d pt4Hor[0];
Point3d pt4Hor2[0];
pt4Hor.append(ptBL+vY*(dOffVertical[nMesh]*0.5));
pt4Hor2.append(ptBL2+vY*(dOffVertical[nMesh]*0.5));

for (int i=0; i<nNumberHor; i++)
{
	pt4Hor.append(pt4Hor[i]+vY*dOffVertical[nMesh]);
	pt4Hor2.append(pt4Hor2[i]+vY*dOffVertical[nMesh]);
}

Display dp(-1);
for (int i=0; i<pt4Hor.length(); i++)
{
	Body bd(pt4Hor[i]-vZ*(U(25))-vY*U(0), pt4Hor[i]+vX*(dDistHor)-vZ*(U(25))-vY*U(0), dDiamHorizontal[nMesh]*0.5);
	Body bd2(pt4Hor2[i]+vZ*(U(25))-vY*U(0), pt4Hor2[i]+vX*(dDistHor)+vZ*(U(25))-vY*U(0), dDiamHorizontal[nMesh]*0.5);

	bdAll.append(bd);
	bdAll.append(bd2);
	//dp.draw(bd);
}

double d2=(dDistHor-dOffHorizontal[nMesh])/dOffHorizontal[nMesh];
int nNumberVer=(dDistHor-dOffHorizontal[nMesh])/dOffHorizontal[nMesh];
Point3d pt4Ver[0];
Point3d pt4Ver2[0];
pt4Ver.append(ptBL+vX*(dOffHorizontal[nMesh]*0.5)-vZ*(dDiamHorizontal[nMesh]));
pt4Ver2.append(ptBL2+vX*(dOffHorizontal[nMesh]*0.5)+vZ*(dDiamHorizontal[nMesh]));

for (int i=0; i<nNumberVer; i++)
{
	pt4Ver.append(pt4Ver[i]+vX*dOffHorizontal[nMesh]);
	pt4Ver2.append(pt4Ver2[i]+vX*dOffHorizontal[nMesh]);
}

for (int i=0; i<pt4Ver.length(); i++)
{
	Body bd(pt4Ver[i]-vZ*(U(25)), pt4Ver[i]+vY*(dDistVer)-vZ*(U(25)), dDiamVertical[nMesh]*0.5);
	Body bd2(pt4Ver2[i]+vZ*(U(25)), pt4Ver2[i]+vY*(dDistVer)+vZ*(U(25)), dDiamVertical[nMesh]*0.5);
	bdAll.append(bd);
	bdAll.append(bd2);
	//dp.draw(bd);
}

Opening opAll[]=el.opening();
for (int i=0; i<opAll.length(); i++)
{
	Opening op=opAll[i];
	PLine plOutOp=op.plShape();
	PlaneProfile pp (plOutOp);
	pp.shrink(-dOffsetOp);
	PLine plOp[]=pp.allRings();
	Body bd(plOp[0], vZ*U(800), 0);
	bd.vis();
	for (int j=0; j<bdAll.length(); j++)
	{
		if (bdAll[j].hasIntersection(bd))
		{
			bdAll[j].subPart(bd);
		}
	}
}

for (int j=0; j<bdAll.length(); j++)
{
	dp.draw(bdAll[j]);
}

assignToElementGroup(el, TRUE, 0, 'I');

/*
Map mp=bmVer[0].subMap("mpPoints");
Point3d ptValidFront[]=mp.getPoint3dArray("ptValidFront");
Point3d ptValidBack[]=mp.getPoint3dArray("ptValidBack");

//Find the height of the element
Line lnX (_Pt0, vX);
PLine plOutlineWall=el.plOutlineWall();
Point3d ptAllVertex[]=plOutlineWall.vertexPoints(TRUE);
ptAllVertex=lnX.projectPoints(ptAllVertex);
ptAllVertex=lnX.orderPoints(ptAllVertex);
double dElLength=abs(vX.dotProduct(ptAllVertex[0]-ptAllVertex[ptAllVertex.length()-1]));






//dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

//Display dpBeam(-1);
//dpBeam.dimStyle(sDimLayoutBeam);

//Horizontal

for (int i=0; i<ptValidFront.length(); i++)
{
	Body bd(ptValidFront[i]-vZ*(U(25))-vY*U(5), ptValidFront[i]+vX*dElLength-vZ*(U(25))-vY*U(5), U(5));
	dp.draw(bd);
}
*/
//Hatch hatchSolid("NET",U(70));
/*
Sheet arBm[] = el.sheet(nZone);
if (arBm.length()<=0)
	return;

	Plane pn(el.ptOrg(), vz);

// get PP
	PlaneProfile pp(pn);
	PlaneProfile ppContour(pn);
	PlaneProfile ppAllBm[0];
			
	for (int i = 0 ; i < arBm.length(); i++){
		Body bd=arBm[i].realBody();
		PlaneProfile ppBm(pn);
		PlaneProfile ppBmContour(ppBm);
		ppBm = bd.shadowProfile(pn);
		ppAllBm.append(ppBm);
		ppBmContour= bd.shadowProfile(pn);
		ppBmContour.shrink(-U(5));
		ppContour.unionWith(ppBmContour);
		}
		
		ppContour.shrink(U(5));
		//ppContour.vis(3);
		PlaneProfile ppAJ=ppContour;
// find outer contour
	PLine plContour, plAllContour[0];
	plAllContour = ppContour.allRings();
	
	for (int i = 0 ; i < plAllContour.length(); i++)
		if (plAllContour[i].area() > plContour.area())
			plContour = plAllContour[i];
	
	ppContour = PlaneProfile(plContour);
	//ppContour.vis(3);	
		

ppAJ.transformBy(ms2ps);
PLine plOut[]=ppAJ.allRings();
Display dpAJ (nColorHat);
dpAJ.draw(ppAJ, hatchSolid);

for (int i=0; i<plOut.length(); i++)
{
	dpAJ.draw(plOut[i]);
}


Point3d ptText=el.ptOrg();
ptText.transformBy(ms2ps);
Display dpText(-1);
dpText.dimStyle(sDimStyle);
String sText="Mesh H"+psTypeHorizontal+"@"+dDimOffHor+" V"+psTypeVertical+"@"+dDimOffVer;
dpText.draw(sText,ptText, vxps, vyps, 1, -1.5);



PLine plElement=plContour;

PLine plAux=plElement;
plAux.transformBy (ms2ps);
//plAux.vis(3);

//Calculate top beam

double dBottomPlateW = el.dBeamHeight(); // default value

Point3d ptTop;

int nMinMaxSet = FALSE;
double dMin;
double dMax;
Sheet arBmBottomPlate[0];
Sheet arBmTopPlate[0];
Sheet arBmTopLeft[0];
Sheet arBmTopRight[0];


//Calculate extreme points in vx and vy direction. Only zone 0.
Point3d ptMaxX, ptMinX;
Point3d ptMaxY, ptMinY;
double dMaxX, dMinX;
double dMaxY, dMinY;
int nXSet = FALSE;
int nYSet = FALSE;
for(int i=0; i<arBm.length(); i++){
  Body bd = arBm[i].realBody();
  Point3d arPt[] = bd.allVertices();

  for(int j=0; j<arPt.length(); j++){
    double dDistY = vy.dotProduct(arPt[j] - el.ptOrg());
    if( !nYSet ){
      nYSet = TRUE;
      dMaxY = dDistY;
      dMinY = dDistY;
    }
    else{
      if( (dDistY - dMaxY) > U(0.1) ){
        dMaxY = dDistY;
      }
      else if( (dMinY - dDistY) > U(0.1) ){
        dMinY = dDistY;
      }
    }
    
    //exclude beams with specified beamcode in calculation in el.vecX() direction. (OPM)
    if(arBmTopPlate.find(arBm[i]) != -1 && arBmBottomPlate.find(arBm[i]) == -1) continue;   
    double dDistX = vx.dotProduct(arPt[j] - el.ptOrg());
    if( !nXSet ){
      nXSet = TRUE;
      dMaxX = dDistX;
      dMinX = dDistX;
    }
    else{
      if( (dDistX - dMaxX) > U(0.1) ){
        dMaxX = dDistX;
      }
      else if( (dMinX - dDistX) > U(0.1) ){
        dMinX = dDistX;
      }
    }    
  }
}

ptMaxX = el.ptOrg() + vx * dMaxX + vy * dMinY;
ptMinX = el.ptOrg() + vx * dMinX + vy * dMinY;
ptMaxY = el.ptOrg() + vy * dMaxY + vx * dMinX;
ptMinY = el.ptOrg() + vy * dMinY + vx * dMinX;
//extreme points calculated

Point3d p1 = ptMinX ; p1.transformBy(ms2ps); p1.vis(3);
Point3d p2 = ptMaxX ; p2.transformBy(ms2ps); p2.vis(3);
Point3d p3 = ptMaxY ; p3.transformBy(ms2ps); p3.vis(3);
Point3d p4 = ptMinY ; p4.transformBy(ms2ps); p4.vis(3);

double dLengthHor=abs(vx.dotProduct(ptMinX-ptMaxX));
double dLengthVer=abs(vy.dotProduct(ptMinY-ptMaxY));;


//Draw the diagonal of the sheets
int nZoneIndex = vp.activeZoneIndex();

// collect the items
Sheet arSheet[0];
  arSheet = el.sheet(nZoneIndex);

/*
for (int i=0; i<arSheet.length(); i++) {
  // loop over list items
  	Sheet sh = arSheet[i];

	if (_bOnDebug) {
		Body bd = sh.envelopeBody();
   		bd.transformBy(ms2ps);
		bd.vis();
 	}


    PLine plEnv = sh.plEnvelope();
    Point3d ptEnv[] = plEnv.vertexPoints(1);

if (ptEnv.length()==0) continue; // end this sweep of the for loop, jump to the next i

    for (int j=0;j<ptEnv.length();j++){
    	ptEnv[j].transformBy(ms2ps);
    }

    double XMin = ptEnv[0].X();
    double YMin = ptEnv[0].Y();
    double XMax = ptEnv[0].X();
    double YMax = ptEnv[0].Y();

    Point3d ptMin;
	Point3d ptMax;

    for (int j=0;j<ptEnv.length();j++){
	if(ptEnv[j].X()<XMin){
		XMin = ptEnv[j].X();
	}    	

	if(ptEnv[j].Y()<YMin){
		YMin = ptEnv[j].Y();
	}    	

	if(ptEnv[j].X()>XMax){
		XMax = ptEnv[j].X();
	}    	

	if(ptEnv[j].Y()>YMax){
		YMax = ptEnv[j].Y();
	}    	

    }
	

    ptMin.setX(XMin);
    ptMin.setY(YMin);

    ptMax.setX(XMax);
    ptMax.setY(YMax);
	Display dp(-1);
	dp.color(nColorDia);
	//PLine plDia(ptMin,ptMax);
	//dp.draw(plDia);
}
*/


/*Map mpTitles; // Mapa del Header de la tabla
mpTitles.setString("Material", "Material");
mpTitles.setString("Type", "Type");
mpTitles.setString("Length (m)", "Length (m)");
mpTitles.setString("Mass (kg)", "Mass (kg)");

Map mpCuadro;	// Mapa principal, incluye el header y cada una de las filas
mpCuadro.setMap("header", mpTitles);

//
double dTotalLenHor=((dLengthVer/dDimOffHor)*dLengthHor)/1000;
double dTotalLenVer=((dLengthHor/dDimOffVer)*dLengthVer)/1000;

double dWeHor=dTotalLenHor*dWHorizontal;
double dWeVer=dTotalLenVer*dWVertical;

double dTotal=dWeHor+dWeVer;



Map mp;
mp.setString("Material", psMaterialHorizontal);
mp.setString("Type", psTypeHorizontal);
mp.setDouble("Length", dTotalLenHor);
mp.setDouble("Mass", dWeHor);

Map mp2;
mp2.setString("Material", psMaterialVertical);
mp2.setString("Type", psTypeVertical);
mp2.setDouble("Length", dTotalLenVer);
mp2.setDouble("Mass", dWeVer);


mpCuadro.appendMap("data", mp);
mpCuadro.appendMap("data", mp2);


Map mp1;
mp1.setString("Material", " ");
mp1.setString("Type", " ");
mp1.setString("Length", " ");
mp1.setDouble("Mass", dTotal);
mpCuadro.appendMap("data", mp1);

Map mpGlobal;
mpGlobal.setMap("cuadro",mpCuadro);

//Clone the TSL
TslInst tsl;
String sScriptName;
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
Entity lstEnts[0];
Beam lstBeams[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
	
sScriptName = "DrawTable"; // name of the script
lstPropString.append(sDimStyle);
lstPropString.append(" Rebar mesh - Zone " + nZoneIndex);

lstPropString.append(prStrType);
lstPropString.append(prDbleType);
lstPropString.append(prIntType);
lstPropString.append(prPlineType);

lstPropDouble.append(dScalePl);

lstPoints.append(_Pt0);

tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, FALSE, mpGlobal);

_Map.setString("handle", tsl.handle());






#End
#BeginThumbnail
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
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!--=7%Q'%'
M-<2R)"NV-7<D(/0`]!7I7A?QMX3\&:%"]II+76OM&&>]C^616.04#R!A'@.P
MW(IW8"D?QGR^B@#?\3^,=7\5WCS7\HCB8J?LT+/Y0*[L,0S$LWSORQ)`8@$#
M`'8^'S_QC_XJ&?\`E[7C/_36T]_Z?EW\OKTO0;J!/@/XGMVGC69[M=L9<!F_
M>6IX&>>`>W8]*`/-****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#_
!V:**
`

#End
