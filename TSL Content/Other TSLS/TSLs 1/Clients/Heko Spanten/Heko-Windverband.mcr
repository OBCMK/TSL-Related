#Version 8
#BeginDescription
/// TH - 1.01 - 25.02.2010 - 	plates will be cut to outer edge of main beams 
///		(if subbeams extend main beams or main beams are not parallel)

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates steelconnections at the end of a beam
/// </summary>

/// <insert>
/// Select a beam to connect to and select beams to connect
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.01" date="25.02.2010"></version>

/// <history>
/// TH - 1.01 - 25.02.2010 - 	plates will be cut to outer edge of main beams 
///		(if subbeams extend main beams or main beams are not parallel)
/// AS - 1.00 - 28.01.2010 - 	Pilot version
/// </hsitory>

// script uses mm
double dEps = U(.1,"mm");

// sizes
PropDouble dTPlate(0, U(10), T("|Thickness plate|"));
PropDouble dLPlate(1, U(150), T("|Length plate|"));

if( _bOnInsert ){
	Vector3d vxMain;
	Beam arBmMain[0];
	Beam arBmSub[0];
	
	PrEntity ssMainBeams(T("|Select 2 main beams|"), Beam());
	if( ssMainBeams.go() ){
		Beam arBmTmp[] = ssMainBeams.beamSet();
		for( int i=0;i<arBmTmp.length();i++ ){
			Beam bm = arBmTmp[i];
			if( i==0 ){
				vxMain = bm.vecX();
				arBmMain.append(bm);
			}
			else if( vxMain.isParallelTo(bm.vecX()) ){
				arBmMain.append(bm);
			}
		}
		
		if( arBmMain.length() != 2 ){
			reportMessage(T("|Selection set of main beams does not contain 2 beams!|"));
			eraseInstance();
			return;
		}
		
		PrEntity ssSubBeams(T("|Select 2 sub beams|"), Beam());
		if( ssSubBeams.go() ){
			Beam arBmTmp[] = ssSubBeams.beamSet();
			//TODO Add some checks on the postions of those beams
			arBmSub.append(arBmTmp);
			if( arBmSub.length() != 2 ){
				reportMessage(T("|Selection set of sub beams does not contain 2 beams!|"));
				eraseInstance();
				return;
			}
			
			
		}
	}
	
	_Beam.append(arBmMain);
	_Beam.append(arBmSub);
	
	return;
}

if( _Beam.length() != 4 ){
	reportMessage(T("|Not enough beams in selection set|"));
	eraseInstance();
	return;
}

Display dp(253);

Beam arBmMain[2];
arBmMain[0] = _Beam[0];
arBmMain[1] = _Beam[1];
Beam arBmSub[2];
arBmSub[0] = _Beam[2];
arBmSub[1] = _Beam[3];

Point3d arPtCorner[0];
Beam arBmMale[0];
Beam arBmFemale[0];
for( int i=0;i<arBmMain.length();i++ ){
	Beam bmMain = arBmMain[i];
	Vector3d vxMain = bmMain.vecX();
	Vector3d vzMain = bmMain.vecD(_ZW);
	Vector3d vyMain = vzMain.crossProduct(vxMain);
	Plane pnMainCenter(bmMain.ptCen(), vyMain);
		
	for( int j=0;j<arBmSub.length();j++ ){
		Beam bmSub = arBmSub[j];
		
		Line lnX(bmSub.ptCen() - bmSub.vecD(_ZW) * 0.5 * bmSub.dD(_ZW), bmSub.vecX());
		
		Point3d ptCorner = lnX.intersect(pnMainCenter,0);
		arPtCorner.append(ptCorner);
		arBmMale.append(bmSub);
		arBmFemale.append(bmMain);
	}
}

Point3d arPtOppositeCorner[4];
arPtOppositeCorner[0] = arPtCorner[3];
arPtOppositeCorner[1] = arPtCorner[2];
arPtOppositeCorner[2] = arPtCorner[1];
arPtOppositeCorner[3] = arPtCorner[0];

Point3d arPtPlateSide[0];
for( int i=0;i<arPtCorner.length();i++ ){
	Point3d ptCorner = arPtCorner[i];
	Point3d ptOppositeCorner = arPtOppositeCorner[i];
	PLine pl(ptCorner, ptOppositeCorner);
	pl.vis(1);
	
	Vector3d vDiagonal(ptOppositeCorner - ptCorner);
	vDiagonal.normalize();
	
	Beam bmMale = arBmMale[i];
	Body bdBmMale = bmMale.envelopeBody(FALSE, TRUE);
	Vector3d vx = bmMale.vecX();
	if( vx.dotProduct(vDiagonal) > 0 )
		vx *= -1;
	Vector3d vz = bmMale.vecD(_ZW);
	Vector3d vy = vz.crossProduct(vx);
 	Vector3d vyInside = vy;
	if( vyInside.dotProduct(vDiagonal) < 0 )
		vyInside *= -1;

	Point3d arPtBm[] = bdBmMale.intersectPoints(Line(bmMale.ptCen(), vx));
	if( arPtBm.length() == 0 ){
		reportWarning(T("|Calculate reference point!\nNot enough points found!|"));
		return;
	}
	
	Point3d ptMain = arPtBm[arPtBm.length() - 1];
	ptMain.vis(5);
	
	Point3d ptPlate = ptMain + vyInside * 0.5 * bmMale.dD(vyInside) - vz * 0.5 * bmMale.dD(vz);
	ptPlate.vis(3);
	
	Point3d ptPlateSide = (Line(ptCorner, vDiagonal).intersect(Plane(ptPlate + vyInside * dLPlate, vyInside),0));
	ptPlateSide.vis(6);
	double dWPlate = vx.dotProduct(ptPlate - ptPlateSide);
	Body bdPlate(ptPlate, vx, vy, vz, dWPlate, dLPlate, dTPlate, -1,vy.dotProduct(vyInside),1);

	// TH - 1.01 - 25.02.2010: cut plate at outer side of female
	Point3d ptCut[0];
	for( int p=0;p<arBmFemale.length();p++ ){
		ptCut.append(Line(ptMain,vx).intersect(Plane(arBmFemale[p].ptCen(),arBmFemale[p].vecD(vx)),0.5*arBmFemale[p].dD(vx)));
		ptCut[ptCut.length()-1].vis(p);
	}
	ptCut = Line(ptMain,-vx).orderPoints(ptCut);
	if (ptCut.length()>0)
		bdPlate.addTool(Cut(ptCut[0],vx),0);



	bdPlate.vis(253);
	dp.draw(bdPlate);
	arPtPlateSide.append(ptPlateSide);
}

if (arPtPlateSide.length() != 4 )
	return;

double dWBar = U(50);
double dTBar = U(5);
for( int i=0;i<2;i++ ){
	Point3d ptBarStart = arPtPlateSide[i];
	Point3d ptBarEnd = arPtPlateSide[arPtPlateSide.length() - 1 - i];
	Point3d ptBarMid = (ptBarStart + ptBarEnd)/2;
	Vector3d vxBar(ptBarEnd - ptBarStart);
	double dLBar = vxBar.length() + U(150);
	vxBar.normalize();
	Vector3d vyBar = _ZW.crossProduct(vxBar);
	vyBar.normalize();
	Vector3d vzBar = vxBar.crossProduct(vyBar);
	
	int nSide = -1;
	if( i==1 ){
		ptBarMid += vzBar * dTPlate;
		nSide = 1;
	}
	Body bdBar(ptBarMid, vxBar, vyBar, vzBar, dLBar, dWBar, dTBar, 0, 0, nSide);
	dp.draw(bdBar);
}














#End
#BeginThumbnail


#End
