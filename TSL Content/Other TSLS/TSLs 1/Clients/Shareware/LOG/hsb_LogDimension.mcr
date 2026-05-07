#Version 8
#BeginDescription
Modified by: Alberto Jena (aj@hsb-cad.com)
date:(17/April/2008) 
version 1.3








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
U(1,"mm");



PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
sDimStyle.setDescription("Please be sure that the Scale from the dimstyle match with the scale of the viewport.");
//PropDouble dOffsetW(1,30,T("Offset Dim Line Total Wall"));
PropDouble dOffsetWA(0,U(500),T("Offset Dim Line Wall with All dimensions"));

//PropDouble dOffsetWD(3,10,T("Offset Dim Line Wall with Doors"));
//PropDouble dOffset(4,10,T("Offset Dim Line Opening"));
//PropDouble dOffsetLogSplit(5,0,T("Offset of opLog Beam Dimension"));

PropInt nColor (0,-1,T("Color"));
//PropInt nTextH (1,5,T("Text Height Opening"));

if (_bOnInsert) {
	showDialogOnce();
	// _Pt0 = getPoint(); // select point
	Viewport vp = getViewport("Select a viewport"); // select viewport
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

Display dp(nColor);
double dVpScale = ps2ms.scale();
dp.dimStyle(sDimStyle, dVpScale); // dimstyle was adjusted for display in paper space, sets textHeight

ElementLog el=(ElementLog) elVp;

if (!el.bIsValid()) return;

Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d vz = el.vecZ();

PLine plOutL=el.plEnvelope();
Point3d ptAll[]=plOutL.vertexPoints(TRUE);
Line lnX(el.ptOrg(), vx);

Point3d pntsMs[0];
Beam arBmAll[] = el.beam();
for(int i=0;i<arBmAll.length();i++)
{
	Beam bm = arBmAll[i];
	pntsMs.append( bm.envelopeBody().allVertices() );
}
pntsMs=lnX.orderPoints(pntsMs);
pntsMs=lnX.projectPoints(pntsMs);


ptAll=lnX.orderPoints(ptAll);
ptAll=lnX.projectPoints(ptAll);

if (ptAll.length()<2 || pntsMs.length()<2)
	return;

//---------------------------WALL TOTAL DIM  TOP
Point3d ptAllBott[0];
ptAllBott.append(ptAll[0]);
ptAllBott.append(ptAll[ptAll.length()-1]);
ptAllBott.append(pntsMs[0]);
ptAllBott.append(pntsMs[pntsMs.length()-1]);
	

//-----------------------OPENING DIMM

Opening op[]=el.opening();
OpeningLog opLog[0];


//------------------------POINTS TOP SIDE WITH DOORS
//------------------------OPENING POINTS
Vector3d vecTextZ= el.vecY();
Vector3d vecTextX= el.vecX();

vecTextZ.transformBy(ms2ps);
vecTextX.transformBy(ms2ps);

								
for(int o=0;o<op.length();o++)
{
	OpeningLog opLog=(OpeningLog) op[o];  //cast opening opLog
	if(!opLog.bIsValid())
	{
		continue;
	}
//////////openening gaps
	double dGapR=opLog.dGapLeft();   
	double dGapL=opLog.dGapRight();
	double dGapU=opLog.dGapTop();
	double dGapB=opLog.dGapBottom();
	
	//opening original measures measures 
	double dHeight=opLog.height();
	double dWidth=opLog.width();
	

	//pline with the vertex points of the openings	
	PLine plOp=opLog.plShape();
	
	Point3d ptArrAll[]=plOp.vertexPoints(TRUE);
	
	Point3d ptCenter;
	ptCenter.setToAverage(ptArrAll);
	ptCenter.transformBy(ms2ps);

	
	String strSize=("(" + dWidth + "x" + dHeight  + ")");
	dp.draw( strSize,ptCenter, vecTextX, vecTextZ, 0,0);

	
	//ptcen of the opening
	LineSeg lnSegOp(plOp.ptStart(),plOp.ptMid());
	Point3d ptOpCen=lnSegOp.ptMid();
	
	//exteam points of the opening
	Point3d ptUpL=ptOpCen+el.vecY()*dHeight*.5+el.vecY()*dGapU-el.vecX()*dWidth*.5-el.vecX()*dGapL;
	Point3d ptUpR=ptOpCen+el.vecY()*dHeight*.5+el.vecY()*dGapU+el.vecX()*dWidth*.5+el.vecX()*dGapR;
	
	Point3d ptBtL=ptOpCen-el.vecY()*dHeight*.5-el.vecY()*dGapB-el.vecX()*dWidth*.5-el.vecX()*dGapL;
	Point3d ptBtR=ptOpCen-el.vecY()*dHeight*.5-el.vecY()*dGapB+el.vecX()*dWidth*.5+el.vecX()*dGapR;
	
	PLine plOpTot;
	plOpTot.addVertex(ptUpL);
	plOpTot.addVertex(ptBtL);
	plOpTot.addVertex(ptBtR);
	plOpTot.addVertex(ptUpR);
	
	plOpTot.close();
}

LogCourse lc[]=el.logCourses();
for (int m=0; m<5; m++)
{
	Beam bmAll[]=lc[m].beam();
	for (int i=0; i<bmAll.length(); i++)
	{
		Entity ents[0];
	
		ents = bmAll[i].eToolsConnected();
	
		for (int j = 0; j< ents.length(); j++)
		{
			//reportNotice(ents[j].typeDxfName());
			//find all the entitys that have a tool asigned
			if (ents[j].typeDxfName()=="HSB_EWALLINTERSECTIONSTANDARD")
			{
				//Find the Midle point of the cut
				if (ents[j].bIsKindOf(ToolEnt()))
				{
					ToolEnt tEnt = (ToolEnt) ents[j];
					//Find the Midle point of the cut
					//Point3d ptGrip[] = ents[j].gripPoints();
					Point3d ptGrip = tEnt.ptOrg();
					Body bdBeam=bmAll[i].realBody();
					PlaneProfile pp=bdBeam.getSlice(Plane(bmAll[i].ptCen(), el.vecZ()));
					PLine plAll[]=pp.allRings();
					PLine plAux=plAll[0];
					plAux.transformBy(ms2ps);
					plAux.vis();
					if (plAll.length()>0)
					{
						PLine pl1=plAll[0];
						Point3d ptAll[]=pl1.vertexPoints(TRUE);
						Line lnX (bmAll[i].ptCen(), bmAll[i].vecX());
						ptAll=lnX.orderPoints(ptAll, U(1));
						ptAll=lnX.projectPoints(ptAll);
						
						for (int m = 0; m < ptAll.length(); m++)
						{
							if (el.vecX().dotProduct(ptAll[m]-ptGrip)>0)
							//if (bmAll[i].vecX().dotProduct(ptAll[m]-ptGrip)>0)
							{
									ptAllBott.append(ptAll[m]);
									ptAllBott.append(ptAll[m-1]);
									break;
							}
							
						}
					}
				}
			}
		}//end for
	}
}

Line lnOrd(el.ptOrg(),el.vecX());
ptAllBott=lnOrd.orderPoints(ptAllBott, U(1));

Line lntest2(ptAllBott[0],el.vecX());
ptAllBott=lntest2.projectPoints(ptAllBott);
ptAllBott=lnOrd.orderPoints(ptAllBott, U(1));

//------------------all dimesion bott


Vector3d  vecXdimAB(ptAllBott[ptAllBott.length()-1]-ptAllBott[0]);
Vector3d  vecYDimAB=el.vecZ().crossProduct(vecXdimAB);
	
DimLine dimlAB(el.ptOrg()-el.vecY()*dOffsetWA, vecXdimAB,vecYDimAB);
Dim dimAB(dimlAB,ptAllBott,"<>","(<>)",_kDimBoth);
dimAB.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dimAB);
//---------------------------------------------------

Point3d pt=el.ptOrg();
pt.transformBy(ms2ps);	

_Pt0=pt;


#End
#BeginThumbnail









#End
