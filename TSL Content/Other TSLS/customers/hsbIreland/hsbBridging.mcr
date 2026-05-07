#Version 7
#BeginDescription
Version 1.10   06.04.2006   mk@hsb-cad.com
   -Ladder Spacing value added to opm
Version 1.9   15.12.2005   hs@hsbcad.de
   -reportNotice and eraseInstance if false mode for beam selection
Version 1.8   12.12.2005   hs@hsbcad.de
   -stretch bridges to direct neighbour beams when selection ladder
Version 1.7   06.12.2005   hs@hsbcad.de
   -set Color and HsbId of Bridgung
Version 1.6   02.12.2005   hs@hsbcad.de
   -Ladder-Option functions for more elements optimized
   -Visualization of line for option 'two beams' optimized
Version 1.5   01.12.2005   hs@hsbcad.de
   -Ladder-Option functions for more elements
Version 1.4   25.11.2005   hs@hsbcad.de
   -creation of bridges over more elements
Version 1.3   17.112005   hs@hsbcad.de
   -in the option BRIDGES you can just do the bridging rectangular to the joists of the element
Version 1.2   16.11.2005   hs@hsbcad.de
   -adjustments in assigning to group
Version 1.1   15.11.2005   hs@hsbcad.de
   -some improvements in the section //two beams
   -adjustments in the height-level of beams
Version 1.0   14.11.2005   hs@hsbcad.de
   -inserts bridging either between two beams(ladder) or between two points(bridging)







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
//setExecutionLoops(2);
//Props
U(1, "mm");

String sArNY[] = {T("No"), T("Yes")};
PropString sAssign (0, sArNY, T("Assign bridges to layer"));
int nAssign = sArNY.find(sAssign);

String sArMode[] = {T("Ladder"), T("Bridges")};
PropString sMode (1, sArMode, T("Mode"));
int nMode = sArMode.find(sMode);

PropDouble dWidth (0, U(80), T("Width"));
PropDouble dHeight (1, U(200), T("Height"));
PropDouble dSpace(2, U(600), T("Spacing"));
//PropInt nQuan (0, 1, T("Quantaty"));

String sArMat[] = {T("White"),T("Treated"),T("Kerto"), T("Softwood")};
PropString sMat (2, sArMat, T("Material"));

PropString sDimStyle (3, _DimStyles, T("Dimstyle"));
PropInt nColor (0,171,T("Color"));

//get data
if (_bOnInsert){
	
	_Pt0 = getPoint(T("Select first point"));

  	Point3d ptLast = _Pt0;
   PrPoint ssP2("\nSelect second piont",ptLast); 
   if (ssP2.go()==_kOk && !_Map.hasInt("One Time")) { // do the actual query
      ptLast = ssP2.value(); // retrieve the selected point
      _PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
		_Map.setInt("One Time", 1);
    }

	_PtG.setLength(1);
	
	if ((_Pt0-_PtG[0]).length() < U(0.000001)){
		reportMessage(T("Two points are on the same spot"));
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("Select elements"), Element());
  	if (ssE.go()==_kOk) {
		Entity ents[0]; 
		ents = ssE.set();
		for (int i=0; i<ents.length(); i++)
			if (ents[i].bIsValid() && ents[i].typeName() == "Hsb_DbElement") 	
				_Element.append( (Element)ents[i]);
	}
	
	//_Element.setLength(1);
	
	if (_Element.length() < 1){
		PrEntity ssE1(T("Select two beams"), Beam());
		if (ssE1.go() && _Beam.length()<3){
			Entity ents[0];
			ents = ssE1.set();
			for (int i=0; i<ents.length(); i++)
				_Beam.append((Beam)ents[i]);
		}
		if (_Beam.length() < 2){
			reportMessage(T("\nNo Element or two beams choosen"));
			eraseInstance(); 
			return;
		} 
	}
	
	_Beam.setLength(2);
	
	showDialog();
	
	return;
}// end boninsert

Point3d ptLineMid;
Body bdLine;
Line lnLine;
double dLineLength;
Vector3d vLine;
Point3d pt0, pt1;

if (_Element.length() > 0){
	CoordSys cs = _Element0.coordSys();
	Point3d ptOrg = cs.ptOrg();
	Vector3d vx = cs.vecX().normal();
   Vector3d vy = cs.vecY().normal();
   Vector3d vz = cs.vecZ().normal();

	//projection of Line on Elementplane
	Plane pnElement (ptOrg - dHeight/2 * vz, vz);
	//Point3d ptTest = ptOrg - dWidth/2 * vz; ptTest.vis(3);
	_Pt0.vis();
	_PtG[0].vis(1);
	Line lnpt0 (_Pt0, vz);
	Line lnpt1 (_PtG[0], vz);
	pt0 = lnpt0.intersect(pnElement, U(0)); pt0.vis(2);
	pt1 = lnpt1.intersect(pnElement, U(0)); pt1.vis(2);
	vLine = pt1 - pt0;
	dLineLength = vLine.length();
	
	//set pt1 rectangular to beams
	if (nMode){
		pt1 = pt0 + vLine.dotProduct(vx) * vx;
		vLine = pt1 - pt0;
		dLineLength = vLine.length();
		_PtG[0] = pt1;
		pt0 = pt1 - vLine.dotProduct(vx) * vx;
		vLine = pt1 - pt0;
		dLineLength = vLine.length();
		_Pt0 = pt0;
	}
	else{
		pt1 = pt0 + vLine.dotProduct(vy) * vy;
		vLine = pt1 - pt0;
		dLineLength = vLine.length();
		_PtG[0] = pt1;
		pt0 = pt1 - vLine.dotProduct(vy) * vy;
		vLine = pt1 - pt0;
		dLineLength = vLine.length();
		_Pt0 = pt0;
	}
	
	vLine = vLine.normal(); vLine.vis(pt0, 1);
	Line lnLine1 (pt0, vLine);	
	lnLine = lnLine1;

	//intersection body
	if (dLineLength > 0){
		ptLineMid = pt0 + dLineLength/2 * vLine; ptLineMid.vis(1);
		Body bdLine1 (ptLineMid, vLine, vLine.crossProduct(vz), vz, dLineLength, U(2), U(1000), 0, 0, 0);
		bdLine = bdLine1;
	}
	else{
		reportNotice(T("\n false mode for beam selection"));
		eraseInstance();
	}
}



//Element
for (int t = 0; t < _Element.length(); t++){

	if (!_Element[t].bIsValid())
		eraseInstance();	

	Element el = _Element[t];

   CoordSys cs = el.coordSys();
   Point3d ptOrg = cs.ptOrg(); 
   Vector3d vx = cs.vecX().normal(); vx.vis(ptOrg, 1);
   Vector3d vy = cs.vecY().normal(); vy.vis(ptOrg, 3);
   Vector3d vz = cs.vecZ().normal(); vz.vis(ptOrg, 150);

	sMode.setReadOnly(TRUE);

	//Display
	Display dp(nColor);

	//get relevant beams	
	Beam bm[] = el.beam();
	Beam bmInter[] = bdLine.filterGenBeamsIntersect(bm);
	Beam bmIntersect[] = vx.filterBeamsPerpendicularSort(bmInter);
	
		
	//Bridging
	if (nMode){
		
		if (bmIntersect.length() < 1){
			reportNotice(T("\n No beams between points"));
			eraseInstance();
			return;
		}
		
		//find points for inserting beams
		Point3d ptbmCen[0];
		for (int i = 0; i < bmIntersect.length(); i++)
			ptbmCen.append(bmIntersect[i].ptCen());
		Line lnptbmCen (ptbmCen[0], vx);
		ptbmCen = lnptbmCen.orderPoints(ptbmCen);
		for (int i = 0; i < bmIntersect.length(); i++)
			ptbmCen[i].vis(3);
		Point3d ptbmBridges[0];
		for (int i = 1; i < bmIntersect.length(); i++){
			Vector3d vDir (ptbmCen[i] - ptbmCen[i - 1]);
			double dDir = vDir.length();
			vDir = vDir.normal();
			if ((ptbmCen[i - 1] - ptbmCen[i]).length() > bmIntersect[i - 1].dD(vx)/2 + bmIntersect[i].dD(vx)/2 + U(10))	
				ptbmBridges.append(ptbmCen[i - 1] + dDir/2 * vDir); ptbmBridges[i - 1].vis(1);
		}

		Point3d ptBm[0];
		for (int i = 0; i < ptbmBridges.length(); i++){
			Plane pnIntersect (ptbmBridges[i], vx);
			ptBm.append(lnLine.intersect(pnIntersect, U(0)));
		}
		for (int i = 0; i < ptBm.length(); i++)
 			ptBm[i].vis(150);
		
		//create Beams

		Beam bmBridges[0];
		
		Map map;

		if (!_Map.hasInt("bOnCreate"+t)){
			for (int i = 0; i < ptBm.length(); i++){
				Beam bmBridges1;					
				bmBridges1.dbCreate(ptBm[i], vLine, vy, vz, U(10), dWidth, dHeight, 0, 0, 0);
				//reportNotice("habe Balken 1 erzeugen");
				bmBridges1.stretchDynamicTo(bmIntersect[i]); 
				bmBridges1.stretchDynamicTo(bmIntersect[i + 1]);
				//bmBridges.append(bmBridges1);
				_Map.setEntity("Beam"+i+t, bmBridges1);
			}
			_Map.setInt("bOnCreate"+t, 1);
		}
		
		for (int i = 0; i < ptBm.length(); i++){
			Entity ent;
			ent = _Map.getEntity("Beam"+i+t);
			bmBridges.append((Beam)ent);		
			bmBridges[bmBridges.length() - 1].setD(vz, dHeight);
			bmBridges[bmBridges.length() - 1].setD(vy, dWidth);
			bmBridges[i].setMaterial(sMat);
			bmBridges[i].setColor(55);
			bmBridges[i].setHsbId(53335);
			Vector3d vecDir = pt1 - bmBridges[i].ptCen();
			vecDir.normal();
			Vector3d v1 = pt0 - bmBridges[i].ptCen();
			v1.normal();
			Vector3d v2 = pt1 - bmBridges[i].ptCen();
			v2.normal();
			bmBridges[i].setPtCtrl(pt0, v1);
			bmBridges[i].setPtCtrl(pt1, v2);
		}	
		
		//assigning to Group or element
		Group gr[] = el.groups();
		String sGr;
		String sGr1;	
		if (nAssign){
			for (int i = 0; i < bmBridges.length(); i++)
				bmBridges[i].assignToElementGroup(el, TRUE, 0, 'Z');
		}
		else{
					//reportNotice(T("\n group "));
			sGr = gr[0].namePart(0);
			sGr1 = gr[0].namePart(1);
			Group gr1(sGr+"\\"+sGr1);
			for (int i = 0; i < bmBridges.length(); i++)
				gr1.addEntity(bmBridges[i], TRUE);
		}		
			
	}
			
	//Ladder
	if (!nMode){
		
		//get outline from element and sort points in horizontal and vertical direction
		PLine plEl = el.plEnvelope();
		Line lnElvy (_Pt0, vy);
		Line lnElvx (_Pt0, vx);
		Point3d ptEl[] = plEl.vertexPoints(TRUE);
		Point3d ptElvy[] = lnElvy.orderPoints(ptEl);
		Point3d ptElvx[] = lnElvx.orderPoints(ptEl);
		Point3d ptEl1vy, ptEl2vy;
		ptEl1vy = ptElvy[0]; ptEl1vy.vis(2);
		ptEl2vy = ptElvy[ptElvy.length() - 1]; ptEl2vy.vis(2);
		Point3d ptEl1vx, ptEl2vx;
		ptEl1vx = ptElvx[0]; ptEl1vx.vis(3);
		ptEl2vx = ptElvx[ptElvx.length() - 1]; ptEl2vx.vis(3);
		
		double d1=(pt0 - ptEl1vy).dotProduct(vy);
		double d2=(pt0 - ptEl1vx).dotProduct(vx);
		double d3=(pt1 - ptEl1vy).dotProduct(vy);
		double d4= (pt1 - ptEl1vx).dotProduct(vx);
		double d11=(pt0 - ptEl2vy).dotProduct(-vy);
		double d21=(pt0 - ptEl2vx).dotProduct(-vx);
		double d31=(pt1 - ptEl2vy).dotProduct(-vy);
		double d41=(pt1 - ptEl2vx).dotProduct(-vx);
		
		if ((pt0 - ptEl1vy).dotProduct(vy) < 0 || (pt0 - ptEl2vy).dotProduct(-vy) < 0 || 
			 (pt0 - ptEl1vx).dotProduct(vx) < 0 || (pt0 - ptEl2vx).dotProduct(-vx) < 0 || 
			(pt1 - ptEl1vy).dotProduct(vy) < 0 || (pt1 - ptEl2vy).dotProduct(-vy) < 0 || 
			 (pt1 - ptEl1vx).dotProduct(vx) < 0 || (pt1 - ptEl2vx).dotProduct(-vx) < 0){
			reportMessage(T("\nYou select wrong element"));
			break;
		}
		
		Beam bmParallel[] = vx.filterBeamsPerpendicularSort(_Element[t].beam());
		
		Beam bm0, bm1;
			
		//find points of neighbour-beams
		Point3d ptbmCen[0];
		double dLength00 = U(20000);
		double dLength11 = U(20000);
		int nNum0;
		int nNum1;
		for (int i = 0; i < bmParallel.length(); i++){
			ptbmCen.append(bmParallel[i].ptCen());
			ptbmCen[i].vis(1);
			double dLength2 = (ptLineMid - ptbmCen[i]).dotProduct(vx);	
			if ((ptLineMid - ptbmCen[i]).dotProduct(vx) < 0){
				if(-dLength2 < dLength00){
					dLength00 = dLength2;
					nNum0 = i;
				}	
			}
			if ((ptLineMid - ptbmCen[i]).dotProduct(vx) > 0){
				if(dLength2 < dLength11){
					dLength11 = dLength2;
					nNum1 = i;
				}	
			}			
		}
		bm0 = bmParallel[nNum0]; bm0.ptCen().vis(150);
		bm1 = bmParallel[nNum1]; bm1.ptCen().vis(150);
		
		//get points of beam
		Point3d ptCen0, ptCen1, pt00, pt01, pt10, pt11;
		ptCen0 = bm0.ptCen(); ptCen0.vis(2);
		ptCen1 = bm1.ptCen(); ptCen1.vis(2);
		
		Plane pnbm0 (bm0.ptCen(), vx);
		Plane pnbm1 (bm1.ptCen(), vx);
		Line ln0 (pt0, vx);
		Line ln1 (pt1, vx);
		pt00 = ln0.intersect(pnbm0, U(0));
		pt01 = ln1.intersect(pnbm0, U(0));
		pt10 = ln0.intersect(pnbm1, U(0));
		pt11 = ln1.intersect(pnbm1, U(0));
		
		double dLength0;
		dLength0 = (pt00 - pt01).length();
		
		Vector3d vy1 = vy;
		if (vy.dotProduct(vLine) > 0)
			vy1 = -vy;
	
		//amounts of spacing
		double dSpacing = U(dSpace);
		double dHeightbm0 = bm0.dD(vz);
		int nNum = ((dLength0 - 2 * dHeight)/dSpacing) + 1;
		Vector3d vDir = (ptCen0 - ptCen1);
		double dvDir = vDir.dotProduct(vx);
		Point3d ptFirst, ptBmFirst, ptLast, ptBmLast, ptBetween[0], ptBm[0], ptBmAll[0];
		ptFirst = pt00 - dWidth/2 * vy1; ptFirst.vis(1);
		ptBmFirst = ptFirst - dvDir/2 * vx; ptBmFirst.vis(150);
		ptBmAll.append(ptBmFirst);
		for (int i = 1; i < nNum; i++)
			ptBetween.append(ptFirst - i * dSpacing * vy1);
		for (int i = 0; i < ptBetween.length(); i++){
			ptBetween[i].vis(3);
			ptBm.append(ptBetween[i] - dvDir/2 * vx);
			//ptBm[i].vis(150);
			ptBmAll.append(ptBm[i]);
		}
		ptLast = pt01 + dWidth/2 * vy1; ptLast.vis(1);
		ptBmLast = ptLast - dvDir/2 * vx; ptBmLast.vis(150);
		ptBmAll.append(ptBmLast);
		for (int i = 0; i < ptBmAll.length(); i++)
			ptBmAll[i].vis(2);
		
		//create Beams
		Beam bmBridges[0];
		bmBridges.setLength(0);
	
		if (!_Map.hasInt("bOnCreate"+t)){
			for (int i = 0; i < ptBmAll.length(); i++){
				Beam bmBridges1;
				bmBridges1.dbCreate(ptBmAll[i], vx, vy, vz, U(10), dWidth, dHeight, 0, 0, 0);
				
				//find points of neighbour-beams
				Body bdLine2 (ptBmAll[i], vx, vy, vz, U(30000), U(2), U(1000), 0, 0, 0);
				//dp.draw(bdLine2);
				Beam bmInter2[] = bdLine2.filterGenBeamsIntersect(bmParallel);
				Beam bm0, bm1;
			
				Point3d ptbmCen[0];
				double dLength00 = U(20000);
				double dLength11 = U(20000);
				int nNum0;
				int nNum1;
				for (int g = 0; g < bmInter2.length(); g++){
					ptbmCen.append(bmInter2[g].ptCen());
					ptbmCen[g].vis(2);
					double dLength2 = (ptBmAll[i] - ptbmCen[g]).dotProduct(vx);	
					if ((ptBmAll[i] - ptbmCen[g]).dotProduct(vx) < 0){
						if(-dLength2 < dLength00){
							dLength00 = dLength2;
							nNum0 = g;
						}	
					}
					if ((ptBmAll[i] - ptbmCen[g]).dotProduct(vx) > 0){
						if(dLength2 < dLength11){
							dLength11 = dLength2;
							nNum1 = g;
						}	
					}			
				}
				bm0 = bmInter2[nNum0]; bm0.ptCen().vis(150);
				bm1 = bmInter2[nNum1]; bm1.ptCen().vis(150);
				
				bmBridges1.stretchDynamicTo(bm0); 
				bmBridges1.stretchDynamicTo(bm1);
				_Map.setEntity("Beam"+i+t, bmBridges1);
			}
		}
		_Map.setInt("bOnCreate"+t, 1);

		for (int i = 0; i < ptBmAll.length(); i++){
			Entity ent;
			ent = _Map.getEntity("Beam"+i+t);
			bmBridges.append((Beam)ent);
			bmBridges[bmBridges.length() - 1].setD(vz, dHeight);
			bmBridges[bmBridges.length() - 1].setD(vy, dWidth);
			bmBridges[i].setMaterial(sMat);
			bmBridges[i].setColor(55);
			bmBridges[i].setHsbId(53335);
			//bmBridges[i].setPtCtrl(ptBmAll[i] + bmBridges[i].dL()/2 * bmBridges[i].vecX(), vLine);
		}	
		
		//assigning to group or element
		//find out if beams are in element
		
		Group gr[] = el.groups();
		String sGr;
		String sGr1;	
		sGr = gr[0].namePart(0);
		sGr1 = gr[0].namePart(1);
		Group gr1(sGr+"\\"+sGr1);
		
		for (int g = 0; g < bmBridges.length(); g++){
			if ((bmBridges[g].ptCen() - ptEl1vy).dotProduct(vy) > 0 && (bmBridges[g].ptCen() - ptEl2vy).dotProduct(-vy) > 0){
				bmBridges[g].ptCen().vis(1);
				if (nAssign){
					bmBridges[g].assignToElementGroup(el, TRUE, 0, 'Z');
				}
				else{
					gr1.addEntity(bmBridges[g], TRUE);
				}
			}				
		}	

	}
	
	//Display
	PLine pl (pt0, pt1);
	dp.draw(pl);
	dp.draw(T("Bridging"), ptLineMid, vx, vy, 1, 1, _kDeviceX );
	
	//Assign
	//assignToElementGroup(el, TRUE, 0, 'Z');
}

//two beams
if (_Element.length() < 1){
	
	//get beams
	Beam bm0, bm1;
	bm0 = _Beam0;
	bm1 = _Beam1;
	
	//CoordSys
	CoordSys cs1;
	Vector3d vx, vy, vz, vLine;
	vx = bm0.vecX().normal(); vx.vis(bm0.ptCen(), 1);
	vz = _ZW; vz.vis(bm0.ptCen(), 150);
	vy = vx.crossProduct(vz).normal(); vy.vis(bm0.ptCen(), 3);
	vLine = (_PtG[0] - _Pt0).normal();
	
	Plane pn1 (bm0.ptCen() + (bm0.dD(vz)/2 - dHeight/2) * vz, vz);
	Line ln2 (_Pt0, vz);
	Line ln3 (_PtG[0], vz);
	Point3d pt0 = ln2.intersect(pn1, U(0)); pt0.vis(2);
	Point3d pt1 = ln3.intersect(pn1, U(0)); pt1.vis(2);
	
	Vector3d vLine1 = pt1 - pt0;
	double dLineLength = vLine1.length();
	
	Point3d ptLineMid = pt0 + dLineLength/2 * vLine1.normal(); ptLineMid.vis(1);
	
	//get points of beam
	Point3d ptCen0, ptCen1, pt00, pt01, pt10, pt11;
	ptCen0 = bm0.ptCen(); ptCen0.vis(1);
	ptCen1 = bm1.ptCen(); ptCen1.vis(1);
	
	Plane pnbm0 (bm0.ptCen(), vy);
	Plane pnbm1 (bm1.ptCen(), vy);
	Line ln0 (pt0, vy);
	Line ln1 (pt1, vy);
	pt00 = ln0.intersect(pnbm0, U(0));
	pt01 = ln1.intersect(pnbm0, U(0));
	pt10 = ln0.intersect(pnbm1, U(0));
	pt11 = ln1.intersect(pnbm1, U(0));
		
	double dLength0;
	dLength0 = (pt00 - pt01).length();
		
	Vector3d vx1 = vx;
	if (vx.dotProduct(vLine) > 0)
		vx1 = -vx;
	
	//amounts of spacing
	double dSpacing = U(dSpace);
	int nNum = ((dLength0 - 2 * dHeight)/dSpacing) + 1;
	Vector3d vDir (pt00 - pt10);
	if (vy.dotProduct(vDir) < 0)
		vy = -vy;
	Point3d ptFirst, ptBmFirst, ptLast, ptBmLast, ptBetween[0], ptBm[0], ptBmAll[0];
	ptFirst = pt00 - dWidth/2 * vx1; ptFirst.vis(1);
	ptBmFirst = ptFirst - vDir.length()/2 * vy; //ptBmFirst.vis(150);
	ptBmAll.append(ptBmFirst);
	for (int i = 1; i < nNum; i++)
		ptBetween.append(ptFirst - i * dSpacing * vx1);
	for (int i = 0; i < ptBetween.length(); i++){
		ptBetween[i].vis(1);
		ptBm.append(ptBetween[i] - vDir.length()/2 * vy);
		//ptBm[i].vis(150);
		ptBmAll.append(ptBm[i]);
	}
	ptLast = pt01 + dWidth/2 * vx1; ptLast.vis(1);
	ptBmLast = ptLast - vDir.length()/2 * vy; //ptBmLast.vis(150);
	ptBmAll.append(ptBmLast);
	for (int i = 0; i < ptBmAll.length(); i++)
		ptBmAll[i].vis(150);
	
	//create Beams
	Beam bmBridges[0];
	bmBridges.setLength(0);
	
	if (!_Map.hasInt("bOnCreate")){
			for (int i = 0; i < ptBmAll.length(); i++){
				Beam bmBridges1;
				bmBridges1.dbCreate(ptBmAll[i], vy, vx, vz, U(10), dWidth, dHeight, 0, 0, 0);
				bmBridges1.stretchDynamicTo(bm0); 
				bmBridges1.stretchDynamicTo(bm1);
				_Map.setEntity("Beam"+i, bmBridges1);
			}
		}
		_Map.setInt("bOnCreate", 1);

		for (int i = 0; i < ptBmAll.length(); i++){
			Entity ent;
			ent = _Map.getEntity("Beam"+i);
			bmBridges.append((Beam)ent);
			bmBridges[bmBridges.length() - 1].setD(vz, dHeight);
			bmBridges[bmBridges.length() - 1].setD(vx, dWidth);
			bmBridges[i].setMaterial(sMat);
			bmBridges[i].setColor(55);
			bmBridges[i].setHsbId(53335);
			CoordSys csNew(ptBmAll[i],vy,vx,vz);
  			bmBridges[i].setCoordSys(csNew);
		}
		
		//assigning to Group or element
		Group gr[] = _Element0.groups();
		String sGr;	
		
		if (nAssign){
			//_ThisInst.assignToElementGroup(_Element0, TRUE, 0, 'Z');
			Group grLoose (T("Loose"), T("Loose Elements"), T("Loose Beams"));
			Group grLooseBeams (T("Loose Beams"));
			for (int i = 0; i < bmBridges.length(); i++)
				grLooseBeams.addEntity(bmBridges[i]);
		}
		
		Display dp (nColor);
		if (bmBridges.length() > 0){
			PLine pl (bmBridges[0].ptCen(), bmBridges[bmBridges.length() - 1].ptCen());
			Point3d ptDraw = bmBridges[0].ptCen() + (bmBridges[bmBridges.length() - 1].ptCen() - bmBridges[0].ptCen()).length()/2 * (bmBridges[bmBridges.length() - 1].ptCen() - bmBridges[0].ptCen()).normal(); 
			dp.draw(pl);	
			dp.draw(T("Bridging"), ptDraw, vx, vy, 1, 1, _kDeviceX );
		}
}

for (int t = 0; t < _Element.length(); t++){
	
	Element el = _Element[t];
	
	if (_bOnDebug){
		Display dpDebug(-1);
		Beam bmDebug[] = el.beam();
		//bmDebug.append(el.beam());
		Sheet shDebug[0];
		shDebug = el.sheet(1);

		dpDebug.color(40);
		for (int i = 0; i < shDebug .length(); i++){
			Body bdDebug = shDebug [i].realBody();
			dpDebug.draw(bdDebug);
		}

		dpDebug.color(32);	
		for (int i = 0; i < bmDebug.length(); i++) {
			Body bdDebug = bmDebug[i].realBody();
			dpDebug.draw(bdDebug);
		}
	}	
}
	











#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`'P`>`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`Z3[P^@_D*;%';[_P`P?[[?6I6Q3W)XTW)'A0>03Q[M4-V;^?Y(
M!=K(9N"H)..,9&&I73M_75`5:U$%`!0`4`%`!0`4`%`!0`4`%`#YO]<_^\:4
M=D`RF`4`%`!0`4`%`!0`4`%`!0`4`/B_UJ?[PI2V8UN,IB"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!T
MGWA]!_(4V*.WW_F#_?;ZU*V*>Y+&?W>Y\;`<#@9]?0_Y[BH>]E_7X@*Q#1LT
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
8`H`*`"@`H`*`"@`H`*`"@`H`*`"@`/_9
`







#End
