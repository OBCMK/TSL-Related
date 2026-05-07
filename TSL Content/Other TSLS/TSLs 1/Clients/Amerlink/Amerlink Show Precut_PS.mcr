#Version 7
#BeginDescription
Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(28/Feb/2007) 
version 1.1
comments:     - add opening top dimension
                      - add wall top dimension

**********





v:1.0: initial version (  /   /    ) 
Author: 
comments :  
**********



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
PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropDouble dOffset(0,5,T("Offset Dim Line Opening"));
PropDouble dOffsetW(1,10,T("Offset Dim Line Wall"));

PropInt nColor (0,130,T("Color"));
PropInt nTextH (1,5,T("Text Height Opening"));



if (_bOnInsert) {
  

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
dp.dimStyle(sDimStyle);
//Display dp(nColorIndex); // use color of entity for frame
double dCH = dp.textHeightForStyle("O",sDimStyle); // character height
double dCW =  dp.textLengthForStyle("OK",sDimStyle)/2; // character width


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
	reportMessage("\nLogCourse from "+lgCourse.dYMin
()+" to "+lgCourse.dYMax());

}


///WALL DIM
int pIndCourse=1;
// visualize the logs in one specific LogCourse, determined by a property
//if (pIndCourse>=0 && pIndCourse<lgCourses.length
//()) {
	
Vector3d vecMove = U(1000)*el.vecZ();
Display dp1(-1);
int nColor1 = 0;

double dLenTop=0;
double dLenBott=0;

Point3d ptDimT[0];
Beam beams[] = lgCourses[lgCourses.length()-1].beam();
for (int b=0; b<beams.length(); b++) {
	Body bdShow = beams[b].envelopeBody(); // just take envelopeBody
	dLenTop=bdShow.lengthInDirection(el.vecX());
	
	Point3d ptL=bdShow.ptCen()-el.vecX()*dLenTop*.5;
	Point3d ptR=bdShow.ptCen()+el.vecX()*dLenTop*.5;
	
	ptDimT.append(ptL);
	ptDimT.append(ptR);
	//bdShow.transformBy(ms2ps);
	//bdShow.vis(3);
	bdShow.transformBy(vecMove); // move away from the original location
	nColor1++; // increment color for each so we can see the order
	dp1.color(nColor1);
	//dp1.draw(bdShow);
	
}	

Point3d ptDimB[0];
Beam beams1[] = lgCourses[lgCourses.length()-2].beam();
for (int b=0; b<beams1.length(); b++) {
	Body bdShow1 = beams1[b].envelopeBody(); // just take envelopeBody
	dLenBott=bdShow1.lengthInDirection(el.vecX());
	
	Point3d ptL=bdShow1.ptCen()-el.vecX()*dLenBott*.5;
	Point3d ptR=bdShow1.ptCen()+el.vecX()*dLenBott*.5;
	
	ptDimB.append(ptL);
	ptDimB.append(ptR);
	//bdShow1 .transformBy(ms2ps);
	//bdShow1 .vis(4);
	bdShow1 .transformBy(vecMove); // move away from the original location
	nColor1++; // increment color for each so we can see the order
	dp1.color(nColor1);
	//dp1.draw(bdShow1 );
	
}

Point3d ptDimWall[0];

if((dLenTop==dLenBott) || (dLenTop<dLenBott) ) // select the smaller log length
{
	ptDimWall=ptDimT;
}
else
{
	ptDimWall=ptDimB;
}

Vector3d  vecXdim(ptDimWall[1]-ptDimWall[0]);
Vector3d  vecYDim=el.vecZ().crossProduct(vecXdim);
	
DimLine diml(ptDimWall[0]-el.vecY()*-dOffsetW, vecXdim,vecYDim);
Dim dim(diml,ptDimWall,"<>","<>",_kDimDelta,_kDimNone );
		
dim.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dim);
		



////OPENING DIMM

Opening op[]=el.opening();
OpeningLog opLog[0];

for(int i=0;i<op.length();i++)
{
	OpeningLog log=(OpeningLog) op[i];  //cast opening log
	if(log.bIsValid())
	{
		opLog.append(log);
	}
}

for(int o=0;o<opLog.length();o++)
{
	//////////openening gaps
	double dGapL=opLog[o].dGapLeft();   
	double dGapR=opLog[o].dGapRight();
	double dGapU=opLog[o].dGapTop();
		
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
	ppOrg.unionWith(pp4);				//total body of plane profile
	
	
	PLine plAll[]=ppOrg.allRings();     
	//plAll[0].transformBy(ms2ps);
	//plAll[0].vis(3);
	
	
	Point3d ptVertex[]=plAll[0].vertexPoints(1);    /// vertex points of ring 0
	
	Point3d ptCtl;
	ptCtl.setToAverage(ptVertex);   // central point
	
	Point3d ptTop[0];   /// top vertex
	Point3d ptBott[0];    ///bottom vertex
	
	for(int j=0;j<ptVertex.length();j++)
	{
		if(abs(el.vecY().dotProduct(el.ptOrg()-ptVertex[j])) < abs(el.vecY().dotProduct(el.ptOrg()-ptCtl)))
			ptBott.append(ptVertex[j]);
		else
			ptTop.append(ptVertex[j]);
	}
	
	Line lnOrd(ptCtl,el.vecX());
	ptTop=lnOrd.orderPoints(ptTop,U(1));   //ordering points 
	
	Point3d ptTopDef[0];
	ptTopDef.append(ptTop[0]);
	ptTopDef.append(ptTop[ptTop.length()-1]);
	
	Vector3d  vecXdim(ptTopDef[1]-ptTopDef[0]);      // vector with top points direction
	Vector3d  vecYDim=el.vecZ().crossProduct(vecXdim);
		
	DimLine diml(ptTopDef[0]-el.vecY()*-dOffset, vecXdim,vecYDim);
	Dim dim(diml,ptTopDef,"<>","<>",_kDimDelta,_kDimNone );
		
	dim.transformBy(ms2ps); // transfrom the dim from MS to PS
	dp.draw(dim);
			
}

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
	//String str1 = map.getString("NOTCH_1");
	//String str2 = map.getString("NOTCH_2");
	String str3 = map.getString("MAPKEY");
	//String str2 = map.getString("NOTCH_2");

	String strMessage= str3;

	Point3d ptCenter=bmHor[k].ptCen();
	ptCenter.transformBy(ms2ps);

	dp.draw( strMessage, ptCenter, vecTextX, vecTextZ, 0,0);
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
