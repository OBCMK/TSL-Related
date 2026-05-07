#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
16.04.2010  -  version 1.4



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl adds a hatch to the section of the beams. The 'Display X' has to be switched off in the display manager.
/// </summary>

/// <insert>
/// Select a set of beams
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.04" date="16.04.2010"></version>

/// <history>
/// AS - 1.00 - 12.04.2010 	- Pilot version
/// AS - 1.01 - 14.04.2010 	- Add hatching calculated and drawn in the tsl
/// AS - 1.02 - 14.04.2010	- Remove existings tsls attached to the element with the same name
/// AS - 1.03 - 15.04.2010	- Add option to hide jacks
/// AS - 1.04 - 16.04.2010	- Add viewdirection, only show from top
/// </history>

double dEps = Unit(0.01, "mm");

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sHideJacks(0, arSYesNo, T("|Hide jacks|"));

int arNJacks[] = {
	_kSFJackOverOpening,
	_kSFJackUnderOpening
};

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}

//showdialogue
	if (_kExecuteKey=="")
	showDialog();
		
	PrEntity ssE("\nSelect a set of elements",Element());
	Element arSelectedEl[0];
	if(ssE.go()){
		arSelectedEl.append(ssE.elementSet());
	}
	
	String strScriptName = "Unix-HatchBeams"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[1];
	
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	Map mapTsl;
	mapTsl.setInt("MasterToSatellite", TRUE);
	setCatalogFromPropValues("MasterToSatellite");
	
	for( int e=0;e<arSelectedEl.length();e++ ){
		Element el = arSelectedEl[e];
		lstElements[0] = el;
		
		// remove existing tsls attached to this element with the same name.
		TslInst arTsl[] = el.tslInst();
		for( int i=0;i<arTsl.length();i++ ){
			TslInst tsl = arTsl[i];
			if( tsl.scriptName() == strScriptName )
				tsl.dbErase();
		}
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl);
	}
	
	eraseInstance();
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

int bHideJacks = arNYesNo[arSYesNo.find(sHideJacks,0)];

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
// element
Element el = _Element[0];
assignToElementGroup(el, true, 0, 'Z');

// coordinate system
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = csEl.ptOrg();

// line
Line lnX(_Pt0, vxEl);

// beams
Beam arBm[] = el.beam();

// openings
Opening arOp[] = el.opening();
Point3d arPtOpStart[0];
Point3d arPtOpEnd[0];
for( int i=0;i<arOp.length();i++ ){
	Opening op = arOp[i];
	PLine plOp = op.plShape();
	Point3d arPtOp[] = plOp.vertexPoints(true);
	Point3d arPtOpX[] = lnX.orderPoints(arPtOp);
	if( arPtOpX.length() < 2 )
		continue;
	arPtOpStart.append(arPtOpX[0]);
	arPtOpEnd.append(arPtOpX[arPtOpX.length() - 1]);
}

// display
Display dp(32);
dp.addViewDirection(vyEl);

// hatch beams
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	if( bHideJacks && arNJacks.find(bm.type()) != -1 )
		continue;
	
	CoordSys csBm = bm.coordSys();
	Point3d ptBm = csBm.ptOrg();
	Vector3d vxBm = csBm.vecX();
	
	if( abs(abs(vxBm.dotProduct(vyEl)) - 1) > dEps )
		continue;
	
	double dBmW = bm.dW();
	
	PlaneProfile ppBm(CoordSys(ptBm, vxEl, -vzEl, vyEl));
	ppBm.unionWith(bm.envelopeBody(true, false).shadowProfile(Plane(bm.ptCen(), bm.vecX())));
	PLine arPlBm[] = ppBm.allRings();
	if( arPlBm.length() < 1 )
		continue;
	PLine plBm = arPlBm[0];
	
	LineSeg lnSegDiagonal = ppBm.extentInDir(-vzEl);
	if( bm.type() == _kSFSupportingBeam ){
		double dOpStart = 99999;
		double dOpEnd = 99999;
		for( int j=0;j<arPtOpStart.length();j++ ){
			Point3d ptOpStart = arPtOpStart[j];
			Point3d ptOpEnd = arPtOpEnd[j];
			
			double dStart = abs(vxEl.dotProduct(ptBm - ptOpStart));
			double dEnd = abs(vxEl.dotProduct(ptBm - ptOpEnd));
			
			if( dStart < dOpStart )
				dOpStart = dStart;
			if( dEnd < dOpEnd )
				dOpEnd = dEnd;
		}
		
		// supporting beam
		Point3d ptOpStart = lnSegDiagonal.ptStart();
		Point3d ptOpEnd = lnSegDiagonal.ptEnd();
		
		if( dOpEnd < dOpStart ){
			Point3d ptTmp = ptOpStart;
			ptOpStart = ptOpEnd;
			ptOpEnd = ptTmp;
		}
		
		Point3d ptBmSide = lnSegDiagonal.ptMid();
		ptBmSide += vxEl * vxEl.dotProduct(ptOpEnd - ptBmSide);
		LineSeg lnSeg1(ptOpStart, ptBmSide);
		LineSeg lnSeg2(ptBmSide, ptOpStart + vzEl * vzEl.dotProduct(ptOpEnd - ptOpStart));
		dp.draw(lnSeg1);
		dp.draw(lnSeg2);
	}
	else if( abs(dBmW - el.dBeamHeight()) < dEps ){
		// standard size
		dp.draw(lnSegDiagonal);
	}
	else{
		// odd size
		Vector3d vLine = vxEl.rotateBy(45, vyEl);
		Line ln(ptBm, vLine);
		ln.vis();
		
		double dGap = U(15);
		int index = 0;
		while(true){
			Line lnTmp = ln;
			lnTmp.transformBy(vzEl * index * dGap);
			
			int bTop = false;
			int bBottom = true;
			Point3d arPt[] = plBm.intersectPoints(lnTmp);
			if( arPt.length() < 2 )
				bTop = true;
			else
				dp.draw(LineSeg(arPt[0], arPt[arPt.length() - 1]));
			
			if( index > 0 ){
				bBottom = false;
				lnTmp.transformBy(vzEl * -index * 2 * dGap);
				Point3d arPt[] = plBm.intersectPoints(lnTmp);
				if( arPt.length() < 2 )
					bBottom = true;
				else
					dp.draw(LineSeg(arPt[0], arPt[arPt.length() - 1]));				
			}
			
			index++;
			if( (bTop && bBottom) || index > 10 )
				break;			
		}
	}
}



#End
#BeginThumbnail



#End
