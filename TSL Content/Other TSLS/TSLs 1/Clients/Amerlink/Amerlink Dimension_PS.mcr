#Version 8
#BeginDescription
Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(02/May/2007) 
version 1.8
comment: extra top beams controll

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(01/May/2007) 
version 1.7
comment:bug fixed

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(12/April/2007) 
version 1.6
comment: bug fixed

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(12/April/2007) 
version 1.5
comments: change in the dimensioning of the split logs

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(05/April/2007) 
version 1.4
comment: notch1 and notch 2 codes repositioning


Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(05/April/2007) 
version 1.3
comment: bug fixed.

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(26/March/2007) 
version 1.2
comment:  bug fixed

v:1.0: initial version (06/March/2007) 
Author: Santiago Ramírez (sr@hsb-cad.com)

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(14/March/2007) 
version 1.1
comment:  log codes re positioning





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
U(1,"inch",4);

PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropDouble dOffsetW(1,30,T("Offset Dim Line Total Wall"));
PropDouble dOffsetWA(2,20,T("Offset Dim Line Wall with All dimensions"));
PropDouble dOffsetWD(3,10,T("Offset Dim Line Wall with Doors"));
PropDouble dOffset(4,10,T("Offset Dim Line Opening"));
PropDouble dOffsetLogSplit(5,0,T("Offset of Log Beam Dimension"));

PropInt nColor (0,130,T("Color"));
PropInt nTextH (1,5,T("Text Height Opening"));



if (_bOnInsert) {
  
//	showDialog();
  reportMessage("\nAfter inserting you can change the OPM value to set the direction, and the zone.");
   _Pt0 = getPoint(); // select point
  Viewport vp = getViewport("Select a viewport, you can add others later on with the HSB_LINKTOOLS command."); // select viewport
  _Viewport.append(vp);

  return;

}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

Element elVp = vp.element();

//ms2ps.vecX().vis(_Pt0,1);
//ms2ps.vecY().vis(_Pt0,3);
//ms2ps.vecZ().vis(_Pt0,150);

Display dp(nColor);
dp.textHeight(nTextH);
dp.dimStyle(sDimStyle);
dp.color(nColor);
//Display dp(nColorIndex); // use color of entity for frame
//double dCH = dp.textHeightForStyle("O",sDimStyle); // character height
//double dCW =  dp.textLengthForStyle("OK",sDimStyle)/2; // character width


//dp.textHeight(nTextH);

//for (int i=0; i<_Element.length(); i++)
//{
ElementLog el=(ElementLog) elVp;

if (!el.bIsValid()) return;


// get the log courses from the ElementLog
LogCourse lgCourses[] = el.logCourses();

// report the list of log course Y min and max values
reportMessage("\n\nNumber of courses: "+lgCourses.
length());
for (int l=0; l<lgCourses.length(); l++) {
	LogCourse lgCourse = lgCourses[l];
	reportMessage("\nLogCourse from "+lgCourse.dYMin()+" to "+lgCourse.dYMax());

}


//---------------dimension split beams in log walls


for(int i=0;i<lgCourses.length();i++)
{
	Vector3d vecTextZ= el.vecY();
	Vector3d vecTextX= el.vecX();

	vecTextZ.transformBy(ms2ps);
	vecTextX.transformBy(ms2ps);
//	Vector3d vecMove = U(1000)*el.vecZ();
	//int nColor1 = 0;
	dp.textHeight(nTextH);

	Beam beams[] = lgCourses[i].beam();
	for(int g=0;g<beams.length();g++)
	{
		Body bdd=beams[g].envelopeBody();
		bdd.transformBy(ms2ps);
		bdd.vis();
		
		Beam bmCont[]=beams[g].filterBeamsContactCutHead(beams);  //beams in contact (split)
		if(bmCont.length()>0)
		{
			/*
			Point3d bmBmSplit[0];
			double dLen=beams[g].dL();
			
			Point3d ptBmLeft=beams[g].ptCen()-el.vecX()*dLen*.5;
			Point3d ptBmRight=beams[g].ptCen()+el.vecX()*dLen*.5;
			double dDist=(ptBmLeft-ptBmRight).length();
			
			bmBmSplit.append(ptBmLeft);   //array beams for dimensining
			bmBmSplit.append(ptBmRight);
			
			String strDim;//=dDist;
			strDim.formatUnit(dDist,4,3);   //change
		//	void formatUnit(double dV, int nLunits, int nPrec);
			*/
			
			Point3d ptBmCen =beams[g].ptCen()+vecTextX*dOffsetLogSplit;			
			ptBmCen.transformBy(ms2ps);
			Map map = beams[g].subMap("AMERLINK");
			String str=map.getString("LENGTH");
		
			
			dp.draw(str, ptBmCen,vecTextX,vecTextZ,0,0);

			
		//		String strText1=arBeam[j].label();
		
		//ptCen1.transformBy(ms2ps);
		//
		
		//strSheetNum.append(strText1);

			
			
	
		//	DimLine diml(bmBmSplit[0],vecXdim,vecYDim);
		//	Dim dim(diml,bmBmSplit,"<>","<>",_kDimDelta,_kDimNone );
		
		//	dim.transformBy(ms2ps); // transfrom the dim from MS to PS
		//	dp.draw(dim);	
		}		
	}
}

//double sLHeigthEl=el.dVisibleHeight();
PLine plOutL=el.plOutlineWall();
Point3d ptSt=plOutL.ptStart();
Point3d ptMd=plOutL.ptMid();//---------find the extream point with the wall

//plOutL.transformBy(ms2ps);
//plOutL.vis(1);

Body bdOrg (ptSt,el.vecX(),el.vecY(),el.vecZ(),U(40),U(200),U(40),0,1,0); //------------vertical body wall left side
//bdOrg.transformBy(ms2ps);
//bdOrg.vis(3);

Body bdEnd (ptMd,-el.vecX(),el.vecY(),el.vecZ(),U(40),U(200),U(40),0,1,0); //------------vertical body wall left side

//bdEnd .transformBy(ms2ps);
//bdEnd .vis(3);

int nlogTop=0;//----------top course in contact with two bodies
int nLogBott=0;//----------bottom course in contact with two bodies

int flag=0;
for(int c=lgCourses.length()-1;c>0;c--)
{
	if(flag==2)
	{
		break
	}
	Beam bms[]=lgCourses[c].beam();  
	Body bdFst=bms[0].envelopeBody();
	Body bdLast=bms[bms.length()-1].envelopeBody();
	
	Body bdRes=bdFst+bdLast;
	if(bdRes.hasIntersection(bdOrg)&&bdRes.hasIntersection(bdEnd))
	{
		if(flag==0)
		{
			nlogTop=c;
			
		}
		if(flag==1)
		{
			nLogBott=c;
		
		}
		flag++;
	}
}

	
//---------------------------WALL TOTAL DIM  TOP
int pIndCourse=1;
Point3d ptAllTop[0];
Point3d ptAllBott[0];

	
Vector3d vecMove = U(1000)*el.vecZ();

double dLenTop=0;   //length of TOP Log course 
double dLenBott=0;   //length of TOP-1 Log course 


//---- Top wall side   log coursetop----------------------
Point3d ptDimT[0];				//lgCourses.length()-1
Beam beams[] = lgCourses[nlogTop].beam();  // find the smallest log course    
if(beams.length()>1)
{
	Body bdFst=beams[0].envelopeBody();
	Body bdLast=beams[beams.length()-1].envelopeBody();
	
	double dLenFst=bdFst.lengthInDirection(el.vecX());
	double dLenLast=bdLast.lengthInDirection(el.vecX());
	
	Point3d ptL=bdFst.ptCen()-el.vecX()*dLenFst*.5;
	Point3d ptR=bdLast.ptCen()+el.vecX()*dLenLast*.5;
	
	
//	for (int b=0; b<beams.length()-1; b++)
//	{
//		bdRes = bdRes+(beams[b+1].envelopeBody()); // just take envelopeBody
//	}
	
//	dLenTop=bdRes .lengthInDirection(el.vecX());
	
//	Point3d ptL=bdRes .ptCen()-el.vecX()*dLenTop*.5;
//	Point3d ptR=bdRes .ptCen()+el.vecX()*dLenTop*.5;
	ptDimT.append(ptL);
	ptDimT.append(ptR);
	
	dLenTop=abs(el.vecX().dotProduct(ptL-ptR));
	
}
else
{
	Body bdRes= beams[0].envelopeBody(); // just take envelopeBody
	dLenTop=bdRes .lengthInDirection(el.vecX());
	
	Point3d ptL=bdRes .ptCen()-el.vecX()*dLenTop*.5;
	Point3d ptR=bdRes .ptCen()+el.vecX()*dLenTop*.5;
	ptDimT.append(ptL);
	ptDimT.append(ptR);
}

//--------------------------------------------------------------

//---- Top wall side   log course top-1 ----------------------
Point3d ptDimTWB[0];				//lgCourses.length()-2
Beam beamsTWB[] = lgCourses[nLogBott].beam();  // find the smallest log course    
if(beamsTWB.length()>1)
{
	Body bdFst=beamsTWB[0].envelopeBody();
	Body bdLast=beamsTWB[beamsTWB.length()-1].envelopeBody();
	
	double dLenFst=bdFst.lengthInDirection(el.vecX());
	double dLenLast=bdLast.lengthInDirection(el.vecX());
	
	Point3d ptL=bdFst.ptCen()-el.vecX()*dLenFst*.5;
	Point3d ptR=bdLast.ptCen()+el.vecX()*dLenLast*.5;



//	for (int b=0; b<beamsTWB.length()-1; b++)
//	{
//		bdRes = bdRes+(beamsTWB[b+1].envelopeBody()); // just take envelopeBody
//	}
	
//	dLenBott=bdRes .lengthInDirection(el.vecX());
	
//	Point3d ptL=bdRes .ptCen()-el.vecX()*dLenBott*.5;
//	Point3d ptR=bdRes .ptCen()+el.vecX()*dLenBott*.5;
	ptDimTWB.append(ptL);
	ptDimTWB.append(ptR);
	dLenBott=abs(el.vecX().dotProduct(ptL-ptR));
}
else
{
	Body bdRes= beamsTWB[0].envelopeBody(); // just take envelopeBody
	dLenBott=bdRes .lengthInDirection(el.vecX());
	
	Point3d ptL=bdRes .ptCen()-el.vecX()*dLenBott*.5;
	Point3d ptR=bdRes .ptCen()+el.vecX()*dLenBott*.5;
	ptDimTWB.append(ptL);
	ptDimTWB.append(ptR);
}

//--------------------------------------------------------------

Point3d ptDimWall[0];   //dimension the smallest log course for dimensioning

if((dLenTop==dLenBott) || (dLenTop<dLenBott) ) // select the smaller log length
{
	ptDimWall=ptDimT;
	ptAllTop=ptDimT;
}
else
{
	ptDimWall=ptDimTWB;
	ptAllTop=ptDimTWB;

}

Vector3d  vecXdim(ptDimWall[1]-ptDimWall[0]);
Vector3d  vecYDim=el.vecZ().crossProduct(vecXdim);
	
DimLine diml(ptDimWall[0]-el.vecY()*-dOffsetW, vecXdim,vecYDim);
Dim dim(diml,ptDimWall,"<>","<>",_kDimDelta,_kDimNone );
		
dim.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dim);



//--------WALL TOTAL DIM  BOTTOM
//wall bottom total
double dLenB0=0;
double dLenB1=0;
//---- Bottom wall side   log course 0 ----------------------

Point3d ptDimB0[0];
Beam beamsB0[] = lgCourses[0].beam();		//dimension the greatest log course for dimensioning

if(beamsB0.length()>1)
{
	Body bdFst=beamsB0[0].envelopeBody();
	Body bdLast=beamsB0[beamsB0.length()-1].envelopeBody();
	
	double dLenFst=bdFst.lengthInDirection(el.vecX());
	double dLenLast=bdLast.lengthInDirection(el.vecX());
	
	Point3d ptL=bdFst.ptCen()-el.vecX()*dLenFst*.5;
	Point3d ptR=bdLast.ptCen()+el.vecX()*dLenLast*.5;
	
//	Body bdRes=beamsB0[0].envelopeBody();
//	for (int b=0; b<beamsB0.length()-1; b++)
//	{
//		bdRes = bdRes+(beamsB0[b+1].envelopeBody()); // just take envelopeBody
//	}
	
	//dLenB0=bdRes .lengthInDirection(el.vecX());
	
	//Point3d ptL=bdRes .ptCen()-el.vecX()*dLenB0*.5;
	//Point3d ptR=bdRes .ptCen()+el.vecX()*dLenB0*.5;
	ptDimB0.append(ptL);
	ptDimB0.append(ptR);
	
	dLenB0=abs(el.vecX().dotProduct(ptL-ptR));
	
	
}
else
{
	Body bdRes= beamsB0[0].envelopeBody(); // just take envelopeBody
	dLenB0=bdRes .lengthInDirection(el.vecX());
	
	Point3d ptL=bdRes .ptCen()-el.vecX()*dLenB0*.5;
	Point3d ptR=bdRes .ptCen()+el.vecX()*dLenB0*.5;
	ptDimB0.append(ptL);
	ptDimB0.append(ptR);
}
//------------------------------------------------

//---- Bottom wall side   log course1 ----------------------


Point3d ptDimB1[0];
Beam beamsB1[] = lgCourses[1].beam();		//dimension the greatest log course for dimensioning

if(beamsB1.length()>1)
{
	Body bdFst=beamsB1[0].envelopeBody();
	Body bdLast=beamsB1[beamsB1.length()-1].envelopeBody();
	
	double dLenFst=bdFst.lengthInDirection(el.vecX());
	double dLenLast=bdLast.lengthInDirection(el.vecX());
	
	Point3d ptL=bdFst.ptCen()-el.vecX()*dLenFst*.5;
	Point3d ptR=bdLast.ptCen()+el.vecX()*dLenLast*.5;

	
	
//	Body bdRes=beamsB1[0].envelopeBody();
//	for (int b=0; b<beamsB1.length()-1; b++)
//	{
//		bdRes = bdRes+(beamsB1[b+1].envelopeBody()); // just take envelopeBody
//	}
	
//	dLenB1=bdRes .lengthInDirection(el.vecX());
	
//	Point3d ptL=bdRes .ptCen()-el.vecX()*dLenB1*.5;
//	Point3d ptR=bdRes .ptCen()+el.vecX()*dLenB1*.5;
	ptDimB1.append(ptL);
	ptDimB1.append(ptR);
	
	dLenB1=abs(el.vecX().dotProduct(ptL-ptR));
}
else
{
	Body bdRes= beamsB1[0].envelopeBody(); // just take envelopeBody
	dLenB1=bdRes .lengthInDirection(el.vecX());
	
	Point3d ptL=bdRes .ptCen()-el.vecX()*dLenB1*.5;
	Point3d ptR=bdRes .ptCen()+el.vecX()*dLenB1*.5;
	ptDimB1.append(ptL);
	ptDimB1.append(ptR);
}
//-----------------------------------------------


Point3d ptDimWallBott[0];

if((dLenB0==dLenB1) || (dLenB0<dLenB1) ) // select the greatest log length
{
	ptDimWallBott=ptDimB1;
	ptAllBott=ptDimB1;
}
else
{
	ptDimWallBott=ptDimB0;
	ptAllBott=ptDimB0;
}

Point3d ptTotBott[0];
ptTotBott.append(ptDimWallBott[0]);
ptTotBott.append(ptDimWallBott[ptDimWallBott.length()-1]);

ptAllBott.append(ptDimWallBott[0]);
ptAllBott.append(ptDimWallBott[ptDimWallBott.length()-1]);

Vector3d  vecXdimB(ptDimWallBott[1]-ptDimWallBott[0]);
Vector3d  vecYDimB=el.vecZ().crossProduct(vecXdimB);
	
DimLine dimlB(ptTotBott[0]-el.vecY()*dOffsetW, vecXdimB,vecYDimB);
Dim dimB(dimlB,ptTotBott,"<>","<>",_kDimDelta,_kDimNone );
//Dim dimB(dimlB,ptDimWallBott,"<>","<>",_kDimDelta,_kDimNone );
		
dimB.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dimB);

//-----------------------OPENING DIMM

Opening op[]=el.opening();
OpeningLog opLog[0];
int ndoor=0;

for(int i=0;i<op.length();i++)
{
	OpeningLog log=(OpeningLog) op[i];  //cast opening log
	if(log.bIsValid())
	{
		opLog.append(log);
		if(log.openingType()==_kDoor)
			ndoor=1;
	}
}

//------------------------POINTS TOP SIDE WITH DOORS
//------------------------OPENING POINTS
Point3d ptTopDoor[0];
ptTopDoor=ptDimWall;

Point3d ptBotDoor[0];
ptBotDoor=ptTotBott;

for(int o=0;o<opLog.length();o++)
{
	//////////openening gaps
	double dGapR=opLog[o].dGapLeft();   
	double dGapL=opLog[o].dGapRight();
	double dGapU=opLog[o].dGapTop();
	double dGapB=opLog[o].dGapBottom();
		
	PLine plOp=opLog[o].plShape();
	
	PlaneProfile ppOrg(plOp);
	PlaneProfile pp2=ppOrg;
	pp2.transformBy(-el.vecX()*dGapL);
	
	
	PlaneProfile pp3=ppOrg;
	pp3.transformBy(el.vecX()*dGapR);
	ppOrg.unionWith(pp2);
	ppOrg.unionWith(pp3);
	
	PlaneProfile pp4=ppOrg;
	pp4.transformBy(el.vecY()*dGapU);
	
	PlaneProfile pp5=ppOrg;
	pp5.transformBy(-el.vecY()*dGapB);
	ppOrg.unionWith(pp4);				//total body of plane profile
	ppOrg.unionWith(pp5);	
	
	PLine plAll[]=ppOrg.allRings();     
//	plAll[0].transformBy(ms2ps);
//	plAll[0].vis(1);
	
	Body bdOpwithGap(plAll[0],-el.vecZ(),U(0));	
	
	//bdOpwithGap.transformBy(ms2ps);
	//bdOpwithGap.vis(5);
	
	for(int b=2;b<lgCourses.length();b++)
	{
		Body bdOpwithGapAux=	bdOpwithGap;					
		Beam bmX[]=lgCourses[b].beam();
	
		for (int n=0;n<bmX.length();n++)
		{
			Body kk=bmX[n].envelopeBody();
	//		kk.transformBy(ms2ps);
	//		kk.vis(4);
			
			if(kk.hasIntersection(bdOpwithGap))
			{
				
				//dp.textHeight(nTextH);


				int b=bdOpwithGapAux.intersectWith(kk);
	//			bdOpwithGap.transformBy(ms2ps);
	//			bdOpwithGap.vis(1);
							
				double dLen=bdOpwithGapAux.lengthInDirection(el.vecX()); 
				double dHei=bdOpwithGapAux.lengthInDirection(el.vecY()); 
				
				Point3d ptInt[0];
				ptInt.append(bdOpwithGapAux.ptCen()-el.vecX()*dLen*.5+el.vecY()*dHei*.5);
				ptInt.append(bdOpwithGapAux.ptCen()-el.vecX()*dLen*.5-el.vecY()*dHei*.5);
				
				
				//opening vertical dimension
				Vector3d  vecXdimV(ptInt[0]-ptInt[1]);      // vector with top points direction
				Vector3d  vecYDimV=el.vecY().crossProduct(vecXdimV);
		
				DimLine dimlV(ptInt[0]-el.vecX()*-1, vecXdimV,vecYDimV);
				Dim dimV(dimlV,ptInt,"<>","<>",_kDimDelta,_kDimNone );
		
				dimV.transformBy(ms2ps); // transfrom the dim from MS to PS
				dp.draw(dimV);
				break;			
			}		
		}
	}

	
	Point3d ptVertex[]=plAll[0].vertexPoints(1);    /// vertex points of ring 0
	
	Point3d ptCtl;
	ptCtl.setToAverage(ptVertex);   // central point
	
	Point3d ptTop[0];   /// top vertex
	Point3d ptBott[0];    ///bottom vertex
	
	Point3d ptDimVert[0];   //vertical dimension
	
	for(int j=0;j<ptVertex.length();j++)
	{
		if(abs(el.vecY().dotProduct(el.ptOrg()-ptVertex[j])) < abs(el.vecY().dotProduct(el.ptOrg()-ptCtl)))
			ptBott.append(ptVertex[j]);
		else
			ptTop.append(ptVertex[j]);
	}
	
	Point3d ptVertTop[0];
	Point3d ptVertBott[0];
	ptVertTop=ptTop;
	ptVertBott=ptBott;
		
	Line lnOrd(ptCtl,el.vecX());
	ptTop=lnOrd.orderPoints(ptTop,U(1));   //ordering points 
	ptBott=lnOrd.orderPoints(ptBott,U(1));
	
	ptDimVert.append(ptTop[0]);
	ptDimVert.append(ptBott[0]);
		
	
	Line lnOrdY(ptCtl,el.vecY());
	ptVertTop=lnOrdY.orderPoints(ptVertTop,U(1));
	ptVertBott=lnOrdY.orderPoints(ptVertBott,U(1));
	Point3d ptVert[0];
	ptVert.append(ptVertBott[0]);
	ptVert.append(ptVertTop[ptVertTop.length()-1]);
	
	//line opening 
	Line lnOrgOp(ptBott[0],el.vecY());
	ptVert=lnOrgOp.projectPoints(ptVert);
	
	Point3d ptTopDef[0];
	Point3d ptBotDef[0];
	ptTopDef.append(ptTop[0]);
	ptTopDef.append(ptTop[ptTop.length()-1]);
	
	ptBotDef.append(ptBott[0]);
	ptBotDef.append(ptBott[ptBott.length()-1]);

	// POINTS WITH ALL THE OPENINGS
	ptAllTop.append(ptTop[0]);
	ptAllTop.append(ptTop[ptTop.length()-1]);
	ptAllBott.append(ptBott[0]);
	ptAllBott.append(ptBott[ptBott.length()-1]);

	if(opLog[o].openingType()==_kDoor)
	{
		ptTopDoor.append(ptTop[0]);
		ptTopDoor.append(ptTop[ptTop.length()-1]);
		ptBotDoor.append(ptBott[0]);
		ptBotDoor.append(ptBott[ptBott.length()-1]);
	}

	//opening horizontal dimension
	Vector3d  vecXdim(ptTopDef[1]-ptTopDef[0]);      // vector with top points direction
	Vector3d  vecYDim=el.vecZ().crossProduct(vecXdim);
		
	DimLine diml(ptTopDef[0]-el.vecY()*-dOffset, vecXdim,vecYDim);
	Dim dim(diml,ptTopDef,"<>","<>",_kDimDelta,_kDimNone );
		
//	dim.transformBy(ms2ps); // transfrom the dim from MS to PS
//	dp.draw(dim);
	
	//opening vertical dimension
	Vector3d  vecXdimV(ptVert[1]-ptVert[0]);      // vector with top points direction
	Vector3d  vecYDimV=el.vecY().crossProduct(vecXdimV);
		
	DimLine dimlV(ptVert[0]-el.vecX()*-dOffset, vecXdimV,vecYDimV);
	Dim dimV(dimlV,ptVert,"<>","<>",_kDimDelta,_kDimNone );
		
	dimV.transformBy(ms2ps); // transfrom the dim from MS to PS
	
	dp.draw(dimV);
}

//-----------WALL TOP WITH DOORS
if(ndoor==1)
{	
//	Line lnOrd(el.ptOrg(),el.vecX());
//	ptTopDoor=lnOrd.orderPoints(ptTopDoor,U(1));   //ordering points 

	///bottom side
	Vector3d  vecXdimT(ptTopDoor[1]-ptTopDoor[0]);
	Vector3d  vecYDimT=el.vecZ().crossProduct(vecXdimT);
	
	DimLine dimlT(ptTopDoor[0]+el.vecY()*dOffsetWD, vecXdimT,vecYDimT);
	Dim dimT(dimlT,ptTopDoor,"<>","<>",_kDimDelta,_kDimNone );
		
	dimT.transformBy(ms2ps); // transfrom the dim from MS to PS
	dp.draw(dimT);
}
//---------------------------

//-----------WALL BOTT WITH DOORS
if(ndoor==1)
{	
//	Line lnOrd(el.ptOrg(),el.vecX());
//	ptTopDoor=lnOrd.orderPoints(ptTopDoor,U(1));   //ordering points 

	///bottom side
	Vector3d  vecXdimB(ptBotDoor[1]-ptBotDoor[0]);
	Vector3d  vecYDimB=el.vecZ().crossProduct(vecXdimB);
	
	DimLine dimlB(ptBotDoor[0]-el.vecY()*dOffsetWD, vecXdimB,vecYDimB);
	Dim dimB(dimlB,ptBotDoor,"<>","<>",_kDimDelta,_kDimNone );
		
	dimB.transformBy(ms2ps); // transfrom the dim from MS to PS
	dp.draw(dimB);
}
//---------------------------

//-----------------all dimension top/////////////////////////////////////////

Line lnOrd(el.ptOrg(),el.vecX());
ptAllTop=lnOrd.orderPoints(ptAllTop,U(1));
ptAllBott=lnOrd.orderPoints(ptAllBott,U(1));


Vector3d  vecXdimAT(ptAllTop[ptAllTop.length()-1]-ptAllTop[0]);
Vector3d  vecYDimAT=el.vecZ().crossProduct(vecXdimAT);
	
DimLine dimlAT(ptAllTop[0]+el.vecY()*dOffsetWA, vecXdimAT,vecYDimAT);
Dim dimAT(dimlAT,ptAllTop,"<>","<>",_kDimDelta,_kDimNone );
		
dimAT.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dimAT);
//----------------------------------------------------


//------------------all dimesion bott

Vector3d  vecXdimAB(ptAllBott[ptAllBott.length()-1]-ptAllBott[0]);
Vector3d  vecYDimAB=el.vecZ().crossProduct(vecXdimAB);
	
DimLine dimlAB(ptAllBott[0]-el.vecY()*dOffsetWA, vecXdimAB,vecYDimAB);
Dim dimAB(dimlAB,ptAllBott,"<>","<>",_kDimDelta,_kDimNone );
		
dimAB.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dimAB);
//---------------------------------------------------

Point3d pt=el.ptOrg();
pt.transformBy(ms2ps);	

_Pt0=pt;


Beam bm[]=el.beam();
Beam bmHor[]=el.vecY().filterBeamsPerpendicular(bm);

if (bmHor.length() <1) return;

Vector3d vecTextZ= el.vecY();
Vector3d vecTextX= el.vecX();

vecTextZ.transformBy(ms2ps);
vecTextX.transformBy(ms2ps);


for (int k=0; k<bmHor.length(); k++)
{
	Map map = bmHor[k].subMap("AMERLINK");
	String str1 = map.getString("NOTCH_1");
	String str2 = map.getString("NOTCH_2");
	String str3 = map.getString("MAPKEY");
	
	double dBmL=bmHor[k].dL();
	
	String strNotch1=str1; 
	String strNotch2=str2;
	String strMessage= str3;
	

	Point3d ptCenter=bmHor[k].ptCen()-el.vecX()*((dBmL*.5))+el.vecX()*U(15);
	Point3d ptNotch1=bmHor[k].ptCen()-el.vecX()*((dBmL*.5)+U(25));
	Point3d ptNotch2=bmHor[k].ptCen()+el.vecX()*((dBmL*.5)+U(25));

	ptCenter.transformBy(ms2ps);
	ptNotch1.transformBy(ms2ps);
	ptNotch2.transformBy(ms2ps);

	dp.draw( strMessage,ptCenter, vecTextX, vecTextZ, 0,0);
	dp.draw( strNotch1, ptNotch1, vecTextX, vecTextZ, 0,0);
	dp.draw( strNotch2, ptNotch2, vecTextX, vecTextZ, 0,0);
}
/*
// helpers for adding info to beam maps
static CString submapName() {return _T("AMERLINK");}
static CString notch1Key() {return _T("NOTCH_1");}
static CString notch2Key() {return _T("NOTCH_2");}
static CString lengthKey() {return _T("LENGTH");}
static CString mapKey() {return _T("MAPKEY");}
static CString topCutoutLocationKey() {return _T("TOP_CUT_LOC");}
static CString topCutoutLengthKey() {return _T("TOP_CUT_LENGTH");}
static CString topCutoutDepthKey() {return _T("TOP_CUT_DEPTH");}
static CString bottomCutoutLocationKey() {return _T("BOT_CUT_LOC");}
static CString bottomCutoutLengthKey() {return _T("BOT_CUT_LENGTH");}
static CString bottomCutoutDepthKey() {return _T("BOT_CUT_DEPTH");}

//}
*/









#End
#BeginThumbnail







#End
