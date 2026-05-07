#Version 7
#BeginDescription
Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(29/March/2007) 
version 1.1 


v:1.0: initial version (20/March/2007) 
Author: Santiago Ramírez (sr@hsb-cad.com)
comments :   Dimension using the building lines 

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit (1,"inch");

////total dimension
PropString sDimStyle(0, _DimStyles, T("Dimstyle"));
PropDouble dOffsetWTTop(0,20,T("Offset Dim Line Total dimen Top"));
PropDouble dOffsetWTBottom(1,20,T("Offset Dim Line Total dimen Bottom"));
PropDouble dOffsetWTLeft(2,20,T("Offset Dim Line Total dimenLeft"));
PropDouble dOffsetWTRight(3,20,T("Offset Dim Line Total dimenRight"));

//// all the dimensions
PropDouble dOffsetWAT(4,20,T("Offset Dim Line All dimen Top"));
PropDouble dOffsetWAB(5,20,T("Offset Dim Line All dimen Bottom"));
PropDouble dOffsetWAR(6,20,T("Offset Dim Line All dimen Right"));
PropDouble dOffsetWAL(7,20,T("Offset Dim Line All dimen Left"));

////  log length
PropDouble dOffsetlLogLen(8,20,T("Offset Dim Line Log length"));



if( _bOnInsert ){
	 _Pt0 = getPoint(); // select point
	_Viewport.append(getViewport(T("Select a viewport.")));
	return;
}

if( _Viewport.length() == 0 ){eraseInstance(); return;}

Viewport vp = _Viewport[0];

if( !vp.element().bIsValid() )return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

Display dp(-1);
dp.dimStyle(sDimStyle, ps2ms.scale());

Element elInVp = vp.element();
Point3d ptOrigin = elInVp.ptOrg();

//set vectors
Vector3d vx = _XW;
Vector3d vy = _YW;
Vector3d vz = _ZW;

Group grpEl = elInVp.elementGroup();
Group grpFloor = grpEl.namePart(0) + "\\" + grpEl.namePart(1);

Entity arEnt[] = grpFloor.collectEntities(TRUE, ElementLog(), _kAllSpaces);


ElementLog elLog[0];

_Pt0=ptOrigin ;

for(int i=0;i<arEnt.length();i++)
{
	
	ElementLog elAux=(ElementLog)arEnt[i];
	if(elAux.bIsValid())
	{
		elLog.append(elAux);
	}
}

ElementLog elLogAux[0];
elLogAux=elLog;

// view port verctors
CoordSys csVp=vp.coordSys();
Vector3d vxVp=vp.coordSys().vecX();
Vector3d vyVp=vp.coordSys().vecY();
Vector3d vzVp=vp.coordSys().vecZ();
Point3d ptOrgVp=vp.coordSys().ptOrg();

for(int c=0;c<elLogAux.length();c++)
{
	//log wall coor sys
	Point3d ptLogDim[0];
	CoordSys csLg=elLogAux[c].coordSys();
	Vector3d vxLg=elLogAux[c].coordSys().vecX();
	Vector3d vyLg=elLogAux[c].coordSys().vecY();
	Vector3d vzLg=elLogAux[c].coordSys().vecZ();
	Point3d ptOrgLg=elLogAux[c].coordSys().ptOrg();

	
	LogCourse lgCourses[]=elLogAux[c].logCourses();
	
	reportMessage("\n\nNumber of courses: "+lgCourses.length());
	for (int l=0; l<lgCourses.length(); l++) {
		LogCourse lgCourse = lgCourses[l];
		reportMessage("\nLogCourse from "+lgCourse.dYMin()+" to "+lgCourse.dYMax());
	}
	
	if(lgCourses.length()==0)
	{
		continue;
	}
	
	//------------------ length of log  for dimensioning
	//finding the extreams of the log wall
	Beam bmLogW[]=lgCourses[lgCourses.length()-1].beam();
	
	Body bdBmLeft=bmLogW[0].envelopeBody();
	Body bdBmRight=bmLogW[bmLogW.length()-1].envelopeBody();
	
	double dBmLeft=bdBmLeft.lengthInDirection(vxLg);
	double	dBmRight=bdBmRight.lengthInDirection(vxLg);
	
	Point3d ptL=bdBmLeft.ptCen()-vxLg*dBmLeft*.5;
	Point3d ptR=bdBmRight.ptCen()+vxLg*dBmRight*.5;
	
	ptLogDim.append(ptL);
	ptLogDim.append(ptR);
	
	Vector3d  vecXdimLog(ptLogDim[1]-ptLogDim[0]);
	
	Vector3d  vecYDimLog=vyLg.crossProduct(vecXdimLog);
	
	DimLine dimlLog(ptLogDim[0]+vzLg*-dOffsetlLogLen, vecXdimLog,vecYDimLog);
	Dim dim(dimlLog,ptLogDim,"<>","<>",_kDimDelta,_kDimNone );
		
	dim.transformBy(ms2ps); // transfrom the dim from MS to PS
	dp.draw(dim);
	//------------------------------------------------
}

Point3d ptInter[0];   ///building lines point intersection

for(int i=0;i<elLogAux.length();i++)
{
	ElementLog elLogConnected[0];

	Point3d ptOr=elLogAux[i].ptOrg();   //element wall pt org
	Point3d ptBuild1=ptOr-elLogAux[i].vecZ()*U(1.5);
	Line lnBuild(ptBuild1,elLogAux[i].vecX());
	PLine plOut=elLogAux[i].plOutlineWall();       
	Body bdLogAx(plOut,elLogAux[i].vecY(),U(1));
	
	//obtain point where the building lines have and intersection
	for(int p=i+1;p<elLogAux.length();p++)
	{
		PLine plOutCon=elLogAux[p].plOutlineWall();
		Body bdLogCon(plOutCon,elLogAux[p].vecY(),U(1));
		
		if(bdLogAx.hasIntersection(bdLogCon)==1)
		{
			elLogConnected.append(elLogAux[p]);
		}
	}
	if(elLogConnected.length()==0)
	{
		break;
	}
	else
	{
		for( int j=0;j<elLogConnected.length();j++)
		{
			Point3d ptOrCon=elLogConnected[j].ptOrg();
			Point3d ptBuildConn=ptOrCon-elLogConnected[j].vecZ()*U(1.5);
			Line lnBuildConn(ptBuildConn,elLogConnected[j].vecX());
			ptInter.append(lnBuildConn.closestPointTo(lnBuild));	
		}
		elLogAux.removeAt(i);
		i--;
	}
	
	
}
_Pt0=ptOrgVp;


Point3d ptCent;
ptCent.setToAverage(ptInter);
//ptCent.transformBy(ms2ps);
//ptCent.vis(1);


Point3d ptTop[0];
Point3d ptBottom[0];
Point3d ptLeft[0];
Point3d ptRight[0];


//create sectors   top, bottom, left and right in the viewport
// reference is the ptCent   -> average of intrsection points with the biulding lines



//-------------top and  bottom
for(int j=0;j<ptInter.length();j++)
{
	if(vyVp.dotProduct(ptInter[j]-ptCent)>0)
	{
		ptTop.append(ptInter[j]);
	}
	else
	{
		ptBottom.append(ptInter[j]);
	}
}

//----------left and right
for(int j=0;j<ptInter.length();j++)
{
	if(vxVp.dotProduct(ptInter[j]-ptCent)>0)
	{
		ptRight.append(ptInter[j]);
	}
	else
	{
		ptLeft.append(ptInter[j]);
	}
}

//ordering top and bottom 
Line lnOrdB(ptOrgVp,vxVp);
ptTop=lnOrdB.orderPoints(ptTop,U(1));
ptBottom=lnOrdB.orderPoints(ptBottom,U(1));

//ordering left and right
Line lnOrdYB(ptOrgVp,vyVp);
ptRight=lnOrdYB.orderPoints(ptRight,U(1));
ptLeft=lnOrdYB.orderPoints(ptLeft,U(1));


//Display dp(1);
//dp.dimStyle(sDimStyle);
//Display dp(nColorIndex); // use color of entity for frame
double dCH = dp.textHeightForStyle("O",sDimStyle); // character height
double dCW =  dp.textLengthForStyle("OK",sDimStyle)/2; // character width

Point3d ptTotTop[0];
Point3d ptTotBott[0];
Point3d ptTotLef[0];
Point3d ptTotRight[0];

// points for total length on top
ptTotTop.append(ptTop[0]);
ptTotTop.append(ptTop[ptTop.length()-1]);

// points for total length on bottom
ptTotBott.append(ptBottom[0]);
ptTotBott.append(ptBottom[ptBottom.length()-1]);

// points for total length on right
ptTotRight.append(ptRight[0]);
ptTotRight.append(ptRight[ptRight.length()-1]);

// points for total length on right
ptTotLef.append(ptLeft[0]);
ptTotLef.append(ptLeft[ptLeft.length()-1]);

Line lnOrd(ptOrgVp,vxVp);
ptTotTop=lnOrd.orderPoints(ptTotTop,U(1));
ptTotBott=lnOrd.orderPoints(ptTotBott,U(1));


Line lnOrdY(ptOrgVp,vyVp);
ptTotRight=lnOrdY.orderPoints(ptTotRight,U(1));
ptTotLef=lnOrdY.orderPoints(ptTotLef,U(1));


//-----------------total dimension top/////////////////////////////////////////

Vector3d  vecXdimAT=vxVp;//(ptTop[ptTop.length()-1]-ptTop[0]);
Vector3d  vecYDimAT=vzVp.crossProduct(vecXdimAT);
	
DimLine dimlAT(ptTotTop[0]+vyVp*dOffsetWTTop, vecXdimAT,vecYDimAT);
Dim dimAT(dimlAT,ptTotTop,"<>","<>",_kDimDelta,_kDimNone );
		
dimAT.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dimAT);
//----------------------------------------------------



//-----------------total dimension bott/////////////////////////////////////////
Vector3d  vecXdimAB=vxVp;//(ptBottom[ptBottom.length()-1]-ptBottom[0]);
Vector3d  vecYDimAB=vzVp.crossProduct(vecXdimAB);
	
DimLine dimlAB(ptTotBott[0]-vyVp*dOffsetWTBottom, vecXdimAB,vecYDimAB);
Dim dimAB(dimlAB,ptTotBott,"<>","<>",_kDimDelta,_kDimNone );
		
dimAB.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dimAB);
//----------------------------------------------------



//-----------------total dimension left/////////////////////////////////////////

Vector3d  vecXdimAF=vyVp;//(ptLeft[ptLeft.length()-1]-ptLeft[0]);
Vector3d  vecYDimAF=vyVp.crossProduct(vecXdimAF);
	
DimLine dimlAF(ptTotLef[0]-vxVp*dOffsetWTLeft, vecXdimAF,vecYDimAF);
Dim dimAF(dimlAF,ptTotLef,"<>","<>",_kDimDelta,_kDimNone );
		
dimAF.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dimAF);
//----------------------------------------------------


//-----------------total dimension right/////////////////////////////////////////

Vector3d  vecXdimAR=vyVp;//(ptRight[ptRight.length()-1]-ptRight[0]);
Vector3d  vecYDimAR=vyVp.crossProduct(vecXdimAR);
	
DimLine dimlAR(ptTotRight[0]+vxVp*dOffsetWTRight, vecXdimAR,vecYDimAR);
Dim dimAR(dimlAR,ptTotRight,"<>","<>",_kDimDelta,_kDimNone );
		
dimAR.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dimAR);
//----------------------------------------------------


			///////////PARCIAL DIMENSION//////////////////
			
Point3d ptTopPar[0];
Point3d ptBottomPar[0];
Point3d ptLeftPar[0];
Point3d ptRightPar[0];
	
ptTopPar=ptTop;
ptBottomPar=ptBottom;
ptLeftPar=ptLeft;
ptRightPar=ptRight;	

ptTopPar=lnOrd.orderPoints(ptTopPar,U(1));
ptBottomPar=lnOrd.orderPoints(ptBottomPar,U(1));


ptRightPar=lnOrdY.orderPoints(ptRightPar,U(1));
ptLeftPar=lnOrdY.orderPoints(ptLeftPar,U(1));


//-------------- parcial dimention top /////////////////////
Vector3d  vecXdimATP=vxVp;//(ptTopPar[ptTopPar.length()-1]-ptTopPar[0]);
Vector3d  vecYDimATP=vzVp.crossProduct(vecXdimATP);
	
DimLine dimlATP(ptTopPar[0]+vyVp*dOffsetWAT, vecXdimATP,vecYDimATP);
Dim dimATP(dimlATP,ptTopPar,"<>","<>",_kDimDelta,_kDimNone );
		
dimATP.transformBy(ms2ps); // transfrom the dim from MS to PS
if(ptTopPar.length()>2)
{
	dp.draw(dimATP);
}
//----------------------------------------------------------------------


//-------------- parcial dimention bottom /////////////////////
Vector3d  vecXdimABP=vxVp;//(ptBottomPar[ptBottomPar.length()-1]-ptBottomPar[0]);
Vector3d  vecYDimABP=vzVp.crossProduct(vecXdimABP);
	
DimLine dimlABP(ptBottomPar[0]-vyVp*dOffsetWAB, vecXdimABP,vecYDimABP);
Dim dimABP(dimlABP,ptBottomPar,"<>","<>",_kDimDelta,_kDimNone );
		
dimABP.transformBy(ms2ps); // transfrom the dim from MS to PS
if(ptBottomPar.length()>2)
{
	dp.draw(dimABP);
}

//----------------------------------------------------


//-------------- parcial dimention left /////////////////////
Vector3d  vecXdimAFP=vyVp;//(ptLeftPar[ptLeftPar.length()-1]-ptLeftPar[0]);
Vector3d  vecYDimAFP=vyVp.crossProduct(vecXdimAFP);
	
DimLine dimlAFP(ptLeftPar[0]-vxVp*dOffsetWAL, vecXdimAFP,vecYDimAFP);
Dim dimAFP(dimlAFP,ptLeftPar,"<>","<>",_kDimDelta,_kDimNone );
		
dimAFP.transformBy(ms2ps); // transfrom the dim from MS to PS
if(ptLeftPar.length()>2)
{
	dp.draw(dimAFP);
}
//----------------------------------------------------


//-------------- parcial dimention right /////////////////////
Vector3d  vecXdimARP=vyVp;//(ptRightPar[ptRightPar.length()-1]-ptRightPar[0]);
Vector3d  vecYDimARP=vyVp.crossProduct(vecXdimARP);
	
DimLine dimlARP(ptRightPar[0]+vxVp*dOffsetWAR, vecXdimARP,vecYDimARP);
Dim dimARP(dimlARP,ptRightPar,"<>","<>",_kDimDelta,_kDimNone );
		
dimARP.transformBy(ms2ps); // transfrom the dim from MS to PS
if(ptRightPar.length()>2)
{
	dp.draw(dimARP);
}
//----------------------------------------------------



#End
#BeginThumbnail



#End
