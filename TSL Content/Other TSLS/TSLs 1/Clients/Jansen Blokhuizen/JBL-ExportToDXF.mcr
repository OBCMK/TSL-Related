#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
17.02.2009  -  version 1.0
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Calculate weight of the element
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="17.02.2009"></version>

/// <history>
/// AS - 1.00 - 17.02.2009 - Pilot version
/// </history>

double dEps = U(.1,"mm");

int nBmColor = 32;
String sBmLayer = "1";

int nOpColor = 5;
String sOpLayer = "6";

String arSToolType[0];										int arNToolColor[0];			String arSToolLayer[0];
arSToolType.append("AnalysedDrill");						arNToolColor.append(3);		arSToolLayer.append("3");
arSToolType.append("AnalysedLogNotch");					arNToolColor.append(1);		arSToolLayer.append("5");
//arSToolType.append("AnalysedBeamCut");				arNToolColor.append(5);	arSToolLayer.append("6");

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), ElementLog());
	if (ssE.go()) {
		_Element.append(ssE.elementSet());
	}
	
	_Pt0 = getPoint(T("|Select a point|"));
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Display dp(-1);
dp.textHeight(U(50));
dp.draw(scriptName(), _Pt0, _XW, _YW, 0, 0);

String sOutputDxf = T("export to Dxf file");
addRecalcTrigger(_kContext, sOutputDxf);

if (_bOnRecalc && _kExecuteKey==sOutputDxf) {
	for( int e=0;e<_Element.length();e++ ){
		//Arrays to store information of the tooling
		LineSeg arLnSeg[0];
		int arNToolIndex[0];
		int arLnSegIsValid[0];
		
		//Get the log
		ElementLog el = (ElementLog)_Element[e];
		CoordSys csEl = el.coordSys();
		Vector3d vxEl = csEl.vecX();
		Vector3d vyEl = csEl.vecY();
		Vector3d vzEl = csEl.vecZ();
		
		//Plane of element
		Plane pnElZ(csEl.ptOrg(), vzEl);
		
		//PlaneProfile of zone 0
		PlaneProfile ppZn0(csEl);
		
		//Display to export to dxf
		Display dpDxf(-1);
		dpDxf.showInTslInst(_bOnDebug);
		
		//First draw all beams
		//Get all the beams
		Beam arBm[] = el.beam();
		for( int i =0;i<arBm.length();i++ ){
			Beam bm = arBm[i];
			Body bdBm = bm.envelopeBody(FALSE, TRUE);
			PlaneProfile ppBm = bdBm.shadowProfile(pnElZ);
			ppZn0.unionWith(ppBm);
			
			dpDxf.color(nBmColor);
			dpDxf.layer(sBmLayer);			
			dpDxf.draw(ppBm);
		
			//Draw tools
			Entity ent[]=bm.eToolsConnected();
			
			AnalysedTool arTools[] = bm.analysedTools();
			for( int i=0;i<arTools.length();i++ ){
				AnalysedTool tool = arTools[i];
				
				//Tooltype
				String sToolType = tool.toolType();
				//reportNotice("\n"+sToolType);
				
				ToolEnt tlEnt = tool.toolEnt();
				//Find the Midle point of the cut
				Point3d ptGrip = tlEnt.ptOrg();
				ptGrip = Line(bm.ptCen(), bm.vecX()).closestPointTo(ptGrip);
				ptGrip = pnElZ.closestPointTo(ptGrip);				
				ptGrip.vis();
				
				int nIndexTool = arSToolType.find(sToolType);
				if( nIndexTool == -1 )continue;
				
//				dpDxf.color(arNToolColor[nIndexTool]);
//				dpDxf.layer(arSToolLayer[nIndexTool]);

//				dp.draw(sToolType, ptGrip, _XW, _YW, 0, 0);
				
				LineSeg lnSegTool(ptGrip + vyEl * .5 * bm.dD(vyEl), ptGrip - vyEl * .5 * bm.dD(vyEl));
				arLnSeg.append(lnSegTool);
				arNToolIndex.append(nIndexTool);
				arLnSegIsValid.append(TRUE);
//				dp.draw(lnSegTool);
//				dpDxf.draw(lnSegTool);
			}
		}
		ppZn0.vis(6);
				
		for( int i=0;i<arLnSeg.length();i++ ){
			LineSeg lnSeg = arLnSeg[i];
			int nIndexTool = arNToolIndex[i];
			int bLnSegIsValid = arLnSegIsValid[i];
			
			//is it a valid line segment...?
			if( !bLnSegIsValid )continue;
			
			Point3d ptSt = lnSeg.ptStart();
			Point3d ptE = lnSeg.ptEnd();
			Point3d ptM = lnSeg.ptMid();
			
			if( ppZn0.pointInProfile(ptM) == _kPointOutsideProfile ){
				//This is an invalid tool
				arLnSegIsValid[i] = FALSE;
				continue;
			}
			
			for( int j=0;j<arLnSeg.length();j++ ){
				//Skip the same as the first loop
				if( j==i )continue;
				
				LineSeg lnSegOther = arLnSeg[j];
				int nIndexOtherTool = arNToolIndex[j];
				int bOtherLnSegIsValid = arLnSegIsValid[j];
				
				//Types must be the same
				if( nIndexTool != nIndexOtherTool )continue;
				
				//is this a valid line segment...?
				if( !bOtherLnSegIsValid )continue;
				
				Point3d ptOtherSt = lnSegOther.ptStart();
				Point3d ptOtherE = lnSegOther.ptEnd();
				Point3d ptOtherM = lnSegOther.ptMid();
				
				if( 	abs(vxEl.dotProduct(ptOtherM - ptM)) < U(1) &&
					(vyEl.dotProduct(ptOtherSt - ptSt) * vyEl.dotProduct(ptOtherSt - ptE)) < 0
				){
					arLnSegIsValid[j] = FALSE;
					arLnSeg[i] = LineSeg(ptSt, ptOtherE);
					j=-1;
				}
			}			
		}
		
		for( int i=0;i<arLnSeg.length();i++ ){
			LineSeg lnSeg = arLnSeg[i];
			int nIndexTool = arNToolIndex[i];
			int bLnSegIsValid = arLnSegIsValid[i];
			int nToolColor = arNToolColor[nIndexTool];
			String sToolLayer = arSToolLayer[nIndexTool];
			
			//is it a valid line segment...?
			if( !bLnSegIsValid )continue;
			
			//Set the color and layer
			dpDxf.color(nToolColor);
			dpDxf.layer(sToolLayer);
			
			//Draw the line segement
			dpDxf.draw(lnSeg);
			//dp.color(10);
			//dp.draw(lnSeg);
		}
		
				
		//Opening
		dpDxf.color(nOpColor);
		dpDxf.layer(sOpLayer);
		Opening arOp[] = el.opening();
		for( int i=0;i<arOp.length();i++ ){
			OpeningLog op = (OpeningLog)arOp[i];
			
			Body bdOp(op.plShape(), vzEl);
			Point3d ptOp = bdOp.ptCen();
			
			double dOpW = op.width();
			double dOpH = op.height();
			
			double dWidthL = op.dWidthLeft();
			double dWidthR = op.dWidthRight();
			
			Point3d ptL = ptOp - vxEl * (.5 * dOpW + dWidthL);
			Point3d ptR = ptOp + vxEl * (.5 * dOpW + dWidthR);
			
			if( (dWidthL > dEps) && ppZn0.pointInProfile(ptL) == _kPointInProfile ){
				PLine plLeft(ptL + vyEl * .5 * dOpH, ptL - vyEl * .5 * dOpH);
				plLeft.projectPointsToPlane(pnElZ,vzEl);
				dpDxf.draw(plLeft);
			}
			
			if( (dWidthR > dEps) && ppZn0.pointInProfile(ptR) == _kPointInProfile ){
				PLine plRight(ptR + vyEl * .5 * dOpH, ptR - vyEl * .5 * dOpH);
				plRight.projectPointsToPlane(pnElZ,vzEl);
				dpDxf.draw(plRight);
			}
		}
		
		//Export to dxf
		int bRelativeToPt0 = FALSE;
		String sFile = _kPathDwg +"\\"+ el.code() + el.number()+".dxf"; // extension will be added automatically
		dpDxf.writeToDxfFile(sFile, bRelativeToPt0);
		
		reportMessage(TN("OUTPUT: ")+sFile);
	}
}



#End
#BeginThumbnail

#End
