#Version 7
#BeginDescription
Display distance between floor/wall element bounds and grid lines
v 1.0: 24-Jul-06: (DR)









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");


String arSYesNo[] = {T("Yes"), T("No")};
int arNYesNo[]  = {_kYes, _kNo};
PropString sDisplayOff(0, arSYesNo, T("|Display offset|"),T("Yes"));
int nDisplOff = arNYesNo[ arSYesNo.find(sDisplayOff,0) ];
PropString sDisplayGrid(1, arSYesNo, T("|Display grid|"),T("Yes"));
int nDisplGrid = arNYesNo[ arSYesNo.find(sDisplayGrid,0) ];
PropString sDisplaySymb(2, arSYesNo, T("|Display grid symbols|"),T("Yes"));
int nDisplSymb = arNYesNo[ arSYesNo.find(sDisplaySymb,0) ];
PropInt nDecimals (0,2,T("|Precision|"));
PropDouble dAllOff	 (0, U(5), T("|All text offset|"));
PropDouble dLOff	 (1, 0, T("|Left text extra offset|"));
PropDouble dROff	 (2, 0, T("|Right text extra offset|"));
PropDouble dTOff	 (3, 0, T("|Top text extra offset|"));
PropDouble dBOff	 (4, 0, T("|Bottom text extra offset|"));
PropDouble dTxtSize(5, 5, T("|Text scale|"));
PropDouble dSymbolOff(6, U(5), T("|Symbol offset|"));
PropInt nColor (1,-1,T("|Color|"));

String sFormat="%."+nDecimals+"f";//decimal places
double dTolerance=0.01;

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

Element el = vp.element();
CoordSys csEl = el.coordSys();
//Check if the viewport has hsb data
if (!el.bIsValid()) return;

Group group=el.elementGroup();	

int bIsWall, bIsElRoof;
if(el.bIsKindOf(Wall())){
	bIsWall=1;
}
	
if(el.bIsKindOf(ElementRoof())){
	bIsElRoof=1;
}

Grid gr = group.grid();
CoordSys csGr=gr.coordSys();
if (!gr.bIsValid()){
	reportMessage("\nNo Valid grid found");
	return
}

_Entity.append(gr);
setDependencyOnEntity(gr);


Display dspl(nColor);
_Pt0=vp.ptCenPS()-_XW*vp.widthPS()*.5-_YW*vp.heightPS()*.5;
setMarbleDiameter(U(1));

//Determine in which direction the element is shown in the viewport. Act accordingly.
Vector3d vx;
Vector3d vy;
Vector3d vz;
Vector3d vxTemp = csEl.vecX();
vxTemp.transformBy(ms2ps);
vxTemp.normalize();
Vector3d vyTemp = csEl.vecY();
vyTemp.transformBy(ms2ps);
vyTemp.normalize();
Vector3d vzTemp = csEl.vecZ();
vzTemp.transformBy(ms2ps);
vzTemp.normalize();
if( _XW.isParallelTo(vxTemp) ){
  vx = csEl.vecX();
  if( !_XW.isCodirectionalTo(vxTemp) ){
    vx = -csEl.vecX();
  }
  if( _YW.isParallelTo(vyTemp) ){
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecY();
  }
}
else if( _XW.isParallelTo(vyTemp) ){
  vx = csEl.vecY();
  if( !_XW.isCodirectionalTo(vyTemp) ){
    vx = -csEl.vecY();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecX();
  }
}
else if( _XW.isParallelTo(vzTemp) ){
  vx = csEl.vecZ();
  if( !_XW.isCodirectionalTo(vzTemp) ){
    vx = -csEl.vecZ();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecY();
  }
  else{
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecX();
  }
}
else{
  reportNotice("Error!\nVectors not aligned.");
  return;
}
//Vectors are set.

if(!vx.isParallelTo(csGr.vecX())&&!vx.isParallelTo(csGr.vecY())){
	reportMessage("\nError!\nVectors of element are not aligned to grid.");
	return
}


Beam bmAll[]=el.beam();
Beam bmX[0],bmY[0];


if(bIsElRoof){	
	
	if(nDisplOff){ 
		nDecimals.setReadOnly(FALSE);
		dAllOff.setReadOnly(FALSE);
		dLOff.setReadOnly(FALSE);
		dROff.setReadOnly(FALSE);
		dTOff.setReadOnly(FALSE);
		dBOff.setReadOnly(FALSE);
		dTxtSize.setReadOnly(FALSE);
		dSymbolOff.setReadOnly(FALSE);
		nColor.setReadOnly(FALSE);
	}
	else{
		nDecimals.setReadOnly(TRUE);
		dAllOff.setReadOnly(TRUE);
		dLOff.setReadOnly(TRUE);
		dROff.setReadOnly(TRUE);
		dTOff.setReadOnly(TRUE);
		dBOff.setReadOnly(TRUE);
		dTxtSize.setReadOnly(FALSE);
		dSymbolOff.setReadOnly(FALSE);
		nColor.setReadOnly(FALSE);
	}
	
	dspl.textHeight(U(dTxtSize));

	//Finding horizontal and vertical beams
	for(int i=0;i<bmAll.length()-1;i++){
			if(bmAll[i].vecX().isParallelTo(csGr.vecX())){
				bmX.append(bmAll[i]);
			}
			if(bmAll[i].vecX().isParallelTo(csGr.vecY())){
				bmY.append(bmAll[i]);
			}
	}
	
	Point3d ptUpMS, ptDownMS, ptLeftMS, ptRightMS;//Extreme points in element sides
	

	Vector3d vecElX, vecElY;
	vecElX=csGr.vecX();
	vecElY=csGr.vecY();

	//Searching top beam and highest point of element
	double dDist=0;
	for(int i=0;i<bmX.length()-1;i++){
		Point3d ptBmExtreme=bmX[i].ptCen()+csGr.vecY()*bmX[i].dD(csGr.vecY())*.5;
		if(csGr.vecY().dotProduct(ptBmExtreme-csGr.ptOrg())>dDist){
			dDist=csGr.vecY().dotProduct(ptBmExtreme-csGr.ptOrg());
			ptUpMS=ptBmExtreme;
		}
	}
	
	//Searching bottom beam and lowest point of element
	dDist=U(30000);
	for(int i=0;i<bmX.length()-1;i++){
			Point3d ptBmExtreme=bmX[i].ptCen()-csGr.vecY()*bmX[i].dD(csGr.vecY())*.5;
			if(csGr.vecY().dotProduct(ptBmExtreme-csGr.ptOrg())<dDist){
				dDist=csGr.vecY().dotProduct(ptBmExtreme-csGr.ptOrg());
				ptDownMS=ptBmExtreme;
			}
		}
		
	//Searching left beam and left point of element
	dDist=U(30000);
	for(int i=0;i<bmY.length()-1;i++){
		Point3d ptBmExtreme=bmY[i].ptCen()-csGr.vecX()*bmY[i].dD(csGr.vecX())*.5;
		if(csGr.vecX().dotProduct(ptBmExtreme-csGr.ptOrg())<dDist){
			dDist=csGr.vecX().dotProduct(ptBmExtreme-csGr.ptOrg());
			ptLeftMS=ptBmExtreme;
		}
	}	
	
	//Searching right beam and right point of element
	dDist=0;
	for(int i=0;i<bmY.length()-1;i++){
		Point3d ptBmExtreme=bmY[i].ptCen()+csGr.vecX()*bmY[i].dD(csGr.vecX())*.5;
		if(csGr.vecX().dotProduct(ptBmExtreme-csGr.ptOrg())>dDist){
			dDist=csGr.vecX().dotProduct(ptBmExtreme-csGr.ptOrg());
			ptRightMS=ptBmExtreme;
		}
	}
	
	//Finding points in X and Y axis of grid CoordSys
	Line lnMSX(csGr.ptOrg(),csGr.vecX());
	Line lnMSY(csGr.ptOrg(),csGr.vecY());
	Point3d ptMSX[]=gr.intersectPoints(lnMSX,csGr.vecX());
	Point3d ptMSY[]=gr.intersectPoints(lnMSY,csGr.vecY());
	Point3d ptPSX[0],ptPSY[0];
	
	int nGridLine=-1;//Index of grid from grid array
	
	//SEARCHING DISTANCES	
	//Left Side
	//Find closest gridline
	double dXDist=U(10000);
	Point3d ptLeftGridMS;
	for(int i=0;i<ptMSX.length();i++){
		double dTmp=csGr.vecX().dotProduct(ptLeftMS-ptMSX[i]);
		if(dXDist>dTmp&&dTmp>=0){
			nGridLine=i;
		}
	}
	
	int nLeftIndex;//To draw only necesary grid from array
	
	//Finding distance from gridline
	if(csGr.vecX().dotProduct(ptLeftMS-ptMSX[0])>=0){
		if(nGridLine<ptMSX.length()-2&&nGridLine>=0){
			if(abs(csGr.vecX().dotProduct(ptMSX[nGridLine]-ptLeftMS))+dTolerance<abs(csGr.vecX().dotProduct(ptMSX[nGridLine+1]-ptLeftMS))){
				ptLeftGridMS=ptMSX[nGridLine];
				nLeftIndex=nGridLine;
			}
			else{
				ptLeftGridMS=ptMSX[nGridLine+1];
				nLeftIndex=nGridLine+1;
			}
		}
		else{
			ptLeftGridMS=ptMSX[nGridLine];			
			nLeftIndex=nGridLine;
		}
	}
	else{
		ptLeftGridMS=ptMSX[0];
		nLeftIndex=0;
	}
	
	double dLeftDist=csGr.vecX().dotProduct(ptLeftGridMS-ptLeftMS);
	if(dLeftDist>-dTolerance&&dLeftDist<=0)
	dLeftDist=0;	
		
	//Creating text with offset set in OPM
	String sLeftDist;	
	sLeftDist.format(sFormat,dLeftDist);
	dLeftDist=sLeftDist.atof();
	Point3d ptLeftPS=ptLeftMS;
	ptLeftPS.transformBy(ms2ps);

	if(nDisplOff){
		if(dLeftDist>=0)
			dspl.draw("+"+sLeftDist, ptLeftPS-csGr.vecX()*(dAllOff+dLOff+U(5)*dTxtSize), csGr.vecX(), csGr.vecY(),1,1);
		else		
			dspl.draw(sLeftDist, ptLeftPS-csGr.vecX()*(dAllOff+dLOff+U(5)*dTxtSize), csGr.vecX(), csGr.vecY(),1,1);
	}
	//Right Side
	//Find closest gridline
	nGridLine=-1;
	int nRightFound;//Will be false when element is outside of grid
	dXDist=U(10000);
	Point3d ptRightGridMS;
	for(int i=ptMSX.length()-1;i>=0;i--){
		double dTmp=csGr.vecX().dotProduct(ptMSX[i]-ptRightMS);
		if(dXDist>dTmp&&dTmp>=0){
			nGridLine=i;
			nRightFound=1;
		}
	}
	
	//Finding distance from gridline
	double dRightDist;
	int nRightIndex;
	if(nRightFound){
		if(nGridLine<ptMSX.length()&&nGridLine>0)
			if(abs(csGr.vecX().dotProduct(ptMSX[nGridLine]-ptRightMS))+dTolerance<=abs(csGr.vecX().dotProduct(ptMSX[nGridLine-1]-ptRightMS))){
				ptRightGridMS=ptMSX[nGridLine];
				nRightIndex=nGridLine;
			}
			else{
				ptRightGridMS=ptMSX[nGridLine-1];
				nRightIndex=nGridLine-1;
			}
		else{
			ptRightGridMS=ptMSX[nGridLine];			
			nRightIndex=nGridLine;
		}

		dRightDist=csGr.vecX().dotProduct(ptRightMS-ptRightGridMS);
	}
	else{
		dRightDist=csGr.vecX().dotProduct(ptRightMS-ptMSX[ptMSX.length()-1]);
		nRightIndex=ptMSX.length()-1;
	}


	if(dRightDist>-dTolerance&&dRightDist<=0)
		dRightDist=0;	
		
	String sRightDist;	
	sRightDist.format(sFormat,dRightDist);
	
	//Creating text with offset set in OPM
	Point3d ptRightPS=ptRightMS;
	ptRightPS.transformBy(ms2ps);

	if(nDisplOff){	
		if(dRightDist>=0)
			dspl.draw("+"+sRightDist, ptRightPS+csGr.vecX()*(dAllOff+dROff), csGr.vecX(), csGr.vecY(),1,1);
		else	
			dspl.draw(sRightDist, ptRightPS+csGr.vecX()*(dAllOff+dROff), csGr.vecX(), csGr.vecY(),1,1);
	}
			
	int nTopBtmAlignment=-3;//Horizontal re-alignment of top&bottom text

	//Bottom Side
	//Find closest gridline
	nGridLine=-1;
	double dYDist=U(10000);
	Point3d ptBtmGridMS;
	for(int i=0;i<ptMSY.length();i++){
		double dTmp=csGr.vecY().dotProduct(ptDownMS-ptMSY[i]);
		if(dYDist>dTmp&&dTmp>=0){
		nGridLine=i;
		}
	}
	
	int nBtmIndex;

	//Finding distance from gridline
	double dBtmDist;
	if(csGr.vecY().dotProduct(ptDownMS-ptMSY[0])>=0){
		if(nGridLine<ptMSY.length()-2&&nGridLine>=0){
			if(abs(csGr.vecY().dotProduct(ptMSY[nGridLine]-ptDownMS))+dTolerance<abs(csGr.vecY().dotProduct(ptMSY[nGridLine+1]-ptDownMS))){
				ptBtmGridMS=ptMSY[nGridLine];
				nBtmIndex=nGridLine;
			}
			else{
				ptBtmGridMS=ptMSY[nGridLine+1];
				nBtmIndex=nGridLine+1;
			}
		}
		else{
			ptBtmGridMS=ptMSY[nGridLine];			
			nBtmIndex=nGridLine;
		}		
	}
	else{
		ptBtmGridMS=ptMSY[0];
		nBtmIndex=0;
	}
		
	dBtmDist=csGr.vecY().dotProduct(ptBtmGridMS-ptDownMS);
		if(dBtmDist>-dTolerance&&dBtmDist<=0)
			dBtmDist=0;	
	String sBtmDist;	
	sBtmDist.format(sFormat,dBtmDist);
	
	//Creating text with offset set in OPM
	Point3d ptBtmPS=ptDownMS;
	ptBtmPS.transformBy(ms2ps);	
	
	if(nDisplOff){
		if(dBtmDist>=0)
			dspl.draw("+"+sBtmDist, ptBtmPS-csGr.vecY()*(dAllOff+dBOff+U(1)*dTxtSize)+csGr.vecX()*nTopBtmAlignment*dTxtSize, csGr.vecX(), csGr.vecY(),1,1);
		else
			dspl.draw(sBtmDist, ptBtmPS-csGr.vecY()*(dAllOff+dBOff+U(1)*dTxtSize)+csGr.vecX()*nTopBtmAlignment*dTxtSize, csGr.vecX(), csGr.vecY(),1,1);
	}
	
			
	//Top Side
	//Find closest gridline
	nGridLine=-1;
	int nTopFound;
	dYDist=U(10000);
	Point3d ptTopGridMS;
	for(int i=ptMSY.length()-1;i>=0;i--){
		double dTmp=csGr.vecY().dotProduct(ptMSY[i]-ptUpMS);
		if(dYDist>dTmp&&dTmp>=0){
			nTopFound=1;
			nGridLine=i;
		}
	}
	
	//Finding distance from gridline
	double dTopDist;
	int nTopIndex;
	if(nTopFound){
		if(nGridLine<ptMSY.length()&&nGridLine>0){
			if(abs(csGr.vecY().dotProduct(ptMSY[nGridLine]-ptUpMS))+dTolerance<=abs(csGr.vecY().dotProduct(ptMSY[nGridLine-1]-ptUpMS))){
				ptTopGridMS=ptMSY[nGridLine];
				nTopIndex=nGridLine;
			}
			else{
				ptTopGridMS=ptMSY[nGridLine-1];
				nTopIndex=nGridLine-1;
			}
		}
		else{
			ptTopGridMS=ptMSY[nGridLine];			
			nTopIndex=nGridLine;
		}
		dTopDist=csGr.vecY().dotProduct(ptUpMS-ptTopGridMS);
		
	}
	else{
		dTopDist=csGr.vecY().dotProduct(ptUpMS-ptMSY[ptMSY.length()-1]);
		nTopIndex=ptMSY.length()-1;
	}		
	if(dTopDist>-dTolerance&&dTopDist<=0)
		dTopDist=0;	
	String sTopDist;	
	sTopDist.format(sFormat,dTopDist);
	
	//Creating text with offset set in OPM
	Point3d ptTopPS=ptUpMS;ptTopPS.transformBy(ms2ps);
	
	if(nDisplOff){
		if(dTopDist>=0)
			dspl.draw("+"+sTopDist, ptTopPS+csGr.vecY()*(dAllOff+dTOff)+csGr.vecX()*nTopBtmAlignment*dTxtSize, csGr.vecX(), csGr.vecY(),1,1);
		else
			dspl.draw(sTopDist, ptTopPS+csGr.vecY()*(dAllOff+dTOff)+csGr.vecX()*nTopBtmAlignment*dTxtSize, csGr.vecX(), csGr.vecY(),1,1);
	}
	
	//Drawing grid
	//Getting floor size along Y vector of grid

	double dElementH;//Element height
	double dElementW;//Element width
	PLine plEl=el.plEnvelope();plEl.vis();
	Point3d ptElVertex[]=plEl.vertexPoints(0);
	//Searching height
	for(int i=0;i<ptElVertex.length()-1;i++){
		if((ptElVertex[i]-ptElVertex[i+1]).isParallelTo(csGr.vecY())){
			dElementH=abs(csGr.vecY().dotProduct(ptElVertex[i]-ptElVertex[i+1]));
			i=ptElVertex.length();
		}
	}		
	//Searching width
	for(int i=0;i<ptElVertex.length()-1;i++){
		if((ptElVertex[i]-ptElVertex[i+1]).isParallelTo(csGr.vecX())){
			dElementW=abs(csGr.vecX().dotProduct(ptElVertex[i]-ptElVertex[i+1]));
			i=ptElVertex.length();
		}
	}		
	
	//Drawing FIRST VERTICAL gridline 
	Point3d ptPSi=ptMSX[nLeftIndex];
	String sCoordinate=gr.coordinate(ptPSi,vecElX);//Coordinate name
	ptPSi+=csGr.vecY()*csGr.vecY().dotProduct(plEl.closestPointTo(csGr.ptOrg())-ptPSi);
	ptPSi.transformBy(ms2ps);
	ptPSi+=-_YW*dElementH*.2*dScale;
	Point3d ptPSiUP=ptPSi+_YW*dElementH*1.4*dScale;//Top point of FIRST gridline in PS
	//Realigning grip points
	Point3d ptMSX0PS=ptMSX[nLeftIndex];
	ptMSX0PS.transformBy(ms2ps);
	
	if(_PtG.length()<2){
		_PtG.append(ptPSi);
		_PtG.append(ptPSiUP);	
	}	
	
	for(int i = 0; i < 2; i++){
			_PtG[i] = _PtG[i] + _XW* _XW.dotProduct(ptMSX0PS-_PtG[i]) ;
	}	

	//Placing First line and symbol
	PLine plFirst(vx);
	plFirst.addVertex(_PtG[0]);
	plFirst.addVertex(_PtG[1]);
	if(nDisplSymb)
		dspl.draw(sCoordinate,_PtG[0]-_YW*dSymbolOff,_XW, _YW,0,0);
	if(nDisplGrid)
		dspl.draw(plFirst);

	//Placing every other lines and symbols
	for(int i=nLeftIndex+1;i<=nRightIndex;i++){
		ptPSi=ptMSX[i];
		//Drawing coordinate name
		Point3d ptCoorPS=ptPSi;//Reference point for drawing coordinate name
		ptCoorPS.transformBy(ms2ps);			
		ptCoorPS+= _YW* _YW.dotProduct((_PtG[0]-_YW*dSymbolOff)-ptCoorPS);//(realigned to _PtG[0])
		sCoordinate=gr.coordinate(ptPSi,vecElX);//Coordinate name
		if(nDisplSymb)
			dspl.draw(sCoordinate,ptCoorPS,_XW, _YW,0,0);

		//Drawing lines
		ptPSi+=-csGr.vecZ()*dElementH*.2;//Bottom point of gridline in PS
		ptPSiUP=ptPSi+csGr.vecY()*dElementH*1.4;//Bottom point of gridline in PS
		ptPSi.transformBy(ms2ps);
		ptPSi+= _YW* _YW.dotProduct(_PtG[0]-ptPSi);//(realigned to _PtG[0])
		ptPSiUP.transformBy(ms2ps);			
		ptPSiUP+= _YW* _YW.dotProduct(_PtG[1]-ptPSiUP);//(realigned to _PtG[1])
		PLine plAxis(vx);
		plAxis.addVertex(ptPSi);
		plAxis.addVertex(ptPSiUP);
		if(nDisplGrid)
			dspl.draw(plAxis);	
	}


	//Drawing FIRST HORIZONTAL gridline 
	ptPSi=ptMSY[nBtmIndex];
	sCoordinate=gr.coordinate(ptPSi,vecElY);//Coordinate name
	ptPSi+=csGr.vecX()*csGr.vecX().dotProduct(plEl.closestPointTo(csGr.ptOrg())-ptPSi);
	ptPSi.transformBy(ms2ps);
	ptPSi+=-_XW*dElementW*.2*dScale;
	Point3d ptPSiRight=ptPSi+_XW*dElementW*1.4*dScale;//right point of FIRST gridline in PS
	
	//Realigning grip points
	Point3d ptMSY0PS=ptMSY[nBtmIndex];
	ptMSY0PS.transformBy(ms2ps);

	
	if(_PtG.length()>=2 && _PtG.length()<5){
		_PtG.append(ptPSi);
		_PtG.append(ptPSiRight);	
	}	

	// relocate grips	
	for(int i = 2; i < _PtG.length(); i++){
			_PtG[i] = _PtG[i] + _YW* _YW.dotProduct(ptMSY0PS-_PtG[i]) ;
	}		
	//Placing First line and symbol
	PLine plFirstH(vx);
	plFirstH.addVertex(_PtG[2]);
	plFirstH.addVertex(_PtG[3]);
	if(nDisplSymb)
		dspl.draw(sCoordinate,_PtG[2]-_XW*dSymbolOff,_XW, _YW,0,0);
	if(nDisplGrid)
		dspl.draw(plFirstH);

	//Placing every other lines and symbols
	for(int i=nBtmIndex+1;i<=nTopIndex;i++){
		ptPSi=ptMSY[i];
		ptPSi+=csGr.vecX()*csGr.vecX().dotProduct(plEl.closestPointTo(csGr.ptOrg())-ptPSi);
		//Drawing coordinate name
		Point3d ptCoorPS=ptPSi;//Reference point for drawing coordinate name
		ptCoorPS.transformBy(ms2ps);			
		ptCoorPS+= _XW* _XW.dotProduct((_PtG[2]-_XW*dSymbolOff)-ptCoorPS);//(realigned to _PtG[0])
		sCoordinate=gr.coordinate(ptPSi,vecElY);//Coordinate name
		if(nDisplSymb)
			dspl.draw(sCoordinate,ptCoorPS,_XW, _YW,0,0);
		//Drawing lines
		ptPSiRight=ptPSi+csGr.vecX()*dElementH*1.4;//Right point of gridline in MS
		ptPSi.transformBy(ms2ps);	
		ptPSi+= _XW* _XW.dotProduct(_PtG[2]-ptPSi);//(realigned to _PtG[2])
		ptPSiRight.transformBy(ms2ps);			
		ptPSiRight+= _XW* _XW.dotProduct(_PtG[3]-ptPSiRight);//(realigned to _PtG[3])
		PLine plAxis(vx);
		plAxis.addVertex(ptPSi);
		plAxis.addVertex(ptPSiRight);
		if(nDisplGrid)
			dspl.draw(plAxis);	
	}
		
}


if(bIsWall){
	
	if(nDisplOff){ 
		nDecimals.setReadOnly(FALSE);
		dAllOff.setReadOnly(FALSE);
		dLOff.setReadOnly(FALSE);
		dROff.setReadOnly(FALSE);
		dTOff.setReadOnly(TRUE);
		dBOff.setReadOnly(TRUE);
		dTxtSize.setReadOnly(FALSE);
		dSymbolOff.setReadOnly(FALSE);
		nColor.setReadOnly(FALSE);
	}
	else{
		nDecimals.setReadOnly(TRUE);
		dAllOff.setReadOnly(TRUE);
		dLOff.setReadOnly(TRUE);
		dROff.setReadOnly(TRUE);
		dTOff.setReadOnly(TRUE);
		dBOff.setReadOnly(TRUE);
		dTxtSize.setReadOnly(FALSE);
		dSymbolOff.setReadOnly(FALSE);
		nColor.setReadOnly(FALSE);
	}
	
	dspl.textHeight(U(dTxtSize*.5));

	//Find vector aligned to wall
	Vector3d vecElX, vecElY;
	if(vx.isParallelTo(csGr.vecX())){
		vecElX=csGr.vecX();
		vecElY=csGr.vecY();
	}
	if(vx.isParallelTo(csGr.vecY())){
		vecElX=csGr.vecY();
		vecElY=csGr.vecX();
	}

	Vector3d vecUP=ms2ps.vecZ();
	Vector3d vecGrZPS=csGr.vecZ();vecGrZPS.transformBy(ms2ps);
	Vector3d vecElXPS=vecElX;vecElXPS.transformBy(ms2ps);
	
	//Finding vertical beams
	for(int i=0;i<bmAll.length()-1;i++){
			if(bmAll[i].vecX().isParallelTo(csGr.vecZ())){
				bmY.append(bmAll[i]);bmAll[i].envelopeBody().vis(i);
			}
	}
	
	Point3d ptLeftMS, ptRightMS;//Extreme points in element sides
	
	//Searching left beam and left point of element
	double dDist=U(30000);
	for(int i=0;i<bmY.length();i++){
		Point3d ptBmExtreme=bmY[i].ptCen()-vecElX*bmY[i].dD(vecElX)*.5;				
		if(vecElX.dotProduct(ptBmExtreme-csGr.ptOrg())<dDist){

			dDist=vecElX.dotProduct(ptBmExtreme-csGr.ptOrg());
			ptLeftMS=ptBmExtreme;
		}
	}	

	//Searching right beam and right point of element
	dDist=0;
	for(int i=0;i<bmY.length();i++){
		Point3d ptBmExtreme=bmY[i].ptCen()+vecElX*bmY[i].dD(vecElX)*.5;
		if(vecElX.dotProduct(ptBmExtreme-csGr.ptOrg())>dDist){
			dDist=vecElX.dotProduct(ptBmExtreme-csGr.ptOrg());
			ptRightMS=ptBmExtreme;
		}
	}
	
	//Realigning to csGr.ptOrg() to find intersection points 
	Point3d ptGrOrgLeftMS=ptLeftMS;ptGrOrgLeftMS+=vecElY*vecElY.dotProduct(csGr.ptOrg()-ptGrOrgLeftMS)+csGr.vecZ()*csGr.vecZ().dotProduct(csGr.ptOrg()-ptGrOrgLeftMS);
	Point3d ptGrOrgRightMS=ptRightMS;ptGrOrgRightMS+=vecElY*vecElY.dotProduct(csGr.ptOrg()-ptGrOrgRightMS)+csGr.vecZ()*csGr.vecZ().dotProduct(csGr.ptOrg()-ptGrOrgRightMS);

	//Finding points in el.vecX() axis of grid CoordSys
	Line lnMSX(csGr.ptOrg(),vecElX);
	Point3d ptMSX[]=gr.intersectPoints(lnMSX,vecElX);
	Point3d ptPSX[0];

	int nGridLine=-1;
		
	//Left Side
	//Find closest gridline
	double dXDist=U(10000);
	Point3d ptLeftGridMS;
	for(int i=0;i<ptMSX.length();i++){
		double dTmp=vecElX.dotProduct(ptLeftMS-ptMSX[i]);
		if(dXDist>dTmp&&dTmp>=0){
			nGridLine=i;
		}
	}
	
	int nLeftIndex;//To draw only necesary grid from array
	
	//Finding offset from gridline
	if(vecElX.dotProduct(ptLeftMS-ptMSX[0])>=0){
		if(nGridLine<ptMSX.length()-2&&nGridLine>=0){
			if(abs(vecElX.dotProduct(ptMSX[nGridLine]-ptLeftMS))+dTolerance<abs(vecElX.dotProduct(ptMSX[nGridLine+1]-ptLeftMS))){
				ptLeftGridMS=ptMSX[nGridLine];
				nLeftIndex=nGridLine;
			}
			else{
				ptLeftGridMS=ptMSX[nGridLine+1];
				nLeftIndex=nGridLine+1;
			}
		}
		else{
			ptLeftGridMS=ptMSX[nGridLine];			
			nLeftIndex=nGridLine;
		}
	}
	else{
		ptLeftGridMS=ptMSX[0];
		nLeftIndex=0;
	}

	double dLeftDist=vecElX.dotProduct(ptLeftGridMS-ptLeftMS);

	if(dLeftDist>-dTolerance&&dLeftDist<=0)
		dLeftDist=0;	
		
	//Creating text with offset from property
	String sLeftDist;	
	sLeftDist.format(sFormat,dLeftDist);
	dLeftDist=sLeftDist.atof();
	Point3d ptLeftPS=ptLeftMS;
	ptLeftPS.transformBy(ms2ps);
	if(nDisplOff){
		if(dLeftDist>=0)
			dspl.draw("+"+sLeftDist, ptLeftPS-vecElXPS*(dAllOff+dLOff)/dScale,_XW, _YW,1,1);
		else		
			dspl.draw(sLeftDist, ptLeftPS-vecElXPS*(dAllOff+dLOff)/dScale, _XW, _YW,1,1);
	}

	//Right Side
	//Find closest gridline
	nGridLine=-1;
	int nRightFound;//Will be false when element is outside of grid
	dXDist=U(10000);
	Point3d ptRightGridMS;
	for(int i=ptMSX.length()-1;i>=0;i--){
		double dTmp=vecElX.dotProduct(ptMSX[i]-ptRightMS);
		if(dXDist>dTmp&&dTmp>=0){
			nGridLine=i;
			nRightFound=1;
		}
	}
	//Finding offset from gridline
	double dRightDist;
	int nRightIndex;
	if(nRightFound){
		if(nGridLine<ptMSX.length()&&nGridLine>0)
			if(abs(vecElX.dotProduct(ptMSX[nGridLine]-ptRightMS))+dTolerance<=abs(vecElX.dotProduct(ptMSX[nGridLine-1]-ptRightMS))){
				ptRightGridMS=ptMSX[nGridLine];
				nRightIndex=nGridLine;
			}
			else{
				ptRightGridMS=ptMSX[nGridLine-1];
				nRightIndex=nGridLine-1;
			}
		else{
			ptRightGridMS=ptMSX[nGridLine];			
			nRightIndex=nGridLine;
		}

		dRightDist=vecElX.dotProduct(ptRightMS-ptRightGridMS);
	}
	else{
		dRightDist=vecElX.dotProduct(ptRightMS-ptMSX[ptMSX.length()-1]);
		nRightIndex=ptMSX.length()-1;
	 }

	if(dRightDist>-dTolerance&&dRightDist<=0)
		dRightDist=0;	
		
	String sRightDist;	
	sRightDist.format(sFormat,dRightDist);
	//Creating text with offset from property
	Point3d ptRightPS=ptRightMS;
	ptRightPS.transformBy(ms2ps);
	
	if(nDisplOff){
		if(dRightDist>=0)
			dspl.draw("+"+sRightDist, ptRightPS+vecElXPS*(dAllOff+dROff)/dScale, _XW, _YW,1,1);
		else	
			dspl.draw(sRightDist, ptRightPS+vecElXPS*(dAllOff+dROff)/dScale, _XW, _YW,1,1);
	}
	
	//Getting wall height
	double dWallH;
	PLine plEl=el.plEnvelope();
	Point3d ptElVertex[]=plEl.vertexPoints(0);
	for(int i=0;i<ptElVertex.length()-1;i++){
		if((ptElVertex[i]-ptElVertex[i+1]).isParallelTo(csGr.vecZ())){
			dWallH=abs(csGr.vecZ().dotProduct(ptElVertex[i]-ptElVertex[i+1]));
			i=ptElVertex.length();
		}
	}			
	


	//Drawing FIRST gridline
	Point3d ptPSi=ptMSX[nLeftIndex];
	String sCoordinate=gr.coordinate(ptPSi,vecElX);//Coordinate name
	ptPSi.transformBy(ms2ps);
	ptPSi+=-_YW*dWallH*.2*dScale;
	Point3d ptPSiUP=ptPSi+_YW*dWallH*1.4*dScale;//Top point of FIRST gridline in PS
	//Realigning grip points
	Point3d ptMSX0PS=ptMSX[nLeftIndex];
	ptMSX0PS.transformBy(ms2ps);
	
	if(_PtG.length()<2){
		_PtG.append(ptPSi);
		_PtG.append(ptPSiUP);	
	}	
	// relocate grips	
	for(int i = 0; i < _PtG.length(); i++){
			_PtG[i] = _PtG[i] + _XW* _XW.dotProduct(ptMSX0PS-_PtG[i]) ;
	}		
	
	//Placing First line and symbol
	PLine plFirst(vx);
	plFirst.addVertex(_PtG[0]);
	plFirst.addVertex(_PtG[1]);
	if(nDisplSymb)
		dspl.draw(sCoordinate,_PtG[0]-_YW*dSymbolOff,_XW, _YW,0,0);
	if(nDisplGrid)
		dspl.draw(plFirst);

	//Placing every other lines and symbols
	for(int i=nLeftIndex+1;i<=nRightIndex;i++){
		ptPSi=ptMSX[i];
		//Drawing coordinate name
		Point3d ptCoorPS=ptPSi;//Reference point for drawing coordinate name
		ptCoorPS.transformBy(ms2ps);			
		ptCoorPS+= _YW* _YW.dotProduct((_PtG[0]-_YW*dSymbolOff)-ptCoorPS);//(realigned to _PtG[1])
		sCoordinate=gr.coordinate(ptPSi,vecElX);//Coordinate name
		if(nDisplSymb)
			dspl.draw(sCoordinate,ptCoorPS,_XW, _YW,0,0);
		//Drawing lines
		ptPSi+=-csGr.vecZ()*dWallH*.2;//Bottom point of gridline in PS
		ptPSiUP=ptPSi+csGr.vecZ()*dWallH*1.4;//Bottom point of gridline in PS
		ptPSi.transformBy(ms2ps);
		ptPSi+= _YW* _YW.dotProduct(_PtG[0]-ptPSi);//(realigned to _PtG[0])
		ptPSiUP.transformBy(ms2ps);			
		ptPSiUP+= _YW* _YW.dotProduct(_PtG[1]-ptPSiUP);//(realigned to _PtG[1])
		PLine plAxis(vx);
		plAxis.addVertex(ptPSi);
		plAxis.addVertex(ptPSiUP);
		if(nDisplGrid)
			dspl.draw(plAxis);	
	}

}	

#End
#BeginThumbnail








#End
