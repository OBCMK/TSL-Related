#Version 8
#BeginDescription
version  value="1.4" date="25aug14" author="th@hsbCAD.de"> bugfix freeprofile hurting pineapple contour, display added


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a pine apple shape head on the beam, at the insertion location.
/// </summary>

/// <insert>
/// Select a beam, and a point as beam end.
/// </insert>

/// <version  value="1.4" date="25aug14" author="th@hsbCAD.de"> bugfix freeprofile hurting pineapple contour, display added </version>
/// <version  value="1.03" date="20.01.2013">Close the free profile by leaving the beam at 45 degrees.</version>
/// <version  value="1.00" date="">Initial version by SB</version>



PropDouble dPaL(0, U(150, 9), T("Pineapple length"));
PropDouble dD1(1, U(30, 1.5), T("Depth 1"));
PropDouble dD2(2, U(10, 0.5), T("Depth 2"));
PropDouble dSpUi(3, U(60, 2), T("Spacing"));
PropDouble dSpUi2(4, U(0, 0), T("Second Spacing"));

String arSCncMode[] = {T("Finger Mill"),T("Universal Mill"), T("Vertical finger mill")};
int arNCncMode[] = {_kFingerMill, _kUniversalMill, _kVerticalFingerMill };
PropString pCncMode(0,arSCncMode,T("Cnc mode"), 2);

if (_bOnInsert) {
	showDialogOnce();
	_Beam.append(getBeam(T("Select beam")));
	_Pt0 = getPoint(T("Select insertion point"));
	return;
}

int nCncMode = arNCncMode[arSCncMode.find(pCncMode,0)];

// spacing
double dSp = dSpUi+dD1/cos(45);

// add end cut
_Beam0.addTool(Cut(_Pt0,_X0), TRUE);

////////////////////////////////////////////////
// create profiles
Line al1( _Pt0+_Y0*_W0*.5, _X0);

Point3d pt2 = _Pt0-_X0*dPaL+_Y0*(_W0*0.5-dD1);

//KR: 20feb2013: added p3
Point3d pt3 = pt2 - _X0*_W0;

Vector3d vec1 = pt2-_Pt0;
vec1.normalize();
Line al2(pt2, vec1);
Point3d ptInt = al1.closestPointTo(al2);
double dLen1 = sqrt( (ptInt-_Pt0).length() * (ptInt-pt2).length() );
Point3d ptM = ptInt+_X0*dLen1;
Point3d ptsOut[0];

// collect vertices of FP
	PLine pl1(_Z0);
	pl1.addVertex(_Pt0);

// define complete FP contour
	PLine plTest(_Z0);
	plTest.addVertex(_Pt0);
	plTest.addVertex(pt2, ptM);

// find intersection on curve
	Vector3d vecY = -_X0+_Y0;
	vecY.normalize();//vecYBc.vis(pt2,3);	
	Vector3d vecX = _X0+_Y0;
	vecX.normalize();
	Vector3d vecZ = vecX.crossProduct(vecY);
	Point3d ptsX[] = Line(pt2,-vecX).orderPoints(plTest.intersectPoints(Plane(pt2, vecY)));
	if (ptsX.length()>0)
	{
		pl1.addVertex(ptsX[0], ptM);
		double d= (ptsX[0]-pt2).length();
		pl1.addVertex(pt2+vecY*d, d, _kCWise, true);		
	}
	else
		pl1.addVertex(pt2, ptM);

// collect outer points
	ptsOut.append(pt3+_Y0*_W0);
	ptsOut.append( _Pt0+_X0*dPaL*2+_Y0*_W0);
	ptsOut.append( _Pt0+_X0*dPaL*2);

// define beamcuts
	BeamCut bcA(pt2, vecX, vecY, vecZ, _W0, _W0, _H0+_W0, 1,1,0);
	bcA.cuttingBody().vis(2);

	Point3d ptBcB = _Pt0-_X0*(dPaL+dSp)+_Y0*(_W0*0.5-dD2);
	BeamCut bcB(ptBcB, vecX, vecY, vecZ, _W0, _W0, _H0+_W0, 1,1,0);
	bcB.cuttingBody().vis(3);

	Point3d ptBcC = _Pt0-_X0*(dPaL+dSp+dSpUi2)+_Y0*(_W0*0.5-dD2);
	BeamCut bcC(ptBcC, vecX, vecY, vecZ, _W0, _W0, _H0+_W0, 1,1,0);

// declare rotation matrix
	CoordSys csRot;
	csRot.setToRotation(90, _X0,_Pt0);

// Display 
	Display dp(-1);
	
	
// add free profile per face
	for (int i=0;i<4;i++)
	{
	// profile	
		FreeProfile fp(pl1, ptsOut);//pl1.vis(i);
		fp.setCncMode(nCncMode);
		_Beam0.addTool(fp);
	
	// beamcuts
		_Beam0.addTool(bcA);	
		if (dD2>0){
			_Beam0.addTool(bcB);
			if (dSpUi2>0) _Beam0.addTool(bcC);
		}		
		
	// draw
		dp.draw(plTest);
			
	// rotate
		pl1.transformBy(csRot);	
		for (int j=0;j<ptsOut.length();j++)
			ptsOut[j].transformBy(csRot);	
		bcA.transformBy(csRot);
		bcB.transformBy(csRot);
		bcC.transformBy(csRot);
		plTest.transformBy(csRot);	
	}	


#End
#BeginThumbnail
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
)D53IP>J_$__9
`

#End