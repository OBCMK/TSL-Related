#Version 7
#BeginDescription
EN
   - creates a dovetail connection between two log walls
DE
   - erzeugt eine Schwalbenschwanzverbindung zwischen zwei Blockwänden

provided by hsbSystems gmbh

Version 1.2   24.02.2006   kr@hsb-cad.com: bugfix: only stretch on element constructed
Version 1.1   31.08.2005   th@hsbCAD.de: bugFixes
Version 1.0   09.08.2005   th@hsbCAD.de
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
Version 1.1 
	- orientation not dependent from iconside
	- multiple HH dovetail removed by intersection check
*/
// basics and props
	U(1,"mm");

	PropDouble dXWidth(0, U(50), T("Dove Width"));
	PropDouble dYOff(1, U(20), T("Dove Offset"));
	PropDouble dZDepth(2, U(25), T("Dove Depth"));
	//PropDouble dAlfa(4, U(3), T("Angle"));

	
	PropDouble dStartHeight(4,U(0), T("Start at Height"));
	PropDouble dEndHeight(5,U(0), T("End at Height") + " " + T("(0 = full height)"));	


	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		String sMsg = T("Select Element(s)")  + ", 2 " + T("more to select");
		while (_Element.length() < 2){
			PrEntity ssE(sMsg , ElementLog());
			if(ssE.go()==_kOk){
				_Element.append(ssE.elementSet());
				sMsg =  T("Select Element(s)") + ", " + (2 - _Element.length()) + " " + T("more to select");
			}
			/*if (_Element.length() >=2)
				break;*/
		}

		if (_Element.length() >= 2){
			if(_Element[0].coordSys().vecX().isParallelTo(_Element[1].coordSys().vecX())){
				reportMessage("\n" + T("Invalid Selection of Elements"));
				eraseInstance();
			}
		}
		else
			eraseInstance();			

		showDialog();

	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// find out if we can stretch the beams by updating tools
int nStretchBeam = _kStretchOnInsert;
if (_bOnElementConstructed) {
	nStretchBeam = _kStretchOnToolChange;
}


// declare standards
	if (_Element.length() < 2)
	 return;
	
	Element el[0];
	for (int i = 0; i < _Element.length(); i++)
		el.append(_Element[i]);

	PLine plOL[0];
	for (int i = 0; i < el.length(); i++){
		plOL.append(el[i].plOutlineWall());
	}
	
// define connection
	Point3d pt0[0];
	pt0.append(plOL[0].vertexPoints(TRUE));
	Point3d pt1[0];
	pt1.append(plOL[1].vertexPoints(TRUE));
	
// get common points of el0 on el1
	Point3d ptCom0[0];
	for(int i = 0; i < pt0.length(); i++){
		if(plOL[1].isOn(pt0[i])) ptCom0.append(pt0[i]);
	}
	int nNum0 = ptCom0.length();

// get common points of el1 on el0
	Point3d ptCom1[0];
	for(int i = 0; i < pt1.length(); i++){
		if(plOL[0].isOn(pt1[i])) ptCom1.append(pt1[i]);
	}
	int nNum1 = ptCom1.length();
	
// determine valid connection
	if (nNum0 == 2 || nNum1 == 2){
		if (nNum1 == 2){
			_Pt0.setToAverage(ptCom1);
			el.swap(0,1);
			plOL.swap(0,1);
		}
		else{
			_Pt0.setToAverage(ptCom0);
		}
	}
	else{
		reportMessage("\n" + T("Invalid Selection of Elements"));
		eraseInstance();
	}	
_Pt0.vis(3);
plOL[0].vis(1);
// declare standards from swapped elements
	CoordSys cs[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	double dElW[0];
	for (int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		ptOrg.append(cs[i].ptOrg());
		ptOrg[i].vis(i);
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		dElW.append(el[i].zone(0).dH());
	}

// assigning
	assignToElementGroup(el[0], TRUE,0,'Z');
	
		
// vectors of connection
	Vector3d vxC, vyC, vzC;
	Point3d ptMid;
	ptMid.setToAverage(plOL[0].vertexPoints(TRUE));
	ptMid = ptMid - vz[0] * vz[0].dotProduct(ptMid - _Pt0);
	vxC = _Pt0 - ptMid;
	vxC.normalize();
	vyC = vy[1];
	vzC = vxC.crossProduct(vyC);
	vxC.vis(_Pt0,1);
	vyC.vis(_Pt0,3);
	vzC.vis(_Pt0,150);	
		
	
// display
	Display dp(nColor);
	PLine pl(vy[0]);
	vx[1].vis(_Pt0,1);
	pl.addVertex(_Pt0 - vzC * 0.5 * dElW[0]);
	pl.addVertex(_Pt0 - vzC  * 0.5 * dXWidth);
	pl.addVertex(_Pt0 - vzC  * 0.7 * dXWidth + vxC * dZDepth);
	pl.addVertex(_Pt0 + vzC  * 0.7 * dXWidth + vxC * dZDepth);
	pl.addVertex(_Pt0 + vzC  * 0.5 * dXWidth);	
	pl.addVertex(_Pt0 + vzC  * 0.5 * dElW[0]);	
	dp.draw(pl);
		
// collect and sort beams
	Beam bmAll0[0], bmAll1[0];
	bmAll0 = el[0].beam();
	bmAll1 = el[1].beam();
	bmAll0 = vy[0].filterBeamsPerpendicularSort(bmAll0);
	bmAll1 = vy[1].filterBeamsPerpendicularSort(bmAll1);

	
// collect beams on intersection el0
	double dBodyLength = dEndHeight - dStartHeight;
	if (dEndHeight == 0 || dBodyLength <=0)
		dBodyLength  = U(30000);
	Body bdC(_Pt0 + vy[0] * dStartHeight, vx[0], vz[0], vy[0],U(10), dElW[0], dBodyLength, 0,0,1);
	//bdC.vis(6);

	
	Beam bm0[0], bm1[0];
	for (int i = 0; i < bmAll0.length(); i++){
		if (bdC.hasIntersection(bmAll0[i].envelopeBody())){
			bm0.append(bmAll0[i]);
		}		
	}

// collect beams on intersection el1	
	double dZMin, dZMax;
	for (int i = 0; i < bm0.length(); i++){
		if (i==0)
			dZMin = bm0[i].ptCen().Z() - 0.5 * bm0[i].dD(vy[0]);
		else if (i==bm0.length()-1)
			dZMax = bm0[i].ptCen().Z() + 0.5 * bm0[i].dD(vy[0]);
	}	
	double dBodyLength2 = dZMax-dZMin;
	if (dBodyLength2 <=0)
		dBodyLength2  = U(30000);
			
	Body bdC2(_Pt0 + vy[0] * dZMin, vx[0], vz[0], vy[0],U(10), dElW[0], dBodyLength2 , 0,0,1);
	//bdC2.vis(3);

	for (int i = 0; i < bmAll1.length(); i++){
		if (bdC2.hasIntersection(bmAll1[i].envelopeBody()) )
			bm1.append(bmAll1[i]);	
	}
	
// apply cut for all intersecting el0 beams which don't get a dove
	for (int i = 0; i < bmAll0.length(); i++)
		if (bdC.hasIntersection(bmAll0[i].envelopeBody()) &&
			!bdC2.hasIntersection(bmAll0[i].envelopeBody()) )
		bmAll0[i].addTool(Cut(_Pt0, vxC),nStretchBeam);
		
		
// vis what we found
	/*if (_bOnDebug){
		for (int i = 0; i < bm0.length(); i++)	
			bm0[i].realBody().vis(32);
		for (int i = 0; i < bm1.length(); i++)	
			bm1[i].realBody().vis(34);
	}*/


//collect centerpoints of each beam
	for (int i = 0; i < bm0.length(); i++)	{
		Point3d ptC, ptDv0, ptDv1;
		ptC=_Pt0;
		ptC.setZ(bm0[i].ptCen().Z());
		ptDv0 = ptC - vyC * 0.5 * bm0[i].dD(vyC);
		ptDv1 = ptC + vyC * 0.5 * bm0[i].dD(vyC);
		//	stretch
		bm0[i].addTool(Cut(ptC + vxC * dZDepth, vxC), nStretchBeam);	
		// Dovetail
		//ptDv0.vis(1);
		Dove dv0(ptDv1, vzC, vyC, vxC, dXWidth, bm0[i].dD(vyC) - dYOff, dZDepth, 0,_kMaleEnd);
		bm0[i].addTool(dv0);
		//ptDv1.vis(2);	
		Dove dv1(ptDv0, vzC, -vyC, vxC, dXWidth, bm0[i].dD(vyC) - dYOff, dZDepth, 0,_kMaleEnd);
		bm0[i].addTool(dv1);
			
		for (int j = 0; j < bm1.length(); j++)	{
			if (bm0[i].envelopeBody().hasIntersection(bm1[j].envelopeBody())){
				//bm1[j].ptCen().vis(4);
				double dDist0 = vy[1].dotProduct(ptDv0 - _Pt0);
				double dDist1 = vy[1].dotProduct(ptDv1 - _Pt0);
				double dDistU = vy[1].dotProduct((bm1[j].ptCen() - 0.5 * vy[1] * bm1[j].dD(vy[1])) - _Pt0);
				double dDistO = vy[1].dotProduct((bm1[j].ptCen() + 0.5 * vy[1] * bm1[j].dD(vy[1])) - _Pt0);
				// female dove for last log
				if (j==bm1.length()-1 &&
					dDist1 > dDistU && dDist1 < dDistO){
					dv1.setEndType(_kFemaleSide);
					bm1[j].addTool(dv1);
				}
				// female dove for first log if startheight > 0
				else if (j == 0 && dStartHeight > _Pt0.Z()
					){
					dv0.setEndType(_kFemaleSide);
					bm1[j].addTool(dv0);
				}			
				else if (dDist0 > dDistU && dDist0 < dDistO){
					Point3d ptC2=_Pt0;
					ptC2.setZ(bm1[j].ptCen().Z());
					Point3d ptDv2 = ptC2 - vyC * 0.5 * bm1[j].dD(vyC);
					Dove dv2(ptDv2, vzC, -vyC, vxC, dXWidth, bm1[j].dD(vyC)*2, dZDepth, 0,_kFemaleSide);
					bm1[j].addTool(dv2);
				}
			}
		}
	}






#End
#BeginThumbnail

#End
