#Version 7
#BeginDescription
Version 1.1   12.09.2005   th@hsbCAD.de
   - alignment of dovetail dependent from selection sequence
Version 1.0   22.08.2005   th@hsbCAD.de
   - creates a mitred dovetail connection between the logs of two elements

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
	String sArNY[] = {T("No"), T("Yes")};
	PropDouble dXWidth(0, U(60), T("Dove Width"));
	PropDouble dGap(1, U(0), T("Dove Gap"));
	PropDouble dYHeight(2, U(150), T("Dove Height"));
	PropDouble dZDepth(3, U(35), T("Dove Depth"));
	PropDouble dAlfa(4, U(3), T("Angle"));
	PropDouble dOffset(5, U(0), T("Dove Lateral Offset"));	

	PropDouble dStartHeight(6,U(0), T("Start at Height"));
	PropDouble dEndHeight(7,U(0), T("End at Height") + " " + T("(0 = full height)"));

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,160,T("Color"));

// bOnInsert
	if(_bOnInsert){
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
		

		showDialog();


	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards

	if (_Element.length() < 2)
	 return;
	
	Element el[0];
	for (int i = 0; i < _Element.length(); i++)
		el.append(_Element[i]);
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
	

// get outlines
	Vector3d vxC[0];
	PLine plOL[0];
	
	for (int i = 0; i < el.length(); i++){
		plOL.append(el[i].plOutlineWall());
		Point3d ptOL[] = plOL[i].vertexPoints(TRUE);
		Point3d ptMid;
		ptMid.setToAverage(ptOL);
		if (vx[i].dotProduct(ptMid - _Pt0) < 0)
			vxC.append(vx[i]);
		else
			vxC.append(-vx[i]);
		vxC[i].vis(ptMid, i);
	}
	
// check if mitred
	Point3d ptCom0[0], ptCom1[0];
	Point3d ptMyOL[] = plOL[0].vertexPoints(TRUE);
	for (int i = 0; i < ptMyOL.length(); i++)
		if (plOL[1].isOn(ptMyOL[i]))
			ptCom0.append(ptMyOL[i]);
	ptMyOL = plOL[1].vertexPoints(TRUE);
	for (int i = 0; i < ptMyOL.length(); i++)
		if (plOL[0].isOn(ptMyOL[i]))
			ptCom1.append(ptMyOL[i]);
			
	if (ptCom0.length() != 2 || ptCom1.length() != 2)
		eraseInstance();
		
// relocate _Pt0
	_Pt0 = (ptCom0[0] + ptCom0[1])/2;
	Vector3d vxM, vyM, vzM;
	if (abs(vxC[0].dotProduct(vxC[1])) == 1){
		vxM = vz[0];
		
	}
	else{		
		vxM = vxC[0] + vxC[1];
		vxM.normalize();
		if (!vy[0].isCodirectionalTo(vxC[0].crossProduct(vxM)))
			vxM = -vxM;
		
	}
	
	vyM = vy[0];
	
	vzM = vxM.crossProduct(vyM);

	vxM.vis(_Pt0,1);
	vyM.vis(_Pt0,3);
	vzM.vis(_Pt0,150);	
	
		
// collect and sort beams
	Beam bmAll0[0], bmAll1[0];
	bmAll0 = el[0].beam();
	bmAll1 = el[1].beam();
	bmAll0 = vy[0].filterBeamsPerpendicularSort(bmAll0);
	bmAll1 = vy[1].filterBeamsPerpendicularSort(bmAll1);
	
// collect beams on intersection
	double dBodyLength = dEndHeight - dStartHeight;
	if (dEndHeight == 0 || dBodyLength <=0)
		dBodyLength  = U(30000);
		
	Body bdC(_Pt0, vyM, vxM, vzM, dBodyLength, U(10), U(10),1,0,0);
	bdC.transformBy(vy[0] * dStartHeight);
	bdC.vis(6);
	
	Beam bm0[0], bm1[0];
	for (int i = 0; i < bmAll0.length(); i++){
		if (bdC.hasIntersection(bmAll0[i].envelopeBody())){
			bm0.append(bmAll0[i]);
		}		
	}
	for (int i = 0; i < bmAll1.length(); i++){
		if (bdC.hasIntersection(bmAll1[i].envelopeBody())){
			bm1.append(bmAll1[i]);			
		}		
	}
	
	if (_bOnDebug){
		for (int i = 0; i < bm0.length(); i++)	
			bm0[i].realBody().vis(32);
		for (int i = 0; i < bm1.length(); i++)	
			bm1[i].realBody().vis(34);
	}
				
// declare tsl props
	TslInst tsl;
	String sScriptName = "_DGL-MitreLog"; // name of the script
	Vector3d vecUcsX = vxM;
	Vector3d vecUcsY = vyM;
	Vector3d vecUcsZ = vzM;
	Beam lstBeams[0];
	Entity lstEnts[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
		
	lstPropInt.append(nColor);//				0	color
	
	lstPropDouble.append(dXWidth);//			0	Dove Width
	lstPropDouble.append(dYHeight);//		1	Dove Height	
	lstPropDouble.append(dZDepth);//			2	Dove Depth					
	lstPropDouble.append(dAlfa);//			3	Angle
	lstPropDouble.append(dOffset);//			4	lateral offset
	lstPropDouble.append(dGap);//				5	Dove Gap	

	lstPropString.append(sDimStyle);//		0	Dimstyle	
	
	lstPoints.append(_Pt0);
	
	Map mapTsl;
	mapTsl.setVector3d("vxM", vxM);
	mapTsl.setVector3d("vyM", vyM);
	mapTsl.setVector3d("vzM", vzM);
			
	if(_bOnInsert || _bOnElementConstructed)
	for (int i = 0; i < bm0.length(); i++){
		for (int j = 0; j < bm1.length(); j++){
			if (abs(vyM.dotProduct(bm0[i].ptCen() - bm1[j].ptCen()))< U(0.1)){ 	
				lstBeams.setLength(0);
				lstBeams.append(bm0[i]);
				lstBeams.append(bm1[j]);
				tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
					lstPropInt, lstPropDouble,lstPropString ); 
				//tsl.setMap(mapTsl);
				break;
			}
		}
	}
	
// Display
	Display dp(nColor);
	Point3d ptDove = _Pt0 + vxM * dOffset;
	ptDove.vis(2);
	PLine pl(vyM);
	ptCom0 = Line(_Pt0,vxM).orderPoints(ptCom0);
	pl.addVertex(ptCom0[0]);
	pl.addVertex(ptDove - 0.5 * vxM * dXWidth);
	pl.addVertex(ptDove - 0.5 * vxM * (dXWidth + U(10)) + vzM * dZDepth);
	pl.addVertex(ptDove + 0.5 * vxM * (dXWidth + U(10)) + vzM * dZDepth);
	pl.addVertex(ptDove + 0.5 * vxM * dXWidth);				
	pl.addVertex(ptCom0[1]);
	dp.draw(pl);

#End
#BeginThumbnail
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
%[0!__]D`
`
#End
