#Version 7
#BeginDescription
Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(10/jan/2008) 
version 1.1

v:1.0: initial version (22/Dec/2007) 
Author: Santiago Ramírez (sr@hsb-cad.com)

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
U(1,"mm");



PropInt nColor (0,-1,T("|Color|"));

PropDouble dOffset(0,U(30), T("|Text offset|"));

PropDouble dOffsetY(1,U(20), T("|X Lines length|"));
PropDouble dOffsetX(2,U(20), T("|Y Lines length|"));


PropInt nXindex(1,5,T("number |X coordinate|"));
PropInt nYindex(2,5,T("|number Y coordinate|"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select a viewport")));
	showDialogOnce();
	return;
}


//Restrict color index
	if (nColor > 255 || nColor < -1) 
		nColor.set(-1);

//Check if there is a viewport selected
if (_Viewport.length()==0) return;

Viewport vp = _Viewport[0]; // take last element of array
CoordSys ms2ps = vp.coordSys();
double dScale=vp.dScale();

_Pt0=vp.ptCenPS()-_XW*vp.widthPS()*.5-_YW*vp.heightPS()*.5;
setMarbleDiameter(U(1));


Element el = vp.element();
Group group=el.elementGroup();	
Grid gr = group.grid();

CoordSys csGrid=gr .coordSys();

csGrid.ptOrg().vis(3);
csGrid.vecX().vis(csGrid.ptOrg(),1);
csGrid.vecY().vis(csGrid.ptOrg(),3);

Line lineXBott(csGrid.ptOrg(),csGrid.vecX());
lineXBott.vis(1);

Line lineYLeft(csGrid.ptOrg(),csGrid.vecY());
lineYLeft.vis(3);

Point3d ptXBott[]=gr .intersectPoints(lineXBott,csGrid.vecX());
Point3d ptYLeft[]=gr.intersectPoints(lineYLeft,csGrid.vecY());

if(ptXBott.length()<1 ||  ptYLeft.length()<1)
{
	
	reportMessage(T("|Grid hasnt intersection with  element/s|"));
	return;

}


///line para tratar de encontrar el grid en el top side thel viewport

Line lnXTop(ptYLeft[ptYLeft.length()-1],csGrid.vecX());
Line lineYRight(ptXBott[ptXBott.length()-1],csGrid.vecY());


Point3d ptXTop[]=gr .intersectPoints(lnXTop,csGrid.vecX());
Point3d ptYRight[]=gr.intersectPoints(lineYRight,csGrid.vecY());


Display dp(nColor );
dp.textHeight(5);

if(nXindex <0 || nXindex >ptXBott.length()-1)
{
	nXindex.set(2);
	setExecutionLoops(1);
	reportMessage("\n"+T("|The X index is not available  and will be set to default.|"));	
}

if(nYindex <0>ptYLeft.length()-1 )
{
	nYindex.set(2);
	setExecutionLoops(1);
	reportMessage("\n"+T("|The Y index is not available  and will be set to default.|"));
}
	

                     //ptXBott
for(int i=0;i<nXindex;i++)
{
	
	Point3d ptPSi=ptXBott[i];
	
	String sCoordinate=gr.coordinate(ptPSi,csGrid.vecX());//Coordinate name
	
	ptPSi.transformBy(ms2ps);
	dp.draw(sCoordinate,ptPSi-csGrid.vecY()*dOffset,csGrid.vecX(), csGrid.vecY(),0,0);
	
	LineSeg lnVer(ptPSi ,ptPSi -_YW*U(15));
	dp.draw(lnVer);
	

	
	LineSeg lnVert(ptXTop[i]-_YW*dOffsetY*100,ptXBott[i]);
	lnVert.transformBy(ms2ps);
	dp.draw(lnVert);
}
                     //ptYLeft
for(int i=0;i<nYindex;i++)
{
	Point3d ptPSi=ptYLeft[i];
	
	String sCoordinate=gr.coordinate(ptPSi,csGrid.vecY());//Coordinate name
	
	ptPSi.transformBy(ms2ps);
	dp.draw(sCoordinate,ptPSi-csGrid.vecX()*dOffset,csGrid.vecX(), csGrid.vecY(),0,0);
	
	LineSeg lnVer(ptPSi, ptPSi -_XW*U(15));
	dp.draw(lnVer);

	LineSeg lnHor(ptYLeft[i],ptYRight[i]-_XW*dOffsetX*100);
	lnHor.transformBy(ms2ps);
	dp.draw(lnHor);
}




#End
#BeginThumbnail

#End
