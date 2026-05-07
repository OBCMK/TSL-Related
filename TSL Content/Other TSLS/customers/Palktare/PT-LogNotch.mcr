#Version 7
#BeginDescription
Version 1.0   07.06.2005   th@hsbCAD.de
   - creates lognotches between two log walls
   - first and last notch optional closed
   - use start and end height to determine range of notching

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

//	
	String sArShoulderType[]={T("Forward"),T("Centered"),T("Backward")};
	int nArShoulderType[]={_kForward, _kCentered, _kBackward};
	PropString sShoulderType(1,sArShoulderType, T("|Shoulder type|"));
	int nShoulderType = nArShoulderType[sArShoulderType.find(sShoulderType,0)];
	Vector3d vecOffset(0,0,0);
	
	//String sArType[]={T("Bottom closed"),T("Standard"),T("Top Closed"), T("Bottom and Top Closed")};
	//PropString sType(4,sArType,T("Type"),1);
	//int nType = sArType.find(sType);

	double dWidthInterior,dWidthSide;// (0,U(100), T("Width Interior"));
	PropDouble dDepthTop(0,U(30), T("Depth Top"));
	PropDouble dDepthBottom(1,U(40), T("Depth Bottom"));
	//PropDouble dWidthSide(3, U(120), T("Width Side"));
	PropDouble dDepthHouse(2,U(20), T("Depth House"));

	PropDouble dStart(3,0, T("Start Height") + " " + T("(0 = default)"));
	PropDouble dEnd(4,0, T("End Height") + " " + T("(0 = default)"));

	String sArNY[] = {T("No"), T("Yes")};
	PropString sFirstLogNotch(2, sArNY, T("First log no bottom mill"));
	PropString sLastLogNotch(3, sArNY, T("Last log no top mill"));
	int nFirstLogNotch = sArNY.find(sFirstLogNotch);
	int nLastLogNotch = sArNY.find(sLastLogNotch);
		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		//sType.setReadOnly(TRUE);
		
		
		String sMsg = T("Select Element(s)")  + ", 2 " + T("more to select");
		while (_Element.length() < 2){
			PrEntity ssE(sMsg , ElementLog());
			if(ssE.go()==_kOk){
				_Element.append(ssE.elementSet());
				sMsg =  T("Select Element(s)") + ", " + (2 - _Element.length()) + " " + T("more to select");
			}
			else
				break;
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

// clone mode	
   int bClone;
	if (_Map.hasInt("nIsClone"))
		bClone = TRUE;
	
// declare standards

	if (_Element.length() < 2)
	 return;
	
	ElementLog el[0];
	for (int i = 0; i < _Element.length(); i++){
		Element elTmp = _Element[i];
		el.append((ElementLog)elTmp);
	}
	CoordSys cs[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	double dElW[0];
	for (int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		ptOrg.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		dElW.append(el[i].zone(0).dH());
	}
	
	
	_Pt0 = Line(ptOrg[0] - vz[0] * 0.5 * dElW[0], 
	vx[0]).intersect(Plane(ptOrg[1], vz[1]),-0.5 * dElW[1]);
	
	dWidthInterior = el[0].zone(0).dH() - 2 * dDepthHouse;
	dWidthSide = el[0].zone(0).dH() - dDepthHouse;
	if (nShoulderType == _kCentered){
		dWidthSide = el[0].zone(0).dH();
		dWidthInterior = el[0].zone(0).dH();
	}
// draw plan shape
	double dMyWidth = dWidthInterior;

	Vector3d vxTrans(0.5 * vx[0] * (dWidthSide - dWidthInterior));
	if (nShoulderType == 0){
		dMyWidth = dWidthSide ;
		vxTrans = 2 * vxTrans;
	}
	Point3d ptPlan[0];
	if (nShoulderType != 0){
		ptPlan.append(_Pt0 + vz[0] * (0.5 * dElW[0] - dDepthHouse) - nShoulderType * vx[0] * 0.5 * dMyWidth);
		ptPlan.append(ptPlan[0] - nShoulderType * vx[0] * dDepthHouse);	
		ptPlan.append(ptPlan[1] + vz[0] * dDepthHouse);	
		ptPlan.append(ptPlan[2] + nShoulderType * vx[0] * (dElW[1] - dDepthHouse));	
		ptPlan.append(ptPlan[3] - vz[0] * (dElW[0] - dDepthHouse));
		ptPlan.append(ptPlan[4] + nShoulderType * vx[0] * dDepthHouse);	
		ptPlan.append(ptPlan[5] - vz[0] * dDepthHouse);	
		ptPlan.append(ptPlan[6] - nShoulderType * vx[0] * (dElW[1] - dDepthHouse));					
	}
	else{
		ptPlan.append(_Pt0 + vz[0] * (0.5 * dElW[0] - dDepthHouse) - vx[0] * 0.5 * dMyWidth);
		ptPlan.append(ptPlan[0] + vz[0] * dDepthHouse);	
		ptPlan.append(ptPlan[1] + vx[0] * dElW[1]);			
		ptPlan.append(ptPlan[2] - vz[0] * dDepthHouse);			
	}	
	PLine plPlan(vy[0]);		 	 			
	for (int i = 0; i < ptPlan.length(); i++){
		ptPlan[i].vis(i);
		plPlan.addVertex(ptPlan[i]);
	}
	plPlan.close();

	
// draw symbol
	Display dpPlan(nColor);
	int nDrawFilled = 0;
	if (bClone)
		nDrawFilled = _kDrawFilled;
	//PLine plCirc;
	//plCirc.createCircle(_Pt0, _ZW, 0.25 * dElW[0]);
	dpPlan.draw(PlaneProfile(plPlan),nDrawFilled);	
	if (nShoulderType == 0){
		CoordSys csMirr;
		csMirr.setToMirroring(Line(_Pt0, vx[0]));	
		plPlan.transformBy(csMirr);
		dpPlan.draw(PlaneProfile(plPlan),nDrawFilled);				
	}
		
	
	
// collect beams
	Beam bmAll0[0], bmAll1[0], bm0[0], bm1[0];
	bmAll0 = el[0].beam();
	bmAll1 = el[1].beam();
	bmAll0 = vy[0].filterBeamsPerpendicularSort(bmAll0);
	bmAll1 = vy[1].filterBeamsPerpendicularSort(bmAll1);	

// filter beams at intersection
	Body bd, bd1;
	for (int i = 0; i < bmAll0.length(); i++)
		bd.addPart(bmAll0[i].envelopeBody());
	for (int i = 0; i < bmAll1.length(); i++)
		bd1.addPart(bmAll1[i].envelopeBody());
	bd.intersectWith(bd1);
	if (dStart != 0){
		Cut ct(ptOrg[0] + vy[0] * dStart, -vy[0]);
		bd.addTool(ct,_kStretchOnToolChange);
	}
	if (dEnd != 0){
		Cut ct(ptOrg[0] + vy[0] * dEnd, vy[0]);
		bd.addTool(ct,_kStretchOnToolChange);
	}	
	
	bd.vis(2);
	bm0 = bd.filterGenBeamsIntersect(bmAll0);
	bm1 = bd.filterGenBeamsIntersect(bmAll1);	

// stop if no beams
	if (bm0.length() < 1 || bm1.length() < 1)
		return;
			
// get min and max Z of element
	double dMinZ[2], dMaxZ[2];
	double dHBottomBm[2],dHTopBm[2];
	
	Point3d ptExtr[] = bm0[0].realBody().extremeVertices(vy[0]);
	dMinZ[0] = ptExtr[0].Z();	
	dHBottomBm[0] = vy[0].dotProduct(ptExtr[1] - ptExtr[0]);		
		
	ptExtr = bm0[bm0.length() -1].realBody().extremeVertices(vy[0]);		
	dMaxZ[0] = ptExtr[1].Z();	
	dHTopBm[0] = vy[0].dotProduct(ptExtr[1] - ptExtr[0]);		
	
	ptExtr = bm1[0].realBody().extremeVertices(vy[1]);
	dMinZ[1] = ptExtr[0].Z();
	dHBottomBm[1] = vy[1].dotProduct(ptExtr[1] - ptExtr[0]);		
		
	ptExtr = bm1[bm1.length() -1].realBody().extremeVertices(vy[1]);					
	dMaxZ[1] = ptExtr[1].Z();
	dHTopBm[1] = vy[1].dotProduct(ptExtr[1] - ptExtr[0]);				
	
	
// get indices of element with lowest bottom and highest top beam
	int nBot, nTop;
	if (vy[0].dotProduct(bm0[0].ptCen() - bm1[0].ptCen()) > 0)
		nBot = 1;
	if (vy[0].dotProduct(bm0[bm0.length() -1].ptCen() - bm1[bm1.length() -1].ptCen()) < 0)
		nTop = 1;	
	

// vis bot and top
	if (nBot)
		bm1[0].ptCen().vis(1);
	else
		bm0[0].ptCen().vis(0);		
	if (nTop)
		bm1[bm1.length() -1].ptCen().vis(3);
	else
		bm0[bm0.length() -1].ptCen().vis(2);	

// declare tsl props
	TslInst tsl;
	String sScriptName = "hsbLog StandardNotch"; // name of the script
	Vector3d vecUcsX = vx[0];
	Vector3d vecUcsY = vy[0];
	Beam lstBeams[1];
	Entity lstEnts[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPoints.append(_Pt0);
		
	lstPropInt.append(nColor);//					0	color

	lstPropDouble.append(dDepthTop);//			0	Depth Top
	lstPropDouble.append(dDepthBottom);//		1	Depth Bottom			
	lstPropDouble.append(dDepthHouse);//		2	Depth House

	lstPropString.append(sDimStyle);//			0	Dimstyle	
	lstPropString.append(sShoulderType);//		1	Shoulder type		
	lstPropString.append(sFirstLogNotch);//	2	sFirstLogNotch	
	lstPropString.append(sLastLogNotch);//		3	sLastLogNotch	
	//lstPropString.append(sType);//				4	Type
	
	Beam bm[0];
	bm = bm0;
	for (int e = 0; e < 2; e++){// loop elements
		Vector3d vxC, vyC, vzC;
		vxC = vx[e];
		vyC = vy[e];
		vzC = vz[e];	
		for (int i = 0; i <bm.length() ; i++){//
			lstPoints[0].setZ(bm[i].ptCen().Z());
			lstBeams[0] = bm[i];
	
			int nNotchType = 1;
			// check first
			if (nFirstLogNotch && i == 0 && nBot == e)
				nNotchType = 0;
			// check last
			else if (nLastLogNotch && i == bm.length()-1 && nTop == e)
				nNotchType = 0;			


			// notchtype  lognotch 
			if (nNotchType){
				LogNotch ln(lstPoints[0],vxC,vzC,vyC,lstBeams[0].dD(vzC),lstBeams[0].dD(vyC) , dWidthInterior, dDepthTop, 
				dDepthBottom, dWidthSide , dDepthHouse, nShoulderType , vecOffset);	
							bm[i].addTool(ln);
			}

			//notchtype beamcut
			else{
				CoordSys csMirr;
				csMirr.setToMirroring(Line(_Pt0,vxC));			
				
				int nMyDir;
				double dMyDepth;
				Vector3d  vHalfHeight = vyC * 0.5 * (lstBeams[0].dD(vyC) - el[e].dTongue());
				double dBcOffset = U(10);
				if (i == bm.length()-1){
					dMyDepth = dDepthBottom;
					nMyDir = -1;
					if (e==0){
						lstBeams[0].ptCen().vis(3);
						dBcOffset = lstBeams[0].ptCen().Z() - dMaxZ[1];						
					}
					else{
						dBcOffset = lstBeams[0].ptCen().Z() - dMaxZ[0];							
					}				
				}
				else{
					dMyDepth = dDepthTop;
					nMyDir = 1;
					if (e==0)
						dBcOffset = lstBeams[0].ptCen().Z() - dMinZ[1];
					else
						dBcOffset = lstBeams[0].ptCen().Z() - dMinZ[0];						
				}
			
				if (nShoulderType !=0){
					
		
					Point3d ptBc = lstPoints[0]  + nMyDir * vHalfHeight - vzC * 0.5 * dElW[e] + nShoulderType * vxC * 0.5 * dDepthHouse;
					BeamCut bc(ptBc, vyC, vxC, vzC, lstBeams[0].dD(vyC) - 2 * dBcOffset , dWidthSide, U(20), 0,0,1);
					//bc.cuttingBody().vis(1);
					lstBeams[0].addTool(bc);				
					bc.transformBy(csMirr);
					csMirr.setToMirroring(Line(_Pt0,vzC));				
					bc.transformBy(csMirr);
					lstBeams[0].addTool(bc);
					//bc.cuttingBody().vis(1);
				}
				BeamCut bc(lstPoints[0] + nMyDir * vHalfHeight, vzC, vxC, vyC, dElW[e] * 2, dElW[1] - 2 * dDepthHouse, 2 * dMyDepth , 0,0,0);
				bc.cuttingBody().vis(1);
				lstBeams[0].addTool(bc);	
			}// end notchtype beamcut
					
		}// next i beam		
		bm = bm1;
	}// next e
	
	
		

#End
#BeginThumbnail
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
;^];+^)8\VHV\&IO=13OUN=HGW%^E<YZZV/_9
`


#End
